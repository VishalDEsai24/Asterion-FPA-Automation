Attribute VB_Name = "AsterionAIValidation"
Option Explicit

' Asterion FP&A - Excel to n8n to Gemini integration.
' Secret is read from the current Windows user's ASTERION_WEBHOOK_KEY environment variable.
' Never place the webhook secret in a worksheet, VBA source, or GitHub repository.

Public Sub ValidateLocalControls()
    On Error GoTo SafeExit
    Dim ws As Worksheet, lastRow As Long, r As Long, statusText As String
    Set ws = ThisWorkbook.Worksheets("AI Validation")
    Application.CalculateFull
    lastRow = ws.Cells(ws.Rows.Count, "A").End(xlUp).Row
    For r = 5 To lastRow
        If Left$(CStr(ws.Cells(r, 1).Value), 4) = "VAL-" Then
            If ws.Cells(r, 1).Value <> "VAL-009" And ws.Cells(r, 1).Value <> "VAL-010" Then
                statusText = UCase$(CStr(ws.Cells(r, 4).Value))
                If statusText = "PASS" Then
                    ws.Cells(r, 4).Interior.Color = RGB(226, 240, 217)
                ElseIf statusText = "FAIL" Then
                    ws.Cells(r, 4).Interior.Color = RGB(248, 215, 218)
                End If
            End If
        End If
    Next r
SafeExit:
End Sub

Public Sub RunAIValidation()
    On Error GoTo ErrHandler
    Dim url As String, modelId As String, secret As String, payload As String
    Dim http As Object, responseText As String, aiStatus As String
    Dim wsC As Worksheet, wsV As Worksheet

    Set wsC = ThisWorkbook.Worksheets("Control Panel")
    Set wsV = ThisWorkbook.Worksheets("AI Validation")

    Call ValidateLocalControls
    url = Trim$(CStr(wsC.Range("B11").Value))
    modelId = Trim$(CStr(wsC.Range("B12").Value))
    secret = Trim$(Environ$("ASTERION_WEBHOOK_KEY"))

    If Len(url) = 0 Then
        MsgBox "The n8n webhook URL is missing from Control Panel!B11.", vbExclamation, "Asterion AI Validation"
        Exit Sub
    End If
    If Len(secret) = 0 Then
        MsgBox "Windows credential variable ASTERION_WEBHOOK_KEY was not found. Set it, close Excel completely, and reopen the workbook.", vbExclamation, "Asterion AI Validation"
        Exit Sub
    End If

    payload = BuildValidationPayload(modelId)
    Set http = CreateObject("WinHttp.WinHttpRequest.5.1")
    http.SetTimeouts 10000, 10000, 30000, 120000
    http.Open "POST", url, False
    http.SetRequestHeader "Content-Type", "application/json"
    http.SetRequestHeader "Accept", "application/json"
    http.SetRequestHeader "x-asterion-key", secret
    http.Send payload

    responseText = CStr(http.ResponseText)
    wsV.Range("K11").Value = responseText
    wsV.Range("K11").WrapText = True
    wsV.Range("K9").Value = Now
    wsV.Range("K9").NumberFormat = "dd-mmm-yyyy hh:mm"

    If http.Status >= 200 And http.Status < 300 Then
        aiStatus = UCase$(JsonStringValue(responseText, "ai_status"))
        If Len(aiStatus) = 0 Then aiStatus = "REVIEW"
        wsV.Range("K5").Value = aiStatus
        wsV.Range("D13").Value = aiStatus
        wsV.Range("H13").Value = "Returned by Gemini via authenticated n8n webhook; advisory only"
        wsV.Range("K6").Value = JsonStringValue(responseText, "summary")
        wsV.Range("K7").Value = JsonArrayLines(responseText, "observations")
        wsV.Range("K8").Value = JsonArrayLines(responseText, "recommendations")
        wsV.Range("K6:K8").WrapText = True
        If aiStatus = "PASS" Then
            wsV.Range("K5").Interior.Color = RGB(226, 240, 217)
        ElseIf aiStatus = "FAIL" Then
            wsV.Range("K5").Interior.Color = RGB(248, 215, 218)
        Else
            wsV.Range("K5").Interior.Color = RGB(255, 242, 204)
        End If
        MsgBox "Gemini review received. AI status: " & aiStatus & vbCrLf & _
               "Read the summary, observations and recommendations on the AI Validation sheet. " & _
               "AI output is advisory and requires finance review.", vbInformation, "Asterion AI Validation"
    Else
        wsV.Range("K5").Value = "ERROR"
        wsV.Range("K6").Value = "HTTP " & http.Status & ": " & responseText
        MsgBox "n8n returned HTTP " & http.Status & ". Check the n8n execution log and webhook configuration.", vbCritical, "Asterion AI Validation"
    End If
    Exit Sub

ErrHandler:
    MsgBox "AI validation could not be completed: " & Err.Description, vbCritical, "Asterion AI Validation"
End Sub

Private Function BuildValidationPayload(ByVal modelId As String) As String
    Dim wsV As Worksheet, wsP As Worksheet, wsCF As Worksheet, wsBS As Worksheet, wsA As Worksheet
    Dim r As Long, lastRow As Long, items As String, monthly As String, result As String
    Set wsV = ThisWorkbook.Worksheets("AI Validation")
    Set wsP = ThisWorkbook.Worksheets("Monthly P&L")
    Set wsCF = ThisWorkbook.Worksheets("Cash Flow")
    Set wsBS = ThisWorkbook.Worksheets("Balance Sheet")
    Set wsA = ThisWorkbook.Worksheets("Assumptions")
    lastRow = wsV.Cells(wsV.Rows.Count, "A").End(xlUp).Row

    items = ""
    For r = 5 To lastRow
        If Len(items) > 0 Then items = items & ","
        items = items & "{""control_id"":""" & JsonEscape(CStr(wsV.Cells(r, 1).Value)) & """," & _
                """control_name"":""" & JsonEscape(CStr(wsV.Cells(r, 2).Value)) & """," & _
                """result"":""" & JsonEscape(CStr(wsV.Cells(r, 4).Value)) & """," & _
                """severity"":""" & JsonEscape(CStr(wsV.Cells(r, 5).Value)) & """}"
    Next r

    monthly = ""
    For r = 5 To 16
        If Len(monthly) > 0 Then monthly = monthly & ","
        monthly = monthly & "{""period"":""" & Format$(wsP.Cells(r, 1).Value, "yyyy-mm-dd") & """," & _
                  """revenue"":" & JsonNumber(wsP.Cells(r, 3).Value) & "," & _
                  """gross_margin"":" & JsonNumber(wsP.Cells(r, 18).Value) & "," & _
                  """ebitda"":" & JsonNumber(wsP.Cells(r, 11).Value) & "," & _
                  """ebitda_margin"":" & JsonNumber(wsP.Cells(r, 19).Value) & "," & _
                  """net_income"":" & JsonNumber(wsP.Cells(r, 17).Value) & "," & _
                  """closing_cash"":" & JsonNumber(wsCF.Cells(r, 18).Value) & "," & _
                  """balance_check"":" & JsonNumber(wsBS.Cells(r, 17).Value) & "}"
    Next r

    result = "{""model_id"":""" & JsonEscape(modelId) & """," & _
             """scenario"":""" & JsonEscape(CStr(ThisWorkbook.Worksheets("Control Panel").Range("B8").Value)) & """," & _
             """annual_revenue"":" & JsonNumber(wsP.Range("C17").Value) & "," & _
             """annual_ebitda"":" & JsonNumber(wsP.Range("K17").Value) & "," & _
             """annual_net_income"":" & JsonNumber(wsP.Range("Q17").Value) & "," & _
             """assumptions"":{""revenue_growth"":" & JsonNumber(wsA.Range("B5").Value) & "," & _
             """raw_materials_pct"":" & JsonNumber(wsA.Range("B6").Value) & "," & _
             """direct_labour_pct"":" & JsonNumber(wsA.Range("B7").Value) & "," & _
             """factory_overhead_pct"":" & JsonNumber(wsA.Range("B8").Value) & "," & _
             """nonproduction_payroll_pct"":" & JsonNumber(wsA.Range("B9").Value) & "," & _
             """opex_pct"":" & JsonNumber(wsA.Range("B10").Value) & "," & _
             """depreciation_pct"":" & JsonNumber(wsA.Range("B11").Value) & "," & _
             """tax_rate"":" & JsonNumber(wsA.Range("B12").Value) & "}," & _
             """monthly_metrics"":[" & monthly & "]," & _
             """controls"":[" & items & "]}"
    BuildValidationPayload = result
End Function

Private Function JsonEscape(ByVal value As String) As String
    value = Replace(value, "\", "\\")
    value = Replace(value, """", "\""")
    value = Replace(value, vbCr, "\r")
    value = Replace(value, vbLf, "\n")
    JsonEscape = value
End Function

Private Function JsonNumber(ByVal value As Variant) As String
    If IsNumeric(value) Then
        JsonNumber = Replace(CStr(CDbl(value)), ",", ".")
    Else
        JsonNumber = "0"
    End If
End Function

Private Function JsonStringValue(ByVal json As String, ByVal propertyName As String) As String
    Dim re As Object, matches As Object, raw As String
    Set re = CreateObject("VBScript.RegExp")
    re.Global = False
    re.IgnoreCase = True
    re.Pattern = """" & propertyName & """\s*:\s*""((?:\\.|[^""\\])*)"""
    Set matches = re.Execute(json)
    If matches.Count > 0 Then
        raw = matches(0).SubMatches(0)
        raw = Replace(raw, "\""", """")
        raw = Replace(raw, "\\", "\")
        raw = Replace(raw, "\n", vbLf)
        raw = Replace(raw, "\r", vbCr)
        JsonStringValue = raw
    End If
End Function

Private Function JsonArrayLines(ByVal json As String, ByVal propertyName As String) As String
    Dim re As Object, arr As Object, matches As Object, i As Long, output As String, raw As String
    Set re = CreateObject("VBScript.RegExp")
    re.Global = False
    re.IgnoreCase = True
    re.Pattern = """" & propertyName & """\s*:\s*\[([^\]]*)\]"
    Set arr = re.Execute(json)
    If arr.Count = 0 Then Exit Function
    Set re = CreateObject("VBScript.RegExp")
    re.Global = True
    re.Pattern = """((?:\\.|[^""\\])*)"""
    Set matches = re.Execute(arr(0).SubMatches(0))
    For i = 0 To matches.Count - 1
        raw = matches(i).SubMatches(0)
        raw = Replace(raw, "\""", """")
        raw = Replace(raw, "\\", "\")
        raw = Replace(raw, "\n", vbLf)
        If Len(output) > 0 Then output = output & vbCrLf
        output = output & ChrW(&H2022) & " " & raw
    Next i
    JsonArrayLines = output
End Function

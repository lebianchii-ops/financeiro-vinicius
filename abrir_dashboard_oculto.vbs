' Abre o painel Financeiro sem janela preta.
' Se o painel ja esta ligado, so abre o navegador (nao liga um segundo).
Option Explicit
Dim sh, fso, pasta, endereco, i
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
pasta = fso.GetParentFolderName(WScript.ScriptFullName)
endereco = "http://localhost:8503"

Function NoAr()
    Dim http
    NoAr = False
    On Error Resume Next
    Set http = CreateObject("WinHttp.WinHttpRequest.5.1")
    http.SetTimeouts 1000, 1000, 1000, 2000
    http.Open "GET", endereco & "/_stcore/health", False
    http.Send
    If Err.Number = 0 Then NoAr = (http.Status = 200)
    On Error GoTo 0
End Function

If Not NoAr() Then
    sh.CurrentDirectory = pasta
    sh.Run "cmd /c streamlit run dashboard.py --server.headless true --server.port 8503 > dashboard_local.log 2>&1", 0, False
    For i = 1 To 60
        If NoAr() Then Exit For
        WScript.Sleep 500
    Next
End If

If NoAr() Then
    sh.Run endereco
Else
    MsgBox "O painel Financeiro nao ligou. Peca ao Claude para olhar o arquivo dashboard_local.log.", 48, "Financeiro"
End If

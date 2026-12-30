@Echo Off

:: Title & Size
Title %~nx0
Mode CON Cols=150 Lines=60

:: CLI Help
CMD /K "%~n0.exe" ^| MORE
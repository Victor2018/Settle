@echo off
rem Build online channel (production environment, release mode)
set "DEVECO_HOME=D:\soft\DevEcoStudio"
set "DEVECO_SDK_HOME=%DEVECO_HOME%\sdk"
"%DEVECO_HOME%\tools\node\node.exe" "%DEVECO_HOME%\tools\hvigor\bin\hvigorw.js" --mode project -p product=online -p buildMode=release assembleApp
@echo off
rem Build test channel (test environment, debug mode)
set "DEVECO_HOME=D:\soft\DevEcoStudio"
set "DEVECO_SDK_HOME=%DEVECO_HOME%\sdk"
"%DEVECO_HOME%\tools\node\node.exe" "%DEVECO_HOME%\tools\hvigor\bin\hvigorw.js" --mode project -p product=test -p buildMode=debug assembleApp
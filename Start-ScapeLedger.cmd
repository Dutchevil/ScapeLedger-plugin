@echo off
setlocal DisableDelayedExpansion
title Adventure's Log - RuneLite development mode
cd /d "%~dp0"
if not exist "%~dp0lib\scapeledger-dev-launcher.jar" goto :incomplete
set "JAVA_CMD="
set "JAVA_MODULE_OPTS=--add-opens=java.base/java.net=ALL-UNNAMED --add-opens=java.base/java.io=ALL-UNNAMED"
rem A trimmed RuneLite runtime may not contain jdk.jshell; --check rejects it.
rem Fall back to JAVA_HOME, known JDK install directories and PATH without changing RuneLite.exe.
if defined LOCALAPPDATA call :tryJava "%LOCALAPPDATA%\RuneLite\jre\bin\java.exe"
if defined LOCALAPPDATA call :tryJava "%LOCALAPPDATA%\RuneLite\runtime\bin\java.exe"
if defined ProgramFiles call :tryJava "%ProgramFiles%\RuneLite\jre\bin\java.exe"
if defined JAVA_HOME call :tryJava "%JAVA_HOME%\bin\java.exe"
if defined ProgramFiles for /d %%J in ("%ProgramFiles%\Java\jdk-*") do call :tryJava "%%~fJ\bin\java.exe"
if defined ProgramFiles for /d %%J in ("%ProgramFiles%\Eclipse Adoptium\jdk-*") do call :tryJava "%%~fJ\bin\java.exe"
for /f "delims=" %%J in ('where java.exe 2^>nul') do call :tryJava "%%J"
if not defined JAVA_CMD goto :noJava
"%JAVA_CMD%" -ea %JAVA_MODULE_OPTS% -cp "%~dp0lib\*" app.scapeledger.WindowsDevLauncher --check
if errorlevel 1 goto :failed
if /i "%~1"=="--check" exit /b 0
echo.
echo RuneLite starts directly in development mode. Adventure's Log loads automatically.
echo Your normal RuneLite installation is unchanged.
echo Keep this window open while using this RuneLite client.
echo.
"%JAVA_CMD%" -ea %JAVA_MODULE_OPTS% -cp "%~dp0lib\*" app.scapeledger.WindowsDevLauncher --developer-mode --debug
if errorlevel 1 goto :failed
exit /b 0

:tryJava
if defined JAVA_CMD exit /b 0
if not exist "%~1" exit /b 0
"%~1" -ea %JAVA_MODULE_OPTS% -cp "%~dp0lib\*" app.scapeledger.WindowsDevLauncher --check >nul 2>&1
if not errorlevel 1 set "JAVA_CMD=%~1"
exit /b 0

:noJava
echo No complete 64-bit JDK 17 or newer found, or the package is incomplete.
echo Extract the ENTIRE ZIP, including the lib directory.
echo Need Java? Install the Temurin 17 x64 JDK and reopen this launcher:
echo winget install --id EclipseAdoptium.Temurin.17.JDK -e
echo Do not share credentials.properties, passwords or session tokens.
if /i "%~1"=="--check" exit /b 1
pause
exit /b 1

:incomplete
echo Extract the ENTIRE ZIP first. Keep the launcher beside the lib directory.
if /i "%~1"=="--check" exit /b 1
pause
exit /b 1

:failed
echo.
echo Launch failed. See the error above; do not share login or session secrets.
if /i "%~1"=="--check" exit /b 1
pause
exit /b 1


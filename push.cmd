@echo off
REM Use UTF-8 so Chinese output displays correctly in the console.
chcp 65001 >nul 2>&1
REM Push the blog to GitHub.
REM   attempt 1: direct (explicitly clearing every proxy setting)
REM   attempt 2: via local proxy 127.0.0.1:7897 (Clash Verge)
REM   attempt 3: direct again
REM GitHub access is flaky here: direct can be blocked, proxy can drop mid-handshake.
REM A retry usually fixes it, so no config change is needed.

cd /d "%~dp0"
setlocal
set BRANCH=main
set DIRECT=-c http.proxy= -c https.proxy= -c http.https://github.com.proxy=
set VIA_PROXY=-c http.proxy=http://127.0.0.1:7897 -c https.proxy=http://127.0.0.1:7897 -c http.https://github.com.proxy=http://127.0.0.1:7897

set DIRTY=0
for /f "delims=" %%i in ('git status --porcelain') do set DIRTY=1
if "%DIRTY%"=="1" (
  echo WARNING: uncommitted changes found. They will NOT be pushed.
  echo         Use publish.cmd instead if you want them committed.
  echo.
)

echo [1/3] direct connection ...
git %DIRECT% push origin %BRANCH%
if not errorlevel 1 goto ok

echo.
echo [2/3] via local proxy 127.0.0.1:7897 ...
git %VIA_PROXY% push origin %BRANCH%
if not errorlevel 1 goto ok

echo.
echo [3/3] direct connection, one more try ...
git %DIRECT% push origin %BRANCH%
if not errorlevel 1 goto ok

echo.
echo FAILED: all three attempts failed.
echo   - if the proxy is not running, that is fine, direct should still work
echo   - check the proxy port: netstat -ano ^| findstr 7897
exit /b 1

:ok
echo.
echo Pushed. GitHub Actions will rebuild the site in about a minute.
endlocal

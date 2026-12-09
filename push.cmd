@echo off
REM Push the blog to GitHub, trying direct first and falling back to the
REM local proxy (Clash Verge default 127.0.0.1:7897).
REM Both routes can fail transiently (TLS EOF / connect timeout), so we retry.

cd /d "%~dp0"
setlocal
set BRANCH=main

set DIRTY=0
for /f "delims=" %%i in ('git status --porcelain') do set DIRTY=1
if "%DIRTY%"=="1" (
  echo WARNING: uncommitted changes found. They will NOT be pushed.
  echo         Use publish.cmd instead if you want them committed.
  echo.
)

echo [1/3] direct connection ...
git -c http.proxy= -c https.proxy= push origin %BRANCH%
if not errorlevel 1 goto ok

echo.
echo [2/3] via local proxy 127.0.0.1:7897 ...
git -c http.proxy=http://127.0.0.1:7897 -c https.proxy=http://127.0.0.1:7897 push origin %BRANCH%
if not errorlevel 1 goto ok

echo.
echo [3/3] direct connection, one more try ...
git -c http.proxy= -c https.proxy= push origin %BRANCH%
if not errorlevel 1 goto ok

echo.
echo FAILED: all three attempts failed.
echo   - is the proxy running? check the port: netstat -ano ^| findstr 7897
echo   - if the proxy port changed, edit this file
exit /b 1

:ok
echo.
echo Pushed. GitHub Actions will rebuild the site in about a minute.
endlocal

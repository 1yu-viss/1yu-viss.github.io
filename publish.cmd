@echo off
REM Use UTF-8 so Chinese commit messages display correctly in the console.
chcp 65001 >nul 2>&1
REM Publish the blog: stage everything, commit, then push.
REM
REM   publish.cmd                -> commit message "update: <date time>", then waits for a key
REM   publish.cmd "post: title"  -> custom commit message, closes immediately
REM
REM Double-click friendly: the window stays open so you can read the result.

cd /d "%~dp0"
setlocal

if "%~1"=="" (
  set MSG=update: %date% %time%
  set WAIT=1
) else (
  set MSG=%~1
  set WAIT=0
)

echo === Publish blog ===
git add -A
git diff --cached --quiet
if errorlevel 1 goto commit
echo Nothing changed, skip commit.
goto push

:commit
echo Committing: %MSG%
git commit -q -m "%MSG%"
if errorlevel 1 (
  echo FAILED: git commit failed.
  if "%WAIT%"=="1" pause
  exit /b 1
)

:push
call "%~dp0push.cmd"
if errorlevel 1 (
  echo.
  echo Publish FAILED, see messages above.
) else (
  echo.
  echo Done. Site updates on GitHub in about a minute.
)
if "%WAIT%"=="1" pause
endlocal

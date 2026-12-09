@echo off
REM Publish the blog: stage everything, commit, then push.
REM
REM   publish.cmd                -> commit message "update: <date time>"
REM   publish.cmd "post: 新文章"  -> custom commit message

cd /d "%~dp0"
setlocal

if "%~1"=="" (
  set MSG=update: %date% %time%
) else (
  set MSG=%~1
)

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
  exit /b 1
)

:push
call "%~dp0push.cmd"
endlocal

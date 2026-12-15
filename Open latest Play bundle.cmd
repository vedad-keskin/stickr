@echo off
if exist "%~dp0build\app\outputs\bundle\release\app-release.aab" (
    explorer.exe /select,"%~dp0build\app\outputs\bundle\release\app-release.aab"
    exit /b
)
for /f "delims=" %%F in ('dir /b /a-d /o-d "%~dp0output\google-play\*.aab" 2^>nul') do (
    explorer.exe /select,"%~dp0output\google-play\%%F"
    exit /b
)
echo No bundle found. Ask Codex to follow RELEASE.md.
pause

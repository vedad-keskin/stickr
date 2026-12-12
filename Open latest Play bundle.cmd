@echo off
for /f "delims=" %%F in ('dir /b /a-d /o-d "%~dp0output\google-play\*.aab" 2^>nul') do (
    explorer.exe /select,"%~dp0output\google-play\%%F"
    exit /b
)
echo No exported bundle found. Ask Codex to follow docs\google-play-release.md.
pause

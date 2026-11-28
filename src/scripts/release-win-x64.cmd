@echo off
setlocal
cd /d "%~dp0"
for %%I in (..\..\.) do set "ProjectName=%%~nI"

rem Validate all native inputs before replacing the previous release.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0native-codecs.ps1" -RuntimeIdentifier win-x64 -Action Validate -SourceDirectory "..\publish\win-x64" || exit /b 1
if not exist "..\publish\win-x64\%ProjectName%.dll" exit /b 1

mkdir ..\release\win-x64\obs-plugins\64bit 2>nul
mkdir ..\release\win-x64\data\obs-plugins\%ProjectName%\locale 2>nul
del /F /S /Q ..\release\win-x64\obs-plugins\64bit\*
del /F /S /Q ..\release\win-x64\data\obs-plugins\%ProjectName%\locale\*
copy /Y ..\publish\win-x64\* ..\release\win-x64\obs-plugins\64bit\ || exit /b 1
copy /Y ..\locale\* ..\release\win-x64\data\obs-plugins\%ProjectName%\locale\ || exit /b 1

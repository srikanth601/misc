@echo off
setlocal EnableDelayedExpansion

:: Define the base name for the ZIP files
set "BASE_NAME=Ziply"

:: Initialize latest version tokens
set "LATEST_MAJOR=0"
set "LATEST_MINOR=0"
set "LATEST_BUILD=0"
set "LATEST_REVISION=0"
set "foundZip=0"

:: Loop through existing Ziply_*.zip files to find the highest version
for %%F in (%BASE_NAME%_*.zip) do (
    set "FILENAME=%%~nF"
    set "VERSION=!FILENAME:%BASE_NAME%_=!"
    for /f "tokens=1-4 delims=." %%a in ("!VERSION!") do (
        set "major=%%a"
        set "minor=%%b"
        set "build=%%c"
        set "revision=%%d"
        
        :: If this is the first file found, initialize the latest version
        if !foundZip! EQU 0 (
            set "LATEST_MAJOR=!major!"
            set "LATEST_MINOR=!minor!"
            set "LATEST_BUILD=!build!"
            set "LATEST_REVISION=!revision!"
            set "foundZip=1"
        ) else (
            :: Compare version numbers in order: major > minor > build > revision
            if !major! GTR !LATEST_MAJOR! (
                set "LATEST_MAJOR=!major!"
                set "LATEST_MINOR=!minor!"
                set "LATEST_BUILD=!build!"
                set "LATEST_REVISION=!revision!"
            ) else if !major! EQU !LATEST_MAJOR! (
                if !minor! GTR !LATEST_MINOR! (
                    set "LATEST_MAJOR=!major!"
                    set "LATEST_MINOR=!minor!"
                    set "LATEST_BUILD=!build!"
                    set "LATEST_REVISION=!revision!"
                ) else if !minor! EQU !LATEST_MINOR! (
                    if !build! GTR !LATEST_BUILD! (
                        set "LATEST_MAJOR=!major!"
                        set "LATEST_MINOR=!minor!"
                        set "LATEST_BUILD=!build!"
                        set "LATEST_REVISION=!revision!"
                    ) else if !build! EQU !LATEST_BUILD! (
                        if !revision! GTR !LATEST_REVISION! (
                            set "LATEST_MAJOR=!major!"
                            set "LATEST_MINOR=!minor!"
                            set "LATEST_BUILD=!build!"
                            set "LATEST_REVISION=!revision!"
                        )
                    )
                )
            )
        )
    )
)

:: If no zip file was found, set a default version (adjust these defaults if needed)
if %foundZip% EQU 0 (
    set "LATEST_MAJOR=6"
    set "LATEST_MINOR=1"
    set "LATEST_BUILD=3"
    set "LATEST_REVISION=0"
)

:: Determine the new version based on the following rules:
:: - If revision is less than 9, increment revision.
:: - If revision equals 9, then reset revision to 0 and increment build.
:: - If revision equals 9 and build equals 9, then reset build and revision to 0 and increment minor.
set "NEW_MAJOR=%LATEST_MAJOR%"
set "NEW_MINOR=%LATEST_MINOR%"
set "NEW_BUILD=%LATEST_BUILD%"
set /a NEW_REVISION = LATEST_REVISION + 1

if %LATEST_REVISION% EQU 9 (
    set "NEW_REVISION=0"
    set /a NEW_BUILD = LATEST_BUILD + 1
    if %LATEST_BUILD% EQU 9 (
         set "NEW_BUILD=0"
         set /a NEW_MINOR = LATEST_MINOR + 1
    )
)

set "NEW_VERSION=%NEW_MAJOR%.%NEW_MINOR%.%NEW_BUILD%.%NEW_REVISION%"
set "NEW_ZIP=%BASE_NAME%_%NEW_VERSION%.zip"

:: Define the path to WinRAR (update this path if needed)
set "WINRAR_PATH=C:\Program Files\WinRAR\WinRAR.exe"

:: If a zip with the new name already exists, delete it to enable overwriting
if exist "!NEW_ZIP!" (
    del /f /q "!NEW_ZIP!"
)

:: Create the new zip file using WinRAR with default settings, including subdirectories (-r)
"%WINRAR_PATH%" a -r "!NEW_ZIP!" "Ziply_PROGECAD_RELEASE"

echo Created "!NEW_ZIP!"
pause

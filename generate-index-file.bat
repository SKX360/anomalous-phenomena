@echo off
setlocal enabledelayedexpansion

set "RootFolder=%~1"
if "%RootFolder%"=="" set "RootFolder=%CD%"

if not exist "%RootFolder%\" (
    echo The specified path "%RootFolder%" does not exist or is not a directory.
    exit /b 1
)

set "OutputFile=%RootFolder%\index.txt"
set "LatexFile=%RootFolder%\index.tex"
set "HtmlFile=%RootFolder%\index.html"

pushd "%RootFolder%"

rem Generate index.txt with plain relative paths (including .tex, using \)
(
    for /r %%F in (*.*) do (
        set "FullPath=%%~fF"
        set "RelativePath=!FullPath:%RootFolder%\=!"
        echo !RelativePath!
    )
) > "%OutputFile%"

rem Generate index.tex with \input{} lines (without .tex, using /)
(
    for /r %%F in (*.tex) do (
        set "FullPath=%%~fF"
        set "RelativePath=!FullPath:%RootFolder%\=!"
        set "RelativePath=!RelativePath:.tex=!"
        set "LatexPath=!RelativePath!"
        set "LatexPath=!LatexPath:\=/!"
        if /i not "!RelativePath!"=="index" (
            echo \input{!LatexPath!}
        )
    )
) > "%LatexFile%"

rem Generate index.html with flat folder headers and file lists
(
    echo ^<!DOCTYPE html^>
    echo ^<html lang="en"^>
    echo ^<head^>
    echo   ^<meta charset="UTF-8"^>
    echo   ^<meta name="viewport" content="width=device-width, initial-scale=1.0"^>
    echo   ^<title^>Repository Index^</title^>
    echo   ^<style^>
    echo     body { font-family: system-ui, -apple-system, sans-serif; line-height: 1.6; max-width: 850px; margin: 2rem auto; padding: 0 1.5rem; color: #1f2328; }
    echo     h1 { font-size: 2rem; font-weight: 800; border-bottom: 2px solid #d0d7de; padding-bottom: 0.4rem; }
    echo     h2 { font-size: 1.35rem; font-weight: 700; margin-top: 1.75rem; margin-bottom: 0.5rem; color: #0969da; }
    echo     ul { margin-top: 0.25rem; padding-left: 1.5rem; }
    echo     li { margin: 0.25rem 0; }
    echo     a { color: #1f2328; text-decoration: none; }
    echo     a:hover { text-decoration: underline; color: #0969da; }
    echo   ^</style^>
    echo ^</head^>
    echo ^<body^>
    echo   ^<h1^>^<strong^>Project Files^</strong^>^</h1^>

    rem 1. List files in the root folder first
    set "HasRootFiles="
    for %%F in (*.*) do (
        if /i not "%%~nxF"=="index.html" if /i not "%%~nxF"=="index.txt" if /i not "%%~nxF"=="index.tex" if /i not "%%~xF"==".bat" (
            if not defined HasRootFiles (
                echo   ^<h2^>^<strong^>Root Folder^</strong^>^</h2^>
                echo   ^<ul^>
                set "HasRootFiles=1"
            )
            echo     ^<li^>^<a href="%%~nxF"^>%%~nxF^</a^>^</li^>
        )
    )
    if defined HasRootFiles echo   ^</ul^>

    rem 2. Loop through every subfolder in a flat list (skipping .git)
    for /d /r %%D in (*) do (
        set "FullDir=%%~fD"
        set "RelDir=!FullDir:%RootFolder%\=!"
        echo "!RelDir!" | findstr /i "\\.git \.git" >nul
        if errorlevel 1 (
            set "HasFiles="
            for %%F in ("%%~fD\*.*") do (
                if not defined HasFiles (
                    set "WebDir=!RelDir:\=/!"
                    echo   ^<h2^>^<strong^>!WebDir!^</strong^>^</h2^>
                    echo   ^<ul^>
                    set "HasFiles=1"
                )
                set "WebDir=!RelDir:\=/!"
                echo     ^<li^>^<a href="!WebDir!/%%~nxF"^>%%~nxF^</a^>^</li^>
            )
            if defined HasFiles echo   ^</ul^>
        )
    )

    echo ^</body^>
    echo ^</html^>
) > "%HtmlFile%"

popd

echo Contents of %HtmlFile%:
type "%HtmlFile%"

endlocal

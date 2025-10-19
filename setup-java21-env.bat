@echo off
title Java 21 Environment Setup
echo ========================================
echo   Java 21 Environment Setup for Spring Boot
echo ========================================
echo.
echo This will set JAVA_HOME permanently for your system.
echo You'll need to run this as Administrator.
echo.
echo Current JAVA_HOME: %JAVA_HOME%
echo.

REM Try to auto-detect Java 21 installation
echo Searching for Java 21 installation...
set "FOUND_JDK="

REM Check common Java 21 install locations
for %%P in (
    "C:\Program Files\Eclipse Adoptium\jdk-21"
    "C:\Program Files\Eclipse Adoptium\jdk-21.0.1"
    "C:\Program Files\Eclipse Adoptium\jdk-21.0.2"
    "C:\Program Files\Java\jdk-21"
    "C:\Program Files\Java\jdk-21.0.1"
    "C:\Program Files\Java\jdk-21.0.2"
) do (
    if exist %%P (
        echo Found Java 21 at: %%P
        set "FOUND_JDK=%%P"
        goto :FOUND
    )
)

:MANUAL_ENTRY
echo Java 21 was not automatically found.
echo.
echo Please make sure you have downloaded and installed Java 21 JDK from:
echo https://adoptium.net/temurin/releases/?version=21
echo.
echo After installation, enter the JDK path below (e.g., C:\Program Files\Java\jdk-21.0.2):
set /p JDK_PATH="Enter Java 21 JDK Path: "
goto :CONTINUE

:FOUND
echo.
echo Would you like to use the detected Java 21 installation? [Y/N]
set /p USE_DETECTED="Choice: "
if /i "%USE_DETECTED%"=="Y" (
    set "JDK_PATH=%FOUND_JDK%"
) else (
    goto :MANUAL_ENTRY
)

:CONTINUE
echo.
echo Target JAVA_HOME will be: %JDK_PATH%
echo.
pause

REM Check if running as administrator
net session >nul 2>&1
if %errorLevel% == 0 (
    echo Running as Administrator... ✓
    echo.
    
    REM Check if the path exists
    if exist "%JDK_PATH%" (
        echo JDK path verified... ✓
        echo.
    
        REM Set JAVA_HOME permanently
        echo Setting JAVA_HOME permanently...
        setx JAVA_HOME "%JDK_PATH%" /M
        
        echo.
        echo Setting up PATH to include Java 21...
        
        REM Add JAVA_HOME\bin to PATH if not already present
        echo Updating system PATH to include Java 21...
        powershell -Command "$path = [Environment]::GetEnvironmentVariable('PATH', 'Machine'); $javaPath = '%JDK_PATH%\bin'; if($path -notlike '*' + $javaPath + '*') { [Environment]::SetEnvironmentVariable('PATH', $path + ';' + $javaPath, 'Machine'); Write-Host 'Added Java 21 to PATH' } else { Write-Host 'Java 21 path already exists in PATH' }"
        
        echo.
        echo ✓ JAVA_HOME set permanently!
        echo ✓ PATH updated to include Java 21!
        echo ✓ Restart your terminal/VS Code to use the new settings.
    ) else (
        echo ERROR: The specified JDK path does not exist!
        echo Please run the script again with a valid path.
    )
) else (
    echo ERROR: This script must be run as Administrator!
    echo Right-click on this file and select "Run as administrator"
)

echo.
echo Press any key to exit...
pause > nul
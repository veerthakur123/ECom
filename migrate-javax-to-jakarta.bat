@echo off
title Java EE to Jakarta EE Migration Helper
echo ========================================
echo  Java EE to Jakarta EE Migration Helper
echo ========================================
echo.
echo This script will help migrate your Java EE (javax.*) imports to Jakarta EE (jakarta.*) imports
echo as required for Spring Boot 3.x and Java 21.
echo.
echo IMPORTANT: Make sure you have backed up your code before proceeding!
echo.
echo Press any key to start the migration...
pause > nul

cd /d "%~dp0"

echo.
echo Step 1: Finding all Java files containing javax imports...
echo.

set "JAVA_FILES_LIST=java_files_list.txt"

REM Enable delayed expansion for variables inside loops
setlocal EnableDelayedExpansion

dir /b /s src\main\java\*.java > %JAVA_FILES_LIST%

echo Found Java files that may need migration. Processing...
echo.

echo Step 2: Converting javax.* to jakarta.* in all Java files...
echo.

set "COUNT=0"
set "CHANGED=0"

for /f "tokens=*" %%a in (%JAVA_FILES_LIST%) do (
    echo Processing: %%a
    
    REM Check if file contains javax imports that need to be converted
    findstr /m "javax\.persistence\. javax\.validation\. javax\.annotation\. javax\.servlet\." "%%a" > nul
    if !errorlevel! equ 0 (
        echo - Converting javax to jakarta...
        powershell -Command "(Get-Content '%%a') -replace 'javax\.persistence\.', 'jakarta.persistence.' -replace 'javax\.validation\.', 'jakarta.validation.' -replace 'javax\.annotation\.', 'jakarta.annotation.' -replace 'javax\.servlet\.', 'jakarta.servlet.' -replace 'import javax.persistence.*;', 'import jakarta.persistence.*;' | Set-Content '%%a'"
        set /a "CHANGED+=1"
    ) else (
        echo - No javax imports found.
    )
    
    set /a "COUNT+=1"
)

echo.
echo ========================================
echo Migration completed!
echo Processed %COUNT% Java files
echo Updated %CHANGED% files with javax to jakarta conversions
echo ========================================
echo.
echo Next steps:
echo 1. Run the application to check for any remaining issues
echo 2. Update any Spring Security configurations if needed
echo 3. Test the application thoroughly
echo.

del %JAVA_FILES_LIST%

echo Press any key to exit...
pause > nul
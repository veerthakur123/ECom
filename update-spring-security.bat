@echo off
title Spring Boot 3 Configuration Update
echo ========================================
echo  Spring Security Configuration Update
echo ========================================
echo.
echo This script will update your Spring Security configuration for Spring Boot 3.x
echo.

echo IMPORTANT: Make sure you have backed up your code before proceeding!
echo.
echo Press any key to start the update...
pause > nul

cd /d "%~dp0"

echo.
echo Updating Spring Security configuration...
echo.

if exist "src\main\java\com\ecom\crud\config\SecurityConfig.java" (
    echo Backing up current SecurityConfig.java...
    copy "src\main\java\com\ecom\crud\config\SecurityConfig.java" "src\main\java\com\ecom\crud\config\SecurityConfig.java.bak"
    
    if exist "src\main\java\com\ecom\crud\config\SecurityConfig.java.updated" (
        echo Applying updated SecurityConfig.java...
        copy "src\main\java\com\ecom\crud\config\SecurityConfig.java.updated" "src\main\java\com\ecom\crud\config\SecurityConfig.java"
        echo Updated SecurityConfig.java successfully!
    ) else (
        echo ERROR: Updated SecurityConfig.java not found!
        echo Please make sure you have the updated file in the correct location.
    )
) else (
    echo ERROR: SecurityConfig.java not found!
    echo Please make sure your project structure is correct.
)

echo.
echo ========================================
echo Update completed!
echo ========================================
echo.

echo Press any key to exit...
pause > nul
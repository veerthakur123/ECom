@echo off
title Java Environment Check
echo ========================================
echo   Java Environment Verification
echo ========================================
echo.

REM Check Java version
echo Checking Java version...
java -version

echo.
echo ========================================
echo Checking JAVA_HOME...
echo ========================================
echo JAVA_HOME=%JAVA_HOME%

echo.
echo ========================================
echo Checking Java executable in PATH...
echo ========================================
where java

echo.
echo Press any key to exit...
pause > nul
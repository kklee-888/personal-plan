@echo off
setlocal

echo ============================================
echo Android Keystore Generator
echo ============================================
echo.

REM Get user input
set /p STORE_PASS="Enter keystore password: "
set /p KEY_PASS="Enter key password (or press Enter to use same as keystore): "
if "%KEY_PASS%"=="" set KEY_PASS=%STORE_PASS%

set /p DNAME_CN="Enter your name: "
set /p DNAME_L="Enter your city: "
set /p DNAME_ST="Enter your state/province: "
set /p DNAME_C="Enter country code (e.g., US, UK, SG): "

echo.
echo Generating keystore with the following information:
echo Name: %DNAME_CN%
echo City: %DNAME_L%
echo State: %DNAME_ST%
echo Country: %DNAME_C%
echo.

REM Generate keystore
"C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v ^
  -keystore upload-keystore.jks ^
  -storetype JKS ^
  -keyalg RSA ^
  -keysize 2048 ^
  -validity 10000 ^
  -alias upload ^
  -storepass "%STORE_PASS%" ^
  -keypass "%KEY_PASS%" ^
  -dname "CN=%DNAME_CN%, L=%DNAME_L%, ST=%DNAME_ST%, C=%DNAME_C%"

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ============================================
    echo SUCCESS! Keystore created successfully!
    echo ============================================
    echo.
    echo File: upload-keystore.jks
    echo.
    echo IMPORTANT: Save these passwords securely:
    echo Keystore password: %STORE_PASS%
    echo Key password: %KEY_PASS%
    echo.
    echo Creating key.properties file...
    
    REM Create key.properties file
    (
        echo storePassword=%STORE_PASS%
        echo keyPassword=%KEY_PASS%
        echo keyAlias=upload
        echo storeFile=app/upload-keystore.jks
    ) > ..\key.properties
    
    echo.
    echo key.properties file created at: android\key.properties
    echo.
) else (
    echo.
    echo ERROR: Failed to create keystore
    echo.
)

pause

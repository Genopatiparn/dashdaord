@echo off
echo ================================
echo   Flutter Dashboard App  
echo   Monthly Revenue/Expense Tracker
echo ================================
echo.
cd /d "c:\Users\GENO\dashboard1\flutter_application_1"
echo Current directory: %CD%
echo.
echo Starting app on Chrome with hot reload...
echo Open: http://localhost:8080
echo.
flutter run -d chrome --web-port 8080 --hot
echo.
echo App stopped.
pause
@echo off
echo Checking API Connection...
echo.

echo Testing Summary API:
curl -X GET "http://192.168.2.48:3000/api/dashboard/summary" -H "Content-Type: application/json" --connect-timeout 10
echo.
echo.

echo Testing Shops API:
curl -X GET "http://192.168.2.48:3000/api/dashboard/shops?page=1&pagesize=3" -H "Content-Type: application/json" --connect-timeout 10
echo.
echo.

echo Test completed!
pause
@echo off
echo Starting Flutter application...
cd flutter_application_1
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080
pause
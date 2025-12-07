@echo off
echo Installing dependencies...
call flutter pub get

echo.
echo Generating code files...
call flutter pub run build_runner build --delete-conflicting-outputs

echo.
echo Build complete! You can now run: flutter run -d chrome


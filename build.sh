#!/bin/bash

echo "Installing dependencies..."
flutter pub get

echo ""
echo "Generating code files..."
flutter pub run build_runner build --delete-conflicting-outputs

echo ""
echo "Build complete! You can now run: flutter run -d chrome"


#!/bin/bash

set -e

PLATFORM=$1

if [ -z "$PLATFORM" ]; then
  echo "Usage: ./deploy.sh <android|ios>"
  exit 1
fi

if [ "$PLATFORM" == "android" ]; then
  echo "Building and deploying Android app..."
  nx run quest.ph-flutter-app:build-apk
  echo "Android deployment finished."
elif [ "$PLATFORM" == "ios" ]; then
  echo "Building and deploying iOS app..."
  nx run quest.ph-flutter-app:build-ios
  firebase appdistribution:distribute build/ios/ipa/*.ipa \
      --app 1:342229165224:ios:1771d38e3f1c964c844e9d \
      --release-notes "Latest release" \
      --testers "sogekingu1@gmail.com"
  echo "iOS deployment finished."
else
  echo "Invalid platform: $PLATFORM"
  exit 1
fi

#!/bin/sh
set -eu

cd "$(dirname "$0")"

if ! command -v xcodegen >/dev/null 2>&1; then
    echo "xcodegen is required: brew install xcodegen" >&2
    exit 1
fi

xcodegen generate
rm -rf build/MCClock.xcarchive build/Payload build/MCClock-unsigned.ipa
xcodebuild \
    -project MCClock.xcodeproj \
    -scheme MCClock \
    -configuration Release \
    -destination 'generic/platform=iOS' \
    -archivePath build/MCClock.xcarchive \
    archive \
    CODE_SIGNING_ALLOWED=NO

mkdir -p build/Payload
cp -R build/MCClock.xcarchive/Products/Applications/MCClock.app build/Payload/MCClock.app
(
    cd build
    zip -qry MCClock-unsigned.ipa Payload
)

echo "Wrote ios/build/MCClock-unsigned.ipa"

#!/bin/bash
# Builds the App Store package of Socius. Run on a Mac, in the project folder:
#
#   export TEAM_ID=XXXXXXXXXX            # Apple Developer > Membership
#   export REVENUECAT_IOS_KEY=appl_...   # the public iOS key
#   export SUPPORT_EMAIL=...             # shown in Settings
#   tool/ios_release.sh
#
# The package is then in build/ios/ipa/, to be sent with Apple's Transporter.
set -euo pipefail
cd "$(dirname "$0")/.."

fail() { echo "STOP: $*" >&2; exit 1; }

[ "$(uname)" = Darwin ] || fail "this needs a Mac"
: "${TEAM_ID:?STOP: TEAM_ID is not set}"
: "${REVENUECAT_IOS_KEY:?STOP: REVENUECAT_IOS_KEY is not set}"
: "${SUPPORT_EMAIL:?STOP: SUPPORT_EMAIL is not set}"
case "$REVENUECAT_IOS_KEY" in
  appl_*) ;;
  *) fail "REVENUECAT_IOS_KEY must be the public key, which starts with appl_" ;;
esac
SERVER="${ASSISTANT_BASE_URL:-https://onestudy.id.vn/companion}"

sdk="$(xcrun --sdk iphoneos --show-sdk-version)"
echo "iOS SDK $sdk"
# The shield uses what came with 26.5.
[ "$(printf '%s\n26.5\n' "$sdk" | sort -V | head -1)" = 26.5 ] ||
  fail "Xcode with the iOS 26.5 SDK or later is needed"

# A reviewer opens these pages.
for page in terms privacy support; do
  text="$(curl -fsSL "$SERVER/$page")" || fail "$SERVER/$page does not open"
  case "$text" in
    *"to be added before release"*)
      fail "$SERVER/$page has no contact address: set COMPANION_CONTACT_EMAIL on the server" ;;
  esac
done

flutter pub get
flutter analyze --no-pub
flutter test --no-pub

mkdir -p build
cat > build/ExportOptions.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key>
	<string>app-store-connect</string>
	<key>teamID</key>
	<string>$TEAM_ID</string>
	<key>signingStyle</key>
	<string>automatic</string>
	<key>uploadSymbols</key>
	<true/>
</dict>
</plist>
PLIST

# Flutter hands what begins with FLUTTER_XCODE_ to Xcode as a setting.
export FLUTTER_XCODE_DEVELOPMENT_TEAM="$TEAM_ID"
flutter build ipa --release --no-pub \
  --export-options-plist=build/ExportOptions.plist \
  --dart-define=REVENUECAT_IOS_KEY="$REVENUECAT_IOS_KEY" \
  --dart-define=ASSISTANT_BASE_URL="$SERVER" \
  --dart-define=SUPPORT_EMAIL="$SUPPORT_EMAIL"

ls -lh build/ios/ipa/*.ipa

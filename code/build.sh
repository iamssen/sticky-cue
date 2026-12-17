#!/bin/bash
# Sticky Cue.app(편집 앱 + 위젯 extension)을 저장소 루트의 dist/에 만듭니다. Xcode 프로젝트 없이 swiftc로 빌드합니다.
#   code/build.sh            빌드만
#   code/build.sh --install  빌드 후 ~/Applications/Sticky Cue.app에 덮어써 설치
set -euo pipefail
cd "$(dirname "$0")"
case "${1:-}" in
  ""|--install) ;;
  *) echo "사용법: $0 [--install]" >&2; exit 2 ;;
esac

if ! xcrun --find swiftc >/dev/null 2>&1; then
  echo "Xcode 또는 Command Line Tools가 필요합니다: xcode-select --install" >&2
  exit 1
fi

# 개인 키가 있는 Apple Development 인증서만 씁니다. 위젯과 App Group은 ad-hoc 서명으로는 동작하지 않습니다.
identities=$(security find-identity -v -p codesigning | awk '$3 == "\"Apple" && $4 == "Development:" {print $2}')
signing_identity=${STICKYCUE_SIGNING_IDENTITY:-$identities}
if [[ -z "$signing_identity" ]]; then
  echo "키체인에 유효한 Apple Development 서명 인증서가 없습니다." >&2
  exit 1
fi
if [[ "$signing_identity" == *$'\n'* ]] || ! grep -Fxq -- "$signing_identity" <<< "$identities"; then
  echo "사용할 Apple Development 인증서 지문을 STICKYCUE_SIGNING_IDENTITY로 지정해 주세요." >&2
  exit 1
fi
# App Group 이름에는 인증서의 Team ID(OU)를 붙입니다. Team ID로 시작하는 App Group은 macOS에서 provisioning profile이 필요 없습니다.
team_id=$(security find-certificate -a -Z -p 2>/dev/null | awk -v sha="$signing_identity" '
  /^SHA-1 hash:/ { keep = ($3 == sha) } keep { print } /-----END CERTIFICATE-----/ { keep = 0 }' \
  | sed -n '/-----BEGIN/,/-----END/p' | openssl x509 -noout -subject 2>/dev/null | sed -n 's/.*OU *= *\([A-Z0-9]*\).*/\1/p')
if [[ -z "$team_id" ]]; then
  echo "서명 인증서에서 Team ID를 읽지 못했습니다." >&2
  exit 1
fi
app_group="$team_id.stickycue"

rm -rf build
mkdir -p build/composer
export CLANG_MODULE_CACHE_PATH="$PWD/build/module-cache"
target=arm64-apple-macos26.0
xcrun swiftc -parse-as-library -O -swift-version 5 -target "$target" \
  shared/*.swift app/*.swift -o build/StickyCue
# 위젯은 Xcode처럼 시작 함수를 _NSExtensionMain으로 링크해야 합니다. 빠지면 실행 즉시 죽고 위젯 갤러리에 나오지 않습니다.
xcrun swiftc -parse-as-library -O -swift-version 5 -target "$target" -application-extension \
  -Xlinker -e -Xlinker _NSExtensionMain \
  shared/*.swift widget/*.swift -o build/StickyCueWidget

if ! xcrun --find actool >/dev/null 2>&1; then
  echo "Icon Composer 아이콘 빌드에는 Xcode 26 이상의 actool이 필요합니다." >&2
  exit 1
fi
xcrun actool "$PWD/icon/StickyCue.icon" --compile "$PWD/build/composer" --app-icon StickyCue \
  --platform macosx --minimum-deployment-target 26.0 --target-device mac \
  --output-partial-info-plist "$PWD/build/composer-info.plist" --errors >/dev/null

# 번들은 build/stage에 새로 조립한 뒤 dist/에 덮어씁니다.
stage="$PWD/build/stage/Sticky Cue.app"
widget="$stage/Contents/PlugIns/StickyCueWidget.appex"
mkdir -p "$stage/Contents/MacOS" "$stage/Contents/Resources" "$widget/Contents/MacOS"
cp build/StickyCue "$stage/Contents/MacOS/StickyCue"
cp build/StickyCueWidget "$widget/Contents/MacOS/StickyCueWidget"
cp build/composer/Assets.car build/composer/StickyCue.icns "$stage/Contents/Resources/"
cp Info.plist "$stage/Contents/Info.plist"
cp Widget-Info.plist "$widget/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Merge build/composer-info.plist" "$stage/Contents/Info.plist"
sdk_version=$(xcrun --show-sdk-version)
sdk_build=$(xcrun --show-sdk-build-version)
for plist in "$stage/Contents/Info.plist" "$widget/Contents/Info.plist"; do
  /usr/libexec/PlistBuddy \
    -c "Set :StickyCueAppGroup $app_group" \
    -c "Add :CFBundleSupportedPlatforms array" -c "Add :CFBundleSupportedPlatforms:0 string MacOSX" \
    -c "Add :DTPlatformName string macosx" -c "Add :DTPlatformVersion string $sdk_version" \
    -c "Add :DTSDKName string macosx$sdk_version" -c "Add :DTSDKBuild string $sdk_build" \
    "$plist"
  plutil -lint -s "$plist"
done
sed "s/APP_GROUP/$app_group/" Widget.entitlements > build/Widget.entitlements
sed "s/APP_GROUP/$app_group/" App.entitlements > build/App.entitlements
codesign --force --sign "$signing_identity" --entitlements build/Widget.entitlements "$widget"
codesign --force --sign "$signing_identity" --entitlements build/App.entitlements "$stage"
codesign --verify --strict --deep "$stage"

# 설치된 번들을 지웠다가 다시 만들면 바탕화면에 올린 위젯이 사라지므로, 같은 자리에 덮어씁니다.
place() {
  mkdir -p "$1"
  rsync -a --delete "$stage/" "$1/"
  # 이전 바이너리로 떠 있는 위젯 프로세스가 남으면 새 timeline을 만들지 못하므로 종료합니다. 시스템이 새로 띄웁니다.
  pkill -f "$1/Contents/PlugIns/StickyCueWidget.appex/" 2>/dev/null || true
}
app="$(cd .. && pwd)/dist/Sticky Cue.app"
place "$app"
echo "생성 완료: $app"

if [[ "${1:-}" == "--install" ]]; then
  destination="$HOME/Applications/Sticky Cue.app"
  if pgrep -xq StickyCue; then
    echo "실행 중인 Sticky Cue를 종료한 뒤 다시 실행해 주세요." >&2
    exit 1
  fi
  place "$destination"
  echo "설치 완료: $destination"
fi

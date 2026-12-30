#!/bin/zsh
set -eu

project="${0:A:h:h}"
source_image="$project/Resources/AppIcon.png"
output_dir="${1:-$project/dist}"
mkdir -p "$output_dir"
output_dir="${output_dir:A}"
version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$project/Resources/Info.plist")"
minimum_macos="$(/usr/libexec/PlistBuddy -c 'Print :LSMinimumSystemVersion' "$project/Resources/Info.plist")"
zip="$output_dir/Tsuzuri-$version.zip"
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
app_name="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleName' "$project/Resources/Info.plist")"
bundle="$stage/$app_name.app"
iconset="$stage/AppIcon.iconset"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources/sane" "$iconset"

for size in 16 32 128 256 512; do
    sips -z "$size" "$size" "$source_image" --out "$iconset/icon_${size}x${size}.png" >/dev/null
    double=$((size * 2))
    sips -z "$double" "$double" "$source_image" --out "$iconset/icon_${size}x${size}@2x.png" >/dev/null
done

python3 - "$iconset" "$bundle/Contents/Resources/AppIcon.icns" <<'ICON'
from pathlib import Path
from struct import pack
import sys

source, output = map(Path, sys.argv[1:])
representations = [
    (b"icp4", 16, ""), (b"icp5", 32, ""), (b"ic07", 128, ""),
    (b"ic08", 256, ""), (b"ic09", 512, ""), (b"ic11", 16, "@2x"),
    (b"ic12", 32, "@2x"), (b"ic13", 128, "@2x"), (b"ic14", 256, "@2x"),
    (b"ic10", 512, "@2x"),
]
chunks = []
for kind, size, scale in representations:
    png = (source / f"icon_{size}x{size}{scale}.png").read_bytes()
    chunks.append(kind + pack(">I", len(png) + 8) + png)
payload = b"".join(chunks)
output.write_bytes(b"icns" + pack(">I", len(payload) + 8) + payload)
ICON
sips -g pixelWidth -g pixelHeight -g hasAlpha "$bundle/Contents/Resources/AppIcon.icns"
cp -X "$project/Resources/Info.plist" "$bundle/Contents/"
cp -X "$project/LICENSE" "$bundle/Contents/Resources/"
cp -X "$project"/Resources/sane/*.conf "$bundle/Contents/Resources/sane/"
swiftc -module-cache-path "$stage/module-cache" -target "arm64-apple-macos${minimum_macos}" -parse-as-library -O \
    "$project/Sources/ScanToShelf.swift" -o "$bundle/Contents/MacOS/iX110Scan"
sane_prefix="$(brew --prefix sane-backends)"
sane_library="$sane_prefix/lib/libsane.1.dylib"
button_monitor="$bundle/Contents/MacOS/ScanButtonMonitor"
clang -arch arm64 -mmacosx-version-min="$minimum_macos" -O2 -Wall -Wextra -Werror \
    -I"$sane_prefix/include" "$project/Sources/ScanButtonMonitor.c" "$sane_library" -o "$button_monitor"
sane_install_name="$(otool -D "$sane_library" | tail -n 1)"
if [[ "$sane_install_name" != "$sane_library" ]]; then
    install_name_tool -change "$sane_install_name" "$sane_library" "$button_monitor"
fi
codesign --force --sign - "$button_monitor"
codesign --force --sign - "$bundle"
codesign --verify --deep --strict "$bundle"
file "$bundle/Contents/Resources/AppIcon.icns"
ditto -c -k --norsrc --keepParent "$bundle" "$stage/Tsuzuri.zip"
unzip -tq "$stage/Tsuzuri.zip"
mv "$stage/Tsuzuri.zip" "$zip"
printf '%s\n' "$zip"

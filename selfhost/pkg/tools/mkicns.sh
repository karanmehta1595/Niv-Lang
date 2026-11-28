#!/bin/bash
# a.png -> a.icns for the app icon (Mac: sips + iconutil).  usage: mkicns.sh in.png out.icns
# Does nothing when out.icns exists and is not older than in.png.  Used by the ui package (appicon), at the first run / build.
in="$1"; out="$2"
[ -f "$in" ] || { echo "no such picture: $in"; exit 1; }
if [ -f "$out" ] && [ ! "$in" -nt "$out" ]; then exit 0; fi
command -v sips >/dev/null 2>&1 && command -v iconutil >/dev/null 2>&1 || { echo "sips / iconutil not found (they come with macOS)"; exit 1; }
tmp="$(mktemp -d "${TMPDIR:-/tmp}/niv-icon.XXXXXX")"; set="$tmp/i.iconset"; mkdir -p "$set"
for s in 16 32 128 256 512; do
  d=$((s * 2))
  sips -z $s $s "$in" --out "$set/icon_${s}x${s}.png" >/dev/null 2>&1 || { echo "sips could not read $in"; rm -rf "$tmp"; exit 1; }
  sips -z $d $d "$in" --out "$set/icon_${s}x${s}@2x.png" >/dev/null 2>&1 || { rm -rf "$tmp"; exit 1; }
done
iconutil -c icns "$set" -o "$out.tmp.icns" 2>/dev/null || { echo "iconutil could not make the icns (is the png square?)"; rm -rf "$tmp"; exit 1; }
mv "$out.tmp.icns" "$out"
rm -rf "$tmp"

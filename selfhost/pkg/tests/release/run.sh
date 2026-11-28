#!/bin/bash
# tests of `nivc release` (the .app bundle) and `nivc emit`.  usage: bash tests/release/run.sh   (result: ALL OK or the diff)
# WRITE=1 bash tests/release/run.sh   writes expected.txt.  Works on a Mac and on Linux (the Mac-only tools are skipped there:
# NIV_RELEASE_HOST=mac pretends to be a Mac for the layout, NIV_RELEASE_NOSIPS=1 makes the icon with the plain way on both).
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1 NIV_RELEASE_NOSIPS=1
T=$(mktemp -d)

# png SIZE FILE : a square plain png (python only for the test files)
png() {
python3 -I - "$1" "$2" <<'PY'
import sys, zlib, struct
n = int(sys.argv[1]); out = sys.argv[2]
def ch(t, d):
    c = struct.pack('>I', len(d)) + t + d
    return c + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
raw = b''.join(b'\x00' + b'\x20\x80\xe0' * n for _ in range(n))
open(out, 'wb').write(b'\x89PNG\r\n\x1a\n' + ch(b'IHDR', struct.pack('>IIBBBBB', n, n, 8, 2, 0, 0, 0)) + ch(b'IDAT', zlib.compress(raw)) + ch(b'IEND', b''))
PY
}

# pkg DIR NAME [extra pack.kind lines] : a tiny package that prints hello
pkg() {
  mkdir -p "$1/src"
  printf 'name = "%s"\nversion = "1.2.3"\nyear = "2026"\nedition = "2026"\n%s' "$2" "$3" > "$1/pack.kind"
  printf 'print("hello from %s")\n' "$2" > "$1/src/main.niv"
}

mkdir -p $T/work && cd $T/work
pkg demo Demo
mkdir -p demo/assets/appicon demo/assets/doctypes
echo "data" > demo/assets/data.txt
png 256 demo/assets/appicon/icon.png
png 128 demo/assets/doctypes/niv.png
cat > demo/release.kind <<'EOF'
# settings of the release
bundle_id = "com.nivos.demo"
display_name = "Demo App"
category = "public.app-category.developer-tools"
min_macos = "11.0"
copyright = "Karan & Co <2026>"
filetype = "niv | Niv file | assets/doctypes/niv.png | editor | com.nivos.niv.source"
filetype = "kind | Niv package | | viewer"
opens_any = "yes"
opens_folders = "yes"
EOF

{
  echo "== release outside a package"; mkdir empty; ( cd empty; $N release mac 2>&1; echo "exit $?" )
  echo "== help"; $N release --help 2>&1 | head -3
  echo "== release mac"; ( cd demo; NIV_RELEASE_HOST=mac $N release mac --no-dmg --no-sign 2>&1; echo "exit $?" )
  echo "-- files"; ( cd demo/target/release/App/Mac && find . -type f | sort )
  echo "-- Info.plist"; cat demo/target/release/App/Mac/Demo.app/Contents/Info.plist
  echo "-- program"; demo/target/release/App/Mac/Demo.app/Contents/MacOS/Demo
  echo "-- assets"; cat demo/target/release/App/Mac/Demo.app/Contents/Resources/assets/data.txt
  echo "-- icns header (AppIcon: png 256 -> ic08)"; head -c 12 demo/target/release/App/Mac/Demo.app/Contents/Resources/AppIcon.icns | od -An -tx1 | tr -d ' \n'; echo
  echo "-- icns size = png + 16"; a=$(wc -c < demo/target/release/App/Mac/Demo.app/Contents/Resources/AppIcon.icns); b=$(wc -c < demo/assets/appicon/icon.png); echo $((a - b))
  echo "-- icns doc type (png 128 -> ic07)"; head -c 12 demo/target/release/App/Mac/Demo.app/Contents/Resources/DocType_niv.icns | od -An -tx1 | tr -d ' \n'; echo
  echo "== release again: the old .app is kept in old/"
  ( cd demo; NIV_RELEASE_HOST=mac $N release mac --no-dmg --no-sign 2>&1; ls target/release/App/Mac; ls target/release/App/Mac/old | wc -l | tr -d ' ' )
  echo "== --no-archive: nothing new in old/"
  ( cd demo; NIV_RELEASE_HOST=mac $N release mac --no-dmg --no-sign --no-archive 2>&1; ls target/release/App/Mac/old | wc -l | tr -d ' ' )
  echo "== folder as a word, archive = no in release.kind"
  cp -R demo demo_b; printf 'archive = "no"\n' >> demo_b/release.kind; rm -rf demo_b/target
  NIV_RELEASE_HOST=mac $N release demo_b mac --no-dmg --no-sign 2>&1 | sed "s#$T#TMP#g"; NIV_RELEASE_HOST=mac $N release demo_b --no-dmg --no-sign 2>&1 | sed "s#$T#TMP#g"; ls demo_b/target/release/App/Mac

  echo "== no icon, no release.kind, name with _"
  pkg plain My_App; ( cd plain; NIV_RELEASE_HOST=mac $N release mac --no-dmg --no-sign 2>&1; grep -c CFBundleIconFile target/release/App/Mac/My_App.app/Contents/Info.plist; grep -o "niv.my-app" target/release/App/Mac/My_App.app/Contents/Info.plist; grep -c CFBundleDocumentTypes target/release/App/Mac/My_App.app/Contents/Info.plist )
  echo "== icon of a bad size (100 px) and a missing doc icon file"
  pkg badicon Bad; mkdir -p badicon/assets; png 100 badicon/assets/icon.png
  printf 'filetype = "xyz | Xyz file | assets/none.png | editor"\n' > badicon/release.kind
  ( cd badicon; NIV_RELEASE_HOST=mac $N release mac --no-dmg --no-sign 2>&1 | sed "s#$T#TMP#g"; ls target/release/App/Mac/Bad.app/Contents/Resources )
  echo "== a ready .icns is copied as it is"
  pkg ready Ready; mkdir -p ready/assets; printf 'icnsREADY' > ready/assets/AppIcon.icns
  ( cd ready; NIV_RELEASE_HOST=mac $N release mac --no-dmg --no-sign 2>&1; cat target/release/App/Mac/Ready.app/Contents/Resources/AppIcon.icns; echo )
  echo "== icon = path in release.kind (not a png / icns)"
  pkg weird Weird; echo x > weird/pic.gif; printf 'icon = "pic.gif"\n' > weird/release.kind
  ( cd weird; NIV_RELEASE_HOST=mac $N release mac --no-dmg --no-sign 2>&1 | sed "s#$T#TMP#g" )

  echo "== mistakes"
  pkg badkey Badkey; printf 'colour = "red"\n' > badkey/release.kind
  ( cd badkey; NIV_RELEASE_HOST=mac $N release mac 2>&1; echo "exit $?" )
  pkg noeq Noeq; printf 'justwords\n' > noeq/release.kind
  ( cd noeq; NIV_RELEASE_HOST=mac $N release mac 2>&1; echo "exit $?" )
  pkg badft Badft; printf 'filetype = "onlyext"\n' > badft/release.kind
  ( cd badft; NIV_RELEASE_HOST=mac $N release mac --no-dmg --no-sign 2>&1; echo "exit $?" )
  ( cd demo; $N release windows 2>&1; echo "exit $?"; NIV_RELEASE_HOST=linux $N release mac 2>&1; echo "exit $?"; $N release mac --bogus 2>&1; echo "exit $?"; $N release ../nothing 2>&1; echo "exit $?" )
  pkg tooltype Tooltype 'type = "tool"
'; ( cd tooltype; NIV_RELEASE_HOST=mac $N release 2>&1 | sed "s#$T#TMP#g"; if [ -e target/release/App ]; then echo "App folder exists"; else echo "no App folder"; fi; target/release/Tooltype )
  pkg badtype Badtype 'type = "weird"
'; ( cd badtype; NIV_RELEASE_HOST=mac $N release mac 2>&1; echo "exit $?" )
  pkg broken Broken; echo 'x = (' > broken/src/main.niv; ( cd broken; NIV_RELEASE_HOST=mac $N release mac 2>&1 | head -2; echo "exit ${PIPESTATUS[0]}"; if [ -e target/release/App ]; then echo "App folder exists"; else echo "no App folder"; fi )

  echo "== linux release (copy of the program and the assets)"
  ( cd demo; NIV_RELEASE_HOST=linux $N release linux 2>&1 | sed "s#$T#TMP#g"; ( cd target/release/App/Linux && find . -type f | sort; ./Demo ) )

  echo "== emit"
  cp "$P/tests/driver/good.niv" .
  $N emit good.niv 2>/dev/null | head -1
  $N emit good.niv 2>/dev/null | grep -c "define"
  $N emit good.niv -o out.ll 2>&1 | sed "s#$T#TMP#g"; head -1 out.ll; ls /tmp | grep -c "niv_emit_"
  ( cd demo; $N emit 2>/dev/null | head -1; $N emit . -o pkg.ll 2>&1 | sed "s#$T#TMP#g"; grep -c "hello from Demo" pkg.ll )
  $N emit nothing.niv 2>&1; echo "exit $?"
  $N emit --bogus 2>&1; echo "exit $?"
  echo 'x = (' > bad.niv; $N emit bad.niv 2>&1 | head -1; echo "exit ${PIPESTATUS[0]}"
  echo "== release.kind / emit are in the help of nivc? (usage)"; $N release --help 2>&1 | grep -c "emit"
} > $T/got.txt 2>&1
cd "$P/tests/release"
sed -i "s#$T#TMP#g" $T/got.txt
if [ -n "$WRITE" ]; then cp $T/got.txt expected.txt; echo written; rm -rf $T; exit 0; fi
if diff $T/got.txt expected.txt > $T/d.txt; then echo "ALL OK"; else cat $T/d.txt; fi
rm -rf $T

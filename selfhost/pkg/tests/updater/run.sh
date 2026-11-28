#!/bin/bash
# tests of `nivc update --files` (table of source files) and of the open chevron of `nivc update` (needs of the steps + the table)
# usage: bash tests/updater/run.sh   (result: ALL OK or the diff; WRITE=1 writes expected.txt)   needs python3
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NO_COLOR=1
cd "$P/tests/updater"
T=$(cd "$(mktemp -d)" && pwd -P)   # physical path (Mac: /var/.. is really /private/var/..)
mkdir -p $T/pkg/src $T/home/.niv $T/tmpdir $T/bin $T/nohome
cp fix/src/* $T/pkg/src/
touch $T/pkg/upgrade.sh $T/pkg/runtime.ll $T/pkg/stdlib.niv $T/pkg/progress.sh
touch -t 200001010000 $T/pkg/src/lsp.niv
echo "$T/pkg" > $T/home/.niv/pkg_home
# a fake nivc (writes its output file) and a fake clang: no real compiling, only the screen is looked at
cat > $T/home/.niv/nivc <<'EOS'
#!/bin/bash
sleep 2
case "$1" in stdindex|libindex) echo idx; exit 0 ;; esac
echo same > "$2"
EOS
cat > $T/bin/clang <<'EOS'
#!/bin/bash
sleep 2
while [ $# -gt 0 ]; do if [ "$1" = "-o" ]; then o="$2"; fi; shift; done
printf '#!/bin/bash\nsleep 2\ncase "$1" in stdindex|libindex) echo idx; exit 0 ;; esac\necho same > "$2"\n' > "$o"
chmod +x "$o"
EOS
chmod +x $T/home/.niv/nivc $T/bin/clang
{
  echo "== update --files (5 src files and main.niv there, the others missing, lsp saved long ago)"
  HOME=$T/home $N update --files 2>&1 | sed -E "s/[0-9]+d ago +/Nd ago /"; echo "exit ${PIPESTATUS[0]}"
  echo "== update --files changes nothing"
  ls $T/home/.niv $T/pkg | tr '\n' ' ' | sed "s#$T#TMP#g"; echo
  echo "== open chevron on a pty"
  python3 scenario.py $N $T 2>&1
} > $T/got.txt
if [ -n "$WRITE" ]; then cp $T/got.txt expected.txt; echo written; rm -rf $T; exit 0; fi
if diff $T/got.txt expected.txt > $T/d.txt; then echo "ALL OK"; else cat $T/d.txt; fi
rm -rf $T

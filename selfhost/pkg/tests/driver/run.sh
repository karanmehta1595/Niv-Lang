#!/bin/bash
# tests of `nivc build` / `nivc run`: messages, warnings, exit codes.  usage: bash tests/driver/run.sh   (result: ALL OK or the diff)
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
cd "$P/tests/driver"
T=$(cd "$(mktemp -d)" && pwd -P)   # physical path: Mac mktemp gives /var/.. but programs see /private/var/..
{
  for f in good bad_type bad_parse bad_name; do
    echo "== build $f"; $N build $f.niv -o $T/$f 2>&1; echo "exit $?"
  done
  echo "== run good"; $N run good.niv 2>/dev/null; echo "exit $?"
  echo "== run exit_code"; $N run exit_code.niv 2>&1; echo "exit $?"
  echo "== check good"; $N check good.niv 2>&1 | tail -1; echo "exit ${PIPESTATUS[0]}"
  echo "== check bad_decl"; $N check bad_decl.niv 2>&1; echo "exit $?"
  echo "== check bad_type"; $N check bad_type.niv > $T/c.txt 2>&1; echo "exit $?"; head -1 $T/c.txt
  echo "== test mixed"; $N test tests_mixed.niv 2>&1; echo "exit $?"
  echo "== test crash"; $N test tests_crash.niv 2>&1; echo "exit $?"
  echo "== test none"; $N test good.niv 2>&1; echo "exit $?"
  echo "== fmt"; cp fmt_messy.niv $T/m.niv; $N fmt $T/m.niv 2>&1; cat $T/m.niv; $N fmt $T/m.niv 2>&1; echo "exit $?"
  echo "== many in thread"; $N build many_thread.niv -o $T/mt 2>&1 | head -1 | cut -c1-120; echo "exit ${PIPESTATUS[0]}"
  echo "== package errors"; $N build pkg_err -o $T/pe 2>&1; echo "exit $?"
  echo "== ui package by name (no import)"; $N run ui_name.niv 2>&1; echo "exit $?"
  echo "== fix old colon style"; rm -rf $T/fx; mkdir $T/fx; cp old_colon.niv old_fn_nobrace.niv $T/fx/; $N fix $T/fx 2>&1 | sed "s#$T##"; cat $T/fx/old_colon.niv | head -8; $N run $T/fx/old_colon.niv 2>&1; $N run $T/fx/old_fn_nobrace.niv 2>&1; $N fix $T/fx 2>&1 | tail -1
  echo "== update without an installed nivc"; HOME=$T/nohome $N update --plain 2>&1 | sed "s#$P#PKG#g; s#$T#TMP#g"; echo "exit ${PIPESTATUS[0]}"
  echo "== struct style"; $N run struct_style.niv 2>&1; echo "exit $?"
  echo "== struct style same alias twice"; $N run struct_style_bad.niv 2>&1 | head -8; echo "exit ${PIPESTATUS[0]}"
  echo "== self without struct"; $N run self_nostruct.niv 2>&1 | head -6
  echo "== format {x:~.N}"; $N run ../cg_fmt_trim.niv 2>&1 | head -12; for f in fmt_trim_int fmt_trim_mix fmt_trim_dot; do $N run $f.niv 2>&1 | head -2; done
  echo "== program without library words"; $N run good.niv 2>/dev/null | head -1
  echo "== warnings by scope (GAPS 103): a name used in another function does not count, imports never used"; $N check warn_scope.niv 2>&1 | sed "s/[[:cntrl:]]\[[0-9;]*m//g"; echo "exit ${PIPESTATUS[0]}"
  echo "== new / init / clean / add / remove / libs / doc"
  mkdir -p $T/pk && ( cd $T/pk
    $N new demo 2>&1; $N new demo 2>&1; echo "exit $?"; $N new "bad name" 2>&1; echo "exit $?"
    $N run demo 2>&1
    $N new mylib > /dev/null 2>&1; printf 'fn hi_lib() {\n    print("hi from mylib")\n}\n' > mylib/src/hi.niv
    ( cd demo; $N libs 2>&1; $N add ../mylib 2>&1 | sed "s#$T#TMP#g"; $N libs 2>&1 | sed "s#$T#TMP#g"; echo 'hi_lib()' >> src/main.niv; $N run . 2>&1
      $N add ../nothing 2>&1; echo "exit $?"; $N add ../demo 2>&1; echo "exit $?"; $N remove nope 2>&1; echo "exit $?"; $N remove mylib 2>&1
      mkdir -p target/x; $N clean 2>&1 | sed "s#$T#TMP#g"; $N clean 2>&1 )
    mkdir ini && ( cd ini; $N init 2>&1; $N init 2>&1; echo "exit $?" )
    mkdir out && ( cd out; $N clean 2>&1; echo "exit $?" )
    $N doc mylib 2>/dev/null )
  echo "== no file"; $N build nothing.niv 2>&1; echo "exit $?"
  echo "== no words"; $N help 2>&1 | head -1; echo "exit ${PIPESTATUS[0]}"
  echo "== run here, no package"; ( cd "$T" && $N run 2>&1 | head -1 ); echo "exit ${PIPESTATUS[0]}"
  echo "== no clang"; env PATH=/nonexist $N build bad_name.niv -o $T/x 2>&1 | head -1; env PATH=/nonexist $N build exit_code.niv -o $T/x 2>&1 | head -1
} > $T/got.txt
sed "s#$T#TMP#g" $T/got.txt > $T/got2.txt && mv $T/got2.txt $T/got.txt   # no sed -i (BSD sed needs a suffix argument)
if [ -n "$WRITE" ]; then cp $T/got.txt expected.txt; echo written; rm -rf $T; exit 0; fi
if diff $T/got.txt expected.txt > $T/d.txt; then echo "ALL OK"; else cat $T/d.txt; fi
rm -rf $T

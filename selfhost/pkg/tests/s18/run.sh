#!/bin/bash
# S18: the rules of a package. usage: bash tests/s18/run.sh   (result: ALL OK or the diff;  WRITE=1 writes expected.txt)
#  - package run (folder): only src/main.niv may have lines outside functions, another file with one = clear error
#  - nivc run src/x.niv: only THAT file's lines run, the other files of the package give their fn / struct / const
#  - detach { a, b, } in src/main.niv (curly + comma, last comma ok), mistakes say what is wrong
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
mk() { # mk <folder>: a package with main.niv, math.niv (functions) and sub/more.niv
  rm -rf "$1"; mkdir -p "$1/src/sub"; printf 'name = "demo"\n' > "$1/pack.kind"
  printf 'print("main.niv starts")\nprint(double(4))\nprint(more(1))\n' > "$1/src/main.niv"
  printf 'fn double(x: Int) -> Int {\n    return x * 2\n}\nconst LIMIT = 7\n' > "$1/src/math.niv"
  printf 'fn more(x: Int) -> Int {\n    return x + LIMIT\n}\n' > "$1/src/sub/more.niv"
}
{
  mk $T/p; cd $T/p
  echo "== package run"; $N run . 2>&1; echo "exit $?"
  echo "== package check"; $N check . 2>&1; echo "exit $?"
  echo "== another file has a line outside functions"
  printf 'fn double(x: Int) -> Int {\n    return x * 2\n}\nconst LIMIT = 7\nprint("from math")\n' > src/math.niv
  $N run . 2>&1; echo "exit $?"
  $N check . 2>&1 | sed -n 1,3p
  echo "== run that file on its own: its own lines run, main.niv does not"
  printf 'fn double(x: Int) -> Int {\n    return x * 2\n}\nconst LIMIT = 7\nprint("from math")\nprint(more(double(2)))\n' > src/math.niv
  $N run src/math.niv 2>&1; echo "exit $?"
  echo "== the same with the full path, from another folder"; ( cd /; $N run $T/p/src/math.niv 2>&1; echo "exit $?" )
  echo "== a file in a folder of src, using the functions of the others"
  printf 'print("sub file: {double(LIMIT)}")\n' > src/sub/try.niv
  $N run src/sub/try.niv 2>&1; echo "exit $?"
  echo "== main.niv given as the file = the whole package"
  printf 'fn double(x: Int) -> Int {\n    return x * 2\n}\nconst LIMIT = 7\n' > src/math.niv; rm src/sub/try.niv
  $N run src/main.niv 2>&1; echo "exit $?"
  echo "== a file that is not in a package"; printf 'print("alone")\n' > $T/alone.niv; $N run $T/alone.niv 2>&1; echo "exit $?"
  echo "== a mistake in a file run on its own shows that file"
  printf 'print(nothing here(1))\n' > src/sub/bad.niv; $N run src/sub/bad.niv 2>&1; echo "exit $?"; rm src/sub/bad.niv

  echo "== detach: many lines, a folder, a file without .niv, last comma"
  mk $T/d; cd $T/d
  printf 'print("old stuff")\nfn double(x: Int) -> Int {\n    return x\n}\n' > src/old.niv
  printf 'print("never")\n' > src/sub/notes.niv
  printf 'detach {\n    old,\n    sub/notes.niv,\n}\nprint("main.niv starts")\nprint(double(4))\nprint(more(1))\n' > src/main.niv
  $N run . 2>&1; echo "exit $?"
  echo "== detach: one line, a name with a space, a quoted name"
  mkdir -p "src/old ideas"; printf 'print("never")\n' > "src/old ideas/x.niv"
  printf 'detach { old, "sub/notes.niv", old ideas }\nprint("one line", double(1), more(1))\n' > src/main.niv; $N run . 2>&1; echo "exit $?"
  rm -rf "src/old ideas"
  echo "== detach: a name with nothing behind it"
  printf 'detach { nope }\nprint("x")\n' > src/main.niv; $N run . 2>&1; echo "exit $?"
  echo "== detach: main.niv itself"
  printf 'detach { main.niv }\nprint("x")\n' > src/main.niv; $N run . 2>&1; echo "exit $?"
  echo "== detach: not closed"
  printf 'detach { old,\n' > src/main.niv; $N run . 2>&1; echo "exit $?"
  echo "== detach in another file"
  printf 'print("x")\n' > src/main.niv; printf 'detach { sub }\nfn one() -> Int {\n    return 1\n}\n' > src/more.niv
  $N run . 2>&1; echo "exit $?"
  echo "== detach in a file that is not in a package"; printf 'detach { a }\nprint("x")\n' > $T/solo.niv; $N run $T/solo.niv 2>&1; echo "exit $?"
  rm -f src/more.niv src/old.niv src/sub/notes.niv
  echo "== a word that is not a Niv word"; printf 'dettach { old }\nprint("x")\n' > src/main.niv; $N run . 2>&1; echo "exit $?"
  echo "== no warning for a function with a space in its name (calculate me)"
  printf 'fn calculate me () {\n    print("calc")\n}\nfn karan mehta() {\n    print("km")\n}\ncalculate me()\nkaran mehta()\n' > $T/sp.niv
  $N check $T/sp.niv 2>&1; $N run $T/sp.niv 2>&1
  echo "== no warning for a variable that is only used as c.go()"
  printf 'struct Cal {\n    n: Int\n    fn go() {\n        print(n)\n    }\n}\nlet c = Cal(3)\nc.go()\n' > $T/cv.niv; $N check $T/cv.niv 2>&1
  echo "== S21: old names (package.kind, appname, niv.run) still work, new names make a library / an app"
  mkdir -p $T/old/src; printf 'appname = "olds"\nrelease = "2026"\n' > $T/old/package.kind; printf 'print("old niv.run starts")\n' > $T/old/src/niv.run
  cd $T/old; $N run . 2>&1; echo "exit $?"; $N run 2>&1; echo "exit $?"; $N run --release 2>&1; echo "exit $?"; cd $T
  mkdir -p $T/lib/src; printf 'name = "libby"\n' > $T/lib/pack.kind; printf 'fn hi() {\n    print("hi from a library")\n}\n' > $T/lib/src/hi.niv
  $N check $T/lib 2>&1; echo "exit $?"
  mkdir -p $T/both/src; printf 'name = "b"\n' > $T/both/pack.kind; printf 'print("main.niv wins")\n' > $T/both/src/main.niv; printf 'print("niv.run loses")\n' > $T/both/src/niv.run
  $N run $T/both 2>&1; echo "exit $?"
} > $T/got.txt 2>&1
sed "s#$T#TMP#g" $T/got.txt > $T/got2.txt && mv $T/got2.txt $T/got.txt
cd "$P/tests/s18"
if [ -n "$WRITE" ]; then cp $T/got.txt expected.txt; echo written; rm -rf $T; exit 0; fi
if diff $T/got.txt expected.txt > $T/d.txt; then echo "ALL OK"; else cat $T/d.txt; fi
rm -rf $T

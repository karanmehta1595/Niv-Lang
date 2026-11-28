#!/bin/bash
# S44: the convert words  x.float() x.int() x.uint() x.string()  /  float(x) int(x) uint(x) string(x)  /  x as float, Int, uint, String
# Every pair of kinds, the right way AND the wrong way (a wrong text must STOP the program with a clear message and the line, never a quiet 0).
# usage:  bash selfhost/pkg/tests/convert/run.sh        (prints  ALL OK  or the failing case names; progress lines go to stderr)
P="$(cd "$(dirname "$0")/../.." && pwd)"
export NIV_HOME="$P" NO_COLOR=1
N=${NIVC:-}
if [ -z "$N" ]; then if [ -x "$HOME/.niv/nivc" ]; then N="$HOME/.niv/nivc"; fi; fi
[ -x "$N" ] || { echo "STOP: nivc not found (NIVC=...)"; exit 2; }
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
TO=""; command -v timeout >/dev/null 2>&1 && TO=timeout
total=0; bad=0; fails=""
T0=$SECONDS
# the program text comes from stdin
build_run() { # name -> $W/out.txt (stdout+stderr), $W/exit
  ( cd "$W" && $TO 60 "$N" run "$W/$1.niv" > "$W/out.txt" 2>&1 < /dev/null; echo $? > "$W/exit" )
}
fail_case() { bad=$((bad + 1)); fails="$fails $1"; echo "FAIL: $1 ($2)" >&2; }
# case_ok NAME  EXPECTED-STDOUT   : runs and prints exactly this
case_ok() {
  total=$((total + 1)); cat > "$W/$1.niv"; build_run "$1"
  if [ "$(cat "$W/exit")" != 0 ]; then fail_case "$1" "stopped: $(head -c 200 "$W/out.txt" | tr '\n' ' ')"; return; fi
  if [ "$(cat "$W/out.txt")" != "$2" ]; then fail_case "$1" "got: $(head -c 300 "$W/out.txt" | tr '\n' '|')"; fi
}
# case_stop NAME  MESSAGE-PART  : the program stops while running (exit 101) with this text and a (line N)
case_stop() {
  total=$((total + 1)); cat > "$W/$1.niv"; build_run "$1"
  if [ "$(cat "$W/exit")" = 0 ]; then fail_case "$1" "did not stop: $(head -c 100 "$W/out.txt" | tr '\n' '|')"; return; fi
  if ! grep -qF "The program stopped: $2" "$W/out.txt"; then fail_case "$1" "message: $(head -c 300 "$W/out.txt" | tr '\n' '|')"; return; fi
  grep -q "(line [0-9]*)" "$W/out.txt" || fail_case "$1" "no (line N) in: $(head -c 200 "$W/out.txt" | tr '\n' '|')"
}
# case_err NAME  MESSAGE-PART  : nivc stops before running (a wrong way of writing)
case_err() {
  total=$((total + 1)); cat > "$W/$1.niv"; build_run "$1"
  if [ "$(cat "$W/exit")" = 0 ]; then fail_case "$1" "did not stop"; return; fi
  if grep -q "The program stopped" "$W/out.txt"; then fail_case "$1" "stopped only while running: $(head -c 200 "$W/out.txt" | tr '\n' '|')"; return; fi
  grep -qF "$2" "$W/out.txt" || fail_case "$1" "message: $(head -c 400 "$W/out.txt" | tr '\n' '|')"
}
step() { echo "[$total cases, ${bad} failed, $((SECONDS - T0))s] $1" >&2; }

step "String -> Int / Float / uint, three ways"
case_ok text_to_int '42
42
42
-17
7
13' <<'X'
let s = "42"
print(s.int())
print(int(s))
print(s as Int)
print("-17".int())
print("+7".int())
print("  12 ".int() + 1)
X
case_ok text_to_float '2.5
2.5
2.5
1000.0
-0.5
3.0
0.5
3.0
0.25
100.0' <<'X'
let s = "2.5"
print(s.float())
print(float(s))
print(s as float)
print("1e3".float())
print("-.5".float())
print("3".float())
print(" 0.5 ".float())
print("3.".float())
print("+2.5e-1".float())
print("1E2".float())
X
case_ok text_to_uint '42
42
42
0
18446744073709551615
7' <<'X'
let s = "42"
print(s.uint())
print(uint(s))
print(s as uint)
print("-0".uint())
print("18446744073709551615".uint())
print("+7".uint())
X
case_ok text_to_uint_big '9223372036854775808
18446744073709551615' <<'X'
print("9223372036854775808".uint())
print("18446744073709551615".uint() as String)
X
case_ok text_big_int '9223372036854775807
-9223372036854775808' <<'X'
print("9223372036854775807".int())
print("-9223372036854775808".int())
X

step "Int / Float / Bool / Char -> String, three ways"
case_ok to_string '5
5
5
-3
2.5
2.5
2.5
true
false
A
A' <<'X'
let i = 5
print(i.string())
print(string(i))
print(i as String)
print((-3).string())
let f = 2.5
print(f.string())
print(string(f))
print(f as String)
print(true.string())
print(string(false))
let c = 'A'
print(c.string())
print(c as String)
X
case_ok to_string_plus 'n=5 x=2.5 ok=true' <<'X'
let i = 5
let f = 2.5
let b = true
print("n=" + i.string() + " x=" + f.string() + " ok=" + b.string())
X

step "Int <-> Float"
case_ok int_float '3
3
3
-3
4.0
4.0
4.0
5.0
0' <<'X'
let f = 3.9
print(f.int())
print(int(f))
print(f as Int)
print((-3.9).int())
let i = 4
print(i.float())
print(float(i))
print(i as float)
print(5.float())
print(0.0.int())
X
case_ok int_float_edge '4611686018427387904
-4611686018427387904
1' <<'X'
let big = 4611686018427387904.0
print(big.int())
print((0.0 - big).int())
print(1.9999.int())
X

step "Char <-> Int"
case_ok char_int '65
65
65
A
A
z
0' <<'X'
let c = 'A'
print(c.int())
print(int(c))
print(c as Int)
print(65.int() as Char)
let n = 65
print(n as Char)
print(122 as Char)
print('0'.int() - 48)
X

step "sized numbers"
case_ok sized '200
200
200.0
200
201
200
-5
3000000000
255
12
2.5' <<'X'
let u: u8 = 200
print(u.string())
print(u.int())
print(u.float())
print(u as String)
print(u8("201"))
print("200".u8())
print("-5".i32())
print("3000000000".u32())
print("255" as u8)
print("12".i8())
print("2.5".f32())
X
case_ok sized_more '-128
127
65535
9223372036854775807
-9223372036854775808' <<'X'
print("-128".i8())
print("127".i8())
print("65535".u16())
print("9223372036854775807".i128())
print("-9223372036854775808".i128().string() as String)
X

step "uint from numbers"
case_ok uint_from_num '5
5
5
2
0
7' <<'X'
let n = 5
print(n.uint())
print(uint(n))
print(n as uint)
print(2.9.uint())
print(0.uint())
let u: u8 = 7
print(u.uint())
X

step "old words keep working"
case_ok old_words '12
12.5
12
7
ok(5)
ok(2.5)' <<'X'
print(text(12))
print(text(12.5))
print(int("12"))
print(int(7.9))
print("5".parse_int())
print("2.5".parse_float())
X

step "same value, same kind (no change)"
case_ok same_kind 'abc
5
2.5
A' <<'X'
print("abc".string())
print(5.int())
print(2.5.float())
print('A' as Char)
X

step "in a function and in a loop"
case_ok in_fn '15
6
x1 x2 x3' <<'X'
fn total(items: List of String) -> Int {
    let t = 0
    for s in items { t += s.int() }
    t
}
print(total(["1", "2", "3", "4", "5"]))
let n = 0
for i in 1..4 { n += i }
print(n)
let parts: List of String = []
for i in 1..4 { parts.add("x" + i.string()) }
print(parts.join(" "))
X

step "a program own function with the same name wins"
case_ok own_fn 'mine 3' <<'X'
fn string(x: Int) -> String {
    "mine " + text(x)
}
print(string(3))
X

step "WRONG TEXT stops the program"
case_stop bad_text_float 'abc is not a number' <<'X'
print("abc".float())
X
case_stop bad_text_int 'abc is not a number' <<'X'
print("abc".int())
X
case_stop bad_text_uint 'abc is not a number' <<'X'
print("abc".uint())
X
case_stop bad_text_fn_form 'xyz is not a number' <<'X'
print(int("xyz"))
X
case_stop bad_text_as_form 'pqr is not a number' <<'X'
let t = "pqr"
print(t as Int)
X
case_stop bad_text_as_float 'pqr is not a number' <<'X'
let t = "pqr"
print(t as float)
X
case_stop bad_text_as_uint 'pqr is not a number' <<'X'
let t = "pqr"
print(t as uint)
X
case_stop bad_empty 'an empty text is not a number' <<'X'
print("".int())
X
case_stop bad_blank 'an empty text is not a number' <<'X'
print("   ".float())
X
case_stop bad_one_e3_int '1e3 is not a whole number' <<'X'
print("1e3".int())
X
case_stop bad_decimal_int '1.5 is not a whole number' <<'X'
print("1.5".int())
X
case_stop bad_decimal_uint '1.5 is not a whole number' <<'X'
print("1.5".uint())
X
case_stop bad_two_dots '1.2.3 is not a number' <<'X'
print("1.2.3".float())
X
case_stop bad_two_signs '--5 is not a number' <<'X'
print("--5".int())
X
case_stop bad_inside_space '1 2 is not a number' <<'X'
print("1 2".int())
X
case_stop bad_nan 'nan is not a number' <<'X'
print("nan".float())
X
case_stop bad_inf 'inf is not a number' <<'X'
print("inf".float())
X
case_stop bad_hex '0x10 is not a number' <<'X'
print("0x10".int())
X
case_stop bad_e_only 'e5 is not a number' <<'X'
print("e5".float())
X
case_stop bad_exp_no_digits '1e is not a number' <<'X'
print("1e".float())
X
case_stop bad_float_too_big '1e999 is too big for Float' <<'X'
print("1e999".float())
X
case_stop bad_int_too_big '99999999999999999999 is too big for Int' <<'X'
print("99999999999999999999".int())
X
case_stop bad_int_too_small '-99999999999999999999 is too small for Int' <<'X'
print("-99999999999999999999".int())
X
case_stop bad_int_max_plus_1 '9223372036854775808 is too big for Int' <<'X'
print("9223372036854775808".int())
X
case_stop bad_uint_negative '-5 cannot be a uint (it is below 0)' <<'X'
print("-5".uint())
X
case_stop bad_uint_too_big '18446744073709551616 is too big for uint' <<'X'
print("18446744073709551616".uint())
X
case_stop bad_uint_way_too_big '99999999999999999999999 is too big for uint' <<'X'
print("99999999999999999999999".uint())
X
case_stop bad_line_number 'abc is not a number (line 3)' <<'X'
let a = 1
print(a)
print("abc".int())
X
case_stop bad_in_fn 'zz is not a number (line 2)' <<'X'
fn f(s: String) -> Int {
    s.int()
}
print(f("zz"))
X

step "numbers that do not fit stop the program"
case_stop bad_int_neg_uint '-5 cannot be a uint (it is below 0)' <<'X'
let n = -5
print(n.uint())
X
case_stop bad_int_neg_uint_as '-5 cannot be a uint (it is below 0)' <<'X'
let n = -5
print(n as uint)
X
case_stop bad_int_neg_uint_fn '-5 cannot be a uint (it is below 0)' <<'X'
let n = -5
print(uint(n))
X
case_stop bad_float_neg_uint '-2.5 cannot be a uint' <<'X'
let f = -2.5
print(f.uint())
X
case_stop bad_float_big_int '1e24 does not fit in Int' <<'X'
let f = 1000000.0 * 1000000.0 * 1000000.0 * 1000000.0
print(f.int())
X
case_stop bad_float_big_int_as '1e24 does not fit in Int' <<'X'
let f = 1000000.0 * 1000000.0 * 1000000.0 * 1000000.0
print(f as Int)
X
case_stop bad_float_nan_int 'NaN does not fit in Int' <<'X'
let z = 0.0
let f = z / z
print(f.int())
X
case_stop bad_float_big_uint '1e24 cannot be a uint' <<'X'
let f = 1000000.0 * 1000000.0 * 1000000.0 * 1000000.0
print(f.uint())
X
case_stop bad_i8_neg_uint '-3 cannot be a uint (it is below 0)' <<'X'
let a: i8 = -3
print(a.uint())
X
case_stop bad_text_u8_big '300 does not fit in u8 (0 to 255)' <<'X'
print("300".u8())
X
case_stop bad_text_u8_neg '-1 does not fit in u8 (0 to 255)' <<'X'
print("-1".u8())
X
case_stop bad_text_i8_big '128 does not fit in i8 (-128 to 127)' <<'X'
print("128".i8())
X
case_stop bad_text_as_u8 '256 does not fit in u8' <<'X'
let t = "256"
print(t as u8)
X
case_stop bad_text_u8_word 'abc is not a number' <<'X'
print(u8("abc"))
X
case_stop bad_text_f32 'abc is not a number' <<'X'
print("abc".f32())
X
case_stop bad_int_to_char '-1 is not a Char code' <<'X'
let n = -1
print(n as Char)
X
case_stop bad_int_to_char_big '2000000 is not a Char code' <<'X'
let n = 2000000
print(n as Char)
X

step "wrong ways of writing: nivc says what to write"
case_err syn_as_call 'write: "7" as float' <<'X'
print("7" as float(7))
X
case_err syn_as_call_var 'write: a as Int' <<'X'
let a = "7"
print(a as Int(7))
X
case_err bool_to_int 'a Bool cannot be turned into int' <<'X'
let b = true
print(b.int())
X
case_err bool_to_float 'a Bool cannot be turned into float' <<'X'
print(float(true))
X
case_err bool_as_uint 'a Bool cannot be turned into uint' <<'X'
let b = false
print(b as uint)
X
case_err text_to_char 'a String cannot be turned into Char' <<'X'
print("a" as Char)
X
case_err char_to_float 'a Char cannot be turned into float' <<'X'
print('a'.float())
X
case_err as_bool 'cannot turn a value into Bool' <<'X'
print(1 as Bool)
X
case_err as_unknown 'cannot turn a value into Banana' <<'X'
print(1 as Banana)
X
case_err list_to_int '.int() on a List' <<'X'
let l = [1, 2]
print(l.int())
X

if [ "$bad" -eq 0 ]; then echo "ALL OK"; echo "[$total cases, $((SECONDS - T0))s]" >&2; exit 0; fi
echo "FAILED $bad of $total:$fails"
exit 1

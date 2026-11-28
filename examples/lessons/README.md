# Learn Niv - 19 small lessons

Run any lesson:

    niv run 01_hello.niv

Read the file first (every line has a note in plain English), run it, then change something and run it again.

| # | You learn |
|---|---|
| 01 | print, notes |
| 02 | variables, var, types |
| 03 | math |
| 04 | text |
| 05 | if / elif / else, and / or / not |
| 06 | for and while loops |
| 07 | functions |
| 08 | functions that use themselves |
| 09 | mistakes and what Niv tells you |
| 10 | a package with many files (`10_project/`) |
| 11 | values inside text: `"Hello {name}"` |
| 12 | your first window: `window`, `text`, `button`, `input`, `check` |
| 13 | number sizes: `u8`, `i32`, `f32`, `u8(x)` |
| 14 | names with spaces, writing a name again, structs, `student.function()` |
| 15 | window options |
| 16 | tuples `(1, "a")`, taking them apart, a small function in a variable |
| 17 | choices that carry values (`enum Shape { Circle(r) }`) and `match` on them |
| 18 | more `match`: `if` in a case, ranges, `if x is Circle(r)`, two values together |
| 19 | giving a value back: the last line, `return`, `if` / `match` as the last thing |
| 20 | one code for many kinds: generic functions, `struct Stack of T`, `Pair of A to B`, `enum Maybe of T` |
| 21 | traits: `trait Shape { fn area() -> Float }` |
| 22 | your own `+ - == <` and `print` for a struct (`plus`, `equals`, `less`, `text`) |
| 23 | `import { random, time }` |
| 24 | `test "..." { assert ... }`, `niv test`, `panic` |
| 25 | Unicode text, number rules, bit functions |
| 26 | write it where you like: `{ }` `( )` `[ ]` anywhere, one line or many |
| 27 | `import { math, args, env, stdin }` |
| 28 | more tools for lists and text: `sorted`, `unique`, `zip`, `enumerate`, `parse_int` |
| 29 | `Set`, `Deque`, `Heap`; print shows `some` / `none` / `ok` / `fail` |
| 30 | `time` dates, `process` (run other programs), `center` `hex` `binary` `commas` |
| 31 | `json`, `hash`, `base64` |
| 32 | `regex`, `url`, `http`, `net` |
| 33 | `threads` (jobs, Chan, Shared), `db` |
| 34 | one-line `struct`/`enum`, tuple kinds, `none` in lists |
| 35 | `niv check` and `niv fmt` (tools) |
| 36 | `niv doc` and `niv repl` (tools) |
| 37 | `niv add`, `niv libs`, `niv remove` (use other packages) |
| 38 | `niv lsp` (the language server for editors) |
| 39 | `niv bench`, `profile`, `trace`, `doc --html`, `net.serve`, `time.zone_at` |
| 40 | `Box`, `Many`, `unsafe { }` |
| 41 | safety rules (read it, no program) |
| 42 | `niv run --llvm`, `build --llvm`, `build --ir` (no Rust) |
| 43 | LLVM way: structs, methods, `&` inputs |
| 44 | LLVM way: enums with values and `match` |
| 45 | LLVM way: Lists, tuples, print of whole values |
| 46 | LLVM way: Char, number helpers, text tools |

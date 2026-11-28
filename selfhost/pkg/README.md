# nivc - the Niv compiler written in Niv (selfhost package)

Parts done: lexer (lexer.niv), layout rules (layout.niv), tree (ast.niv), parser (parser.niv), printer (printer.niv).

    niv build --release
    target/release/nivc reprint some_file.niv     # parse, print back, parse again - must print "ok N items"
    target/release/nivc ast some_file.niv       # the tree written as Niv text
    target/release/nivc braces some_file.niv    # the text the parser reads (blocks in braces)
    target/release/nivc layout some_file.niv    # same as the Rust `niv layout`
    target/release/nivc tokens some_file.niv
    target/release/nivc build some_file.niv -o prog   # make a program (calls clang itself; errors and warnings in the Rust look)
    target/release/nivc build some_folder             # a package: src/*.niv + src/main.niv
    target/release/nivc run some_file.niv words...    # build and run (keeps the exit code); needs NIV_HOME or ~/.niv for runtime.ll + stdlib.niv

Not read yet: UI blocks (window, imp, Ui). types.niv: kinds + mistakes (`nivc types file`). Next part: codegen.

## The C part of the runtime (nvrt.a)
`runtime.ll` is only the portable LLVM part. The C (`../../runtime/nv*.c`: memory/GC, threads, processes, terminal, net, folders) is compiled
by the clang of the machine into `nvrt.a` (`bash tools/build_rt.sh`; `upgrade.sh`, `install.sh`, `bootstrap.sh`, `nivc update` and
`tests/run_all.sh` do it for you) and linked into every program: `clang prog.ll nvrt.a -o prog -lm`. Details: `../../runtime/README.md`.

## `niv repl` (S19)
`niv repl` (= `nivc repl`): write a Niv line, press Enter, see the result. `let`, `fn`, `struct`, `enum`, `const`, `import` stay for the next lines; a `{ ( [` that is still open goes on in the next line; up/down = earlier lines (kept in `~/.niv/repl_history`); `help`, `exit` (or Ctrl-D); Ctrl-C forgets the line you are writing. Source: `src/repl.niv` (+ the key reader in `../../runtime/nvproc.c`). Tests: `bash tests/repl/run.sh`. The rules: SPEC.md 12c, limits: GAPS.md 157.
- B16 (keys + mouse): `runtime_os/nvinput.c` (engine), `nvkeys.h` (key list), `libs/ui/keyboard.niv` + `mouse.niv`; tests `tests/os/key_run.sh`; words in `selfhost/UI_WORDS.md`.
- B13 (containers): `src/contwords.niv` (Space Layer Card Toolbar Split Tabs Alert SAlert Sheet Popover Settings), `libs/ui/dialog.niv`, C in `runtime_os/nvbtn.c` / `nvmac.c`; tests `tests/os/container_run.sh`; words in `selfhost/UI_WORDS.md` section 17.
- B39 (Terminal): `runtime/nvpty.c` + `nvpty.h` (pty), `runtime_os/nvterm.c` (engine) + `nvterm_mac.m`, `libs/ui/terminal.niv`, `pty_*` in `stdlib.niv`; tests `tests/os/terminal_run.sh`, `tests/os/term_test.c`; words in `selfhost/UI_WORDS.md` section 18.

## Convert words (S44)
`x.float() x.int() x.uint() x.string()` = `float(x) int(x) uint(x) string(x)` = `x as float / Int / uint / String` (also `65 as Char`, `"200" as u8`). A wrong text stops the program with `abc is not a number (line N)`. Code: `gen_conv` in src/codegen.niv; text -> number helpers `int_of_text float_of_text uint_of_text` in stdlib.niv. Docs: SPEC.md 5.5. Test: `bash selfhost/pkg/tests/convert/run.sh` (ALL OK) and tests/cg_convert.niv.

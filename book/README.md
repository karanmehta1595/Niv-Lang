# Learn Niv-Lang: the Book

This book teaches the Niv programming language in simple English, one small step at a time, with practice. The idea is the same as Rust's "The Book": read, write, run, change. (The first version was written in Hinglish; that copy is in `book-hinglish/` in the repository.)

Every chapter has small examples (code plus the real output), a "Note" section, and 3-4 **Exercises** with **Answers**. Try the exercise first, then look at the answer.

**Promise:** every example in this book was really run with the real `nivc` compiler (176 code pieces in chapters 0-14 and 69 in chapters 15-22), and the output shown is what came out. If something does not work in Niv yet, it is not written in the book. The explanations are in English; the sample programs still print some Hindi/Hinglish words such as "Namaste", because the output was copied exactly from the real runs.

## Contents

| # | Chapter | What you will learn |
|---|---|---|
| 0 | [Before you start](00_shuru.md) | What Niv is, `niv run`, how to read the book |
| 1 | [Hello! `print`](01_hello.md) | `print`, `print!`, notes (`#`) |
| 2 | [Variables: `let`](02_let.md) | `let`, changing values, `const`, kinds |
| 3 | [Numbers](03_numbers.md) | Int, Float, arithmetic, `math`, sizes |
| 4 | [Text and Char](04_text.md) | String, `{x}`, text functions, Char |
| 5 | [Decisions](05_if.md) | Bool, `if`/`elif`/`else`, `and`/`or`/`not`, `match` |
| 6 | [Loops](06_loops.md) | `repeat`, `for`, `while`, `forever`, `break`, `continue` |
| 7 | [Functions](07_functions.md) | `fn`, `return`, `&`, closures `x => ...` |
| 8 | [List, Map, Set](08_list_map.md) | list functions, `map`/`filter`/`fold`, Map, Set |
| 9 | [struct, enum, match](09_struct_enum.md) | your own types, struct functions, enum |
| 10 | [Option and Result](10_option_result.md) | `some`/`none`, `ok`/`fail`, `?` |
| 11 | [Files and keyboard](11_files_input.md) | `ask`, `stdin`, `files`, `args` |
| 12 | [Packages](12_package.md) | many files, `pack.kind`, `src/main.niv`, `niv new` |
| 13 | [Mistakes and tests](13_galtiyan.md) | reading errors, `test`/`assert`, `niv test` |
| 14 | [A small project](14_project.md) | put it all together: a class report |
| 15 | [Traits](15_traits.md) | `trait`, "anything that can do this", one function for many structs |
| 16 | [Generics](16_generics.md) | `of T`, `Stack of Int`, `Pair of A to B`, `enum Maybe of T` |
| 17 | [Threads](17_threads.md) | `threads.spawn`, `wait`, `parallel`, `Shared`, `Chan`, and `detach` (of a package, not a thread) |
| 18 | [JSON, hash, base64](18_json.md) | `json.parse`, `get_text`, `dig`, `json.write`, `hash.sha256`, `base64` |
| 19 | [Regex and URL](19_regex.md) | `regex.matches/find/find_all/groups/replace/split`, `url.parts/query/encode/decode` |
| 20 | [Network: http, net](20_http.md) | `http.get/post`, `net.listen_once/send`, your own small server |
| 21 | [db: a small database](21_db.md) | `db.set/get/has/keys/count/all/remove/clear` |
| 22 | [A short intro to UI](22_ui.md) | `window`, `Panel`, `Button`, `NV_WIN_DUMP=1` |

New to programming? Read from chapter 0 in order. If you already know how to code, you can start at chapter 7. Chapters 15-22 are advanced topics: finish chapter 14 first.

## What the book does not cover yet

- **Full UI (windows):** chapter 22 is only a short introduction (`window`, `Panel`, `Button`). The real window opens only on a Mac and has not been seen on screen yet, so the outputs in chapter 22 were checked from the window "map" (`NV_WIN_DUMP=1`).
- **`http.get` for `https://` (the internet):** this uses the outside internet and the `curl` program and was not tested here, so chapter 20 only covers your own computer (`127.0.0.1`).
- `niv repl` and `niv lsp` (tools): see `examples/lessons/36_doc_and_repl.md` and `38_language_server.md`.
- Set / Deque / Heap: see `examples/lessons/29_set_deque_heap.niv`.

## One small note

In this book, anyone who is learning is simply "you". The real way to learn: **write, run, change, break it and see**.

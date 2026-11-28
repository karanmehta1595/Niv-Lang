# Niv seekho - kitaab

Ye kitaab Niv programming language sikhane ke liye hai. Simple Hinglish, ek-ek kadam, practice ke saath. Rust ki "The Book" jaisi soch: padho, likho, chalao, badlo. 

Har chapter mein chhote example (code + asli output), "Dhyan do", aur 3-4 **Abhyas** hain jinke **Jawab** saath mein diye hain. Pehle khud karo, phir jawab dekho.

**Pakka wada:** is kitaab ka har example (chapters 0-14 ke 176 aur chapters 15-22 ke 69 code ke tukde) asli `nivc` se sach-much chalaya gaya, aur jo output likha hai wahi aaya. Jo cheez Niv mein abhi chalti nahi, wo kitaab mein nahi likhi.

## Fehrist (chapters)

| # | Chapter | Kya seekhoge |
|---|---|---|
| 0 | [Shuru karne se pehle](00_shuru.md) | Niv kya hai, `niv run`, kitaab kaise padhein |
| 1 | [Hello! `print`](01_hello.md) | `print`, `print!`, notes (`#`) |
| 2 | [Variable: `let`](02_let.md) | `let`, badalna, `const`, kinds |
| 3 | [Numbers](03_numbers.md) | Int, Float, hisaab, `math`, sizes |
| 4 | [Text aur Char](04_text.md) | String, `{x}`, text ke kaam, Char |
| 5 | [Faisle](05_if.md) | Bool, `if`/`elif`/`else`, `and`/`or`/`not`, `match` |
| 6 | [Loops](06_loops.md) | `repeat`, `for`, `while`, `forever`, `break`, `continue` |
| 7 | [Functions](07_functions.md) | `fn`, `return`, `&`, closure `x => ...` |
| 8 | [List, Map, Set](08_list_map.md) | list ke kaam, `map`/`filter`/`fold`, Map, Set |
| 9 | [struct, enum, match](09_struct_enum.md) | apne type, struct ke function, enum |
| 10 | [Option aur Result](10_option_result.md) | `some`/`none`, `ok`/`fail`, `?` |
| 11 | [Files aur keyboard](11_files_input.md) | `ask`, `stdin`, `files`, `args` |
| 12 | [Package](12_package.md) | kai files, `pack.kind`, `src/main.niv`, `niv new` |
| 13 | [Galtiyan aur test](13_galtiyan.md) | errors padhna, `test`/`assert`, `niv test` |
| 14 | [Chhota project](14_project.md) | sab jodkar "kaksha ka report" |
| 15 | [Trait](15_traits.md) | `trait`, "jo ye kaam kar sake", ek function kai struct par |
| 16 | [Generics](16_generics.md) | `of T`, `Stack of Int`, `Pair of A to B`, `enum Maybe of T` |
| 17 | [Threads](17_threads.md) | `threads.spawn`, `wait`, `parallel`, `Shared`, `Chan`, aur `detach` (package ka, thread nahi) |
| 18 | [JSON, hash, base64](18_json.md) | `json.parse`, `get_text`, `dig`, `json.write`, `hash.sha256`, `base64` |
| 19 | [Regex aur URL](19_regex.md) | `regex.matches/find/find_all/groups/replace/split`, `url.parts/query/encode/decode` |
| 20 | [Network: http, net](20_http.md) | `http.get/post`, `net.listen_once/send`, apna chhota server |
| 21 | [db: chhota database](21_db.md) | `db.set/get/has/keys/count/all/remove/clear` |
| 22 | [UI ka chhota parichay](22_ui.md) | `window`, `Panel`, `Button`, `NV_WIN_DUMP=1` |

Naye ho to chapter 0 se line se padho. Pehle se code aata ho to chapter 7 se bhi shuru kar sakte ho. Chapters 15-22 aage ke (khaas) vishay hain: chapter 14 tak pakka karke hi inhe padho.

## Kitaab mein abhi kya nahi hai

- **UI (window) ki poori jaankari**: chapter 22 mein sirf chhota parichay hai (`window`, `Panel`, `Button`). Aur words ke liye `selfhost/UI_WORDS.md` aur `selfhost/UI_MAP.md` dekho. Asli window sirf Mac par khulti hai aur Karan ne abhi nahi dekhi, isliye chapter 22 ke output window ke "naqshe" (`NV_WIN_DUMP=1`) se jaanche gaye hain.
- **`https://` (internet) wala `http.get`**: ye bahar ke internet aur program `curl` par chalta hai, aur yahan jaanch nahi hui, isliye chapter 20 mein sirf apne computer ke andar ka (`127.0.0.1`) hissa hai.
- `niv repl` aur `niv lsp` (tools): `examples/lessons/36_doc_and_repl.md`, `38_language_server.md`.
- Set / Deque / Heap: `examples/lessons/29_set_deque_heap.niv`.


## Ek chhoti baat

Is kitaab mein `Master` ka matlab Karan hai. Jo bhi seekhe, wo bas "tum" hai. Seekhne ka asli tareeka: **likho, chalao, badlo, tod ke dekho**.

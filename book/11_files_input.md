# Chapter 11 - Files and asking from the keyboard

Until now we wrote all the numbers of the program ourselves. In this chapter the program will **ask from the keyboard** and read and write **files**.

## Asking from the keyboard: `ask`

```niv
let naam = ask("Tera naam? ")
let umar = ask_int("Umar? ")
print("Namaste {naam}, agle saal tum {umar + 1} ke ho jaoge")
```
```input
Asha
12
```
```text
Tera naam? Umar? Namaste Asha, agle saal tum 13 ke ho jaoge
```

- `ask("...")` asks for text.
- `ask_int("...")` asks for an Int, `ask_float("...")` for a Float. If you type something wrong it asks again.
- The "input" box above holds the answers you will type on the keyboard (Asha, 12). In the output, the questions ("Tera naam?") and the result after them are shown together.

## Until you write "stop"

The second input of `ask_int` is a "stop word". When you write that word, the `forever` loop stops and the program continues after the loop.

```niv
let total = 0
forever {
    let n = ask_int("number (rukne ke liye stop): ", "stop")
    total += n
    print("ab tak", total)
}
print("jod", total)
```
```input
4
6
stop
```
```text
number (rukne ke liye stop): ab tak 4
number (rukne ke liye stop): ab tak 10
number (rukne ke liye stop): jod 10
```

(In the output the question and the answer look joined on one line, because here we give your typed answers through "input". In a real terminal, when you type, a new line comes after every question.)

## `stdin` - reading line by line

`stdin.read_line()` reads one line. When the lines are finished it gives `none`. (Remember Option?)

```niv
import { stdin }

let total = 0
forever {
    let line = stdin.read_line()
    match line {
        some s { total += s.parse_int().otherwise(0) }
        none { break }
    }
}
print("jod", total)
```
```input
5
6
7
```
```text
jod 18
```

## Writing and reading a file

File jobs are in the `files` library: `import { files }`. All of them are "this job can fail" kind, so they give a **Result**.

```niv
import { files }

let _w = files.write("note.txt", "pehli line\ndusri line\n")
print(files.exists("note.txt"))
let text = files.read("note.txt").otherwise("")
print(text)
```
```text
true
pehli line
dusri line
```

- `files.write(name, text)` makes a new file (and wipes the old one if it exists).
- `files.read(name)` the whole file as text.
- `files.exists(name)` - is it there or not (`true`/`false`).
- `files.size(name)` - how many bytes the file is (this also gives a Result, like `ok(13)`).

Adding to a file, and going line by line:

```niv
import { files }

let _a = files.write("list.txt", "aam\n")
let _b = files.append("list.txt", "kela\n")
let _c = files.append("list.txt", "seb\n")
let lines = files.lines("list.txt").otherwise([])
print(lines)
for l in lines {
    print("-", l)
}
print(files.size("list.txt"))
let _d = files.delete("list.txt")
print(files.exists("list.txt"))
```
```text
["aam", "kela", "seb"]
- aam
- kela
- seb
ok(13)
false
```

## A file that is not there

```niv
import { files }

match files.read("nahi_hai.txt") {
    ok s { print(s) }
    fail why { print("galti:", why) }
}
```
```text
galti: cannot read 'nahi_hai.txt': it does not exist
```

The program does not crash, it gives a `fail` with the reason. You decide what to do next.

## Talking through the command line (`args`)

When you run the program you can write some words after the file: `niv run main.niv one two`. The program reads them with `args`.

```niv
import { args }

print(args.count())
print(args.list())
print(args.get(0))
```
```args
one two
```
```text
2
["one", "two"]
some("one")
```

## More useful libraries

Every library needs `import { name }` (at the very top of the file).

```niv
import { math, env }

print(math.gcd(12, 18))
print(env.has("HOME"))
```
```text
6
true
```

There are more: `time` (time), `random` (random numbers), `path`, `json`, `process`... Their full list is in `selfhost/STDLIB.md`.

## Note

- For a library, always write `import { name }` at the top of the file. This shows which libraries the program uses. (Right now Niv runs some libraries even without an import, but the good habit is to write the import.)
- All file jobs give a Result: open them with `.otherwise(...)` or `match`.
- Think before writing to a file: `write` wipes the old file, `append` does not.

## Exercises

1. Ask a name with `ask` and print `"Salam <name>"`.
2. Ask two numbers with `ask_int` and print their sum.
3. Write two lines in a file `diary.txt` (`write` and `append`), then read them with `lines` and print them, then delete the file.
4. Read all lines from `stdin` and say how many lines came (with a counter).

### Answers

**1.**

```niv
let naam = ask("Naam? ")
print("Salam {naam}")
```
```input
Asha
```
```text
Naam? Salam Asha
```

**2.**

```niv
let a = ask_int("pehla: ")
let b = ask_int("doosra: ")
print("jod", a + b)
```
```input
20
22
```
```text
pehla: doosra: jod 42
```

**3.**

```niv
import { files }

let _a = files.write("diary.txt", "aaj maine Niv seekha\n")
let _b = files.append("diary.txt", "kal aur seekhunga\n")
for l in files.lines("diary.txt").otherwise([]) {
    print(l)
}
let _c = files.delete("diary.txt")
```
```text
aaj maine Niv seekha
kal aur seekhunga
```

**4.**

```niv
import { stdin }

let count = 0
forever {
    match stdin.read_line() {
        some _s { count += 1 }
        none { break }
    }
}
print("lines:", count)
```
```input
ek
do
teen
chaar
```
```text
lines: 4
```

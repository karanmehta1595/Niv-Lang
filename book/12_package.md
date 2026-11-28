# Chapter 12 - Packages: a program made of many files

A small program fits in one file. Writing a big program in one file is like putting a whole book on a single page. So we split the program into many files. Such a folder is called a **package**.

## The map of a package

```
dukaan/
    pack.kind          <- introduction of the package (name, version)
    src/
        main.niv       <- the program starts here
        greetings.niv  <- the other files (only functions, structs, enums, consts)
        bill.niv
```

- `pack.kind` has simple lines: `name = "dukaan"` and so on.
- `src/main.niv` is the **main file**. When the package runs, only its "open" lines (the ones outside functions) run.
- The other files only make things: `fn`, `struct`, `enum`, `const`, `test`. You do **not** write open lines like `print(...)` in them.

## The first package

Below is a whole package. After every `--- name` comes the code of that file.

```package
--- pack.kind
name = "dukaan"
version = "1.0.0"
year = "2026"
--- src/main.niv
let item = "kela"
print(greeting(item))
print("bill:", bill(12, 5))
--- src/greetings.niv
fn greeting(name: String) -> String {
    "Swagat hai, {name} ke grahak!"
}
--- src/bill.niv
const GST = 5

fn bill(qty: Int, price: Int) -> Int {
    let base = qty * price
    base + base * GST / 100
}
```
```text
Swagat hai, kela ke grahak!
bill: 63
```

Look: in `main.niv` we called `greeting` and `bill` **without any import**. All the functions in a package's `src/` can see each other directly.

Go inside the package folder and run it:

```sh
cd dukaan
niv run
```

## Making a new package

```sh
niv new dukaan
```

This makes the `dukaan` folder, `pack.kind` and a small `src/main.niv` that prints "Hello". To run it use `niv run dukaan`.

## Calling by the file name

You can also call a function as `file.function()`. This shows clearly which file the function is from.

```package
--- pack.kind
name = "jod"
version = "1.0.0"
year = "2026"
--- src/main.niv
print(mera.square(7))
print(square(5))
--- src/mera.niv
fn square(x: Int) -> Int {
    x * x
}
```
```text
49
25
```

Both `mera.square(7)` and plain `square(7)` work.

## Mistake: an open line in another file

```package
--- pack.kind
name = "galat"
version = "1.0.0"
year = "2026"
--- src/main.niv
print("shuru")
--- src/dusri.niv
print("main ke bahar likhi")
```
```error
top-level code can only be written in the main file
```

Niv said it clearly: open lines only in the main file.

## Running one file on its own

Even inside a package you can run a single file directly: `niv run src/bill.niv`. Then only the open lines of that file run (for trying it out). To run the package, use `niv run` inside the folder.

## Folders inside folders

Inside `src/` you can make more folders (like `src/tools/math.niv`). Niv finds all the files.

## Note

- The name of the entry file is `main.niv`.
- Open lines only in `main.niv`.
- Writing `file.function()` shows which file a function is from.
- In `pack.kind` you write `name`, `version`, `year`.

## Exercises

1. Make a package `salaam` with `main.niv` and `batein.niv`. `batein.niv` has `fn namaste(naam: String) -> String`, and `main.niv` calls it.
2. In `batein.niv` make a `const SHEHER = "Indore"` and a function that uses it. Call it from `main.niv`.
3. Three files: `main.niv`, `ganit.niv` (add and multiply functions), `dikhao.niv` (a function that prints nicely). `main.niv` should join both and show `3 + 4` and `3 * 4`.
4. Use `niv new` and `niv run` on your own computer: `niv new mera`, then `niv run mera`. What was written?

### Answers

**1.**

```package
--- pack.kind
name = "salaam"
version = "1.0.0"
year = "2026"
--- src/main.niv
print(namaste("Asha"))
--- src/batein.niv
fn namaste(naam: String) -> String {
    "Namaste {naam}!"
}
```
```text
Namaste Asha!
```

**2.**

```package
--- pack.kind
name = "sheher"
version = "1.0.0"
year = "2026"
--- src/main.niv
print(mera_sheher())
--- src/batein.niv
const SHEHER = "Indore"

fn mera_sheher() -> String {
    "Mera sheher {SHEHER} hai"
}
```
```text
Mera sheher Indore hai
```

**3.**

```package
--- pack.kind
name = "teen"
version = "1.0.0"
year = "2026"
--- src/main.niv
dikhao("jod", jod(3, 4))
dikhao("guna", guna(3, 4))
--- src/ganit.niv
fn jod(a: Int, b: Int) -> Int {
    a + b
}

fn guna(a: Int, b: Int) -> Int {
    a * b
}
--- src/dikhao.niv
fn dikhao(naam: String, v: Int) {
    print("== {naam}: {v} ==")
}
```
```text
== jod: 7 ==
== guna: 12 ==
```

**4.** Do this on your own computer. After `niv new mera`, `niv run mera` writes `Hello from mera!` (we ran it this way and saw it).

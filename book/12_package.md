# Chapter 12 - Package: kai files ka program

Chhote program ek file mein ho jate hain. Bada program ek file mein likhna aisa hai jaise poori kitaab ek hi page par. Isliye hum program ko kai files mein baant dete hain. Aise folder ko **package** kehte hain.

## Package ka naksha

```
dukaan/
    pack.kind          <- package ka parichay (naam, version)
    src/
        main.niv       <- program yahan se shuru hota hai
        greetings.niv  <- baaki files (sirf function, struct, enum, const)
        bill.niv
```

- `pack.kind` mein simple lines: `name = "dukaan"` waghera.
- `src/main.niv` **mukhya file** hai. Package chalane par sirf iski "khuli" lines (function ke bahar wali) chalti hain.
- Baaki files mein sirf cheezein banti hain: `fn`, `struct`, `enum`, `const`, `test`. Unme `print(...)` jaisi khuli line **nahi** likhte.

## Pehla package

Neeche ek poora package hai. Har `--- naam` ke baad us file ka code hai.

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

Dekho: `main.niv` mein `greeting` aur `bill` ko **bina import** ke bulaya. Package ke `src/` ke saare function ek-doosre ko seedha dikhte hain.

Package folder ke andar jakar chalate hain:

```sh
cd dukaan
niv run
```

## Naya package banana

```sh
niv new dukaan
```

Ye `dukaan` folder, `pack.kind` aur ek chhoti `src/main.niv` bana deta hai jisme "Hello" likha hota hai. Chalane ke liye `niv run dukaan`.

## File ke naam se bulana

Function ko `file.function()` likh kar bhi bula sakte ho. Isse saaf dikhta hai ki function kis file ka hai.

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

`mera.square(7)` aur seedha `square(7)` dono chalte hain.

## Galti: doosri file mein khuli line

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

Niv ne saaf bataya: khuli line sirf main file mein.

## Ek file akeli chalana

Package ke andar bhi kisi ek file ko seedha chala sakte ho: `niv run src/bill.niv`. Tab sirf us file ki khuli lines chalti hain (khud ko try karne ke liye). Package chalana ho to folder ke andar `niv run`.

## Folder ke andar folder

`src/` ke andar aur folders bana sakte ho (jaise `src/tools/math.niv`). Niv sab files dhoondh leta hai.

## Dhyan do

- Entry file ka naam `main.niv` hai.
- Khuli lines sirf `main.niv` mein.
- `file.function()` likhne se pata chalta hai function kis file ka hai.
- `pack.kind` mein `name`, `version`, `year` likhte hain.

## Abhyas

1. Ek package `salaam` banao jisme `main.niv` aur `batein.niv` ho. `batein.niv` mein `fn namaste(naam: String) -> String` ho, aur `main.niv` usse bulaye.
2. `batein.niv` mein ek `const SHEHER = "Indore"` aur ek function jo usse use kare banao. `main.niv` se bulao.
3. Teen files: `main.niv`, `ganit.niv` (jod, guna function), `dikhao.niv` (sundar print wala function). `main.niv` dono ko mila kar `3 + 4` aur `3 * 4` dikhaye.
4. `niv new` aur `niv run` ka istemaal apne computer par khud karo: `niv new mera`, phir `niv run mera`. Kya likha aaya?

### Jawab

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

**4.** Ye apne computer par karna hai. `niv new mera` ke baad `niv run mera` `Hello from mera!` likhta hai (hum ne isi tarah chalakar dekha).

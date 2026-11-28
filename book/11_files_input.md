# Chapter 11 - Files aur keyboard se poochna

Ab tak program ke saare numbers hum khud likhte the. Is chapter mein program **keyboard se poochega** aur **files** padhega-likhega.

## Keyboard se poochna: `ask`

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

- `ask("...")` text poochta hai.
- `ask_int("...")` Int, `ask_float("...")` Float. Galat likha to dobara poochta hai.
- Upar "input" wale dibbe mein wo jawab hain jo tum keyboard par type karoge (Asha, 12). Output mein sawal ("Tera naam?") aur uske baad ka natija saath dikhta hai.

## Jab tak "stop" na likhe

`ask_int` ka doosra input ek "rukne ka shabd" hota hai. Wo shabd likhte hi `forever` loop ruk jata hai aur program loop ke baad wali line se aage chalta hai.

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

(Output mein sawal aur jawab ek hi line mein jud gaye dikhte hain, kyunki yahan tumhare type kiye jawab hum "input" se de rahe hain. Asli terminal mein tum type karte ho to har sawal ke baad nayi line aati hai.)

## `stdin` - line-line padhna

`stdin.read_line()` ek line padhta hai. Line khatam ho gayi to `none`. (Option yaad hai?)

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

## File likhna aur padhna

File ke kaam `files` library mein hain: `import { files }`. Ye sab "kaam fail ho sakta hai" wale hain, isliye **Result** dete hain.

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

- `files.write(naam, text)` nayi file banata hai (purani ho to mita ke).
- `files.read(naam)` poori file text mein.
- `files.exists(naam)` - hai ya nahi (`true`/`false`).
- `files.size(naam)` - file kitne bytes ki hai (ye bhi Result deta hai, jaise `ok(13)`).

Jodna aur line-line:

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

## Jo file nahi hai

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

Program girta nahi, balki `fail` ke saath wajah deta hai. Tum tay karte ho ki aage kya karna hai.

## Command line se baatein (`args`)

Program chalate waqt file ke baad kuch shabd likh sakte ho: `niv run main.niv one two`. Program unhe `args` se padhta hai.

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

## Aur kuch kaam ki libraries

Har library ko `import { naam }` likhna padta hai (file ke sabse upar).

```niv
import { math, env }

print(math.gcd(12, 18))
print(env.has("HOME"))
```
```text
6
true
```

Aur bhi hain: `time` (waqt), `random` (ittefaq se number), `path`, `json`, `process`... Unki poori list `selfhost/STDLIB.md` mein hai.

## Dhyan do

- Library ke liye hamesha file ke upar `import { naam }` likho. Isse dikhta hai ki program kaun si libraries use karta hai. (Abhi Niv kuch libraries bina import ke bhi chala deta hai, par achhi aadat import likhna hi hai.)
- Sab file ke kaam Result dete hain: `.otherwise(...)` ya `match` se kholo.
- File mein likhne se pehle soch lo: `write` purani file ko mita deta hai, `append` nahi.

## Abhyas

1. `ask` se naam poocho aur `"Salam <naam>"` print karo.
2. Do numbers `ask_int` se poocho aur unka jod print karo.
3. Ek file `diary.txt` mein do line likho (`write` aur `append`), phir `lines` se padhkar print karo, phir file delete kar do.
4. `stdin` se saari lines padho aur batao kitni lines aayi (ek counter se).

### Jawab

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

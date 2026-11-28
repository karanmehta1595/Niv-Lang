# Chapter 2 - Variable: `let`

Variable ek **dibba** hai jisme tum koi cheez rakhte ho aur use naam dete ho. Naya dibba banane ke liye `let` likhte hain.

```niv
let naam = "Karan"
let umar = 26
print(naam, umar)
```
```text
Karan 26
```

`let naam = "Karan"` ka matlab: "ek naya dibba bana, uska naam `naam`, usme `"Karan"` rakh."

## Dibbe ki cheez badalna

Naya dibba `let` se banta hai. Jab dibba pehle se bana ho aur sirf uski cheez badalni ho, to `let` **nahi** likhte.

```niv
let umar = 26
umar = 27
print(umar)
umar += 1
print(umar)
umar -= 3
print(umar)
```
```text
27
28
25
```

- `umar = 27` - dibbe mein 27 rakh do.
- `umar += 1` - dibbe mein 1 jod do (`umar = umar + 1` ka chhota roop).
- Aise hi `-=` (ghatao), `*=` (guna), `/=` (bhaag).

Kyun `let` aur bina `let` alag hain? Bade program mein ek nazar mein pata chalta hai: `let` dikha to "yahan naya dibba bana", `let` nahi dikha to "yahan sirf badla".

## Galti: `let` bhoole to?

```niv
x = 5
print(x)
```
```error
'x' is not made yet
a new variable is made with let
```

Niv saaf bolta hai: naya variable `let` se banta hai.

## Naye dibbe se purana chhup jata hai

Same naam se dobara `let` likho to naya dibba banta hai, purana chhup jata hai (ise *shadowing* kehte hain). Naye dibbe mein dusre type ki cheez bhi rakh sakte ho.

```niv
let x = 5
print(x)
let x = "paanch"
print(x)
```
```text
5
paanch
```

## Naam mein space

Niv mein naam mein space bhi chalta hai! Poora hissa ek hi naam hota hai.

```niv
let total marks = 450
let pass marks = 33
print(total marks, pass marks)
print(total marks - pass marks)
```
```text
450 33
417
```

## Ek line mein do dibbe

```niv
let a, b = 1, 2
print(a, b)
let (x, y) = (10, 20)
print(x + y)
```
```text
1 2
30
```

Comma se alag-alag naam, aur barabar ginti ki values. Bracket `( )` wali values ek **tuple** hai (do cheezein ek saath); `let (x, y) = (10, 20)` use khol deta hai.

## `const` - jo kabhi nahi badalta

Kuch cheezein pakki hoti hain, jaise pi. Unke liye `const`, file ke sabse upar (kisi `{ }` ke bahar).

```niv
const PI = 3.14
let r = 2.0
print(PI * r * r)
```
```text
12.56
```

## Kisme kya rakh sakte ho?

Har cheez ka ek *kind* hota hai: `Int` (poora number), `Float` (point wala number), `String` (text), `Bool` (`true`/`false`). Niv khud pehchan leta hai, par tum likh bhi sakte ho:

```niv
let umar: Int = 12
let height: Float = 4.5
let naam: String = "Asha"
let khush: Bool = true
print(umar, height, naam, khush)
```
```text
12 4.5 Asha true
```

Dusre kind ki cheez rakhne ki koshish karo to error:

```niv
let umar = 12
umar = "bara"
print(umar)
```
```error
'umar' holds Int but this value is String
```

## Dhyan do

- Naya = `let`. Badalna = bina `let`.
- Jis variable ko kabhi padha hi nahi, uske liye Niv warning deta hai. Agar jaan-boojh ke chhodna ho to naam `_` se shuru karo, jaise `_kaam`.
- Variable ka naam kaam batane wala rakho: `umar`, `total marks`.

## Abhyas

1. Apna naam aur umar variable mein rakho aur `print` karo.
2. Ek variable `score = 10` banao, usme 5 jodo, phir 2 se guna karo (`*=`), aur print karo.
3. Do variable `a = 7` aur `b = 3` banao. Unka jod, ghatav aur guna ek hi `print` mein likho.
4. `let x = 1`, phir `let x = x + 1` do baar likho. Aakhir mein x kitna hai?

### Jawab

**1.**

```niv
let naam = "Karan"
let umar = 26
print(naam, umar)
```
```text
Karan 26
```

**2.**

```niv
let score = 10
score += 5
score *= 2
print(score)
```
```text
30
```

**3.**

```niv
let a = 7
let b = 3
print(a + b, a - b, a * b)
```
```text
10 4 21
```

**4.**

```niv
let x = 1
let x = x + 1
let x = x + 1
print(x)
```
```text
3
```

Har `let x` naya dibba banata hai, aur naya dibba purane x se shuru hota hai.

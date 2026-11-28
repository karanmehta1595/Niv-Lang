# Chapter 2 - Variables: `let`

A variable is a **box** where you keep something and give it a name. To make a new box, write `let`.

```niv
let naam = "Karan"
let umar = 26
print(naam, umar)
```
```text
Karan 26
```

`let naam = "Karan"` means: "make a new box, call it `naam`, and put `"Karan"` in it."

## Changing what is in the box

A new box is made with `let`. When the box already exists and you only want to change what is inside, you do **not** write `let`.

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

- `umar = 27` - put 27 in the box.
- `umar += 1` - add 1 to the box (a short form of `umar = umar + 1`).
- In the same way: `-=` (subtract), `*=` (multiply), `/=` (divide).

Why are `let` and no `let` different? In a big program you can see at a glance: if you see `let`, "a new box is made here"; if there is no `let`, "something is only changed here".

## Mistake: what if you forget `let`?

```niv
x = 5
print(x)
```
```error
'x' is not made yet
a new variable is made with let
```

Niv says it clearly: a new variable is made with `let`.

## A new box hides the old one

If you write `let` again with the same name, a new box is made and the old one is hidden (this is called *shadowing*). The new box can even hold a different type of thing.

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

## Spaces in names

In Niv, a name can contain spaces too! The whole part is one name.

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

## Two boxes in one line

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

Names are separated by commas, with the same number of values. The values in brackets `( )` are a **tuple** (two things together); `let (x, y) = (10, 20)` opens it up.

## `const` - something that never changes

Some things are fixed, like pi. For these use `const`, at the very top of the file (outside any `{ }`).

```niv
const PI = 3.14
let r = 2.0
print(PI * r * r)
```
```text
12.56
```

## What can you keep in a box?

Every thing has a *kind*: `Int` (whole number), `Float` (number with a point), `String` (text), `Bool` (`true`/`false`). Niv finds this out itself, but you can also write it:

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

If you try to put a different kind of thing in, you get an error:

```niv
let umar = 12
umar = "bara"
print(umar)
```
```error
'umar' holds Int but this value is String
```

## Note

- New = `let`. Change = no `let`.
- If you never read a variable, Niv gives a warning. If you leave it on purpose, start the name with `_`, like `_kaam`.
- Give a variable a name that tells what it is for: `umar`, `total marks`.

## Exercises

1. Keep your name and age in variables and `print` them.
2. Make a variable `score = 10`, add 5 to it, then multiply by 2 (`*=`), and print it.
3. Make two variables `a = 7` and `b = 3`. Print their sum, difference and product in one `print`.
4. Write `let x = 1`, then `let x = x + 1` two times. What is x at the end?

### Answers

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

Every `let x` makes a new box, and the new box starts from the old x.

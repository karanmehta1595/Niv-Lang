# Chapter 9 - `struct`, `enum` and `match`

Until now, things were in separate boxes. A **struct** joins many things under one name, like a student's name and marks.

## Making a struct

```niv
struct Student {
    name
    marks
}

let s = Student("Asha", 80)
print(s)
print(s.name)
print(s.marks)
```
```text
Student { name: "Asha", marks: 80 }
Asha
80
```

- `struct Student { ... }` makes a new "type". Names start with a capital letter.
- `Student("Asha", 80)` makes a student (in the order of the fields).
- `s.name` reads one part.

Changing and comparing:

```niv
struct Point { x: Int, y: Int }

let p = Point(1, 2)
p.x += 10
print(p)
print(p == Point(11, 2))
```
```text
Point { x: 11, y: 2 }
true
```

You can also write it in one line (with a comma), and you can write the kind too (`x: Int`). `==` compares every part.

## Functions inside a struct

Write `fn` inside the struct. It can use the parts of the struct directly by name.

```niv
struct Bank {
    balance: Int

    fn deposit(n: Int) {
        balance += n
    }

    fn show() {
        print("balance", balance)
    }
}

let b = Bank(100)
b.deposit(50)
b.show()
```
```text
balance 150
```

## A starting value (`is`)

```niv
struct Cat {
    lives: Int is 9

    fn speak() {
        print("meow! meri {lives} jaanein hain")
    }
}

Cat().speak()
```
```text
meow! meri 9 jaanein hain
```

## enum - a few fixed options

An **enum** is a type that is exactly one of a few set options.

```niv
enum Light { Red Green Yellow }

let l = Light.Green
match l {
    Red { print("ruko") }
    Green { print("chalo") }
    Yellow { print("dheere") }
}
```
```text
chalo
```

## Values inside enum options

Every option can carry a value with it.

```niv
enum Shape {
    Circle(r: Float)
    Rect(w: Float, h: Float)
    Empty
}

fn area(s: Shape) -> Float {
    match s {
        Circle(r) { 3.14 * r * r }
        Rect(w, h) { w * h }
        Empty { 0.0 }
    }
}

print(area(Circle(2.0)))
print(area(Rect(2.0, 3.0)))
print(area(Empty))
```
```text
12.56
6.0
0.0
```

`match` opens the option and gives a name to its value (`r` in `Circle(r)`).

## `if x is ...`

If you only want to look at one option:

```niv
enum Shape {
    Circle(r: Float)
    Rect(w: Float, h: Float)
}
let sh = Rect(1.0, 2.0)
if sh is Rect(w, h) {
    print("rect", w, h)
} else {
    print("rect nahi hai")
}
```
```text
rect 1.0 2.0
```

## More ways to use `match`

A guard (`if`) and two values together:

```niv
fn kaisa(n: Int) -> String {
    match n {
        0 { "zero" }
        v if v < 0 { "ulta" }
        1..9 { "chhota" }
        err { "bada" }
    }
}
print(kaisa(0), kaisa(-4), kaisa(5), kaisa(50))
```
```text
zero ulta chhota bada
```

```niv
let jodi = ("Raj", 5)
match jodi {
    ("Raj", n) { print("Raj ke paas", n) }
    err { print("koi aur") }
}
```
```text
Raj ke paas 5
```

## Your own print

If you write nothing, `print(struct)` shows everything. If you want your own way of showing, write `fn text()` inside the struct:

```niv
struct Dost {
    naam: String
    umar: Int

    fn text() -> String {
        "{naam} ({umar})"
    }
}
print(Dost("Ravi", 12))
```
```text
Ravi (12)
```

## Note

- `struct` and `enum` are written only at the top of the file (top level).
- In a function inside a struct, write the names of the parts directly (`balance`, no `self.` needed).
- Call a function that changes things like `b.deposit(50)`.

## Exercises

1. Make a `struct Kitaab` (book) with `naam` and `pages`. Make one book and print it.
2. Make a `Rectangle` struct (`w`, `h`) with a `fn area()`. Print `Rectangle(3, 4).area()`.
3. Make `enum Din { Somvar Mangalvar Budhvar }`. With `match`: if it is Somvar print "shuru" (start), otherwise "aage" (next).
4. Make a `Counter` struct with `n: Int is 0`, `fn badhao()` (n += 1), and `fn dikhao()` (show). Increase it three times and show it.

### Answers

**1.**

```niv
struct Kitaab { naam: String, pages: Int }
let k = Kitaab("Niv seekho", 120)
print(k)
```
```text
Kitaab { naam: "Niv seekho", pages: 120 }
```

**2.**

```niv
struct Rectangle {
    w: Int
    h: Int

    fn area() -> Int {
        w * h
    }
}
print(Rectangle(3, 4).area())
```
```text
12
```

**3.**

```niv
enum Din { Somvar Mangalvar Budhvar }
let aaj = Din.Somvar
match aaj {
    Somvar { print("shuru") }
    err { print("aage") }
}
```
```text
shuru
```

**4.**

```niv
struct Counter {
    n: Int is 0

    fn badhao() {
        n += 1
    }

    fn dikhao() {
        print("n =", n)
    }
}
let c = Counter()
c.badhao()
c.badhao()
c.badhao()
c.dikhao()
```
```text
n = 3
```

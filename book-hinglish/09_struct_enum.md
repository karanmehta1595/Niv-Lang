# Chapter 9 - `struct`, `enum` aur `match`

Ab tak cheezein alag-alag dibbon mein thi. **struct** kai cheezein ek naam ke neeche jodta hai, jaise ek student ka naam aur marks.

## struct banana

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

- `struct Student { ... }` ek naya "type" banata hai. Naam bade akshar se shuru karte hain.
- `Student("Asha", 80)` ek student banata hai (field ke order mein).
- `s.name` se ek hissa padho.

Badalna aur compare karna:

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

Ek line mein bhi likh sakte ho (comma se), aur kind bhi likh sakte ho (`x: Int`). `==` har hissa milata hai.

## struct ke andar function

Struct ke andar `fn` likho. Wo struct ke hisson ko seedha naam se use kar sakta hai.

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

## Shuruaati value (`is`)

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

## enum - kuch fixed options

**enum** ek aisa type hai jo sirf kuch tay options mein se ek hota hai.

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

## enum ke options mein value

Har option apne saath value le sakta hai.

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

`match` option ko kholkar uski value ko naam deta hai (`Circle(r)` mein `r`).

## `if x is ...`

Sirf ek option dekhna ho to:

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

## `match` ke aur tareeke

Guard (`if`) aur do values ek saath:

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

## Apna print

Bina kuch likhe `print(struct)` poora dikhata hai. Aur apna dikhana chaho to struct ke andar `fn text()` likho:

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

## Dhyan do

- `struct` aur `enum` sirf file ke upar (top level) likhe jate hain.
- struct ke andar function mein hisse ke naam seedha likho (`balance`, `self.` ki zaroorat nahi).
- Kuch badalne wale kaam ko `b.deposit(50)` jaise bulao.

## Abhyas

1. `struct Kitaab` banao: `naam` aur `pages`. Ek kitaab banao aur print karo.
2. `Rectangle` struct banao (`w`, `h`) jisme `fn area()` ho. `Rectangle(3, 4).area()` print karo.
3. `enum Din { Somvar Mangalvar Budhvar }` banao. `match` se: Somvar ho to "shuru", baaki "aage".
4. `Counter` struct banao jisme `n: Int is 0`, `fn badhao()` (n += 1), aur `fn dikhao()`. Teen baar badhao aur dikhao.

### Jawab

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

# Chapter 15 - Trait: "jo ye kaam kar sake"

Socho school mein ek khel hai: "Jo bhi **bol** sakta hai, haath uthao!" Billi haath uthati hai, tota bhi, kutta bhi. Khel ko parwah nahi ki tum kaun ho. Bas ek sawal: *bol sakte ho?*

Niv mein is khel ka naam hai **trait**. Trait sirf ek **list** hai: "jo bhi ye function rakhta hai, wo meri team mein hai."

## Pehla trait

```niv
trait Shape {
    fn area() -> Float
    fn name() -> String
}

struct Circle {
    r: Float is 0.0
    fn area() -> Float { 3.0 * r * r }
    fn name() -> String { "circle" }
}

struct Square {
    side: Float is 0.0
    fn area() -> Float { side * side }
    fn name() -> String { "square" }
}

fn describe(x: Shape) {
    print("{x.name()} ka area {x.area()}")
}

describe(Circle(2.0))
describe(Square(3.0))
```
```text
circle ka area 12.0
square ka area 9.0
```

Kya hua?

- `trait Shape { ... }` ne sirf **naam** likhe: `area()` aur `name()`. Andar koi kaam nahi likha, sirf "ye functions chahiye".
- `Circle` aur `Square` ne apne-apne `area()` aur `name()` likhe. Kahin "implements" ya "Shape hai" likhna nahi pada. Niv khud dekh leta hai ki functions maujood hain.
- `describe(x: Shape)` ka matlab: "mujhe koi bhi struct do, bas wo `Shape` wale functions rakhta ho."

Ek hi `describe` dono ke liye chala. Yahi trait ki taakat hai: **ek code, kai tarah ke struct**.

## Trait mein extra bhi ho sakta hai

Struct trait se zyada functions rakh sakta hai. Trait sirf wahi maangta hai jo uski list mein hai.

```niv
trait Animal {
    fn speak() -> String
    fn legs() -> Int
}

struct Cat {
    name: String is "Mini"
    fn speak() -> String { "meow" }
    fn legs() -> Int { 4 }
    fn purr() -> String { "{name} purrs" }
}

struct Bird {
    fn speak() -> String { "tweet" }
    fn legs() -> Int { 2 }
}

fn intro(a: Animal) {
    print("main bolta hoon {a.speak()}, mere {a.legs()} pair hain")
}

intro(Cat())
intro(Bird())
print(Cat().purr())
```
```text
main bolta hoon meow, mere 4 pair hain
main bolta hoon tweet, mere 2 pair hain
Mini purrs
```

`purr()` `Animal` ki list mein nahi tha, par `Cat` ke paas hai, to `Cat().purr()` seedha chalta hai. Lekin `intro` ke andar `a.purr()` nahi likh sakte: `intro` ko sirf itna pata hai ki `a` ek `Animal` hai.

## Trait ka function input bhi le sakta hai

```niv
trait Greeter {
    fn greet(who: String) -> String
}

struct Hindi {
    fn greet(who: String) -> String { "Namaste {who}!" }
}

struct English {
    fn greet(who: String) -> String { "Hello {who}!" }
}

fn welcome(g: Greeter) {
    print(g.greet("Karan"))
}

welcome(Hindi())
welcome(English())
```
```text
Namaste Karan!
Hello Karan!
```

## Alag struct, same naam ka function (bina trait ke)

Trait ke bina bhi do struct mein ek hi naam ka function ho sakta hai. Niv sahi wala chun leta hai.

```niv
struct Cat {
    fn speak() { print("meow") }
}
struct Dog {
    fn speak() { print("woof") }
}
Cat().speak()
Dog().speak()
```
```text
meow
woof
```

## Dhyan do

- Trait mein sirf function ke **naam, inputs aur jawab ka kind** likhte hain, andar ka kaam nahi.
- Struct ko bolna nahi padta ki wo kaun sa trait hai. Functions hone chahiye, bas.
- Agar struct mein trait ka koi function nahi hai, to program nahi banta. Tab seedhe dekho: trait ki list mein kaun sa function hai jo struct mein likhna reh gaya.
- Trait ko function ke input mein likhte hain: `fn describe(x: Shape)`.

## Abhyas

1. `trait Speaker` banao jisme `fn say() -> String` ho. `Robot` aur `Parrot` struct banao, dono ka alag `say()`. Ek function `listen(s: Speaker)` likho jo `s.say()` print kare.
2. `trait Counter` banao: `fn count() -> Int`. `Pair` struct (2 numbers rakhe) aur `Trio` struct (3 numbers) banao, dono ka `count()` unke numbers ki ginti de. `show(c: Counter)` se dono print karo.
3. `Square` aur `Circle` wale `Shape` example mein ek aur struct `Rect` jodo (`w`, `h`, `area()`, `name()`). `describe(Rect(2.0, 5.0))` chalao.
4. `Cat` mein ek extra function `purr()` hai. Kya `intro(a: Animal)` ke andar `a.purr()` likh sakte ho? Jawab sochkar likho (chalao mat, sirf soch ke bolo kyun).

### Jawab

**1.**

```niv
trait Speaker {
    fn say() -> String
}
struct Robot {
    fn say() -> String { "beep boop" }
}
struct Parrot {
    fn say() -> String { "polly wants a cracker" }
}
fn listen(s: Speaker) {
    print(s.say())
}
listen(Robot())
listen(Parrot())
```
```text
beep boop
polly wants a cracker
```

**2.**

```niv
trait Counter {
    fn count() -> Int
}
struct Pair {
    a: Int is 0
    b: Int is 0
    fn count() -> Int { 2 }
}
struct Trio {
    a: Int is 0
    b: Int is 0
    c: Int is 0
    fn count() -> Int { 3 }
}
fn show(c: Counter) {
    print("ginti:", c.count())
}
show(Pair(1, 2))
show(Trio(1, 2, 3))
```
```text
ginti: 2
ginti: 3
```

**3.**

```niv
trait Shape {
    fn area() -> Float
    fn name() -> String
}
struct Rect {
    w: Float is 0.0
    h: Float is 0.0
    fn area() -> Float { w * h }
    fn name() -> String { "rect" }
}
fn describe(x: Shape) {
    print("{x.name()} ka area {x.area()}")
}
describe(Rect(2.0, 5.0))
```
```text
rect ka area 10.0
```

**4.** Nahi. `intro` ko sirf itna pata hai ki `a` ek `Animal` hai, aur `Animal` ki list mein `speak()` aur `legs()` hain, `purr()` nahi. Aur socho: `intro(Bird())` bhi chalta hai, aur `Bird` ke paas `purr()` hai hi nahi! Isliye `intro` ke andar sirf trait wale functions hi bulaye ja sakte hain.

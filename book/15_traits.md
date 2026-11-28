# Chapter 15 - Traits: "anything that can do this"

Imagine a game at school: "Whoever can **speak**, raise your hand!" The cat raises its hand, so does the parrot, so does the dog. The game does not care who you are. Only one question: *can you speak?*

In Niv this game is called a **trait**. A trait is only a **list**: "whoever has these functions is on my team."

## The first trait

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

What happened?

- `trait Shape { ... }` wrote only the **names**: `area()` and `name()`. It did not write any work inside, only "these functions are needed".
- `Circle` and `Square` wrote their own `area()` and `name()`. We did not have to write "implements" or "is a Shape" anywhere. Niv sees for itself that the functions exist.
- `describe(x: Shape)` means: "give me any struct, as long as it has the `Shape` functions."

One `describe` worked for both. This is the power of a trait: **one piece of code, many kinds of struct**.

## A trait can have extras too

A struct may have more functions than the trait. The trait only asks for what is in its list.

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

`purr()` was not in the list of `Animal`, but `Cat` has it, so `Cat().purr()` works directly. But inside `intro` you cannot write `a.purr()`: `intro` only knows that `a` is an `Animal`.

## A trait function can take inputs too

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

## Different structs, a function with the same name (without a trait)

Even without a trait, two structs can have a function with the same name. Niv picks the right one.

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

## Note

- In a trait you write only the function's **name, inputs and the kind of the answer**, not the work inside.
- A struct does not have to say which trait it is. It just has to have the functions.
- If a struct is missing a function of the trait, the program is not built. Then look directly: which function from the trait's list is left unwritten in the struct.
- A trait is written in a function's input: `fn describe(x: Shape)`.

## Exercises

1. Make a `trait Speaker` with `fn say() -> String`. Make structs `Robot` and `Parrot`, each with its own `say()`. Write a function `listen(s: Speaker)` that prints `s.say()`.
2. Make a `trait Counter`: `fn count() -> Int`. Make a `Pair` struct (holds 2 numbers) and a `Trio` struct (3 numbers), where `count()` of each gives how many numbers it has. Print both with `show(c: Counter)`.
3. In the `Shape` example with `Square` and `Circle`, add one more struct `Rect` (`w`, `h`, `area()`, `name()`). Run `describe(Rect(2.0, 5.0))`.
4. `Cat` has an extra function `purr()`. Can you write `a.purr()` inside `intro(a: Animal)`? Write your answer by thinking (do not run it, just say why).

### Answers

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

**4.** No. `intro` only knows that `a` is an `Animal`, and the list of `Animal` has `speak()` and `legs()`, not `purr()`. And think: `intro(Bird())` works too, and `Bird` does not have `purr()` at all! So inside `intro` only the functions from the trait can be called.

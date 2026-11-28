# Chapter 16 - Generics: one piece of code, many kinds

Think of a **tiffin box**. Put roti in it or rice, the box does not care. The box is one, the thing inside changes.

Niv can work like this too: one function or struct that works with different **kinds** (Int, Float, String...). This is called **generics**.

## A function that works on every kind

You do not have to write anything special for the function. Niv looks every time at what you gave it.

```niv
fn twice(x) {
    x + x
}
print(twice(4))
print(twice(2.5))
print(twice("ab"))
```
```text
8
5.0
abab
```

The double of `4` is `8`, of `2.5` is `5.0`, and the double of a text is the same text two times. One `twice`.

```niv
fn biggest(a, b) {
    if a > b { a } else { b }
}
print(biggest(3, 8))
print(biggest(2.5, 1.5))
print(biggest("apple", "banana"))
```
```text
8
2.5
banana
```

For text, "bigger" means the one that comes later in dictionary order.

## A struct that learns its kind later: `of T`

Now let's make a **Stack**: like a pile of plates. The plate you put last is the first one you pick up. What goes in the stack (numbers? names?) will be decided later. That is why we write `of T`. `T` is a name for "the kind that we will learn later".

```niv
struct Stack of T {
    items: List of T
    fn push(x: T) {
        items.add(x)
    }
    fn size() -> Int {
        items.len()
    }
    fn top() -> T {
        items[-1]
    }
}

let numbers = Stack of Int()
numbers.push(5)
numbers.push(7)

let words = Stack of String()
words.push("hi")

print(numbers.size(), words.size())
print(numbers.top(), words.top())
```
```text
2 1
7 hi
```

- `Stack of Int()` = "a Stack in which Ints will be kept".
- `Stack of String()` = "a Stack in which text will be kept".
- The code was written once, but the two work separately. If you do `numbers.push("hi")` by mistake, Niv will stop you.

## Taking out of a Stack

Make `pop()` an `Option`: if the stack is empty it gives `none`.

```niv
struct Stack of T {
    items: List of T
    fn push(x: T) {
        items.add(x)
    }
    fn pop() -> Option of T {
        if items.len() == 0 {
            none
        } else {
            some(items.remove(items.len() - 1))
        }
    }
    fn size() -> Int {
        items.len()
    }
}

let plates = Stack of String()
plates.push("neeli")
plates.push("lal")
print(plates.pop(), plates.size())
print(plates.pop(), plates.pop())
```
```text
some("lal") 1
some("neeli") none
```

Remember chapter 10 on Option: if something is found you get `some(..)`, otherwise `none`.

## Two kinds together: `Pair of A to B`

```niv
struct Pair of A to B {
    first: A
    second: B
    fn show() {
        print("{first} aur {second}")
    }
}

let p = Pair of Int to String()
p.first = 1
p.second = "ek"
p.show()

let q = Pair of String to Float()
q.first = "pi"
q.second = 3.14
q.show()
```
```text
1 aur ek
pi aur 3.14
```

`A` and `B` can be two different kinds (here Int and String).

## enum too

```niv
enum Maybe of T {
    Has(value: T)
    Nothing
}

fn show_maybe(m: Maybe of Int) {
    match m {
        Has(v) { print("hai {v}") }
        Nothing { print("kuch nahi") }
    }
}

show_maybe(Has(5))
show_maybe(Nothing)
```
```text
hai 5
kuch nahi
```

For now an enum can hold only one `T`.

## Note

- The `T` in `of T` is only a name (the T of "type"). You can write `of Item` too, but `T` works everywhere.
- When you make a struct, you must write the kind: `Stack of Int()`.
- Do not use Niv's own names for your struct. For example `Box` is Niv's own: if you make `struct Box of T` the program is not built. Names like `Stack`, `Dabba`, `Line` are fine.
- A generic function (like `twice(x)`) is the easiest: you do not have to write anything.

## Exercises

1. Write `fn pehla(a, b)` that gives back only `a` out of the two (any kind). Run it with both Int and String.
2. Make `struct Line of T` (a queue: first in, first out). Functions: `add(x)`, `next()` (gives an `Option of T` and takes out the oldest item), `len()`. Run it with `String`: add "Amit", "Neha", call `next()` twice, and then once more.
3. In `struct Pair of A to B` add a function `swapped()` that gives the text `"{second} aur {first}"`. Make a `Pair of Int to String` and run it.
4. Make a `Stack of Float`, put 1.5 and 2.5 in it, and print `top()`.

### Answers

**1.**

```niv
fn pehla(a, b) {
    a
}
print(pehla(1, 2))
print(pehla("x", "y"))
```
```text
1
x
```

**2.**

```niv
struct Line of T {
    items: List of T
    fn add(x: T) {
        items.add(x)
    }
    fn next() -> Option of T {
        if items.len() == 0 {
            none
        } else {
            some(items.remove(0))
        }
    }
    fn len() -> Int {
        items.len()
    }
}
let l = Line of String()
l.add("Amit")
l.add("Neha")
print(l.next(), l.next(), l.next())
print(l.len())
```
```text
some("Amit") some("Neha") none
0
```

**3.**

```niv
struct Pair of A to B {
    first: A
    second: B
    fn swapped() -> String {
        "{second} aur {first}"
    }
}
let p = Pair of Int to String()
p.first = 1
p.second = "ek"
print(p.swapped())
```
```text
ek aur 1
```

**4.**

```niv
struct Stack of T {
    items: List of T
    fn push(x: T) {
        items.add(x)
    }
    fn top() -> T {
        items[-1]
    }
}
let s = Stack of Float()
s.push(1.5)
s.push(2.5)
print(s.top())
```
```text
2.5
```

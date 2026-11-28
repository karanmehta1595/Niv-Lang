# Chapter 16 - Generics: ek code, kai kinds

Soch lo ek **tiffin box**. Usme roti rakho ya chawal, box ko farak nahi padta. Box ek hi hai, cheez badal jaati hai.

Niv mein bhi aisa ho sakta hai: ek hi function ya struct, alag-alag **kind** (Int, Float, String...) ke saath. Isko **generics** kehte hain.

## Function jo har kind par chalta hai

Function ko kuch khaas likhna nahi padta. Niv har baar dekh leta hai ki tumne kya diya.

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

`4` ka double `8`, `2.5` ka `5.0`, aur text ka double wahi text do baar. Ek hi `twice`.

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

Text mein "bada" ka matlab dictionary ke hisaab se baad mein aane wala hai.

## Struct jo kind baad mein jaanta hai: `of T`

Ab ek **Stack** banate hain: pile of plates jaisa. Jo plate sabse baad mein rakhi, wahi sabse pehle uthti hai. Stack mein kya rakhna hai (numbers? naam?) ye baad mein tay hoga. Isliye `of T` likhte hain. `T` ek naam hai "kind jo baad mein pata chalega".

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

- `Stack of Int()` = "aisa Stack jisme Int rakhe jayenge".
- `Stack of String()` = "aisa Stack jisme text".
- Code ek hi likha, par dono alag-alag chalte hain. Galti se `numbers.push("hi")` karoge to Niv rok dega.

## Stack se nikalna

`pop()` ko `Option` bana do: stack khaali ho to `none`.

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

Option ka chapter 10 yaad karo: kuch mile to `some(..)`, nahi to `none`.

## Do kinds ek saath: `Pair of A to B`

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

`A` aur `B` do alag kind ho sakte hain (yahan Int aur String).

## enum bhi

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

Abhi ek enum mein ek hi `T` rakha ja sakta hai.

## Dhyan do

- `of T` ka `T` sirf ek naam hai ("type" ka T). Chaho to `of Item` bhi likh sakte ho, par `T` sab jagah chalta hai.
- Jab struct banate ho, kind likhna zaroori hai: `Stack of Int()`.
- Niv ke apne naam kisi struct ke liye mat lo. Jaise `Box` Niv ka apna hai: `struct Box of T` banane par program nahi banta. `Stack`, `Dabba`, `Line` jaise naam theek hain.
- Generic function (jaise `twice(x)`) sabse aasaan hai: kuch likhna hi nahi padta.

## Abhyas

1. `fn pehla(a, b)` likho jo dono mein se `a` hi wapas de (koi bhi kind). Ise Int aur String dono ke saath chalao.
2. `struct Line of T` banao (queue: pehle aane wala pehle jaye). Functions: `add(x)`, `next()` (jo `Option of T` de aur sabse purana item nikaal de), `len()`. Ise `String` ke saath chalao: "Amit", "Neha" add karo, do baar `next()`, phir ek aur baar.
3. `struct Pair of A to B` mein ek function `swapped()` jodo jo `"{second} aur {first}"` text de. `Pair of Int to String` banakar chalao.
4. `Stack of Float` banao, usme 1.5 aur 2.5 daalo, `top()` print karo.

### Jawab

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

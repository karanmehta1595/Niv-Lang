# Chapter 7 - Functions: giving a name to your work

A **function** is a small machine. Make it once, use it again and again. Put something in (input), get something back (the answer).

## The first function

```niv
fn double(x) -> x * 2

print(double(21))
print(double(5))
```
```text
42
10
```

- `fn` = make a function. `double` is its name. `(x)` is the input. `-> x * 2` means "the answer is this".
- To call the function, write `double(21)`.

## A function with many lines

When the work is bigger, write it inside `{ }`. The value of the **last line** comes back.

```niv
fn area(w, h) {
    let a = w * h
    a
}
print(area(3, 4))
```
```text
12
```

You can also write `return`; it stops the function anywhere and gives the answer:

```niv
fn pehla_bada(a, b) {
    if a > b {
        return a
    }
    return b
}
print(pehla_bada(3, 9))
```
```text
9
```

## Writing the kind (not required, but clear)

```niv
fn circle(r: Float) -> Float {
    3.14 * r * r
}
fn greet(name: String) {
    print("Namaste {name}!")
}
print(circle(2.0))
greet("Asha")
```
```text
12.56
Namaste Asha!
```

`r: Float` = the kind of the input. `-> Float` = the kind of the answer. `greet` gives nothing back, it only does a job.

## One function, many kinds

A function written without kinds works on every kind:

```niv
fn twice(x) {
    x + x
}
print(twice(21))
print(twice(2.5))
print(twice("ab"))
```
```text
42
5.0
abab
```

## Giving back the value of an if

```niv
fn bada(a, b) {
    if a > b { a } else { b }
}
print(bada(3, 9))
```
```text
9
```

## A function can call itself (recursion)

The factorial of 5 = 5 x 4 x 3 x 2 x 1.

```niv
fn fact(n: Int) -> Int {
    if n <= 1 {
        1
    } else {
        n * fact(n - 1)
    }
}
print(fact(5))
print(fact(10))
```
```text
120
3628800
```

## Giving back two things (a tuple)

```niv
fn chhota_bada(a: Int, b: Int) -> (Int, Int) {
    (min(a, b), max(a, b))
}
let (lo, hi) = chhota_bada(9, 2)
print(lo, hi)
```
```text
2 9
```

## Changing a variable outside: `&`

A normal function gets a **copy** of the value, so the variable outside does not change. If you want to change it, write `&` before the input, and write `&` when you call it too.

```niv
fn ek_badhao(&n: Int) {
    n += 1
}
let c = 5
ek_badhao(&c)
print(c)
```
```text
6
```

## A small function in a variable (closure)

```niv
let sq = x => x * x
let jod = (a, b) => a + b
print(sq(7), jod(2, 3))
```
```text
49 5
```

`x => x * x` means "give x, get x * x". This is very useful with lists later (chapter 8).

## Write a function anywhere

You can write a function before or after it is used, Niv finds it either way:

```niv
print(salam("Ravi"))

fn salam(naam: String) -> String {
    "Salam, {naam}"
}
```
```text
Salam, Ravi
```

## Note

- Functions are written only at the top of the file (top level), not inside any `{ }`.
- If the number of inputs is wrong you get an error: `f needs 1 input(s) but gets 2`.

```niv
fn f(a) -> a
print(f(1, 2))
```
```error
f needs 1 input(s) but gets 2
```

## Exercises

1. Make `teen_guna(x)` which gives three times x. Print `teen_guna(7)`.
2. Make `even(n)` which gives `true` if n is even, otherwise `false`. Try `even(4)` and `even(7)`.
3. Make `jod_tak(n)` which gives the sum from 1 to n. `jod_tak(10)` = 55.
4. Make `batao(naam, umar)` which prints something like `"Karan 26 saal ka hai"`.

### Answers

**1.**

```niv
fn teen_guna(x) -> x * 3
print(teen_guna(7))
```
```text
21
```

**2.**

```niv
fn even(n: Int) -> Bool {
    n % 2 == 0
}
print(even(4), even(7))
```
```text
true false
```

**3.**

```niv
fn jod_tak(n: Int) -> Int {
    let total = 0
    for i in 1..=n {
        total += i
    }
    total
}
print(jod_tak(10))
```
```text
55
```

**4.**

```niv
fn batao(naam: String, umar: Int) {
    print("{naam} {umar} saal ka hai")
}
batao("Karan", 26)
```
```text
Karan 26 saal ka hai
```

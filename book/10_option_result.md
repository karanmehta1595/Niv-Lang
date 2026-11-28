# Chapter 10 - "Maybe" answers: Option and Result

Some questions do not always have an answer. "Is there a number bigger than 100 in this list?" - maybe there is not. For such answers Niv gives you two things.

## Option: there is something, or there is nothing

- `some(5)` - "yes, here it is: 5".
- `none` - "nothing was found".

```niv
fn safe_div(a: Int, b: Int) -> Option of Int {
    if b == 0 {
        none
    } else {
        some(a / b)
    }
}
print(safe_div(10, 2))
print(safe_div(1, 0))
```
```text
some(5)
none
```

`-> Option of Int` means: "either you get an Int (`some`), or nothing (`none`)".

## Opening an Option

**Way 1: `.otherwise(default)`** - if nothing was found, take this.

```niv
fn safe_div(a: Int, b: Int) -> Option of Int {
    if b == 0 { none } else { some(a / b) }
}
print(safe_div(10, 2).otherwise(0))
print(safe_div(1, 0).otherwise(-1))
```
```text
5
-1
```

**Way 2: `match`** - handle the two cases separately.

```niv
fn safe_div(a: Int, b: Int) -> Option of Int {
    if b == 0 { none } else { some(a / b) }
}
match safe_div(9, 3) {
    some v { print("mila:", v) }
    none { print("nahi mila") }
}
match safe_div(9, 0) {
    some v { print("mila:", v) }
    none { print("nahi mila") }
}
```
```text
mila: 3
nahi mila
```

**Way 3: asking a question.**

```niv
let x = [1, 2, 3].find(n => n > 5)
print(x.is_none(), x.is_some())
```
```text
true false
```

## Result: did the job work or not (and why not)

An Option only says "found or not". A **Result** also tells you the *reason* a job failed.

- `ok(42)` - the job worked, the answer is 42.
- `fail("reason")` - the job did not work, this is the cause.

```niv
fn umar_check(n: Int) -> Result of Int {
    if n < 0 {
        fail("umar ulti nahi ho sakti")
    } else {
        ok(n)
    }
}
print(umar_check(12))
print(umar_check(-1))
```
```text
ok(12)
fail("umar ulti nahi ho sakti")
```

You open it with `match` (`ok v`, `fail why`) or with `.otherwise`:

```niv
fn umar_check(n: Int) -> Result of Int {
    if n < 0 { fail("umar ulti nahi ho sakti") } else { ok(n) }
}
match umar_check(-5) {
    ok v { print("theek:", v) }
    fail why { print("galti:", why) }
}
print(umar_check(-5).otherwise(0))
print(umar_check(7).is_ok(), umar_check(-5).is_fail())
print(umar_check(-5).message())
```
```text
galti: umar ulti nahi ho sakti
0
true true
umar ulti nahi ho sakti
```

## From text to number

Turning text into a number can fail, so `parse_int` gives a Result.

```niv
print("12".parse_int())
print("abc".parse_int())
print("12".parse_int().otherwise(0) + 1)
print("abc".parse_int().otherwise(0) + 1)
print("2.5".parse_float())
```
```text
ok(12)
fail("'abc' is not a whole number")
13
1
ok(2.5)
```

## `?` - if it fails, stop right there

If you must do many jobs in a row and want to skip the rest when any one fails, add `?`. This works only inside a function that itself gives a `Result` or an `Option`.

```niv
fn jodo(a: String, b: String) -> Result of Int {
    let x = a.parse_int()?
    let y = b.parse_int()?
    ok(x + y)
}
print(jodo("3", "4"))
print(jodo("3", "oops"))
```
```text
ok(7)
fail("'oops' is not a whole number")
```

`?` means: "if it failed here, the function immediately gives back that same `fail`, otherwise take the value inside."

## Note

- `some(x)`/`none` -> `Option`. `ok(x)`/`fail(reason)` -> `Result`.
- `.otherwise(default)` is the easiest way.
- Anything whose answer is "maybe" (`find`, `get`, `pop`, `parse_int`, reading files) should always be opened in one of these ways.

## Exercises

1. Make `pehla_bada(list, n)` which gives the first number in the list that is bigger than `n`, as an `Option of Int`. (Use `find`.) Try `[1, 5, 9]` and `n = 3`.
2. Turn `"7"` and `"x"` into numbers with `.otherwise(-1)` and print them.
3. Make `bhaag(a, b)` a `Result of Int`: if `b == 0` give `fail("zero se bhaag nahi")`. Print both cases with `match`.
4. Make `teen_jod(a, b, c)` where all three are `String`s, and add them after `parse_int` using `?`.

### Answers

**1.**

```niv
fn pehla_bada(list: List of Int, n: Int) -> Option of Int {
    list.find(x => x > n)
}
print(pehla_bada([1, 5, 9], 3))
print(pehla_bada([1, 5, 9], 50))
```
```text
some(5)
none
```

**2.**

```niv
print("7".parse_int().otherwise(-1))
print("x".parse_int().otherwise(-1))
```
```text
7
-1
```

**3.**

```niv
fn bhaag(a: Int, b: Int) -> Result of Int {
    if b == 0 {
        fail("zero se bhaag nahi")
    } else {
        ok(a / b)
    }
}
match bhaag(8, 2) {
    ok v { print("jawab", v) }
    fail why { print("galti:", why) }
}
match bhaag(8, 0) {
    ok v { print("jawab", v) }
    fail why { print("galti:", why) }
}
```
```text
jawab 4
galti: zero se bhaag nahi
```

**4.**

```niv
fn teen_jod(a: String, b: String, c: String) -> Result of Int {
    let x = a.parse_int()?
    let y = b.parse_int()?
    let z = c.parse_int()?
    ok(x + y + z)
}
print(teen_jod("1", "2", "3"))
print(teen_jod("1", "dos", "3"))
```
```text
ok(6)
fail("'dos' is not a whole number")
```

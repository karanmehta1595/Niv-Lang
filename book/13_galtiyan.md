# Chapter 13 - Making friends with mistakes, and tests

Do not think of a mistake as an enemy. The mistake message of Niv is your friend: it tells you what, where, and often what to do. Let's make some mistakes on purpose.

There are two kinds of mistakes:

1. **Before running** - Niv reads the code and tells you ("error: ..."). The program does not run at all.
2. **While running** - the program stops in the middle ("The program stopped: ...").

## Reading an error

```niv
let a = 5
print(b)
```
```error
'b' is not defined
--> main.niv:2
```

In an error look at three things: **what** is wrong (`'b' is not defined` - the name `b` was never made), **where** (`main.niv:2`, the second line of the file), and below it a glimpse of that line.

## An album of mistakes

**1. Forgot `let`**

```niv
x = 5
print(x)
```
```error
'x' is not made yet
let x = ...
```

**2. Joining text and a number**

```niv
print("umar " + 5)
```
```error
cannot use '+' between String and Int
use text(x)
```

Cure: `"umar " + text(5)`.

**3. The condition is not a Bool**

```niv
if 5 {
    print("x")
}
```
```error
a condition must be true or false (Bool)
```

**4. A function with the wrong number of inputs**

```niv
fn f(a) -> a
print(f(1, 2))
```
```error
f needs 1 input(s) but gets 2
```

**5. A function name spelled wrong**

```niv
fn double(x) -> x * 2
print(duble(2))
```
```error
unknown function 'duble'
```

Cure: fix the spelling: `double`.

**6. Two different kinds in a list**

```niv
let a = [1, "x"]
print(a)
```
```error
a List holds one kind of value
```

## Stopping while running

**7. An item outside the list**

```niv
let l = [1, 2]
print(l[5])
```
```error
The program stopped
l has 2 item(s), but you asked for item 5
```

**8. Divide by zero**

```niv
let n = 0
print(100 / n)
```
```error
The program stopped
divided by zero
```

**9. Outside the size of a number**

```niv
let a: u8 = 250
a += 10
print(a)
```
```error
The program stopped
too big or too small for its size
```

**10. A key in a map that is not there**

```niv
let m = {"a": 1}
print(m["z"])
```
```error
The program stopped
no key
```

To avoid all these "program stopped" mistakes, check first (`if`), or use the `Option`/`Result` ways (chapter 10) for such jobs, like `m.get("z")`.

## Warning: not a mistake, a hint

Sometimes Niv runs the program but gives a *warning*. For example, you made a variable but never read it:

```niv
let khali = 5
print("hello")
```
```error
variable `khali` is never used
_khali
the program still runs
```

If you leave it on purpose, start the name with `_` (`_khali`) and the warning will not come.

## Tests: checking your own code

When you make bigger programs you will want to know whether a function works right. For that you write **tests**.

```niv-test
fn double(x) -> x * 2

test "double 4 ka 8 hota hai" {
    assert double(4) == 8
}

test "double 0 ka 0 hota hai" {
    assert double(0) == 0
}

test "text ko upar karna" {
    assert "ab".upper() == "AB", "upper galat chal raha hai"
}
```
```text
  ok      double 4 ka 8 hota hai
  ok      double 0 ka 0 hota hai
  ok      text ko upar karna

all 3 test(s) passed
```

- `test "name" { ... }` is one check.
- `assert condition` means "this must be true". If it turns out false, the test fails.
- In `assert condition, "message"` that message is shown when it fails.
- Tests run with `niv test file.niv`. `niv run` skips them.

Make a test fail on purpose and look:

```niv-test
fn double(x) -> x * 2

test "galat umeed" {
    assert double(4) == 9
}
```
```error
galat umeed
FAIL
```

## Note

- Read the first part of an error, that is the part that matters.
- "error" = before running, "The program stopped" = while running.
- Fix the mistake and run again. You do not find all mistakes at once, fix them one by one.

## Exercises

1. Write `naam = "Ravi"` without `let` and see the error. Then fix it.
2. Read the error of `print("total: " + 10)`. Then fix it with `text(10)`.
3. Print `[3]` of the list `[1, 2, 3]`. Which message came? Then print the last thing with `l[-1]`.
4. Write two tests for `fn teen(x) -> x * 3` (`teen(2) == 6`, `teen(0) == 0`) and run them with `niv test`.

### Answers

**1.**

```niv
naam = "Ravi"
print(naam)
```
```error
'naam' is not made yet
```

Fixed:

```niv
let naam = "Ravi"
print(naam)
```
```text
Ravi
```

**2.**

```niv
print("total: " + 10)
```
```error
cannot use '+' between String and Int
```

Fixed:

```niv
print("total: " + text(10))
```
```text
total: 10
```

**3.**

```niv
let l = [1, 2, 3]
print(l[3])
```
```error
l has 3 item(s), but you asked for item 3
```

Counting starts at 0, so a list of 3 items has only index 0, 1, 2. The last thing:

```niv
let l = [1, 2, 3]
print(l[-1])
```
```text
3
```

**4.**

```niv-test
fn teen(x) -> x * 3

test "teen 2 ka 6" {
    assert teen(2) == 6
}

test "teen 0 ka 0" {
    assert teen(0) == 0
}
```
```text
  ok      teen 2 ka 6
  ok      teen 0 ka 0

all 2 test(s) passed
```

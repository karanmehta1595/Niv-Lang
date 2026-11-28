# Chapter 6 - Loops: doing a job again and again

If you want the computer to do one job 100 times, you do not write 100 `print`s. You write a **loop**.

## `repeat` - this many times

```niv
repeat 3 {
    print("Namaste")
}
```
```text
Namaste
Namaste
Namaste
```

## `for` and ranges

`0..5` means 0, 1, 2, 3, 4 (the last 5 is **not** included). `1..=5` means 1, 2, 3, 4, 5 (the last one is included).

```niv
for i in 0..3 {
    print("i =", i)
}
for n in 1..=3 {
    print("n =", n)
}
```
```text
i = 0
i = 1
i = 2
n = 1
n = 2
n = 3
```

Let's make a times table:

```niv
for i in 1..=5 {
    print("7 x {i} = {7 * i}")
}
```
```text
7 x 1 = 7
7 x 2 = 14
7 x 3 = 21
7 x 4 = 28
7 x 5 = 35
```

## `while` - as long as it is true

```niv
let i = 1
while i <= 3 {
    print("gin raha hoon", i)
    i += 1
}
print("khatam")
```
```text
gin raha hoon 1
gin raha hoon 2
gin raha hoon 3
khatam
```

`while` checks the condition first, every time. If you forget `i += 1` the loop will never stop!

## `forever` and `break`

`forever` runs always, until you write `break`.

```niv
let k = 0
forever {
    k += 1
    if k == 3 {
        break
    }
}
print("k =", k)
```
```text
k = 3
```

## `continue` - skip this round

```niv
for n in 1..=6 {
    if n % 2 == 0 {
        continue
    }
    print(n)
}
```
```text
1
3
5
```

On even numbers `continue` jumped to the next round, so only 1, 3, 5 were printed.

## `for` with a list

```niv
let phal = ["aam", "kela", "seb"]
for p in phal {
    print(p)
}
for i, p in phal {
    print(i, p)
}
```
```text
aam
kela
seb
0 aam
1 kela
2 seb
```

In `for i, p in phal`, `i` is the number (from 0) and `p` is the item.

## Adding things up (a total)

```niv
let total = 0
for x in [10, 20, 30] {
    total += x
}
print("total", total)
```
```text
total 60
```

## A loop inside a loop

```niv
for r in 1..=3 {
    for c in 1..=3 {
        print!("{r * c} ")
    }
    print("")
}
```
```text
1 2 3
2 4 6
3 6 9
```

## Note

- `0..5` does not include 5. `0..=5` does.
- `break` and `continue` can only be written inside a loop.

## Exercises

1. Print all numbers from 1 to 10.
2. Print only the even numbers from 1 to 20.
3. Find and print the sum of 1 to 100 (the answer should be 5050).
4. Make a triangle:
```
*
**
***
****
```
(Hint: inside a `for`, use `repeat` and `print!("*")`.)

### Answers

**1.**

```niv
for i in 1..=10 {
    print(i)
}
```
```text
1
2
3
4
5
6
7
8
9
10
```

**2.**

```niv
for i in 1..=20 {
    if i % 2 == 0 {
        print!("{i} ")
    }
}
print("")
```
```text
2 4 6 8 10 12 14 16 18 20
```

**3.**

```niv
let total = 0
for i in 1..=100 {
    total += i
}
print(total)
```
```text
5050
```

**4.**

```niv
for row in 1..=4 {
    repeat row {
        print!("*")
    }
    print("")
}
```
```text
*
**
***
****
```

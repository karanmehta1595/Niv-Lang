# Chapter 3 - Numbers

Niv has two main kinds of number:

| Kind | Meaning | Example |
|---|---|---|
| `Int` | whole number | `5`, `-3`, `1000` |
| `Float` | number with a point | `2.5`, `0.1` |

A Float needs a digit **after** the point: `2.5` is fine, `2.` or `.5` is not.

## Arithmetic

```niv
print(5 + 3)
print(5 - 3)
print(5 * 3)
print(7 % 2)
print(2 + 3 * 4)
print((2 + 3) * 4)
```
```text
8
2
15
1
14
20
```

- `%` gives the remainder: 7 has three 2s, and 1 is left over.
- Multiply (`*`) and divide (`/`) happen before add and subtract. Brackets `( )` happen first.

## Division: the difference between Int and Float

```niv
print(7 / 2)
print(7.0 / 2)
print(10 / 4)
print(10 / 4.0)
print(1.5 + 2)
```
```text
3
3.5
2
2.5
3.5
```

**Very important:** the answer of `Int / Int` stays an Int (the leftover part is dropped). `7 / 2` = 3. If you want an answer with a point, write one side as a Float: `7.0 / 2` = 3.5. Mixing Int and Float gives a Float.

## Changing numbers

```niv
print(int(3.9))
print(float(4))
print(text(5) + "0")
```
```text
3
4.0
50
```

- `int(3.9)` = 3 (the part after the point is cut off).
- `float(4)` = 4.0.
- `text(5)` turns a number into text, and now `+` joins text: `"5" + "0"` = `"50"`.

## Handy small functions

```niv
print(abs(-5))
print(min(3, 9), max(3, 9))
print(sqrt(16.0))
print(pow(2, 10))
print(floor(3.7), ceil(3.2))
print(round(3.14159, 2))
print(sum([1, 2, 3, 4]))
```
```text
5
3 9
4.0
1024
3 4
3.14
10
```

- `abs` = without the minus sign. `min`/`max` = smaller/bigger.
- `sqrt` = square root. `pow(2, 10)` = 2 to the power 10.
- `floor` is the whole number below, `ceil` the one above.
- `round(x, 2)` = up to 2 digits after the point.

## The `math` library

Some functions live in `math`. You bring the library in with `import { math }` at the very top of the file.

```niv
import { math }
print(math.pi)
print(math.gcd(12, 18))
print(math.factorial(5))
print(math.is_prime(7), math.is_prime(8))
```
```text
3.141592653589793
6
120
true false
```

## Number sizes

For everyday work `Int` is enough. Sometimes you need a smaller or bigger size: `u8` (0 to 255), `i32`, `i128` (very big), `f32`.

```niv
let a: u8 = 250
print(a)
print(u8(200) + 50)
let bada = i128(5) * 100000000000
print(bada)
```
```text
250
250
500000000000
```

If you go outside the size, Niv does not quietly give a wrong answer, the **program stops**:

```niv
let a: u8 = 250
a += 10
print(a)
```
```error
a number got too big or too small for its size
```

## Divide by zero

```niv
let n = 0
print(100 / n)
```
```error
divided by zero
```

## Numbers inside text

```niv
let price = 12.5
let qty = 4
print("Total: {price * 4.0}")
print("pi = {3.14159:.2}")
print("{qty:05}")
```
```text
Total: 50.0
pi = 3.14
00004
```

Inside `{ }` you can write any calculation. `:.2` means 2 digits after the point, `:05` means 5 places, with zeros in front.

## Note

- `7 / 2` = 3, `7.0 / 2` = 3.5.
- Text and numbers are not joined directly: `"umar " + 5` is an error. Use `text(5)`.

```niv
print("umar " + text(5))
```
```text
umar 5
```

## Exercises

1. Print `17 / 5` and `17 % 5`. What do the two tell you?
2. A rectangle is 6 long and 4 wide. Print its area and its perimeter (the length around all four sides).
3. Change Celsius `c = 37.0` to Fahrenheit: `c * 9 / 5 + 32`.
4. Print `floor`, `ceil` and `round(x, 0)` of `x = 7.8`.

### Answers

**1.**

```niv
print(17 / 5)
print(17 % 5)
```
```text
3
2
```

5 goes into 17 three times (`/`), and 2 is left over (`%`).

**2.**

```niv
let lamba = 6
let chauda = 4
print("area", lamba * chauda)
print("parimeter", 2 * (lamba + chauda))
```
```text
area 24
parimeter 20
```

**3.**

```niv
let c = 37.0
let f = c * 9 / 5 + 32
print(f)
```
```text
98.6
```

**4.**

```niv
let x = 7.8
print(floor(x), ceil(x), round(x, 0))
```
```text
7 8 8.0
```

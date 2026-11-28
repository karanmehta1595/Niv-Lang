# Chapter 3 - Numbers

Niv mein do mukhya tarah ke number hain:

| Kind | Matlab | Example |
|---|---|---|
| `Int` | poora number | `5`, `-3`, `1000` |
| `Float` | point wala number | `2.5`, `0.1` |

Float mein point ke **baad** digit zaroori hai: `2.5` theek hai, `2.` ya `.5` nahi.

## Hisaab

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

- `%` bacha hua hissa (remainder) batata hai: 7 mein 2 ke 3 tukde, 1 bachta hai.
- Guna (`*`) aur bhaag (`/`) jod se pehle hote hain. Bracket `( )` pehle hote hain.

## Bhaag: Int aur Float ka farak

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

**Bahut zaroori:** `Int / Int` ka jawab Int hi rehta hai (bacha hissa gir jata hai). `7 / 2` = 3. Agar point wala jawab chahiye to ek taraf Float likho: `7.0 / 2` = 3.5. Int aur Float milao to Float aata hai.

## Number badalna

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

- `int(3.9)` = 3 (point ke baad ka hissa kat jata hai).
- `float(4)` = 4.0.
- `text(5)` number ko text banata hai, ab uske saath `+` text jodta hai: `"5" + "0"` = `"50"`.

## Kaam ke chhote function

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

- `abs` = bina minus ka. `min`/`max` = chhota/bada.
- `sqrt` = square root. `pow(2, 10)` = 2 ki power 10.
- `floor` neeche ka poora number, `ceil` upar ka.
- `round(x, 2)` = 2 digit point ke baad tak.

## `math` library

Kuch kaam `math` mein hain. Library ko file ke sabse upar `import { math }` se bulate hain.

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

## Number ke size

Aam kaam ke liye `Int` kaafi hai. Kabhi-kabhi chhota ya bada size chahiye hota hai: `u8` (0 se 255), `i32`, `i128` (bahut bada), `f32`.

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

Size se bahar gaye to Niv chupke se galat jawab nahi deta, **program ruk jata hai**:

```niv
let a: u8 = 250
a += 10
print(a)
```
```error
a number got too big or too small for its size
```

## Zero se bhaag

```niv
let n = 0
print(100 / n)
```
```error
divided by zero
```

## Text ke andar number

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

`{ }` ke andar kuch bhi hisaab likh sakte ho. `:.2` ka matlab point ke baad 2 digit, `:05` ka matlab 5 jagah, aage zero.

## Dhyan do

- `7 / 2` = 3, `7.0 / 2` = 3.5.
- Text aur number seedha nahi jodte: `"umar " + 5` error hai. `text(5)` use karo.

```niv
print("umar " + text(5))
```
```text
umar 5
```

## Abhyas

1. `17 / 5` aur `17 % 5` print karo. Dono kya batate hain?
2. Ek rectangle 6 lamba, 4 chauda. Uska area aur parimeter (charon taraf ki lambai) print karo.
3. Celsius `c = 37.0` ko Fahrenheit mein badlo: `c * 9 / 5 + 32`.
4. `x = 7.8` ka `floor`, `ceil` aur `round(x, 0)` print karo.

### Jawab

**1.**

```niv
print(17 / 5)
print(17 % 5)
```
```text
3
2
```

17 mein 5 teen baar aata hai (`/`), aur 2 bachta hai (`%`).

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

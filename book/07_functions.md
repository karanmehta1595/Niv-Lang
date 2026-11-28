# Chapter 7 - Functions: apne kaam ke naam

**Function** ek chhota machine hai. Ek baar banao, baar-baar use karo. Kuch cheez andar daalo (input), kuch wapas pao (jawab).

## Pehla function

```niv
fn double(x) -> x * 2

print(double(21))
print(double(5))
```
```text
42
10
```

- `fn` = function banao. `double` uska naam. `(x)` input. `-> x * 2` ka matlab "jawab ye hai".
- Function ko bulane ke liye `double(21)` likhte hain.

## Kai lines wala function

Jab kaam bada ho to `{ }` mein likho. **Aakhri line ki value** wapas aati hai.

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

`return` bhi likh sakte ho; wo kahin bhi function ko rok ke jawab de deta hai:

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

## Kind likhna (zaroori nahi, par saaf)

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

`r: Float` = input ka kind. `-> Float` = jawab ka kind. `greet` kuch wapas nahi deta, sirf kaam karta hai.

## Ek function, kai kinds

Bina kind likhe function har kind par chalta hai:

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

## if ki value wapas dena

```niv
fn bada(a, b) {
    if a > b { a } else { b }
}
print(bada(3, 9))
```
```text
9
```

## Function apne ko bula sakta hai (recursion)

5 ka factorial = 5 x 4 x 3 x 2 x 1.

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

## Do cheezein wapas dena (tuple)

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

## Bahar ka variable badalna: `&`

Normal function ko value ki **copy** milti hai, isliye bahar ka variable nahi badalta. Badalna ho to input se pehle `&` likho, aur bulate waqt bhi `&` likho.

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

## Chhota function variable mein (closure)

```niv
let sq = x => x * x
let jod = (a, b) => a + b
print(sq(7), jod(2, 3))
```
```text
49 5
```

`x => x * x` ka matlab "x do, x * x lo". Ye aage list ke saath bahut kaam aata hai (chapter 8).

## Function kahin bhi likho

Function pehle likho ya baad mein, Niv dono jagah dhoondh leta hai:

```niv
print(salam("Ravi"))

fn salam(naam: String) -> String {
    "Salam, {naam}"
}
```
```text
Salam, Ravi
```

## Dhyan do

- Function sirf file ke upar (top level) likhte hain, kisi `{ }` ke andar nahi.
- Input ki ginti galat ho to error: `f needs 1 input(s) but gets 2`.

```niv
fn f(a) -> a
print(f(1, 2))
```
```error
f needs 1 input(s) but gets 2
```

## Abhyas

1. `teen_guna(x)` banao jo x ka teen guna de. `teen_guna(7)` print karo.
2. `even(n)` banao jo `true` de agar n jod ho, warna `false`. `even(4)` aur `even(7)` try karo.
3. `jod_tak(n)` banao jo 1 se n tak ka jod de. `jod_tak(10)` = 55.
4. `batao(naam, umar)` banao jo `"Karan 26 saal ka hai"` jaisa kuch print kare.

### Jawab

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

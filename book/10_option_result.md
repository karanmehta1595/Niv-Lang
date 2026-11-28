# Chapter 10 - "Shayad" wale jawab: Option aur Result

Kuch sawalon ka jawab hamesha nahi milta. "Is list mein 100 se bada number hai?" - ho sakta hai na ho. Aise jawab ke liye Niv do cheezein deta hai.

## Option: kuch hai ya kuch nahi

- `some(5)` - "haan, ye raha: 5".
- `none` - "kuch nahi mila".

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

`-> Option of Int` ka matlab: "ya to Int milega (`some`), ya kuch nahi (`none`)".

## Option kholna

**Tareeka 1: `.otherwise(default)`** - kuch nahi mila to ye le lo.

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

**Tareeka 2: `match`** - dono haalat alag sambhalo.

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

**Tareeka 3: sawal poochna.**

```niv
let x = [1, 2, 3].find(n => n > 5)
print(x.is_none(), x.is_some())
```
```text
true false
```

## Result: kaam hua ya nahi (aur kyun nahi)

Option sirf "mila ya nahi" batata hai. **Result** kaam fail hone ka *kaaran* bhi batata hai.

- `ok(42)` - kaam hua, jawab 42.
- `fail("kaaran")` - kaam nahi hua, ye wajah hai.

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

Kholna `match` se (`ok v`, `fail why`) ya `.otherwise`:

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

## Text se number

Text ko number banana fail ho sakta hai, isliye `parse_int` Result deta hai.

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

## `?` - fail ho to wahin ruk jao

Kai kaam line se karne hon aur koi bhi fail ho to baaki chhod dena ho, to `?` lagao. Ye sirf aise function mein chalta hai jo khud `Result` ya `Option` deta ho.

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

`?` ka matlab: "agar yahan fail hua to function turant wahi `fail` wapas de de, warna andar ki value le lo."

## Dhyan do

- `some(x)`/`none` -> `Option`. `ok(x)`/`fail(kaaran)` -> `Result`.
- `.otherwise(default)` sabse aasaan tareeka hai.
- Jis cheez ka jawab "shayad" ho (`find`, `get`, `pop`, `parse_int`, files padhna), use hamesha in tareeko se kholo.

## Abhyas

1. `pehla_bada(list, n)` banao jo list ka pehla number de jo `n` se bada ho, `Option of Int` mein. (`find` use karo.) `[1, 5, 9]` aur `n = 3` try karo.
2. `"7"` aur `"x"` ko `.otherwise(-1)` se number banakar print karo.
3. `bhaag(a, b)` ko `Result of Int` banao: `b == 0` ho to `fail("zero se bhaag nahi")`. Dono haalat `match` se print karo.
4. `teen_jod(a, b, c)` jisme teeno `String` hon, `?` se teeno ko `parse_int` karke jod de.

### Jawab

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

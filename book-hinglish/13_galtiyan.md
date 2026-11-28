# Chapter 13 - Galtiyan se dosti, aur test

Galti ko dushman mat samjho. Niv ki galti ka message tumhara dost hai: wo bata deta hai kya, kahan, aur aksar kya karna chahiye. Chalo kuch galtiyan jaan-boojh ke karte hain.

Do tarah ki galtiyan hoti hain:

1. **Chalne se pehle** - Niv code padhkar hi bata deta hai ("error: ..."). Program chalta hi nahi.
2. **Chalte waqt** - program chalte-chalte ruk jata hai ("The program stopped: ...").

## Error ko padhna

```niv
let a = 5
print(b)
```
```error
'b' is not defined
--> main.niv:2
```

Error mein teen cheezein dekho: **kya** galti hai (`'b' is not defined` - `b` naam kahin bana hi nahi), **kahan** (`main.niv:2` yaani file ki doosri line), aur neeche us line ki jhalak.

## Galtiyon ka album

**1. `let` bhool gaye**

```niv
x = 5
print(x)
```
```error
'x' is not made yet
let x = ...
```

**2. Text aur number jodna**

```niv
print("umar " + 5)
```
```error
cannot use '+' between String and Int
use text(x)
```

Dawa: `"umar " + text(5)`.

**3. Condition Bool nahi**

```niv
if 5 {
    print("x")
}
```
```error
a condition must be true or false (Bool)
```

**4. Function ko galat ginti ke input**

```niv
fn f(a) -> a
print(f(1, 2))
```
```error
f needs 1 input(s) but gets 2
```

**5. Function ka naam galat likha**

```niv
fn double(x) -> x * 2
print(duble(2))
```
```error
unknown function 'duble'
```

Dawa: spelling theek karo: `double`.

**6. List mein do alag kind**

```niv
let a = [1, "x"]
print(a)
```
```error
a List holds one kind of value
```

## Chalte waqt ruk jana

**7. List se bahar ka item**

```niv
let l = [1, 2]
print(l[5])
```
```error
The program stopped
l has 2 item(s), but you asked for item 5
```

**8. Zero se bhaag**

```niv
let n = 0
print(100 / n)
```
```error
The program stopped
divided by zero
```

**9. Number ke size se bahar**

```niv
let a: u8 = 250
a += 10
print(a)
```
```error
The program stopped
too big or too small for its size
```

**10. Map mein wo chaabi jo hai hi nahi**

```niv
let m = {"a": 1}
print(m["z"])
```
```error
The program stopped
no key
```

Ye sab "program ruk gaya" wali galtiyan bachne ke liye pehle check karo (`if`), ya aise kaam ke liye `Option`/`Result` wale tareeke (chapter 10) use karo, jaise `m.get("z")`.

## Warning: galti nahi, ishara

Kabhi Niv program chalata hai par ek *warning* (chetavani) deta hai. Jaise koi variable bana kar kabhi padha hi nahi:

```niv
let khali = 5
print("hello")
```
```error
variable `khali` is never used
_khali
the program still runs
```

Agar jaan-boojh kar chhodna ho to naam `_` se shuru karo (`_khali`), warning nahi aayegi.

## Test: apne code ki jaanch

Kuch bade program banane par tum chahoge ki function sahi kaam kar raha hai ya nahi. Uske liye **test** likhte hain.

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

- `test "naam" { ... }` ek jaanch hai.
- `assert shart` ka matlab "ye sach hona chahiye". Galat nikla to test fail.
- `assert shart, "message"` mein fail hone par ye message dikhta hai.
- Tests `niv test file.niv` se chalte hain. `niv run` mein ye chhod diye jate hain.

Ek test jaan-boojh ke fail karke dekho:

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

## Dhyan do

- Error ka pehla hissa padho, wahi kaam ka hai.
- "error" = chalne se pehle, "The program stopped" = chalte waqt.
- Galti theek karke dobara chalao. Ek baar mein sab galtiyan nahi milti, ek-ek karke theek karo.

## Abhyas

1. Bina `let` ke `naam = "Ravi"` likh kar error dekho. Phir theek karo.
2. `print("total: " + 10)` ka error padho. Phir `text(10)` se theek karo.
3. List `[1, 2, 3]` ka `[3]` print karo. Kaun sa message aaya? Phir `l[-1]` se aakhri cheez print karo.
4. `fn teen(x) -> x * 3` ke liye do test likho (`teen(2) == 6`, `teen(0) == 0`) aur `niv test` se chalao.

### Jawab

**1.**

```niv
naam = "Ravi"
print(naam)
```
```error
'naam' is not made yet
```

Theek:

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

Theek:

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

Ginti 0 se hoti hai, isliye 3 item ki list mein index 0, 1, 2 hi hain. Aakhri cheez:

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

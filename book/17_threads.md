# Chapter 17 - Threads: kai kaam ek saath

Ek bawarchi ek saath sabzi bhi kaatta hai aur dal bhi chadhata hai? Nahi, par agar **do bawarchi** ho to ek sabzi kaate aur doosra dal banaye, kaam aadha waqt leta hai.

Computer mein ye **thread** (ya "job") se hota hai. Tum ek function ko alag job mein shuru kar dete ho, aur baaki program aage badhta rehta hai.

Shuru mein likho: `import { threads }`. (Neeche kuch examples mein `time` bhi lagta hai.)

## `spawn`: ek function ko alag job mein chalao

```niv
import { threads, time }

fn slow_square(n: Int) -> Int {
    time.sleep(0.2)
    return n * n
}

let a = threads.spawn(slow_square, 6)
let b = threads.spawn(slow_square, 7)
print("dono job chal rahe hain...")
print(a.wait(), b.wait())
```
```text
dono job chal rahe hain...
ok(36) ok(49)
```

- `threads.spawn(function, inputs...)`: function ka **naam** do (bina `()` ke), phir uske inputs. Wapas ek **Task** milta hai (jaise kisi ko kaam diya aur parchi mili).
- `a.wait()`: "ruko jab tak ye job khatam na ho." Jawab `ok(..)` mein aata hai, kyunki job gir bhi sakta hai.
- Dono job ek saath chale, isliye kul waqt lagbhag 0.2 second, 0.4 nahi.

## Job girne par

Agar job ke andar galti ho jaye (jaise zero se bhaag), poora program nahi girta. `wait()` ek `fail(..)` deta hai.

```niv
import { threads }

fn bhaag(n: Int) -> Int {
    return 10 / n
}

let t = threads.spawn(bhaag, 0)
print(t.wait())
let u = threads.spawn(bhaag, 5)
print(u.wait())
```
```text
fail("the task crashed: a whole number was divided by zero - check the number before dividing")
ok(2)
```

## `parallel`: list ke har item par ek saath

```niv
import { threads }

fn shout(s: String) -> String {
    s + "!"
}

print(threads.parallel(["a", "b", "c"], shout))
```
```text
["a!", "b!", "c!"]
```

`threads.parallel(list, function)`: function ko list ke har item par chalata hai, sab ek saath, aur jawab ki nayi list deta hai (usi order mein).

Kitne CPU hain: `threads.cpus()` (ek number deta hai).

```niv
import { threads }
print(threads.cpus() > 0)
```
```text
true
```

## `Shared`: ek value jo sab jobs use karein

Agar kai jobs ek hi counter badhayein to gadbad ho sakti hai (do log ek hi saath ek hi page par likhein). `Shared` iske liye hai: ye ek safe dibba hai.

```niv
import { threads }

fn bump(h: Shared of Int) -> Int {
    for i in 0..10 {
        h.add(1)
    }
    return 0
}

let hits = threads.shared(0)
let jobs = [threads.spawn(bump, hits), threads.spawn(bump, hits), threads.spawn(bump, hits)]
for j in jobs {
    j.wait()
}
print(hits.get())
```
```text
30
```

Teen jobs ne 10-10 baar `add(1)` kiya, to 30. `hits.get()` se value padhte hain.

## `Chan`: jobs ke beech daakghar

`Chan` ek letterbox hai. Ek job `send` karta hai, doosra `receive` karta hai.

```niv
import { threads }

fn adder(box: Chan of Int, total: Shared of Int) {
    forever {
        match box.receive() {
            some n { total.add(n) }
            none { break }
        }
    }
}

let box: Chan of Int = threads.channel()
let total = threads.shared(0)
let workers = [threads.spawn(adder, box, total), threads.spawn(adder, box, total)]
for i in 1..=100 {
    box.send(i)
}
box.close()
for w in workers {
    w.wait()
}
print(total.get())
```
```text
5050
```

- `threads.channel()` ke saath kind likhna zaroori hai: `let box: Chan of Int = ...`.
- Do `adder` jobs letterbox se number nikaal kar `total` mein jodte hain.
- `box.receive()` agle number ka intezar karta hai. `box.close()` ke baad jab dibba khaali ho jaye to `none` milta hai, aur job `break` karke ruk jata hai.
- 1 se 100 ka jod 5050 hota hai.

## `detach`: ye thread nahi hai!

Naam se dhokha mat khana. `detach` thread nahi chalata. Ye **package** ka shabd hai: ye batata hai "is file ko package se alag kar do" (chapter 12 yaad karo). Ye sirf `src/main.niv` mein likhte hain.

```package
--- pack.kind
name = "demo"
version = "1.0.0"
year = "2026"
--- src/main.niv
detach { notes }
print(double(4))
--- src/helper.niv
fn double(x: Int) -> Int {
    x * 2
}
--- src/notes.niv
yahan kuch bhi likha ho, galti bhi, koi dikkat nahi
```
```text
8
```

`notes.niv` `src` mein padi rehti hai (tumhare notes ki tarah), par `detach` ki wajah se Niv usse chalata hi nahi, to uski galtiyan bhi nahi aatin.

## Dhyan do

- `threads.spawn` mein function ka naam likho, bina `()` ke: `spawn(slow_square, 6)`.
- `wait()` hamesha `Result` deta hai (`ok(..)` ya `fail(..)`).
- `Shared` aur `Chan` ke saath kind likhna padta hai jab function ke input mein likho: `h: Shared of Int`, `box: Chan of Int`.
- Abhi bade threaded programs mein memory saaf karne wala hissa (GC) poori tarah theek nahi hai. Chhote kaam ke liye theek hai, par bade programs mein dhyan se test karna.
- `detach` sirf package ke liye hai (thread se uska koi rishta nahi).

## Abhyas

1. `cube(n: Int)` function likho jo `n * n * n` de. Usse `threads.spawn` se `3` par chalao aur `wait()` print karo.
2. `threads.parallel` se `[1, 2, 3, 4]` ke har number ko double karo (`fn double(n: Int) -> Int`).
3. `Shared of Int` banao. 4 jobs har ek 5 baar `add(1)` karein. Aakhir mein total print karo (sochkar bolo kitna aana chahiye).
4. Sach ya jhooth: "`detach { notes }` ek nayi thread shuru karta hai." Kyun?

### Jawab

**1.**

```niv
import { threads }

fn cube(n: Int) -> Int {
    return n * n * n
}

let t = threads.spawn(cube, 3)
print(t.wait())
```
```text
ok(27)
```

**2.**

```niv
import { threads }

fn double(n: Int) -> Int {
    return n * 2
}

print(threads.parallel([1, 2, 3, 4], double))
```
```text
[2, 4, 6, 8]
```

**3.** 4 jobs x 5 = 20.

```niv
import { threads }

fn bump(h: Shared of Int) -> Int {
    for i in 0..5 {
        h.add(1)
    }
    return 0
}

let hits = threads.shared(0)
let jobs = [threads.spawn(bump, hits), threads.spawn(bump, hits), threads.spawn(bump, hits), threads.spawn(bump, hits)]
for j in jobs {
    j.wait()
}
print(hits.get())
```
```text
20
```

**4.** Jhooth. `detach` package ka shabd hai: wo file ko package se bahar rakhta hai, koi thread shuru nahi karta. Thread ke liye `threads.spawn` hai.

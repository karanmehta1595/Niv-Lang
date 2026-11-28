# Chapter 6 - Loops: kaam baar-baar karna

Computer ko ek kaam 100 baar karwana ho to 100 `print` nahi likhte. **Loop** likhte hain.

## `repeat` - itni baar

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

## `for` aur range

`0..5` ka matlab 0, 1, 2, 3, 4 (aakhri 5 **nahi** aata). `1..=5` ka matlab 1, 2, 3, 4, 5 (aakhri bhi aata hai).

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

Table banate hain:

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

## `while` - jab tak sach hai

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

`while` har baar pehle condition dekhta hai. `i += 1` bhool gaye to loop kabhi nahi rukega!

## `forever` aur `break`

`forever` hamesha chalta hai, jab tak tum `break` na likho.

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

## `continue` - ye round chhodo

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

Jod (even) numbers par `continue` se agle round par chale gaye, isliye sirf 1, 3, 5 chhape.

## List ke saath `for`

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

`for i, p in phal` mein `i` number (0 se) hai aur `p` cheez.

## Jodte jaana (total)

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

## Loop ke andar loop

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

## Dhyan do

- `0..5` mein 5 nahi aata. `0..=5` mein aata hai.
- `break` aur `continue` sirf loop ke andar likhe ja sakte hain.

## Abhyas

1. 1 se 10 tak sab numbers print karo.
2. 1 se 20 tak sirf jod (even) numbers print karo.
3. 1 se 100 tak ka jod nikalo aur print karo (jawab 5050 hona chahiye).
4. Ek tikon banao:
```
*
**
***
****
```
(Hint: `for` ke andar `repeat` aur `print!("*")`.)

### Jawab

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

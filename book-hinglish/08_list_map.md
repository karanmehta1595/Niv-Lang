# Chapter 8 - List, Map aur Set

Ab tak ek dibbe mein ek cheez thi. **List** ek dibba hai jisme kai cheezein line se rakhi hoti hain.

## List banana aur padhna

```niv
let nums = [5, 3, 8, 1]
print(nums)
print(len(nums))
print(nums[0])
print(nums[-1])
print(nums[1..3])
```
```text
[5, 3, 8, 1]
4
5
1
[3, 8]
```

- `[ ]` mein comma se cheezein.
- Ginti **0 se** shuru hoti hai: `nums[0]` pehli cheez.
- `nums[-1]` aakhri cheez, `nums[-2]` aakhri se pehle wali.
- `nums[1..3]` = index 1 aur 2 (3 nahi aata), jaise range mein.

List ek hi kind ki cheezein rakhti hai (sab Int, ya sab String).

## Jodna, nikalna

```niv
let nums = [5, 3, 8]
nums.add(10)
print(nums)
nums.remove(0)
print(nums)
let last = nums.pop()
print(last, nums)
```
```text
[5, 3, 8, 10]
[3, 8, 10]
some(10) [3, 8]
```

- `add(x)` aakhir mein jodta hai.
- `remove(i)` index `i` wali cheez hatata hai.
- `pop()` aakhri cheez nikal leta hai. Jawab `some(10)` jaisa aata hai ("shayad", kyunki list khaali ho to kuch nahi milta). Isko chapter 10 mein kholna seekhenge.

## Khaali list

`push(x)` bhi `add(x)` jaisa hi hai. Yahi shabd (`pop`, `push`, `insert`, `remove`, `clear`) Text par bhi chalte hain (chapter 4), aur Deque par bhi (`pop` = aakhri nikalo).

```niv
let t = "abc"
t.push("d")
print(t.pop(), t)
let d = deque([1, 2])
d.push(3)
print(d.pop(), d.first())
let m = {"a": 1}
print(m.has("a"), m.contains("z"))
let s = set([1, 2])
s.push(3)
print(s.contains(3))
```
```text
some("d") abc
some(3) 1
true false
true
```

Khaali list banate waqt batana padta hai ki usme kya aayega:

```niv
let naam: List of String = []
naam.add("Raj")
naam.add("Asha")
print(naam)
print(naam.join(" aur "))
```
```text
["Raj", "Asha"]
Raj aur Asha
```

## Sab cheezon par kaam

```niv
let nums = [4, 8, 1, 9]
print(sum(nums))
print(nums.min(), nums.max())
print(average(nums))
print(sorted(nums))
print(sorted_desc(nums))
print(reversed(nums))
print(nums.contains(8))
print(nums.index_of(9))
```
```text
22
1 9
5.5
[1, 4, 8, 9]
[9, 8, 4, 1]
[9, 1, 8, 4]
true
3
```

`sorted` nayi list deta hai, purani waisi hi rehti hai. Purani ko hi badalna ho to `nums.sort()` (ye kuch wapas nahi deta).

```niv
let nums = [3, 1, 2]
nums.sort()
print(nums)
```
```text
[1, 2, 3]
```

## `map`, `filter`, `fold` - chhote function ke saath

Chapter 7 ka `x => ...` yahan kaam aata hai.

```niv
let nums = [1, 2, 3, 4, 5]
print(nums.map(x => x * 10))
print(nums.filter(x => x % 2 == 1))
print(nums.fold(0, (acc, x) => acc + x))
print(nums.any(x => x > 4))
print(nums.all(x => x > 0))
print(nums.find(x => x > 3))
```
```text
[10, 20, 30, 40, 50]
[1, 3, 5]
15
true
true
some(4)
```

- `map(f)` - har cheez par `f`, nayi list.
- `filter(f)` - sirf wahi jin par `f` `true` de.
- `fold(shuru, (jama, x) => ...)` - sab ko ek mein sametna.
- `any` / `all` - koi ek / sab ke liye sach?
- `find` - pehli milti cheez (ya `none`, chapter 10).

## Kuch aur kaam

```niv
print(take([1, 2, 3, 4], 2))
print(skip([1, 2, 3, 4], 2))
print(unique([1, 1, 2, 2, 3]))
print(zip([1, 2], ["a", "b"]))
```
```text
[1, 2]
[3, 4]
[1, 2, 3]
[(1, "a"), (2, "b")]
```

## Map - naam se dhoondhna

**Map** mein "chaabi (key) -> value" ki jodiyan hoti hain, jaise dictionary: shabd -> matlab.

```niv
let stock: Map of String to Int = {}
stock["aam"] = 5
stock["kela"] = 12
print(stock)
print(stock["aam"])
stock["aam"] += 3
print(stock["aam"])
print(len(stock))
```
```text
{"aam": 5, "kela": 12}
5
8
2
```

Map ke upar ghumna:

```niv
let stock = {"aam": 5, "kela": 12}
for naam, qty in stock {
    print(naam, qty)
}
print(stock.keys())
print(stock.values())
```
```text
aam 5
kela 12
["aam", "kela"]
[5, 12]
```

Kya chaabi map mein hai? Ya hata do:

```niv
let stock = {"aam": 5, "kela": 12}
print("aam" in stock)
print("seb" in stock)
print(stock.get("seb"))
print(stock.get("aam"))
stock.remove("aam")
print(stock)
```
```text
true
false
none
some(5)
{"kela": 12}
```

`get` seedha jawab nahi, "shayad" deta hai (`some(5)` ya `none`). Chapter 10 mein dekhenge. Jo chaabi hai hi nahi uska `stock["seb"]` program rok deta hai.

## Set - bina doharaye cheezein

```niv
let s = set([1, 1, 2, 3, 3])
print(s)
print(s.has(2), s.len())
```
```text
Set {1, 2, 3}
true 3
```

## Dhyan do

- Ginti 0 se. Index list se bahar gaya to program ruk jata hai.
- List mein ek hi kind. `[1, "a"]` error hai.
- Khaali list/map ka kind likhna zaroori hai.

```niv
let l = [1, 2]
print(l[5])
```
```error
l has 2 item(s), but you asked for item 5
```

## Abhyas

1. `[3, 7, 1, 9, 4]` ka jod, sabse chhota, sabse bada print karo.
2. Ek list `marks = [45, 80, 33, 91, 60]`. Sirf 60 ya upar wale marks print karo (`filter`).
3. `["a", "b", "c"]` ko `for i, x in ...` se aise print karo: `0 a`, `1 b`, `2 c`.
4. Map `daam` banao: `"chai"` -> 10, `"samosa"` -> 15. Dono ka total daam nikalo (`for` se).

### Jawab

**1.**

```niv
let nums = [3, 7, 1, 9, 4]
print(sum(nums), nums.min(), nums.max())
```
```text
24 1 9
```

**2.**

```niv
let marks = [45, 80, 33, 91, 60]
print(marks.filter(m => m >= 60))
```
```text
[80, 91, 60]
```

**3.**

```niv
for i, x in ["a", "b", "c"] {
    print(i, x)
}
```
```text
0 a
1 b
2 c
```

**4.**

```niv
let daam = {"chai": 10, "samosa": 15}
let total = 0
for _naam, d in daam {
    total += d
}
print(total)
```
```text
25
```

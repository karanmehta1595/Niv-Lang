# Chapter 8 - List, Map and Set

Until now a box held one thing. A **List** is a box that holds many things in a row.

## Making and reading a list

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

- Inside `[ ]`, things are separated by commas.
- Counting **starts at 0**: `nums[0]` is the first thing.
- `nums[-1]` is the last thing, `nums[-2]` the one before the last.
- `nums[1..3]` = index 1 and 2 (3 is not included), just like in a range.

A list holds things of one kind (all Int, or all String).

## Adding and taking out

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

- `add(x)` adds at the end.
- `remove(i)` removes the thing at index `i`.
- `pop()` takes out the last thing. The answer comes as `some(10)` (a "maybe", because if the list is empty there is nothing to get). We will learn to open it in chapter 10.

## The same words on other kinds

`push(x)` is the same as `add(x)`. The same words (`pop`, `push`, `insert`, `remove`, `clear`) also work on Text (chapter 4), and on a Deque too (`pop` = take the last).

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

When you make an empty list, you must say what will go in it:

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

## Work on all the things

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

`sorted` gives a new list, and the old one stays as it was. To change the old one itself use `nums.sort()` (it gives nothing back).

```niv
let nums = [3, 1, 2]
nums.sort()
print(nums)
```
```text
[1, 2, 3]
```

## `map`, `filter`, `fold` - with a small function

The `x => ...` from chapter 7 is useful here.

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

- `map(f)` - apply `f` to every thing, giving a new list.
- `filter(f)` - only those for which `f` gives `true`.
- `fold(start, (total, x) => ...)` - gather everything into one.
- `any` / `all` - true for at least one / for all?
- `find` - the first thing that matches (or `none`, chapter 10).

## A few more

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

## Map - finding by name

A **Map** holds pairs of "key -> value", like a dictionary: word -> meaning.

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

Going through a Map:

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

Is the key in the map? Or remove it:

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

`get` does not give the answer directly, it gives a "maybe" (`some(5)` or `none`). We will see it in chapter 10. `stock["seb"]` for a key that is not there stops the program.

## Set - things without repeats

```niv
let s = set([1, 1, 2, 3, 3])
print(s)
print(s.has(2), s.len())
```
```text
Set {1, 2, 3}
true 3
```

## Note

- Counting starts at 0. If the index goes outside the list, the program stops.
- One kind in a list. `[1, "a"]` is an error.
- For an empty list/map you must write the kind.

```niv
let l = [1, 2]
print(l[5])
```
```error
l has 2 item(s), but you asked for item 5
```

## Exercises

1. Print the sum, the smallest and the biggest of `[3, 7, 1, 9, 4]`.
2. A list `marks = [45, 80, 33, 91, 60]`. Print only the marks that are 60 or above (`filter`).
3. Print `["a", "b", "c"]` with `for i, x in ...` like this: `0 a`, `1 b`, `2 c`.
4. Make a Map `daam` (prices): `"chai"` -> 10, `"samosa"` -> 15. Find the total price of both (with `for`).

### Answers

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

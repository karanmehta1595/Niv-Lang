# Chapter 4 - Text (String) aur Char

Text ko Niv mein **String** kehte hain. Double quotes `" "` ke andar likhte hain.

```niv
let naam = "Asha"
print("Namaste {naam}!")
print("2 + 3 = {2 + 3}")
```
```text
Namaste Asha!
2 + 3 = 5
```

`{ }` ke andar variable ya hisaab likho, Niv uski value text mein daal deta hai. Asli `{` ya `}` chahiye to `\{` aur `\}` likho.

## Text jodna

```niv
let pehla = "Ram"
let doosra = "Lal"
print(pehla + " " + doosra)
print("ab" + "cd")
```
```text
Ram Lal
abcd
```

## Lambai aur badalna

```niv
let s = "Hello"
print(len(s))
print(s.upper())
print(s.lower())
print(s.reverse())
print(s.repeat(2))
print("  gap  ".trim())
```
```text
5
HELLO
hello
olleH
HelloHello
gap
```

`len(s)` text ki lambai batata hai. Baaki "dot" wale kaam (`s.upper()`) text ko badal kar **nayi** text dete hain; `s` khud nahi badalta.

## Dhoondhna, badalna, todna

```niv
let line = "aam, kela, santra"
print(line.contains("kela"))
print(line.starts_with("aam"))
print(line.ends_with("santra"))
print(line.replace("kela", "seb"))
print(line.split(", "))
print("ek do teen".words())
print(slice("namaste", 0, 3))
```
```text
true
true
true
aam, seb, santra
["aam", "kela", "santra"]
["ek", "do", "teen"]
nam
```

- `contains` - kya andar ye hai? (`true`/`false`)
- `replace(purana, naya)` - badal do.
- `split(alag-karne-wala)` - todkar **list** banata hai (list chapter 8 mein).
- `words()` - space se tod kar list.
- `slice(s, a, b)` - `a` se `b` se *pehle* tak ka tukda (0 se ginti).

## Text mein badlav: pop, push, clear (List jaise)

Jo shabd List par hain wahi Text par bhi chalte hain. Ye text ko **wahin** badalte hain jahan wo rakha hai, isliye pehle `let` se naam do.

```niv
let digit = "123"
digit.push("4")
print(digit)
let gaya = digit.pop()
print(gaya, digit)
digit.insert(1, "-")
print(digit)
print(digit.remove(1), digit)
digit.clear()
print(digit.pop(), digit.is_empty())
```
```text
1234
some("4") 123
1-23
- 123
none true
```

- `pop()` aakhri **akshar** hatata hai aur "shayad" (`some(..)`) mein wapas deta hai; khaali text par `none`. Calculator ka backspace bas `digit.pop()` hai.
- `push(x)` aakhir mein jodta hai (`digit += x` jaisa). `clear()` khaali kar deta hai.
- `insert(i, x)` index `i` par `x` daalta hai, `remove(i)` wahan ka akshar hatakar wapas deta hai.
- Akshar wahi jo dikhta hai: Hindi `"नमस्ते"` mein 3 akshar hain, to `pop()` pura `स्ते` hatata hai, matra adha nahi.
- Bina naam wale text par (`"abc".pop()`) error aata hai, kyunki badla hua text rakhne ki jagah nahi.

## Text ko number mein badalna

```niv
let a = "12".parse_int().otherwise(0)
let b = "abc".parse_int().otherwise(0)
print(a + 1, b)
let c = "3.5".parse_float().otherwise(0.0)
print(c * 2.0)
```
```text
13 0
7.0
```

`parse_int` text ko Int banane ki koshish karta hai. Text number na ho to galti ho sakti hai, isliye jawab "shayad" hota hai; `.otherwise(0)` kehta hai "agar na bane to 0 le lo". (Chapter 10 mein poora samjhenge.)

## Text sajana

```niv
print("{3.14159:.2}")
print("{7:05}")
print("{255:x}")
print("{255:b}")
print(center("hi", 10, '-'))
print(commas(1234567))
```
```text
3.14
00007
ff
11111111
----hi----
1,234,567
```

- `:.2` point ke baad 2 digit. `:05` zero se bharke 5 jagah.
- `:x` hex, `:b` binary.
- `center(text, chaudai, bharne-ka-akshar)` beech mein rakhta hai.
- `commas(n)` bade number mein comma lagata hai.

## Char - ek akshar

Text mein bahut akshar hote hain. **Char** sirf ek akshar hai, aur single quotes `' '` mein likhte hain: `'A'`. Dhyan rakho: `'A'` Char hai, `"A"` String hai. Dono alag hain.

```niv
let c = 'A'
print(c, c.is_letter(), c.is_digit())
print(int(c))
print(from_code(66))
print('7'.is_digit())
```
```text
A true false
65
B
true
```

`int('A')` akshar ka code deta hai (65), aur `from_code(66)` code se akshar.

## Text ke har akshar par ghumna

```niv
for ch in "hey" {
    print(ch)
}
```
```text
h
e
y
```

## Hindi aur emoji

Hindi, aur kisi bhi bhasha ke akshar chalte hain. `len` chhote-chhote hisse ginta hai (matra bhi alag), `letters` asli dikhne wale akshar ginta hai.

```niv
let h = "नमस्ते"
print(h)
print(len(h), letters(h))
```
```text
नमस्ते
6 3
```

## Dhyan do

- `"Asha" + 5` galat hai; `"Asha" + text(5)` sahi.
- `"A"` aur `'A'` alag hain.
- `"abc"[0]` jaise text mein index abhi nahi chalta. Akshar chahiye to `for ch in ...` ya `slice` use karo.

## Abhyas

1. Apna naam text mein rakho aur `"Namaste {naam}, tumhare naam mein {len(naam)} akshar hain"` print karo.
2. `"mere dost ka naam Ravi hai"` mein `Ravi` ko `Sita` se badlo.
3. `"a-b-c-d"` ko `-` par todkar print karo.
4. `"Hello World"` mein kitne akshar hain, aur sab UPPER karke print karo.

### Jawab

**1.**

```niv
let naam = "Karan"
print("Namaste {naam}, tumhare naam mein {len(naam)} akshar hain")
```
```text
Namaste Karan, tumhare naam mein 5 akshar hain
```

**2.**

```niv
let s = "mere dost ka naam Ravi hai"
print(s.replace("Ravi", "Sita"))
```
```text
mere dost ka naam Sita hai
```

**3.**

```niv
print("a-b-c-d".split("-"))
```
```text
["a", "b", "c", "d"]
```

**4.**

```niv
let s = "Hello World"
print(len(s))
print(s.upper())
```
```text
11
HELLO WORLD
```

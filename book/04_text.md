# Chapter 4 - Text (String) and Char

Niv calls text a **String**. You write it inside double quotes `" "`.

```niv
let naam = "Asha"
print("Namaste {naam}!")
print("2 + 3 = {2 + 3}")
```
```text
Namaste Asha!
2 + 3 = 5
```

Inside `{ }` write a variable or a calculation, and Niv puts its value into the text. If you want a real `{` or `}`, write `\{` and `\}`.

## Joining text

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

## Length and changing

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

`len(s)` gives the length of the text. The other "dot" functions (`s.upper()`) change the text and give you a **new** text; `s` itself does not change.

## Finding, replacing, splitting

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

- `contains` - is this inside? (`true`/`false`)
- `replace(old, new)` - swap it.
- `split(separator)` - breaks the text into a **list** (lists come in chapter 8).
- `words()` - breaks at spaces into a list.
- `slice(s, a, b)` - the piece from `a` up to *before* `b` (counting starts at 0).

## Changing text in place: pop, push, clear (like a List)

The words that work on a List also work on Text. These change the text **right where it is kept**, so give it a name with `let` first.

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

- `pop()` removes the last **character** and gives it back inside a "maybe" (`some(..)`); on empty text it gives `none`. A calculator's backspace is just `digit.pop()`.
- `push(x)` adds at the end (like `digit += x`). `clear()` empties it.
- `insert(i, x)` puts `x` at position `i`, and `remove(i)` removes the character there and gives it back.
- A character is what you see: in the Hindi `"नमस्ते"` there are 3 characters, so `pop()` removes the whole `स्ते`, not half a vowel sign.
- On text without a name (`"abc".pop()`) you get an error, because there is no place to keep the changed text.

## Turning text into a number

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

`parse_int` tries to turn text into an Int. If the text is not a number it can fail, so the answer is a "maybe"; `.otherwise(0)` says "if it does not work, take 0". (We will understand this fully in chapter 10.)

## Making text look nice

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

- `:.2` means 2 digits after the point. `:05` fills 5 places with zeros.
- `:x` is hex, `:b` is binary.
- `center(text, width, filler)` puts the text in the middle.
- `commas(n)` puts commas in a big number.

## Char - one character

Text has many characters. A **Char** is just one character, written in single quotes `' '`: `'A'`. Remember: `'A'` is a Char, `"A"` is a String. They are different.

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

`int('A')` gives the code of the character (65), and `from_code(66)` gives the character from a code.

## Going through every character of a text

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

## Hindi and emoji

Hindi, and characters of any language, work. `len` counts the small pieces (vowel signs too), `letters` counts the characters as they look.

```niv
let h = "नमस्ते"
print(h)
print(len(h), letters(h))
```
```text
नमस्ते
6 3
```

## Note

- `"Asha" + 5` is wrong; `"Asha" + text(5)` is right.
- `"A"` and `'A'` are different.
- An index like `"abc"[0]` does not work on text yet. If you need a character, use `for ch in ...` or `slice`.

## Exercises

1. Keep your name in a text and print `"Namaste {naam}, tumhare naam mein {len(naam)} akshar hain"`.
2. In `"mere dost ka naam Ravi hai"` replace `Ravi` with `Sita`.
3. Split `"a-b-c-d"` at `-` and print it.
4. How many characters are in `"Hello World"`? Print it in UPPER case too.

### Answers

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

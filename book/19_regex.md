# Chapter 19 - Regex and URL: finding patterns in text

Suppose you must take out all the **phone numbers** from a long text. Every number looks different, but all of them have **digits**. Such a "way of looking" is called a **pattern**, and finding text with a pattern is called **regex**.

At the start: `import { regex }`.

## The letters of a pattern

| Pattern | Meaning |
|---|---|
| `[0-9]` or `\d` | one digit |
| `[a-z]` | one small letter from a to z |
| `\w` | one letter, digit or `_` |
| `\s` | one blank space |
| `.` | any one character |
| `+` | the previous part **one or more** times |
| `*` | the previous part **zero or more** times |
| `?` | the previous part **may or may not be there** |
| `( )` | a group (catch one part separately) |
| `\|` | or |
| `^` | the start of the text |
| `$` | the end of the text |

To make a `.` (dot) inside a pattern a real dot, write `\.`.

## `matches`: is the whole text like the pattern?

```niv
import { regex }

print(regex.matches("^[a-z]+@[a-z]+\.com$", "karan@mail.com"))
print(regex.matches("^[a-z]+@[a-z]+\.com$", "karan@mail"))
print(regex.matches("^[0-9]+$", "12345"))
print(regex.matches("^[0-9]+$", "123a5"))
```
```text
true
false
true
false
```

With `^` and `$` it checks the "whole text". Without them it checks "anywhere inside the text".

## `find` and `find_all`: look for it

```niv
import { regex }

print(regex.find("[0-9]+", "kamra 42 aur 7"))
print(regex.find_all("[0-9]+", "kamra 42 aur 7"))
print(regex.find("[0-9]+", "koi number nahi"))
```
```text
some("42")
["42", "7"]
none
```

`find` gives the first match (an `Option`), `find_all` gives a list of all of them.

## `groups`: the part inside brackets

```niv
import { regex }

print(regex.groups("(\w+)@(\w+)\.com", "mail karan@site.com"))
print(regex.groups("(\w+)@(\w+)\.com", "kuch nahi"))
```
```text
some(["karan", "site"])
none
```

Every `( )` is a group. `karan` is in the first group, `site` in the second.

## `replace` and `split`

```niv
import { regex }

print(regex.replace("(\d+)-(\d+)", "phone 98-76", "$2/$1"))
print(regex.split(",\s*", "a, b,c"))
```
```text
phone 76/98
["a", "b", "c"]
```

- `replace(pattern, text, new)`: swaps the matching part with `new`. `$1`, `$2` are the parts of the groups.
- `split(pattern, text)`: cuts the text at the pattern and makes a list. `,\s*` = "a comma, then any spaces".

## Braces for counting

For "how many times" in a pattern you write `a{2,3}`. In Niv text the braces must be written as `\{` and `\}`.

```niv
import { regex }

print(regex.matches("^a\{2,3\}$", "aa"))
print(regex.matches("^a\{2,3\}$", "aaaa"))
```
```text
true
false
```

## URL: breaking up a website address

A URL like `https://site.com:8080/a/b?x=1#top` has many parts. At the start: `import { url }`.

```niv
import { url }

match url.parts("https://site.com:8080/a/b?x=1#top") {
    ok p {
        print(p.get("host"), p.get("port"))
        print(p.get("path"))
    }
    fail why {
        print(why)
    }
}
print(url.query("naam=Karan&sheher=Indore"))
print(url.encode("a b&c"))
print(url.decode("a%20b"))
```
```text
some("site.com") some("8080")
some("/a/b")
{"naam": "Karan", "sheher": "Indore"}
a%20b%26c
ok("a b")
```

- `url.parts(..)` gives a `Result`, and in it there are `scheme`, `host`, `port`, `path`, `query`, `fragment`.
- `url.query("x=1&y=2")` makes a Map from the part after `?`.
- `url.encode` changes spaces and special characters into `%20`-type codes (so that it is safe in a URL), `url.decode` changes them back (a `Result`).

## Note

- In a pattern text you can write `\d`, `\w`, `\s`, `\.` directly (one backslash).
- For braces use `\{` `\}`.
- Questions like `find`, `groups` give an `Option`: `none` if nothing is found.
- For small jobs `matches` and `find_all` are the most useful.

## Exercises

1. From `"tel 98765 aur 12345 ya 777"` take out all the numbers with `find_all`.
2. With `regex.matches` check that `"ab12"` has only letters and digits (`^[a-z0-9]+$`). Then try `"ab 12"`.
3. `split` `"a1b22c333"` at the digits (`[0-9]+`).
4. From `url.query("naam=Neha&umar=12")` take out `"umar"`.

### Answers

**1.**

```niv
import { regex }
print(regex.find_all("[0-9]+", "tel 98765 aur 12345 ya 777"))
```
```text
["98765", "12345", "777"]
```

**2.**

```niv
import { regex }
print(regex.matches("^[a-z0-9]+$", "ab12"))
print(regex.matches("^[a-z0-9]+$", "ab 12"))
```
```text
true
false
```

**3.**

```niv
import { regex }
print(regex.split("[0-9]+", "a1b22c333"))
```
```text
["a", "b", "c", ""]
```

(Nothing was left after `333` at the end, so you get one empty text `""`.)

**4.**

```niv
import { url }
print(url.query("naam=Neha&umar=12").get("umar"))
```
```text
some("12")
```

# Chapter 19 - Regex aur URL: text mein pattern dhoondhna

Maan lo tumhe ek lambe text mein se saare **phone number** nikalne hain. Har number alag dikhta hai, par sabme **digits** hote hain. Aise "dikhne ke tareeke" ko **pattern** kehte hain, aur pattern se text dhoondhne ko **regex**.

Shuru mein: `import { regex }`.

## Pattern ke akshar

| Pattern | Matlab |
|---|---|
| `[0-9]` ya `\d` | ek digit |
| `[a-z]` | a se z tak ka ek chhota akshar |
| `\w` | ek akshar, digit ya `_` |
| `\s` | ek khaali jagah (space) |
| `.` | koi bhi ek akshar |
| `+` | pichla hissa **ek ya zyada** baar |
| `*` | pichla hissa **zero ya zyada** baar |
| `?` | pichla hissa **ho bhi sakta hai, nahi bhi** |
| `( )` | group (ek hissa alag pakadna) |
| `\|` | ya |
| `^` | text ki shuruaat |
| `$` | text ka ant |

Pattern ke andar `.` (bindu) ko sach-much bindu banana ho to `\.` likho.

## `matches`: poora text pattern jaisa hai?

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

`^` aur `$` lagane se "poora text" jaanchta hai. Bina inke "text ke andar kahin bhi".

## `find` aur `find_all`: dhoondho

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

`find` pehla milne wala deta hai (`Option`), `find_all` sab ki list.

## `groups`: bracket ke andar ka hissa

```niv
import { regex }

print(regex.groups("(\w+)@(\w+)\.com", "mail karan@site.com"))
print(regex.groups("(\w+)@(\w+)\.com", "kuch nahi"))
```
```text
some(["karan", "site"])
none
```

Har `( )` ek group hai. Pehle group mein `karan`, doosre mein `site`.

## `replace` aur `split`

```niv
import { regex }

print(regex.replace("(\d+)-(\d+)", "phone 98-76", "$2/$1"))
print(regex.split(",\s*", "a, b,c"))
```
```text
phone 76/98
["a", "b", "c"]
```

- `replace(pattern, text, naya)`: milne wale hissa ko `naya` se badalta hai. `$1`, `$2` group ke hissa hain.
- `split(pattern, text)`: pattern par text ko kaatkar list banata hai. `,\s*` = "comma, phir koi bhi space".

## Ginti wale braces

Pattern mein "kitni baar" ke liye `a{2,3}` likhte hain. Niv text mein braces ko `\{` aur `\}` likhna padta hai.

```niv
import { regex }

print(regex.matches("^a\{2,3\}$", "aa"))
print(regex.matches("^a\{2,3\}$", "aaaa"))
```
```text
true
false
```

## URL: website ka pata todna

URL jaise `https://site.com:8080/a/b?x=1#top` mein kai hisse hote hain. Shuru mein: `import { url }`.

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

- `url.parts(..)` ek `Result` deta hai, usme `scheme`, `host`, `port`, `path`, `query`, `fragment` hote hain.
- `url.query("x=1&y=2")` `?` ke baad wala hissa Map bana deta hai.
- `url.encode` space aur khaas akshar ko `%20`-type code mein badalta hai (taaki URL mein safe jaye), `url.decode` wapas karta hai (`Result`).

## Dhyan do

- Pattern text mein `\d`, `\w`, `\s`, `\.` seedhe likh sakte ho (ek backslash).
- Braces ke liye `\{` `\}`.
- `find`, `groups` jaise sawal `Option` dete hain: na mile to `none`.
- Chhote kaam ke liye `matches` aur `find_all` sabse kaam ke hain.

## Abhyas

1. `"tel 98765 aur 12345 ya 777"` mein se saare numbers `find_all` se nikalo.
2. `regex.matches` se jaanchlo ki `"ab12"` mein sirf letters aur digits hain (`^[a-z0-9]+$`). Phir `"ab 12"` par.
3. `"a1b22c333"` ko digits par `split` karo (`[0-9]+`).
4. `url.query("naam=Neha&umar=12")` mein se `"umar"` nikalo.

### Jawab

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

(Aakhir mein `333` ke baad kuch nahi bacha, isliye ek khaali text `""` milta hai.)

**4.**

```niv
import { url }
print(url.query("naam=Neha&umar=12").get("umar"))
```
```text
some("12")
```

# Chapter 18 - JSON, hash aur base64

**JSON** ek aisa text hai jisme computer apas mein cheezein bhejte hain. Dekhne mein aisa:

`{"naam": "Karan", "umar": 30}`

Isme naam aur value ke jode hote hain. Websites, apps, files, sab JSON istemal karte hain. Niv ke paas JSON padhne aur likhne ka khud ka tareeka hai.

Shuru mein: `import { json }`.

## Ek zaroori baat: braces ka escape

Niv ke text mein `{ }` ka matlab hai "yahan variable ki value rakho" (chapter 4: `"{x}"`). Isliye JSON text ke apne braces ko `\{` aur `\}` likhte hain. Aur text ke andar ke quote ko `\"`.

## JSON padhna: `json.parse`

```niv
import { json }

let text = "\{\"naam\": \"Karan\", \"umar\": 30, \"ghar\": \{\"sheher\": \"Indore\"\}, \"bhasha\": [\"hindi\", \"english\"]\}"

match json.parse(text) {
    ok j {
        print(j.get_text("naam"), j.get_int("umar"))
        print(j.get_text("ghar.sheher"))
        print(j.get_text("bhasha.1"))
        print(j.get_text("kuch nahi"))
    }
    fail why {
        print("JSON galat hai:", why)
    }
}
```
```text
some("Karan") some(30)
some("Indore")
some("english")
none
```

- `json.parse(text)` ek `Result` deta hai: `ok(JSON)` ya `fail(kaaran)`.
- `j.get_text("naam")`, `j.get_int("umar")`, `j.get_float(..)`, `j.get_bool(..)`: naam do, aur `Option` milta hai (`some(..)` ya `none` agar wo cheez nahi hai).
- Andar ki cheez ke liye naam **bindu (.) se jodo**: `"ghar.sheher"`. List ke item ke liye number: `"bhasha.1"` (ginti 0 se shuru hoti hai, to `1` doosra item hai).

## Chhoti-badi cheezein

```niv
import { json }

match json.parse("\{\"ok\": true, \"pi\": 3.5, \"a\": [10, 20, 30]\}") {
    ok j {
        print(j.get_bool("ok"), j.get_float("pi"), j.get_int("a.2"))
        print(j.keys())
        print(j.get("a"))
    }
    fail why {
        print(why)
    }
}
```
```text
some(true) some(3.5) some(30)
["ok", "pi", "a"]
some([10,20,30])
```

`j.keys()` saare naam deta hai (jis order mein likhe the). `j.get("a")` poori cheez deta hai.

## List ke upar ghoomna: `dig`, `items`

```niv
import { json }

match json.parse("\{\"bhasha\": [\"hindi\", \"english\", \"gujarati\"]\}") {
    ok j {
        for item in j.dig("bhasha").otherwise(json.null()).items() {
            print("bhasha:", item.as_text().otherwise("?"))
        }
    }
    fail why {
        print(why)
    }
}
```
```text
bhasha: hindi
bhasha: english
bhasha: gujarati
```

- `j.dig("bhasha")` bhi ek `Option` hai: wo cheez mile to `some`, na mile to `none`.
- `.otherwise(json.null())`: na mile to khaali JSON le lo (tab loop mein kuch nahi chalega).
- `.items()` list ke saare item deta hai. `item.as_text()` har item ko text banata hai (`Option`, isliye `.otherwise("?")`).

## Sundar roop: `pretty`

```niv
import { json }

match json.parse("\{\"a\": 1, \"b\": [2, 3]\}") {
    ok j { print(j.pretty()) }
    fail why { print(why) }
}
```
```text
{
  "a": 1,
  "b": [
    2,
    3
  ]
}
```

## Galat JSON

```niv
import { json }
print(json.parse("[1, 2,"))
```
```text
fail("not valid json at line 1, column 7: the text ended too early")
```

## JSON likhna: `json.write`

Apni cheezein (struct, list, map) ko JSON text mein badlo.

```niv
import { json }

struct Person {
    name
    langs: List of String
    score: Option of Float
}

let p = Person("Neha", ["hindi", "english"], some(9.5))
print(json.write(p))
print(json.write([1, 2, 3]))
print(json.write({"a": 1, "b": 2}))
```
```text
{"name":"Neha","langs":["hindi","english"],"score":9.5}
[1,2,3]
{"a":1,"b":2}
```

## Hash aur base64 (chhote bhai)

```niv
import { hash, base64 }

print(hash.sha256("abc"))
print(hash.md5("abc"))

let code = base64.encode("Hello, Niv!")
print(code)
print(base64.decode(code))
```
```text
ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
900150983cd24fb0d6963f7d28e17f72
SGVsbG8sIE5pdiE=
ok("Hello, Niv!")
```

- **hash**: text ka ek "fingerprint" (ungli ka nishaan). Same text ka hamesha same code, text badla to code poora badal jata hai. Isse pata chalta hai file/text badli ya nahi.
- **base64**: text ko aise akshron mein badalna jo kahin bhi safe bheje ja sakein, aur wapas badal sakein. `decode` ek `Result` deta hai.

## Dhyan do

- JSON text mein braces `\{ \}` aur quote `\"` likhna mat bhoolna.
- `get_text`, `get_int`... sab `Option` dete hain: `.otherwise(..)` ya `match` se kholo.
- `json.parse` `Result` deta hai: `match ... { ok j { } fail why { } }`.
- `hash` koi tala-chaabi (encryption) nahi hai, sirf fingerprint hai. `base64` bhi chhupata nahi, sirf roop badalta hai.

## Abhyas

1. `{"x": 5, "y": 7}` ko parse karo aur `x + y` print karo (`get_int(..).otherwise(0)` use karo).
2. `{"naam": "Neha"}` mein `"umar"` dhoondo aur na milne par `-1` print karo (`.otherwise(-1)`).
3. Ek Map `{"a": 1, "b": 2, "c": 3}` ko `json.write` se text banao aur print karo.
4. `"Niv"` ka base64 banao, phir wapas decode karke print karo.

### Jawab

**1.**

```niv
import { json }

match json.parse("\{\"x\": 5, \"y\": 7\}") {
    ok j {
        print(j.get_int("x").otherwise(0) + j.get_int("y").otherwise(0))
    }
    fail why {
        print(why)
    }
}
```
```text
12
```

**2.**

```niv
import { json }

match json.parse("\{\"naam\": \"Neha\"\}") {
    ok j {
        print(j.get_int("umar").otherwise(-1))
    }
    fail why {
        print(why)
    }
}
```
```text
-1
```

**3.**

```niv
import { json }
print(json.write({"a": 1, "b": 2, "c": 3}))
```
```text
{"a":1,"b":2,"c":3}
```

**4.**

```niv
import { base64 }

let code = base64.encode("Niv")
print(code)
print(base64.decode(code))
```
```text
Tml2
ok("Niv")
```

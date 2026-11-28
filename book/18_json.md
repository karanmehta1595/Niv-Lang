# Chapter 18 - JSON, hash and base64

**JSON** is a kind of text that computers use to send things to each other. It looks like this:

`{"naam": "Karan", "umar": 30}`

It has pairs of name and value. Websites, apps and files all use JSON. Niv has its own way to read and write JSON.

At the start: `import { json }`.

## One important thing: escaping braces

In Niv text, `{ }` means "put the value of a variable here" (chapter 4: `"{x}"`). So the braces of JSON text itself are written as `\{` and `\}`. And a quote inside the text as `\"`.

## Reading JSON: `json.parse`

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

- `json.parse(text)` gives a `Result`: `ok(JSON)` or `fail(reason)`.
- `j.get_text("naam")`, `j.get_int("umar")`, `j.get_float(..)`, `j.get_bool(..)`: give a name, and you get an `Option` (`some(..)`, or `none` if that thing is not there).
- For a thing inside, **join the names with a dot (.)**: `"ghar.sheher"`. For an item of a list use the number: `"bhasha.1"` (counting starts at 0, so `1` is the second item).

## Smaller and bigger things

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

`j.keys()` gives all the names (in the order they were written). `j.get("a")` gives the whole thing.

## Going through a list: `dig`, `items`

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

- `j.dig("bhasha")` is also an `Option`: `some` if the thing is found, `none` if not.
- `.otherwise(json.null())`: if it is not found, take an empty JSON (then nothing runs in the loop).
- `.items()` gives all the items of a list. `item.as_text()` makes each item into text (an `Option`, so `.otherwise("?")`).

## The nice form: `pretty`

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

## Wrong JSON

```niv
import { json }
print(json.parse("[1, 2,"))
```
```text
fail("not valid json at line 1, column 7: the text ended too early")
```

## Writing JSON: `json.write`

Turn your own things (struct, list, map) into JSON text.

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

## Hash and base64 (the little brothers)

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

- **hash**: a "fingerprint" of a text. The same text always gives the same code, and if the text changes the code changes completely. With this you can tell whether a file/text has changed.
- **base64**: changing text into characters that can be sent safely anywhere, and can be changed back. `decode` gives a `Result`.

## Note

- In JSON text do not forget to write braces as `\{ \}` and quotes as `\"`.
- `get_text`, `get_int`... all give an `Option`: open them with `.otherwise(..)` or `match`.
- `json.parse` gives a `Result`: `match ... { ok j { } fail why { } }`.
- `hash` is not a lock-and-key (encryption), it is only a fingerprint. `base64` does not hide anything either, it only changes the form.

## Exercises

1. Parse `{"x": 5, "y": 7}` and print `x + y` (use `get_int(..).otherwise(0)`).
2. In `{"naam": "Neha"}` look for `"umar"` and print `-1` if it is not found (`.otherwise(-1)`).
3. Turn a Map `{"a": 1, "b": 2, "c": 3}` into text with `json.write` and print it.
4. Make the base64 of `"Niv"`, then decode it back and print it.

### Answers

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

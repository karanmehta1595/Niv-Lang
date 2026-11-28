# Chapter 1 - Hello! `print` and notes

## `print` - write on the screen

```niv
print("Namaste Duniya")
print("Meri umar", 12)
print(2 + 3)
```
```text
Namaste Duniya
Meri umar 12
5
```

- Text (words) goes inside double quotes `" "`.
- Numbers go without quotes.
- Inside `print` you can write many things separated by commas `,`; a space is put between them.
- `print(2 + 3)` adds first, then writes 5.

## Without a new line: `print!`

`print` moves to a new line every time. If you do not want a new line, write `print!` (it has a `!`).

```niv
print!("Ek ")
print!("do ")
print!("teen")
print("")
print("khatam")
```
```text
Ek do teen
khatam
```

`print("")` writes an empty line, so the next `print` starts on a new line.

## Notes (comments) - things you write for yourself

The computer skips the rest of a line after `#`. With this you can leave reminders in your code.

```niv
# Ye ek note hai, computer isse nahi padhta
print("Note ke upar wali line nahi chalti")   # ye bhi note hai
// Do slash bhi chalte hain
print("Bas!")
```
```text
Note ke upar wali line nahi chalti
Bas!
```

## Note

- Text always goes inside quotes: `"Namaste"`. Do not forget to close the quote.
- Write `print` in small letters, not `Print`.
- Hindi works in text too: `print("नमस्ते")`.

```niv
print("नमस्ते Niv")
```
```text
नमस्ते Niv
```

## Exercises

1. Write your name with `print`.
2. Write your name and your city on two separate lines.
3. With `print!`, write "A", "B", "C" on one line (and then one empty `print("")`).
4. What will `print(4 * 5)` write? Think first, then run it.

### Answers

**1.**

```niv
print("Karan")
```
```text
Karan
```

**2.**

```niv
print("Karan")
print("Indore")
```
```text
Karan
Indore
```

**3.**

```niv
print!("A")
print!("B")
print!("C")
print("")
```
```text
ABC
```

**4.**

```niv
print(4 * 5)
```
```text
20
```

`*` means times (multiply).

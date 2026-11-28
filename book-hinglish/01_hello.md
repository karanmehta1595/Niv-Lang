# Chapter 1 - Hello! `print` aur notes

## `print` - screen par likho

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

- Text (shabd) ko double quotes `" "` ke andar likhte hain.
- Number ko quotes ke bina.
- `print` ke andar kai cheezein comma `,` se alag karke likh sakte ho; beech mein space aa jata hai.
- `print(2 + 3)` pehle jod karta hai, phir 5 likhta hai.

## Bina nayi line ke: `print!`

`print` har baar nayi line par jata hai. Agar nayi line nahi chahiye to `print!` likho (usme `!` hai).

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

`print("")` khaali line likhta hai, isse agla `print` nayi line se shuru hota hai.

## Notes (comments) - apne liye likhi baatein

Computer `#` ke baad ki line ko chhod deta hai. Isse tum apne code mein yaad dilane wali baatein likh sakte ho.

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

## Dhyan do

- Text hamesha quotes ke andar: `"Namaste"`. Quote band karna mat bhoolna.
- `print` chhota (lowercase) likhte hain, `Print` nahi.
- Hindi bhi chalti hai text mein: `print("नमस्ते")`.

```niv
print("नमस्ते Niv")
```
```text
नमस्ते Niv
```

## Abhyas

1. Apna naam `print` se likho.
2. Do alag lines mein apna naam aur apna sheher likho.
3. `print!` se "A", "B", "C" ek hi line mein likho (aur phir ek khaali `print("")`).
4. `print(4 * 5)` kya likhega? Pehle socho, phir chalao.

### Jawab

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

`*` ka matlab guna (multiply) hai.

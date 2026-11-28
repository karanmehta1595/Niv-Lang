# Chapter 0 - Shuru karne se pehle

Namaste! Ye kitaab tumhe **Niv** sikhayegi. Niv ek programming language hai: tum computer ko seedhi-saadi bhasha mein bata sakte ho ki kya karna hai.

Kuch nahi aata? Koi baat nahi. Bas ek cheez chahiye: **practice**. Har chapter mein chhote example hain. Unhe khud likho, chalao, phir thoda badal ke dekho. Ye kitaab padhne se zyada *karne* ki hai.

## Kitaab kaise chalti hai

Har chapter mein:

1. Chhota example (code) aur uska **output** (computer ne kya likha).
2. "Dhyan do" - ek-do zaroori baatein.
3. **Abhyas** (practice) - 3-4 sawal. Pehle khud karo, phir "Jawab" dekho.

Is kitaab ka har example asli Niv compiler (`nivc`) se chalaya gaya hai. Jo yahan likha hai, wahi output aata hai.

## Program kaise chalate hain

Ek file banao, jiska naam `.niv` par khatam ho, jaise `hello.niv`. Usme code likho. Phir terminal mein:

```sh
niv run hello.niv
```

`niv run` ka matlab: "file ko chalao". Niv file padhta hai, check karta hai, aur chala deta hai.

Chhota-sa pehla program:

```niv
print("Namaste Niv!")
```
```text
Namaste Niv!
```

Bas! Ek line ka program. `print` ka matlab hai "screen par likho".

## Galti ho jaye to?

Darna mat. Galti har programmer karta hai. Niv bata deta hai ki galti kaunsi line mein hai aur kya ho sakta hai. Chapter 13 mein hum galtiyan jaan-boojh ke karenge, taaki unse dosti ho jaye.

## Ek zaroori baat: `{ }`

Niv mein "bunch of lines" ko `{ }` (curly brackets) ke andar likhte hain. Spaces (indent) se Niv ko farak nahi padta, par hum sundar dikhne ke liye har andar wali line ko thoda andar likhte hain. Aage dekhoge.

Chalo, chapter 1 se shuru karte hain.

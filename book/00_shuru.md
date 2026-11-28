# Chapter 0 - Before you start

Hello! This book will teach you **Niv**. Niv is a programming language: you tell the computer, in simple words, what to do.

Know nothing yet? No problem. You only need one thing: **practice**. Every chapter has small examples. Type them yourself, run them, then change them a little. This book is more for *doing* than for reading.

## How the book works

Every chapter has:

1. A small example (code) and its **output** (what the computer wrote).
2. "Note" - one or two important points.
3. **Exercises** - 3-4 questions. Try them yourself first, then look at the "Answer".

Every example in this book was run with the real Niv compiler (`nivc`). What is written here is the output you will get.

## How to run a program

Make a file whose name ends in `.niv`, for example `hello.niv`. Write your code in it. Then in the terminal:

```sh
niv run hello.niv
```

`niv run` means "run the file". Niv reads the file, checks it, and runs it.

A tiny first program:

```niv
print("Namaste Niv!")
```
```text
Namaste Niv!
```

That's all! A one-line program. `print` means "write on the screen".

## What if I make a mistake?

Don't be afraid. Every programmer makes mistakes. Niv tells you which line has the mistake and what it might be. In chapter 13 we will make mistakes on purpose, so that you become friends with them.

## One important thing: `{ }`

In Niv, a "bunch of lines" is written inside `{ }` (curly brackets). Spaces (indentation) do not matter to Niv, but to look neat we write every line inside a bunch a little further in. You will see this later.

Let's start with chapter 1.

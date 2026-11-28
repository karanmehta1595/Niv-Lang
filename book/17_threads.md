# Chapter 17 - Threads: many jobs at the same time

Can one cook chop the vegetables and put the dal on at the same time? No, but if there are **two cooks**, one chops the vegetables and the other makes the dal, and the work takes half the time.

In a computer this is done with a **thread** (or a "job"). You start a function in a separate job, and the rest of the program keeps moving on.

At the start write: `import { threads }`. (Some examples below also need `time`.)

## `spawn`: run a function in a separate job

```niv
import { threads, time }

fn slow_square(n: Int) -> Int {
    time.sleep(0.2)
    return n * n
}

let a = threads.spawn(slow_square, 6)
let b = threads.spawn(slow_square, 7)
print("dono job chal rahe hain...")
print(a.wait(), b.wait())
```
```text
dono job chal rahe hain...
ok(36) ok(49)
```

- `threads.spawn(function, inputs...)`: give the **name** of the function (without `()`), then its inputs. You get back a **Task** (like giving someone a job and getting a slip).
- `a.wait()`: "wait until this job is finished." The answer comes in `ok(..)`, because a job can crash too.
- Both jobs ran at the same time, so the total time was about 0.2 seconds, not 0.4.

## When a job crashes

If a mistake happens inside a job (like dividing by zero), the whole program does not crash. `wait()` gives a `fail(..)`.

```niv
import { threads }

fn bhaag(n: Int) -> Int {
    return 10 / n
}

let t = threads.spawn(bhaag, 0)
print(t.wait())
let u = threads.spawn(bhaag, 5)
print(u.wait())
```
```text
fail("the task crashed: a whole number was divided by zero - check the number before dividing")
ok(2)
```

## `parallel`: on every item of a list, at the same time

```niv
import { threads }

fn shout(s: String) -> String {
    s + "!"
}

print(threads.parallel(["a", "b", "c"], shout))
```
```text
["a!", "b!", "c!"]
```

`threads.parallel(list, function)`: runs the function on every item of the list, all at the same time, and gives a new list of the answers (in the same order).

How many CPUs there are: `threads.cpus()` (gives a number).

```niv
import { threads }
print(threads.cpus() > 0)
```
```text
true
```

## `Shared`: one value that all jobs can use

If many jobs raise the same counter, things can go wrong (like two people writing on the same page at the same time). `Shared` is for this: it is a safe box.

```niv
import { threads }

fn bump(h: Shared of Int) -> Int {
    for i in 0..10 {
        h.add(1)
    }
    return 0
}

let hits = threads.shared(0)
let jobs = [threads.spawn(bump, hits), threads.spawn(bump, hits), threads.spawn(bump, hits)]
for j in jobs {
    j.wait()
}
print(hits.get())
```
```text
30
```

Three jobs did `add(1)` 10 times each, so 30. You read the value with `hits.get()`.

## `Chan`: a post office between jobs

A `Chan` is a letterbox. One job does `send`, another does `receive`.

```niv
import { threads }

fn adder(box: Chan of Int, total: Shared of Int) {
    forever {
        match box.receive() {
            some n { total.add(n) }
            none { break }
        }
    }
}

let box: Chan of Int = threads.channel()
let total = threads.shared(0)
let workers = [threads.spawn(adder, box, total), threads.spawn(adder, box, total)]
for i in 1..=100 {
    box.send(i)
}
box.close()
for w in workers {
    w.wait()
}
print(total.get())
```
```text
5050
```

- With `threads.channel()` you must write the kind: `let box: Chan of Int = ...`.
- Two `adder` jobs take numbers out of the letterbox and add them to `total`.
- `box.receive()` waits for the next number. After `box.close()`, when the box is empty you get `none`, and the job does `break` and stops.
- The sum of 1 to 100 is 5050.

## `detach`: this is not a thread!

Do not be fooled by the name. `detach` does not run a thread. It is a word for **packages**: it says "keep this file apart from the package" (remember chapter 12). You write it only in `src/main.niv`.

```package
--- pack.kind
name = "demo"
version = "1.0.0"
year = "2026"
--- src/main.niv
detach { notes }
print(double(4))
--- src/helper.niv
fn double(x: Int) -> Int {
    x * 2
}
--- src/notes.niv
yahan kuch bhi likha ho, galti bhi, koi dikkat nahi
```
```text
8
```

`notes.niv` stays lying in `src` (like your own notes), but because of `detach` Niv does not run it at all, so its mistakes do not show up either.

## Note

- In `threads.spawn` write the name of the function, without `()`: `spawn(slow_square, 6)`.
- `wait()` always gives a `Result` (`ok(..)` or `fail(..)`).
- With `Shared` and `Chan` you must write the kind when you put them in a function's input: `h: Shared of Int`, `box: Chan of Int`.
- Right now the part that cleans up memory (GC) is not fully fixed in big threaded programs. It is fine for small jobs, but test carefully in big programs.
- `detach` is only for packages (it has nothing to do with threads).

## Exercises

1. Write a function `cube(n: Int)` that gives `n * n * n`. Run it on `3` with `threads.spawn` and print `wait()`.
2. With `threads.parallel` double every number of `[1, 2, 3, 4]` (`fn double(n: Int) -> Int`).
3. Make a `Shared of Int`. Let 4 jobs each do `add(1)` 5 times. Print the total at the end (say by thinking what it should be).
4. True or false: "`detach { notes }` starts a new thread." Why?

### Answers

**1.**

```niv
import { threads }

fn cube(n: Int) -> Int {
    return n * n * n
}

let t = threads.spawn(cube, 3)
print(t.wait())
```
```text
ok(27)
```

**2.**

```niv
import { threads }

fn double(n: Int) -> Int {
    return n * 2
}

print(threads.parallel([1, 2, 3, 4], double))
```
```text
[2, 4, 6, 8]
```

**3.** 4 jobs x 5 = 20.

```niv
import { threads }

fn bump(h: Shared of Int) -> Int {
    for i in 0..5 {
        h.add(1)
    }
    return 0
}

let hits = threads.shared(0)
let jobs = [threads.spawn(bump, hits), threads.spawn(bump, hits), threads.spawn(bump, hits), threads.spawn(bump, hits)]
for j in jobs {
    j.wait()
}
print(hits.get())
```
```text
20
```

**4.** False. `detach` is a word for packages: it keeps the file outside the package, and does not start any thread. For threads there is `threads.spawn`.

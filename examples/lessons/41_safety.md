# Lesson 41: the safety rules of Niv

Run each tiny program and read the message. All of these are stopped BEFORE the program runs.

```
# 1. A copy is a copy
a = [1, 2, 3]
b = a
b.add(4)
print(a)        # [1, 2, 3]  (a did not change)
```

```
# 2. & twice
fn f(&x: Int, &y: Int) { x = x + y }
v = 1
f(&v, &v)       # error: f() gets 'v' with & twice
```

```
# 3. a Many cannot go to another thread
import { threads }
fn work(m: Many of Int) -> Int { return m.get() }
m = new_many(1)
t = threads.spawn(work, m)   # error: a Many belongs to one thread only
# fix: threads.spawn(work2, m.get())  or use threads.shared(0)
```

```
# 4. a name stays in its block
for i in 0..3 { y = i }
print(y)        # error: 'y' is not defined
```

```
# 5. every way out gives a value
fn f(n: Int) -> Int {
    if n > 1 {
        return 5
    }
}
# error: 'f' says it gives back Int, but some way through it ends without giving a value
# fix: add  return 0  at the end, or write  else { return 0 }
```

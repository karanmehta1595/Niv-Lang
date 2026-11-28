# Chapter 14 - Chhota project: kaksha ka report

Ab tak ke sab tukde jodte hain. Ek chhota package banate hain jo:

- kuch students ke marks rakhta hai (`struct`, list),
- har student ka grade batata hai (`match`),
- average aur topper nikalta hai (loop, function),
- report ek file mein likhta hai aur wapas padhkar dikhata hai (files, Result).

## Naksha

```
kaksha/
    pack.kind
    src/
        main.niv      <- sab ko jodta hai
        student.niv   <- Student struct aur grade
        report.niv    <- hisaab ke functions
```

## Poora code

```package
--- pack.kind
name = "kaksha"
version = "1.0.0"
year = "2026"
--- src/student.niv
struct Student {
    naam: String
    marks: Int

    fn grade() -> String {
        match marks {
            90..100 { "A" }
            75..89 { "B" }
            50..74 { "C" }
            err { "D" }
        }
    }

    fn line() -> String {
        "{naam}: {marks} ({self.grade()})"
    }
}
--- src/report.niv
fn average_marks(list: List of Student) -> Float {
    let total = 0
    for s in list {
        total += s.marks
    }
    float(total) / float(len(list))
}

fn topper(list: List of Student) -> Student {
    let best = list[0]
    for s in list {
        if s.marks > best.marks {
            best = s
        }
    }
    best
}

fn pass_count(list: List of Student) -> Int {
    list.filter(s => s.marks >= 33).len()
}
--- src/main.niv
import { files }

let class: List of Student = []
class.add(Student("Asha", 92))
class.add(Student("Ravi", 68))
class.add(Student("Meena", 81))
class.add(Student("Karan", 30))

print("--- Kaksha ka report ---")
let report = ""
for s in class {
    print(s.line())
    report += s.line() + "\n"
}

let best = topper(class)
print("Topper:", best.naam)
print("Average: {average_marks(class):.1}")
print("Pass:", pass_count(class), "/", len(class))

let _w = files.write("report.txt", report)
let back = files.read("report.txt").otherwise("")
print("File mein", len(back.split("\n")) - 1, "lines likhi gayi")
let _d = files.delete("report.txt")
```
```text
--- Kaksha ka report ---
Asha: 92 (A)
Ravi: 68 (C)
Meena: 81 (B)
Karan: 30 (D)
Topper: Asha
Average: 67.8
Pass: 3 / 4
File mein 4 lines likhi gayi
```

## Isme kya-kya use hua

- **struct** `Student`, uske andar `grade()` (jisme `match` aur range) aur `line()`.
- **Package**: teen files; `main.niv` mein sab function bina import ke mile.
- **List**: `class.add(...)`, `for s in class`.
- **Loop**: total jodna, sabse bada dhoondhna.
- **Closure**: `list.filter(s => s.marks >= 33)`.
- **Files**: report likhi, wapas padhi, mita di (`Result` ko `.otherwise` se khola).
- **Text sajana**: `{average_marks(class):.1}` (ek digit point ke baad).

## Aage kya?

Is project ko khud badlo. Yehi asli seekhna hai:

1. Naya student jodo, ya marks badlo. Output kaise badla?
2. `ask` aur `ask_int` se students ko keyboard se poochkar jodo (chapter 11).
3. Sabse kam marks wale (`lowest`) ka function banao.
4. Grade ke hisaab se kitne A, B, C, D hain, ek `Map` mein ginti rakho.

## Abhyas

1. `topper` jaisa `lowest` function banao jo sabse kam marks wala student de. Chalakar dekho.
2. Ek `fn grade_count(list: List of Student, g: String) -> Int` banao jo batae kitne students ko grade `g` mila.
3. Report mein sabse upar `"=== Report ==="` line bhi file mein likho.

### Jawab

**1 aur 2.**

```package
--- pack.kind
name = "kaksha2"
version = "1.0.0"
year = "2026"
--- src/student.niv
struct Student {
    naam: String
    marks: Int

    fn grade() -> String {
        match marks {
            90..100 { "A" }
            75..89 { "B" }
            50..74 { "C" }
            err { "D" }
        }
    }
}
--- src/report.niv
fn lowest(list: List of Student) -> Student {
    let low = list[0]
    for s in list {
        if s.marks < low.marks {
            low = s
        }
    }
    low
}

fn grade_count(list: List of Student, g: String) -> Int {
    let n = 0
    for s in list {
        if s.grade() == g {
            n += 1
        }
    }
    n
}
--- src/main.niv
let class: List of Student = []
class.add(Student("Asha", 92))
class.add(Student("Ravi", 68))
class.add(Student("Meena", 81))
class.add(Student("Karan", 30))
print("Sabse kam:", lowest(class).naam)
print("A:", grade_count(class, "A"), "B:", grade_count(class, "B"), "D:", grade_count(class, "D"))
```
```text
Sabse kam: Karan
A: 1 B: 1 D: 1
```

**3.**

```niv
import { files }

let report = "=== Report ===\n"
report += "Asha: 92\n"
let _w = files.write("report.txt", report)
print(files.read("report.txt").otherwise(""))
let _d = files.delete("report.txt")
```
```text
=== Report ===
Asha: 92
```

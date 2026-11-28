# Chapter 14 - A small project: the class report

Let's join all the pieces so far. We will make a small package that:

- keeps the marks of some students (`struct`, list),
- tells each student's grade (`match`),
- finds the average and the topper (loop, function),
- writes the report to a file and reads it back to show it (files, Result).

## The map

```
kaksha/
    pack.kind
    src/
        main.niv      <- joins everything
        student.niv   <- the Student struct and grade
        report.niv    <- the calculation functions
```

## The whole code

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

## What was used here

- **struct** `Student`, with `grade()` inside it (which uses `match` and ranges) and `line()`.
- **Package**: three files; in `main.niv` all the functions were found without an import.
- **List**: `class.add(...)`, `for s in class`.
- **Loop**: adding up a total, finding the biggest.
- **Closure**: `list.filter(s => s.marks >= 33)`.
- **Files**: wrote the report, read it back, deleted it (the `Result` was opened with `.otherwise`).
- **Making text look nice**: `{average_marks(class):.1}` (one digit after the point).

## What next?

Change this project yourself. This is the real learning:

1. Add a new student, or change the marks. How did the output change?
2. With `ask` and `ask_int`, ask for the students from the keyboard and add them (chapter 11).
3. Make a function for the one with the least marks (`lowest`).
4. Keep a count of how many A, B, C, D there are by grade, in a `Map`.

## Exercises

1. Make a `lowest` function like `topper` that gives the student with the least marks. Run it and see.
2. Make a `fn grade_count(list: List of Student, g: String) -> Int` which tells how many students got grade `g`.
3. Also write the line `"=== Report ==="` at the very top of the report in the file.

### Answers

**1 and 2.**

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

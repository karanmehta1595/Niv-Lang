# Lesson 36 - help pages and the playground

    niv doc hello.niv > HELP.md    # a help page from the # notes above your functions
    niv repl                       # type a line, see the answer

Write a note above a function:

    # Adds two numbers and gives the sum back.
    fn add(a: Int, b: Int) -> Int { return a + b }

In `niv repl`:

    niv> x = 5
    niv> x * 2
    10
    niv> quit

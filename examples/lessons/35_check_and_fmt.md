# Lesson 35 - two small tools

    niv check hello.niv     # looks for mistakes, builds nothing, very fast
    niv fmt hello.niv       # tidies the layout (indent, empty lines); meaning never changes

Try it: make a file with messy indents, run `niv fmt` on it, then `niv run` it. It prints the same.
The old file is saved as `hello.niv.old`.

# Niv-Lang

A simple programming language for real apps. Short to write, clear errors, built-in native UI.
Its compiler (`nivc`) is written in Niv-Lang itself and uses LLVM.

> **Status: early.** macOS only for now. Windows and Linux are coming.
> Some code samples in the guide are taken from tests and the spec but have not each been run on their own yet.

## A first look

```
fn double(x) -> x * 2
let name = "Karan"
print("Hello {name}", double(21))
```

Run it with `niv run`.

## Install (macOS)

You need Xcode command line tools (`xcode-select --install`), which give you `clang`.

```
git clone https://github.com/karanmehta1595/Niv-Lang ~/niv
bash ~/niv/selfhost/pkg/install.sh
bash ~/niv/selfhost/pkg/tools/build_os.sh
```

Then add this line to your shell profile (`~/.zshrc`) and open a new Terminal:

```
export PATH="$HOME/.niv:$PATH"
```

The first step makes the compiler (a few minutes). The last step builds the window / UI layer.

## Learn

- [NIV_GUIDE.md](NIV_GUIDE.md): the guide (simple Hinglish).
- [docs/](docs/): the website, with the guide as a PDF and plain-text files for AI assistants (`llms.txt`, `llms-full.txt`).
- [examples/](examples/): small programs.

## Layout

- `selfhost/pkg/src`: the compiler, written in Niv-Lang
- `selfhost/pkg/libs`: libraries written in Niv-Lang (the UI package)
- `selfhost/pkg/runtime_os`: the native window layer (C and Objective-C)
- `selfhost/pkg/seed`: the first compiler (LLVM IR) that starts the build
- `selfhost/pkg/tests`: tests

## License

No license has been chosen yet. Until one is added, all rights are reserved.

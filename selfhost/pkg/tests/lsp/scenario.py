# The scenario of the `nivc lsp` test: a real client talks with the server through pipes.
# usage: python3 scenario.py PATH-TO-NIVC     (run.sh does it and compares with expected.txt)
import subprocess, json, sys, os, urllib.parse
BIN = sys.argv[1]
HERE = os.path.dirname(os.path.abspath(__file__))
env = dict(os.environ, NO_COLOR="1")
p = subprocess.Popen([BIN, "lsp"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, env=env)

def send(obj):
    b = json.dumps(obj).encode()
    p.stdin.write(b"Content-Length: %d\r\n\r\n" % len(b) + b)
    p.stdin.flush()

def recv():
    n = None
    while True:
        l = p.stdout.readline()
        if not l:
            return None
        l = l.strip()
        if not l:
            break
        if l.lower().startswith(b"content-length:"):
            n = int(l.split(b":")[1])
    return json.loads(p.stdout.read(n))

def req(i, m, params):
    send({"jsonrpc": "2.0", "id": i, "method": m, "params": params})
    return recv()

def note(m, params):
    send({"jsonrpc": "2.0", "method": m, "params": params})

def uri(path):
    return "file://" + urllib.parse.quote(path)

def show(tag, obj):
    s = json.dumps(obj, ensure_ascii=False, sort_keys=True)
    s = s.replace(urllib.parse.quote(HERE), "<T>").replace(HERE, "<T>")
    print(tag, s)

def opened(path, text=None):
    note("textDocument/didOpen", {"textDocument": {"uri": uri(path), "languageId": "niv", "version": 1, "text": open(path).read() if text is None else text}})
    return recv()["params"]["diagnostics"]

def changed(path, text, v=2):
    note("textDocument/didChange", {"textDocument": {"uri": uri(path), "version": v}, "contentChanges": [{"text": text}]})
    return recv()["params"]["diagnostics"]

def at(path, line, ch):
    return {"textDocument": {"uri": uri(path)}, "position": {"line": line, "character": ch}}

r = req(1, "initialize", {"processId": None, "rootUri": None, "capabilities": {}})
show("initialize", r["result"])
note("initialized", {})

single = HERE + "/bad_single.niv"
show("single file, a mistake", opened(single))
show("fixed in the editor, not saved", changed(single, "let x = 5\nprint(x)\n"))
show("a warning, a Hindi text", changed(single, 'let x = 5\nlet z = 7\nprint("हिन्दी", x)\n', 3))
show("syntax mistake", changed(single, "if x == {\nprint(1)\n", 4))
show("empty file", changed(single, "", 5))
show("unknown name", changed(single, "print(undefined_name)\n", 6))

# names with spaces (let karan mehta = 26.0) are ONE name for completion, hover, definition and rename; the longest declared name wins
spaced = 'let karan mehta = 26.0\nlet karan = 1\nlet anshu mehta, tara = 12.0, 14.0\nprint(karan mehta + karan + tara)\n'
show("spaced names, no mistake", changed(single, spaced, 7))
show("spaced name: hover on the first word", req(20, "textDocument/hover", at(single, 3, 8))["result"])
show("spaced name: hover on the last word", req(21, "textDocument/hover", at(single, 3, 14))["result"])
show("spaced name: hover on the short name", req(22, "textDocument/hover", at(single, 3, 22))["result"])
show("spaced name: definition", req(23, "textDocument/definition", at(single, 3, 14))["result"])
show("spaced name: definition of a name in a list", req(24, "textDocument/definition", at(single, 3, 29))["result"])
show("spaced name: rename", req(25, "textDocument/rename", {**at(single, 3, 14), "newName": "karan sharma"})["result"])
show("spaced name: rename the short name", req(26, "textDocument/rename", {**at(single, 3, 22), "newName": "kk"})["result"])
r = req(27, "textDocument/completion", at(single, 3, 8))["result"]
show("spaced name: completion", [i for i in r if i["label"].startswith("karan") or i["label"].startswith("anshu")])

scratch = HERE + "/solo/src/scratch.niv"
show("a package of its own", opened(scratch))
# ---- S16: parameter hint (signatureHelp), () after a fn, kind + type, no filler for a new name, spaced names in the suggestion
def caret(t):
    # the text with a | where the caret is  ->  (text without the |, line, character)
    i = t.index("|")
    before = t[:i]
    line = before.count("\n")
    ch = len(before) - (before.rfind("\n") + 1)
    return t[:i] + t[i + 1:], line, ch

def sig_at(t, n):
    clean, l, c = caret(t)
    changed(scratch, clean, 100 + n)
    return req(200 + n, "textDocument/signatureHelp", at(scratch, l, c))["result"]

def comp_at(t, n):
    clean, l, c = caret(t)
    changed(scratch, clean, 100 + n)
    return req(300 + n, "textDocument/completion", at(scratch, l, c))["result"]

def hover_at(t, n):
    clean, l, c = caret(t)
    changed(scratch, clean, 100 + n)
    return req(400 + n, "textDocument/hover", at(scratch, l, c))["result"]

DECLS = ("# adds three numbers\nfn add_three(a: Int, b: Float, c: String) -> Float {\n    return 1.0\n}\n"
         "fn plain() {\n    print(1)\n}\nstruct Point {\n    x: Int\n    y: Int\n}\nenum Color {\n    Red\n}\n")
show("hint: first input", sig_at(DECLS + "let r = add_three(|", 1))
show("hint: second input", sig_at(DECLS + "let r = add_three(1, |", 2))
show("hint: a comma inside a text is not counted", sig_at(DECLS + 'let r = add_three(1, 2.0, "a, b"|', 3)["activeParameter"])
show("hint: commas inside [ ] and ( ) are not counted", sig_at(DECLS + "let r = add_three(1, [2, 3], (4, 5), |", 4)["activeParameter"])
show("hint: a call inside a call", sig_at(DECLS + "let r = add_three(1, add_three(|", 5)["activeParameter"])
show("hint: back in the outer call", sig_at(DECLS + "let r = add_three(1, add_three(1, 2.0, \"x\"), |", 6)["activeParameter"])
show("hint: struct", sig_at(DECLS + "let p = Point(1, |", 7))
show("hint: fn without inputs", sig_at(DECLS + "let p = plain(|", 8))
show("hint: more inputs than the fn has", sig_at(DECLS + "let r = add_three(1, 2.0, \"a\", |", 9)["activeParameter"])
show("hint: not a call", sig_at(DECLS + "let p = (1, |", 10))
show("hint: a name that is not in the files", sig_at(DECLS + "print(|", 11))
show("hint: inputs on many lines", sig_at("fn big(\n    one: Int,\n    two: List of Int,\n) -> Int {\n    return 1\n}\nlet r = big(1, |", 12))
show("hint: a # note is skipped", sig_at(DECLS + "let r = add_three(1,  # a, b, c\n    |", 13)["activeParameter"])

labs = lambda r: sorted(i["label"] for i in r)
pick = lambda r, *names: [i for i in r if i["label"] in names]
show("completion: a fn gets () and the caret between", pick(comp_at(DECLS + "let r = add|", 20), "add_three", "plain", "Point", "Color"))
show("completion: no filler after let", comp_at(DECLS + "let |", 21))
show("completion: no filler after let, a second name", comp_at(DECLS + "let karan, |", 22))
show("completion: no filler after fn", comp_at(DECLS + "fn |", 23))
show("completion: no filler after struct", comp_at(DECLS + "struct |", 24))
show("completion: no filler for an input name", comp_at(DECLS + "fn nothing(a: Int, |", 25))
show("completion: a type after the : of an input", labs(comp_at(DECLS + "fn nothing(a: Int, b: |", 26))[:4])
show("completion: no filler for a field name", comp_at(DECLS + "struct Cat {\n    |", 27))
show("completion: no filler after for", comp_at(DECLS + "for |", 28))
show("completion: after = the names are suggested again", pick(comp_at(DECLS + "let karan mehta = 1\nlet x = k|", 29), "karan mehta", "plain"))
show("completion: fields after a dot", comp_at(DECLS + "let pt = Point(1, 2)\nprint(pt.|", 30))
show("completion: a library after a dot is not a field", len(comp_at(DECLS + "files.|", 31)) > 50)
VARS = DECLS + 'let karan mehta = 26.0\nlet pt = Point(1, 2)\nlet nums = [1, 2]\nlet got = add_three(1, 2.0, "a")\nlet again = got\nlet word: Char = \'a\'\nlet unknown = something()\n'
show("completion: kind and type of the variables", pick(comp_at(VARS + "|", 32), "karan mehta", "pt", "nums", "got", "again", "word", "unknown"))
show("completion: half written name with spaces", pick(comp_at(VARS + "let x = karan me|", 33), "karan mehta"))
show("completion: kind and type of the fn, struct, enum", pick(comp_at(VARS + "|", 34), "add_three", "plain", "Point", "Color"))
show("hover: fn", hover_at(DECLS + "let r = add_th|ree(1, 2.0, \"a\")", 40))
show("hover: struct", hover_at(DECLS + "let p = Po|int(1, 2)", 41))
show("hover: enum", hover_at(DECLS + "let p = Col|or", 42))
show("hover: a field", hover_at(DECLS + "let pt = Point(1, 2)\nprint(pt.x|)", 43))
show("hover: a variable with its type", hover_at(VARS + "print(po|int)\nlet point = 1", 44))
show("hover: a variable made from another", hover_at(VARS + "print(aga|in)", 45))

main = HERE + "/proj/src/main.niv"
helper = HERE + "/proj/src/helper.niv"
show("package main", opened(main))
show("hover on a function", req(2, "textDocument/hover", at(main, 0, 14))["result"])
show("definition", req(3, "textDocument/definition", at(main, 0, 14))["result"])
show("rename", req(4, "textDocument/rename", {**at(main, 0, 14), "newName": "plus"})["result"])
show("rename to a bad name", req(5, "textDocument/rename", {**at(main, 0, 14), "newName": "1bad"}))
show("rename a Niv word", req(6, "textDocument/rename", {**at(main, 1, 1), "newName": "foo"}))
show("hover on a variable", req(7, "textDocument/hover", at(main, 2, 8))["result"])
show("hover on nothing", req(8, "textDocument/hover", at(main, 1, 5))["result"])
show("hover on a Niv word", req(9, "textDocument/hover", at(main, 1, 1))["result"])
opened(helper)
r = req(10, "textDocument/completion", at(helper, 0, 0))["result"]
labs = [i["label"] for i in r]
keys = [i["sortText"] for i in r]
show("completion", {"count": len(labs), "sorted": keys == sorted(keys), "some": [i for i in r if i["label"] in ("add_two", "Dog", "fn", "json")]})
show("unknown request", req(11, "workspace/whatever", {}))

other = HERE + "/two words/src/other.niv"
tw = HERE + "/two words/src/main.niv"
show("mistake in another file, path with a space", opened(tw))
show("mistake in this file", opened(other))

# ---- S17: fn / struct names with spaces:  fn karan mehta() {  (suggestion, hover, definition, rename, parameter hint)
def def_at(t, n):
    clean, l, c = caret(t)
    changed(scratch, clean, 100 + n)
    return req(500 + n, "textDocument/definition", at(scratch, l, c))["result"]

def ren_at(t, n, new):
    clean, l, c = caret(t)
    changed(scratch, clean, 100 + n)
    return req(600 + n, "textDocument/rename", {**at(scratch, l, c), "newName": new})["result"]

SP = ("fn karan mehta(a: Int) -> Int {\n    return a\n}\nfn calculate me () {\n    print(1)\n}\n"
      "struct my point {\n    x: Int\n}\nstruct Stack of T {\n    x: Int\n}\n")
show("spaced fn: the first letters offer the whole name, fn badge, name() inserted", pick(comp_at(SP + "let r = ka|", 50), "karan mehta", "calculate me", "my point", "Stack"))
show("spaced fn: half written name", pick(comp_at(SP + "let r = karan me|", 51), "karan mehta"))
show("spaced fn: a name with a space before the (", pick(comp_at(SP + "let r = calc|", 52), "calculate me"))
show("spaced fn: hover on the call", hover_at(SP + "let r = karan me|hta(1)", 53))
show("spaced fn: hover on the first word of the call", hover_at(SP + "let r = ka|ran mehta(1)", 54))
show("spaced fn: hover on the declaration", hover_at("fn karan meh|ta() {\n    print(1)\n}\n", 55))
show("spaced fn: definition from the call", def_at(SP + "let r = karan me|hta(1)", 56))
show("spaced fn: definition of a name with a space before the (", def_at(SP + "calculate m|e ()", 57))
show("spaced struct: definition", def_at(SP + "let q = my po|int(1)", 58))
show("spaced fn: rename (declaration and calls)", ren_at(SP + "let r = karan me|hta(1)\nlet s = karan mehta(2)", 59, "karan sharma"))
show("spaced fn: parameter hint", sig_at(SP + "let r = karan mehta(|", 60))
show("spaced fn: parameter hint after other words", sig_at(SP + "return karan mehta(1, |", 61))
show("spaced fn: parameter hint, a space before the (", sig_at(SP + "calculate me (|", 62))
show("spaced fn: struct of T keeps the plain name", hover_at(SP + "let s = Sta|ck(1)", 63))


# ---- S30: one letter -> every word that begins with it, a purpose line (detail) on each, the words of the right place first
def lab(r):
    return [i["label"] for i in r]

def row(r, *names):
    return [(i["label"], i["kind"], i["detail"], i["sortText"], i.get("insertText")) for i in r if i["label"] in names]

def ok_all(r):
    # every item has a purpose line, and the list is in the order of its sortText
    k = [i["sortText"] for i in r]
    return {"all have a detail": all(i.get("detail") for i in r), "in sortText order": k == sorted(k), "count": len(r)}

UI = 'nivui {\n    Panel(left).show {\n        '
show("S30 one letter: p (case does not matter, all begin with it)", lab(comp_at("p|", 70)))
show("S30 one letter: P", lab(comp_at("P|", 71)))
show("S30 one letter: l (Niv words, libraries, builtin fns and nivui words)", lab(comp_at("l|", 72)))
show("S30 nothing typed: every item has a detail and the order is the sortText", ok_all(comp_at("|", 73)))
show("S30 no word begins with it: empty list", lab(comp_at("pz|", 74)))
show("S30 a new name (after let) still gets nothing", lab(comp_at("let pa|", 75)))
show("S30 Panel( : the Panel words first", [(i["label"], i["sortText"][0]) for i in comp_at("Panel(|", 76)][:20])
show("S30 Panel( : every item has a detail", ok_all(comp_at("Panel(|", 77)))
show("S30 Panel(left, fi : a word with a space", row(comp_at("Panel(left, fi|", 78), "fixed size"))
show("S30 Panel(left, fixed size 10, pa : padding", row(comp_at("Panel(left, fixed size 10, pa|", 79), "padding", "Panel"))
show("S30 Panel( left : the side, not the place word", row(comp_at("Panel(le|", 80), "left"))
show("S30 Button( : size, with its line", row(comp_at("Button(si|", 81), "size"))
show("S30 Button( : stroke and stroke color", lab(comp_at("Button(str|", 82)))
show("S30 Button(  after a closed ( ) the place is still Button", [(i["label"], i["sortText"][0]) for i in comp_at("Button(size (120, 36), co|", 83)])
show("S30 text( inside Button : Text and the place words", [(i["label"], i["sortText"][0]) for i in comp_at('Button(size (1), text(Text("x"), l|', 84)][:3])
show("S30 hover( : pop", row(comp_at("Button(hover(p|", 85), "pop", "padding"))
show("S30 Text( : bold", row(comp_at('Text("a", b|', 86), "bold", "break"))
show("S30 TextBox( : its words", lab(comp_at("TextBox(&t, li|", 87)))
show("S30 Layout( : words of the Layout", lab(comp_at("Layout(le|", 88)))
show("S30 Rect( / Line( / Star(", [lab(comp_at("Rect(an|", 89)), lab(comp_at("Line(th|", 90)), lab(comp_at("Star(po|", 91))])
show("S30 window { : its words", lab(comp_at("window {\n    ti|", 92)))
show("S30 window { : remember", lab(comp_at("window {\n    rem|", 93)))
show("S30 window { : !mini", lab(comp_at("window {\n    !mini|", 94)))
show("S30 window { : size (the window line)", row(comp_at("window {\n    si|", 95), "size"))
show("S30 window { : every item has a detail", ok_all(comp_at("window {\n    |", 96)))
show("S30 show body : the widgets first, kind 22, written with ( and the caret between", row(comp_at(UI + "Bu|", 97), "Button", "break"))
show("S30 show body : every widget has a detail", ok_all(comp_at(UI + "|", 98)))
show("S30 inside an if of a show body : still the widgets", row(comp_at(UI + "if true {\n            Te|", 99), "Text", "TextBox", "test"))
show("S30 inside a fn call of a show body : not the widgets", row(comp_at(UI + "print(Te|", 100), "Text", "test")) 
show("S30 SGroup(..) { : the widgets", row(comp_at("SGroup(width 3) {\n    Bu|", 101), "Button"))
show("S30 a word of another place is last (rank 5)", row(comp_at("let x = 1\nsi|", 102), "size", "sqrt"))
show("S30 after the Panel( is closed the place is gone", row(comp_at("Panel(left)\nlet x = pad|", 103), "padding"))
show("S30 a variable comes after the words of the place", [(i["label"], i["sortText"][0]) for i in comp_at("let padx = 1\nPanel(left, pa|", 104)])
show("S30 inside a text and a # note the ( does not count", [row(comp_at('print("Panel(")\nlet x = si|', 105), "size"), row(comp_at("# Panel(\nlet x = si|", 106), "size")])
show("S30 a char ( is not a bracket", row(comp_at("let c = '('\nlet x = si|", 107), "size"))
show("S30 too many closing brackets do not break it", len(comp_at("))) } } (((|", 108)) > 0)
show("S30 b.cl : clicked (the Button in a variable)", row(comp_at("let b = Button(size (4))\nif b.cl|", 109), "clicked", "hovered"))
show("S30 b.ho : hovered", lab(comp_at("let b = Button(size (4))\nif b.ho|", 110)))
show("S30 a name with a space : sidebar button.", row(comp_at("let sidebar button = Button(size (4))\nif sidebar button.|", 111), "clicked", "hovered"))
show("S30 TextBox result", lab(comp_at("let t = TextBox(&s)\nif t.|", 112)))
show("S30 Panel(..).sh : show", row(comp_at("Panel(left).sh|", 113), "show"))
show("S30 a variable that is not a widget has no result words", lab(comp_at("let n = 5\nif n.cl|", 114)))
show("S30 a struct field after a dot still works", lab(comp_at(DECLS + "let pt = Point(1, 2)\nprint(pt.x|", 115)))
show("S30 a Niv word has its line", row(comp_at("fo|", 116), "for", "forever", "fn"))
show("S30 a library and a type have a line", row(comp_at("fi|", 117), "files") + row(comp_at("Fl|", 118), "Float"))
show("S30 a builtin fn is written with ( and the caret between", row(comp_at("le|", 119), "len"))
show("S30 own names come with their own lines", row(comp_at(DECLS + "let q = add_|", 120), "add_three"))

# ---- S17: nivc lsp never stops: a file that is not on the disk, an unsaved tab, a folder without pack.kind
def doc(u, t):
    note("textDocument/didOpen", {"textDocument": {"uri": u, "languageId": "niv", "version": 1, "text": t}})
    return recv()["params"]["diagnostics"]

def doc_change(u, t, v=2):
    note("textDocument/didChange", {"textDocument": {"uri": u, "version": v}, "contentChanges": [{"text": t}]})
    return recv()["params"]["diagnostics"]

def doc_ask(u, method, l, c, n, extra=None):
    prm = {"textDocument": {"uri": u}, "position": {"line": l, "character": c}}
    if extra: prm.update(extra)
    return req(700 + n, method, prm)

GT = "fn ghost_fn(a: Int) {\n    print(a)\n}\nlet gv = 1\n"
for tag, u in (("missing file", "file:///nonexistent/folder/ghost.niv"), ("unsaved tab", "untitled:Untitled-1"), ("file in a package folder but not in src", "file://" + urllib.parse.quote(HERE + "/solo/ghost.niv"))):
    show(tag + ": open", doc(u, GT))
    show(tag + ": typing", len(doc_change(u, GT + "gh")))
    r = doc_ask(u, "textDocument/completion", 4, 2, 1)["result"]
    show(tag + ": completion from the text of the document", pick(r, "ghost_fn", "gv"))
    show(tag + ": hover", doc_ask(u, "textDocument/hover", 0, 6, 2)["result"])
    show(tag + ": definition", doc_ask(u, "textDocument/definition", 0, 6, 3)["result"])
    doc_change(u, GT + "ghost_fn(", 3)
    show(tag + ": parameter hint", doc_ask(u, "textDocument/signatureHelp", 4, 9, 4)["result"])
    show(tag + ": rename", doc_ask(u, "textDocument/rename", 0, 6, 5, {"newName": "spirit_fn"})["result"])
    doc_change(u, "", 4)
    note("textDocument/didClose", {"textDocument": {"uri": u}})
show("still alive after all of them", req(14, "textDocument/hover", at(single, 0, 0)) is not None)

b = b"{this is not json"
p.stdin.write(b"Content-Length: %d\r\n\r\n" % len(b) + b)
p.stdin.flush()
note("textDocument/didClose", {"textDocument": {"uri": uri(other)}})
show("hover after a closed file and a broken message", req(12, "textDocument/hover", at(other, 0, 0)))
show("shutdown", req(13, "shutdown", None))
send({"jsonrpc": "2.0", "method": "exit"})
print("exit code", p.wait(timeout=10))

# the end of the input without any exit message
q = subprocess.Popen([BIN, "lsp"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, env=env)
q.stdin.close()
print("input ended: exit code", q.wait(timeout=10))
# exit without shutdown
q = subprocess.Popen([BIN, "lsp"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, env=env)
b = json.dumps({"jsonrpc": "2.0", "method": "exit"}).encode()
q.stdin.write(b"Content-Length: %d\r\n\r\n" % len(b) + b)
q.stdin.flush()
print("exit without shutdown: exit code", q.wait(timeout=10))

# the editor starts nivc from Finder: the folder is / and nothing but HOME and PATH is in the environment (CodeMe)
p = subprocess.Popen([BIN, "lsp"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, cwd="/", env={"HOME": os.environ.get("HOME", "/"), "PATH": os.environ.get("PATH", "/usr/bin:/bin")})
r = req(1, "initialize", {"processId": None, "rootUri": None, "capabilities": {}})
show("from /, env -i: initialize", r["result"]["serverInfo"])
note("initialized", {})
show("from /, env -i: a mistake is found", opened(single))
show("from /, env -i: no mistake", changed(single, "let x = 5\nprint(x)\n"))
show("from /, env -i: completion", [i["label"] for i in req(2, "textDocument/completion", at(single, 1, 0))["result"] if i["label"] in ("x", "print", "files")])
show("from /, env -i: a package", opened(scratch))
show("from /, env -i: shutdown", req(3, "shutdown", None))
send({"jsonrpc": "2.0", "method": "exit"})
print("from /, env -i: exit code", p.wait(timeout=10))

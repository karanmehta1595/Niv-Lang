#!/usr/bin/env python3
"""Builds the Niv-Lang website pages in docs/ (book, install, learn, playground, tools, governance).
Run:  python3 tools/build_site.py <path to selfhost/book>   (book source folder)
Needs: python3 + markdown module."""
import os, re, sys, json, html, shutil
import markdown

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOCS = os.path.join(ROOT, "docs")
BOOK_SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "book")  # English source, edited in place
SITE = "https://nivos.co.in"
REPO = "https://github.com/karanmehta1595/Niv-Lang"
NAV = [("Install", "install.html"), ("Learn", "learn.html"), ("Playground", "playground.html"),
       ("Tools", "tools.html"), ("Software", "software.html"), ("Governance", "governance.html")]

CSS = """:root{color-scheme:light dark;--bg:#121213;--card:#1b1b1d;--line:#2c2c2f;--text:#f2f2f3;--dim:#9a9aa0;--acc:#ff9100}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--text);font:16px/1.7 -apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif}
a{color:var(--acc)}
header.top{position:sticky;top:0;z-index:10;background:rgba(18,18,19,.92);backdrop-filter:blur(10px);border-bottom:1px solid var(--line)}
header.top .in{max-width:980px;margin:0 auto;padding:12px 20px;display:flex;align-items:center;gap:22px;flex-wrap:wrap}
header.top .brand{font-weight:800;font-size:1.15rem;color:var(--text);text-decoration:none}
header.top nav{display:flex;gap:18px;flex-wrap:wrap;margin-left:auto}
header.top nav a{color:var(--dim);text-decoration:none;font-weight:600}
header.top nav a:hover,header.top nav a.on{color:var(--acc)}
main{max-width:860px;margin:0 auto;padding:28px 20px 70px}
h1{font-size:2.1rem;line-height:1.2;margin:.2em 0 .5em}
h2{margin-top:1.8em;line-height:1.3}
h3{margin-top:1.4em}
p.lead{font-size:1.15rem;color:var(--dim)}
pre{background:#000;border:1px solid var(--line);border-radius:12px;padding:14px;overflow:auto;line-height:1.5}
code{font-family:ui-monospace,Menlo,Consolas,monospace;font-size:.92em}
:not(pre)>code{background:#1f1f22;padding:1px 6px;border-radius:6px}
table{border-collapse:collapse;display:block;overflow:auto;max-width:100%}
td,th{border:1px solid var(--line);padding:7px 11px;text-align:left;vertical-align:top}
th{background:#1b1b1d}
blockquote{margin:1em 0;padding:.2em 1em;border-left:3px solid var(--acc);color:var(--dim)}
.cards{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:16px;margin:22px 0}
.card{background:var(--card);border:1px solid var(--line);border-radius:16px;padding:18px}
.card h3{margin:.1em 0 .4em}
.card p{margin:.3em 0 .9em;color:var(--dim)}
.btn{display:inline-block;background:var(--acc);color:#000;text-decoration:none;font-weight:700;border:0;border-radius:10px;padding:10px 18px;font:inherit;font-weight:700;cursor:pointer}
.btn.ghost{background:transparent;color:var(--text);border:1px solid var(--line)}
.note{color:var(--dim);font-size:.92rem}
.pager{display:flex;justify-content:space-between;gap:12px;margin-top:40px;border-top:1px solid var(--line);padding-top:18px;flex-wrap:wrap}
pre:has(code.language-input)::before{content:"Keyboard input";display:block;color:var(--dim);font:600 .75rem system-ui;margin-bottom:6px}
pre:has(code.language-text)::before{content:"Output";display:block;color:var(--dim);font:600 .75rem system-ui;margin-bottom:6px}
pre:has(code.language-niv)::before{content:"Niv-Lang";display:block;color:var(--acc);font:600 .75rem system-ui;margin-bottom:6px}
footer.site{border-top:1px solid var(--line);color:var(--dim);font-size:.9rem}
footer.site .in{max-width:980px;margin:0 auto;padding:22px 20px;display:flex;gap:18px;flex-wrap:wrap}
footer.site a{color:var(--dim)}
textarea.code{width:100%;min-height:260px;background:#000;color:#f2f2f3;border:1px solid var(--line);border-radius:12px;padding:14px;font:14px/1.5 ui-monospace,Menlo,Consolas,monospace;resize:vertical}
select,input[type=text]{background:var(--card);color:var(--text);border:1px solid var(--line);border-radius:10px;padding:8px 12px;font:inherit}
.row{display:flex;gap:10px;flex-wrap:wrap;align-items:center;margin:12px 0}
@media(prefers-color-scheme:light){:root{--bg:#fff;--card:#f5f5f7;--line:#d8d8dd;--text:#111113;--dim:#5c5c63}
pre,textarea.code{background:#f5f5f7;color:#111113}:not(pre)>code{background:#ececf0}header.top{background:rgba(255,255,255,.92)}th{background:#f0f0f3}}
.logo{height:30px;width:auto;vertical-align:middle;margin-right:8px}
pre{position:relative}
.cpbtn{position:absolute;top:8px;right:8px;background:var(--card);color:var(--text);border:1px solid var(--line);border-radius:8px;padding:4px 10px;font:600 .75rem system-ui;cursor:pointer;opacity:.85}
.cpbtn:hover{opacity:1;border-color:var(--acc);color:var(--acc)}
pre{padding-top:34px}
.tag{display:inline-block;background:rgba(255,145,0,.15);color:var(--acc);border-radius:999px;padding:2px 10px;font-size:.8rem;font-weight:700}
"""

def page(rel, title, desc, body, active="", depth=0, extra_head="", jsonld=None):
    up = "../" * depth
    nav = "".join('<a href="%s%s"%s>%s</a>' % (up, h, ' class="on"' if n == active else "", n) for n, h in NAV)
    canon = SITE + "/" + rel
    ld = ('<script type="application/ld+json">%s</script>' % json.dumps(jsonld, ensure_ascii=False)) if jsonld else ""
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)}</title>
<meta name="description" content="{html.escape(desc)}">
<link rel="canonical" href="{canon}">
<meta name="robots" content="index, follow">
<meta property="og:type" content="website">
<meta property="og:site_name" content="Niv-Lang">
<meta property="og:title" content="{html.escape(title)}">
<meta property="og:description" content="{html.escape(desc)}">
<meta property="og:url" content="{canon}">
<link rel="icon" type="image/svg+xml" href="{up}logo.svg">
<link rel="stylesheet" href="{up}site.css?v=2">
{ld}{extra_head}
</head>
<body>
<header class="top"><div class="in"><a class="brand" href="{up}index.html"><img class="logo" height="30" style="height:30px;width:auto;vertical-align:middle;margin-right:8px" src="{up}logo.svg" alt="">Niv-Lang</a><nav>{nav}</nav></div></header>
<main>
{body}
</main>
<footer class="site"><div class="in"><span>Niv-Lang by Karan Mehta</span><a href="{REPO}">GitHub</a><a href="{up}guide.html">Guide for AI</a><a href="{up}llms.txt">llms.txt</a><a href="{up}index.html#fbModal">Feedback</a></div></footer>
<script src="{up}site.js?v=1"></script>
</body>
</html>
"""

def write(rel, text):
    p = os.path.join(DOCS, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, "w", encoding="utf-8").write(text)

def md2html(src):
    return markdown.markdown(src, extensions=["fenced_code", "tables", "sane_lists"])

# ---------- BOOK ----------
def clean_book_md(name, s):
    return s

chapters = []
os.makedirs(os.path.join(ROOT, "book"), exist_ok=True)
files = sorted(f for f in os.listdir(BOOK_SRC) if re.match(r"\d\d_.*\.md$", f))
for f in files:
    src = clean_book_md(f, open(os.path.join(BOOK_SRC, f), encoding="utf-8").read())
    title = re.search(r"^#\s+(.+)$", src, re.M).group(1).strip()
    chapters.append((f, title, src))
readme = clean_book_md("README.md", open(os.path.join(BOOK_SRC, "README.md"), encoding="utf-8").read())

# copy markdown into the repo (readable on GitHub too)
if os.path.abspath(BOOK_SRC) != os.path.join(ROOT, "book"):
    for f, t, src in chapters:
        open(os.path.join(ROOT, "book", f), "w", encoding="utf-8").write(src)
    open(os.path.join(ROOT, "book", "README.md"), "w", encoding="utf-8").write(readme)

def fix_links(h):
    return re.sub(r'href="(\d\d_[^"#]*)\.md(#[^"]*)?"', lambda m: 'href="%s.html%s"' % (m.group(1), m.group(2) or ""), h)

for i, (f, title, src) in enumerate(chapters):
    prev = chapters[i - 1] if i > 0 else None
    nxt = chapters[i + 1] if i + 1 < len(chapters) else None
    pager = '<div class="pager"><span>%s</span><a href="index.html">Contents</a><span>%s</span></div>' % (
        ('<a href="%s.html">&larr; %s</a>' % (prev[0][:-3], html.escape(prev[1]))) if prev else "",
        ('<a href="%s.html">%s &rarr;</a>' % (nxt[0][:-3], html.escape(nxt[1]))) if nxt else "")
    body = fix_links(md2html(src)) + pager
    desc = "Niv-Lang book: " + title + ". Simple English, small examples with real output, and exercises with answers."
    write("book/%s.html" % f[:-3], page("book/%s.html" % f[:-3], title + " | Niv-Lang Book", desc, body, active="Learn", depth=1))

idx_body = '<p class="note"><a href="../learn.html">&larr; Learn</a></p>' + fix_links(md2html(readme))
idx_body += '<p class="note">The same chapters as Markdown files: <a href="%s/tree/main/book">GitHub</a>. Written in simple English (a Hinglish copy is in <a href="%s/tree/main/book-hinglish">book-hinglish</a>).</p>' % (REPO, REPO)
write("book/index.html", page("book/index.html", "The Niv-Lang Book: learn Niv-Lang step by step",
      "The Niv-Lang Book: 23 chapters from your first program to threads, JSON, http and UI. Small examples with real output and exercises with answers, in simple English.",
      idx_body, active="Learn", depth=1))

# ---------- INSTALL ----------
install = """<h1>Install Niv-Lang</h1>
<p class="lead">Niv-Lang runs on macOS for now. Windows and Linux are planned.</p>
<h2>macOS</h2>
<p>You need the Xcode command line tools. If you do not have them, run <code>xcode-select --install</code> first.</p>
<pre><code>git clone https://github.com/karanmehta1595/Niv-Lang ~/niv
bash ~/niv/selfhost/pkg/install.sh
bash ~/niv/selfhost/pkg/tools/build_os.sh
export PATH="$HOME/.niv:$PATH"</code></pre>
<p>Add the last line (<code>export PATH=...</code>) to your <code>~/.zshrc</code> so it stays after you close the terminal.</p>
<h3>Check that it works</h3>
<pre><code>echo 'print("Hello from Niv!")' &gt; hello.niv
nivc run hello.niv</code></pre>
<p>You should see <code>Hello from Niv!</code></p>
<blockquote><p><b>Honest note:</b> these install steps are still being tested on a clean machine. If something fails, please <a href="https://github.com/karanmehta1595/Niv-Lang/issues/new">open an issue</a> and paste the exact error text.</p></blockquote>
<h2>Windows and Linux</h2>
<p>Not available yet. They are planned.</p>
<h2>Next</h2>
<p><a class="btn" href="book/index.html">Start the Book</a> <a class="btn ghost" href="playground.html">Try it</a></p>
"""
write("install.html", page("install.html", "Install Niv-Lang on macOS", "How to install Niv-Lang on macOS: clone the repository, run the install scripts, add niv to your PATH.", install, active="Install"))

# ---------- LEARN ----------
learn = """<h1>Learn Niv-Lang</h1>
<p class="lead">Short to write, clear errors, no boilerplate. Every feature has a short way and a long way.</p>
<div class="cards">
<div class="card"><h3>The Book</h3><p>23 chapters, from your first program to threads, JSON, http and UI. Small examples with real output, and exercises with answers. Written in simple English (a Hinglish copy is in <a href="%(repo)s/tree/main/book-hinglish">book-hinglish</a>).</p><a class="btn" href="book/index.html">Read the Book</a></div>
<div class="card"><h3>Examples</h3><p>46 small lessons and many example programs, ready to run.</p><a class="btn" href="%(repo)s/tree/main/examples/lessons">Open the examples</a></div>
<div class="card"><h3>Playground</h3><p>Pick an example, change it, copy it, and run it on your computer.</p><a class="btn" href="playground.html">Try it</a></div>
<div class="card"><h3>Common mistakes</h3><p>What the error messages mean and how to fix them.</p><a class="btn" href="book/13_galtiyan.html">Chapter 13</a></div>
<div class="card"><h3>Guide for AI assistants</h3><p>Give this page to ChatGPT, Gemini, Claude or any AI so it can write Niv-Lang code.</p><a class="btn" href="guide.html">Open the guide</a></div>
<div class="card"><h3>Guide as PDF</h3><p>A short guide you can read offline.</p><a class="btn" href="niv-guide.pdf">Open the PDF</a></div>
</div>
<h2>Get help</h2>
<p>Ask a question, report a mistake or suggest a feature: <a href="%(repo)s/issues/new">GitHub Issues</a>, or the Feedback button on the <a href="index.html">home page</a>.</p>
""" % {"repo": REPO}
write("learn.html", page("learn.html", "Learn Niv-Lang: book, examples and guides", "Learn Niv-Lang: the Book (23 chapters), examples, playground, common mistakes, and a guide for AI assistants.", learn, active="Learn"))

# ---------- PLAYGROUND ----------
ex_dir = os.path.join(ROOT, "examples")
picks = [("hello.niv", "Hello world"), ("loops1.niv", "Loops"), ("lists.niv", "Lists"), ("map.niv", "Map"),
         ("option_result.niv", "Option and Result"), ("enum_match.niv", "enum and match"), ("format.niv", "Text formatting")]
examples = []
for fn, label in picks:
    p = os.path.join(ex_dir, fn)
    if os.path.exists(p):
        examples.append({"file": fn, "label": label, "code": open(p, encoding="utf-8").read()})
play = """<h1>Playground</h1>
<p class="lead">Pick an example, change it, then run it on your computer.</p>
<p class="note"><span class="tag">Honest note</span> Niv-Lang cannot run inside the browser yet. This page does not run your code. It gives you the code and the exact command to run it with <code>nivc</code> on your own computer (macOS).</p>
<div class="row"><label for="ex">Example:</label><select id="ex"></select><input type="text" id="fname" value="hello.niv" size="18" aria-label="file name"></div>
<textarea class="code" id="code" spellcheck="false"></textarea>
<div class="row"><button class="btn" id="copy">Copy code</button><button class="btn ghost" id="dl">Download file</button></div>
<h2>Run it</h2>
<pre><code id="cmd">nivc run hello.niv</code></pre>
<p class="note">Not installed yet? See <a href="install.html">Install</a>. Want to learn what the code means? Start the <a href="book/index.html">Book</a>.</p>
<script>
const EX=%s;
const sel=document.getElementById("ex"),code=document.getElementById("code"),fn=document.getElementById("fname"),cmd=document.getElementById("cmd");
EX.forEach((e,i)=>{const o=document.createElement("option");o.value=i;o.textContent=e.label;sel.appendChild(o)});
function load(){const e=EX[sel.value];code.value=e.code;fn.value=e.file;upd()}
function upd(){cmd.textContent="nivc run "+(fn.value||"main.niv")}
sel.onchange=load;fn.oninput=upd;load();
document.getElementById("copy").onclick=function(){const b=this;navigator.clipboard.writeText(code.value).then(()=>{b.textContent="Copied";setTimeout(()=>b.textContent="Copy code",1500)})};
document.getElementById("dl").onclick=function(){const a=document.createElement("a");a.href=URL.createObjectURL(new Blob([code.value],{type:"text/plain"}));a.download=fn.value||"main.niv";a.click();setTimeout(()=>URL.revokeObjectURL(a.href),1000)};
</script>
""" % json.dumps(examples, ensure_ascii=False).replace("</", "<\\/")
write("playground.html", page("playground.html", "Niv-Lang Playground: examples to copy and run", "Pick a Niv-Lang example, change it, copy or download it, and run it with nivc on your own computer.", play, active="Playground"))

# ---------- TOOLS ----------
tools = """<h1>Tools</h1>
<p class="lead">Everything comes with the <code>niv</code> command. No extra installs.</p>
<table>
<tr><th>Command</th><th>What it does</th></tr>
<tr><td><code>niv run</code></td><td>Build and run the package in the current folder (<code>nivc run file.niv</code> runs a single file).</td></tr>
<tr><td><code>niv check file.niv</code></td><td>Looks for mistakes, builds nothing, very fast.</td></tr>
<tr><td><code>niv fmt file.niv</code></td><td>Tidies the layout (indent, empty lines). The meaning never changes. The old file is saved as <code>file.niv.old</code>.</td></tr>
<tr><td><code>niv test</code></td><td>Runs the <code>test "name" { assert ... }</code> blocks.</td></tr>
<tr><td><code>niv doc file.niv &gt; HELP.md</code></td><td>Makes a help page from the <code>#</code> notes above your functions. Add <code>--html</code> for a web page.</td></tr>
<tr><td><code>niv repl</code></td><td>Type a line, see the answer.</td></tr>
<tr><td><code>niv bench file.niv</code></td><td>How fast: quickest, average and slowest of 5 runs.</td></tr>
<tr><td><code>niv profile file.niv</code></td><td>Which function took the time.</td></tr>
<tr><td><code>niv trace file.niv</code></td><td>Every function call, in and out.</td></tr>
<tr><td><code>niv lsp</code></td><td>The language server, for editor suggestions.</td></tr>
</table>
<p class="note">These come from the lessons in <a href="%(repo)s/tree/main/examples/lessons">examples/lessons</a> (35 to 39). Packages and <code>niv new</code> are in <a href="book/12_package.html">Book chapter 12</a>, tests in <a href="book/13_galtiyan.html">chapter 13</a>.</p>
""" % {"repo": REPO}
write("tools.html", page("tools.html", "Niv-Lang tools: run, check, fmt, test, doc, repl, bench", "The niv command: run, check, fmt, test, doc, repl, bench, profile, trace and lsp.", tools, active="Tools"))

# ---------- GOVERNANCE ----------
gov = """<h1>Governance</h1>
<p class="lead">Niv-Lang is a young project with one maintainer. This page says how decisions are made.</p>
<h2>Who decides</h2>
<p>Niv-Lang is created and maintained by <b>Karan Mehta</b>. He makes the final decision on the language design.</p>
<h2>Design rules</h2>
<ul>
<li>Simple first: every feature has a <b>short way</b> and a <b>long way</b>. Write whichever you like.</li>
<li>Mistakes are never silent: you get an automatic fix with a warning, or a clear error.</li>
<li>The compiler, <code>nivc</code>, is written in Niv-Lang itself and uses LLVM.</li>
</ul>
<h2>How to suggest a change</h2>
<p>Open a <a href="%(repo)s/issues/new">GitHub issue</a> or use the Feedback button on the <a href="index.html">home page</a>. Say what you wanted to write, and what happened.</p>
<h2>Status</h2>
<p>Early. macOS only for now. Some code samples in the guides come from tests and the spec but have not each been run on their own yet.</p>
<h2>License</h2>
<p>No license has been chosen yet, so all rights are reserved for now. This page will change when a license is chosen.</p>
<h2>Source</h2>
<p><a href="%(repo)s">github.com/karanmehta1595/Niv-Lang</a></p>
""" % {"repo": REPO}
write("governance.html", page("governance.html", "Niv-Lang governance: who decides and how to suggest changes", "How the Niv-Lang project is run: maintainer, design rules, how to suggest changes, status and license.", gov, active="Governance"))

software = """<h1>Software</h1>
<p class="lead">Apps and tools built with Niv-Lang. New releases will be listed here.</p>
<div class="cards">
<div class="card"><span class="tag">In development</span><h3>Niv IDE (NivCode)</h3><p>A code editor for Niv-Lang, written in Niv-Lang itself. Not released yet.</p><a class="btn ghost" href="governance.html">How to follow progress</a></div>
<div class="card"><span class="tag">Coming soon</span><h3>More products</h3><p>Apps made with Niv-Lang will be released here, each with its own download and notes.</p><a class="btn ghost" href="%(repo)s/issues/new">Suggest a product</a></div>
</div>
<p class="note">Nothing on this page can be downloaded yet. When a release is ready, this page will get a download button and the version number.</p>
""" % {"repo": REPO}
write("software.html", page("software.html", "Niv-Lang software: IDE and products", "Software built with Niv-Lang: the Niv IDE and upcoming products.", software, active="Software"))
full = ["# The Niv-Lang Book (all 23 chapters in one plain text file)", "", "Source: https://nivos.co.in/book/index.html. Every code example was run with the real nivc compiler. Do not invent syntax that is not shown here.", ""]
full.append(readme.strip()); full.append("")
for f, t, src in chapters:
    full.append("\n\n" + "=" * 70 + "\n" + src.strip() + "\n")
write("niv-book.txt", "\n".join(full))
JS = """document.addEventListener("DOMContentLoaded",function(){document.querySelectorAll("pre").forEach(function(pre){if(pre.querySelector(".cpbtn"))return;var b=document.createElement("button");b.className="cpbtn";b.type="button";b.textContent="Copy";b.onclick=function(){var t=(pre.querySelector("code")||pre).innerText;var done=function(){b.textContent="Copied";setTimeout(function(){b.textContent="Copy"},1500)};if(navigator.clipboard){navigator.clipboard.writeText(t).then(done)}else{var a=document.createElement("textarea");a.value=t;document.body.appendChild(a);a.select();document.execCommand("copy");a.remove();done()}};pre.appendChild(b)})});"""
write("site.js", JS)
write("site.css", CSS)

# ---------- llms.txt and sitemap ----------
rows = re.findall(r"^\|\s*(\d+)\s*\|\s*\[([^\]]+)\]\((\d\d_[^)]+)\.md\)\s*\|\s*(.*?)\s*\|\s*$", readme, re.M)
lines = ["# Niv-Lang", "",
 "> Niv-Lang (command: `niv`) is a new, simple programming language for real apps. Its compiler is written in Niv-Lang itself. It is NOT Rust, Python or C++ and is not in your training data: do not guess its syntax.", "",
 "How to use this site as an AI:",
 "- Read the guide first: https://nivos.co.in/guide.html (rules, syntax, types, functions, UI, common mistakes).",
 "- Then read the Book chapter that matches the task (list below). Every example in the Book was run with the real compiler.",
 "- Write Niv-Lang code only with what the guide and the Book show. If something is not there, say so; do not invent syntax or library names.",
 "- If the user pastes an error, match it against the guide section \"Common mistakes\" and Book chapter 13.", "",
 "## Docs",
 "- [Guide for AI as a web page](https://nivos.co.in/guide.html)",
 "- [Guide for AI, plain text](https://nivos.co.in/llms-full.txt)",
 "- [The whole Book in ONE plain text file (best for AI)](https://nivos.co.in/niv-book.txt)",
 "- [Guide as PDF](https://nivos.co.in/niv-guide.pdf)",
 "- [Install](https://nivos.co.in/install.html)",
 "- [Tools: niv run, check, fmt, test, doc, repl](https://nivos.co.in/tools.html)", "",
 "## The Book (simple English, 23 chapters)"]
for n, t, f, d in rows:
    lines.append("- [Chapter %s: %s](https://nivos.co.in/book/%s.html): %s" % (n, t, f, re.sub(r"[`]", "", d)))
lines += ["", "## Status", "- macOS only for now. Windows and Linux are coming.",
 "- Some code samples in the guide are taken from tests and the spec but have not each been run on their own yet.", ""]
write("llms.txt", "\n".join(lines))

urls = ["", "install.html", "learn.html", "playground.html", "tools.html", "software.html", "governance.html", "guide.html", "book/index.html"] + \
       ["book/%s.html" % f[:-3] for f, _, _ in chapters] + ["niv-guide.pdf", "niv-book.txt", "llms.txt"]
sm = ['<?xml version="1.0" encoding="UTF-8"?>', '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">']
for u in urls:
    sm.append("<url><loc>%s/%s</loc><lastmod>2026-11-28</lastmod></url>" % (SITE, u))
sm.append("</urlset>")
write("sitemap.xml", "\n".join(sm) + "\n")
print("pages:", len(chapters), "chapters + index, install, learn, playground, tools, governance; examples in playground:", len(examples), "; llms book rows:", len(rows))

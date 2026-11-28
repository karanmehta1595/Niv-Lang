# Drives `nivc update` (plain terminal = a pty) with a fake nivc and a fake clang, opens the chevron with Space and
# checks that the step needs and the table of the source files are on the screen.  usage: python3 scenario.py <nivc> <tmp>
import os, pty, re, select, subprocess, sys, time

nivc, tmp = sys.argv[1], sys.argv[2]
env = dict(os.environ, HOME=tmp + "/home", TMPDIR=tmp + "/tmpdir", PATH=tmp + "/bin:" + os.environ["PATH"], NO_COLOR="1", TERM="xterm")
pid, fd = pty.fork()
if pid == 0:
    os.execve(nivc, [nivc, "update"], env)
buf = b""
def pump(sec):
    global buf
    end = time.time() + sec
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.1)
        if r:
            try:
                d = os.read(fd, 65536)
            except OSError:
                return False
            if not d:
                return False
            buf += d
            if b"\x1b[6n" in d:
                os.write(fd, b"\x1b[10;1R")
    return True
pump(1.5)
os.write(fd, b" ")
pump(1.0)
shot = re.sub(rb"\x1b\[[0-9;?]*[A-Za-z]", b"", buf).decode("utf8", "replace")
ok_open = "needs: installed nivc" in shot and "source files" in shot
t_end = time.time() + 40
while time.time() < t_end and b"Compiled" not in buf:
    pump(0.5)
os.write(fd, b"x")
pump(2.0)
text = re.sub(rb"\x1b\[[0-9;?]*[A-Za-z]", b"", buf).decode("utf8", "replace")
checks = [
    ("chevron open shows needs of step 1", "needs: installed nivc, 13 source files, runtime.ll" in text),
    ("step 2 needs a.ll from step 1", "needs: clang, a.ll (made in step 1)" in text),
    ("step 3 needs nivc_a from step 2", "needs: nivc_a (made in step 2), 13 source files, runtime.ll" in text),
    ("step 4 needs b.ll from step 3", "needs: clang, b.ll (made in step 3)" in text),
    ("table header", "file      size    lines  saved     time    uses" in text),
    ("ast row", re.search(r"ast\s+1 KB\s+11\s+just now", text) is not None),
    ("types row uses lexer and ast", re.search(r"types\s+1 KB\s+\d+\s+just now\s+\S+\s+ast\(1\) lexer\(1\)", text) is not None),
    ("time share after step 1 is ~", re.search(r"~\d", text) is not None),
    ("missing file shown", re.search(r"lexer.*", text) is not None and "missing" in text),
    ("finished", "Compiled" in text),
]
for name, ok in checks:
    print(("ok   " if ok else "FAIL ") + name)
print("ok   open-frame check" if ok_open else "FAIL open-frame check")
if not (ok_open and all(ok for _, ok in checks)):
    # only on a failure: show what the terminal really got (Mac: tells at once if the raw mode / Space never arrived)
    print("---- screen at the end (last 700 chars, escapes shown) ----")
    print(repr(text[-700:]))

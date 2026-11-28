# a real terminal for `nivc repl`: sends keys, waits for the answers.  prints PASS name / FAIL name (the output is compared by run.sh)
import os, pty, re, select, sys, time, tempfile, signal

N = sys.argv[1]
home = tempfile.mkdtemp()
env = dict(os.environ, NO_COLOR="1", TERM="xterm", HOME=home)
pid, fd = pty.fork()
if pid == 0:
    os.execve(N, [N, "repl"], env)
buf = b""

def strip(b):
    s = b.decode("utf-8", "replace")
    return re.sub(r"\x1b\[[0-9;?]*[A-Za-z]", "", s)

def pump(t):
    global buf
    r, _, _ = select.select([fd], [], [], t)
    if r:
        try:
            d = os.read(fd, 65536)
        except OSError:
            return False
        if not d:
            return False
        buf += d
    return True

def wait_for(expect, start, timeout=90):
    end = time.time() + timeout
    while time.time() < end:
        if expect in strip(buf[start:]):
            return True
        if not pump(0.2):
            return expect in strip(buf[start:])
    return False

def step(name, keys, expect, timeout=90, count=1):
    global buf
    start = len(buf)
    if isinstance(keys, str):
        keys = keys.encode()
    os.write(fd, keys)
    ok = wait_for(expect, start, timeout)
    if ok and count > 1:
        ok = strip(buf).count(expect) >= count
    print(("PASS " if ok else "FAIL ") + name)
    if not ok:
        print("   got: " + repr(strip(buf[start:]))[-300:])

UP, DOWN, RIGHT, LEFT, HOME, END, DEL = "\x1b[A", "\x1b[B", "\x1b[C", "\x1b[D", "\x1b[H", "\x1b[F", "\x1b[3~"

ok = wait_for("niv>", 0, 30)
print(("PASS " if ok else "FAIL ") + "banner and prompt")
step("a value", "1 + 1\r", "\r\n2\r\n")
step("let", "let q = 5\r", "niv>")
step("the variable stays", "q * 3\r", "\r\n15\r\n")
step("up arrow brings the last line back", UP + "\r", "\r\n15\r\n", count=2)
step("home, delete, a new letter", "2 * 4" + HOME + DEL + "3\r", "\r\n12\r\n")
step("backspace", "1 + 99\x7f\x7f2\r", "\r\n3\r\n")
step("history: 25", "5 * 5\r", "\r\n25\r\n")
step("history: 36", "6 * 6\r", "\r\n36\r\n")
step("up up down gives the last line", UP + UP + DOWN + "\r", "\r\n36\r\n", count=2)
step("left arrow, a letter in the middle", "1 + 3" + LEFT + "4\r", "\r\n44\r\n")
step("end key", "4 * " + HOME + END + "4\r", "\r\n16\r\n")
n0 = len(buf)
step("Ctrl-C forgets the line", "abc\x03", "^C")
step("the forgotten line is gone", "7 + 7\r", "\r\n14\r\n")
print(("PASS " if "error" not in strip(buf[n0:]) else "FAIL ") + "no mistake from the forgotten line")
step("many lines: open", "fn inc(n) {\r", "...")
step("many lines: body", "n + 1\r", "...")
step("many lines: close", "}\r", "niv>")
step("many lines: call", "inc(41)\r", "\r\n42\r\n")
step("paste of two lines at once", "7 * 6\r8 * 8\r", "\r\n64\r\n")
print(("PASS " if "\r\n42\r\n" in strip(buf) and strip(buf).count("\r\n42\r\n") >= 2 else "FAIL ") + "paste: first line also ran")
step("Hindi letters", '"हम"\r', "\r\nहम\r\n")
step("a mistake does not stop the repl", "1 +\r", "error")
step("after a mistake", "3 + 3\r", "\r\n6\r\n")
step("help", "help\r", "Ctrl-C")
os.write(fd, b"\x04")
end = time.time() + 30
gone = False
while time.time() < end:
    r, st = os.waitpid(pid, os.WNOHANG)
    if r:
        gone = (os.WIFEXITED(st) and os.WEXITSTATUS(st) == 0)
        break
    pump(0.2)
print(("PASS " if gone else "FAIL ") + "Ctrl-D leaves with code 0")
h = os.path.join(home, ".niv", "repl_history")
txt = open(h).read() if os.path.exists(h) else ""
print(("PASS " if "6 * 6" in txt and "fn inc(n) {" in txt else "FAIL ") + "history saved in a file")

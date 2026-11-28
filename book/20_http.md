# Chapter 20 - Network: `http` and `net`

When you open a website, your computer sends a letter to another computer (a **server**): "give me this page." The server sends back an answer. With Niv you can send such a letter too.

All the examples of this chapter run on **your own computer**. We will even make a small server ourselves, so that no internet is needed.

At the start: `import { http, net }`.

## How to write the address

`127.0.0.1` means "my own computer". After it comes `:` and the **port** (a number, like the door of a room). For example `127.0.0.1:9411`.

## A small server and its customer

`net.listen_once(port, answer)` **waits** for one person (a customer), sends them the `answer`, and is done. While waiting, the program gets stuck, so we run the server in a **separate job** (chapter 17: `threads.spawn`).

```niv
import { threads, net, http, time }

fn server(port: Int) -> String {
    match net.listen_once(9411, "HTTP/1.1 200 OK\r\nContent-Length: 11\r\n\r\nnamaste app") {
        ok mila { return mila }
        fail why { return "server fail" }
    }
}

let s = threads.spawn(server, 9411)
time.sleep(0.5)

match http.get("http://127.0.0.1:9411/hello") {
    ok page { print("page:", page) }
    fail why { print("page nahi mila") }
}
s.wait()
```
```text
page: namaste app
```

What happened:

1. `server` started in a job and began waiting on port 9411.
2. `time.sleep(0.5)`: gave the server a little time to get ready.
3. `http.get("http://...")` asked the server for a page. The server sent `namaste app`.
4. `http.get` gives a `Result`: `ok(page)` or `fail(reason)`.
5. At the end, `s.wait()` waited until the server job was finished.

## What did the server see?

`listen_once` also gets the text that the customer sent. Let's make another server that gives back that text, and we look at the first line with `regex` (chapter 19).

```niv
import { threads, net, http, time, regex }

fn server(port: Int) -> String {
    match net.listen_once(9421, "HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nok") {
        ok mila { return mila }
        fail why { return "server fail" }
    }
}

let s = threads.spawn(server, 9421)
time.sleep(0.5)
print(http.get("http://127.0.0.1:9421/hello"))
match s.wait() {
    ok mila { print(regex.find("GET [a-z/]+", mila)) }
    fail why { print("server fail") }
}
```
```text
ok("ok")
some("GET /hello")
```

The customer asked for `GET /hello`, and the server saw exactly that.

## `http.post`: sending something

`http.get` **asks for** a page, `http.post` also **sends** something (like a form).

```niv
import { threads, net, http, time, regex }

fn server(port: Int) -> String {
    match net.listen_once(9422, "HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nok") {
        ok mila { return mila }
        fail why { return "server fail" }
    }
}

let s = threads.spawn(server, 9422)
time.sleep(0.5)
print(http.post("http://127.0.0.1:9422/save", "naam=Karan"))
match s.wait() {
    ok mila {
        print(regex.find("POST [a-z/]+", mila))
        print(regex.find("naam=[A-Za-z]+", mila))
    }
    fail why { print("server fail") }
}
```
```text
ok("ok")
some("POST /save")
some("naam=Karan")
```

## `net.send`: talking directly

Without `http`, if you only want to send text, use `net.send("address:port", "text")`. The answer also comes as text (a `Result`).

```niv
import { threads, net, time }

fn listener(n: Int) -> Int {
    net.listen_once(9412, "hi back")
    return n
}

let s = threads.spawn(listener, 1)
time.sleep(0.5)
print(net.send("127.0.0.1:9412", "hello"))
print(s.wait())
```
```text
ok("hi back")
ok(1)
```

## When nobody is listening

If you send to a port where nobody is listening, you get a `fail`.

```niv
import { http, net }

print(http.get("http://127.0.0.1:1/").is_fail())
print(net.send("127.0.0.1:2", "hello").is_fail())
```
```text
true
true
```

## Note

- `http.get` / `http.post` / `net.send` all give a `Result`. Always open them with `match` or `.otherwise(..)`, because a network can fail at any time.
- `net.listen_once` handles one customer and is done. It makes the program wait, so run it inside `threads.spawn`.
- Give the server time to start (`time.sleep(0.5)`), otherwise the customer will come first and you will get a `fail`.
- The text of an error (the reason) can be written differently on different computers (Mac, Linux), so do not `print` it and compare it. Asking `.is_fail()` is fine.

## Exercises

1. Make a server on port 9431 that sends `"HTTP/1.1 200 OK\r\nContent-Length: 4\r\n\r\nbaag"`. Get the page with `http.get` and print it.
2. Make a server (port 9432) that sends `"pong"` (directly with `net.listen_once(9432, "pong")`). Print the answer of `net.send("127.0.0.1:9432", "ping")`.
3. Do an `http.get` at a place where nobody is listening (`http://127.0.0.1:1/`), and print "page nahi mila" (page not found) with `match`.
4. In the first example, what could happen if you remove `time.sleep(0.5)`? Write it down (no need to run it).

### Answers

**1.**

```niv
import { threads, net, http, time }

fn server(port: Int) -> String {
    match net.listen_once(9431, "HTTP/1.1 200 OK\r\nContent-Length: 4\r\n\r\nbaag") {
        ok mila { return mila }
        fail why { return "server fail" }
    }
}

let s = threads.spawn(server, 9431)
time.sleep(0.5)
print(http.get("http://127.0.0.1:9431/"))
s.wait()
```
```text
ok("baag")
```

**2.**

```niv
import { threads, net, time }

fn server(n: Int) -> Int {
    net.listen_once(9432, "pong")
    return n
}

let s = threads.spawn(server, 1)
time.sleep(0.5)
print(net.send("127.0.0.1:9432", "ping"))
s.wait()
```
```text
ok("pong")
```

**3.**

```niv
import { http }

match http.get("http://127.0.0.1:1/") {
    ok page { print(page) }
    fail why { print("page nahi mila") }
}
```
```text
page nahi mila
```

**4.** The customer can reach before the server. Then the server is not listening yet, so `http.get` gives a `fail` (the page is not found). `sleep` gives the server time to get ready.

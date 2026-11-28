# Chapter 20 - Network: `http` aur `net`

Jab tum koi website kholte ho, tumhara computer kisi doosre computer (**server**) ko chitthi bhejta hai: "mujhe ye page do." Server jawab bhejta hai. Niv se ye chitthi tum bhi bhej sakte ho.

Is chapter ke saare examples **tumhare apne computer** par chalte hain. Hum ek chhota server bhi khud banayenge, taaki internet ki zarurat hi na pade.

Shuru mein: `import { http, net }`.

## Pata kaise likhte hain

`127.0.0.1` ka matlab hai "mera apna computer". Uske baad `:` aur **port** (ek number, jaise kamre ka darwaza). Jaise `127.0.0.1:9411`.

## Ek chhota server aur uska grahak

`net.listen_once(port, jawab)` ek aadmi (grahak) ka **intezar** karta hai, use `jawab` bhejta hai, aur khatam. Intezar karte-karte program atak jata hai, isliye server ko **alag job** (chapter 17: `threads.spawn`) mein chalate hain.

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

Kya hua:

1. `server` ek job mein shuru hua aur port 9411 par intezar karne laga.
2. `time.sleep(0.5)`: server ko taiyar hone ka thoda waqt diya.
3. `http.get("http://...")` ne server se page maanga. Server ne `namaste app` bheja.
4. `http.get` ek `Result` deta hai: `ok(page)` ya `fail(kaaran)`.
5. Aakhir mein `s.wait()` se server job ke khatam hone tak ruke.

## Server ne kya dekha?

`listen_once` ko grahak ka bheja hua text bhi milta hai. Ek aur server banate hain jo wo text wapas de, aur hum `regex` (chapter 19) se pehli line dekhte hain.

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

Grahak ne `GET /hello` maanga tha, server ne wahi dekha.

## `http.post`: kuch bhejna

`http.get` page **maangta** hai, `http.post` kuch **bhejta** bhi hai (jaise form).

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

## `net.send`: seedha baat

`http` ke bina, sirf text bhejna ho to `net.send("pata:port", "text")`. Jawab bhi text (`Result`) mein aata hai.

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

## Jab koi sunne wala na ho

Jis port par koi nahi sun raha, wahan bhejoge to `fail`.

```niv
import { http, net }

print(http.get("http://127.0.0.1:1/").is_fail())
print(net.send("127.0.0.1:2", "hello").is_fail())
```
```text
true
true
```

## Dhyan do

- `http.get` / `http.post` / `net.send` sab `Result` dete hain. Hamesha `match` ya `.otherwise(..)` se kholo, kyunki network kabhi bhi gir sakta hai.
- `net.listen_once` ek hi grahak ko sambhalta hai aur khatam. Isse program rukta hai, isliye `threads.spawn` mein chalao.
- Server ko shuru hone ka waqt do (`time.sleep(0.5)`), warna grahak pehle aa jayega aur `fail` milega.
- Error ka text (kaaran) computer (Mac, Linux) ke hisaab se alag likha aa sakta hai, isliye usse `print` karke match mat karo. `.is_fail()` poochna theek hai.

## Abhyas

1. Port 9431 par ek server banao jo `"HTTP/1.1 200 OK\r\nContent-Length: 4\r\n\r\nbaag"` bheje. `http.get` se page lo aur print karo.
2. Ek server banao (port 9432) jo `"pong"` bheje (seedha `net.listen_once(9432, "pong")`). `net.send("127.0.0.1:9432", "ping")` ka jawab print karo.
3. Aisi jagah `http.get` karo jahan koi nahi sun raha (`http://127.0.0.1:1/`), aur `match` se "page nahi mila" print karo.
4. Pehle example mein `time.sleep(0.5)` hata do to kya ho sakta hai? Likho (chalane ki zarurat nahi).

### Jawab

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

**4.** Grahak server se pehle pahunch sakta hai. Tab server abhi sun hi nahi raha hota, to `http.get` `fail` deta hai (page nahi milta). `sleep` server ko taiyar hone ka waqt deta hai.

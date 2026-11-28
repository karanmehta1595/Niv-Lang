# Lesson 39 - measuring, watching, serving

    niv bench hello.niv           # how fast: quickest / average / slowest of 5 runs
    niv profile hello.niv         # which function took the time
    niv trace hello.niv           # every function call, in and out
    niv doc hello.niv --html > help.html

A small web server:

    import { net }
    fn answer(request: String) -> String {
        return "HTTP/1.1 200 OK\r\nContent-Length: 5\r\nConnection: close\r\n\r\nhello"
    }
    net.serve(9000, answer)       # open http://localhost:9000 in a browser

Time with summer time:

    import { time }
    moment = time.make(2026, 7, 1, 12, 0, 0)
    print(time.zone_at("newyork", moment))     # some(-4.0)

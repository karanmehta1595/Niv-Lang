import http.server, sys
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self,*a): pass
    def do_GET(self):
        if self.path=="/hello":
            b=b"hello from py"; self.send_response(200); self.send_header("Content-Length",str(len(b))); self.end_headers(); self.wfile.write(b)
        elif self.path=="/redir":
            self.send_response(302); self.send_header("Location","/hello"); self.send_header("Content-Length","0"); self.end_headers()
        elif self.path=="/loop":
            self.send_response(302); self.send_header("Location","/loop"); self.send_header("Content-Length","0"); self.end_headers()
        elif self.path=="/chunk":
            self.send_response(200); self.send_header("Transfer-Encoding","chunked"); self.end_headers()
            for c in [b"abc",b"defgh"]: self.wfile.write(b"%x\r\n%s\r\n"%(len(c),c))
            self.wfile.write(b"0\r\n\r\n")
        else:
            self.send_response(404); self.send_header("Content-Length","0"); self.end_headers()
    def do_POST(self):
        n=int(self.headers.get("Content-Length",0)); d=self.rfile.read(n)
        b=b"got:"+d; self.send_response(200); self.send_header("Content-Length",str(len(b))); self.end_headers(); self.wfile.write(b)
http.server.HTTPServer(("127.0.0.1",8765),H).serve_forever()

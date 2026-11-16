"""Serves build/web on :8081 with caching disabled, so rebuilds show up on reload."""
import http.server
import functools

class NoCacheHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store, must-revalidate")
        super().end_headers()

handler = functools.partial(NoCacheHandler, directory="build/web")
http.server.ThreadingHTTPServer(("", 8081), handler).serve_forever()

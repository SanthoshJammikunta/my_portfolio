"""Serves build/web on :8081 with caching disabled, so rebuilds show up on reload.

Paths that aren't real files (like /work or /projects) fall back to index.html,
the same way web/_redirects does on Netlify, so page URLs can be opened directly.
"""
import http.server
import functools
import os

ROOT = "build/web"


class NoCacheHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store, must-revalidate")
        super().end_headers()

    def send_head(self):
        path = self.translate_path(self.path)
        if not os.path.exists(path):
            self.path = "/index.html"
        return super().send_head()


handler = functools.partial(NoCacheHandler, directory=ROOT)
http.server.ThreadingHTTPServer(("", 8081), handler).serve_forever()

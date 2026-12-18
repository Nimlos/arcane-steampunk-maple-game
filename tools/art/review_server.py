"""Read-only server for the private Art Studio export. No checkout or API access."""
import argparse
import ipaddress
import re
import shutil
import socket
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

TYPES = {".html": "text/html; charset=utf-8", ".png": "image/png", ".json": "application/json"}


def resource(root, url):
    name = url.partition("?")[0]
    if name == "/":
        name = "/index.html"
    if name not in ("/index.html", "/reviews.json") and not re.fullmatch(
            r"/files/[0-9a-f]{64}\.(?:html|png)", name):
        return None
    target = root / name[1:]
    return target if target.resolve() == target and target.is_file() else None


class Handler(BaseHTTPRequestHandler):
    timeout = 15

    def do_GET(self):
        self.serve(True)

    def do_HEAD(self):
        self.serve(False)

    def serve(self, body):
        path = resource(self.server.root, self.path)
        if path is None:
            self.send_error(404)
            return
        with path.open("rb") as stream:
            self.send_response(200)
            self.send_header("Content-Type", TYPES[path.suffix])
            self.send_header("Content-Length", str(stream.seek(0, 2)))
            stream.seek(0)
            self.send_header("Cache-Control", "private, max-age=31536000, immutable"
                             if path.parent.name == "files" else "no-store")
            self.send_header("X-Content-Type-Options", "nosniff")
            self.send_header("Referrer-Policy", "no-referrer")
            self.send_header("Content-Security-Policy", "default-src 'none'; script-src 'unsafe-inline'; "
                             "style-src 'unsafe-inline'; img-src 'self' data:; font-src data:; "
                             "frame-src 'self' blob:; connect-src 'self'; base-uri 'none'; "
                             "form-action 'none'; frame-ancestors 'self'")
            self.end_headers()
            if body:
                shutil.copyfileobj(stream, self.wfile)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--bind", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=8765)
    parser.add_argument("--root", type=Path, default=Path.home() / ".local/share/arcane-art/public")
    args = parser.parse_args()
    with ThreadingHTTPServer((args.bind, args.port), Handler, bind_and_activate=False) as server:
        server.root = args.root.resolve(strict=True)
        if args.bind != "127.0.0.1":
            if ipaddress.ip_address(args.bind) not in ipaddress.ip_network("100.64.0.0/10"):
                parser.error("Use loopback or the desktop's Tailscale IPv4 address")
            server.socket.setsockopt(socket.SOL_SOCKET, socket.SO_BINDTODEVICE, b"tailscale0")
        server.server_bind()
        server.server_activate()
        server.serve_forever()


if __name__ == "__main__":
    main()

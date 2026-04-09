#!/usr/bin/env python3
"""
serve-local-coep.py — local static server with COOP/COEP headers.

js-dos v8 prefers SharedArrayBuffer for multi-threaded WASM (better Doom
performance). Browsers only expose SharedArrayBuffer when the page is
"cross-origin isolated", which requires two response headers on every
resource:

    Cross-Origin-Opener-Policy:   same-origin
    Cross-Origin-Embedder-Policy: require-corp

Python's stock `http.server` does not set these, so js-dos silently falls
back to single-threaded mode. Doom shareware still runs fine that way for
local dev, but if you want to exercise the same code path as production
(where Caddy on the Pi sets these headers), run this script instead of
serve-local.sh.

Usage:
    python3 scripts/serve-local-coep.py          # port 8081
    PORT=9000 python3 scripts/serve-local-coep.py

Serves ./web relative to the project root.
"""

import http.server
import os
import socketserver
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WEB_DIR = os.path.join(ROOT, "web")
PORT = int(os.environ.get("PORT", "8081"))


class COEPHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        self.send_header("Cross-Origin-Resource-Policy", "same-origin")
        # Make .jsdos cacheable but revalidated; helps when iterating.
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()


def main() -> int:
    if not os.path.isdir(WEB_DIR):
        print(f"error: {WEB_DIR} does not exist", file=sys.stderr)
        return 1

    os.chdir(WEB_DIR)

    bundle = os.path.join(WEB_DIR, "assets", "doom.jsdos")
    print("doom-congreso · servidor local (COOP/COEP)")
    print(f"  URL:     http://localhost:{PORT}")
    print(f"  Sirve:   {WEB_DIR}")
    print("  Headers: COOP=same-origin, COEP=require-corp")
    print("  Parar:   Ctrl+C")
    print()
    if not os.path.isfile(bundle):
        print(f"⚠  advertencia: no encontré {bundle}")
        print("   Corré ./scripts/build-bundle.sh para generar el bundle.")
        print()
    else:
        size = os.path.getsize(bundle)
        print(f"✓  bundle encontrado: {bundle} ({size / 1024:.1f} KB)")
        print()

    with socketserver.TCPServer(("", PORT), COEPHandler) as httpd:
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\nbye")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

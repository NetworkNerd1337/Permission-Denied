#!/usr/bin/env python3
"""hello.py — the tiny static web server for the labs.

Serves one directory over HTTP. Used by hello.service
(Lab 04) and diagnosed in Lab 05.

Usage: hello.py <directory> <port> [bind-address]
  directory defaults to /srv/www, port to 8080, and the
  bind address to 127.0.0.1 (loopback only). Pass 0.0.0.0
  to answer on every interface — see Lab 05 for why that
  choice matters.
"""

import http.server
import sys


def main() -> None:
    directory = sys.argv[1] if len(sys.argv) > 1 else "/srv/www"
    port = int(sys.argv[2]) if len(sys.argv) > 2 else 8080
    bind = sys.argv[3] if len(sys.argv) > 3 else "127.0.0.1"
    server = http.server.ThreadingHTTPServer(
        (bind, port),
        lambda *args, **kwargs: http.server.SimpleHTTPRequestHandler(
            *args, directory=directory, **kwargs
        ),
    )
    print(f"serving {directory} on {bind}:{port}", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()

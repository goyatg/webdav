#!/usr/bin/env python3
"""Health probe for the Plume deploy gate.

Auth is required, so an anonymous GET / answers 401. Any response below 500
proves WsgiDAV is serving, not merely that the port is open.
"""
import sys
import urllib.error
import urllib.request

URL = "http://127.0.0.1:8889/"

try:
    urllib.request.urlopen(URL, timeout=3)
except urllib.error.HTTPError as err:
    sys.exit(0 if err.code < 500 else 1)
except OSError:
    sys.exit(1)
sys.exit(0)

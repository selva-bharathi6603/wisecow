#!/usr/bin/env python3
"""Report whether an application is UP or DOWN from its HTTP status code."""
import argparse
import http.client
import ssl
import sys
import time
import urllib.error
import urllib.request
from datetime import datetime


def check(url, timeout, context):
    try:
        with urllib.request.urlopen(url, timeout=timeout, context=context) as resp:
            return 200 <= resp.status < 400, f"HTTP {resp.status}"
    except urllib.error.HTTPError as err:
        return False, f"HTTP {err.code}"
    except (OSError, http.client.HTTPException) as err:
        return False, f"no response ({err})"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("url")
    parser.add_argument("--timeout", type=float, default=5)
    parser.add_argument("--retries", type=int, default=3)
    parser.add_argument("--cafile", help="CA or self-signed certificate to trust")
    args = parser.parse_args()

    context = ssl.create_default_context(cafile=args.cafile)
    up, detail = False, "not checked"
    for attempt in range(1, args.retries + 1):
        up, detail = check(args.url, args.timeout, context)
        if up or attempt == args.retries:
            break
        time.sleep(2)

    state = "UP" if up else "DOWN"
    print(f"{datetime.now():%F %T} {state} {args.url} - {detail}")
    sys.exit(0 if up else 1)


if __name__ == "__main__":
    main()

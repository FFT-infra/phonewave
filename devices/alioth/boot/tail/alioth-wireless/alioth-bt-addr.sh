#!/bin/bash
set -euo pipefail

[ -s /run/alioth-bt-mac ] || exit 0
MAC=$(tr -d '[:space:]' </run/alioth-bt-mac)
[ -n "$MAC" ] || exit 0

for _ in $(seq 1 30); do
    if btmgmt --index 0 info >/dev/null 2>&1; then
        break
    fi
    sleep 0.5
done

btmgmt --index 0 info >/dev/null 2>&1 || exit 0
CUR=$(btmgmt --index 0 info | sed -nE 's/^[[:space:]]*addr ([0-9a-fA-F:]{17}).*/\1/p' | head -n1 | tr '[:upper:]' '[:lower:]' || true)
if [ "$CUR" = "$MAC" ]; then
    exit 0
fi

btmgmt --index 0 power off >/dev/null 2>&1 || true
if ! btmgmt --index 0 public-addr "$MAC" >/dev/null 2>&1; then
    btmgmt --index 0 static-addr "$MAC" >/dev/null 2>&1 || true
fi
btmgmt --index 0 power on >/dev/null 2>&1 || true

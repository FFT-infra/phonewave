#!/bin/sh
set -eu

STATE_DIR=/var/lib/alioth-rtc
OFFSET_FILE="$STATE_DIR/offset"
RTC_EPOCH=/sys/class/rtc/rtc0/since_epoch
MIN_EPOCH=1700000000

[ -r "$RTC_EPOCH" ] || exit 0

case "${1:-restore}" in
    restore)
        [ -r "$OFFSET_FILE" ] || exit 0
        offset=$(tr -d '[:space:]' <"$OFFSET_FILE" 2>/dev/null || true)
        case "$offset" in
            ''|*[!0-9-]*) exit 0 ;;
        esac
        rtc_sec=$(cat "$RTC_EPOCH")
        wall=$((rtc_sec + offset))
        now=$(date -u +%s)
        if [ "$wall" -gt "$MIN_EPOCH" ] && [ "$wall" -gt "$now" ]; then
            date -u -s "@$wall" >/dev/null
        fi
        ;;
    save)
        now=$(date -u +%s)
        [ "$now" -gt "$MIN_EPOCH" ] || exit 0
        rtc_sec=$(cat "$RTC_EPOCH")
        mkdir -p "$STATE_DIR"
        tmp="$OFFSET_FILE.tmp"
        printf '%s\n' "$((now - rtc_sec))" >"$tmp"
        mv "$tmp" "$OFFSET_FILE"
        ;;
    *)
        echo "usage: $0 {restore|save}" >&2
        exit 2
        ;;
esac

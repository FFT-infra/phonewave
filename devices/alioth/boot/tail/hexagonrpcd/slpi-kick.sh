#!/bin/sh
# If SLPI finished booting before hexagonrpcd opened /dev/fastrpc-sdsp,
# sensor drivers stay missing until SLPI restarts once. Check steinerctl
# and bounce the slpi remoteproc once if accel is still absent.
set -eu

sleep 4
if command -v steinerctl >/dev/null 2>&1; then
	if steinerctl list 2>/dev/null | grep -qE '^accel: [0-9]'; then
		echo "slpi-kick: accel already present, no restart needed"
		exit 0
	fi
fi

for p in /sys/class/remoteproc/remoteproc*; do
	[ -f "$p/name" ] || continue
	if [ "$(cat "$p/name")" = "slpi" ]; then
		echo "slpi-kick: accel absent after hexagonrpcd start; bouncing slpi ($p)"
		echo stop > "$p/state" || true
		sleep 1
		echo start > "$p/state"
		exit 0
	fi
done

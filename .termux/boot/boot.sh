#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
# non-login shell will not source it by default
# only LD_PRELOAD=libtermux-exec.so inject $PREFIX
# shellcheck source=/dev/null
. /data/data/com.termux/files/usr/etc/profile

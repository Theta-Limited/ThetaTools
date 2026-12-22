#!/usr/bin/env bash

# memstats.sh
# Collect OpenAthenaCore JVM and Linux process memory statistics.
#
# Usage:
#   ./memstats.sh
#   ./memstats.sh --gc
#   ./memstats.sh <pid> [--gc]
#
# For native memory tracking, start Java with:
#   -XX:NativeMemoryTracking=summary

usage()
{
    echo "Usage: $0 [pid] [--gc]"
}

PID=""
DO_GC=false
# JCMD="/usr/java/latest/bin/jcmd"
JCMD="/usr/bin/jcmd"

for arg in "$@"; do
    case "$arg" in
        --gc)
            DO_GC=true
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            if [[ ! "$arg" =~ ^[0-9]+$ || -n "$PID" ]]; then
                usage >&2
                exit 1
            fi
            PID="$arg"
            ;;
    esac
done

if ! command -v $JCMD >/dev/null 2>&1; then
    echo "Error: $JCMD not found in PATH" >&2
    exit 1
fi

# Find the OpenAthenaCore daemon, unless a PID was supplied.
if [[ -z "$PID" ]]; then
    if ! JVM_LIST=$($JCMD -l); then
        echo "Error: Unable to list Java processes" >&2
        exit 1
    fi

    mapfile -t MATCHES < <(printf '%s\n' "$JVM_LIST" | awk '
        $1 ~ /^[0-9]+$/ &&
        $0 ~ /[[:space:]\/]core-[^[:space:]\/]+\.jar([[:space:]]|$)/ &&
        $0 ~ /[[:space:]]daemon([[:space:]]|$)/ { print $1 }
    ')

    case "${#MATCHES[@]}" in
        0)
            echo "Error: No OpenAthenaCore daemon found." >&2
            echo "Run $JCMD -l or supply the PID explicitly." >&2
            exit 1
            ;;
        1)
            PID="${MATCHES[0]}"
            ;;
        *)
            echo "Error: Multiple OpenAthenaCore daemons found: ${MATCHES[*]}" >&2
            echo "Supply the desired PID explicitly." >&2
            exit 1
            ;;
    esac
fi

if [[ ! -d "/proc/$PID" ]]; then
    echo "Error: Nonexistent PID: $PID" >&2
    exit 1
fi

echo "=========================================="
echo "OpenAthenaCore Memory Statistics"
date
echo "PID: $PID"
echo "=========================================="

if [[ "$DO_GC" == true ]]; then
    echo
    echo "Requesting garbage collection..."
    $JCMD "$PID" GC.run || exit 1
    sleep 5
fi

echo
echo "=== Process Memory ==="
ps -p "$PID" -o pid,rss,vsz,nlwp,etime

echo
echo "=== Linux Memory Statistics ==="
grep -E '^(VmRSS|VmHWM|VmSize|RssAnon|RssFile|RssShmem|VmSwap|Threads):' \
    "/proc/$PID/status"

echo
echo "=== Java Version ==="
$JCMD "$PID" VM.version

echo
echo "=== JVM Flags ==="
$JCMD "$PID" VM.flags

echo
echo "=== Java Heap ==="
$JCMD "$PID" GC.heap_info

echo
echo "=== Native Memory ==="
$JCMD "$PID" VM.native_memory summary scale=KB

echo
echo "=========================================="
echo "End of Memory Statistics"
echo "=========================================="

#!/bin/bash
# test client that is single threaded

# get args

if [[ $# -ne 4 ]]; then
  echo "Usage: $0 <json-file> <host> <port> <iterations>"
  exit 1
fi

JSON_FILE=$1
HOST=$2
PORT=$3
ITERATIONS=$4

# Warm up the JVM and populate the DEM cache
WARMUP=250

echo "Performing $WARMUP warm-up queries..." >&2

for ((i=1; i<=WARMUP; i++)); do
    ./geolocate.sh "$JSON_FILE" "$HOST" "$PORT" > /dev/null
    RC=$?

    if [[ $RC -ne 0 ]]; then
        echo "ERROR: warm-up query $i failed" >&2
        exit $RC
    fi
done

echo "Starting $ITERATIONS measured queries..." >&2

# CSV header
echo "iteration,start_epoch_us,elapsed_us"

TOTAL_US=0

for ((i=1; i<=ITERATIONS; i++)); do

    START_US=${EPOCHREALTIME/./}

    ./geolocate.sh "$JSON_FILE" "$HOST" "$PORT" > /dev/null
    RC=$?

    END_US=${EPOCHREALTIME/./}

    if [[ $RC -ne 0 ]]; then
        echo "ERROR: iteration $i failed" >&2
        exit $RC
    fi

    ELAPSED_US=$((END_US - START_US))
    TOTAL_US=$((TOTAL_US + ELAPSED_US))

    echo "$i,$START_US,$ELAPSED_US"
done

# Report summary to stderr to keep CSV clean
awk -v total="$TOTAL_US" -v n="$ITERATIONS" \
    'BEGIN {
        printf "Total request time: %.2f ms\n", total / 1000
        printf "Avg time: %.3f ms\n", total / n / 1000
    }' >&2

PREFIX="$1"

echo "Waiting for daemon to settle..."
sleep 30

# Startup memory
./memstats.sh | tee "${PREFIX}-idle.txt"

# Warm-up and measured queries
./sequential-load-test.sh \
    "$JSON_FILE" "$HOST" "$PORT" "$ITERATIONS" \
    | tee "${PREFIX}-latency.csv"

local RC=${PIPESTATUS[0]}
if [[ $RC -ne 0 ]]; then
    echo "Benchmark failed: $RC" >&2
    return "$RC"
fi

# Memory immediately following benchmark
./memstats.sh | tee "${PREFIX}-posttest.txt"

# Force garbage collection
./memstats.sh --gc | tee "${PREFIX}-posttest-gc.txt"

# Delayed memory reclamation
sleep 360

./memstats.sh | tee "${PREFIX}-posttest-gc-6min.txt"

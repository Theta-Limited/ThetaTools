PREFIX="$1"

sleep 30

# Startup memory
./memstats.sh | tee "${PREFIX}-idle.txt"

# Warm-up and measured queries
./sequential-load-test.sh \
    "$JSON_FILE" "$HOST" "$PORT" "$ITERATIONS" \
    > "${PREFIX}-latency.csv"

local RC=$?

if [[ $RC -ne 0 ]]; then
    echo "Benchmark failed: $RC" >&2
    return "$RC"
fi

# Memory immediately following benchmark
./memstats.sh | tee "${PREFIX}-posttest.txt"

# Force garbage collection
./memstats.sh --gc | tee "${PREFIX}-posttest-gc.txt"

#!/usr/bin/env bash
# FIFO N4 on the burst workload on the current llama.cpp build ($LLAMA_SERVER), Phase 1 config c6 exactly
# (arrival_rate 0, concurrency 4, -np 4, unified KV 32k, cache_ram 0, no mmap, seed 2), one run (user, 2026-12-02:
# "run FIFO burst on this llama build as well and compare with prev one"). Then SLO benchmark of Phase 1 FIFO N4 burst
# (old build b11780) vs this rerun vs unfixed E11b burst, and a headline table.
# Launch detached:
#   setsid nohup experiments/mem_admission/run_fifo_n4_burst_rebuilt.sh > results/mem_admission/run_fifo_n4_burst_rebuilt.log 2>&1 < /dev/null & disown
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${MODEL:?set MODEL}" "${LLAMA_SERVER:?set LLAMA_SERVER}"
PY=/opt/pytorch/bin/python3
R=results/mem_admission
FB=results/t4_full500_v1_part_b/t4_full500_v1_c6_n4_burst_ctx32k_seed2
N=full500_fifo_n4_burst_rebuilt
if [ ! -f "$R/$N/tasks.csv" ]; then
  echo "=== FIFO N4 burst (rebuilt binary) $(date -u)"
  $PY -W ignore -u - <<'PY'
from phase1.runner import RunConfig, execute
from harness.server import ServerConfig
execute(RunConfig(name="full500_fifo_n4_burst_rebuilt", trace="data/traces/agenttrace_full_500_seed2.jsonl",
                  n_tasks=500, arrival_rate=0.0, concurrency=4, delay_scale=1.0, cache_prompt=True, deadline_s=21600,
                  request_timeout_s=1800, scheduler="request", require_kv_metrics=True, seed=2,
                  server=ServerConfig(ctx=32768, parallel=4, kv_unified=True, cache_ram=0, mmap=False)),
        group="mem_admission")
PY
fi
echo "=== SLO benchmark $(date -u)"
$PY -W ignore -m experiments.mem_admission.slo_benchmark full500_v1 "$R/slo_bench_500_burst_fifo_rebuilt" \
  "FIFO N4 (Phase 1, old build)=$FB" "FIFO N4 (current build)=$R/$N" "E11b unfixed=$R/full500_e11b_burst"
$PY -W ignore -m experiments.mem_admission.compare_e13 "$R/burst_fifo_rebuilt_compare.md" \
  "FIFO N4 burst (Phase 1, old build)=$FB" "FIFO N4 burst (current build)=$R/$N" "E11b unfixed burst=$R/full500_e11b_burst" || true
echo "=== done $(date -u)"

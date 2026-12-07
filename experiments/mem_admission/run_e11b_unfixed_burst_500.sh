#!/usr/bin/env bash
# Unfixed E11b (scheduler_e11b_unfixed.py, no stale-cell guard fix) on the Phase 1 burst workload (all 500 tasks at
# t = 0), seed 2, E11b flags unchanged, one run (user, 2026-12-02). Queued: waits until no scheduler is running (the
# fix v2 Poisson 10 s run), so the two never share the GPU. Then SLO benchmark vs Phase 1 FIFO N4 burst (c6).
# Launch detached:
#   setsid nohup experiments/mem_admission/run_e11b_unfixed_burst_500.sh > results/mem_admission/run_e11b_unfixed_burst_500.log 2>&1 < /dev/null & disown
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${MODEL:?set MODEL}" "${LLAMA_SERVER:?set LLAMA_SERVER}"
PY=/opt/pytorch/bin/python3
R=results/mem_admission
FB=results/t4_full500_v1_part_b/t4_full500_v1_c6_n4_burst_ctx32k_seed2
N=full500_e11b_burst
echo "=== waiting for running scheduler/llama-server to exit $(date -u)"
while pgrep -f "experiments.mem_admission.scheduler" >/dev/null || pgrep -f "llama-server-kv" >/dev/null; do sleep 30; done
if [ ! -f "$R/$N/meta.json" ]; then
  echo "=== unfixed E11b $N $(date -u)"
  $PY -W ignore -u -m experiments.mem_admission.scheduler_e11b_unfixed --name $N \
    --trace data/traces/agenttrace_full_500_seed2.jsonl --n-tasks 500 --rate 0 \
    --cap 2048 --reserve cap --order online_gbm --slot-reuse --slot-order own_first
fi
echo "=== SLO benchmark $(date -u)"
$PY -W ignore -m experiments.mem_admission.slo_benchmark full500_v1 "$R/slo_bench_500_burst" \
  "FIFO N4 (Phase 1)=$FB" "E11b unfixed=$R/$N"
echo "=== done $(date -u)"

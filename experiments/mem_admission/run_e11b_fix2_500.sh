#!/usr/bin/env bash
# E11b with guard fix v2 (a reused slot's stale cells count until the request's first generated token; user,
# 2026-12-01) at Poisson 5 s (rate 0.2) and Poisson 10 s (rate 0.1), 500 tasks, same trace / order / seed 2 as Phase 1,
# E11b flags unchanged, one run each. v1 (stale until the request returned) is the reference that cost ~4% throughput.
# SLO benchmark per workload: Phase 1 FIFO (P5: N4 c2, P10: N1 c1), unfixed E11b, fix v1 (P5 only), fix v2.
# Launch detached:
#   setsid nohup experiments/mem_admission/run_e11b_fix2_500.sh > results/mem_admission/run_e11b_fix2_500.log 2>&1 < /dev/null & disown
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${MODEL:?set MODEL}" "${LLAMA_SERVER:?set LLAMA_SERVER}"
PY=/opt/pytorch/bin/python3
R=results/mem_admission
TRACE=data/traces/agenttrace_full_500_seed2.jsonl
F5=results/t4_full500_v1_part_a/t4_full500_v1_c2_n4_poisson5s_ctx32k_seed2
F10=results/t4_full500_v1_part_a/t4_full500_v1_c1_n1_poisson10s_ctx32k_seed2
e11b() {   # $1 name, $2 rate; identical flags to run_e11b_full500.sh
  [ -f "$R/$1/meta.json" ] && return 0
  echo "=== E11b (guard fix v2) $1 $(date -u)"
  $PY -W ignore -u -m experiments.mem_admission.scheduler --name "$1" --trace $TRACE \
    --n-tasks 500 --rate "$2" --cap 2048 --reserve cap --order online_gbm --slot-reuse --slot-order own_first
}
P5=full500_e11bfix2_poisson5; P10=full500_e11bfix2_poisson10
e11b $P5 0.2; e11b $P10 0.1
echo "=== SLO benchmarks $(date -u)"
$PY -W ignore -m experiments.mem_admission.slo_benchmark full500_v1 "$R/slo_bench_500_fix2_poisson5" \
  "FIFO N4 (Phase 1)=$F5" "E11b unfixed=$R/full500_e11b_cap2048_gbm_slotreuse_ownfirst" \
  "E11b fix v1=$R/full500_e11bfix_poisson5" "E11b fix v2=$R/$P5"
$PY -W ignore -m experiments.mem_admission.slo_benchmark full500_v1 "$R/slo_bench_500_fix2_poisson10" \
  "FIFO N1 (Phase 1)=$F10" "E11b unfixed=$R/full500_e11b_poisson10" "E11b fix v2=$R/$P10"
$PY -W ignore -m experiments.mem_admission.compare_e13 "$R/e11b_fix2_500_compare.md" \
  "FIFO N4 P5 (Phase 1)=$F5" "E11b unfixed P5=$R/full500_e11b_cap2048_gbm_slotreuse_ownfirst" \
  "E11b fix v1 P5=$R/full500_e11bfix_poisson5" "E11b fix v2 P5=$R/$P5" \
  "FIFO N1 P10 (Phase 1)=$F10" "E11b unfixed P10=$R/full500_e11b_poisson10" "E11b fix v2 P10=$R/$P10" || true
echo "=== done $(date -u)"

#!/usr/bin/env bash
# E11b with the guard fix (stale cells of a reused slot counted until overwritten; user, 2026-12-01) on three Phase 1
# workloads, 500 tasks, same trace / order / seed 2 as Phase 1: Poisson mean gap 5 s (rate 0.2), Poisson 10 s (0.1)
# and burst (all at t = 0). One run each, E11b flags unchanged. Then one SLO benchmark per workload against the
# Phase 1 FIFO run on that workload (P5: FIFO N4 c2, P10: FIFO N1 c1, burst: FIFO N4 c6) and the unfixed E11b run where
# one exists (P5: full500_e11b_cap2048_gbm_slotreuse_ownfirst, P10: full500_e11b_poisson10), and a headline table.
# Launch detached:
#   setsid nohup experiments/mem_admission/run_e11b_fix_workloads_500.sh > results/mem_admission/run_e11b_fix_workloads_500.log 2>&1 < /dev/null & disown
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${MODEL:?set MODEL}" "${LLAMA_SERVER:?set LLAMA_SERVER}"
PY=/opt/pytorch/bin/python3
R=results/mem_admission
TRACE=data/traces/agenttrace_full_500_seed2.jsonl
P1A=results/t4_full500_v1_part_a; P1B=results/t4_full500_v1_part_b
F5=$P1A/t4_full500_v1_c2_n4_poisson5s_ctx32k_seed2
F10=$P1A/t4_full500_v1_c1_n1_poisson10s_ctx32k_seed2
FB=$P1B/t4_full500_v1_c6_n4_burst_ctx32k_seed2
e11b() {   # $1 name, $2 rate; identical flags to run_e11b_full500.sh
  [ -f "$R/$1/meta.json" ] && return 0
  echo "=== E11b (guard fix) $1 $(date -u)"
  $PY -W ignore -u -m experiments.mem_admission.scheduler --name "$1" --trace $TRACE \
    --n-tasks 500 --rate "$2" --cap 2048 --reserve cap --order online_gbm --slot-reuse --slot-order own_first
}
P5=full500_e11bfix_poisson5; P10=full500_e11bfix_poisson10; B=full500_e11bfix_burst
e11b $P5 0.2; e11b $P10 0.1; e11b $B 0
echo "=== SLO benchmarks $(date -u)"
$PY -W ignore -m experiments.mem_admission.slo_benchmark full500_v1 "$R/slo_bench_500_fix_poisson5" \
  "FIFO N4 (Phase 1)=$F5" "E11b unfixed=$R/full500_e11b_cap2048_gbm_slotreuse_ownfirst" "E11b fixed=$R/$P5"
$PY -W ignore -m experiments.mem_admission.slo_benchmark full500_v1 "$R/slo_bench_500_fix_poisson10" \
  "FIFO N1 (Phase 1)=$F10" "E11b unfixed=$R/full500_e11b_poisson10" "E11b fixed=$R/$P10"
$PY -W ignore -m experiments.mem_admission.slo_benchmark full500_v1 "$R/slo_bench_500_fix_burst" \
  "FIFO N4 (Phase 1)=$FB" "E11b fixed=$R/$B"
$PY -W ignore -m experiments.mem_admission.compare_e13 "$R/e11b_fix_workloads_500_compare.md" \
  "FIFO N4 P5 (Phase 1)=$F5" "E11b fixed P5=$R/$P5" \
  "FIFO N1 P10 (Phase 1)=$F10" "E11b fixed P10=$R/$P10" \
  "FIFO N4 burst (Phase 1)=$FB" "E11b fixed burst=$R/$B" || true
echo "=== done $(date -u)"

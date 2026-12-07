#!/usr/bin/env bash
# E11b on two more Phase 1 workloads, 500 tasks (user, 2026-12-01): Poisson mean gap 10 s (rate 0.1) and burst (all
# 500 tasks at t = 0). Same trace, task order and seed 2 as Phase 1 (make_workload = phase1 offsets). One run each.
# Compared against the existing Phase 1 runs on the same workloads (user: run only E11b): FIFO N1 at Poisson 10 s (c1)
# and FIFO N4 at burst (c6), both on the old binary. Then the SLO benchmark per workload (solo base full500_v1 is
# load-independent) and a headline table. Launch detached:
#   setsid nohup experiments/mem_admission/run_workloads_500.sh > results/mem_admission/run_workloads_500.log 2>&1 < /dev/null & disown
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${MODEL:?set MODEL}" "${LLAMA_SERVER:?set LLAMA_SERVER}"
PY=/opt/pytorch/bin/python3
R=results/mem_admission
TRACE=data/traces/agenttrace_full_500_seed2.jsonl
P1A=results/t4_full500_v1_part_a; P1B=results/t4_full500_v1_part_b
e11b() {   # $1 name, $2 rate; identical flags to run_e11b_full500.sh
  [ -f "$R/$1/meta.json" ] && return 0
  echo "=== E11b $1 $(date -u)"
  $PY -W ignore -u -m experiments.mem_admission.scheduler --name "$1" --trace $TRACE \
    --n-tasks 500 --rate "$2" --cap 2048 --reserve cap --order online_gbm --slot-reuse --slot-order own_first
}
P10E=full500_e11b_poisson10; BE=full500_e11b_burst
e11b $P10E 0.1; e11b $BE 0
echo "=== SLO benchmarks $(date -u)"
$PY -W ignore -m experiments.mem_admission.slo_benchmark full500_v1 "$R/slo_bench_500_poisson10" \
  "FIFO N1 (Phase 1)=$P1A/t4_full500_v1_c1_n1_poisson10s_ctx32k_seed2" "E11b=$R/$P10E"
$PY -W ignore -m experiments.mem_admission.slo_benchmark full500_v1 "$R/slo_bench_500_burst" \
  "FIFO N4 (Phase 1)=$P1B/t4_full500_v1_c6_n4_burst_ctx32k_seed2" "E11b=$R/$BE"
$PY -W ignore -m experiments.mem_admission.compare_e13 "$R/workloads_500_compare.md" \
  "FIFO N1 P10 (Phase 1)=$P1A/t4_full500_v1_c1_n1_poisson10s_ctx32k_seed2" "E11b P10=$R/$P10E" \
  "FIFO N4 burst (Phase 1)=$P1B/t4_full500_v1_c6_n4_burst_ctx32k_seed2" "E11b burst=$R/$BE" || true
echo "=== done $(date -u)"

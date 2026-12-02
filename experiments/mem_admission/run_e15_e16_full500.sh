#!/usr/bin/env bash
# Experiments 15 and 16 on the 500-task set, one after the other (user, 2026-12-01), one run each, same trace / seed /
# arrivals as the SLO benchmark (section 34):
#   E15 = E11b with --order hrrn (highest response ratio (wait + p) / p first; starvation fix)
#   E16 = E11b with --swap-min 2048 (guard saves evicted live histories >= 2,048 cells to host RAM, restores on return)
# Each changes one thing relative to E11b, so each is compared against E11b (3 runs) separately.
# Then the SLO benchmark with FIFO N4 (3), E11b (3), E14, E15, E16, and the headline table. Launch detached:
#   setsid nohup experiments/mem_admission/run_e15_e16_full500.sh > results/mem_admission/run_e15_e16_full500.log 2>&1 < /dev/null & disown
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${MODEL:?set MODEL}" "${LLAMA_SERVER:?set LLAMA_SERVER}"
PY=/opt/pytorch/bin/python3
R=results/mem_admission
TRACE=data/traces/agenttrace_full_500_seed2.jsonl
E15=full500_e15_cap2048_hrrn_slotreuse_ownfirst
E16=full500_e16_cap2048_gbm_slotreuse_ownfirst_swap2048
echo "=== E15 (E11b + HRRN order) $(date -u)"
[ -f "$R/$E15/meta.json" ] || \
  $PY -W ignore -u -m experiments.mem_admission.scheduler --name "$E15" --trace $TRACE \
    --n-tasks 500 --rate 0.2 --cap 2048 --reserve cap --order hrrn --slot-reuse --slot-order own_first
echo "=== E16 (E11b + swap >= 2048) $(date -u)"
[ -f "$R/$E16/meta.json" ] || \
  $PY -W ignore -u -m experiments.mem_admission.scheduler --name "$E16" --trace $TRACE \
    --n-tasks 500 --rate 0.2 --cap 2048 --reserve cap --order online_gbm --slot-reuse --slot-order own_first \
    --swap-min 2048 --swap-budget-gb 5
echo "=== SLO benchmark $(date -u)"
F="$R/full500_fifo_n4_rebuilt_r1,$R/full500_fifo_n4_rebuilt_r2,$R/full500_fifo_n4_rebuilt_r3"
E="$R/full500_e11b_cap2048_gbm_slotreuse_ownfirst,$R/full500_e11b_cap2048_gbm_slotreuse_ownfirst_r2,$R/full500_e11b_cap2048_gbm_slotreuse_ownfirst_r3"
$PY -W ignore -m experiments.mem_admission.slo_benchmark full500_v1 "$R/slo_bench_500_e15_e16" \
  "FIFO N4=$F" "E11b=$E" "E14 FCFS=$R/full500_e14_cap2048_fcfs_slotreuse_ownfirst" "E15 HRRN=$R/$E15" "E16 swap=$R/$E16"
$PY -W ignore -m experiments.mem_admission.compare_e13 "$R/e15_e16_full500_compare.md" \
  "FIFO N4=$R/full500_fifo_n4_rebuilt_r1" "E11b=$R/full500_e11b_cap2048_gbm_slotreuse_ownfirst" \
  "E14 FCFS=$R/full500_e14_cap2048_fcfs_slotreuse_ownfirst" "E15 HRRN=$R/$E15" "E16 swap=$R/$E16" || true
$PY -W ignore -m experiments.mem_admission.analyze_e11 "$E16" full500_e11b_cap2048_gbm_slotreuse_ownfirst e16_full500_analysis E16 E11b || true
echo "=== done $(date -u)"

#!/usr/bin/env bash
# Experiment 14, predictor ablation on the 500-task set (user, 2026-11-28): E11b flags with --order fcfs (new steps
# ordered by ready time, no online model). One run, same trace / seed / arrivals as the SLO benchmark (section 34).
# Then the SLO benchmark with three systems: FIFO N4 (3 runs), E11b (3 runs), E14 (1 run), against the existing
# solo base full500_v1, into results/mem_admission/slo_bench_500_e14/. Launch detached:
#   setsid nohup experiments/mem_admission/run_e14_full500.sh > results/mem_admission/run_e14_full500.log 2>&1 < /dev/null & disown
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${MODEL:?set MODEL}" "${LLAMA_SERVER:?set LLAMA_SERVER}"
PY=/opt/pytorch/bin/python3
R=results/mem_admission
name=full500_e14_cap2048_fcfs_slotreuse_ownfirst
echo "=== E14 (E11b with FCFS order) $(date -u)"
[ -f "$R/$name/meta.json" ] || \
  $PY -W ignore -u -m experiments.mem_admission.scheduler --name "$name" --trace data/traces/agenttrace_full_500_seed2.jsonl \
    --n-tasks 500 --rate 0.2 --cap 2048 --reserve cap --order fcfs --slot-reuse --slot-order own_first
echo "=== SLO benchmark $(date -u)"
F="$R/full500_fifo_n4_rebuilt_r1,$R/full500_fifo_n4_rebuilt_r2,$R/full500_fifo_n4_rebuilt_r3"
E="$R/full500_e11b_cap2048_gbm_slotreuse_ownfirst,$R/full500_e11b_cap2048_gbm_slotreuse_ownfirst_r2,$R/full500_e11b_cap2048_gbm_slotreuse_ownfirst_r3"
$PY -W ignore -m experiments.mem_admission.slo_benchmark full500_v1 "$R/slo_bench_500_e14" \
  "FIFO N4=$F" "E11b=$E" "E14 FCFS=$R/$name"
$PY -W ignore -m experiments.mem_admission.compare_e13 "$R/e14_full500_compare.md" \
  "FIFO N4=$R/full500_fifo_n4_rebuilt_r1" "E11b=$R/full500_e11b_cap2048_gbm_slotreuse_ownfirst" "E14 FCFS=$R/$name" || true
echo "=== done $(date -u)"

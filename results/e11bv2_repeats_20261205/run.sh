#!/bin/bash
set -uo pipefail
repo=$1
server=$2
shift 2
cd "$repo" || exit 1
export MODEL="$HOME/Qwen3-0.6B-Q8_0.gguf" LLAMA_SERVER="$server"
trace=data/traces/agenttrace_full_500_seed2.jsonl
logdir=$PWD/results/e11bv2_repeats_20261205
mkdir -p "$logdir"
exec 9>"$logdir/supervisor.lock"
flock -n 9 || exit 1
date -Is
hostname
"$LLAMA_SERVER" --version
sha256sum "$MODEL" "$trace" experiments/mem_admission/scheduler.py "$LLAMA_SERVER" "$(dirname "$(readlink -f "$LLAMA_SERVER")")/libggml-cuda.so"
printf 'host_type='
tok=$(curl -fsS -m 2 -X PUT http://169.254.169.254/latest/api/token -H 'X-aws-ec2-metadata-token-ttl-seconds: 60')
if [ -n "$tok" ]; then curl -fsS -m 2 -H "X-aws-ec2-metadata-token: $tok" http://169.254.169.254/latest/meta-data/instance-type; fi
printf '\n'
status=0
for spec in "$@"; do
    name=${spec%:*}
    rate=${spec##*:}
    out="$PWD/results/mem_admission/$name"
    if [ -e "$out" ]; then printf '%s\t%s\toutput_exists\n' "$(date -Is)" "$name" | tee -a "$logdir/status.tsv"; status=1; continue; fi
    printf '%s\t%s\tstarting\n' "$(date -Is)" "$name" | tee -a "$logdir/status.tsv"
    if /opt/pytorch/bin/python3 -u -m experiments.mem_admission.scheduler --name "$name" --trace "$trace" --n-tasks 500 --rate "$rate" --cap 2048 --reserve cap --order online_gbm --slot-reuse --slot-order own_first >"$logdir/$name.log" 2>&1; then
        printf '%s\t%s\tcompleted\n' "$(date -Is)" "$name" | tee -a "$logdir/status.tsv"
    else
        rc=$?
        printf '%s\t%s\tfailed:%s\n' "$(date -Is)" "$name" "$rc" | tee -a "$logdir/status.tsv"
        status=1
        break
    fi
done
printf '%s\tsuite\texit:%s\n' "$(date -Is)" "$status" | tee -a "$logdir/status.tsv"
exit "$status"

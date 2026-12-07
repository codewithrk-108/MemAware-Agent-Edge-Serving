# December 5–6 E11b v2 repeats

These 13 runs use scheduler commit `0e7112861208962cf7c52fd0477655f23294971f` and llama.cpp b11780
(`1242be6`, build 0) on two EC2 `g4dn.xlarge` instances with Tesla T4 GPUs.

| Workload | New runs in `results/mem_admission/` | Existing v2 run |
|---|---|---|
| Poisson-5 s | `full500_e11bv2_p5_r2` through `r5` | `full500_e11bfix2_poisson5` |
| Poisson-10 s | `full500_e11bv2_p10_r2` through `r5` | `full500_e11bfix2_poisson10` |
| Burst | `full500_e11bv2_burst_r1` through `r5` | — |

Each run replays the same 500 tasks from `data/traces/agenttrace_full_500_seed2.jsonl` with seed 2.
The arrival rates are 0.2, 0.1, and 0 tasks/s, respectively. The scheduler uses a 2,048-token per-chunk
reservation, online length ranking, and own-first slot reuse. Each of the 13 new runs completed 500/500
tasks without a request failure, KV-context error, or timeout.

The run directories contain the original task and request traces, scheduler events, memory measurements,
and summary metadata. The `poisson/` and `burst/` folders here contain each instance's launch provenance
and supervisor status. The provenance records the model, workload, scheduler, and runtime hashes. The
preserved `run.sh` is the supervisor used on both instances.

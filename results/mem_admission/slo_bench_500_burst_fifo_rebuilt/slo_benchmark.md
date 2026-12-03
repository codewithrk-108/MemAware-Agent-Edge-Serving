# SLO benchmark: FIFO N4 (Phase 1, old build) vs FIFO N4 (current build) vs E11b unfixed

Solo base: `results/solo_SLO/full500_v1` (retain mode), 500 tasks, reps per task: 3–3; solo latency p50 15.7 s, max 135.1 s; median rep-to-rep std 0.51% of the mean.

Runs: FIFO N4 (Phase 1, old build): 1 (results/t4_full500_v1_part_b/t4_full500_v1_c6_n4_burst_ctx32k_seed2); FIFO N4 (current build): 1 (results/mem_admission/full500_fifo_n4_burst_rebuilt); E11b unfixed: 1 (results/mem_admission/full500_e11b_burst)

Tasks scored (have a solo latency): 500.

## 1. Headline metrics (mean ± std over runs)

|                |   FIFO N4 (Phase 1, old build) |   FIFO N4 (current build) |   E11b unfixed |
|:---------------|-------------------------------:|--------------------------:|---------------:|
| completed      |                          476   |                     476   |          500   |
| tasks/min      |                            4.3 |                       4.1 |            3.8 |
| latency p50 s  |                         4241   |                    4427   |         2959   |
| latency p95 s  |                         6050   |                    6305   |         6961   |
| latency p99 s  |                         6470   |                    6742   |         7574   |
| latency mean s |                         3805   |                    3970   |         3234   |
| slowdown p50   |                          245.2 |                     255.8 |          122   |
| slowdown p90   |                          707.5 |                     740   |          566   |
| slowdown p95   |                         1578   |                    1650   |          912.7 |
| slowdown p99   |                          inf   |                     inf   |         1601   |
| SLO 2x met %   |                            0.2 |                       0   |            0   |
| SLO 5x met %   |                            0.8 |                       0.8 |            0.4 |
| SLO 10x met %  |                            1.8 |                       1.6 |            0.4 |
| SLO 20x met %  |                            2.4 |                       2.4 |            2   |
| SLO 50x met %  |                            7.2 |                       6.8 |           15.2 |
| SLO 100x met % |                           16.6 |                      16.2 |           42.8 |
| SLO 200x met % |                           41   |                      40.2 |           63   |
| SLO 500x met % |                           80.4 |                      78.2 |           87.6 |

## 2. Per task, averaged over runs: head-to-head

|                                                                  |   FIFO N4 (current build) |   E11b unfixed |
|:-----------------------------------------------------------------|--------------------------:|---------------:|
| tasks with lower mean slowdown than FIFO N4 (Phase 1, old build) |                    0      |     305        |
| higher                                                           |                  476      |     195        |
| equal (incl. both failed)                                        |                   24      |       0        |
| median ratio (system / ref), finite only                         |                    1.0434 |       0.706871 |
| tasks meeting 100x in all runs                                   |                   81      |     214        |
| FIFO N4 (Phase 1, old build) tasks meeting 100x in all runs      |                   83      |      83        |

## 3. Segregations (mean over runs; solo-length terciles at 11.5 s and 22.5 s)

### By class

|                  |   SLO 100x % · E11b unfixed |   SLO 100x % · FIFO N4 (Phase 1, old build) |   SLO 100x % · FIFO N4 (current build) |   SLO 200x % · E11b unfixed |   SLO 200x % · FIFO N4 (Phase 1, old build) |   SLO 200x % · FIFO N4 (current build) |   SLO 20x % · E11b unfixed |   SLO 20x % · FIFO N4 (Phase 1, old build) |   SLO 20x % · FIFO N4 (current build) |   SLO 50x % · E11b unfixed |   SLO 50x % · FIFO N4 (Phase 1, old build) |   SLO 50x % · FIFO N4 (current build) |   slowdown p50 · E11b unfixed |   slowdown p50 · FIFO N4 (Phase 1, old build) |   slowdown p50 · FIFO N4 (current build) |
|:-----------------|----------------------------:|--------------------------------------------:|---------------------------------------:|----------------------------:|--------------------------------------------:|---------------------------------------:|---------------------------:|-------------------------------------------:|--------------------------------------:|---------------------------:|-------------------------------------------:|--------------------------------------:|------------------------------:|----------------------------------------------:|-----------------------------------------:|
| ('mbpp', 350)    |                        24.3 |                                        23.4 |                                   22.9 |                        47.1 |                                        51.1 |                                   50   |                        1.1 |                                        3.4 |                                   3.4 |                        6.3 |                                       10.3 |                                   9.7 |                         210.6 |                                         191   |                                    199.7 |
| ('nl2bash', 150) |                        86   |                                         0.7 |                                    0.7 |                       100   |                                        17.3 |                                   17.3 |                        4   |                                        0   |                                   0   |                       36   |                                        0   |                                   0   |                          60.4 |                                         325.8 |                                    339.4 |

### By steps

|                   |   SLO 100x % · E11b unfixed |   SLO 100x % · FIFO N4 (Phase 1, old build) |   SLO 100x % · FIFO N4 (current build) |   SLO 200x % · E11b unfixed |   SLO 200x % · FIFO N4 (Phase 1, old build) |   SLO 200x % · FIFO N4 (current build) |   SLO 20x % · E11b unfixed |   SLO 20x % · FIFO N4 (Phase 1, old build) |   SLO 20x % · FIFO N4 (current build) |   SLO 50x % · E11b unfixed |   SLO 50x % · FIFO N4 (Phase 1, old build) |   SLO 50x % · FIFO N4 (current build) |   slowdown p50 · E11b unfixed |   slowdown p50 · FIFO N4 (Phase 1, old build) |   slowdown p50 · FIFO N4 (current build) |
|:------------------|----------------------------:|--------------------------------------------:|---------------------------------------:|----------------------------:|--------------------------------------------:|---------------------------------------:|---------------------------:|-------------------------------------------:|--------------------------------------:|---------------------------:|-------------------------------------------:|--------------------------------------:|------------------------------:|----------------------------------------------:|-----------------------------------------:|
| ('1 step', 165)   |                        11.5 |                                        38.2 |                                   37.6 |                        30.3 |                                        65.5 |                                   64.2 |                        1.8 |                                        7.3 |                                   7.3 |                        6.7 |                                       19.4 |                                  18.2 |                         320.5 |                                         138.5 |                                    144.9 |
| ('2 steps', 230)  |                        52.6 |                                         5.2 |                                    4.8 |                        75.2 |                                        24.3 |                                   23.9 |                        2.2 |                                        0   |                                   0   |                       17   |                                        1.3 |                                   1.3 |                          94.4 |                                         328.7 |                                    342.6 |
| ('3+ steps', 105) |                        70.5 |                                         7.6 |                                    7.6 |                        87.6 |                                        39   |                                   38.1 |                        1.9 |                                        0   |                                   0   |                       24.8 |                                        1   |                                   1   |                          71.3 |                                         231.6 |                                    241.3 |

### By solo length

|                 |   SLO 100x % · E11b unfixed |   SLO 100x % · FIFO N4 (Phase 1, old build) |   SLO 100x % · FIFO N4 (current build) |   SLO 200x % · E11b unfixed |   SLO 200x % · FIFO N4 (Phase 1, old build) |   SLO 200x % · FIFO N4 (current build) |   SLO 20x % · E11b unfixed |   SLO 20x % · FIFO N4 (Phase 1, old build) |   SLO 20x % · FIFO N4 (current build) |   SLO 50x % · E11b unfixed |   SLO 50x % · FIFO N4 (Phase 1, old build) |   SLO 50x % · FIFO N4 (current build) |   slowdown p50 · E11b unfixed |   slowdown p50 · FIFO N4 (Phase 1, old build) |   slowdown p50 · FIFO N4 (current build) |
|:----------------|----------------------------:|--------------------------------------------:|---------------------------------------:|----------------------------:|--------------------------------------------:|---------------------------------------:|---------------------------:|-------------------------------------------:|--------------------------------------:|---------------------------:|-------------------------------------------:|--------------------------------------:|------------------------------:|----------------------------------------------:|-----------------------------------------:|
| ('long', 167)   |                        63.5 |                                        28.7 |                                   28.1 |                        91   |                                        75.4 |                                   74.9 |                        2.4 |                                        4.2 |                                   4.2 |                       20.4 |                                       12   |                                  10.8 |                          80.2 |                                         140   |                                    146.1 |
| ('medium', 166) |                        34.9 |                                        16.3 |                                   15.7 |                        56   |                                        33.1 |                                   31.9 |                        1.2 |                                        1.2 |                                   1.2 |                       16.9 |                                        6.6 |                                   6.6 |                         176.4 |                                         248.9 |                                    259.4 |
| ('short', 167)  |                        29.9 |                                         4.8 |                                    4.8 |                        41.9 |                                        14.4 |                                   13.8 |                        2.4 |                                        1.8 |                                   1.8 |                        8.4 |                                        3   |                                   3   |                         301.4 |                                         486.1 |                                    506.9 |

### By arrival

|                      |   SLO 100x % · E11b unfixed |   SLO 100x % · FIFO N4 (Phase 1, old build) |   SLO 100x % · FIFO N4 (current build) |   SLO 200x % · E11b unfixed |   SLO 200x % · FIFO N4 (Phase 1, old build) |   SLO 200x % · FIFO N4 (current build) |   SLO 20x % · E11b unfixed |   SLO 20x % · FIFO N4 (Phase 1, old build) |   SLO 20x % · FIFO N4 (current build) |   SLO 50x % · E11b unfixed |   SLO 50x % · FIFO N4 (Phase 1, old build) |   SLO 50x % · FIFO N4 (current build) |   slowdown p50 · E11b unfixed |   slowdown p50 · FIFO N4 (Phase 1, old build) |   slowdown p50 · FIFO N4 (current build) |
|:---------------------|----------------------------:|--------------------------------------------:|---------------------------------------:|----------------------------:|--------------------------------------------:|---------------------------------------:|---------------------------:|-------------------------------------------:|--------------------------------------:|---------------------------:|-------------------------------------------:|--------------------------------------:|------------------------------:|----------------------------------------------:|-----------------------------------------:|
| ('first half', 250)  |                        43.2 |                                        26.4 |                                   25.6 |                        63.2 |                                        51.6 |                                   50.4 |                          2 |                                        4.8 |                                   4.8 |                       15.6 |                                       13.6 |                                  12.8 |                         116.8 |                                         190.5 |                                    198.5 |
| ('second half', 250) |                        42.4 |                                         6.8 |                                    6.8 |                        62.8 |                                        30.4 |                                   30   |                          2 |                                        0   |                                   0   |                       14.8 |                                        0.8 |                                   0.8 |                         123.5 |                                         285.5 |                                    297.6 |

## 4. Run-to-run spread

|                     | FIFO N4 (Phase 1, old build)   | FIFO N4 (current build)   | E11b unfixed   |
|:--------------------|:-------------------------------|:--------------------------|:---------------|
| tasks/min range     | 4.30–4.30                      | 4.13–4.13                 | 3.83–3.83      |
| latency p95 range s | 6,050–6,050                    | 6,305–6,305               | 6,961–6,961    |
| SLO 100x range %    | 16.6–16.6                      | 16.2–16.2                 | 42.8–42.8      |

# SLO benchmark: FIFO N4 (Phase 1) vs E11b unfixed

Solo base: `results/solo_SLO/full500_v1` (retain mode), 500 tasks, reps per task: 3–3; solo latency p50 15.7 s, max 135.1 s; median rep-to-rep std 0.51% of the mean.

Runs: FIFO N4 (Phase 1): 1 (results/t4_full500_v1_part_b/t4_full500_v1_c6_n4_burst_ctx32k_seed2); E11b unfixed: 1 (results/mem_admission/full500_e11b_burst)

Tasks scored (have a solo latency): 500.

## 1. Headline metrics (mean ± std over runs)

|                |   FIFO N4 (Phase 1) |   E11b unfixed |
|:---------------|--------------------:|---------------:|
| completed      |               476   |          500   |
| tasks/min      |                 4.3 |            3.8 |
| latency p50 s  |              4241   |         2959   |
| latency p95 s  |              6050   |         6961   |
| latency p99 s  |              6470   |         7574   |
| latency mean s |              3805   |         3234   |
| slowdown p50   |               245.2 |          122   |
| slowdown p90   |               707.5 |          566   |
| slowdown p95   |              1578   |          912.7 |
| slowdown p99   |               inf   |         1601   |
| SLO 2x met %   |                 0.2 |            0   |
| SLO 5x met %   |                 0.8 |            0.4 |
| SLO 10x met %  |                 1.8 |            0.4 |
| SLO 20x met %  |                 2.4 |            2   |
| SLO 50x met %  |                 7.2 |           15.2 |
| SLO 100x met % |                16.6 |           42.8 |
| SLO 200x met % |                41   |           63   |
| SLO 500x met % |                80.4 |           87.6 |

## 2. Per task, averaged over runs: head-to-head

|                                                       |   E11b unfixed |
|:------------------------------------------------------|---------------:|
| tasks with lower mean slowdown than FIFO N4 (Phase 1) |     305        |
| higher                                                |     195        |
| equal (incl. both failed)                             |       0        |
| median ratio (system / ref), finite only              |       0.706871 |
| tasks meeting 100x in all runs                        |     214        |
| FIFO N4 (Phase 1) tasks meeting 100x in all runs      |      83        |

## 3. Segregations (mean over runs; solo-length terciles at 11.5 s and 22.5 s)

### By class

|                  |   SLO 100x % · E11b unfixed |   SLO 100x % · FIFO N4 (Phase 1) |   SLO 200x % · E11b unfixed |   SLO 200x % · FIFO N4 (Phase 1) |   SLO 20x % · E11b unfixed |   SLO 20x % · FIFO N4 (Phase 1) |   SLO 50x % · E11b unfixed |   SLO 50x % · FIFO N4 (Phase 1) |   slowdown p50 · E11b unfixed |   slowdown p50 · FIFO N4 (Phase 1) |
|:-----------------|----------------------------:|---------------------------------:|----------------------------:|---------------------------------:|---------------------------:|--------------------------------:|---------------------------:|--------------------------------:|------------------------------:|-----------------------------------:|
| ('mbpp', 350)    |                        24.3 |                             23.4 |                        47.1 |                             51.1 |                        1.1 |                             3.4 |                        6.3 |                            10.3 |                         210.6 |                              191   |
| ('nl2bash', 150) |                        86   |                              0.7 |                       100   |                             17.3 |                        4   |                             0   |                       36   |                             0   |                          60.4 |                              325.8 |

### By steps

|                   |   SLO 100x % · E11b unfixed |   SLO 100x % · FIFO N4 (Phase 1) |   SLO 200x % · E11b unfixed |   SLO 200x % · FIFO N4 (Phase 1) |   SLO 20x % · E11b unfixed |   SLO 20x % · FIFO N4 (Phase 1) |   SLO 50x % · E11b unfixed |   SLO 50x % · FIFO N4 (Phase 1) |   slowdown p50 · E11b unfixed |   slowdown p50 · FIFO N4 (Phase 1) |
|:------------------|----------------------------:|---------------------------------:|----------------------------:|---------------------------------:|---------------------------:|--------------------------------:|---------------------------:|--------------------------------:|------------------------------:|-----------------------------------:|
| ('1 step', 165)   |                        11.5 |                             38.2 |                        30.3 |                             65.5 |                        1.8 |                             7.3 |                        6.7 |                            19.4 |                         320.5 |                              138.5 |
| ('2 steps', 230)  |                        52.6 |                              5.2 |                        75.2 |                             24.3 |                        2.2 |                             0   |                       17   |                             1.3 |                          94.4 |                              328.7 |
| ('3+ steps', 105) |                        70.5 |                              7.6 |                        87.6 |                             39   |                        1.9 |                             0   |                       24.8 |                             1   |                          71.3 |                              231.6 |

### By solo length

|                 |   SLO 100x % · E11b unfixed |   SLO 100x % · FIFO N4 (Phase 1) |   SLO 200x % · E11b unfixed |   SLO 200x % · FIFO N4 (Phase 1) |   SLO 20x % · E11b unfixed |   SLO 20x % · FIFO N4 (Phase 1) |   SLO 50x % · E11b unfixed |   SLO 50x % · FIFO N4 (Phase 1) |   slowdown p50 · E11b unfixed |   slowdown p50 · FIFO N4 (Phase 1) |
|:----------------|----------------------------:|---------------------------------:|----------------------------:|---------------------------------:|---------------------------:|--------------------------------:|---------------------------:|--------------------------------:|------------------------------:|-----------------------------------:|
| ('long', 167)   |                        63.5 |                             28.7 |                        91   |                             75.4 |                        2.4 |                             4.2 |                       20.4 |                            12   |                          80.2 |                              140   |
| ('medium', 166) |                        34.9 |                             16.3 |                        56   |                             33.1 |                        1.2 |                             1.2 |                       16.9 |                             6.6 |                         176.4 |                              248.9 |
| ('short', 167)  |                        29.9 |                              4.8 |                        41.9 |                             14.4 |                        2.4 |                             1.8 |                        8.4 |                             3   |                         301.4 |                              486.1 |

### By arrival

|                      |   SLO 100x % · E11b unfixed |   SLO 100x % · FIFO N4 (Phase 1) |   SLO 200x % · E11b unfixed |   SLO 200x % · FIFO N4 (Phase 1) |   SLO 20x % · E11b unfixed |   SLO 20x % · FIFO N4 (Phase 1) |   SLO 50x % · E11b unfixed |   SLO 50x % · FIFO N4 (Phase 1) |   slowdown p50 · E11b unfixed |   slowdown p50 · FIFO N4 (Phase 1) |
|:---------------------|----------------------------:|---------------------------------:|----------------------------:|---------------------------------:|---------------------------:|--------------------------------:|---------------------------:|--------------------------------:|------------------------------:|-----------------------------------:|
| ('first half', 250)  |                        43.2 |                             26.4 |                        63.2 |                             51.6 |                          2 |                             4.8 |                       15.6 |                            13.6 |                         116.8 |                              190.5 |
| ('second half', 250) |                        42.4 |                              6.8 |                        62.8 |                             30.4 |                          2 |                             0   |                       14.8 |                             0.8 |                         123.5 |                              285.5 |

## 4. Run-to-run spread

|                     | FIFO N4 (Phase 1)   | E11b unfixed   |
|:--------------------|:--------------------|:---------------|
| tasks/min range     | 4.30–4.30           | 3.83–3.83      |
| latency p95 range s | 6,050–6,050         | 6,961–6,961    |
| SLO 100x range %    | 16.6–16.6           | 42.8–42.8      |

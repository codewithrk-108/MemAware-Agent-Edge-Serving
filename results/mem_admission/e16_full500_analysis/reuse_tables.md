## Run comparison

|                          | E16 slot reuse   | E11b    |
|:-------------------------|:-----------------|:--------|
| completed                | 500/500          | 500/500 |
| prompt tokens            | 4569819          | 4569909 |
| computed                 | 1332285          | 2500809 |
| reused                   | 3237534          | 2069100 |
| reused %                 | 70.8             | 45.3    |
| p50 s                    | 1988.7           | 1603.8  |
| p95 s                    | 6428.3           | 5958.1  |
| p99 s                    | 7106.4           | 7002.9  |
| tasks/min                | 3.71             | 3.85    |
| TPOT p50 ms              | 27.2             | 26.4    |
| mean KV %                | 71.0             | 70.6    |
| llama.cpp purges         | 0                | 0       |
| leftover erases          | 593              | 608     |
| of which finished task's | 43               | 54      |
| deadlock discards        | 3                | 4       |

## Reuse by request type

| run            | request type   |   requests |   prompt tokens |   computed |   reused |   reused % |
|:---------------|:---------------|-----------:|----------------:|-----------:|---------:|-----------:|
| E16 slot reuse | continuation   |        332 |         1633665 |      60847 |  1572818 |       96.3 |
| E16 slot reuse | new after tool |        568 |         2354578 |     894459 |  1460119 |       62   |
| E16 slot reuse | new step 0     |        503 |          581576 |     376979 |   204597 |       35.2 |
| E11b           | continuation   |        331 |         1630575 |      57963 |  1572612 |       96.4 |
| E11b           | new after tool |        568 |         2354612 |    2053505 |   301107 |       12.8 |
| E11b           | new step 0     |        504 |          584722 |     389341 |   195381 |       33.4 |

## E16 reuse by slot choice (own = task's own previous slot, finished = a finished task's leftover, other = a live task's leftover, empty, cont = continuation in its own slot)

| kind     |   requests |   reused |   prompt |   reused_median |   predicted_median |   reused % |
|:---------|-----------:|---------:|---------:|----------------:|-------------------:|-----------:|
| cont     |        332 |  1572818 |  1633665 |            3259 |                  0 |       96.3 |
| empty    |        456 |        0 |   864405 |               0 |                  0 |        0   |
| finished |        306 |   321284 |   691716 |            1050 |               1050 |       46.4 |
| own      |         21 |    36823 |    38639 |            1642 |               1736 |       95.3 |
| swap     |        288 |  1306609 |  1341394 |            3838 |               1048 |       97.4 |

Predicted vs actual reused tokens (non-empty slots): median difference 2667, |diff| <= 1 token for 34.1% of 947 requests; actual < predicted by > 16 tokens for 4 requests (cache lost before use).

## E16: fate of a returning step's previous slot

|                             |   requests |
|:----------------------------|-----------:|
| reused its own slot         |         21 |
| slot taken by another task  |         47 |
| slot erased by memory guard |        500 |

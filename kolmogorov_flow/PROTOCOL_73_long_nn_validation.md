# Code 73 protocol: the NN snapshot model validated on run 3

Written and committed before the run. Same as Code 72 in every respect
except the model choice: the Code 71 rule restricted to NN rows (lowest
20-step holdout ratio at the largest span). From the committed Code 71
table that is rank 200, width 256, 50 iterations (holdout 0.967 at 20
steps, 0.813 at one step). Five seeds trained for exactly 50 L-BFGS
iterations on all of runs 1–2, ensemble averaged at each step. Run 3
origins, horizons, scoring and references as in Code 72. Run 4 is not read.

Gate for the untouched test: 20-step standard_Q on run 3 below persistence
(0.5106) and below the untrained repeat-and-refit rule (0.5061).

The untouched test (now Code 74) will be pre-registered after this run,
with the Code 72 linear model as its primary and this NN as a second
named method only if it passes this gate.

## Outcome (recorded after the run)

Run 2026-12-05 (`long_73/console.txt`). Rank 200, width 256, 50 iterations,
five-seed ensemble; 235 run-3 origins.

| method | Q at 1 | Q at 5 | Q at 10 | Q at 20 | origins beating persistence |
|---|---|---|---|---|---|
| NN snapshot model + refit | **0.0974** | **0.2444** | **0.3626** | **0.4694** | **195 / 235** |
| Linear model + refit (Code 72) | 0.1043 | 0.2564 | 0.3745 | 0.4866 | 186 / 235 |
| Repeat last + refit (untrained) | 0.1058 | 0.2631 | 0.3852 | 0.5061 | 128 / 235 |
| Persistence | 0.1049 | 0.2708 | 0.3881 | 0.5106 | – |
| Measured future operators | 0.0847 | 0.1562 | 0.2158 | 0.2792 | 235 / 235 |

**Gate passed.** The NN is below persistence at every horizon (8% at 20
steps, 7% at one step) and below the linear model at every horizon. As
stated before the run, the test (Code 74) keeps the linear model as its
primary and includes this NN as a second named method.

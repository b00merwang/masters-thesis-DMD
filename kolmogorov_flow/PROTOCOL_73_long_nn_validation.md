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

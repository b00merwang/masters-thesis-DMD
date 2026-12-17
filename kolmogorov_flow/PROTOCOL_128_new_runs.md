# Code 128 protocol: four new runs (a sealed test set and more training data)

Written and committed before the runs are launched.

## Why

1. Every run so far has been read by some experiment; run 5 is about to be used by Code 127. A final comparison
   needs data that no code has read while models were being chosen.
2. Code 126 found the random-feature model data-limited (half the data: +8-12% error), and data must be added
   for every model alike (fairness, below).

## Generation (real solver output, as Codes 70, 100, 106)

Same compiled random-phase binary and input files as run 4. Start states: Code 62 saves at steps 210000 (run 8),
240000 (run 9), 270000 (run 10), 300000 (run 11); steps 10000-180000 were used by runs 1-7. Four runs in parallel
in `drive_mirror/long_run_8` ... `long_run_11`. Stop at 5,251 saves (runs 8, 9) and 9,251 saves (runs 10, 11). The
first 250 saves (50 time units, about 15 Lyapunov times) of each run are discarded.

## Use, fixed now

- **Runs 8 and 9: sealed final test.** No code reads, plots or summarizes them beyond save count, file size and
  finiteness until a final-comparison protocol (Code 129) is committed with every model's code and settings frozen
  (git commit hash recorded in it). They are then scored exactly once.
- **Runs 10 and 11: extra training data**, available to every retrainable model in Code 129 alike.
- Runs 1-7 keep their roles; runs 3, 4, 6, 7 (and run 5 after Code 127) are development data.

## Fairness rules for Code 129 (fixed now, details in its protocol)

- Same training data (runs 1, 2, 10, 11), same POD basis, same scoring (Q_h against the full field, block
  bootstrap) for every model.
- Any improvement that is not specific to one model family (more data, input scaling, reprojection where it
  applies) is offered to every family; tuning budgets per family are reported.
- Baselines: persistence, climatology (training mean), global DMD, an analog (nearest-neighbour) forecaster, the
  snapshot NN, EDMD with NN, and random-feature EDMD (thesis and best versions).
- A model counts as "not bad" only if it also passes physical checks: it beats persistence and climatology at every
  horizon, its forecast energy spectrum and energy drift are reported against the truth, and a long free run stays
  on the attractor (mean energy and spectrum within a stated tolerance).

## Addendum (2026-12-17, before any run 8-11 data was read)

- **One job at a time.** At Brandon's request the four solver runs were paused (SIGSTOP) at about 30 saves each
  while Codes 127a and 127 run, and resume automatically (SIGCONT) when they finish. Pausing changes nothing in the
  solver's output.
- **Computational cost, reported for every finished model in Code 129** (requested by the advisor), measured on an
  otherwise idle Mac (no other job running): training wall-clock time, forecast time per 20-step forecast and per
  step, peak memory, number of stored parameters, and the asymptotic cost (training and per-step forecast, in terms
  of rank r, dictionary size N, number of snapshots n, and network sizes).

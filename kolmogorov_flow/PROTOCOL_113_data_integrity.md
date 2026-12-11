# PROTOCOL 113 — Data integrity: are the saved flow fields real solver output? (descriptive)

Registered 2026-12-11, before running. Prompted by reports of papers whose data were made with random-number generators.

**Question.** Does each saved Kolmogorov snapshot follow from the previous one under the Navier–Stokes solver?
Random or fabricated fields cannot pass this.

**Method.** For runs 1–5, five consecutive save pairs (k, k+1) spread evenly through each run. Read save k
(diablo_restart), prepare the state as diablo_verify does, advance 100 steps with the MATLAB port (diablo_step,
case1 settings, dt from the config; one save interval = 0.2 time units), and compare the vorticity with save k+1.

**Measures.** Relative L2 error of vorticity: ‖ω_stepped − ω_saved(k+1)‖ / ‖ω_saved(k+1)‖. Controls:
(a) persistence, ‖ω(k) − ω(k+1)‖ / ‖ω(k+1)‖; (b) a fake field with the same energy spectrum as save k+1 but
random Fourier phases (rng(113)), compared with save k+1.

**Pass rule (fixed now).** Integrity passes for a pair if the stepped error is below 1% of the persistence
error. If the MATLAB port and the Fortran build differ (single-precision constants are known), a small
mismatch is expected; it is reported as is.

**No model is trained or scored.** Run 5 raw fields are read for this check only (third read; no forecast scored).

## Part B (registered 2026-12-11 after Part A, before running Part B)
Part A's MATLAB port uses code0's deterministic forcing; the runs were written by the random-phase build
(diablo_randphase, documented in diablo_matlab/README.md), so Part A cannot match exactly. Part B uses the
binary that is stored in each run folder: for the same 25 pairs, copy save k to diablo.start, run 100 steps
(same input file, N_TIME_STEPS = 100, SAVE_FLOW_INT = 100) in a scratch folder, compare vorticity with save k+1.
The random-phase noise stream cannot be restarted at step k, so an exact match is not expected; the README
reports about 3e-4 for this situation. Same pass rule as Part A (below 1% of persistence).

## Outcome (2026-12-11)

**Part A (MATLAB port, deterministic forcing):** stepped error 2e-4 to 2.6e-2 (median about 8e-3), persistence 0.17–0.35,
fake same-spectrum field 1.0–1.8. Pre-registered rule (below 1% of persistence) passed for 3 of 25 pairs: **fails as written**.
Cause: the port implements code0's rescaling forcing; the runs were written with random-phase forcing (documented in
diablo_matlab/README.md, where the same port-vs-record gap of about 1e-2 per interval was found in Dec 2026).

**Part B (the Fortran binary stored in each run folder):** stepped error 1.0e-4 to 1.0e-3 (median about 3e-4) on all
25 pairs in runs 1–5, **25 of 25 pass**: 200–3,000 times smaller than persistence and 1,000–10,000 times smaller than a
same-spectrum random field. The residual is the documented size for a restarted random-phase forcing stream (3e-4).

**Conclusion:** every checked snapshot follows from the previous one under the Navier–Stokes solver that wrote it.
The flow data are solver output, not generated numbers.

## Every use of random numbers in the code (audit, 2026-12-11)
| Use | Where | Role |
|---|---|---|
| Forcing phase in the solver | diablo_randphase (Fortran) | physics model: random-phase forcing of the (2,2) mode, described in the thesis |
| Network initialisation and minibatch order | Codes 77, 90, 98, 103, 108 and earlier NN codes | standard training; fixed seeds, five-seed ensembles |
| Random-feature dictionary | Codes 109, 110, 111, 112 | the method itself (random weights W, b), fixed seeds |
| Block bootstrap of per-origin errors | Codes 100, 102, 103, 108, 109, 110 | confidence intervals only; resamples computed errors |
| Synthetic sensor noise, ensemble members | Codes 104–107 (data assimilation) | twin experiment, labelled as such; future work only, not in thesis results |
| Input-noise augmentation | Codes 64, 67 (early) | training regulariser; superseded models |
| Test fields | diablo_verify.m; Code 113 control | solver unit test; fake-field control |
| Toy-map initial points | koopman_toy_01 | worked example on a known map, labelled as such |
No reported table value is drawn from a random generator; plotted values hard-coded in Code 111 (ablation bars, cost bars)
are copies of protocol outcomes (Codes 87–110 and 94).

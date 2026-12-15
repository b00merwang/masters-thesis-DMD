# Synthetic-flow results and Kolmogorov Reynolds number (read 2026-12-14)

All synthetic test blocks: 59 steps (1.18 time units) after the training cutoff t = 4.82; relative field (or signal) error over the block.

| Flow | Operator NN (ensemble; seed mean) | Frozen DMD | Persistence | Measured future operators | Source |
|---|---|---|---|---|---|
| Scalar signal, w = 10 | 0.116 (seed mean; per-seed 0.107-0.120) | 0.295 | 0.721 | 0.119 | scalar_pulse Code 6 console (results_20261203_213713) |
| Scalar signal, w = 1 | 0.0039 (seed mean) | 0.283 | 0.721 | 4e-16 | Code 7 console |
| Pulsating flow, w = 1, r = 1 | 0.023 (seed mean 0.040; worst 0.086) | 0.446 | 1.302 | ~0 (exact) | pulsating_flow_06 results; NN from saved table, frozen DMD and persistence computed from saved arrays (2026-12-14) |
| Periodic kinematic flow, width 64 | 0.021 (seed mean 0.034; 5/5 beat persistence) | 2.07 | 0.369 | 0.082 | kinematic_flow Code 11, first run 2026-12-14 (fixed Code 10 models, no training) |
| Irrational kinematic flow (Code 19, 8 fresh origins) | history NN 1.50; state-input NN 0.227; snapshot NN + refit 0.077 | 7.82 | 0.528 | 0.061 | thesis Table 1 |

Caveat (all three periodic flows): the operator sequence repeats exactly each period (pulsating: |A_k - A_{k-100}| <= 3e-15; scalar:
period_error ~1e-15; kinematic Code 11: test forecast = replay from a training origin one period earlier, difference 4e-14). The NN
reproduces a sequence it has already seen; this is recall, not generalization. The irrational flow removes the repetition and the
operator forecasters fail there.

## Kolmogorov Reynolds number
rms velocity U = sqrt(<u^2 + w^2>) from the saved spectral coefficients (Parseval), 60 saves per run (after the first 250):
run 1 1.523, run 2 1.523, run 3 1.484, run 4 1.510, run 5 1.505; all runs U = 1.509 +- 0.106.
Re = U lambda_f / nu with lambda_f = 2 pi / |k_f| = 2.221 (k_f = (2,2)), nu = 1e-3: Re = 3,352 (snapshot range 2,451-4,135).
Domain-based Re = U 2 pi / nu = 9,481.

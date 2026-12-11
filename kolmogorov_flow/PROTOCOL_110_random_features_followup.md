# Code 110: random-feature EDMD follow-up (pre-registered, committed before the run)

Code 109 found 2000 untrained random features beat the learned one-step dictionary and land level with the learned
20-step model; its selected scale (0.5) was at the edge of the grid and the trend with N was still improving.
This pushes random features further with everything else unchanged (Code 109 model, normalisation, holdout, scoring).

Changes:
- sizes N in {2000, 5000, 8000} (8000 is the largest that fits the 8 GB Mac)
- scales in {0.1, 0.25, 0.5}, types tanh and random Fourier
- ridge-regularised DMD least squares K = A (G + lam * mean(diag G) I)^-1, G = Psi_X Psi_X', A = Psi_Y Psi_X',
  lam in {1e-6, 1e-4, 1e-3, 1e-2} (a smoke test on the run-2 holdout showed unregularised fits overfit at N = 8000)
- type, scale and lam chosen per N on the run-2 holdout (seeds 1-2); final models 5 seeds on all of runs 1-2;
  K stored in single precision for memory.
Not attempted: fitting K with a 20-step loss (a non-convex problem in up to 67 million parameters); stated as a limit.

Comparators on runs 3 and 4 (20-step standard_Q, block bootstrap as Code 103): learned 20-step Koopman model (Code 98)
and the 20-step snapshot NN (Code 103), persistence.
Decision (N = 8000 vs learned 20-step Koopman, both runs 3 and 4):
- "random beats learned": random better by > 1% with interval below 0 on both runs
- "learned beats random": learned better by > 1% with interval above 0 on both runs
- otherwise "tie". Comparisons with the NN and other sizes reported without rules.
Run 5 not used; runs 6-7 unread, not used. Smoke test (one N = 8000 fit, run-2 holdout only) checked timing (25 s per Gram).

## Outcome (2026-12-10, run once)
Selected on the holdout: N = 2000 tanh 0.5, ridge 1e-3 (0.8794); N = 5000 fourier 0.25, ridge 1e-6 (0.8716);
N = 8000 fourier 0.25, ridge 1e-6 (0.8675). Ridge 1e-6 is the smallest grid value (edge of the grid).

| 20-step standard_Q | Run 3 | Run 4 |
|---|---|---|
| Learned dictionary, 20-step loss (Code 98) | 0.4250 | 0.4866 |
| Snapshot NN, 20-step loss (Code 103) | 0.4246 | 0.4846 |
| Random features, N = 2000 | 0.4287 | 0.4851 |
| Random features, N = 5000 | 0.4145 | 0.4741 |
| Random features, N = 8000 | Inf | Inf |
| Persistence | 0.5106 | 0.5712 |

N = 5000 vs learned Koopman: -2.5% [-3.0, -1.9] (run 3), -2.6% [-3.3, -2.0] (run 4); vs NN: -2.4%, -2.2% (intervals below 0).
**Rule outcome (N = 8000): "learned 20-step Koopman model beats random features (N = 8000)"** -- but see below.

Post-hoc diagnosis (not part of the rule): the N = 8000 forecasts are non-finite at a few starting points because K was
stored in single precision (a memory workaround). Refitting seed 1 in double precision: largest |eigenvalue| 0.999999,
all 235 run-3 forecasts finite (20-step norm ratio median 0.40, max 0.54); the same K rounded to single gives 3 of 235
non-finite forecasts. ||K|| = 1.1e3 (strongly non-normal), which makes single-precision arithmetic fragile.
So the N = 8000 rule outcome reflects an implementation defect, not the model; it is recorded as run but not interpretable.
N = 5000 (also single precision, all finite) is the largest valid random-feature result.

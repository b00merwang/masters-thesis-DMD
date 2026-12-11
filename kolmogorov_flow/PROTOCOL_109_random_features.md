# Code 109: random-feature EDMD vs the learned dictionary (pre-registered, committed before the run)

Question: is learning the dictionary needed, or would random (untrained) nonlinear features of the state do as well?
This covers the kernel-EDMD / random-feature / reservoir family in one test.

Model: psi(u) = [u; phi(u)], u = (x - m0)./bs (Code 77/90 normalisation), phi = N random features:
- tanh: phi = tanh(W u + b), W ~ scale * N(0, 1/200), b ~ scale * N(0, 1)
- fourier (random Fourier features): phi = sqrt(2/N) cos(W u + b), W ~ scale * N(0, 1/200), b ~ U(0, 2 pi)
K = Psi_Y pinv(Psi_X), one-step DMD least squares on runs 1-2 (segments separate). Forecast by matrix powers
(KDL_oo), first 200 entries. Five random seeds per final model, forecasts averaged (as the learned models).
Sizes N in {200, 1000, 2000}. For each N, type x scale (scale in {0.5, 1, 2}) chosen on the run-2 holdout (last 1000
saves, fits on the rest, seeds 1-2) by pooled 20-step POD-space error / persistence.

Comparators: learned dictionary with one-step loss (Code 90, the like-for-like comparison: same one-step least-squares K)
and with 20-step loss (Code 98); persistence. Score: 20-step standard_Q (as Code 103) on runs 3 and 4.
Run 5 not used; runs 6-7 unread and incomplete, not used.

Decision (N = 2000 vs learned one-step, gain relative to learned, block bootstrap as Code 103, on both runs 3 and 4):
- "learning needed": random worse by > 1% with interval above 0 on both runs
- "random features better": random better by > 1% with interval below 0 on both runs
- otherwise "random features match the learned dictionary at N = 2000".
Sizes 200 and 1000 reported without rules. A smoke test (N = 2000, one seed, run-2 holdout only) checked the code.
Runs after Code 108 finishes (not in parallel).

## Outcome (2026-12-10, run once)
Selected on the holdout: N = 200 tanh 0.5; N = 1000 fourier 0.5; N = 2000 tanh 0.5 (scale 0.5 is the smallest value
of the grid, so the optimum may lie lower; not explored).

| 20-step standard_Q | Run 3 | Run 4 |
|---|---|---|
| Learned dictionary (200), one-step loss (Code 90) | 0.4404 | 0.4990 |
| Learned dictionary (200), 20-step loss (Code 98) | 0.4250 | 0.4866 |
| Random features, N = 200 | 0.4602 | 0.5193 |
| Random features, N = 1000 | 0.4370 | 0.4949 |
| Random features, N = 2000 | 0.4279 | 0.4860 |
| Persistence | 0.5106 | 0.5712 |

Random vs learned one-step (positive = random worse): N = 200 +4.5% / +4.1%; N = 1000 -0.8% / -0.8%;
N = 2000 -2.8% [-3.3, -2.2] / -2.6% [-3.2, -1.9].
**Decision: "random features better"** at N = 2000 than the learned one-step dictionary, on both runs.
Untrained random features with N = 2000 also land level with the learned 20-step model (0.428 vs 0.425; 0.486 vs 0.487;
no rule on this comparison). At equal size (200), learned features are about 4.5% better.
Reading: a nonlinear dictionary is what matters; learning makes it compact (200 learned ~ 1000 random), not more accurate.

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

# Code 125 protocol: do the new noise ideas make the forecast state more accurate?

Written and committed before `kolmogorov_flow_125_noise_ideas.m` is run. Goal (Brandon): forecast the flow's state
accurately and for longer. So every candidate is judged by the accuracy of its (ensemble-mean) state, over 8 time
units, not by probabilistic scores.

## Base model and candidates (no training)

Base: random-feature EDMD, rank 200, energy-weighted inputs, seeds 1-5, re-lifted at every step (Code 123 best).
Residual pools come from that seed's one-step training residuals e_j = u_{j+1} - [K psi(u_j)]_{1:r}.
Stochastic candidates have M = 20 members (member m uses seed 1 + mod(m-1, 5)); deterministic ones average the 5 seeds.

- **D**: deterministic re-lifted forecast (Code 123). Reference.
- **A(k)**, deterministic analog correction: u_{k+1} = [K psi(u_k)]_{1:r} + mean of the residuals of the k training
  states nearest to u_k; k in {20, 100}.
- **I(alpha)**, i.i.d. residual noise (Code 121/124 type): alpha in {1, 1.5}.
- **N(k)**, nearest-state residual noise (idea 1): add the residual of one of the k training states nearest to the
  member's current state, chosen at random; k in {20, 100}.
- **L(alpha)**, lifted-space noise (idea 2): add the lifted residual e_psi,j = psi_{j+1} - K psi_j to the lifted
  vector before stepping, i.e. state noise [K]_{1:r} e_psi,j, j random; alpha in {1, 1.5}.
Nearness: Euclidean distance between energy-weighted inputs (the inputs of the random features).
Idea 3 (truncation vs model noise) waits for Code 122.

## Scores

H = 40 saves (8 time units), and the curve to h = 80. Per-origin error Q40 of the (ensemble-mean) state: pooled
h = 1..40, with truncation, relative to the field. Also Q20, the error at each h, and the **useful horizon** h*:
the first h at which the pooled error at h reaches the error of predicting the training-mean state (climatology).
Origins: every 40 saves from save 51 on runs 3 and 4, every 20 saves on runs 6 and 7 (fewer saves), at least 80
saves before the end.

## Selection (runs 1-2 only)

Fits and pools on runs 1-2 without the last 1000 saves of run 2; origins every 20 saves in that hold-out. Within each
family (A, I, N, L) the variant with the lowest hold-out Q40 is chosen (ties within 1%: the earlier one listed).

## Test and decisions (runs 3, 4; fresh runs 6+7)

Final fits on all of runs 1-2. For each chosen family variant vs D, per-origin Q40, 95% block bootstrap (blocks of 5,
10,000 resamples, rng(1)):
- "helps": better by more than 1% with the interval below 0 on runs 3 and 4; "hurts": worse by more than 1% with the
  interval above 0 on both; otherwise "tie".
- Runs 6+7 pooled: "confirmed" if the interval lies entirely below 0.
Secondary (same rule): chosen N vs chosen I, and chosen L vs chosen I, i.e. is each idea better than plain noise.
Description only: h*, Q20, error curves, spread/skill and the correlation between spread and error across origins.
An idea is "worth doing" only if it helps vs D and is confirmed on runs 6+7.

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

## Outcome (recorded after the run, 2026-12-17)

Ran on the Mac in 100 minutes. Hold-out Q40: A(20) 0.440, A(100) 0.426, I(1) 0.417, I(1.5) 0.417, N(20) 0.435,
N(100) 0.420, L(1) 0.416, L(1.5) 0.422. Chosen: A(100), I(1), N(100), L(1).

**Decisions (pre-registered rule, per-origin Q40):**
- A(100) vs D: tie (run 3 +0.4%, run 4 +2.3%); runs 6+7 +0.2% [-2.0, +1.8], not confirmed. **Nearest-state correction: no gain.**
- I(1) vs D: helps (-1.3% [-1.8, -0.7], -3.4% [-5.7, -0.9]); runs 6+7 -1.4% [-2.0, -0.0], confirmed.
- N(100) vs D: tie (-0.7%, +0.6%); runs 6+7 -1.8% [-3.5, -0.5], confirmed (but the run 3/4 rule says tie).
- L(1) vs D: helps (-1.5% [-2.1, -0.8], -3.9% [-6.1, -0.9]); runs 6+7 -1.8% [-2.7, -0.3], confirmed.
- N(100) vs I(1): tie; not confirmed. L(1) vs I(1): tie (-0.2%, -0.6%); runs 6+7 -0.5% [-0.7, -0.2], confirmed.
So neither new idea beats plain noise by the rule; averaging a noisy ensemble gains 1-2% over the deterministic
forecast at 8 time units.

**Unplanned finding, which dominates everything else: the re-lifted model diverges at long range.** Pooled error at
h = 80 is 9e2 to 1e4 on run 3 and 5e5 to 8e5 on run 4; at h = 40 already 3.0-4.0 on run 4. Per origin, 3-4 of the
116 run-4 origins have Q40 > 1 for every model (none on runs 3, 6, 7 by h = 40). The run-4 Q40 means (0.91-1.10) and
the useful horizons are therefore driven by a few blow-ups, and the run-4 "helps" margins mostly reflect that the
ensemble mean damps them. Medians, for reference (not part of the rule): per-origin Q40 ratio to D on run 3: A 1.003,
I 0.988, N 0.995, L 0.991; run 4: 1.010, 0.990, 0.996, 0.989.

Useful horizon (pooled error reaching climatology, about 0.86): runs 3, 4 about 48-57 and 33-34 saves for all models,
both reduced by the blow-ups. Spread/skill at h = 40: 0.72-1.15 except run 4 (2.4, from the blow-ups); spread-error
correlation 0.2-0.5 on runs 3 and 6, 0.97-0.99 on run 4 (blow-ups), negative on run 7 (8 origins).

Reading: re-lifting helps up to four time units (Code 123) but is not stable beyond: the feature map feeds the
forecast back into cos(W x + b) with no bound on x, so a forecast that leaves the training region can run away. K^h
(Code 122, 4 starts) did not blow up. Before any noise idea, the re-lifted model needs to be made stable at long range.

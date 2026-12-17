# Code 127 protocol: Lyapunov-matched relaxed reprojection

Written and committed before `kolmogorov_flow_127_relaxed_reprojection.m` is run. Theory and notation:
`notes/relaxed_reprojection_theory.md`. Goal: forecast the state accurately and for longer.

## Model (no training beyond least squares)

Random-feature EDMD as Code 126 "full" (rank 200, N = 5000, energy-weighted inputs, scale 0.25, ridge 1e-6 x mean
diagonal, seeds 1-5, mean of the five state forecasts). Forecast with the relaxed map

    psi_{k+1} = (1 - beta) K psi_k + beta Psi(P K psi_k),   beta in {0, 0.1, ..., 1}.

beta = 0 is K^h; beta = 1 is coordinate reprojection (Code 123's re-lifting).

## Step 1: the rule (training data only)

For each beta and seed: run the map freely from three training states of run 1 (saves 1001, 4001, 7001) for 550
steps with one tangent vector (Benettin method, renormalized every step, first 50 steps discarded) and take
lambda_model = mean log growth per time unit (dt = 0.2). Average over the 3 starts and 5 seeds. A non-finite growth
counts as +Inf.

    beta* = the largest beta with mean lambda_model(beta) <= 0.31 (the flow's rate, Code 122).

## Step 2: hold-out check (description only)

Fits on runs 1-2 without the last 1000 saves of run 2; Q40 for every beta on the hold-out (origins every 20 saves).
Reported: the hold-out-best beta and its distance from beta* in grid steps.

## Step 3: test (final fits on all of runs 1-2)

H = 80; origins every 40 saves on runs 3 and 4, every 20 on runs 6 and 7. Models: K^h (beta = 0), R (beta = 1),
R+clip (beta = 1 with Code 126's coordinate clipping), and **beta***. Scores as Code 126: per-origin Q40, Q20,
pooled error at h = 20, 40, 80, useful horizon, and **runaways**: origins whose relative error exceeds 2 at any
h <= 80 (more than twice climatology; Code 126's threshold of 1 was too strict, since forecasts that have only lost
the flow exceed 1).

Decisions (95% block bootstrap, blocks of 5, 10,000 resamples, rng(1); "helps" if better by more than 1% with the
interval below 0 on runs 3 and 4; "hurts" symmetric; otherwise "tie"; runs 6+7 pooled "confirmed" if the interval
lies below 0):
- D1: beta* vs K^h, Q40.
- D2: beta* vs R+clip, Q40.
- D3: beta* vs R, Q20 (does it keep reprojection's short-range gain? "kept" if within 1% on runs 3 and 4).
- D4: stable = zero runaways for beta* on runs 3, 4, 6, 7.
If beta* is 0 or 1 the rule has picked an existing protocol; that is reported as such, and D1 or D3 is then trivial.

## Amendment 1 (2026-12-17, before any result; the first launch was stopped after "data ready")

Audit for leakage, at Brandon's request:
1. **lambda_flow = 0.31 came from run 3**, a test run. Replaced by the same quantity measured on training run 1:
   Code 127a runs the solver from four run-1 states (saves 1001, 3001, 5001, 7001), a reference and a 1e-2 twin each,
   and sets lambda_flow = log(e(t=8)/e(t=1))/7 for the mean twin error curve (the Code 122 estimate, on training data).
2. **The relaxed-reprojection idea was suggested by runs 3, 4, 6, 7** (Codes 125-126), so they cannot confirm it.
   **Primary test: run 5** (saves after the first 250, as in Code 100), never read by any random-feature code
   (only Codes 100 and 103 read it). Origins every 40 saves, H = 80. Decisions D1-D4 are taken on run 5 alone:
   "helps" if better by more than 1% with the 95% interval below 0; "hurts" symmetric; otherwise "tie"; D3 "kept" if
   within 1%; D4 stable = zero runaways on run 5. Runs 3, 4, 6, 7 are reported as development only.
3. Unchanged and clean: the POD basis (runs 1-2 without the hold-out, Code 71); all hyperparameters (run-2 hold-out).
   Minor, noted: the normalization and clip ranges use all of runs 1-2, including the hold-out; this affects only the
   descriptive hold-out check of Step 2.

## Outcome (recorded after the run, 2026-12-17)

Code 127a (training run 1, four starts): lambda_flow = 0.292 per time unit (per start 0.34, 0.30, 0.25, 0.24;
run 3 gave 0.31). Code 127 ran in 136 minutes.

**Step 1, the rule.** Mean model Lyapunov exponent (per time unit) by beta: 0.0 -0.030; 0.1 -0.045; 0.2 -0.062;
0.3 -0.050; 0.4 -0.045; 0.5 -0.036; 0.6 -0.014; 0.7 0.003; 0.8 0.033; 0.9 0.081; 1.0 0.080. It never reaches 0.292,
so **beta* = 1.0** (coordinate reprojection). Largest single seed/start: 0.651 at beta = 0.9, 0.367 at 1.0.

**Step 2, hold-out Q40 by beta:** 0.0 0.4184; **0.1 0.4032**; 0.2 0.4036; 0.3 0.4060; 0.4 0.4086; 0.5 0.4112;
0.6 0.4136; 0.7 0.4160; 0.8 0.4183; 0.9 0.4209; 1.0 0.4237. Best beta = 0.1, nine grid steps from beta*.

**Step 3, run 5 (primary, 122 origins):**

| | Q20 | Q40 | Runaways | Error at h = 20 / 40 / 80 |
|---|---|---|---|---|
| K^h | 0.3963 | 0.4797 | 0 | 0.510 / 0.579 / 0.677 |
| R | 0.3710 | 0.8682 | 8 | 0.502 / 3.264 / 9e5 |
| R+clip | 0.3707 | 0.4759 | 0 | 0.501 / 0.605 / 0.715 |
| beta* = 1 (= R) | 0.3710 | 0.8682 | 8 | 0.502 / 3.264 / 9e5 |

Decisions on run 5: **D1** beta* vs K^h, Q40 +11.7% [-3.1, +39.2] -> tie. **D2** beta* vs R+clip +12.8% [+0.0, +37.7]
-> hurts. **D3** beta* vs R, Q20 +0.0% -> kept (identical model). **D4** stable: **no** (8 runaways).
Development runs (3 / 4 / 6 / 7) repeat the pattern: runaways 3 / 16 / 0 / 0 for R and beta*, none for K^h or R+clip.

**Reading:**
- **The pre-registered rule failed.** The model's Lyapunov exponent, averaged over free runs from three training
  states, stays far below the flow's at every beta, because runaway is rare and start-dependent: most free runs stay
  bounded, a few explode. An average exponent cannot see it; the maximum over starts (0.65 at beta = 0.9) hints at
  it. A rule based on worst-case or a high quantile of finite-time exponents would be the natural repair, but that is
  a new hypothesis, not a result here.
- **A small blend looks better than both existing protocols on the hold-out**: beta = 0.1 lowers Q40 by 3.6% vs K^h
  and 4.8% vs reprojection, and Q40 rises monotonically from beta = 0.1 to 1. This was found after the rule failed,
  so it is a hypothesis: it goes into the sealed final comparison (Code 129, runs 8-9) with beta = 0.1 fixed now,
  chosen on the hold-out.
- On clean run 5, clipped reprojection is the best of the tested models at 4 and 8 time units (Q20 0.371, Q40
  0.476), and K^h is best at 16 time units (0.677 vs 0.715).
- Run 5 has now been read by Code 127 for these four models.

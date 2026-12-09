# Code 96 protocol: is the learned dictionary needed? Fixed quadratic EDMD vs the learned Koopman model

Written and committed before the run. Validation only (run 3); run 4 is not
read. No network training.

## Motivation

Böger et al. (2026, arXiv:2612.06148) find that under matrix-power prediction
the best fixed and best learned dictionaries perform similarly (ratio
0.81–1.90, no family dominant), and that degree-two polynomial dictionaries
can match learned ones. Code 95 found our learned features are mostly
quadratic. Code 96 tests a fixed quadratic dictionary against B.

## Fixed dictionary (EDMD, Williams et al. 2015)

u = standardized rank-200 POD state (Code 77 scaling). Ψ(u) = [u; 1; q(u)],
where q holds all products u_i u_j (i ≤ j) of the 19 most energetic POD
coordinates (190 terms), each centred by its runs-1–2 mean. Size 391, matched
to the learned dictionary's 400 as closely as a full quadratic set allows.
The constant is included, as in Böger et al. K = Ψ_Y Ψ_X⁺ on all consecutive
pairs of runs 1–2 (as Code 90's final K).

## Forecasts (run 3, 235 origins, 20 steps)

1. **F: fixed quadratic EDMD, matrix power** (lift once, K^h, read the state).
2. F-r: fixed quadratic EDMD, reprojected (re-lift every step).
3. B ensemble and B seed 1 (Code 90 models, unchanged).
4. Global DMD (A_g, Code 87), snapshot NN d = 5, persistence.

Metrics: pooled standard_Q at 1, 5, 10, 20; wins over persistence; ACC and
amplitude at 20 steps (as Code 92). **Closure residuals** on run-3 pairs
(Böger et al.): ε = ‖Ψ_Y − KΨ_X‖_F/‖Ψ_Y‖_F, overall, state rows, and
nonlinear rows, for F and for each B seed.

## Readings stated in advance

1. **The learned dictionary is needed** if F's 20-step Q is more than 1% above
   B ensemble's (0.4404) and more than 1% above single-seed B's (0.4585).
2. **Fixed quadratics suffice** if F is within 1% of single-seed B or better
   (single model vs single model); also reported against the ensemble.
3. Closure residuals are reported without a rule.

## Outcome (appended after the run, 2026-12-08)

Fixed dictionary: 391 entries (200 state + constant + 190 quadratics);
max |eig K| = 1.0000.

Closure residuals on run-3 pairs (overall / state rows / nonlinear rows):
fixed quadratic 0.271 / 0.351 / 0.139; learned seeds 0.030–0.056 /
0.359–0.365 / 0.003–0.022.

| run 3 | Q1 | Q5 | Q10 | Q20 | beats persistence | ACC20 | amplitude20 |
|---|---|---|---|---|---|---|---|
| F: fixed quadratic, matrix power | 0.1103 | 0.2477 | 0.3556 | 0.4654 | 187 | 0.750 | 0.901 |
| F-r: fixed quadratic, reprojected | 0.1103 | 0.2550 | 0.4150 | diverges | 105 | – | – |
| B: learned, ensemble | 0.1070 | 0.2400 | 0.3422 | 0.4404 | 221 | 0.779 | 0.865 |
| B: learned, seed 1 | 0.1125 | 0.2537 | 0.3587 | 0.4585 | 195 | 0.765 | 0.882 |
| Global DMD | 0.1148 | 0.2592 | 0.3642 | 0.4692 | 235 | 0.756 | 0.918 |
| Snapshot NN alone, d = 5 | 0.0970 | 0.2319 | 0.3401 | 0.4405 | 227 | 0.783 | 0.870 |
| Persistence | 0.1049 | 0.2708 | 0.3882 | 0.5106 | – | 0.721 | 1.001 |

**Readings.** (1) **The learned dictionary is needed:** F is 5.7% above the B
ensemble and 1.5% above single-seed B at 20 steps (both beyond 1%), and only
0.8% below global DMD. (2) Not met. (3) Learned features are far better
closed under K than the fixed quadratics (nonlinear-row residual 0.003–0.02
vs 0.14), while one-step state-row residuals are similar (0.35–0.36). Caveat:
the residual is relative to the features' full size, including their mean,
so slowly varying features look well closed. The fixed dictionary diverges
when re-lifted every step.

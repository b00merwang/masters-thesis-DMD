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

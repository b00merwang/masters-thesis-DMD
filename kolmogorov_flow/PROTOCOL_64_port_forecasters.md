# Code 64 protocol: operator forecasters on the port record (validation)

Written and committed before Code 64 was run. Case: Code 63
(`drive_mirror/port_record_63/window_050.mat`), exact piDMD, r = 50,
w = 50. Fitting snapshots 1–1600, validation 1601–2000; port files
2101–3000 stay untouched.

## Methods (same as Code 58, re-selected on this record)

Each predicts the next POD state; the exact piDMD window is refitted on
observed plus predicted states to give the operator for each step
(`notes/operator_update_identity.md`).

1. Linear delay model (ridge): d ∈ {1, 2, 3, 5},
   λ ∈ {1e-6, 1e-4, 1e-2, 1e-1, 1, 10}.
2. Quadratic model (operator inference): λ₁ ∈ {1e-4, 1e-2, 1} on the linear
   part, λ₂ ∈ {1e-2, 1, 10, 100, 1e3} on the quadratic part.
3. NN state step, five-seed ensemble (width 32, as Code 58).

Controls: frozen DMD, innovation zero (e = 0), persistence, measured future
operators (diagnostic).

## Selection inside the fitting record only

Fit on snapshots ≤ 1400; score the mean 20-step autonomous relative state
error from holdout origins 1400, 1420, …, 1580 (targets ≤ 1600); pick the
lowest; refit on snapshots ≤ 1600. NN iteration counts are chosen the same
way. The validation origins (1600, 1620, …, 1980; 20 steps) are scored once.

## Reported

Operator RMSE, spectral RMSE, operator-driven standard field error, the
state model's own field error, the share of the frozen-to-measured gap
closed, and per-origin wins against persistence. Validation results feed the
choice of which methods go to the untouched test (a later protocol).

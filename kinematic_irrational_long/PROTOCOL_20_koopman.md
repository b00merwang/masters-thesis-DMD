# Code 20 protocol: linear Koopman model (EDMD-DL) on the irrational flow

Written and committed before Code 20 is run and before its test data is
generated. Run once.

## Question

On Kolmogorov flow the linear Koopman model (EDMD-DL, KDL_oo; Kolmogorov
Codes 90/93) matched the snapshot NN. Does it work on the irrational flow,
where the snapshot NN + refit was confirmed (Code 19: 0.077 vs persistence
0.528 on t = 60–74)?

## Model (fixed in advance)

- State s_t = [u_t; u_{t−1}] (4 numbers; u standardized as in Code 19,
  same input as the Code 19 snapshot NN), fitting snapshots 1:439 only.
- Dictionary Ψ(s) = [s; g_θ(s)], g_θ: 3 hidden layers of 64 GELU units,
  20 outputs (N = 24, the scale Böger et al. 2026 use for low-dimensional
  systems; 437 training pairs).
- K = Ψ_Y Ψ_X⁺ inside the loss (Constante-Amores et al. 2024), loss as
  Buzhardt et al. 2024 Eq. 15 (λ = 1), weight decay 1e-6; Adam, full batch,
  3,000 iterations, one-cycle peak 1e-3; seeds 1–5; final K by pinv on all
  pairs. No tuning, no validation-based selection.
- **Primary forecast: B (KDL_oo):** ψ₀ = Ψ(s_t), ψ_h = K^h ψ₀, u_{t+h} read
  from ψ_h; five-seed ensemble. Also reported: A (KDL_so, re-lifted each
  step), B + refit (the Code 19 window refit applied to B's forecast
  snapshots), and delay DMD with a constant (K fit on [s; 1], linear).

## Data

- Integrity check: reproduce Code 19's snapshot NN result on t = 60–74
  (0.076639) with the saved Code 19 networks.
- **Fresh test:** origins t = 80, 82, …, 94 (eight origins), 59 steps, 29
  context snapshots, generated as in Codes 16–19; first observed time 79.42,
  after Code 19's last time (75.18).

## Primary criterion (as Code 19)

Confirmed only if, on t = 80–94, B's mean relative field error is below field
persistence's **and** B beats persistence at **at least 6 of 8** origins.
Also reported: the Code 19 snapshot NN + refit on the same fresh origins
(saved networks), A, B + refit, delay DMD + constant; field error at
horizons 1, 5, 10, 20, 35, 59.

## Outcome (recorded after the single run, 2026-12-09)

Code 19 reproduced (0.076639, difference 3e-9). Fresh data t = 79.42–95.18.

**Confirmed.** Mean relative field error over 59 steps, origins t = 80–94:

| method | field error | beats persistence |
|---|---|---|
| **B: linear Koopman (KDL_oo), ensemble** | **1.2e-5** | **8 / 8** |
| A: re-lifted (KDL_so), ensemble | 4.7e-6 | 8 / 8 |
| B + refit (2×2 window, w = 5) | 0.056 | 8 / 8 |
| Delay DMD + constant (linear, K on [u_t; u_{t−1}; 1]) | 3.6e-13 | 8 / 8 |
| Snapshot NN + refit (Code 19 networks) | 0.078 | 8 / 8 |
| Field persistence | 0.553 | – |

**Reading.** On this flow the state is two incommensurate cosines with
offsets, so in the coordinates [u_t; u_{t−1}; 1] the dynamics are exactly
linear: plain delay DMD with a constant forecasts to round-off (1e-13). The
Koopman model is near-exact too (1e-5), but its learned dictionary is not
needed here. The irrational flow therefore tests operator forecasting, not
nonlinearity; Kolmogorov flow is where the learned dictionary matters (Code
96). The refit route adds error on this flow (0.056) because the short w = 5
window operators are not the global linear map.

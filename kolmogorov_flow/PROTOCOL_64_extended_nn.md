# Code 64 protocol: NN operator forecasts on the extended Kolmogorov record

Written and committed before `kolmogorov_flow_64_extended_nn.m` was run.
Uses the Code 63 preparation (rank 50, exact piDMD, w = 50, q = 280).
Validation only; the test block bin03601–bin04500 is not read.

## Splits (snapshot s = bin(999+s))

- Training: targets with operator end s <= 1801.
- Selection holdout, inside the fitting data: origins s = 1801:20:1981
  (10 origins, 20 steps, all targets <= 2001). Every choice (checkpoints,
  ridge settings) is made here.
- Validation: origins s = 2001:20:2581 (30 origins), 20 steps, scored once.
- Normalization: operator coefficients over ends <= 2001, states over
  s <= 2001.

## Methods

1. **Primary: state-input operator NN** (irrational Codes 17–18, Kolmogorov
   Code 57). Input = standardized Ã_k coefficients plus the six latest POD
   states (each mode / its fitting std); output = residual for the next
   coefficients. One tanh hidden layer, width 32 (fixed in advance: about
   17 times more training examples than Code 57's width-8 setting), zero
   output initialization, one-step operator + flow loss with the Code 57
   flow balance, l2 = 1e-6, input noise 0.01 (clean/plus/minus copies),
   L-BFGS strong-Wolfe, at most 600 iterations, checkpoints every 10,
   patience 100. Checkpoint = lowest pooled 20-step standard_Q on the
   holdout; iteration 0 (frozen DMD) eligible. Seeds 1–5; the reported
   forecast is the five-seed ensemble (seed outputs averaged at each step).
2. **Control: history-input operator NN.** Same as 1 with input = Ã_k and
   its four past scaled changes (Codes 8, 44, 57).
3. **State-step NN + window refit** (Code 58): NN predicts the next scaled
   state from the last two, width 32, the next Ã is the exact refit on the
   window. Five-seed ensemble, checkpoint by the same holdout score.
4. **Linear delay ridge + refit** and 5. **quadratic OpInf + refit**
   (Code 58 grids), chosen on the holdout, refitted on s <= 2001.
6. References: frozen DMD, persistence, measured future operators,
   projection floor (Code 63).

## Reported

20-step pooled standard_Q, operator and spectral RMSE, gap closed
(frozen → measured), errors at 1/5/10/20 steps, and per-origin wins
against persistence over the 30 validation origins.

## Pre-stated reading

Method 1 is the primary. It goes to the untouched test (Code 65) as the
primary whatever this validation shows; Code 65's protocol will be
committed before the test block is read. Validation results here are
not a confirmation.

## Outcome (recorded after the run)

Run 2026-12-04 (`extended_64/console.txt`). **No trained network improved
on its untrained starting point on the fitting holdout.** Every seed of
every NN selected iteration 0:

- Operator NNs (state input and history input): trained checkpoints gave
  holdout 20-step errors of 3–50 (recursive rollouts blow up), so
  iteration 0, which is frozen DMD exactly, was kept. Validation 0.674 =
  frozen DMD.
- State-step NN: iteration 0 is the zero-output network, i.e. the last
  state repeated and the window refitted. That untrained rule gives
  validation 0.490 (16/30 origins below persistence), equal to
  persistence (0.490). It is not a learned result.
- Linear delay ridge (d = 2, lambda = 10): 0.491, 14/30. Quadratic OpInf
  (1, 1000): 0.505, 9/30.
- References: frozen 0.674, measured operators 0.383, persistence 0.490,
  projection floor 0.243. Future-isolation check 0; Jacobian 2e-16.

The primary (method 1) has collapsed to frozen DMD, so sending it to the
test block would only test frozen DMD. Code 65 is held until the failure
is diagnosed on fitting data.

## Diagnostic `diag64.m` (fitting data only, after the run)

Seed 1 of each network retrained with the Code 64 settings, no early
stopping; one-step scores on holdout targets 1802–2001 with observed
inputs, rollouts from holdout origins.

- Operator NNs never beat frozen even one step ahead: holdout one-step
  operator RMSE 0.0195 → 0.0272 over training (frozen 0.0186), one-step
  flow error 0.060 → 0.084 (frozen 0.058; the measured next operator
  gives 0.048). Training error falls only slightly: the networks fit
  noise. The windowed operators themselves have spectral radius up to
  1.14, so small operator errors grow about 14-fold over 20 steps.
- The state-step NN does learn one step: holdout one-step state error
  0.048 at 400 iterations against 0.055 for repeating the last state
  (linear ridge 0.075). Its 20-step rollouts get worse (0.416–0.453
  against 0.370 at iteration 0): the one-step gain does not survive
  recursion.

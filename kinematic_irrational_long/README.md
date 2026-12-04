# Irrational-frequency flow: delay-coordinate baseline

Run `kinematic_irrational_long_11_hankel_validation.m` beside the saved
`kinematic_irrational_long_02_dmd_results.mat`. Saved Code 9 results are
optional. When present, their validation controls must reproduce before
the script imports the NN field-error scores. No NN is rerun.

Code 11 fits SVD-reduced DMD to stacked POD histories of 1, 5, 15 and 30
snapshots. This is an adaptation of Hankel-DMD to forecasting the existing
two POD coefficients. It does not copy the authors' implementation or
reproduce every observable-scaling step in their Algorithm 4.

- The original fitting-only spatial basis is reused.
- All four models share fitting target snapshots 31:439, ending at t=8.76.
- Latent rank comes from the fitting Hankel SVD using a fixed relative
  threshold of 1e-10. No frequency or five-mode count is supplied.
- The constant signal component is retained. There is no mean subtraction,
  eigenvalue clipping, frequency input or physical-parameter input.
- Validation uses Code 9's three origins, with horizons 42, 32 and 21,
  ending at t=9.60. Each origin provides an observed initial history.
- Every rollout evolves its learned latent state without further
  observations. Selection minimizes the mean of the three relative
  full-rollout field errors. The shortest history wins ties within 1e-12.
- This field-based selection differs from the older NN checkpoint rule.
  Imported NN seed means and ensembles keep their original labels.
- The 30-snapshot maximum equals the observation span of 25 operators
  fitted with five pairs. Input representations and model capacities differ.
- Latent delay-model rank is distinct from spatial POD rank. Its eigenvalues
  are not compared with eigenvalues of the 2-by-2 sliding-window operators.
- No test targets are fitted, selected or scored. No NN is trained.

Results and CSV tables go to `hankel_11` next to the source MAT file. MAT
reads use temporary local copies. The new Version-7 result is read back
and checked. This numerical comparison opens no graphics objects. Keep
the saved model for a later fixed replay of Code 10's explored future
origins. That replay will not constitute a fresh test.

Independent Python checks cover chronological delay stacking, prediction
alignment, future-label isolation, retained-rank inference, coordinate
rotation invariance and a separate linear-system fixture. The frozen and
persistence scores also reproduce the archived Code 9 values to their
printed precision. The user then ran Code 11 in MATLAB against the saved
files. All four delay models fitted, delay 5 was selected (retained rank 5,
mean validation field error 4.2e-13), and every verification check passed
(independent solve difference 1.5e-14; future-input, first-step and Code 9
baseline differences zero). The saved delay-5 model's latent eigenvalues
correspond to angular frequencies π and √2·π to ten digits, recovered from
data alone.

## Naming of Code 10

`kinematic_irrational_long_10_fresh_test.m` was written as a fresh test, and
the file name is kept so saved results still match. Its four future origins
(t = 12, 13.5, 15, 16.5) have since been examined, so they are previously
explored evaluation data, not an untouched test set.

## Running on desktop MATLAB

Code 11 looks for its inputs beside the script, in the Current Folder, and
under the MATLAB Drive folder returned by `thesis_drive_root`. That folder is
`/MATLAB Drive` unless the environment variable `THESIS_DRIVE_ROOT` names
another, e.g. `setenv('THESIS_DRIVE_ROOT','/Users/<you>/MATLAB-Drive')`.

## Papers

H. Arbabi and I. Mezić (2017), *Ergodic Theory, Dynamic Mode Decomposition,
and Computation of Spectral Properties of the Koopman Operator*, SIAM
Journal on Applied Dynamical Systems 16(4), 2096–2126.
[Published paper](https://doi.org/10.1137/17M1125236) ·
[Free PDF](https://arxiv.org/pdf/1611.06664) ·
[Authors' MATLAB code](https://github.com/arbabiha/DMD-for-ergodic-systems).
Section 6 and Algorithm 4 describe Hankel-DMD and its numerical application.

P. J. Baddoo, B. Herrmann, B. J. McKeon and S. L. Brunton (2022),
*Kernel learning for robust dynamic mode decomposition: linear and nonlinear
disambiguation optimization*, Proceedings of the Royal Society A 478(2260),
20210830. [Published paper](https://doi.org/10.1098/rspa.2021.0830) ·
[Free PDF](https://cseweb.ucsd.edu/classes/sp24/cse291-e/papers/Koopman/KernelLearning.pdf) ·
[Authors' code](https://github.com/baddoo/LANDO).
LANDO is a nonlinear kernel-regression alternative. Code 11 does not use it.

BibTeX entries are in `hankel_lando_references.bib`.

# Code 12: Hankel-DMD on the operator sequence

`kinematic_irrational_long_12_operator_hankel.m` forecasts the original
sliding-window operators, not the POD states. It reads the saved Code 2, 8
and 9 results, trains no NN, scores no test data and supplies no frequency
or time value. Outputs go to `hankel_12`.

- Each history stacks vec(Atilde) for the 25 most recent operators, the
  Code 8 observation budget. Fitting pairs end at operator 434 (snapshot
  439, t = 8.76): 409 pairs, 100-by-409 Hankel matrix, no mean subtraction.
- Ranks 2, 5, 10, 15, 20, 30, 50 and 100 were declared before fitting.
  Selection uses the Code 8 combined standardized operator/state score over
  20 autonomous steps from origins 439, 449 and 460; the lower rank wins
  ties. Full 42-, 32- and 21-step rollouts are reported for every rank.
- Controls: frozen DMD (reproduces Code 9 to 4e-16), the fitting-mean
  operator, field persistence, the measured future operators (diagnostic)
  and operators recomputed from a Code 11-style delay-5 state forecast
  (diagnostic; it forecasts states, not operators). NN results are imported
  from Codes 8 and 9 with their original labels. Rolling one-step forecasts
  from observed histories are reported separately.
- Spectral errors compare eig(predicted Atilde_k) with eig(reference
  Atilde_k). Eigenvalues of the history map K are saved but never scored.

Run in MATLAB R2026b Update 1 (desktop) on 2026-12-03. All checks passed:
independent solve difference 9.2e-16, future-input and first-step
differences zero, Code 9 frozen difference 3.9e-16. An independent Python
implementation reproduces the candidate, rolling and per-entry tables.

Findings, validation data only:

- The operator-history matrix has no low-rank structure: sigma_2/sigma_1 =
  0.21, numerical rank 100, and 99% energy needs rank 28. Even rank 100
  leaves 7.5% one-step fitting error, so the operator history does not
  evolve linearly at delay 25.
- Rank 2 was selected (score 2074; frozen DMD 2466; NN seed means 705 and
  764 under the same rule). Its full-rollout operator RMSE 0.391 and
  spectral RMSE 0.204 match the fitting-mean operator (0.389, 0.204); its
  field error 0.499 is worse than persistence (0.428) and the NNs
  (0.33-0.41). Field error varies non-monotonically across ranks
  (0.36-0.71).
- The error is dominated by entry A12 (validation standard deviation
  0.85), which spikes where windows are ill-conditioned.
- Operators recomputed from the delay-5 state forecast match the reference
  operators to 1.7e-11. The operator sequence is therefore fully determined
  by a five-dimensional linear latent state, but it is a nonlinear function
  of that state, so a linear model in operator coordinates cannot forecast it.

# Code 13: LANDO on the operator sequence

`kinematic_irrational_long_13_operator_lando.m` fits LANDO kernel models
(Baddoo et al. 2022, doi:10.1098/rspa.2021.0830) that map the standardized
history of 25 operators to the next operator, then forecasts by feeding
predictions back. It is an independent implementation of the authors'
batch algorithm (ALD dictionary with Cholesky updates, per-feature
rescaling, shuffled samples, pinv least squares at tolerance 1e-10); the
authors' repository has no licence file, so their code is not copied.
Outputs go to `lando_13`. No NN training, test scoring or frequency input.

- Inputs are standardized with the Code 8 fitting scales. Only the next
  operator is learned; the rest of the next history is a known shift.
- Grid declared from fitting data alone (dictionary size and conditioning)
  before any validation forecast: Gaussian kernels at 0.5, 1 and 2 times the
  median rescaled history distance with nu = 1e-4, 1e-2, 1e-1; a quadratic
  kernel 1 + x'y + 0.1(x'y)^2 with nu = 1e-2, 1e-1; and a linear kernel.
- Selection uses the Code 8 20-step score; the smaller dictionary wins ties.
  Controls and imported NN and Code 12 results match Code 12.
- LANDO's local linear operator is not computed; its Jacobian is a
  different object from the 2-by-2 window operators.

Run in MATLAB R2026b Update 1 (desktop) on 2026-12-03. All checks passed
(independent lsqminnorm fit difference 3.1e-14, future-input and first-step
differences zero, Code 9 frozen difference 3.9e-16). An independent Python
implementation reproduces the selected model (dictionary 97, score 4162.4)
and its full-rollout metrics.

Findings, validation data only:

- No LANDO candidate beats frozen DMD under the selection rule: the best
  score is 4162 (Gaussian, sigma = 2.88, nu = 0.1) against 2466 for frozen
  DMD and 705-764 for the NN seed means. Under the Code 8 convention, where
  the frozen policy stays eligible, frozen DMD would be retained.
- Small thresholds fit the training pairs closely (fitting error down to
  2.8%) but diverge when forecasts are fed back (field errors 1.7 to
  5.1e4). Both quadratic models diverge to non-finite values.
- The selected model's full-rollout errors (operator 0.439, spectrum 0.208,
  field 0.587) are worse than the fitting-mean operator and Code 12.
- From observed histories, one-step operator RMSE improves from 0.489
  (previous operator) to 0.377, and spectral RMSE from 0.178 to 0.171; the
  one-step field error (0.035) stays worse than applying the previous
  operator (0.0044).

# Code 14: feedback DMD baseline

`kinematic_irrational_long_14_feedback_dmd.m` applies the "feedback DMD"
idea from Oakley's report in the fixed POD coordinates: at each step the
2-by-2 operator is refitted (Y/X) to the latest five snapshot pairs, which
include predicted states after the origin, and advances the state one step.
Nothing is trained or selected. Step 1 equals frozen DMD (checked to 1e-14).
Outputs go to `feedback_14`.

Validation results (run 2026-12-03, desktop MATLAB R2026b Update 1; field
errors reproduced by an independent Python implementation):

- Mean field error 0.617 against 0.671 for frozen DMD (about 8% lower) and
  0.428 for persistence. Operator RMSE 0.756 and spectral RMSE 0.318 are
  worse than frozen DMD (0.498, 0.215).
- From origin t = 8.76 the predicted states collapse onto nearly one
  direction (window condition up to 7.2e9). The 2-by-2 fit is then not
  unique: field forecasts are unaffected, but that origin's operator and
  spectral errors depend on the least-squares solver (MATLAB Y/X gives
  1.57; a pseudoinverse gives 3.26). Its conditioning is recorded in
  `origin_table.csv`.

# Code 15: LANDO on operator changes

`kinematic_irrational_long_15_lando_changes.m` repeats Code 13 with one
change: the learned target is the standardized operator change
(z_{k+1} - z_k)./delta used by the Code 8 NNs, so a zero output reproduces
frozen DMD. Inputs, grid, rescaling, dictionary order, solver, selection
rule and controls are unchanged. Outputs go to `lando_15`.

Validation results (run 2026-12-03; all checks passed; the selected model is
reproduced exactly by an independent Python implementation):

- The best 20-step score improves from 4162 (Code 13) to 3503 (Gaussian,
  sigma = 5.76, nu = 0.1) but remains worse than frozen DMD (2466), so the
  frozen policy would again be retained. Its full-rollout field error is
  1.31; most other candidates diverge.
- From observed histories, one-step spectral RMSE improves to 0.167 (previous
  operator 0.178); operator RMSE 0.449 against 0.489.
- The target parameterization alone does not explain the NN advantage.
  Remaining differences include the NN features (last operator plus scaled
  changes), the multi-step operator-plus-state training loss, and checkpoint
  selection over hundreds of iterations on the same 20-step validation
  score, which also raises the risk of optimistic validation scores.

# Code 16: untouched test (pre-registered)

`kinematic_irrational_long_16_untouched_test.m` follows
`PROTOCOL_16_fresh_test.md`, committed (35353bc) before any test data was
generated. New analytic data from t = 19.42 to 27.18 (later than anything
examined before), origins t = 20, 22, 24, 26, 59 steps each. Every method was
fixed beforehand; nothing was refitted, retrained or selected, and the test
was run once. Outputs go to `test_16`.

Deviations from a clean single pass, none involving test results: the first
attempt stopped on a vector-shape error after generating data and before any
forecast; the second stopped at the future-isolation assertion, which had
compared single-origin with batched NN forecasts. The check was corrected to
compare like with like and to report the batching difference separately
(2.2e-16). No forecast or score was displayed or saved before the final run.

Checks: Code 10 NN ensemble metrics reproduced to 4.4e-13 before scoring;
future-input difference zero for every method; 236 distinct scored targets.

Results (means over the four origins, 59 steps):

| Method | Operator RMSE | Spectral RMSE | Field error | Origins beating persistence |
| --- | --- | --- | --- | --- |
| Field persistence | – | – | 0.584 | – |
| Fitting-mean operator | 0.398 | 0.189 | 0.663 | 1 |
| Frozen DMD | 0.503 | 0.276 | 4.1e11 | 1 |
| One-step NN, ensemble | 0.427 | 0.194 | 15.5 | 0 |
| Recursive-5 NN, ensemble | 0.451 | 0.223 | 1.2e4 | 1 |
| Hankel-DMD, rank 2 | 0.414 | 0.195 | 4.74 | 1 |
| LANDO (Code 13) | 0.535 | 0.219 | 64.6 | 1 |
| LANDO on changes (Code 15) | 0.763 | 0.263 | 1.4e9 | 0 |
| Feedback DMD | 0.492 | 0.257 | 1.1e10 | 1 |
| Actual future operators (diagnostic) | 0 | 0 | 0.061 | 4 |
| Delay-5 state forecast (state reference) | – | – | 8.1e-13 | 4 |

- Origin t = 22 starts from an operator with an unstable eigenvalue; methods
  that keep or refine it diverge there, and it dominates several means.
  Per-origin values are in `test_16/origin_table.csv`.
- No operator forecaster beats persistence on average or at more than one of
  four origins. The validation advantage of the Recursive-5 NN (field error
  0.314 against 0.428 for persistence) does not hold on untouched data.
- The fitting-mean operator has the lowest operator and spectral errors of
  all forecasters, as on validation.
- Measured future operators reach 0.061 and the delay-5 state forecast is
  exact, so the window-operator representation itself is adequate; what is
  not achieved is forecasting the operator sequence.

## Code 17: state-conditioned NN operator forecasts (`state_17`)

Protocol `PROTOCOL_17_state_conditioned.md`, committed (`e50f414`) before the
script ran and before its test data existed. Run once on desktop MATLAB
R2026b; console in `state_17/console.txt`.

The network still outputs the next operator. The only change from Code 8 is
the input: the current standardized operator plus the six POD states of the
current DMD window (scaled by fitting-snapshot standard deviations), with
predicted states fed back. Training, loss, seeds, fitting sequences and
checkpoint selection are those of Code 8. Checks: Code 16's operator-history
ensemble reproduced to 2.2e-15 (relative); altering data after an origin
changes no forecast.

Validation (20 steps, Code 2 origins): state-conditioned ensembles reach
field errors 0.110 (One-step) and 0.103 (Recursive-5), against 0.138 for
the Code 8 Recursive-5 ensemble, 0.263 for frozen DMD and 0.422 for
persistence. All ten models were selected over frozen DMD.

Fresh test (origins t = 30, 32, 34, 36; 59 steps; data from t = 29.42):

| Method | Operator RMSE | Spectral RMSE | Field error | Beats persistence | Beats frozen (field) |
| --- | --- | --- | --- | --- | --- |
| Field persistence | – | – | 0.556 | – | – |
| Frozen DMD | 0.483 | 0.204 | 6.9e4 | 0 | – |
| Fitting-mean operator | 0.317 | 0.178 | 0.619 | 1 | 3 |
| Operator-history NN, R5 ensemble (Code 10) | 0.434 | 0.191 | 20.2 | 1 | 3 |
| **State NN, R5 ensemble (pre-declared primary)** | 0.401 | 0.209 | 101.7 | 1 | 4 |
| State NN, R5, mean of seeds | 0.442 | 0.208 | 3.9e4 | 0 | 2 |
| State NN, One-step ensemble | 0.297 | 0.176 | 0.214 | 4 | 4 |
| State NN, One-step, mean of seeds | 0.374 | 0.189 | 77.0 | 0 | 2 |
| Operators refitted from delay-5 state forecast (reference) | 3e-12 | 2e-12 | 0.067 | 4 | 4 |
| Actual future operators (diagnostic) | 0 | 0 | 0.067 | 4 | 4 |

- The pre-declared primary result is negative: the Recursive-5 ensemble
  diverges over 59 steps and beats persistence at one origin of four.
- Short horizons improve clearly. At 5 steps every state-conditioned row has
  field error 0.008–0.011, against 0.026 for the operator-history NN and 0.028
  for frozen DMD. At 20 steps the One-step ensemble is at 0.092.
- The One-step ensemble is the only operator forecaster here that beats
  persistence at all four origins, and it has the lowest operator and
  spectral errors of any forecaster. It was not the pre-declared primary and
  validation would not have preferred it (0.110 against 0.103), so this is a
  secondary finding. On the previously explored Code 16 origins it gives 0.52
  against persistence 0.58 (3 of 4 origins).
- Individual seeds diverge at long horizons; only the ensemble average stays
  bounded.
- Refitting window operators from a linear delay-5 state forecast reproduces
  the measured operators to 3e-12: in this flow the operator sequence is
  exactly determined by a linear state forecast.

## Code 18: confirmatory test of the state-conditioned One-step ensemble (`confirm_18`)

Protocol `PROTOCOL_18_confirmatory.md`, committed (`20b7870`) before the
script ran and before its data existed. Uses the Code 17 checkpoints
unchanged; no training or selection. Code 17's fresh-test metrics were
reproduced exactly; no forecast depends on data after its origin.

Pre-declared criterion (both required): mean field error below persistence,
and beating persistence at no fewer than 6 of 8 origins (t = 40, 42, …, 54;
59 steps; data from t = 39.42). **Confirmed**: 0.232 against 0.507,
8 of 8 origins.

| Method | Operator RMSE | Spectral RMSE | Field error | Beats persistence |
| --- | --- | --- | --- | --- |
| Field persistence | – | – | 0.507 | – |
| **State NN, One-step ensemble (primary)** | 0.410 | 0.186 | **0.232** | **8** |
| State NN, R5 ensemble | 0.427 | 0.205 | 0.854 | 2 |
| Operator-history NN, R5 ensemble (Code 10) | 0.428 | 0.197 | 1.35 | 3 |
| Fitting-mean operator | 0.415 | 0.186 | 0.536 | 3 |
| Frozen DMD | 0.448 | 0.221 | 2.65 | 2 |
| Delay-5 state refit (reference) | 4e-12 | 2e-12 | 0.064 | 8 |

- Over 59 steps the ensemble's operator and spectral errors match the
  fitting-mean operator; its advantage is in the field. At 5 steps it is
  ahead on all three (operator 0.094, spectral 0.070, field 0.0026, against
  0.110, 0.087, 0.017 for frozen DMD).
- Individual seeds still diverge (seed-mean field error 12.2); the result
  holds for the five-seed ensemble only.

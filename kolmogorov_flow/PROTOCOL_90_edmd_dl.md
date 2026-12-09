# Code 90 protocol: EDMD with dictionary learning (Projected Koopman Dynamics) on Kolmogorov flow

Written and committed before the run. Validation only (run 3); run 4 is not
read. No selection: one fixed configuration, taken from the literature.

## Method (as published, adapted to our data)

Sources: Constante-Amores, Fox, Pérez De Jesús & Graham (2024, arXiv
2407.16542), "Projected Koopman Dynamics" (KDL_so); Buzhardt,
Constante-Amores & Graham (2024, arXiv 2411.12940), Eq. 15 loss and
projected/unprojected rollouts; Li et al. (2017) EDMD-DL.

- **State.** h = standardized rank-200 POD state (Code 71 basis, Code 77
  scaling). *Deviation:* the papers first compress POD coefficients with an
  autoencoder (36 dims for Couette flow). We skip it: our autoencoder (Code 82)
  had a reconstruction floor of 0.314, worse than persistence.
- **Dictionary.** Ψ(h) = [h; Ψ̃(h)], the state included as non-trainable
  entries; Ψ̃ is a 4-hidden-layer, 200-unit GELU network (elu if GELU is
  unavailable) with 200 outputs, so k = 400 (Buzhardt et al.: k = 200 + n).
- **Koopman matrix inside the loss.** On each mini-batch,
  K = Ψ_Y Ψ_Xᵀ (Ψ_X Ψ_Xᵀ + εI)⁻¹, ε = 10⁻⁶ tr(Ψ_X Ψ_Xᵀ)/k, differentiated
  through (end-to-end, as Constante-Amores et al.). If MATLAB cannot
  differentiate the solve, K is computed per batch and held fixed during the
  gradient step (alternating, as Li et al. 2017); the script prints which.
- **Loss (Buzhardt et al. Eq. 15), one-step:**
  mean_i ‖y_i − P K Ψ(x_i)‖/(‖y_i‖+ε) + λ ‖Ψ̃(y_i) − P̃ K Ψ(x_i)‖/(‖Ψ̃(y_i)‖+ε),
  λ = 1, plus weight decay 10⁻⁶.
- **Training.** Adam, one-cycle learning rate peaking at 10⁻³, batch 2,000,
  100 epochs (fixed budget), on all consecutive pairs of runs 1–2. Five seeds.
  After training, K is refit once by least squares on all training pairs.
- **Forecast.**
  - **A (primary), projected:** h_{t+1} = P K Ψ(h_t), re-lifted every step
    (KDL_so). Five-seed ensemble (average of the seeds' next states).
  - **B, unprojected (pure linear Koopman):** ψ_0 = Ψ(h_0),
    ψ_{t+1} = K ψ_t, h_t = P ψ_t. Same trained models.
  - **C, plain DMD on the state** (dictionary = h only): linear, least squares.

## Scoring (run 3, as Codes 77–88)

standard_Q at 1, 5, 10, 20 steps on the 235 origins; wins over persistence.
References: snapshot NN alone d = 5 (0.4405, Code 84), global piDMD alone
(0.4692, Code 87), persistence (0.5106).

**Long-run statistics** (pre-registered): from 10 run-3 origins, free-run A
and the snapshot NN alone for 1,000 steps. Report the fraction of runs that
stay finite, the mean and standard deviation of the POD energy ‖x̃‖² over
steps 101–1000 against run 3's, and the median over modes of the
model-to-data variance ratio. Koopman eigenvalues of seed 1's K are saved.

## Readings stated in advance

1. A is **competitive** if its 20-step Q is below persistence and global DMD
   and within 1% of the snapshot NN (≤ 0.4449); **better** if more than 1%
   below 0.4405.
2. From the literature, B is expected to drift or decay and do worse than A.
3. Long-run: A is **statistically stable** if all 10 runs stay finite and its
   mean POD energy is within 10% of run 3's.
4. Whatever the outcome, A is reported as the same flow-map class as the
   snapshot NN (Buzhardt et al.); its distinctive output is K's spectrum.

## Amendment before the run (review against the papers, 2026-12-08)

- Batch 5,000 and 300 epochs (was 2,000 and 100), matching Constante-Amores
  et al.'s batch of 5,000. K is fit on each batch inside the loss, so a
  larger batch keeps k/N small (400/5,000) and avoids in-batch overfitting.
- Added reference: snapshot NN alone with d = 1 (Code 77 networks; run 3
  0.4719), which, like A, sees only the current state. Reading 1 is also
  reported against this like-for-like reference.
- K is computed with the Moore–Penrose pseudoinverse, K = Ψ_Y Ψ_X⁺, exactly
  as Constante-Amores et al. (eq. 2.7), inside the loss and for the final K;
  the ridge form is dropped. Checked on the Mac before the run: MATLAB
  R2026b differentiates `pinv` on dlarray (autodiff matches finite
  differences, 3.176014 vs 3.176014), while `/`, `\` and `inv` are not
  supported, so training is end-to-end as in the paper.

## Outcome (appended after the run, 2026-12-08)

End-to-end training (pinv differentiable), GELU. Training loss settled at
about 0.29 for every seed. Seed-1 K: max |λ| = 1.0000, 6 of 400 eigenvalues
with |λ| > 0.99.

| run 3, 235 origins | Q at 1 | Q at 5 | Q at 10 | Q at 20 | beats persistence |
|---|---|---|---|---|---|
| A: projected EDMD-DL | 0.1070 | 0.2403 | 0.3483 | 0.4656 | 191 |
| **B: unprojected EDMD-DL (linear K)** | 0.1070 | 0.2400 | 0.3422 | **0.4404** | 221 |
| C: plain DMD on the state | 0.1121 | 0.2544 | 0.3633 | 0.4695 | 197 |
| Snapshot NN alone, d = 5 | 0.0970 | 0.2319 | 0.3401 | 0.4405 | 227 |
| Snapshot NN alone, d = 1 | 0.1120 | 0.2550 | 0.3652 | 0.4719 | 202 |
| Persistence | 0.1049 | 0.2708 | 0.3882 | 0.5106 | – |

A below the d = 5 snapshot NN at 69 of 235 origins.

Long run (10 origins, steps 101–1000):

| source | finite | mean POD energy | std | median variance ratio |
|---|---|---|---|---|
| Run 3 data | – | 1.478e5 | 1.84e4 | 1 |
| A: projected EDMD-DL | 10/10 | 1.825e5 | 1.56e4 | 0.259 |
| Snapshot NN alone, d = 5 | 10/10 | 6.47e4 | 1.91e4 | 0.0026 |

**Readings against the pre-stated rules.**
1. A beats persistence and the d = 1 NN (same input; 1.3% lower) but not
   global DMD by a clear margin (0.4656 vs 0.4692, 0.8%), and is not within
   1% of the d = 5 NN: **not competitive** by the rule.
2. **Reversed:** B, the purely linear Koopman forecast (NN used once, at the
   start), is not worse than A; it ties the d = 5 snapshot NN at 20 steps
   (0.4404 vs 0.4405), beats the same-input d = 1 NN by 6.7% and global DMD by
   6.2%. A and B agree at one step by construction.
3. A stays finite in all 10 long runs but its mean energy is 23% too high and
   its variability about a quarter of the data's: **not statistically
   faithful** by the 10% rule. The snapshot NN is worse in the long run: its
   energy collapses to 44% of the data's and its variability almost vanishes
   (it relaxes to a near-steady state).

**Caution for interpretation.** A pooled 20-step RMS error rewards forecasts
that relax toward the mean once the flow decorrelates. B (eigenvalues inside
the unit disc, five-seed average) and the snapshot NN (long-run collapse) may
both gain from this; the projected model, which keeps its energy, does not.
At short horizons the ordering is NN < A = B < C.

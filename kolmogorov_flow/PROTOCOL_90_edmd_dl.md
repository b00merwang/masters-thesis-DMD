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

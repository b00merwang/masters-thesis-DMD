# Code 91 protocol: DMD with state-dependent eigenvalues (fixed global DMD modes)

Written and committed before the run. Validation only (run 3); run 4 is not
read. One fixed configuration; no selection.

## Idea

The dynamics are DMD dynamics on fixed modes: each mode pair is rotated and
scaled every step. A neural network sets the rotation angle and growth factor
of every mode from the current state, so the eigenvalues vary with the flow.
This is the auxiliary-network idea of Lusch, Kutz & Brunton (2018), which
parametrizes continuous-spectrum frequencies with a network, applied to fixed
global DMD modes. It is also the well-posed form of Oakley's learnAtilde:
learn the eigenvalues, keep the modes.

## Model

- **Modes.** Global piDMD operator A_g on runs 1–2 (Code 87,
  `long_87_models.mat`), real Jordan basis W, so A_g = W Λ W⁻¹ with real 1×1
  and 2×2 blocks; z = W⁻¹ x̃ (x̃: rank-200 POD state).
- **Step.** Complex pair j with eigenvalue ρ_j e^{iθ_j}: its 2×2 block
  [α β; −β α] uses α = ρ̂ cos θ̂, β = ρ̂ sin θ̂ with
  ρ̂_j = ρ_j exp(a_j(z)), θ̂_j = θ_j + b_j(z). Real eigenvalue λ_j:
  λ̂_j = λ_j exp(a_j(z)). Modes never mix; only eigenvalues change.
- **Network.** Input: standardized z (current state, all 200 coordinates);
  one hidden layer of 256 tanh units; outputs a (one per block) and b (one per
  pair); output layer initialized at zero, so the untrained model **is** global
  DMD (checked to 1e-8 before training).
- **Training.** One-step loss on the standardized POD state (as the snapshot
  NN), weight decay 1e-6, full-batch L-BFGS, 50 iterations, seeds 1–5,
  ensemble (average of the seeds' next states), all pairs of runs 1–2.
  *Deviation from Lusch et al.:* one-step loss (they also used multi-step
  losses), kept for a controlled comparison with Codes 77–90.

## Scoring (run 3, as Codes 77–90)

standard_Q at 1, 5, 10, 20 steps, 235 origins, wins over persistence.
References: global DMD (0.4692, Code 87), snapshot NN alone (0.4405).
Long-run statistics as Code 90 (10 origins, 1,000 steps: finite runs, POD
energy mean and standard deviation, median variance ratio). Saved for the
thesis: learned ρ̂ and θ̂ along one 200-step forecast for the five most
energetic mode pairs.

## Readings stated in advance

1. The learned eigenvalues **help** if the 20-step Q is more than 1% below
   global DMD (< 0.4645).
2. **Competitive** with the snapshot NN if within 1% of 0.4405 (≤ 0.4449).
3. Because modes cannot exchange energy except through state-dependent
   growth rates, we expect a result between the two references; reaching the
   snapshot NN would be a strong result for a DMD-structured model.
4. Long-run: stable if all 10 runs stay finite and mean POD energy is within
   10% of run 3's.

## Amendment before the run (review against Lusch et al., 2026-12-08)

- Lusch et al.'s auxiliary network takes, for each complex pair, the squared
  radius y_j² + y_{j+1}² (and y_i for real eigenvalues), so eigenvalues depend
  on mode amplitudes, not phases; their block is exp(μΔt) times a rotation by
  ωΔt, as ours. Two input arms, both reported, no selection:
  1. **radii** (primary, Lusch-faithful): squared radii of all pairs plus
     real-mode values, so a mode's growth rate and frequency depend on the
     amplitudes of all modes;
  2. **state**: the full standardized z (eigenvalues may also depend on
     phases).
- Lusch et al. also use multi-step prediction and linearity losses (Sp = 30)
  inside an autoencoder; we keep the one-step loss and fixed DMD modes (no
  autoencoder), for a controlled comparison.
- Added reference: snapshot NN alone with d = 1 (run 3 0.4719), same input
  information as these models. The learned-eigenvalue traces use the radii arm.

# Code 98 protocol: improving the linear Koopman model (EDMD-DL, KDL_oo)

Written and committed before the run. Selection on the held-out end of run 2
(training data only); check on run 3; run 4 is not read.

## Base (Code 90, B)

State u = standardized rank-200 POD state; Ψ(s) = [s; g_θ(s)], g_θ 4×200 GELU,
200 outputs; K = Ψ_Y Ψ_X⁺ inside the loss; one-step loss (Buzhardt et al.
Eq. 15, λ = 1); Adam, batch 5,000, one-cycle peak 1e-3, 300 epochs;
forecast x̂_{t+h} = read(K^h Ψ(s_t)).

## Four changes, each tested alone against the base

1. **const:** a constant observable, Ψ = [s; 1; g_θ(s)] (Böger et al. 2026).
2. **lags:** the state is the last five POD states, s_t = [u_t; …; u_{t−4}]
   (1,000 numbers; Ψ has 1,200). K must also shift the lags. Motivation: the
   snapshot NN improves from 0.472 (1 state) to 0.441 (5 states).
3. **multistep:** the state term of the loss is replaced by the mean over
   h = 1…20 of ‖u_{t+h} − read(K^h Ψ(s_t))‖/‖u_{t+h}‖, with K from the batch's
   one-step pairs; the one-step feature term is kept. Trains the forecast that
   is used (Lusch et al. 2018 use multi-step losses).
4. **dmd100:** the state is the 100-mode DMD-selected subspace of Code 86/88
   (training-only global basis W), standardized; forecasts are mapped back
   with W, so the discarded modes count as error.

## Selection (runs 1–2 only)

Train on runs 1–2 without the last 1,000 saves of run 2 (scalings and W from
that set), three seeds per configuration. Holdout metric: free-run POD-space
error relative to persistence at 20 steps, origins every 25 saves (as Codes
84/86/88).

- Stage 1: a change **helps** if its 20-step ratio is more than 1% below the
  base's.
- Stage 2: if two or more changes help, train them combined (three seeds).
- **Chosen:** the lowest 20-step ratio among base, singles and the
  combination; configurations within 1% of the lowest count as tied, and
  ties go to the one with fewer changes.

## Run 3

Retrain the chosen configuration on all of runs 1–2 with five seeds (as Code
90). standard_Q at 1, 5, 10, 20 on the 235 origins, wins over persistence,
anomaly correlation and amplitude at 20 steps. References recomputed in the
run: Code 90 B (0.4404) and the snapshot NN (0.4405). **Improved** if the
chosen model is more than 1% below 0.4404. If the base is chosen, nothing is
retrained and Code 90 stands.

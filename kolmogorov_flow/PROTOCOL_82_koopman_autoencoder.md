# Code 82 protocol: Koopman autoencoder (DMD in a learned latent space)

Written and committed before the run (queued behind Code 81). Validation only
(run 3); run 4 is not read. Option 4 of `notes/dmd_space_options.md`
(Lusch, Kutz & Brunton 2018).

## Model (fixed in advance, no tuning)

- Encoder: standardized POD state u ∈ R^200 → tanh layer (256) → z ∈ R^50.
- Decoder: z → tanh layer (256) → u ∈ R^200.
- Linear latent operator K ∈ R^{50×50} (the latent DMD operator), initialized
  to the identity.
- Loss (equal weights): reconstruction ‖dec(enc(u_t)) − u_t‖², prediction
  ‖dec(K enc(u_t)) − u_{t+1}‖², latent linearity ‖K enc(u_t) − enc(u_{t+1})‖²,
  l2 = 1e-6 on weights.
- 200 L-BFGS (strong-Wolfe) iterations, seeds 1–3, trained on all of runs 1–2
  (same scaling as Code 77). Forecasts averaged over seeds in state space.

## Forecasts (run 3, 235 Code 73 origins)

1. **Global latent DMD:** z_{k+j} = K^j enc(u_k), decoded.
2. **Sliding-window latent DMD:** encode the last 51 states, fit K_k by least
   squares on the 50 latent pairs, advance z with K_k, decode. (DMD in the
   learned space, the latent analogue of the thesis's window operator.)

## Scoring and reading (stated in advance)

Code 73/77 standard_Q at 1, 5, 10, 20 steps; wins over persistence; compared
with Code 77's NN alone at d = 5 (0.4405 at 20 steps) and with reconstruction
error alone (the autoencoder's own floor, reported). If either latent DMD
forecast is below 0.4405 at 20 steps, a learned linear space beats the
direct state NN; otherwise it does not.

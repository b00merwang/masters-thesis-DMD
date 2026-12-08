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

## Outcome (recorded after the run)

Run 2026-12-07 (`long_82/console.txt`). 19,508 training pairs; 200 L-BFGS
iterations per seed (loss still falling at the end).

| run 3, 235 origins | Q at 1 | Q at 5 | Q at 10 | Q at 20 | beats persistence |
|---|---|---|---|---|---|
| Koopman AE, global latent K | 0.3159 | 0.3485 | 0.3961 | 0.4660 | 199 |
| Koopman AE, sliding-window latent DMD | 0.5797 | 0.8245 | 0.9192 | 0.9954 | 0 |
| Autoencoder reconstruction only (floor) | 0.3136 | 0.3134 | 0.3137 | 0.3141 | – |
| NN alone, d = 5 (Code 77) | 0.0970 | 0.2319 | 0.3401 | 0.4405 | 227 |
| Persistence | 0.1049 | 0.2708 | 0.3882 | 0.5106 | – |

Reading, as stated in advance: neither latent DMD forecast is below 0.4405,
so the learned linear space does not beat the direct state NN. The global
latent operator beats persistence at 20 steps (0.466, 199 of 235 origins),
but the autoencoder's own reconstruction error (0.314) is a high floor: its
one-step forecast (0.316) is far worse than persistence (0.105). The fit was
not converged at 200 iterations; a longer fit might lower the floor, but that
would be a new code. The sliding-window latent DMD fails (about 1.0).

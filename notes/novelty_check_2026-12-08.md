# Novelty check (2026-12-08): targeted web searches, not a systematic review

## 1. Forecasting sliding-window operators / the update identity

- The rank-one update of a windowed DMD operator is known: online/windowed
  DMD (Zhang, Rowley, Deem & Cattafesta, SIAM J. Appl. Dyn. Syst. 18, 2019;
  Hemati, Williams & Rowley 2014; streaming DMD revisited, arXiv:2604.02928).
- Window-local Koopman operators are used in ML time-series forecasting:
  Koopman Neural Forecaster (Wang et al., ICLR 2023: global + local
  operators, local from the lookback window), Koopa (Liu et al., NeurIPS
  2023: local operator computed by eDMD in the lookback window, adapted with
  incoming data), and per-window EDMD for nonautonomous systems (Maćešić et
  al. 2018). These compute or adapt operators from data; none we found
  trains a network to output the next window operator and analyses why that
  fails.
- Not found: the error law ‖ΔÃ‖ = ‖Δx‖‖c‖, the non-identifiability of the
  next window operator from operator history, or the result that feedback
  DMD equals frozen DMD on the field. These appear to be the thesis's own,
  pending a systematic search.

## 2. Linear (matrix-power) EDMD-DL on turbulence

- EDMD-DL on Kolmogorov flow exists only for exact coherent states (traveling
  wave, relative periodic orbit; Constante-Amores & Graham, J. Fluid Mech.
  2024, arXiv:2312.03875). Turbulent Kolmogorov flow has been modelled with
  autoencoder + neural flow maps (Pérez De Jesús & Graham, PRF 2023; with
  symmetry charting, PRF 2025), not with a linear Koopman matrix.
- On turbulence models (9-mode MFE, minimal Couette), the linear version is
  reported to drift or diverge (Constante-Amores et al. 2024; Buzhardt et
  al. 2024; Fox et al. 2023), and Böger et al. (2026) find re-lifting usually
  better and fixed dictionaries as good as learned ones under matrix power.
- Not found: a matrix-power EDMD-DL forecast on turbulent Kolmogorov flow at
  hundreds of POD modes that matches a neural flow map, or a fixed-vs-learned
  dictionary comparison there.

## Recommended wording

"To our knowledge" for both claims, with the searches above cited as related
work. A systematic search (Web of Science / Scopus, terms: "windowed DMD"
forecasting neural network; "time-varying Koopman operator" learning;
EDMD-DL turbulence Kolmogorov) should precede submission.

## 3. Second check (2026-12-09): Koopman models on turbulent Kolmogorov flow

Found, so "first Koopman/linear model on turbulent Kolmogorov flow" is NOT
a safe claim:

- Cheng et al., "Learning Chaos in a Linear Way" (PFNN, arXiv:2503.14702,
  ICLR 2025): autoencoder + learned linear latent operators (contraction and
  unitary), 2D Kolmogorov flow on 64×64; compares with a Koopman baseline,
  FNO, MNO, LSTM; emphasizes long-term statistics.
- Koopman neural operator family (Xiong et al., arXiv:2301.10022 and
  KoopmanLab): 2D Navier–Stokes benchmarks incl. long-term prediction.
- Quantum-informed ML (arXiv:2507.19861): a Koopman-based transformer
  surrogate tested on 2D Kolmogorov flow.
- Many neural-operator papers use the 2D Kolmogorov benchmark (DINO,
  compensated KNO, IMNO).

Not found: state-inclusive EDMD-DL with a least-squares K (no autoencoder or
decoder), forecasting by matrix powers on rank-200 POD of long DNS runs,
compared head to head with a neural flow map, a fixed quadratic dictionary
and re-lifting, with pre-registered held-out tests; nor the link to
sliding-window operator forecasting.

Safe wording: "To our knowledge, this is the first test of matrix-power
EDMD-DL (state-inclusive dictionary, least-squares Koopman matrix) on
turbulent Kolmogorov flow, and the first comparison of it with a neural
flow map, a fixed dictionary and re-lifting on held-out runs. Other linear
latent-space and Koopman neural-operator models have been applied to 2D
Kolmogorov flow (Cheng et al. 2025; Xiong et al. 2023)."

## Update 2026-12-10 (Code 103)
The comparison claim stands, but its result changed: with the same 20-step loss, the snapshot NN ties the
linear Koopman model on runs 3-5. Claim accuracy parity ("matches"), not superiority. The "neural flow map"
in the claim wording should be the multi-step-trained NN.

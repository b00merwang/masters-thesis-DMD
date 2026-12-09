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

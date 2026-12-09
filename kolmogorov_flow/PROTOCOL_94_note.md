# Code 94 (descriptive, no pre-registered rule): outcome, 2026-12-08

- Spectra: every seed's K has max |λ| = 1.0000 and 38–41 of 400 eigenvalues
  with |λ| > 0.95 (global piDMD: 80 of 200).
- Seed 1, run-3 origins: the 10 modes carrying most of the 20-step forecast
  are slow, nearly non-oscillating modes (|λ| 0.94–0.995, periods of hundreds
  to thousands of steps, half-lives 12–151 steps). Modes with |λ| > 0.95 carry
  77.6% of the 20-step mode energy; the top three carry 44%.
- Inverse projection checked to 2e-15 (field floor 0.059); figures
  `koopman_modes_top3.pdf` and `koopman_spectrum.pdf` in drive_mirror/long_94.
- Cost per 20-step forecast (5 seeds, MacBook Air): B stepping 21 ms; B
  closed form straight to step 20, 5.9 ms; projected A 50 ms; snapshot NN
  48 ms. Closed form agrees with stepping (asserted).

# Code 101: diagnostic figures for the Koopman (multi-step) model (descriptive, committed before the run)

Purpose: figures for the advisor meeting and thesis. No training, no model choice, no pass rule.
Data: run 3 (validation) only; run 5 is not read again. Models: Code 98 (Koopman multi-step, 5 seeds),
Code 77 (snapshot NN, d = 5), Code 87 (global DMD).

Figures (PNG and PDF in drive_mirror/long_101):
1. Relative error vs horizon in POD space, median and quartiles over run-3 origins (every 20 saves).
2. Phase portraits on the two leading principal directions of run 3: 60 steps and 500 steps from one origin.
3. Fluctuation energy of 500-step forecasts, averaged over 20 origins, relative to the true average.
4. Leading three Koopman eigenfunctions (seed 1): true Re phi(x_{t+20}) vs predicted Re lambda^20 phi(x_t).
5. Residuals of the 200 learned observables under K (h = 1) and K^20 (h = 20).

## Outcome (2026-12-09)
- Median relative error at h = 20 (POD space, run 3, 235 origins): Koopman 0.542, NN 0.564, global DMD 0.597, persistence 0.673. NN is lower up to about h = 5.
- Phase portraits: every model leaves the true path within roughly 20 steps; over 500 steps the Koopman forecast spirals into the mean, the NN and global DMD drift inward more slowly.
- Fluctuation energy / true average at h = 20, 100, 500: Koopman 0.77, 0.38, 0.02; NN 0.80, 0.60, 0.19. Koopman damps slightly more than the NN at h = 20 (but its ACC20 is higher, Code 98).
- Eigenfunctions (seed 1, three largest forecast shares): 20-step correlation of Re lambda^20 phi(x_t) with Re phi(x_{t+20}): 0.89 (|lambda| 0.996), 0.07 (0.965), 0.88 (0.995). Slow eigenfunctions evolve as predicted; the faster one has decayed away.
- Observable residual medians, normalised by each observable's own variation: 0.34 at h = 1, 1.03 at h = 20. Individual learned observables are not predictable 20 steps out; the forecast relies on the state part and the slow eigenfunctions. (The Code 96 closure numbers used a different normalisation.)

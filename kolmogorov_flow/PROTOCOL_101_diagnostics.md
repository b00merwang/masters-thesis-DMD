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

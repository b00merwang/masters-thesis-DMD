# Code 102: does the Koopman innovation predict forecast error? (pre-registered, committed before the run)

Question (H2): the one-step lifted innovation e_t = psi(x_{t+1}) - K psi(x_t) is what drives a window
update of K. Does its recent size, known at the forecast origin, predict how large the 20-step
Koopman forecast error from that origin will be, better than simple baselines?

Data and models: run 3 only (validation; run 5 is not read). Code 98 Koopman multi-step models
(5 seeds, no retraining), Code 77 snapshot NN (secondary target only). Origins o = 51:20:(n-20), as in Code 101.

Indicator (primary), known at o: I_o = mean over t = o-5..o-1 of the seed-averaged relative lifted innovation
||psi_{t+1} - K psi_t|| / ||psi_{t+1}||.
Indicator (secondary): the same with the state part (first 200 entries) only.

Baselines, known at o:
- recent fluctuation energy: mean over t = o-4..o of ||x_t - xbar||^2 (xbar = mean of runs 1-2)
- recent tendency: mean over t = o-4..o of ||x_t - x_{t-1}||

Target (primary): absolute 20-step error of the Koopman ensemble forecast, sqrt(sum_{h=1..20} ||xhat_h - x_h||^2), POD space.
Target (secondary): the same for the snapshot NN.

Statistic: Spearman rank correlation rho between indicator and target. Uncertainty: block bootstrap
over origins (blocks of 5 consecutive origins, 10,000 resamples, rng(1)).

Pass rule (H2 holds) if both:
1. rho(I, target) > 0 with 95% bootstrap interval above 0, and
2. rho(I, target) - max(|rho(energy)|, |rho(tendency)|) > 0 with 95% bootstrap interval above 0
   (baselines get their better sign, computed on run 3 itself; conservative against the indicator).
Otherwise H2 fails on this data. Also reported, no rule: mean target in the top vs bottom fifth of I_o.

Figure: scatter of I_o vs target, and both series over time (drive_mirror/long_102).

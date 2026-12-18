# Code 137 protocol: scale-by-scale calibration of 1,000-mode Koopman forecasts

Status: **APPROVED** by Brandon (2026-12-18 14:55), after a fourth check focused on leakage (below). Code:
`kolmogorov_flow_137_calibration.m`. Not run.

Why: Code 133 showed the rank-1000 random-feature EDMD forecast loses accuracy on the large scales and lets the small
scales die out. Weather models fix the analogous problems by post-processing forecasts per lead time (model output
statistics) and by correcting spectral amplitude (Subich et al. 2025, AMSE). Calibrating a Koopman/EDMD forecast scale
by scale and lead by lead was not found in the literature check of 2026-12-18.

## New sealed test run

Run 18 (started 2026-12-18 14:55): Code 62 save at step 250000 (unused; neighbours used at 240000 and 270000; the first 250 saves of every run are
discarded, 25 time units, about 8 Lyapunov times), same binary and inputs as run 17, 5,251 saves. Sealed until this
code is frozen and dry-run: only save count and file sizes are looked at.

## Data

Training: runs 1, 2, 10-15. Calibration (fitting the factors below) and every choice: runs 8+9. Test: run 18, once.
Basis: the rank-1000 basis of Codes 133/135/136 (first 200 modes = Code 71's rank-200 basis).

## Base models (refitted on the 8 training runs, Code 129 settings: energy-weighted inputs, N = 10000, ridge 1e-6,
relaxed beta = 0.1, 5 seeds, forecast = seed mean)

- Rank 1000 in one model (the 1,000-mode model of Code 133).
- Rank 200 (the thesis' best model).

## Calibration A (decision): per-scale, per-lead scaling toward climatology

Coordinates are grouped by wavenumber block of the basis and, within a block, into the first-200 (large) and
beyond-200 (small) modes: at most 40 groups g. For each group and lead h = 1..40, one factor
c_{g,h} = sum <F'_g, T'_g> / sum <F'_g, F'_g> over all calibration origins (runs 8+9, every 20 saves),
where F' and T' are the forecast and the truth minus the training mean. Calibrated forecast: m + c_{g,h} F'_g.
This is the mean-square-optimal rescaling for each group and lead (it can shrink toward the mean or amplify), fitted
only on runs 8+9. The same procedure is applied to rank 200 (its groups are the first-200 parts).

## Calibration B (description only): spectral amplitude matching

For each group and lead, one factor b_{g,h} = sqrt(training mean energy of the group / mean forecast energy of the
group at lead h on the calibration runs) restores the energy the forecast loses on average, phases and sample-to-sample
variation kept.
This restores realistic small-scale energy by construction and must raise the squared error at long leads (the
"double penalty"), so it is reported, not decided: AMSE (Subich et al. 2025, computed per group: amplitude term plus
2 max(P_f, P_t)(1 - coherence)), the energy ratio by scale at h = 5, 20, 40, and Q20.

## Decisions on run 18

1. **Calibration helps the 1,000-mode model:** calibrated rank-1000 Q20 lower than uncalibrated rank-1000 Q20 by more
   than 1%, 95% block-bootstrap interval below 0.
2. **1,000 modes without losing accuracy:** calibrated rank-1000 Q20 not worse than calibrated rank-200 Q20 by more
   than 1% (upper end of the interval below +1%). Calibrated against calibrated, so rank 200 gets the same help.

Reported: Q2, Q5, Q40 for all four (two models, with and without A); small-scale skill against climatology at
h = 1, 2, 5, 10, 20, 40 with and without A; the factors c_{g,h} (how much each scale is shrunk or amplified per lead);
Calibration B as above; cost of the calibration (fit and apply).

## Self-check notes

- A bad model cannot pass decision 1 by construction: the factors come from runs 8+9 and are tested on run 18; if the
  base forecast's scale errors are not systematic, calibration does nothing or hurts. Decision 1 alone is a weak bar
  (uncalibrated rank 1000 is 5% worse than rank 200 in Code 133), so decision 2 is the real test.
- Calibration B passes energy checks by construction; that is why it decides nothing.
- Limitations: one test run (about 245 autocorrelated origins); runs 8+9 are used for fitting a fourth time
  (Codes 129, 133, 135); about 1,600 factors per model fitted from about 490 origins x many coordinates per group.

Dry run first (runs 6-7 stand in for run 18, runs 3-4 for the calibration runs, tiny settings), frozen commit
recorded here, then the real run, one job at a time, after Code 136.

Not allowed: any change after run 18 is read, a second look, any fitting on run 18.

## Leakage check (2026-12-18 15:00, training and hold-out runs only)

All runs use the same random-phase forcing sequence counted from each run's start (the solver's default random seed),
so runs could in principle synchronize. Checked on runs 8 vs 9 and 10 vs 11 (rank-200 coordinates every 100 saves):
the distance between the two runs at equal relative time (1.365, 1.529, in units of the rms state) equals the distance
with a 137-save shift (1.379, 1.507), close to the independent value 1.41; correlations 0.04 vs 0.02 and -0.20 vs -0.17.
The shared noise does not make runs similar, so test runs are independent of training and calibration runs.

## Amendment 1 (2026-12-18, before the real run): calibration B made lead-dependent

The dry run showed that rescaling every forecast to the training mean energy (the first wording of calibration B) also
distorts accurate short-lead forecasts whose true energy differs from the mean. Calibration B is now one factor per
group and lead fitted on the calibration runs (above), restoring only the average lost energy. Calibration B decides
nothing; the decisions and calibration A are unchanged. Dry run repeated.
Second dry run passed (15:08-15:22, `long_137_dry`; numbers not results). **Frozen code: commit 6f02f6b.** The real run
is queued in `queue_136_137.ps1` to start when run 18 is complete and Code 136 has exited.

## Sources of the calibration ideas

- Calibration A, per lead time and fitted on past forecasts: model output statistics, Glahn & Lowry (1972), J. Appl.
  Meteor. 11, 1203-1211. Per spatial scale: the "optimal blurring" verification of GraphCast, Lam et al. (2023),
  Science 382, 1416-1421 (as discussed by Subich et al. 2025).
- Calibration B and the AMSE score: Subich, Husain, Separovic & Yang (2025), ICML, PMLR 267, 57191-57211.
- Applying these to EDMD/Koopman forecasts of a turbulent flow was not found in the literature check of 2026-12-18.

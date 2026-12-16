# Code 119 protocol: energy-weighted dictionary inputs at rank 200, and a fresh-run check

Written and committed before `kolmogorov_flow_119_energy_weighting_control.m` is run. Follow-up to Code 118, where
rank 300 with energy-weighted inputs (300B) beat rank 200 by 5-6%, but energy weighting was never tried at rank 200,
so the gain could come from the weighting alone.

## Models (random-feature EDMD, Code 110 setting otherwise; seeds 1-5; fits on all of runs 1-2; no training)

- **200std**: rank 200, standardized inputs (the thesis model; reproduces 0.4145 / 0.4741).
- **200B**: rank 200, energy-weighted inputs (centred, divided by one common scale: the root-mean-square of the
  per-coordinate standard deviations), exactly as Code 118 variant B.
- **300B**: rank 300, energy-weighted inputs (Code 118's chosen model; reproduces 0.3896 / 0.4499).
Bases: Code 117 (bases_117.mat). Score: standard Q_h (pooled h = 1..20, with truncation); per-origin 20-step
errors for comparisons; 95% block bootstrap (blocks of 5, 10,000 resamples, rng(1)).

## Pre-registered questions (runs 3 and 4)

1. **Does weighting alone help?** 200B vs 200std: "weighting helps" if better by more than 1% with the interval
   below 0 on both runs; "hurts" if worse by more than 1% with the interval above 0 on both; else "tie".
2. **Do more modes help once inputs are weighted?** 300B vs 200B, same rule: "more modes help", "hurt" or "tie".

## Fresh runs 6 and 7 (never used to choose anything; read before only by Code 114)

Saves after discarding the first 250, as Code 114; origins every 20 saves from save 51. Pooled runs 6-7
(37 origins): 200B vs 200std and 300B vs 200std. "Confirmed" if the pooled interval lies entirely below 0;
otherwise "not confirmed". Per-run tables reported.

No hold-out selection is needed: all comparisons are fixed in advance.

## Outcome (recorded after the run, 2026-12-16)

Ran on the Mac in 27 minutes; 200std and 300B reproduce Codes 115/118 exactly.

Q_20 (pooled h = 1..20, with truncation):

| | Run 3 | Run 4 | Run 6 | Run 7 |
|---|---|---|---|---|
| 200std (thesis model) | 0.4145 | 0.4741 | 0.3813 | 0.4855 |
| **200B (energy-weighted inputs)** | **0.3878** | **0.4494** | **0.3515** | **0.4400** |
| 300B | 0.3896 | 0.4499 | 0.3537 | 0.4451 |
| Persistence | 0.5106 | 0.5712 | 0.4755 | 0.5886 |

**Q1 (pre-registered): "weighting helps"**: 200B vs 200std -6.3% [-7.2, -5.5] (run 3), -5.3% [-6.2, -4.5] (run 4).
**Q2 (pre-registered): "tie: more modes"**: 300B vs 200B +0.5% [+0.2, +0.7], +0.2% [-0.0, +0.5].
**Fresh runs 6+7 pooled (37 origins): confirmed**: 200B vs 200std -8.4% [-10.2, -7.0]; 300B vs 200std -7.5% [-9.3, -6.3].

Reading: the whole Code 118 gain comes from energy-weighting the dictionary inputs; extra POD modes add nothing
once the inputs are weighted (300B helps only at one step, 0.081 vs 0.088, through its lower truncation floor).
New best model: random-feature EDMD at rank 200 with energy-weighted inputs, 6-8% below the thesis model on
every test run, and the lowest error of any model in this project. Caveat: the weighting was proposed after
seeing Code 117; its first test (Code 118) chose it on the hold-out, and this code confirms it on runs 6-7,
which played no part in any choice.

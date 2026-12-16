# Code 118 protocol: more POD modes with a better-fed dictionary

Written and committed before `kolmogorov_flow_118_rank_dictionary_inputs.m` is run. Follow-up to Code 117, where
ranks 300 and 400 were 2-4% worse than rank 200. One suspected cause: every POD coordinate is standardized to unit
variance before entering the random features, so the many weak small-scale modes count as much as the energetic
ones. This code separates "the extra modes are unpredictable" from "standardization diluted the dictionary".

## Variants (random-feature EDMD, Code 110 setting otherwise: fourier, N = 5000, scale 0.25, ridge 1e-6, seeds 1-5)

The state that K evolves always holds all r modes (r = 300 or 400, Code 117 bases, rebuilt from bases_117.mat).
Only the input to the random features changes:
- **A, large-scale inputs**: the features see only the 200 coordinates of the rank-200 subspace (standardized as
  before); W is N x 200 scaled by 1/sqrt(200).
- **B, energy-weighted inputs**: the features see all r coordinates, centred and divided by one common scale
  (the root-mean-square of the per-coordinate standard deviations), so each mode keeps its relative energy;
  W is N x r scaled by 1/sqrt(r).
Baseline: rank 200, Code 110 setting (reproduces Codes 115/117: 0.4145 / 0.4741).

## Scores, selection and decision

As Code 117: Q_h (primary, pooled h = 1..20, with truncation), E200 (first 200 modes), Floor.
Selection on the run-2 hold-out (fits on runs 1-2 without its last 1000 saves, seeds 1-2) among the five
candidates {rank 200, 300A, 300B, 400A, 400B}; lowest hold-out Q_20 wins, ties within 1% go to rank 200.
Test on runs 3 and 4 (fits on all of runs 1-2, seeds 1-5); chosen vs rank 200 on per-origin 20-step errors,
95% block bootstrap (blocks of 5, 10,000 resamples, rng(1)):
- "more modes help (variant)": better by more than 1% with the interval below 0 on both runs;
- "more modes hurt (variant)": worse by more than 1% with the interval above 0 on both runs;
- otherwise "tie"; if rank 200 is chosen: "no gain on the hold-out". All variants reported either way.

## Not done

No retuning of scale or ridge per variant; no networks retrained.

## Outcome (recorded after the run, 2026-12-16)

Ran on the Mac in 47 minutes. Rank-200 baseline reproduces Codes 115/117 exactly (0.4145 / 0.4741).

Hold-out Q20: rank 200 0.3830; 300A 0.3839; **300B 0.3698**; 400A 0.3842; 400B 0.3698 -> **300B chosen**
(400B ties it; the smaller rank wins).

| Runs 3 / 4 | Q_1 | Q_20 | E200_20 | Floor_20 | vs rank 200 (Q_20 per origin) |
|---|---|---|---|---|---|
| Rank 200 | 0.106 / 0.121 | 0.4145 / 0.4741 | 0.410 / 0.469 | 0.063 / 0.067 | |
| Rank 300, A | 0.099 / 0.114 | 0.4159 / 0.4749 | 0.411 / 0.470 | 0.045 / 0.048 | +0.3% / +0.2% |
| **Rank 300, B** | **0.081 / 0.094** | **0.3896 / 0.4499** | **0.385 / 0.445** | 0.045 / 0.048 | **-5.9% [-6.8, -5.1] / -5.1% [-6.1, -4.2]** |
| Rank 400, A | 0.097 / 0.112 | 0.4178 / 0.4762 | 0.413 / 0.472 | 0.036 / 0.038 | +0.8% / +0.5% |
| Rank 400, B | 0.079 / 0.093 | 0.3921 / 0.4504 | 0.387 / 0.446 | 0.036 / 0.038 | -5.3% / -4.9% |
| Persistence | 0.105 / 0.116 | 0.5106 / 0.5712 | | | |

**Decision (pre-registered rule): "more modes help (rank 300, B, energy-weighted inputs)"**, by 5-6% on both runs.

Reading, with a caveat that the rule does not resolve:
- Variant A (same features as rank 200, K also tracks the small scales) changes nothing (+0.2 to +0.8%): keeping the
  small scales in the state neither helps nor hurts.
- Variant B gains 5-6% and also improves the error in the first 200 modes (0.410 -> 0.385), at every horizon
  including one step (0.106 -> 0.081). At the same rank, B beats A by about 6%, so most of the gain comes from
  **energy-weighting the dictionary inputs, not from the extra modes**. Code 117's loss was caused by standardization.
- Confound: energy-weighted inputs were not tried at rank 200, so this code cannot say how much of the 5-6% needs
  more modes at all. A rank-200 B control is the necessary follow-up before the thesis claims "more modes help".
- Run 4 has now been scored eleven times; the 6-7 fresh runs were not used.

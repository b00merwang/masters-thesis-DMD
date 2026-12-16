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

# Code 68 protocol: a finely sampled Kolmogorov record

Written and committed before the run.

## Why

`diag67` showed that at the original spacing (100 solver steps = 0.2 time
units per snapshot) no model learns the one-step map forward in time from
about 1,800 snapshots, although the twin runs show the flow is nearly
deterministic. This record saves the same solution 10 times more often.

## Generation (real solver output; nothing is interpolated)

Same compiled random-phase code0 as Code 62, same case1 settings
(256 x 256, nu = 1e-3, dt = 0.002), started from original bin01500
(`diablo.start`, inside the Code 63 fitting period). Only the output
interval changes: SAVE_FLOW_INT = 10 (0.02 time units), 100,000 steps
(200 time units, 10,000 saves), in `drive_mirror/fine_run/`.

Because the run is not bit-for-bit reproducible across launches (twin test:
0.08–0.8% over 50 coarse snapshots), this is a new realization of the flow.
It tracks the old record only briefly; it is not a copy of bin01501–04500.

## Splits, fixed now (fine save index j = 1..10000, time 0.02 j)

- Fitting: j <= 6000 (time 0–120).
- Validation: 6001–8000 (time 120–160).
- **Untouched test: 8001–10000 (time 160–200).** Not read, plotted or
  summarized beyond count, size and finiteness until a test protocol is
  committed.

## Rules for later codes on this record, fixed now

- Forecasts are scored at the same physical horizons as before: 0.2, 1, 2
  and 4 time units (10, 50, 100, 200 fine steps). A result at 20 fine
  steps (0.4 time units) is not compared with earlier 20-step results.
- The DMD window keeps its physical length of 10 time units (500 fine
  pairs) unless a later protocol states and justifies a change.
- The old coarse test block bin03601–bin04500 remains untouched.

## Outcome (recorded after the run)

Finished 2026-12-04 evening: 10,001 saves (steps 0–100000 every 10), all
705,952 bytes, normal exit, no NaN or error lines in the log
(`fine_68/run_summary.txt`). Saves 8001–10000 (the test segment) were
checked only for count and size. Code 69 used saves j <= 6000 only.

# Code 70 protocol: four long Kolmogorov runs (more independent data)

Written and committed before the runs were launched.

## Why

Codes 64–69 and the follow-up checks indicate that learned models fail
forward in time because the record holds too few independent states
(decorrelation about 1–2 time units, so a few hundred independent
examples of a 200-dimensional map), not because of rank or sampling
interval. These runs multiply the independent data.

## Generation (real solver output)

Same compiled random-phase code0 and case1 settings as Code 62, original
spacing (SAVE_FLOW_INT = 100, 0.2 time units), N_TIME_STEPS = 1,500,000
(up to 15,000 saves, 3,000 time units) per run, four runs in parallel in
`drive_mirror/long_run_1` … `long_run_4`. Start states are Code 62 saves
inside the Code 63 fitting period: steps 10000, 50000, 90000, 130000
(bin01600, bin02000, bin02400, bin02800). No run starts from, or reads,
the old test block bin03601–bin04500. Runs may be stopped early; whatever
is saved is used, and the stopping point is recorded.

## Use, fixed now

- The first 250 saves (50 time units) of each run are discarded: they are
  still close to the Code 62 record they started from.
- **Runs 1 and 2: fitting.** Run 3: validation. **Run 4: untouched test**:
  not read, plotted or summarized beyond count, size and finiteness until
  a test protocol is committed.
- Forecast horizons and the 10-time-unit DMD window as in Codes 63–67
  (20 saves = 4 time units; 50 pairs).

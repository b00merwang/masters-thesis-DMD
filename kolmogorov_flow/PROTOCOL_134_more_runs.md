# Code 134 protocol: five more runs (more training data for high-rank models, and a new sealed test run)

Written and committed before generation. Brandon's direction: the model must work with many POD modes (1000+),
and bigger models need more data (Code 126: halving the data cost 8-12% at rank 200).

## Generation (as Code 128)

Same binary and input files as run 4; start states from the Code 62 record at steps 30000 (run 12), 70000 (run 13),
110000 (run 14), 150000 (run 15) and 200000 (run 16), none used before (used: 10000-300000 in Codes 70, 100, 106,
128 at 10000, 50000, 90000, 130000, 160000, 170000, 180000, 210000, 240000, 270000, 300000). First 250 saves
discarded. Targets: 9,251 saves for runs 12-15, 5,251 for run 16. Five runs in parallel, queued after Code 133
(one job at a time).

## Use, fixed now

- Runs 12-15: training data (with runs 1, 2, 10, 11 this roughly doubles the training data again).
- **Run 16: new sealed test run** (runs 8-9 were read by Code 129 and Code 133). Not read beyond save count and file
  size until a protocol for the high-rank comparison is committed with frozen code, as in PROTOCOL_128.

## Amendment 1 (2026-12-18, before any run was read): move from the MacBook to a Windows PC

The Mac runs were stopped at 08:30 (runs 12-16 at 3815, 3817, 3807, 3816, 3816 saves; every file full size) and
copied to a Windows PC (Ryzen 9 7940HS). Each run continues from its last Mac save with the same sources, edits and
input files, rebuilt with MSYS2 gfortran (`diablo_matlab/fortran_check/build_windows.sh`; the deterministic build
matches the MATLAB port to 3.5e-16 after 20 steps). Only N_TIME_STEPS changed, set so each run stops by itself at its
target (9,251 or 5,251 saves); the Mac input is kept as `input_mac.dat`. On restart the solver rewrites the last Mac
save; the rewritten file is identical to the Mac file (difference 0) for all five runs. The random-phase forcing draws
new phases after the restart, so the continuation is a statistically identical, not bitwise identical, trajectory.
Started 10:08; first saves look like the Mac saves (relative change per save 0.21 vs 0.20, |omega| 3.2 vs 3.3, run 12).
Run 16 was read only for these checks on its restart file and save count (no forecasting use).

## Amendment 2 (2026-12-18, before any run was read for modelling): second interruption

Run 16 reached its target (5,251 saves) at about 10:30. At 10:32 the MATLAB session that had launched runs 12-15
restarted and took the solvers with it (Ctrl-C in their logs, `run_win_part1.log`); they stopped at 5235, 5269, 5234
and 5248 saves, every file full size. Restarted at 10:47 from their last saves exactly as in amendment 1 (rewritten
restart files identical to the originals, difference 0), now as detached processes that do not depend on MATLAB.

## Amendment 3 (2026-12-18): third interruption

At 12:12 the Claude desktop app restarted and took the solvers (runs 12-15 at 8658, 8709, 8653, 8631 saves, all files
full size) and the queue with it. Restarted at 12:24 from their last saves as before (rewritten restart files identical,
difference 0), this time launched through the Windows shell (`START_RUNS.bat`) so they no longer depend on the Claude
app or MATLAB.

# Code 62 protocol: a new Kolmogorov record from the MATLAB Diablo port

Written and committed before any port snapshot was generated.

## Why a separate record

The MATLAB port (`diablo_matlab`, generated with ChatGPT Edu) reproduces the
100-step (0.2 time unit) spacing of the original BIN files but drifts from
them by about 1% per interval (`diablo_matlab/README.md`). Its snapshots are
therefore a new, self-consistent record and are **not** appended to the
original one.

## Generation

`diablo_matlab/generate_port_record.m`: start from original `bin01500`,
case1 settings (dt = 0.002), one BIN file every 100 steps, 3000 files
(`port00001`–`port03000` in the analysis; stored as `bin00001`–`bin03000` in
`drive_mirror/diff_port/bin`).

## Split, fixed now

- Files 1–100: discarded as transition from the original record's state.
- Files 101–2100: fitting and validation (2000 snapshots). Basis, scales,
  model fitting and every selection use only these.
- Files 2101–3000: **untouched test block** (900 snapshots). Not read, plotted
  or summarized until the methods, settings and test protocol are committed
  under a later code number.

The only checks allowed on the test block before then are file count, file
size and that each file reads as finite numbers.

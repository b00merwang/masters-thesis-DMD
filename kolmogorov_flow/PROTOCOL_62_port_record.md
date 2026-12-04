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

## Generation log

- 2026-12-04 09:56: generation started.
- 10:38: the Mac restarted and the run stopped after file 1101 (all 1101
  files complete and the right size). Resumed with
  `generate_port_record_resume.m` from file 1101, which recomputes the
  streamfunction from vorticity, the same restart operation as at file 0.
  Files 1102 onward are in `diff_port/part2/bin`. The restart point lies in
  the fitting block. Later runs use `caffeinate -i` to prevent idle sleep.
- 11:35 (approx.): the resumed run finished. Files 1–3000 are contiguous
  (1–1101 in `diff_port/bin`, 1102–3000 in `diff_port/part2/bin`), all
  1,572,872 bytes and all finite. No other look at the data has been taken.
  Consoles and the part-2 snapshot list are in `kolmogorov_flow/port_record_62`.

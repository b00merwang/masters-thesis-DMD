# Code 62 protocol: extending the original Kolmogorov record with the Fortran

Written and committed before any extension snapshot was generated
(first committed as Protocol 66, `8a2d049`; renumbered to 62 when the
earlier Codes 62–65 were removed).

## Generation

The compiled code0 with its commented-out random-phase forcing switched on
(`diablo_matlab/fortran_check/build_randphase.sh`), which reproduces the
original BIN record to about 3e-4 over four intervals. It starts from the
original bin01500, uses the case1 settings (256 x 256, nu = 1e-3,
dt = 0.002), and saves the spectral state every 100 steps (0.2 time units),
3000 times. The saved states are converted to BIN files bin01501–bin04500
([u, omega, w], the original layout) in `drive_mirror/diff_ext/`.

## Use

The extended record is original bin01000–bin01500 followed by
bin01501–bin04500.

- **Untouched test block: bin03601–bin04500** (900 snapshots). Not read,
  plotted or summarized beyond file count, size and finiteness until the
  methods and the test protocol are committed under a later code number.
- **Fitting and validation: bin01000–bin03600.** The split and every model
  choice use only these files.

The conversion to BIN is checked against the original files: the same
conversion applied to the Fortran state at bin01500 must reproduce the
original bin01500.

## Outcome (recorded after generation)

Run finished 2026-12-04: 3000 saves (steps 100–300000), normal exit, no
errors. Converted with `diablo_matlab/convert_saved_to_bin.m` from the
stored CU1, COm, CU3 coefficients. Console and run log:
`extended_record_62/`.

- Start state vs original bin01500: 3.5e-16 (conversion check passed).
- Seam: relative omega change 1500→1501 is 0.263, against 0.265 for the
  original 1499→1500 and 0.261 for 1501→1502 (no jump).
- 3000 files, all 1,572,872 bytes, none with nonfinite values. Nothing else
  was computed from bin03601–bin04500.

# Code 63 protocol: preparing the extended Kolmogorov record

Written and committed before `kolmogorov_flow_63_extended_prepare.m` was run.
Preparation and baselines only: no forecasting model is trained here.

## Data

Snapshot s = 1..2601 is bin(999+s): original bin01000–bin01500 followed by
the Code 62 extension bin01501–bin03600. The velocity snapshot is
[u(:); w(:)] (BIN fields 1 and 3), as in Code 1.

- Fitting: s = 1..2001 (bin01000–bin03000).
- Validation: s = 2002..2601 (bin03001–bin03600).
- Untouched test: bin03601–bin04500. Not read by this code.

## Basis and operators (same construction as Codes 36/46, refitted)

- Fourier transform along grid dimension 2, POD within each wavenumber
  block, real dimensions allocated by energy (Code 36 `allocateRanks`),
  rank r = 50. The basis uses fitting snapshots only.
- Shift-equivariant piDMD (exact least squares within each block) on
  windows of w = 50 snapshot pairs, for every window end s = 51..2601.

## Baselines (validation only)

Origins s = 2001:20:2581 (bin03000–bin03580, 30 origins), horizons
1, 5, 10, 20 steps. Reported once, standard_Q (full-field error including
the projection energy, as in Codes 46–61):

- frozen DMD (origin operator held fixed),
- measured future operators (diagnostic upper reference),
- persistence (field held fixed),
- projection floor.

Checks: Parseval of the transform, the block packing, the shift
commutator, a pinv refit at three window ends, and that every window
is full rank.

## Outcome (recorded after the run)

Run 2026-12-04 (`extended_63/console.txt`). The first launch stopped on a
variable-name clash (`V` reused) before any baseline was computed; the fix
renamed the eigenvector variable only.

- Basis: 6 wavenumber blocks, q = 280 coefficients. Projection error 0.203
  on fitting snapshots, 0.243 on validation (max 0.366).
- Checks: Parseval 7e-16, packing 5e-16, shift commutator 3e-17, pinv
  refit 9e-16; every window full rank (max condition 126 fitting, 161
  validation).
- Validation baselines, standard_Q pooled to 20 steps: frozen DMD 0.674,
  measured future operators 0.383, persistence 0.490, projection floor
  0.243. A forecast beats persistence at 20 steps if it closes more than
  63% of the frozen-to-measured gap (76% was needed on the original
  record). At 1–5 steps persistence (0.100, 0.261) is below the
  projection floor, so no rank-50 forecast can beat it there.

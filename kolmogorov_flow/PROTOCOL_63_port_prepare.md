# Code 63 protocol: prepare the port record for operator experiments

Written and committed before Code 63 read any port snapshot beyond the
Protocol 62 file checks.

## Data used

Port files 101–2100 only (Protocol 62 fitting/validation block), called
analysis snapshots 1–2000. Files 1–100 are skipped; files 2101–3000 are not
read.

- **Fitting:** analysis snapshots 1–1600. The basis, rank allocation and
  operator scales use only these.
- **Validation:** analysis snapshots 1601–2000.

## Construction (same method as Codes 1, 30, 36, 37, 46)

- Snapshot = uncentered velocity [u; w] (BIN fields 1 and 3), 256 x 256.
- Fourier/POD basis along grid dimension 2, total real rank 50, ranks
  allocated across wavenumbers by fitting energy with conjugate pairs kept
  together (Code 36 rule). Per-wavenumber POD from fitting snapshots only.
- Exact shift-constrained piDMD block operators on windows of 50 pairs, for
  every window ending at analysis snapshots 51–2000.
- Fitting-only operator scales (mu, sigma, delta) from windows ending at
  ≤ 1600.
- Field-error geometry (field, projection, unresolved and persistence
  energies) for validation origins 1600, 1620, …, 1980 (20 origins, 20
  steps) and rolling targets 1601–2000.
- Baselines: frozen DMD, measured future operators, previous-operator
  rolling control.

## Output

`drive_mirror/port_record_63/window_050.mat` with the same `C` layout as
Code 46, so Codes 56–58 can run on it with new origins. No model is fitted
or selected in Code 63.

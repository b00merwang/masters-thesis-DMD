# PROTOCOL 113 — Data integrity: are the saved flow fields real solver output? (descriptive)

Registered 2026-12-11, before running. Prompted by reports of papers whose data were made with random-number generators.

**Question.** Does each saved Kolmogorov snapshot follow from the previous one under the Navier–Stokes solver?
Random or fabricated fields cannot pass this.

**Method.** For runs 1–5, five consecutive save pairs (k, k+1) spread evenly through each run. Read save k
(diablo_restart), prepare the state as diablo_verify does, advance 100 steps with the MATLAB port (diablo_step,
case1 settings, dt from the config; one save interval = 0.2 time units), and compare the vorticity with save k+1.

**Measures.** Relative L2 error of vorticity: ‖ω_stepped − ω_saved(k+1)‖ / ‖ω_saved(k+1)‖. Controls:
(a) persistence, ‖ω(k) − ω(k+1)‖ / ‖ω(k+1)‖; (b) a fake field with the same energy spectrum as save k+1 but
random Fourier phases (rng(113)), compared with save k+1.

**Pass rule (fixed now).** Integrity passes for a pair if the stepped error is below 1% of the persistence
error. If the MATLAB port and the Fortran build differ (single-precision constants are known), a small
mismatch is expected; it is reported as is.

**No model is trained or scored.** Run 5 raw fields are read for this check only (third read; no forecast scored).

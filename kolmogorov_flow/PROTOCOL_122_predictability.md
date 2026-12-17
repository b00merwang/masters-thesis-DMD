# Code 122 protocol: how predictable is the flow itself? (twin experiments with the Fortran solver)

Written and committed before `kolmogorov_flow_122_predictability.m` is run. A measurement, not a model comparison:
it asks how far ahead even the exact equations can forecast this flow when the starting state is slightly wrong,
to put the data-driven models' errors in context.

## Design

- Solver: the `diablo_randphase` binary and `input.dat` stored with run 3 (as Code 113b), N_TIME_STEPS set to 4000
  (8 time units, 40 saves of 0.2).
- Four starts on run 3: saves 611, 1411, 2011 (the Code 112 start) and 2811.
- From each start, six solver runs:
  - **A**: the saved state unchanged (reference);
  - **A2**: the same again (checks that the solver, including its random forcing, is deterministic);
  - **P6, P4, P2**: vorticity perturbed by a random field with the flow's own spectrum, of relative size 1e-6,
    1e-4 and 1e-2 (velocities recomputed from the perturbed vorticity, so the state stays incompressible);
  - **T200**: the state rebuilt from its 200 POD coefficients (the information the data-driven models start from).
- Consistency check before any run: velocities recomputed from the stored vorticity must equal the stored
  velocities (relative difference < 1e-10), otherwise the run stops.

## Measurements (no decision rule)

- Relative velocity error of each twin against A after 1, 2, ..., 40 saves, averaged over the four starts.
- A against the saved run-3 data (does the solver reproduce the archived run, including its random forcing?).
- **Error-growth rate** (largest Lyapunov exponent estimate): slope of log(error) against time for P6 while its
  error is between 1e-5 and 1e-2; the **Lyapunov time** is its inverse.
- **Predictability time**: first time each twin's error exceeds 0.5 (half the field wrong).
- Comparison with the best data-driven model (random-feature EDMD, rank 200, energy-weighted, Code 119), forecast
  from the same four starts, error against the saved data: is the model's error close to T200's (the exact
  equations started from the same 200 modes)?

## Amendment (2026-12-16, before any solver run)

The first launch stopped at the consistency check: the stored velocities differ from those recomputed from the
stored vorticity by 7.2e-4 (relative; the vorticity recomputed from the stored velocities differs by 1.1e-3), so the
solver's restart files are consistent only to about 1e-3. A perturbation of 1e-6 is meaningless against that. Change:
every twin, including the reference A and the repeat A2, now starts from the vorticity-consistent state (stored
vorticity, velocities recomputed from it). The stored, slightly inconsistent state is run once more as "Araw" and
reported against A and against the saved data. The check's threshold is relaxed to 1e-2. Nothing else changes.

## Outcome (recorded after the run, 2026-12-16)

Ran on the Mac in 73 minutes (four starts, about 150 s per solver run). Figure: kolmogorov_flow_122_results/predictability.png.

Relative velocity error, mean of the four starts:

| | t = 1 | t = 2 | t = 4 | t = 8 | reaches 0.5 |
|---|---|---|---|---|---|
| P6 (1e-6) | 1.1e-3 | 1.7e-3 | 3.1e-3 | 8.2e-3 | no (by t = 8) |
| P4 (1e-4) | 7.1e-4 | 1.1e-3 | 2.1e-3 | 5.2e-3 | no |
| P2 (1e-2) | 1.1e-2 | 1.8e-2 | 3.8e-2 | 1.0e-1 | no |
| **T200** (exact equations from the 200-mode state) | **0.070** | **0.093** | **0.169** | **0.452** | no |
| **Best model** (random features 200B, K^h, Code 119) | **0.228** | **0.348** | **0.470** | **0.566** | **t = 4.8** |
| A vs archived run 3 | 1.1e-3 | 1.1e-3 | 2.4e-3 | 7.6e-3 | |

Determinism: A2 differs from A by up to 6e-3 to 9e-3 (max over 8 time units, per start), and A differs from the archived
data by about 1e-3 at t = 1, growing like A2. **The solver is not bit-for-bit repeatable** (its random-phase forcing
or threading), so there is an error floor of about 1e-3 that grows at the flow's rate.

Error-growth rate, pre-registered estimate from P6: 0.32 per time unit (Lyapunov time 3.2). **This estimate is not
valid as planned**: P6 and P4 sit on the solver's own non-determinism floor (both curves track A vs archived in the
figure), so their growth is that of the floor. Description, not part of the plan: P2 is well above the floor and
grows from 1.13e-2 at t = 1 to 1.02e-1 at t = 8, i.e. 0.31 per time unit (Lyapunov time about 3.2), the same rate;
extrapolated, a 1% starting error would reach 0.5 near t = 13.

Reading:
- **The model is far from the flow's predictability limit.** From the same 200-mode information, the exact equations
  have error 0.17 at four time units and 0.45 at eight; the best model has 0.47 and 0.57 (and passes 0.5 at 4.8).
  The re-lifted model (Code 123) lowers the model's error by 6-10% but stays far above T200. So the 4-time-unit
  limit seen in Codes 117-120 is a limit of the models, not of the flow: in principle the 200-mode state carries
  enough information to forecast about twice as far.
- T200's error grows slowly for about five time units, then faster: the discarded small scales regenerate from the
  large ones at first, and their errors reach the large scales later.
- Caveats: four starts only; T200 is a "perfect model" bound (exact physics), not something a data-driven model
  can be guaranteed to reach; the P6 / P4 rows measure the solver's floor, not the flow.

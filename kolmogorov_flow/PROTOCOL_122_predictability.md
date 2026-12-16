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

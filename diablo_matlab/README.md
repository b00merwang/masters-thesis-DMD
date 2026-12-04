# MATLAB port of the supplied Diablo turbulence case

Open this folder in MATLAB and run:

```matlab
run('run_diablo_matlab.m')
```

This first runs `diablo_verify`, then advances the supplied 256 x 256 restart
for **20 steps**. Figures appear in MATLAB. No separate FFTW installation or
Deep Learning Toolbox is needed. MATLAB R2021a or later is recommended.

## Scope

This translates the active `Turb` / `diff` / `HD`, `NY=1`, `TIME_AD_METH=1`
configuration from the supplied `code0.tar`. It is not a port of Diablo's
unused channel, cavity, adjoint, moving-source, reaction, or MPI solvers.

The original files and restarts for `case1` and `case3` are included unchanged.
Both domains have lengths **6.2832**, as specified in the input files.
The port reads those files instead of replacing the lengths with exact 2*pi.

## Run the original number of steps

```matlab
cfg = diablo_config('case1');
[state,history] = diablo_matlab(cfg);
```

Case 1 requests 10,100 steps with dt=0.002 and saves every step. This writes
roughly **25 GB** when both original-format and added BIN output are enabled.
For longer runs, choose the output you need explicitly:

```matlab
cfg = diablo_config('case1');
cfg.write_fortran = false;  % Keep the MATLAB state and physical BIN files.
cfg.save_every = 10;        % Deliberately change the snapshot output stride.
[state,history] = diablo_matlab(cfg);
```

Changing `save_every` changes output sampling, not the solver time step.
Do not infer the sampling of the existing BIN dataset from these new settings.

To select the other supplied configuration:

```matlab
cfg = diablo_config('case3');
cfg.n_steps = 20;
[state,history] = diablo_matlab(cfg);
```

## Output

Each run gets a new folder under `runs/`. Its path is printed in MATLAB.

- `bin/bin00000`, etc.: physical double-precision fields `[u, omega, w]`,
  enclosed in matching 4-byte little-endian Fortran record markers.
- `snapshots.csv`: exact time and source time-step number for every new BIN.
- `fortran/diablo.saved.*`: original packed Fourier restart records.
- `fortran/diablo_th01.saved.*`: passive-scalar records.
- `fortran/diablo.res` and `diablo_th01.res`: final Fortran-format restarts.
- `last_state.mat`: complete MATLAB state, including the stored streamfunction.
- `configuration.mat`, `history.csv`: configuration and diagnostic history.

Use `read_diablo_bin(path)` to read a 256 x 256 BIN. Velocity components are
fields **1 and 3**. Field 2 is vorticity. The conversion that produced the old
physical BIN files was not included in the archive. This new writer matches
the record structure used by the existing MATLAB reader.

Continue a MATLAB run without reinitializing the streamfunction:

```matlab
R = load('PATH_TO_RUN/last_state.mat');
cfg = R.cfg;
cfg.output_folder = '';  % Create a separate output folder.
cfg.n_steps = 100;
[state,history] = diablo_matlab(cfg,R.state);
```

A Fortran-format restart recomputes the initial streamfunction, as the source
does. A MATLAB-state continuation retains it. These are slightly different
restart operations because the source leaves the streamfunction stale after
its forcing update.

## What is retained from the source

| Operation | Source behavior retained |
| --- | --- |
| Spatial discretization | Fourier pseudospectral, packed nonnegative kx, retained kz=[0:NZ/3,-NZ/3:-1] |
| FFT normalization | Forward divided by NX and NZ, unnormalized inverse |
| Velocity convention | u=-psi_z, w=psi_x, Laplacian(psi)=omega |
| Time integration | Three RKW3 stages with Crank-Nicolson viscosity |
| Large-scale damping | Implicit integer `kkk=INT(SQRT(k_squared))`, including the default-REAL reciprocal |
| Forcing | After stage 3, scale only the stored (kx index 2, kz index 2) vorticity coefficient to squared magnitude 2.5 |
| Streamfunction | Not recomputed immediately after this forcing |
| Saved velocity | Last RK-stage velocity, as stored by the source, not recomputed from the final forced omega |
| Precision conventions | Default-REAL evaluation of PI and the 8/15, 2/15, 5/15 stage fractions |
| Passive scalar | Uncoupled advection-diffusion, Pr=1, with the source's spectral filter |

`kkk` is not explicitly declared. Fortran therefore makes it an INTEGER.
The damping is **not** exactly 1/k_squared in this source. Modes whose
truncated radius is zero have an infinite denominator and decay to zero.
The zero streamfunction coefficient is explicitly set to zero.

The supplied `diff`/`HD` scalar initialization has no assignment in
`CREATE_TH_PER`. The port explicitly initializes this passive field to zero
instead of relying on zero-filled COMMON storage. Ri=0, so it cannot affect
the velocity solver. No undefined-memory behavior is reproduced.

The source has no new forcing-dependent feedback from the scalar, and the
random-phase expressions in the forcing block do not enter its active
assignment. No random perturbation is added by this port.

The `physical_fields_consistent` column is zero because the saved velocity
and final forced vorticity are not synchronized in the source update order.
This is retained deliberately. The displayed velocity energy and CFL refer
to that stored velocity, not a newly reconstructed final velocity.

## Verification and limits

The package includes MATLAB checks for packed FFTs, Parseval's identity,
byte-exact original restart roundtrips, nonzero passive-scalar transport,
forcing, and 1- and 10-step reference values from the supplied restart.
It also exercises the driver and both output formats.

The numerical references were computed in NumPy and checked against an
independent C99 implementation using scalar loops and direct DFTs on a small
grid. Their results are in `verification/independent_checks.json`.

The user ran the MATLAB verification and the 20-step case1 smoke run
successfully. The largest reported relative difference in the 1- and 10-step
reference comparisons was 5.6751e-16. Restart byte roundtrips and physical BIN
roundtrips passed. The simulation advanced from time 200 to 200.04 without
reported errors. See `verification/matlab_smoke_test.json` for the reported
checks. The MATLAB release was not recorded.

The original Intel Fortran/FFTW2 executable has not been run for comparison.
The checks compare independent translations, not execution of the original
Fortran. They do not establish bit-for-bit agreement or reproduction of the
existing BIN trajectory. FFT libraries, compilers, and chaotic sensitivity
can separate trajectories even when the numerical scheme matches.

## Attribution

Diablo was written by Thomas Bewley and John Taylor. Wenbo Tang supplied the
2-D vorticity/streamfunction modifications. The original source states
GPL-2.0-or-later. That license and the relevant original sources are retained
in this package. The MATLAB translation was generated with ChatGPT Edu.

## Check against the existing BIN record (Dec 2026)

`bin_stride_check.m`, `bin_mismatch_check.m` and `bin_dt_check.m` start the
port from existing BIN files (bin01496–bin01500) and compare with the next
files. Results on desktop MATLAB:

- The best match is always **100 steps of dt = 0.002** (0.2 time units) between
  consecutive BIN files, measured from the data rather than assumed.
- The match is not exact: relative vorticity error about 1% after one
  interval, growing to 2.8%, 5.1% and 7.8% after two to four intervals.
- Two port runs started 1e-10 apart stay within about 1.3e-10 over four
  intervals, and dt = 0.001 or 0.0005 gives the same 0.95% error. So the gap
  is neither chaos, start-up, nor time-step error: the port with case1
  settings evolves slightly differently from the solver that wrote the BIN
  record.

Data generated with the port should therefore not be appended to the
original record as if it were the same system.

### Where the mismatch comes from (`bin_variant_check.m`, `bin_error_spectrum.m`)

- Changing the source conventions does not close the gap: exact 1/k^2
  damping makes it worse (2.4% per interval), exact pi and stage fractions
  and a fresh streamfunction change nothing, viscosity ±10% changes little,
  and forcing target ±5% makes it worse. The forced coefficient's magnitude
  matches the record exactly (|omega|^2 = 2.5).
- After one interval, 76% of the vorticity error energy is in the |k| ≈ 3
  shell, which holds the forced (2,2) mode, against 50% of the vorticity
  energy there; the rest is mostly at |k| > 8.
- The supplied `periodic.f` contains commented-out alternatives (random-phase
  additive forcing and band forcing at 3 < |k| ≤ 5). The concentration of
  error at the forcing scale suggests the 2015 BIN record may have been
  produced with a different forcing version than the supplied source. This
  is unconfirmed; it needs the original run settings.

## Compiled Fortran check (Dec 4, 2026; `fortran_check/`)

code0 was compiled and run on the Mac to test the port against the real
Fortran.

- **Toolchain:** gfortran 16.2 (conda-forge, env `diablo`) and FFTW 2.1.5
  built from source (`build_fftw2.sh`; `--build=arm-apple-darwin` because the
  2003 config scripts predate Apple Silicon). Flags `-fdefault-integer-8`
  match the original `ifort -i8`.
- **Build-copy edits only** (`build_code0.sh`; originals unchanged): Intel
  extensions gfortran rejects. `open(...,name=)` becomes `file=` in a debug
  write every 10^7 steps. Two `IF (0)` (dead blocks; Intel treats 0 as false)
  and `IF (FLAVRS.eq.'BSTA')` (an undeclared typo in passive-scalar set-up)
  become `.FALSE.`. None touch the flow equations.
- **Run:** case1 inputs with N_TIME_STEPS = 400 and SAVE_FLOW_INT = 100,
  started from bin01496 written as `diablo.start` (round trip exact),
  12.8 s.

| Intervals from bin01496 | Fortran vs record | Port vs record | Fortran vs port |
| --- | --- | --- | --- |
| 1 | 1.15e-2 | 1.15e-2 | 7.7e-16 |
| 2 | 2.82e-2 | 2.82e-2 | 9.8e-16 |
| 3 | 5.14e-2 | 5.14e-2 | 1.1e-15 |
| 4 | 7.89e-2 | 7.89e-2 | 1.2e-15 |

**The MATLAB port reproduces the compiled code0 Fortran to machine
precision, and code0 itself does not reproduce the 2015 BIN record.** The
earlier port-generated record (since removed) was therefore exactly what code0 produces; the
original record came from a different code version or settings.

### The commented-out random-phase forcing reproduces the record (`build_randphase.sh`)

The 2015 record has no mean flow, and code0's forced-mode phase error against
it is small, one-signed and smooth (−0.034 ± 0.013 rad per interval over
bin01481–bin01500). Switching code0's forcing to the commented-out line
`COm(I,K,J)=COm(I,K,J)+rrth*alph` (and commenting out the rescaling line)
gives, from bin01496:

| Intervals | Random-phase forcing vs record | code0 rescaling vs record |
| --- | --- | --- |
| 1 | 3.6e-4 | 1.1e-2 |
| 2 | 5.8e-4 | 2.8e-2 |
| 3 | 2.9e-4 | 5.1e-2 |
| 4 | 2.9e-4 | 7.9e-2 |

The error stays near 3e-4 instead of growing, and the forced-mode phase
error drops below 1e-3 rad. **The 2015 record was almost certainly produced
with the random-phase forcing**, not the rescaling active in code0. The
remaining 3e-4 is consistent with different random-number streams or
compilers. The earlier port-generated record used code0's rescaling forcing
and has been removed.

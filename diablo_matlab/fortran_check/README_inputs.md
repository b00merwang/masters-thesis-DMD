# Fortran inputs for the generated Kolmogorov records

Binary: `code0_randphase` (built by `build_randphase.sh`: code0 with the
rescaling line commented out and the random-phase additive forcing line
switched on). `build_randseed.sh` builds the twin-run variant (OS-seeded
forcing noise). All runs use `input_per_codes62_68_70.dat`.

| Record | Input file | Start state | Steps | Save interval |
| --- | --- | --- | --- | --- |
| Code 62 extension (bin01501–04500) | `input_code62_extension.dat` | original bin01500 | 300,000 | 100 |
| Code 68 fine record | `input_code68_fine.dat` | original bin01500 | 100,000 | 10 |
| Code 70 long runs 1–4 | `input_code70_long_runs.dat` | Code 62 saves at steps 10000, 50000, 90000, 130000 | 1,500,000 (stopped early, see `pipeline.log` in Code 71) | 100 |

Runs 1–2 were stopped at 10,007 saves and runs 3–4 at 5,018 and 5,001 saves
by `kolmogorov_flow/run_pipeline_70_72.sh` (runs 3–4 were paused from
23:00 to 05:18 to keep the laptop cool).

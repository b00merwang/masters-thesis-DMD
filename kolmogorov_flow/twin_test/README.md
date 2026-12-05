# Twin-run predictability check

Three Fortran runs (random-phase code0) from the same state, the Code 62
start bin01500, 50 saves (10 time units). A uses the default seed (as the
Code 62 record); B1 and B2 seed the forcing noise from the OS
(`diablo_matlab/fortran_check/build_randseed.sh`), so they differ from A
and from each other only in the forcing-noise sequence.

Relative velocity difference (physical grid, normalized by run A):

| snapshots ahead | A vs B1 | A vs B2 | B1 vs B2 | change from start (persistence) |
|---|---|---|---|---|
| 1  | 0.0005 | 0.0006 | 0.0001 | 0.106 |
| 5  | 0.0005 | 0.0014 | 0.0015 | 0.361 |
| 20 | 0.0023 | 0.0046 | 0.0033 | 0.600 |
| 50 | 0.0068 | 0.0161 | 0.0133 | 0.538 |

The forcing noise and any chaotic growth separate the runs by under 0.5%
over 20 snapshots, while the flow itself changes by 60%. The flow is
predictable from its full state well beyond the 20-step forecast horizon.
The failures of Codes 64–65 are therefore not intrinsic to the flow.
(A vs the Code 62 record is 0.08–0.8%: the same run is not bit-for-bit
reproducible across launches, at the same small level.)

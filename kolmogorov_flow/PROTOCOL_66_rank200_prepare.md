# Code 66 protocol: extended-record preparation at rank 200

Written and committed before `kolmogorov_flow_66_rank200_prepare.m` was run.

The twin-run check (`twin_test/`) showed the flow is predictable from its
full state; the rank check (`extended_63/rank_check.csv`) showed rank 50
discards 24% of the validation field, more than the 11% one-snapshot
change. Code 66 repeats Code 63 exactly with r = 200 (validation discarded
fraction 6.5%; largest block order 15, so the 50-pair window stays full
rank). Same data, splits, window, origins, horizons, checks and baselines;
only the rank and the output folder change. Validation only; the test
block is not read.

Decision rule stated in advance: if the measured-future-operator
reference at 20 steps falls clearly below persistence (by more than at
rank 50, where it was 0.383 vs 0.490), the Code 64/65 NN pipeline is
rerun at rank 200 under a new protocol with the same validation gate.

## Outcome (recorded after the run)

10 wavenumber blocks, q = 2424. Projection error 0.060 fitting, 0.065
validation (max 0.089). All checks at machine precision; every window full
rank (max condition 829 fitting, 810 validation).

Validation standard_Q (rank 50 in brackets):

| steps | frozen | measured operators | persistence | projection |
|---|---|---|---|---|
| 1  | 0.115 (0.254) | 0.085 (0.251) | 0.100 | 0.064 (0.244) |
| 5  | 0.353 (0.341) | 0.154 (0.286) | 0.261 | 0.065 |
| 10 | 0.622 (0.478) | 0.210 (0.327) | 0.376 | 0.065 |
| 20 | 1.105 (0.674) | 0.270 (0.383) | 0.490 | 0.065 |

The measured-operator reference falls from 0.383 to 0.270 against
persistence 0.490, and beats persistence at every horizon including one
step. The decision rule is met: the NN pipeline is rerun at rank 200 under
a new protocol. Frozen DMD is worse at rank 200 (1.105): the extra modes
make the held-fixed operator diverge faster.

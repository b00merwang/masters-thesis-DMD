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

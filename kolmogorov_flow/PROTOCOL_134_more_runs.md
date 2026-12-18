# Code 134 protocol: five more runs (more training data for high-rank models, and a new sealed test run)

Written and committed before generation. Brandon's direction: the model must work with many POD modes (1000+),
and bigger models need more data (Code 126: halving the data cost 8-12% at rank 200).

## Generation (as Code 128)

Same binary and input files as run 4; start states from the Code 62 record at steps 30000 (run 12), 70000 (run 13),
110000 (run 14), 150000 (run 15) and 200000 (run 16), none used before (used: 10000-300000 in Codes 70, 100, 106,
128 at 10000, 50000, 90000, 130000, 160000, 170000, 180000, 210000, 240000, 270000, 300000). First 250 saves
discarded. Targets: 9,251 saves for runs 12-15, 5,251 for run 16. Five runs in parallel, queued after Code 133
(one job at a time).

## Use, fixed now

- Runs 12-15: training data (with runs 1, 2, 10, 11 this roughly doubles the training data again).
- **Run 16: new sealed test run** (runs 8-9 were read by Code 129 and Code 133). Not read beyond save count and file
  size until a protocol for the high-rank comparison is committed with frozen code, as in PROTOCOL_128.

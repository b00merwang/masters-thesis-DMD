# Paired NN vs linear snapshot model on run 4 (re-analysis of Code 74)

Re-analysis of the saved per-origin 20-step errors in
`kolmogorov_flow/long_74/origin_table.csv`. No new data and no new model runs.

- NN snapshot + refit lower than linear snapshot + refit at **178 / 234**
  origins (one-sided sign test p ≈ 3e-16; Wilcoxon signed-rank p ≈ 8e-24).
- Median per-origin improvement 3.4% (mean 3.1%); worst origin, NN 10.8% worse.
- Consistent over the run: NN wins 46/59, 41/59, 42/58, 49/58 in the four
  consecutive quarters of the origins.
- p-values assume roughly independent origins (4 time units apart, above
  the 1–2 unit decorrelation time).

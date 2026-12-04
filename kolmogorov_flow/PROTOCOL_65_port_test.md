# Code 65 protocol: untouched test on the port record

Written and committed after Code 64 and before any port file 2101–3000 was
read beyond the Protocol 62 file checks.

## Fixed in advance

- **Models:** exactly the Code 64 fits (`forecasters_64`), fitted on
  analysis snapshots ≤ 1600 with the Code 63 basis and scales. No refitting,
  retraining or selection.
- **Data:** port files 2101–3000 (analysis snapshots 2001–2900), projected
  onto the Code 63 basis.
- **Origins:** analysis snapshots 2000, 2020, …, 2880 (45 origins), 20 steps
  each. Every forecast uses only snapshots up to its origin.

## Primary hypothesis and criterion

The linear delay model (d = 2, λ = 0.1), with operators from the exact piDMD
window refit and the field advanced by those operators, beats field
persistence over 20 steps. Confirmed only if **both** hold:

1. its mean standard field error over the 45 origins is below persistence's;
2. it beats persistence at **at least 30 of the 45** origins.

## Also reported

The quadratic model, the NN state step, innovation zero, frozen DMD and the
measured future operators; the state models' own field forecasts; operator
and spectral RMSE; errors at 1, 5, 10 and 20 steps; per-origin results.

The test is run once and every result is reported.

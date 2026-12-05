# Code 71 protocol: basis and learning curve on the long runs

Written and committed before any Code 70 save is read (except file
listings). Diagnostic; it selects only the rank and model family for the
pre-registered NN code (Code 72).

## Data

The four Code 70 runs are stopped first; the save counts are recorded.
In each run the start file and the first 250 saves are discarded.

- Training pool: run 1, and run 2 except its last 1,000 saves.
- Learnability holdout: the last 1,000 saves of run 2 (200 time units).
- Run 3 (validation for Code 72): projected and saved, not scored here.
- Run 4 (untouched test): count, size and finiteness only.

## Basis

Rank 100 and rank 200 Fourier/POD bases (Code 63 construction) from the
training pool only. Scales (mean/std per mode) from the training pool.

## Learning curve (one-step training, free-running forecasts)

Training spans: the most recent 1,250 / 2,500 / 5,000 saves of run 2
before the holdout (250 / 500 / 1,000 time units), all of run 2 before the
holdout, and run 1 + run 2. Snapshot pairs never cross runs.

Models: linear residual ridge (u_{n+1} - u_n on [1; u_n], lambda in
{1, 100, 1e4}) and residual NNs on [u_n; u_{n-1}] (one tanh layer, width 32
and 256, L-BFGS, checkpoints at 50, 200, 1000 iterations).

Scored on holdout origins every 25 saves: forecast error / error of
repeating the origin state at 1, 5, 10 and 20 steps (below 1 = better).

## Reading fixed in advance

- Learnable: a holdout ratio below 1 at one step and at 20 steps for some
  model, at the largest span.
- Data-limited: the best holdout ratio falls as the span grows.
- Code 72 uses the rank and model family with the lowest 20-step holdout
  ratio at the largest span; if no ratio is below 1 at 20 steps, Code 72
  is not a forecasting test and the next step is symmetry augmentation or
  a physics-plus-NN model.

## Amendment before any long-run save was read (2026-12-04, 23:20)

Runs 3 and 4 were paused at about 3,150 saves (23:00) because the laptop
was running hot. An automatic pipeline (`run_pipeline_70_72.sh`) stops runs
1 and 2 at 10,001 saves each, resumes runs 3 and 4 and stops them at 5,001
saves each, then runs Code 71 and Code 72. The last save of each run is
dropped, since a stop may cut it short.

## Outcome (recorded after the run)

Run 2026-12-05 by the pipeline (`long_71/console.txt`, `pipeline.log`).
Saves after discard: 9,755 / 9,755 / 4,766 / 4,749; run 4 all finite.

Best holdout ratios (forecast error / repeat-last error; below 1 = better):

| rank | training span (time units) | best at 20 steps | best NN at 1 step | best NN at 20 steps |
|---|---|---|---|---|
| 200 | 250 | 0.985 (linear) | 1.117 | 1.036 |
| 200 | 500 | 0.978 (linear) | 1.033 | 1.019 |
| 200 | 1000 | 0.961 (linear) | 0.994 | 1.006 |
| 200 | 1751 | 0.936 (linear) | 0.880 | 0.949 |
| 200 | 3702 | 0.949 (linear) | 0.813 | 0.967 |
| 100 | 3702 | 0.955 (linear) | 0.921 | 0.999 |

Reading (fixed in advance): **learnable** (ratios below 1 at 1 and 20 steps
at the largest span) and **data-limited** (ratios fall as the span grows;
the NN one-step ratio falls from 1.12 to 0.81). By the rule, Code 72 uses
the row with the lowest 20-step ratio at the largest span: rank 200,
linear residual ridge, lambda = 1e4 (0.949). The NN is best at one step,
the heavily regularized linear model at 20 steps.

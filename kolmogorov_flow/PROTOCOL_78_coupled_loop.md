# Code 78 protocol: coupled loop, the DMD-advanced state fed back to the NN

Written and committed before the run, while Code 77 was still running.
Validation only (run 3); run 4 is not read. No training: the Code 77
networks are reused.

## Question

In the snapshot loop (Codes 73, 77) the NN is fed only its own predictions;
the state advanced by the refit operator, x̃_{k+1} = Ã_{k+1} x̃_k, never
returns to the NN. Does feeding that DMD-advanced state back to the NN
(so DMD shapes the NN's next input) improve the forecast?

## Loop (from origin k, steps j = 1, …, 20)

1. NN input: the d latest states of the **DMD track** (observed states
   before the origin), scaled as in Code 73.
2. NN predicts x̂_{k+j}; it is appended to the window (oldest dropped).
3. Refit: Ã_{k+j} = piDMD(window).
4. Advance: x̃_{k+j} = Ã_{k+j} x̃_{k+j−1}; this state joins the DMD track and
   is the next NN input.

The decoupled Code 77 loop differs only in step 1 (NN fed its own x̂).

## Models and scoring

- d = 2 (Code 73's networks, reused through Code 77) and the d chosen on
  the holdout by Code 77, if different. Code 77's final networks (all of
  runs 1–2) and scaling.
- Code 73/77 standard_Q at 1, 5, 10, 20 steps on the 235 Code 73 run-3
  origins; wins over persistence; per-origin comparison with the
  decoupled loop for the same d (from Code 77's saved per-origin errors
  recomputed in this script).

## Reading (stated in advance)

- If the coupled loop is below the decoupled loop at 20 steps (same d),
  DMD feedback improves the forecast: DMD acts on the NN's inputs, not
  only its outputs.
- If it is equal or worse, the refit's role stays at the output (filtering
  and producing the operator sequence).

## Outcome (recorded after the run)

Run 2026-12-07 (`long_78/console.txt`). Code 77 chose d = 5, so d = 2 and
d = 5 were run. The decoupled rows reproduce Code 77 exactly.

| run 3, 235 origins | Q at 1 | Q at 5 | Q at 10 | Q at 20 | beats persistence |
|---|---|---|---|---|---|
| Coupled (DMD state fed back), d = 2 | 0.0974 | 0.2770 | 0.4513 | 0.6676 | 10 |
| Coupled (DMD state fed back), d = 5 | 0.0984 | 0.2713 | 0.4416 | 0.6489 | 14 |
| Decoupled, d = 2 | 0.0974 | 0.2444 | 0.3626 | 0.4694 | 195 |
| Decoupled, d = 5 | 0.0984 | 0.2423 | 0.3583 | 0.4626 | 198 |
| Persistence | 0.1049 | 0.2708 | 0.3882 | 0.5106 | – |

Coupled below decoupled: 1/235 (d = 2), 0/235 (d = 5).

Reading, as stated in advance: feeding the DMD-advanced state back to the
NN makes the forecast much worse (0.65 vs 0.46 at 20 steps, worse than
persistence). The NN was trained on true states; the DMD-advanced state
is off that distribution, and its errors compound.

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

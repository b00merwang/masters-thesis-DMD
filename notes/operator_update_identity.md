# What is learnable in a sliding-window DMD operator

## The identity

Let the window ending at snapshot o + 1 contain the pairs
(b_j, b_{j+1}), j = o − w + 1, …, o. Write X, Y for the input and output
columns, G = X Xᵀ and C = Y Xᵀ. For exact DMD in a fixed basis with X of
full row rank, Ã = C G⁻¹.

Going from the window ending at o to the one ending at o + 1 adds the pair
(b_o, b_{o+1}) and drops (b_{o−w}, b_{o−w+1}). Every column of the new
window except b_{o+1} is already observed at time o. Because the
least-squares solution is linear in Y,

    Ã_{k+1} = Ā_{k+1} + e c ᵀ,   e = b_{o+1} − Ã_k b_o,   c = G'⁻¹ b_o,

where G' is the new window's Gram matrix (known at time o) and Ā_{k+1} is
the operator refitted with the new output set to Ã_k b_o (also known at
time o). Ā_{k+1} is exactly the one-step feedback-DMD operator (Code 14,
Code 56).

The same holds for any linearly constrained least-squares fit, including
the shift-constrained piDMD blocks used for Kolmogorov: each block's fit is
linear in its output rows, so Ã_{k+1} is affine in b_{o+1}.

## Consequences

1. **The unknown part of the next operator is r numbers, not r² or q.**
   Everything else in Ã_{k+1} is determined by data already observed. For
   the irrational flow this is 2 numbers instead of 4; for Kolmogorov 50
   instead of 246.
2. **Forecasting Ã_{k+1} is equivalent to forecasting the one-step
   innovation e.** Frozen DMD and feedback DMD are the special cases
   "ignore the update" and "e = 0". Any operator forecaster that stays
   consistent with the window definition is a next-state forecaster in
   disguise, and the best operator forecast comes from the best next-state
   forecast.
3. **Operator history alone cannot determine Ã_{k+1} in general.** Ā_{k+1}
   depends on the dropped pair (b_{o−w}, b_{o−w+1}). A model whose input is
   the last p operators sees that pair only indirectly, through differences
   of operators, and for p ≪ w (Kolmogorov: p = 5, w = 50) not at all. This
   explains why the operator-history methods (Codes 8–16, 44–57) failed and
   why adding the state (Codes 17–18) helped.
4. **Operator error is innovation error scaled by the window geometry.**
   ‖Ã_{k+1} − Â_{k+1}‖_F = ‖e − ê‖ ‖c‖, and ‖c‖ ≤ ‖b_o‖ / σ_min(G').
   Ill-conditioned windows amplify any next-state error into a large
   operator error (compare the window conditions near 1e9 at irrational
   origin 8.76 in Code 14).
5. **For quadratic dynamics the operator tracks the state.** If the reduced
   dynamics are b_{n+1} = c₀ + A b_n + H(b_n ⊗ b_n), a window operator is,
   to first order, the least-squares linearization over the window, so its
   variation is driven by the window's state statistics (mean and second
   moments). Navier–Stokes projected onto a POD basis is quadratic up to
   truncation error, which is why a quadratic reduced model (operator
   inference) is a physically motivated forecaster of the innovation.

## Related work

- Zhang, Rowley, Deem & Cattafesta (2019, SIADS): online and windowed DMD
  by exact low-rank updates. The rank-one structure above is the windowed
  update viewed as a function of the unknown new output.
- Maćešić, Črnjarić-Žic & Mezić (2018): Koopman operator families for
  nonautonomous systems, estimated on moving windows.
- Redman, Huang, Fonoberova & Mezić (2025, Chaos): reuse of temporally
  local Koopman models (episodic memory) for forecasting nonautonomous
  series.
- Amsallem & Farhat (2008, 2011): interpolating reduced operators on
  matrix manifolds through log maps to a tangent space; relevant if
  operators are forecast in log/generator coordinates.
- Peherstorfer & Willcox (2016); McQuarrie, Huang & Willcox (2021);
  Sawant, Kramer & Peherstorfer (2023): operator inference, learning
  linear-plus-quadratic reduced models from data with Tikhonov or
  stability-biased regularization.
- Sashidhar & Kutz (2022): BOP-DMD, bagging for stable DMD forecasts.
- Arbabi & Mezić (2017): Hankel DMD (already used here).

Not yet added to `thesis/references.bib`; choose what to cite.

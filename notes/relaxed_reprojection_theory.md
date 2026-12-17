# Relaxed reprojection for random-feature EDMD: definitions and stability

Working notes for Code 127 (not thesis prose).

## Set-up

State u in R^r (standardized POD coordinates), lifting

    Psi(u) = [u; f(u)],  f(u) = sqrt(2/N) cos(W D u + b),  D = diag(pre)  (energy weighting),

K in R^{(r+N) x (r+N)} from ridge EDMD, P = [I_r 0] reads the state rows.

Two known forecast rules:
- matrix power (beta = 0):   psi_{k+1} = K psi_k
- coordinate reprojection (beta = 1):   psi_{k+1} = Psi(P K psi_k)

## Relaxed reprojection

    F_beta(psi) = (1 - beta) K psi + beta Psi(P K psi),   beta in [0, 1].

Facts:
1. The state forecast is the same for every beta at one step: P F_beta(psi) = P K psi, since P Psi(u) = u.
   beta changes only what the features carry into the next step, so it changes multi-step forecasts.
2. F_beta(psi) - Psi(P K psi) = (1 - beta) (K psi - Psi(P K psi)): the distance of the lifted state from the
   manifold M = {Psi(u)} is multiplied by (1 - beta) at each step (on top of what K does). beta = 1 projects onto M,
   beta = 0 never corrects.
3. Tangent map (Jacobian):

       J_beta(psi) = (1 - beta) K + beta DPsi(u') P K,   u' = P K psi,
       DPsi(u) = [I_r; Df(u)],  Df(u) = -sqrt(2/N) diag(sin(W D u + b)) W D.

4. Norm bound: ||J_beta|| <= (1 - beta) ||K|| + beta (1 + ||Df(u')||) ||P K||, and
   ||Df(u)|| <= sqrt(2/N) ||W D||_2 for every u (|sin| <= 1). The bound is affine in beta, so a growth condition
   that holds at both ends holds for every beta between (convexity); the converse fails, which is why intermediate
   beta can be stable when beta = 1 is not.
5. Finite-time Lyapunov exponent of the model along its own trajectory psi_k:

       lambda_model(beta) = lim (1 / (n dt)) log || J_beta(psi_{n-1}) ... J_beta(psi_0) v ||,   dt = 0.2.

## Selection rule (the new part)

A forecast model of a chaotic flow should not separate nearby states faster than the flow does. The twin
experiment (Code 122) gives the flow's error-growth rate lambda_flow = 0.31 per time unit. Choose

    beta* = the largest beta on the grid with lambda_model(beta) <= lambda_flow,

estimated on training data only. beta = 0 (K^h) typically has lambda_model = log rho(K) / dt <= 0, so the set is
non-empty. Larger beta keeps the lifted state closer to M (fact 2), so beta* is the most consistent model that is no
more unstable than the flow itself.

## Questions Code 127 answers

1. Does lambda_model(beta) rise with beta and cross lambda_flow below beta = 1? (Explains the runaway of full
   reprojection, Codes 125-126.)
2. Does the Lyapunov-matched beta* forecast better than both K^h and full reprojection, and without runaways?
3. Does beta* land near the beta that is best on the hold-out (a check that the rule, which never looks at forecast
   error, picks a good model)?

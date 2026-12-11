# Koopman worked example (thesis Background 2.4)

`koopman_toy_01_worked_example.m`: the map x1' = a x1, x2' = b x2 + c x1^2 (a = 0.9, b = 0.5, c = 1; after
Brunton et al. 2016) is exactly linear in psi = (x1, x2, x1^2). 60 random starts, 25 steps each. Run 2026-12-10.

- Plain DMD on x: eigenvalues 0.900, 0.882 (true linear part 0.9, 0.5); 15-step forecast error 1.28.
- EDMD with psi = (x1, x2, x1^2): recovers K = [a 0 0; 0 b c; 0 0 a^2] to 1.7e-15; forecast error 5.5e-15.
- EDMD-DL with psi = (x1, x2, g), g a 16-unit tanh network trained through K = Psi_Y Psi_X^+ (10-step loss):
  g = -0.070 x1 + 0.079 x2 - 0.050 x1^2 (R^2 0.9999; 0.9602 without the x1^2 term), eigenvalues 0.507, 0.809, 0.900,
  forecast error 0.10. The network finds x1^2 (plus linear terms, which K absorbs).

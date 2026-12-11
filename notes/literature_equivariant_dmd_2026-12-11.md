# Literature check: shift-equivariant random-feature DMD (2026-12-11)

Question: is "random features made equivariant under the flow's translation symmetry, K block-diagonal per
wavenumber (piDMD in lifted coordinates), tested on 2D turbulent Kolmogorov flow against learned dictionaries
(EDMD-DL) and a matched NN" already done?

| Work | What it does | Gap relative to our plan |
|---|---|---|
| Harder, Nüske, Philipp, Schaller, Worthmann, Peitz, Group-Convolutional EDMD, Physica D 2025 (arXiv 2411.00905) | Proves the optimal EDMD matrix is equivariant for equivariant system+observables; block-diagonal in the group Fourier basis; observables = 1x1 conv NN (softplus, random init) applied pointwise on the grid | Kuramoto–Sivashinsky (travelling-wave regime) and lambda-omega spirals only; compared only with full EDMD; no random-feature dictionary, no NN/EDMD-DL baseline, no Navier–Stokes |
| Salova et al. 2019 (arXiv 1904.11472); Sinha et al. 2020; Peitz et al. 2024 | Symmetry -> block-diagonal EDMD/kernel DMD | No random features, no turbulence forecasting test |
| Baddoo et al. 2023 (piDMD) | Shift-equivariant DMD on the state | Linear in the state; no lifting (our Codes 87, window DMD) |
| DeGennaro & Urban, SISC 2019 (arXiv 1710.10256) | Random Fourier features / Nyström for EDMD | No symmetry |
| Pérez De Jesús & Graham 2022 (arXiv 2210.16708); Pérez De Jesús, Linot & Graham 2023 (arXiv 2312.10235) | Phase alignment / symmetry charting for Kolmogorov flow | Autoencoder + neural ODE, not DMD/Koopman |
| Budanur, Cvitanović et al. (first Fourier mode slice) | Symmetry reduction by phase alignment | Method used here to build invariant inputs |

Conclusion: the ingredients exist separately; the combination and the controlled test on 2D turbulence appear new.
Claim to make: "to our knowledge", with these citations. Not claimed: equivariant EDMD itself (Harder et al.), slicing.

## Outcome (Code 114)
Negative: the flow's forcing pins the (2,2) mode's phase (std 0.14 rad), so z-translation symmetry does not hold.
Equivariant random features were 7-10% worse than plain random features on runs 3, 4, 6, 7. See PROTOCOL_114.

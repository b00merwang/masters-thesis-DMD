# Irrational-frequency flow: delay-coordinate baseline

Run `kinematic_irrational_long_11_hankel_validation.m` beside the saved
`kinematic_irrational_long_02_dmd_results.mat`. Saved Code 9 results are
optional. When present, their validation controls must reproduce before
the script imports the NN field-error scores. No NN is rerun.

Code 11 fits SVD-reduced DMD to stacked POD histories of 1, 5, 15 and 30
snapshots. This is an adaptation of Hankel-DMD to forecasting the existing
two POD coefficients. It does not copy the authors' implementation or
reproduce every observable-scaling step in their Algorithm 4.

- The original fitting-only spatial basis is reused.
- All four models share fitting target snapshots 31:439, ending at t=8.76.
- Latent rank comes from the fitting Hankel SVD using a fixed relative
  threshold of 1e-10. No frequency or five-mode count is supplied.
- The constant signal component is retained. There is no mean subtraction,
  eigenvalue clipping, frequency input or physical-parameter input.
- Validation uses Code 9's three origins, with horizons 42, 32 and 21,
  ending at t=9.60. Each origin provides an observed initial history.
- Every rollout evolves its learned latent state without further
  observations. Selection minimizes the mean of the three relative
  full-rollout field errors. The shortest history wins ties within 1e-12.
- This field-based selection differs from the older NN checkpoint rule.
  Imported NN seed means and ensembles keep their original labels.
- The 30-snapshot maximum equals the observation span of 25 operators
  fitted with five pairs. Input representations and model capacities differ.
- Latent delay-model rank is distinct from spatial POD rank. Its eigenvalues
  are not compared with eigenvalues of the 2-by-2 sliding-window operators.
- No test targets are fitted, selected or scored. No NN is trained.

Results and CSV tables go to `hankel_11` next to the source MAT file. MAT
reads use temporary local copies. The new Version-7 result is read back
and checked. This numerical comparison opens no graphics objects. Keep
the saved model for a later fixed replay of Code 10's explored future
origins. That replay will not constitute a fresh test.

Independent Python checks cover chronological delay stacking, prediction
alignment, future-label isolation, retained-rank inference, coordinate
rotation invariance and a separate linear-system fixture. The frozen and
persistence scores also reproduce the archived Code 9 values to their
printed precision. The user then ran Code 11 in MATLAB against the saved
files. All four delay models fitted, delay 5 was selected (retained rank 5,
mean validation field error 4.2e-13), and every verification check passed
(independent solve difference 1.5e-14; future-input, first-step and Code 9
baseline differences zero). The saved delay-5 model's latent eigenvalues
correspond to angular frequencies π and √2·π to ten digits, recovered from
data alone.

## Naming of Code 10

`kinematic_irrational_long_10_fresh_test.m` was written as a fresh test, and
the file name is kept so saved results still match. Its four future origins
(t = 12, 13.5, 15, 16.5) have since been examined, so they are previously
explored evaluation data, not an untouched test set.

## Running on desktop MATLAB

Code 11 looks for its inputs beside the script, in the Current Folder, and
under the MATLAB Drive folder returned by `thesis_drive_root`. That folder is
`/MATLAB Drive` unless the environment variable `THESIS_DRIVE_ROOT` names
another, e.g. `setenv('THESIS_DRIVE_ROOT','/Users/<you>/MATLAB-Drive')`.

## Papers

H. Arbabi and I. Mezić (2017), *Ergodic Theory, Dynamic Mode Decomposition,
and Computation of Spectral Properties of the Koopman Operator*, SIAM
Journal on Applied Dynamical Systems 16(4), 2096–2126.
[Published paper](https://doi.org/10.1137/17M1125236) ·
[Free PDF](https://arxiv.org/pdf/1611.06664) ·
[Authors' MATLAB code](https://github.com/arbabiha/DMD-for-ergodic-systems).
Section 6 and Algorithm 4 describe Hankel-DMD and its numerical application.

P. J. Baddoo, B. Herrmann, B. J. McKeon and S. L. Brunton (2022),
*Kernel learning for robust dynamic mode decomposition: linear and nonlinear
disambiguation optimization*, Proceedings of the Royal Society A 478(2260),
20210830. [Published paper](https://doi.org/10.1098/rspa.2021.0830) ·
[Free PDF](https://cseweb.ucsd.edu/classes/sp24/cse291-e/papers/Koopman/KernelLearning.pdf) ·
[Authors' code](https://github.com/baddoo/LANDO).
LANDO is a nonlinear kernel-regression alternative. Code 11 does not use it.

BibTeX entries are in `hankel_lando_references.bib`.

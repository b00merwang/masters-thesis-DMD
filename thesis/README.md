# Thesis manuscript

LaTeX source of *Neural Network Forecasting of Sliding-Window DMD Operators*,
kept beside the MATLAB experiments it reports.

- `text/main.tex`: manuscript source.
- `text/references.bib`: bibliography.
- `text/main.pdf`: compiled manuscript for reading on GitHub.
- `images/`: figures exported from the experiment scripts. File names start
  with the script that produced them, e.g.
  `kolmogorov_flow_55_consolidated__figure_01.pdf` comes from Kolmogorov Code 55.

The GitHub copy in this folder is the master version. Edits are made here
and then carried into Overleaf. Overleaf's GitHub sync cannot attach an
existing Overleaf project to an existing repository, so this folder is not
linked to Overleaf automatically.

Compile from `text/` with `latexmk -pdf main.tex`. Figure paths in the
source are relative to `text/`.

Known issues in the 2026-12-03 snapshot:

- Three figure files are empty (0 bytes) and are not yet referenced:
  `kolmogorov_flow_32_momentum_audit__figure_01.pdf`,
  `kolmogorov_flow_33_shift_pidmd__figure_02.pdf`,
  `kolmogorov_flow_37_selected_windows__figure_01.pdf`.
- `\nocite{*}` prints every entry in `references.bib`, including ones the
  text does not cite.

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

Notes:

- Three figure files exported empty (0 bytes) were removed:
  `kolmogorov_flow_32_momentum_audit__figure_01.pdf`,
  `kolmogorov_flow_33_shift_pidmd__figure_02.pdf`,
  `kolmogorov_flow_37_selected_windows__figure_01.pdf`. Regenerate them from
  the saved Code 32, 33 and 37 results if the thesis needs them.
- The bibliography lists only cited entries (`\nocite{*}` removed).

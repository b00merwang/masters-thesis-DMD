# Thesis manuscript

LaTeX source of *Neural Network Forecasting of Sliding-Window DMD Operators*,
kept beside the MATLAB experiments it reports.

- `text/main.tex`: manuscript source.
- `text/references.bib`: bibliography.
- `text/main.pdf`: compiled manuscript for reading on GitHub.
- `images/`: figures exported from the experiment scripts. File names start
  with the script that produced them, e.g.
  `kolmogorov_flow_55_consolidated__figure_01.pdf` comes from Kolmogorov Code 55.

The working copy is edited in Overleaf. This folder is a snapshot of that
project, updated by downloading the Overleaf source (Menu, Download, Source)
and replacing `text/` and `images/` here. Overleaf's own GitHub sync is a
premium feature and cannot attach an existing Overleaf project to an
existing repository, so it is not used for this folder.

Compile from `text/` with `latexmk -pdf main.tex`. Figure paths in the
source are relative to `text/`.

Known issues in the 2026-12-03 snapshot:

- Three figure files are empty (0 bytes) and are not yet referenced:
  `kolmogorov_flow_32_momentum_audit__figure_01.pdf`,
  `kolmogorov_flow_33_shift_pidmd__figure_02.pdf`,
  `kolmogorov_flow_37_selected_windows__figure_01.pdf`.
- `\nocite{*}` prints every entry in `references.bib`, including ones the
  text does not cite.

# AGENTS.md

## What this project is
STAT 204 final project: Music Genre Classification Using fMRI Data.

Pipeline: tests/check-clean.R → R/03_model.R → R/04_pca.R → R/05_compare.R → R/06_plots.R

## Boundaries: you must NEVER
- modify anything in data/raw/, or print its rows (column names only)
- change analysis code, models, tuning choices, or results in R/ or report.qmd
- write or edit prose, interpretation, or the "AI use" section
- add a package without asking
- use absolute paths, setwd(), or rm(list = ls())

## What you MAY do
- write checks in tests/ that stop with a clear message when an assumption fails
- render report.qmd and report the first error and its chunk label, without fixing it
- explain, line by line, what a check does
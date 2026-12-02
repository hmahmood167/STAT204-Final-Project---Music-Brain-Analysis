# Music Genre Classification Using fMRI Data

STAT 204 Final Project — Hafsah Mahmood and Simrah Khan

## Research Question

Can music genre be identified from patterns of brain activity, and how strongly does genre shape the brain's response compared with other sources of variation?

## Reproducing the Analysis

The five processed feature datasets are included in `data/processed/` so that the analysis can be reproduced without downloading the original fMRI scans.

Open the project in R and restore the package dependencies using:

```r
renv::restore()
```

Then run the following in the terminal from the project root:

```bash
quarto render report.qmd
```

## Project Structure

- `R/00_download.R`: Download raw fMRI data.
- `R/01_events.R`: Clean event data.
- `R/02_preprocess.R`: Preprocess fMRI data.
- `R/03_model.R`: Elastic Net classification.
- `R/04_pca.R`: Principal component analysis.
- `R/05_compare.R`: Compare results across subjects.
- `R/06_plots.R`: Generate additional visualizations.
- `data/`: Data documentation and processed feature datasets.
- `tests/`: Data validation checks.
- `output/`: Generated models, plots, and tables.
- `report.qmd`: Reproducible analysis report.

## Full Preprocessing

Scripts 00–02 can optionally be run to reproduce the processed datasets from the original raw data. This requires approximately 31 GB of raw data and additional storage for processing.

## Data Source

https://openneuro.org/datasets/ds003720/versions/1.0.1
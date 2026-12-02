# MusicBrainAnalysis

STAT 204 Final Project: Simrah Khan & Hafsah Mahmood

**Research question:** Can music genre be identified from patterns of brain activity, and how strongly does genre shape the brain's response compared with other sources of variation?

**Data:** Music Genre fMRI Dataset (OpenNeuro [ds003720](https://openneuro.org/datasets/ds003720); Nakai, Koide-Majima & Nishimoto, 2021). Five participants listened to 15-second clips from 10 genres in an MRI scanner. We use the 12 training runs for each subject: 480 clips per subject, 48 per genre.

**Approach:** For each subject we (1) fit a multinomial elastic-net model that predicts genre from brain activity, and (2) run PCA to see how much of the main variation in brain activity genre accounts for.

---

## Quick Start (for Reviewers)

The five processed brain datasets (`data/processed/`) are included in this repository (.rds files). Reviewers do not need to download the original raw scans. All results and figures are regenerated in `output/`.

## Quick Start (for Reviewers)

The five processed brain datasets (`data/processed/`) are included in this repository (.rds files). Reviewers do not need to download the original raw scans. All results and figures are regenerated in `output/`.

**To reproduce:**

Requires **R and Quarto**.

1. Clone or download this repository.

2. From the project root, restore the R environment:

   ```r
   renv::restore()
   ```

3. Run the following command in the terminal:

   ```bash
   quarto render report.qmd
   ```

4. Open `report.html`.

This validates the processed data, fits the models, performs PCA, generates the figures and produces `report.html`.

## Repository Structure

| File or folder | Description |
|---|---|
| `README.md` | Project overview and instructions |
| `report.qmd` | Reproducible analysis report |
| `data/README.md` | Data documentation |
| `data/processed/` | Five processed feature datasets |
| `R/` | Analysis and preprocessing scripts |
| `tests/check-clean.R` | Processed data validation |
| `output/` | Generated results and figures |
| `AGENTS.md` | Project guidelines |

## Running the Analysis Manually

The following scripts automatically run for all five subjects and should be executed in order:

1. `tests/check-clean.R`: Checks the processed datasets.
2. `R/03_model.R`: Fits multinomial elastic-net models using 12-fold cross-validation.
3. `R/04_pca.R`: Performs principal component analysis.
4. `R/05_compare.R`: Generates the cross-subject summary table and comparison plots.
5. `R/06_plots.R`: Generates per-subject accuracy-by-run plots, confusion heatmaps and PCA plots.

Results are written to `output/` and `output/sub-00X/`.

## Rebuilding the Processed Data (Not Needed)

Scripts `R/00_download.R`, `R/01_events.R` and `R/02_preprocess.R` build the processed datasets from approximately 31 GB of raw fMRI scans.

Reviewers do **not** need to run these scripts because the processed feature datasets are already included.

To rebuild the processed data for all five subjects, run:

1. `R/00_download.R`: Downloads raw training scans from OpenNeuro. If a download fails, remove the incomplete file before restarting.
2. `R/01_events.R`: Cleans the clip schedule (480 clips per subject, 48 per genre).
3. `R/02_preprocess.R`: Downsamples the scans, creates brain masks, removes temporal drift, standardizes voxel responses and constructs the processed feature datasets.

Raw data are stored in `data/raw/` and are not included in the GitHub repository.

## Reproducibility

- All file paths are relative to the project root.
- The five processed feature datasets are included.
- A fixed random seed is used for modeling.
- Processed data are validated before analysis.
- Generated outputs are not tracked by Git and can be reproduced by rendering `report.qmd`.
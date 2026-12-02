
# Data

## `raw/`: downloaded files, never edited by hand

Data were downloaded on 11/24/26 from
the Music Genre fMRI Dataset (Nakai, Koide-Majima &
Nishimoto, 2021).

Source: https://openneuro.org/datasets/ds003720

| File | Source | What it contains | License |
|---|---|---|---|
| `*_bold.nii` | OpenNeuro ds003720 | Raw 4D fMRI brain scans | [CC0 1.0 (Public Domain Dedication)] |
| `*_events.tsv` | OpenNeuro ds003720 | Music genre, stimulus timing, track information | [CC0 1.0 (Public Domain Dedication)] |
| `*_bold.json` | OpenNeuro ds003720 | MRI acquisition metadata | [CC0 1.0 (Public Domain Dedication)] |

- Five subjects (`sub-001` through `sub-005`).
- 12 training runs per subject.
- Approximately 31 GB of raw data.
- Downloaded using `R/00_download.R`.
- Raw files are not tracked in Git.

## `processed/`: written by the pipeline

| File | Created by | What it contains |
|---|---|---|
| `events_sub-*.rds` | `R/01_events.R` | Cleaned music clip schedules |
| `features_sub-*.rds` | `R/02_preprocess.R` | Processed voxel responses, event information, and brain masks |

Each feature RDS file contains:

| Object | Description |
|---|---|
| `X` | Matrix of processed voxel BOLD responses |
| `events` | Music clip labels and timing information |
| `mask` | Subject-specific brain mask |

### Expected dimensions

- 480 observations per subject.
- 48 observations per genre.
- 40 observations per scanning run.
- 2,400 observations across all five subjects.

The five feature RDS files are tracked in Git so
reviewers can reproduce the analysis without
downloading the original raw scans.

Data validation is performed by
`tests/check-clean.R`. It was generated with AI (ChatGPT).

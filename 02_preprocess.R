# From raw 4D BOLD images to one row of voxel responses per music clip.
library(RNifti)
library(dplyr)

subjects  <- sprintf("sub-%03d", 1:5) ## Creating a character vector of all 5 subjects to loop through

TR  <- 1.5    # seconds, from the _bold.json files ("RepetitionTime")
dur <- 15     # clip duration, seconds
hrf_lag <- 3  # rough delay, seconds


# Provided helper: average 2x2x2 blocks of voxels (2 mm -> 4 mm voxels).
# Cuts the number of voxels by 8 and smooths out some noise and small head motion.
ds2 <- function(a) {
  odd <- c(TRUE, FALSE); even <- c(FALSE, TRUE)
  a <- a[odd, , , , drop = FALSE] + a[even, , , , drop = FALSE]
  a <- a[, odd, , , drop = FALSE] + a[, even, , , drop = FALSE]
  a <- a[, , odd, , drop = FALSE] + a[, , even, , drop = FALSE]
  a / 8
}

# --- 1. One run -> clip-by-voxel matrix ----------------------------------------
process_run <- function(a, onsets, mask) {
  nT <- dim(a)[4]
  Y  <- t(matrix(a, ncol = nT)[as.vector(mask), ])   # time x voxel
  # remove slow scanner drift (cubic trend), then z-score each voxel
  trend <- cbind(1, poly(seq_len(nT), 3))
  Y <- qr.resid(qr(trend), Y)
  Y <- scale(Y)
  Y[is.na(Y)] <- 0                                   # constant voxels
  # average the volumes acquired during each clip, shifted by the lag
  t_vol <- (seq_len(nT) - 1) * TR
  t(sapply(onsets, function(o) {
    keep <- t_vol >= o + hrf_lag & t_vol < o + dur + hrf_lag
    colMeans(Y[keep, , drop = FALSE])
  }))
}
# --- 2. Looping through each subject individualy --------------------------------
for (sub in subjects) {    

  raw <- file.path("data", "raw", sub, "func")
  events <- readRDS(file.path("data", "processed", paste0("events_", sub, ".rds")))

  read_run <- function(run) {
    f <- file.path(raw, sprintf("%s_task-Training_run-%02d_bold.nii", sub, run))
    ds2(as.array(readNifti(f)))
  }

  # --- 2.1 Brain mask from the mean image of run 1 ---------------------------------
  a1 <- read_run(1)
  dim(a1)                                        # 48 48 34 410
  nT <- dim(a1)[4]
  mean_img <- array(rowMeans(matrix(a1, ncol = nT)), dim(a1)[1:3])
  mask <- mean_img > 0.3 * quantile(mean_img, 0.99)
  sum(mask)                                      # voxels kept
  
  z <- dim(mean_img)[3] %/% 2 # Selecting a middle slice of the 3D brain image
  
  dir.create(file.path("output", sub), # Create an output folder, with each subject as a subfolder
           recursive = TRUE, showWarnings = FALSE)
  
  png(file.path("output", sub, "brain_mask.png"),   # Save each subject's brain mask image their respective folder
      width = 600, height = 600)

  image(mean_img[, , z], col = gray.colors(64),
        main = paste("Brain Mask:", sub))

  image(mask[, , z], col = c(NA, "red"), add = TRUE)

  dev.off()

  # --- 2.2. Loop over runs (one at a time to save memory) --------------------------
  X <- vector("list", 12)
  for (r in 1:12) {
    a <- if (r == 1) a1 else read_run(r)
    if (r == 1) rm(a1)
    ev <- filter(events, run == r)
    X[[r]] <- process_run(a, ev$onset, mask)
    rm(a); invisible(gc())
    message("run ", r, ": ", nrow(X[[r]]), " clips x ", ncol(X[[r]]), " voxels")
  }

  X <- do.call(rbind, X)
  stopifnot(nrow(X) == nrow(events))
  dim(X)

  # --- 2.5 Save each subject's preprocessed data ---------------
  saveRDS(list(X = X, events = events, mask = mask),
          file.path("data", "processed", paste0("features_", sub, ".rds")))
}
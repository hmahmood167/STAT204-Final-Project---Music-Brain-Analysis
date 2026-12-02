# Decode music genre from voxel responses with elastic-net multinomial regression.
library(glmnet)

subjects  <- sprintf("sub-%03d", 1:5) ## Creating a character vector of all 5 subjects to loop through

# Creating a character vector for the two lambda values of interest to loop through 
lambda_type <- c("lambda.min", "lambda.1se")

# Creating empty comparison data frame for lambda values
comparison <- data.frame()

# Selecting our chosen lambda, lambda.1se from our assessment in this script
# because it achieves a very similar CV accuracy to lambda.min
# while eliminating a substantion amount of voxels across subjects. 
# You can assess how this was chosen in the comparison analysis done below.
lambda_choice <- "lambda.1se"

# Running the model in a loop for each subject, results are saved in each subject's subfolder within the project output folder.
for (sub in subjects) {

  cat("Model results for:", sub, "\n")
  
  # 1. Loading the subject-specific data
  d   <- readRDS(file.path("data", "processed", paste0("features_", sub, ".rds")))
  X   <- d$X
  y   <- factor(d$events$genre)
  run <- d$events$run
  dim(X); table(y)

  # Leave-one-run-out CV: folds are runs, never random rows.
  # (Clips in the same run share drift, motion and scanner state.)
  set.seed(2026)
  cvfit <- cv.glmnet(X, y, family = "multinomial", type.multinomial = "grouped",
                    alpha = 0.5, foldid = run, type.measure = "class", keep = TRUE)
  
  # Save cross-validation curve for each subject respectively
  od <- file.path("output", sub)
  dir.create(od, recursive = TRUE, showWarnings = FALSE)
  png(file.path(od, "cv_curve.png"), width = 700, height = 500)
  plot(cvfit)
  title(main = paste("Cross-Validation:", sub))
  dev.off()

  # --------- Assessing both lambda values, lambda.min and lambda.1se --------
  for (lambda in lambda_type){
    # Short assessments, to be properly printed outside this loop once we choose our lambda
    # 1. Find the index where lambda.min is, calculates the accuracy with 1-CVM at this index
    i <- which(cvfit$lambda == cvfit[[lambda]])
    acc <- 1 - cvfit$cvm[i]

    #  How many voxels did the model use? (grouped penalty: same voxels for all genres)
    B <- do.call(cbind, lapply(coef(cvfit, s = lambda), function(b) as.vector(b)[-1]))
    used <- rowSums(B != 0) > 0

    #  Filling comparison data frame with results
    comparison <- rbind(comparison, data.frame(
      subject = sub,
      lambda_type = lambda,
      lambda_value = cvfit[[lambda]],
      accuracy = acc,
      selected_voxels = sum(used),
      total_voxels = ncol(X)
    ))
  }  # End of inner loop for lambda assessments

  #--------- Evaluating the chosen lambda ---------------
  cat("For this model, we will be choosing", lambda_choice, "\n")
  
  # Find the index where lambda.min is, calculate the accuracy with 1-CVM at this index
  i <- which(cvfit$lambda == cvfit[[lambda_choice]])
  acc <- 1 - cvfit$cvm[i]
  cat(sprintf("CV accuracy at lambda.1se: %.4f (chance = %.2f)\n", acc, 1 / nlevels(y)))

  # Confusion matrix from the held-out (pre-validated) predictions (lambda.min)
  cnf <- confusion.glmnet(cvfit$fit.preval, newy = y, family = "multinomial")[[i_min]]
  print(cnf)

  # Accuracy for each held-out run
  pred <- levels(y)[apply(cvfit$fit.preval[, , i], 1, which.max)]
  acc_by_run <- tapply(pred == y, run, mean)
  round(acc_by_run, 2)

  # How many voxels did the model use? (grouped penalty: same voxels for all genres)
  B <- do.call(cbind, lapply(coef(cvfit, s = lambda_choice), function(b) as.vector(b)[-1]))
  used <- rowSums(B != 0) > 0
  cat("Voxels with nonzero weights:", sum(used), "of", ncol(X), "\n")

  # Where are they? Put the weight size back into the brain mask and look at a slice
  w <- array(0, dim(d$mask)); w[d$mask] <- sqrt(rowSums(B^2))
  png(file.path(od, "weights_slice.png"), width = 600, height = 600)
  z <- dim(w)[3] %/% 2
  image(w[, , z], col = hcl.colors(64, "Inferno"), main = "|weights|, slice with most weight")
  dev.off()

  saveRDS(list(cvfit = cvfit, accuracy = acc, confusion = cnf, acc_by_run = acc_by_run,
              n_voxels = ncol(X), n_used = sum(used), pred = pred, y = y),
          file.path(od, "model_results.rds"))
  cat("End of model for ", sub, "\n")
  cat("\n")
}

cat("Final lambda comparison table for all subjects")
cat("\n")
print(comparison)


# # Is the accuracy better than chance?
# binom.test(sum(pred == y), length(y), p = 0.10)

# # Shuffle test: accuracy when genre labels are scrambled
# set.seed(2026)                     
# null_acc <- c()
# for (i in 1:1000) {
#   null_acc <- c(null_acc, mean(pred == sample(y)))
# }
# max(null_acc)                      # best accuracy from random labels
# mean(null_acc >= acc)              # p-value: share of shuffles that beat the real model

# # Simpler model: voxels used and accuracy at lambda.1se
# i_1se <- which(cvfit$lambda == cvfit$lambda.1se)
# cvfit$nzero[i_1se]
# 1 - cvfit$cvm[i_1se]
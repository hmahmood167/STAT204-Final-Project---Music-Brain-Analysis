# Compare subjects
# Run after 03_model.R and 04_pca.R have been run for each subject.
# Subjects without results yet are skipped.

library(ggplot2)

subjects <- c("sub-001", "sub-002", "sub-003", "sub-004", "sub-005")

# One color per subject, used in every plot
subject_colors <- c("sub-001" = "#cad182",   # red
                    "sub-002" = "#feeac7",   # light blue
                    "sub-003" = "#f7b1b0",   # green
                    "sub-004" = "#d88180",   # navy
                    "sub-005" = "#724319")   # salmon

# --- Collect each subject's results into two tables --------------------------------
summary_df <- data.frame()   # one row per subject
genre_df   <- data.frame()   # one row per subject per genre

for (s in subjects) {
  f_model <- file.path("output", s, "model_results.rds")
  f_pca   <- file.path("output", s, "pca_results.rds")
  if (!file.exists(f_model) | !file.exists(f_pca)) {
    message("Skipping ", s, ": results not found yet")
    next
  }

  res  <- readRDS(f_model)
  pca  <- readRDS(f_pca)
  y    <- res$y
  pred <- factor(res$pred, levels = levels(y))

  # SD of the accuracy across the held-out CV scanning runs
  run_sd <- sd(res$acc_by_run)

  summary_df <- rbind(summary_df, data.frame(
    subject      = s,
    accuracy     = mean(pred == y),
    accuracy_sd  = run_sd,
    voxels       = res$n_voxels,
    voxels_used  = res$n_used,
    PC1_variance = pca$var_exp[1],
    PC1_R2_genre = pca$r2_genre,
    PC1_R2_run   = pca$r2_run
  ))

  genre_acc <- tapply(pred == y, y, mean)     # accuracy for each genre
  genre_df  <- rbind(genre_df, data.frame(
    subject  = s,
    genre    = names(genre_acc),
    accuracy = as.vector(genre_acc)
  ))
}

# --- Summary table -----------------------------------------------------------------
summary_df
mean(summary_df$accuracy)      # average accuracy across subjects
write.csv(summary_df, file.path("output", "summary_by_subject.csv"), row.names = FALSE)

# =====================================================================================
# Plot 1: Comparing overall accuracy across subjects
# =====================================================================================
p1 <- ggplot(summary_df, aes(x = subject, y = accuracy, fill = subject)) +
  geom_col(width = 0.6) +
  geom_errorbar(aes(
    ymin = accuracy - accuracy_sd,
    ymax = accuracy + accuracy_sd
  ), width = 0.15) +
  geom_hline(yintercept = 0.10, linetype = "dashed") +
  geom_text(aes(
    y = accuracy + accuracy_sd,
    label = paste0(round(100 * accuracy, 1), "%")
  ), vjust = -0.7) +
  scale_fill_manual(values = subject_colors, guide = "none") +
  scale_y_continuous(labels = scales::percent) +
  theme_minimal() +
  labs(
    title = "Classification Accuracy by Subject",
    subtitle = "Error bars: +/- 1 SD across held-out runs. Dashed line: chance (10%)",
    x = "Subject",
    y = "Accuracy"
  )

print(p1)

ggsave(file.path("output", "compare_accuracy.png"),
       p1, width = 9, height = 5.5, bg = "white")
# =====================================================================================
# Plot 2: Accuracy for each genre, for each subject (heatmap)
# Same pattern in every row = the brain treats genres the same way across people
# =====================================================================================
# Order genres from easiest to hardest (averaged over subjects)
genre_order <- names(sort(tapply(genre_df$accuracy, genre_df$genre, mean), decreasing = TRUE))
genre_df$genre <- factor(genre_df$genre, levels = genre_order)

p2 <- ggplot(genre_df, aes(x = genre, y = subject, fill = accuracy)) +
  geom_tile(color = "white") +
  geom_text(aes(label = round(100 * accuracy)), size = 5) +
  scale_fill_distiller(palette = "Spectral") +
  labs(title = "Identifiable Genres by Subject",
       subtitle = "% of each genre's clips predicted correctly (chance = 10%)",
       x = "Genres", y = NULL, fill = "Accuracy") +
  theme_minimal(base_size = 10, base_family = "sans") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1),
         plot.title = element_text(face = "bold")) 
p2
ggsave(file.path("output", "compare_genres.png"), p2, width = 10, height = 4.5, bg = "white")

# =====================================================================================
# Plot 3: PCA across subjects - how much of the biggest pattern is genre?
# =====================================================================================
p3 <- ggplot(summary_df, aes(x = subject, y = PC1_R2_genre, fill = subject)) +
  geom_col(width = 0.6) +
  geom_text(aes(label = paste0(round(100 * PC1_R2_genre, 2), "%")),
            vjust = -0.6, fontface = "bold") +
  scale_fill_manual(values = subject_colors, guide = "none") +
  scale_y_continuous(labels = scales::percent, limits = c(0, 0.2)) +
  labs(title = "Genre explains little of the main pattern in every subject",
       subtitle = "Share of PC1 explained by genre (R-squared)",
       x = NULL, y = "R-squared") +
  theme_minimal(base_size = 14)
p3
ggsave(file.path("output", "compare_pca.png"), p3, width = 9, height = 5.5, bg = "white")
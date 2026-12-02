subjects <- sprintf("sub-%03d", 1:5)

for(sub in subjects){

  d <- readRDS(file.path("data", "processed",
                       paste0("features_", sub, ".rds")))

  stopifnot(nrow(d$X) == 480)
  stopifnot(nrow(d$events) == 480)
  stopifnot(length(unique(d$events$genre)) == 10)
  stopifnot(all(table(d$events$genre) == 48))
  stopifnot(length(unique(d$events$run)) == 12)
  stopifnot(all(table(d$events$run) == 40))
  stopifnot(ncol(d$X) == sum(d$mask))
  stopifnot(all(is.finite(d$X)))

  message("All checks passed for ", sub)
}
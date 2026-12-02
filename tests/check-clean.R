# AI generated (ChatGPT) data validation check to ensure 
# the RDS data files are all valid for the reviewer

subjects <- sprintf("sub-%03d", 1:5) #Establishing subject 1-5 vector

for(sub in subjects){

  d <- readRDS(file.path("data", "processed",
                       paste0("features_", sub, ".rds")))
  #Checking if all the row/column dimensions line up
  stopifnot(nrow(d$X) == 480)
  stopifnot(nrow(d$events) == 480)
  stopifnot(length(unique(d$events$genre)) == 10)
  stopifnot(all(table(d$events$genre) == 48))
  stopifnot(length(unique(d$events$run)) == 12)
  stopifnot(all(table(d$events$run) == 40))
  stopifnot(ncol(d$X) == sum(d$mask))
  #Checking if all values are finite numbers (no NA's, etc.)
  stopifnot(all(is.finite(d$X)))

  message("All checks passed for ", sub)
}
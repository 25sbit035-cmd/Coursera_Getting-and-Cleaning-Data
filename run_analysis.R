# run_analysis.R
# Getting and Cleaning Data - course project
# Cleans the UCI HAR (Samsung Galaxy S) dataset and writes tidy_data.txt

# ---- 0. Get the data -------------------------------------------------------
data_url <- "https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip"
zip_file <- "UCI_HAR_Dataset.zip"
data_dir <- "UCI HAR Dataset"

if (!file.exists(data_dir)) {
  if (!file.exists(zip_file)) {
    download.file(data_url, destfile = zip_file, mode = "wb")
  }
  unzip(zip_file)
}

# ---- 1. Read the lookup tables ---------------------------------------------
features <- read.table(file.path(data_dir, "features.txt"),
                       col.names = c("id", "name"), stringsAsFactors = FALSE)
activity_labels <- read.table(file.path(data_dir, "activity_labels.txt"),
                              col.names = c("id", "activity"),
                              stringsAsFactors = FALSE)

# Keep only the mean() and std() measurements (step 2).
# "meanFreq()" and the "angle(...)" variables are not means/stds of a
# measurement, so the pattern below leaves them out.
keep <- grep("-(mean|std)\\(\\)", features$name)

# ---- 2. Descriptive variable names (step 4) --------------------------------
clean_names <- features$name[keep]
clean_names <- sub("^t", "time", clean_names)
clean_names <- sub("^f", "frequency", clean_names)
clean_names <- gsub("Acc", "Accelerometer", clean_names)
clean_names <- gsub("Gyro", "Gyroscope", clean_names)
clean_names <- gsub("Mag", "Magnitude", clean_names)
clean_names <- gsub("BodyBody", "Body", clean_names)
clean_names <- gsub("-mean\\(\\)", "Mean", clean_names)
clean_names <- gsub("-std\\(\\)", "Std", clean_names)
clean_names <- gsub("-", "", clean_names)

# ---- 3. Read and merge training and test sets (step 1) ---------------------
read_set <- function(set) {
  x <- read.table(file.path(data_dir, set, paste0("X_", set, ".txt")))
  y <- read.table(file.path(data_dir, set, paste0("y_", set, ".txt")))
  s <- read.table(file.path(data_dir, set, paste0("subject_", set, ".txt")))

  x <- x[, keep]
  names(x) <- clean_names

  # Descriptive activity names (step 3)
  activity <- activity_labels$activity[match(y[[1]], activity_labels$id)]

  data.frame(subject = s[[1]], activity = activity, x,
             stringsAsFactors = FALSE)
}

merged <- rbind(read_set("train"), read_set("test"))

# ---- 4. Tidy data set: average per subject and activity (step 5) -----------
tidy <- aggregate(. ~ subject + activity, data = merged, FUN = mean)
tidy <- tidy[order(tidy$subject, tidy$activity), ]
rownames(tidy) <- NULL

write.table(tidy, file = "tidy_data.txt", row.names = FALSE)

# To read the result back in:
# read.table("tidy_data.txt", header = TRUE)

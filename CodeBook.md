# Code Book

This code book describes the data, variables and transformations behind `tidy_data.txt`, produced by `run_analysis.R`.

## Source data

Human Activity Recognition Using Smartphones Dataset (UCI Machine Learning Repository):
http://archive.ics.uci.edu/ml/datasets/Human+Activity+Recognition+Using+Smartphones

Data were collected from the accelerometer and gyroscope of a Samsung Galaxy S smartphone worn on the waist by 30 volunteers (aged 19-48) performing six activities. The original data were randomly split into a training set (70% of subjects) and a test set (30%). The signals were sampled at 50 Hz and processed in fixed-width windows of 2.56 seconds (128 readings) with 50% overlap. Each row of the original data is one such window, described by 561 features.

Original data zip: https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip

## Transformations

1. Read the training and test sets (`X_`, `y_` and `subject_` files) and combined each with its activity and subject identifiers.
2. Merged the training and test sets into one data set with `rbind`.
3. Kept only the measurements on the mean and standard deviation, meaning feature names containing `-mean()` or `-std()`. This leaves 66 of the 561 features. Variables such as `meanFreq()` and the `angle(...)` variables were not kept.
4. Replaced the numeric activity codes with the descriptive names from `activity_labels.txt`.
5. Renamed the variables with descriptive names:
   - leading `t` became `time`, leading `f` became `frequency`
   - `Acc` became `Accelerometer`, `Gyro` became `Gyroscope`, `Mag` became `Magnitude`
   - `BodyBody` became `Body` (a typo in the original feature names)
   - `-mean()` became `Mean`, `-std()` became `Std`, and the remaining dashes were removed
6. Built a second, independent tidy data set: the average of each variable for each subject and each activity.

## Tidy data set: `tidy_data.txt`

Dimensions: 180 rows (30 subjects x 6 activities) and 68 columns. The file is a space-separated text table with a header row. Read it with `read.table("tidy_data.txt", header = TRUE)`.

### Identifier variables

| Variable | Type | Values |
|---|---|---|
| `subject` | integer | 1 to 30, the volunteer who performed the activity |
| `activity` | character | `LAYING`, `SITTING`, `STANDING`, `WALKING`, `WALKING_DOWNSTAIRS`, `WALKING_UPSTAIRS` |

### Measurement variables (66)

Each value is the **average, over all windows for that subject and activity**, of the original mean or standard deviation of the signal.

**Units:** the original features are normalized and bounded within [-1, 1], so all measurement variables are unitless. The underlying signals were accelerometer readings (standard gravity units, `g`) and gyroscope readings (radians/second) before normalization.

**Naming scheme:** `<domain><signal><statistic><axis>`

- Domain: `time` (time-domain signal) or `frequency` (frequency-domain signal, obtained with a Fast Fourier Transform)
- Signal: see the list below
- Statistic: `Mean` (mean value) or `Std` (standard deviation)
- Axis: `X`, `Y` or `Z` for the three axes. Magnitude signals have no axis suffix.

**Signals measured per axis (X, Y, Z), each with Mean and Std:**

- `timeBodyAccelerometer`
- `timeGravityAccelerometer`
- `timeBodyAccelerometerJerk`
- `timeBodyGyroscope`
- `timeBodyGyroscopeJerk`
- `frequencyBodyAccelerometer`
- `frequencyBodyAccelerometerJerk`
- `frequencyBodyGyroscope`

Example: `timeBodyAccelerometerMeanX`, `frequencyBodyGyroscopeStdZ`.

**Magnitude signals (no axis), each with Mean and Std:**

- `timeBodyAccelerometerMagnitude`
- `timeGravityAccelerometerMagnitude`
- `timeBodyAccelerometerJerkMagnitude`
- `timeBodyGyroscopeMagnitude`
- `timeBodyGyroscopeJerkMagnitude`
- `frequencyBodyAccelerometerMagnitude`
- `frequencyBodyAccelerometerJerkMagnitude`
- `frequencyBodyGyroscopeMagnitude`
- `frequencyBodyGyroscopeJerkMagnitude`

Example: `timeBodyAccelerometerMagnitudeMean`, `frequencyBodyGyroscopeJerkMagnitudeStd`.

**Count check:** 8 per-axis signals x 3 axes + 9 magnitude signals = 33 signals; 33 x 2 statistics = 66 variables.

### Terms

- **Body / Gravity:** the acceleration signal was separated into body motion and gravity components using a low-pass filter.
- **Jerk:** the rate of change of body linear acceleration and angular velocity, derived in time.
- **Magnitude:** the Euclidean norm of the three axis values, calculated for each reading.

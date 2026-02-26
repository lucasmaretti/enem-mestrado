# 1. Install and load packages
install.packages("Matching")
install.packages("MatchIt") # For additional diagnostics
install.packages("cobalt")  # For balance checking
library(Matching)
library(MatchIt)
library(cobalt)

# Load your dataframe from CSV
df <- read.csv("dataframe.csv")

# Take a look at the first few rows to make sure it loaded correctly
head(df)

# Get a summary of the dataframe
summary(df)

# Check the structure of the dataframe
str(df)
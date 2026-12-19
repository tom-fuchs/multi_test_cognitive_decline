
# ============================================================
# Determination of multi-test reliable cognitive decline criteria
# ============================================================
#
# Purpose:
# Determine the minimum number of cognitive tests demonstrating
# reliable decline required to satisfy a prespecified battery-level
# false-positive probability.
#
# The method uses the binomial probability distribution to account
# for the accumulation of false-positive classifications when
# administering multiple cognitive tests.
#
# Assumptions:
# 1. Individual test-level false-positive probabilities are equal.
# 2. Test-level false-positive classifications are independent.
# 3. Calculations are conditional on the global null hypothesis
#    of no genuine cognitive decline.
#
# The complement of the cumulative false-positive probability
# represents theoretical specificity under the global null,
# not the positive predictive value of a decline classification.
#
# No external R packages are required.
# ============================================================


# ------------------------------------------------------------
# 1. User-defined parameters
# ------------------------------------------------------------

# Number of cognitive tests administered
n_tests <- 7

# Single-test confidence level
single_test_confidence <- 0.90

# Desired battery-level confidence threshold
# Defined as 1 minus the theoretical false-positive probability
target_battery_confidence <- 0.85

# Use the full two-sided error probability as a conservative
# estimate of the individual test-level false-positive probability.
#
# If FALSE, use half of the two-sided error probability,
# corresponding to decline in one direction under a symmetric
# null distribution.

conservative <- TRUE


# ------------------------------------------------------------
# 2. Calculate individual test-level false-positive probability
# ------------------------------------------------------------

p <- 1 - single_test_confidence

if (!conservative) {
  p <- p / 2
}


# ------------------------------------------------------------
# 3. Calculate probabilities for all possible numbers of tests
# ------------------------------------------------------------

k <- 0:n_tests

# Probability of exactly k false-positive classifications:
#
# P(X = k) = choose(n, k) * p^k * (1 - p)^(n - k)

prob_exact <- dbinom(
  x = k,
  size = n_tests,
  prob = p
)

# Cumulative probability of at least k false-positive
# classifications:
#
# P(X >= k) = sum of P(X = i), for i = k, ..., n

prob_at_least <- pbinom(
  q = k - 1,
  size = n_tests,
  prob = p,
  lower.tail = FALSE
)

# Complement of the cumulative false-positive probability

battery_confidence <- 1 - prob_at_least


# ------------------------------------------------------------
# 4. Generate results table
# ------------------------------------------------------------

results <- data.frame(
  Tests_required = k,
  Total_tests = n_tests,
  Probability_exactly_k = prob_exact,
  Cumulative_false_positive = prob_at_least,
  Battery_confidence = battery_confidence,
  Meets_target = battery_confidence >= target_battery_confidence
)

# Exclude the criterion requiring zero tests to decline
results <- subset(results, Tests_required >= 1)

# Identify the minimum number of tests required

eligible <- results$Tests_required[results$Meets_target]

minimum_tests <- if (length(eligible) > 0) {
  min(eligible)
} else {
  NA_integer_
}


# ------------------------------------------------------------
# 5. Display results
# ------------------------------------------------------------

print(results, digits = 5, row.names = FALSE)

cat(
  "\nNumber of cognitive tests:", n_tests,
  "\nSingle-test confidence:", single_test_confidence * 100, "%",
  "\nSingle-test false-positive probability:", p * 100, "%",
  "\nTarget battery-level confidence:",
  target_battery_confidence * 100, "%",
  "\nMinimum number of tests required:", minimum_tests,
  "\n"
)

if (!is.na(minimum_tests)) {
  
  selected <- subset(
    results,
    Tests_required == minimum_tests
  )
  
  cat(
    "\nSelected criterion:",
    paste0(">=", minimum_tests, "/", n_tests),
    "\nTheoretical false-positive probability:",
    round(selected$Cumulative_false_positive * 100, 3), "%",
    "\nTheoretical battery-level confidence:",
    round(selected$Battery_confidence * 100, 3), "%",
    "\n"
  )
  
} else {
  
  cat("\nNo classification criterion meets the target.\n")
  
}


# ------------------------------------------------------------
# 6. Visualize battery-level confidence
# ------------------------------------------------------------

barplot(
  height = results$Battery_confidence * 100,
  names.arg = paste0(">=", results$Tests_required, "/", n_tests),
  ylim = c(0, 110),
  col = ifelse(results$Meets_target, "steelblue", "grey80"),
  border = "black",
  xlab = "Minimum number of tests demonstrating reliable decline",
  ylab = "Theoretical battery-level confidence (%)",
  main = "Determination of multi-test decline criteria"
) -> bar_positions

abline(
  h = target_battery_confidence * 100,
  col = "red",
  lty = 2,
  lwd = 2
)

text(
  x = bar_positions,
  y = results$Battery_confidence * 100 + 3,
  labels = paste0(
    round(results$Battery_confidence * 100, 2), "%"
  ),
  cex = 0.8
)

legend(
  "bottomright",
  legend = paste0(
    "Target confidence: ",
    target_battery_confidence * 100, "%"
  ),
  col = "red",
  lty = 2,
  lwd = 2,
  bty = "n"
)

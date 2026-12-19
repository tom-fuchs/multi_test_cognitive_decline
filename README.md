# Multi-test cognitive decline
R implementation of a binomial probability-based approach for determining reliable cognitive decline criteria across multiple cognitive tests. Users can specify the number of tests, single-test confidence level, and desired battery-level confidence threshold to identify criteria that limit the theoretical cumulative false-positive probability.


# Determining Multi-Test Criteria for Reliable Cognitive Decline

## Overview

This repository provides an R implementation of a binomial probability-based approach for determining criteria for reliable cognitive decline across multiple cognitive tests.

When administering a battery of cognitive tests, the probability of observing at least one false-positive classification increases with the number of tests administered. This approach accounts for the accumulation of false-positive probabilities and identifies the minimum number of tests that must demonstrate reliable decline to satisfy a prespecified battery-level statistical threshold.

The code is intended to facilitate methodological transparency, reproducibility, and application across different cognitive test batteries.

## Requirements

- R
- No additional R packages are required.
- No participant-level data are required.

## Usage

Download and run `multidomain_cognitive_decline_thresholds.R`.

The following parameters can be modified directly within the script

 Parameter  Description  Default 
---------
 `n_tests`  Number of cognitive tests administered  7 
 `single_test_confidence`  Individual test-level confidence  0.90 
 `target_battery_confidence`  Desired battery-level confidence threshold  0.85 
 `conservative`  Use the full two-sided error probability  TRUE 

The script automatically generates

- The probability of exactly k false-positive classifications.
- The cumulative probability of at least k false-positive classifications.
- The complementary battery-level probability (theoretical specificity).
- The minimum number of tests required to meet the prespecified threshold.
- A visualization of battery-level probabilities across candidate criteria.

## Statistical methodology

### 1. Individual test-level false-positive probability

The individual test-level false-positive probability (p) is derived from the specified single-test confidence level.

By default, the full two-sided error probability is used as a conservative estimate

$$
p = 1 - C_{mathrm{test}}
$$

Alternatively, users may specify the directional false-positive probability, corresponding to half of the two-sided error probability under a symmetric null distribution.

### 2. Binomial probability

Assuming independent test-level classifications and equal individual false-positive probabilities, the probability of observing exactly k false-positive classifications across n cognitive tests is

$$
P(X=k)=binom{n}{k}p^k(1-p)^{n-k}
$$

### 3. Cumulative false-positive probability

The probability of observing at least k false-positive classifications is

$$
P(Xgeq k)=sum_{i=k}^{n}binom{n}{i}p^i(1-p)^{n-i}
$$

### 4. Battery-level confidence threshold

The complement of the cumulative false-positive probability is calculated as

$$
C_{mathrm{battery}}(k)=1-P(Xgeq k)
$$

Here, battery-level confidence is operationally defined as one minus the theoretical cumulative false-positive probability under the global null hypothesis.

The minimum number of tests required to demonstrate reliable decline is determined by identifying the smallest value of k that satisfies the prespecified battery-level threshold

$$
k_{min}=min{kC_{mathrm{battery}}(k)geq C_{mathrm{target}}}
$$

## Worked example

Consider a cognitive battery comprising seven cognitive tests, with the following parameters

- Number of tests 7
- Single-test confidence 90%
- Conservative individual false-positive probability 10%
- Target battery-level confidence 85%

The resulting theoretical probabilities are

 Minimum tests declined  Cumulative false-positive probability  Battery-level confidence 
---------
 ≥17  52.17%  47.83% 
 ≥27  14.97%  85.03% 
 ≥37  2.57%  97.43% 
 ≥47  0.27%  99.73% 
 ≥57  0.018%  99.982% 
 ≥67  0.00064%  99.99936% 
 ≥77  0.00001%  99.99999% 

Accordingly, requiring reliable decline on at least two of seven cognitive tests satisfies the prespecified battery-level confidence threshold of 85%.

## Assumptions and limitations

The binomial approach assumes

1. Independence of test-level false-positive classifications.
2. Equal false-positive probabilities across individual cognitive tests.
3. Appropriate calibration of the individual test-level reliable decline criteria.
4. A global null hypothesis of no genuine cognitive decline across the cognitive battery.

Correlations between cognitive tests or their measurement errors may result in deviations from the theoretical binomial probabilities. Consequently, empirical validation using appropriate reference populations is encouraged.

The calculated battery-level confidence represents theoretical specificity under the global null hypothesis. It should not be interpreted as the posterior probability that an individual classified as declining has experienced genuine cognitive decline (positive predictive value).

The script determines the minimum number of tests required to demonstrate reliable decline. It does not independently derive the single-test reliable change indices or their corresponding score cut-offs.

## Intended applications

Although developed in the context of longitudinal cognitive assessment in multiple sclerosis, this approach may be applied to other clinical and research settings involving multiple cognitive tests or repeated neuropsychological assessments.

## Citation

If you use or adapt this code in your research, please cite this repository and the associated manuscript.

The manuscript citation will be added upon publication.

## Author

Thomas A. Fuchs, MD, PhD

MS Center Amsterdam

Department of Anatomy & Neurosciences

Amsterdam UMC, Amsterdam, the Netherlands

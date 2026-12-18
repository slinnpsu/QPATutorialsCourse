# QPATutorialsCourse

Interactive learnr tutorials for PLSC 309H: Quantitative Political Analysis 
at Penn State University. Tutorials use `gradethis` to check exercise answers.

## Installation

```r
devtools::install_github("slinnpsu/QPATutorialsCourse")
```

## Changes in the Spring 2027 Release

The Spring 2027 release (version 2.0.0) removes the tutorial on hypothesis tests for two interval variables. The test of a relationship between two interval variables is now taught through the slope in Simple Regression, so the tutorials that followed it each moved up one number: Simple Regression is now Tutorial 14, and Logistic Regression: Visualizing Predicted Probabilities is now Tutorial 20. Tutorials can still be launched by name, for example `qpa_launch("regressionSimple")`, under either numbering.

The Fall 2026 version, with the earlier numbering and the removed tutorial, remains available:

```r
devtools::install_github("slinnpsu/QPATutorialsCourse@fall-2026")
```

## Running a Tutorial

```r
learnr::run_tutorial("01-rBasics1", "QPATutorialsCourse")
```

## Available Tutorials

| Number | Folder | Topic |
|--------|--------|-------|
| 1 | 01-rBasics1 | R Basics: Part 1 |
| 2 | 02-rBasics2 | R Basics: Part 2 |
| 3 | 03-levels | Levels of Measurement |
| 4 | 04-univariateNom | Univariate Description: Nominal Variables |
| 5 | 05-univariateOrd | Univariate Description: Ordinal Variables |
| 6 | 06-univariateInt | Univariate Description: Interval Variables |
| 7 | 07-bivariateCat | Bivariate Description: Two Categorical Variables |
| 8 | 08-bivariateCatInt | Bivariate Description: Categorical and Interval Variables |
| 9 | 09-bivariateInt | Bivariate Description: Two Interval Variables |
| 10 | 10-inferencelogic | Logic of Inference |
| 11 | 11-hypothesisConfidence | Hypothesis Testing and Confidence Intervals |
| 12 | 12-HypTestTwoCat | Hypothesis Tests: Two Categorical Variables |
| 13 | 13-HypTestOneCatOneInt | Hypothesis Tests: Categorical and Interval Variables |
| 14 | 14-regressionSimple | Simple Regression |
| 15 | 15-regressionMultiple | Multiple Regression |
| 16 | 16-regressionPredictions | From Coefficients to Predicted Values |
| 17 | 17-regressionInteractions | Interactions in Multiple Regression |
| 18 | 18-regressionPredictionsInteractions | Prediction Plots for Interaction Models |
| 19 | 19-logit | Logistic Regression |
| 20 | 20-logitPredictions | Logistic Regression: Visualizing Predicted Probabilities |

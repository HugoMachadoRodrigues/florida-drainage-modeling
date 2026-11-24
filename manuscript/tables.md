**Table 6.** The efficiency identity evaluated per product: the untrimmed dispersion ratio γ = SD(*p*)/SD(*o*), on which the identity is exact, the Pearson correlation, the achieved debiased efficiency, the attainable ceiling with its 95% interval, and the calibration diagnostic γ − max(*r*, 0).

| Product | *n* | γ (untrimmed) | *r* (Pearson) | Achieved dbNSE | Ceiling | 95% CI on the ceiling | γ − max(*r*, 0) |
|---|---|---|---|---|---|---|---|
| POLARIS | 573 | 0.192 | +0.022 | −0.0286 | 0.0005 | 0.000 to 0.009 | 0.170 |
| ROSETTA 3 | 554 | 0.096 | +0.041 | −0.0014 | 0.0017 | 0.000 to 0.014 | 0.055 |
| SOLUS100 + ROSETTA 3 | 459 | 0.136 | −0.010 | −0.0212 | 0.0000 | 0.000 to 0.005 | 0.136 |
| Schaap et al. | 228 | 0.570 | +0.009 | −0.3148 | 0.0001 | 0.000 to 0.019 | 0.561 |
| gSSURGO | 289 | 0.998 | −0.103 | −1.2016 | 0.0000 | 0.000 to 0.000 | 0.998 |
| CoGTF | 553 | 0.760 | +0.715 | +0.5089 | 0.5110 | 0.440 to 0.588 | 0.046 |


**Table 3.** The physical bounds applied to every product's parameters before any integration, with what each bound removes. The bounds are stated rather than tuned. Two products lose material for reasons of the extraction rather than of the model: 1,154 Schaap et al. nodata sentinels, which carry *n* exactly 1, and 70 divergent gSSURGO fits.


| Product | Layers with finite α and *n* | Admissible | Removed | % | Reason |
|---|---|---|---|---|---|
| POLARIS | 5,993 | 5,979 | 14 | 0.2 | 14 with θ~s~ above 0.80 |
| ROSETTA 3 | 5,880 | 5,880 | 0 | 0.0 | none |
| SOLUS100 + ROSETTA 3 | 5,834 | 5,834 | 0 | 0.0 | none |
| Schaap et al. | 5,884 | 4,730 | 1,154 | 19.6 | 1,154 nodata sentinels carrying *n* = 1 exactly, reported as valid by the status field |
| gSSURGO | 2,937 | 2,867 | 70 | 2.4 | 70 divergent fits with α above 0.5 cm^−1^, maximum 4.09 × 10^10^ cm^−1^ |
| CoGTF | 5,844 | 5,842 | 2 | 0.0 | 2 with θ~s~ above 0.80 |


**Table 10.** Median difference in volumetric water content (cm^3^ cm^−3^), prediction minus measurement, at the ten standardized pressure heads over the measured layers containing at least 85% sand, each product after the physical parameter screen of Table 3; n is the number of layers. Positive means the product is too wet. CoGTF was trained on these records and its values are in sample.


| Head (cm) | 3.5 | 20 | 30 | 45 | 60 | 80 | 100 | 150 | 200 | 345 | n |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Measured | 0.387 | 0.361 | 0.339 | 0.261 | 0.187 | 0.137 | 0.113 | 0.090 | 0.080 | 0.068 | 4,077 |
| POLARIS | +0.021 | −0.073 | −0.088 | −0.046 | 0.000 | +0.027 | +0.033 | +0.032 | +0.027 | +0.018 | 4,072 |
| ROSETTA 3 | −0.023 | −0.041 | −0.083 | −0.081 | −0.055 | −0.037 | −0.027 | −0.020 | −0.017 | −0.011 | 4,062 |
| SOLUS100 + ROSETTA 3 | −0.017 | −0.041 | −0.106 | −0.113 | −0.082 | −0.055 | −0.042 | −0.029 | −0.023 | −0.014 | 3,935 |
| Schaap et al. | +0.021 | +0.022 | +0.023 | +0.067 | +0.103 | +0.120 | +0.118 | +0.098 | +0.084 | +0.061 | 3,120 |
| gSSURGO | −0.023 | −0.065 | −0.080 | −0.033 | +0.015 | +0.037 | +0.044 | +0.038 | +0.031 | +0.018 | 2,035 |
| CoGTF | +0.012 | +0.010 | +0.005 | +0.021 | +0.034 | +0.036 | +0.031 | +0.017 | +0.011 | +0.007 | 3,943 |

**Table 11.** Excess water released by each product at each profile's own reference *D*~1~, attributed to the depth band it came from, as means over each product's profiles among the 320 eligible profiles whose reference *D*~1~ reaches 30 cm (last column), so the bands sum to the total exactly. This is the contribution of the 0 to 30 cm interval and not a decomposition of the whole profile. Both sides are on the clamped reference, except in the column that repeats the total on the native one.



| Product | 0 to 10 cm | 10 to 20 cm | 20 to 30 cm | Total, clamped | Total, native | Profiles |
|---|---|---|---|---|---|---|
| POLARIS | 1.246 | 1.238 | 0.749 | 3.233 | 3.956 | 319 |
| ROSETTA 3 | 0.757 | 0.473 | 0.128 | 1.358 | 1.366 | 314 |
| SOLUS100 + ROSETTA 3 | 1.101 | 0.633 | 0.159 | 1.893 | 1.897 | 256 |
| Schaap et al. | 0.045 | 0.124 | 0.029 | 0.197 | 0.233 | 158 |
| gSSURGO | 0.611 | 0.686 | 0.397 | 1.694 | 2.182 | 167 |
| CoGTF | 0.190 | 0.103 | −0.013 | 0.280 | 0.295 | 312 |

**Table 12.** Two properties of the evaluation of *D*~1~, the water-table depth at which a profile under hydrostatic equilibrium has released 1 cm of water. (a) The criteria on the two saturation references of Table 2: median error (prediction minus reference), trimmed dispersion ratio γ, Spearman rank correlation and debiased Nash-Sutcliffe efficiency (dbNSE). (b) The number of distinct values of *D*~1~ at 0.1 cm and the share of profiles in the five commonest values. CoGTF was trained on these records and its values are in sample.


**(a) The two saturation references.**

| Product | Profiles | Median error, native (cm) | Median error, clamped (cm) | trimmed γ, native | trimmed γ, clamped | Spearman, native | Spearman, clamped | dbNSE, native | dbNSE, clamped |
|---|---|---|---|---|---|---|---|---|---|
| POLARIS | 573 | −16.6 | −13.8 | 0.126 | 0.122 | +0.028 | +0.032 | −0.031 | −0.029 |
| ROSETTA 3 | 554 | −2.5 | −2.5 | 0.074 | 0.081 | +0.065 | +0.066 | −0.001 | −0.001 |
| SOLUS100 + ROSETTA 3 | 459 | −3.6 | −3.6 | 0.098 | 0.102 | +0.002 | +0.001 | −0.018 | −0.021 |
| Schaap et al. | 228 | +3.8 | +4.4 | 0.512 | 0.552 | −0.024 | −0.026 | −0.274 | −0.315 |
| gSSURGO | 289 | −9.1 | −7.2 | 0.367 | 0.269 | −0.278 | −0.280 | −1.366 | −1.202 |
| CoGTF | 553 | +0.5 | +0.7 | 0.721 | 0.704 | +0.719 | +0.720 | +0.507 | +0.509 |


**(b) Discreteness of the predicted distribution.**

| Series | Profiles | Distinct values | Share in the five commonest |
|---|---|---|---|
| Reference | 578 | 282 | 5% |
| POLARIS | 573 | 74 | 25% |
| ROSETTA 3 | 554 | 44 | 41% |
| SOLUS100 + ROSETTA 3 | 459 | 52 | 33% |
| Schaap et al. | 228 | 121 | 11% |
| gSSURGO | 289 | 88 | 17% |
| CoGTF | 553 | 229 | 6% |


**Table 15.** Correlation of each product with the reference for the drained volume *V*(*d*) released when the water table stands at depth *d* = 30, 60, 90 and 120 cm, with the measured-texture control; *D*~1~, the depth at which 1 cm has been released, is one level set of *V*(*d*). The raw columns are Spearman rank correlations and the partials are Pearson, so the two sets of columns are not the same statistic. CoGTF was trained on these records and its values are in sample.

**(a) The drained volume at each water-table depth: Spearman ρ as computed, and Pearson *r* after partialling out depth-weighted measured sand and clay over 0 to 120 cm and maximum measured depth.**

| Product | V(30) Spearman | V(60) Spearman | V(90) Spearman | V(120) Spearman | V(30) Pearson partial | V(60) Pearson partial | V(90) Pearson partial | V(120) Pearson partial |
|---|---|---|---|---|---|---|---|---|
| POLARIS | +0.022 | +0.023 | +0.084 | +0.192 | +0.015 | −0.001 | +0.023 | +0.068 |
| ROSETTA 3 | +0.034 | +0.336 | +0.411 | +0.508 | +0.009 | +0.103 | +0.059 | +0.008 |
| SOLUS100 + ROSETTA 3 | −0.011 | +0.144 | +0.209 | +0.311 | −0.025 | −0.003 | −0.016 | −0.009 |
| Schaap et al. | −0.036 | +0.049 | +0.136 | +0.206 | −0.100 | −0.042 | +0.029 | +0.072 |
| gSSURGO | −0.261 | −0.061 | +0.104 | +0.216 | −0.141 | −0.059 | +0.072 | +0.126 |
| CoGTF | +0.704 | +0.800 | +0.762 | +0.728 | +0.799 | +0.842 | +0.770 | +0.709 |

**(b) Spearman ρ for the increments of drained volume between successive water-table depths. These are increments of water-table depth, not bands of soil depth: each includes water released by the whole column above the deeper water table.**

| Product | V(30) | V(60) − V(30) | V(90) − V(60) | V(120) − V(90) |
|---|---|---|---|---|
| POLARIS | +0.022 | +0.018 | +0.179 | +0.333 |
| ROSETTA 3 | +0.034 | +0.372 | +0.370 | +0.548 |
| SOLUS100 + ROSETTA 3 | −0.011 | +0.173 | +0.191 | +0.308 |
| Schaap et al. | −0.036 | +0.078 | +0.236 | +0.265 |
| gSSURGO | −0.261 | +0.036 | +0.250 | +0.409 |
| CoGTF | +0.704 | +0.784 | +0.624 | +0.565 |

**Table 16.** The four criteria for *D*~q~, the water-table depth at which a profile has released *q* cm of water, at four release thresholds: median error (prediction minus reference), trimmed dispersion ratio γ, Spearman ρ with its 95% bootstrap interval over profiles, and debiased Nash-Sutcliffe efficiency (dbNSE). *D*~q~ must fall inside the 1 to 200 cm integration grid and inside the profile's own maximum measured depth, so each product is followed on one fixed set of profiles, those for which its *D*~q~ is defined at all four thresholds. CoGTF was trained on these records and its values are in sample.

*q* = 0.5 cm released. Reference *D*~q~: n = 575, median 23.2 cm, 1st to 99th percentile span 35.8 cm.

| Product | Profiles | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE |
|---|---|---|---|---|---|
| POLARIS | 556 | −9.8 | 0.092 | +0.026 (−0.05, +0.11) | −0.021 |
| ROSETTA 3 | 537 | +1.0 | 0.030 | −0.028 (−0.11, +0.05) | −0.005 |
| SOLUS100 + ROSETTA 3 | 445 | +0.6 | 0.044 | +0.008 (−0.09, +0.11) | −0.008 |
| Schaap et al. | 221 | +4.7 | 0.364 | −0.040 (−0.17, +0.09) | −0.151 |
| gSSURGO | 277 | −4.7 | 0.229 | −0.226 (−0.34, −0.11) | −0.970 |
| CoGTF | 536 | +2.5 | 0.650 | +0.656 (+0.59, +0.71) | +0.403 |

*q* = 1 cm released. Reference *D*~q~: n = 573, median 31.6 cm, 1st to 99th percentile span 41.7 cm.

| Product | Profiles | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE |
|---|---|---|---|---|---|
| POLARIS | 556 | −13.7 | 0.116 | +0.017 (−0.06, +0.10) | −0.028 |
| ROSETTA 3 | 537 | −2.4 | 0.078 | +0.071 (−0.02, +0.15) | −0.001 |
| SOLUS100 + ROSETTA 3 | 445 | −3.5 | 0.098 | −0.000 (−0.09, +0.10) | −0.020 |
| Schaap et al. | 221 | +4.2 | 0.545 | −0.047 (−0.18, +0.09) | −0.323 |
| gSSURGO | 277 | −7.2 | 0.276 | −0.269 (−0.38, −0.15) | −0.969 |
| CoGTF | 536 | +0.8 | 0.698 | +0.727 (+0.67, +0.78) | +0.519 |

*q* = 2 cm released. Reference *D*~q~: n = 567, median 41.3 cm, 1st to 99th percentile span 50.2 cm.

| Product | Profiles | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE |
|---|---|---|---|---|---|
| POLARIS | 556 | −16.6 | 0.149 | +0.002 (−0.08, +0.09) | −0.038 |
| ROSETTA 3 | 537 | −5.0 | 0.154 | +0.186 (+0.10, +0.26) | +0.026 |
| SOLUS100 + ROSETTA 3 | 445 | −7.2 | 0.157 | +0.055 (−0.04, +0.15) | −0.024 |
| Schaap et al. | 221 | +5.5 | 0.805 | −0.042 (−0.18, +0.10) | −0.601 |
| gSSURGO | 277 | −7.0 | 0.336 | −0.232 (−0.35, −0.11) | −0.880 |
| CoGTF | 536 | +0.4 | 0.762 | +0.783 (+0.73, +0.82) | +0.602 |

*q* = 5 cm released. Reference *D*~q~: n = 560, median 58.0 cm, 1st to 99th percentile span 58.1 cm.

| Product | Profiles | Median error (cm) | Trimmed γ | Spearman ρ (95% CI) | dbNSE |
|---|---|---|---|---|---|
| POLARIS | 556 | −17.7 | 0.198 | −0.007 (−0.09, +0.08) | −0.063 |
| ROSETTA 3 | 537 | −7.1 | 0.246 | +0.321 (+0.24, +0.39) | +0.085 |
| SOLUS100 + ROSETTA 3 | 445 | −12.2 | 0.202 | +0.139 (+0.05, +0.23) | −0.015 |
| Schaap et al. | 221 | +11.9 | 1.179 | +0.029 (−0.11, +0.16) | −1.110 |
| gSSURGO | 277 | −2.8 | 0.424 | −0.064 (−0.19, +0.07) | −0.586 |
| CoGTF | 536 | +1.9 | 0.794 | +0.802 (+0.75, +0.84) | +0.601 |

**Table 5.** The component-clustered simultaneous band and the cross-validated recalibration. The band resamples mapped soil components rather than profiles, reuses one draw at every target and applies a sup-t multiplier, so that it covers all five targets jointly with 95% probability; the multipliers are 2.32 to 2.43 against the 1.96 a pointwise normal interval would use. The slope in (b) is that of the in-sample recalibration of the reference on the prediction, *r*/γ, not the slope of prediction on reference that Section 3.4 reports.

**(a) Spearman ρ with the reference at each target of the depth family, with simultaneous and pointwise 95% intervals.**

| Product | Target | Spearman | Simultaneous 95% | Pointwise 95% |
|---|---|---|---|---|
| POLARIS | *D*~1~ | +0.032 | (−0.08, +0.15) | (−0.06, +0.13) |
|  | V(30) | +0.022 | (−0.09, +0.13) | (−0.07, +0.12) |
|  | V(60) | +0.023 | (−0.10, +0.14) | (−0.07, +0.12) |
|  | V(90) | +0.084 | (−0.04, +0.20) | (−0.01, +0.19) |
|  | V(120) | +0.192 | (+0.07, +0.31) | (+0.09, +0.29) |
| ROSETTA 3 | *D*~1~ | +0.066 | (−0.03, +0.16) | (−0.01, +0.14) |
|  | V(30) | +0.034 | (−0.07, +0.14) | (−0.05, +0.12) |
|  | V(60) | +0.336 | (+0.21, +0.47) | (+0.23, +0.44) |
|  | V(90) | +0.411 | (+0.29, +0.54) | (+0.31, +0.51) |
|  | V(120) | +0.508 | (+0.40, +0.62) | (+0.42, +0.60) |
| SOLUS100 + ROSETTA 3 | *D*~1~ | +0.001 | (−0.13, +0.13) | (−0.11, +0.10) |
|  | V(30) | −0.011 | (−0.14, +0.12) | (−0.12, +0.09) |
|  | V(60) | +0.144 | (+0.01, +0.27) | (+0.04, +0.25) |
|  | V(90) | +0.209 | (+0.08, +0.34) | (+0.11, +0.32) |
|  | V(120) | +0.311 | (+0.19, +0.43) | (+0.21, +0.41) |
| Schaap et al. | *D*~1~ | −0.026 | (−0.21, +0.16) | (−0.18, +0.13) |
|  | V(30) | −0.036 | (−0.23, +0.15) | (−0.19, +0.12) |
|  | V(60) | +0.049 | (−0.15, +0.25) | (−0.12, +0.21) |
|  | V(90) | +0.136 | (−0.06, +0.33) | (−0.03, +0.30) |
|  | V(120) | +0.206 | (+0.02, +0.39) | (+0.05, +0.36) |
| gSSURGO | *D*~1~ | −0.280 | (−0.44, −0.12) | (−0.41, −0.15) |
|  | V(30) | −0.261 | (−0.43, −0.10) | (−0.39, −0.13) |
|  | V(60) | −0.061 | (−0.26, +0.13) | (−0.22, +0.10) |
|  | V(90) | +0.104 | (−0.10, +0.30) | (−0.06, +0.26) |
|  | V(120) | +0.216 | (+0.02, +0.41) | (+0.05, +0.37) |
| CoGTF | *D*~1~ | +0.720 | (+0.65, +0.80) | (+0.65, +0.77) |
|  | V(30) | +0.704 | (+0.63, +0.78) | (+0.64, +0.76) |
|  | V(60) | +0.800 | (+0.74, +0.86) | (+0.74, +0.85) |
|  | V(90) | +0.762 | (+0.70, +0.82) | (+0.71, +0.81) |
|  | V(120) | +0.728 | (+0.66, +0.79) | (+0.67, +0.78) |

**(b) Efficiency as issued (debiased), and after a free-slope affine recalibration fitted in sample and out of fold.**

| Product | Target | *n* | As issued | Best in-sample | Out-of-fold | Slope, reference on prediction |
|---|---|---|---|---|---|---|
| POLARIS | *D*~1~ | 573 | −0.029 | 0.000 | −0.008 | +0.113 |
| ROSETTA 3 | *D*~1~ | 554 | −0.001 | +0.002 | −0.005 | +0.425 |
| SOLUS100 + ROSETTA 3 | *D*~1~ | 459 | −0.021 | 0.000 | −0.011 | −0.074 |
| Schaap et al. | *D*~1~ | 228 | −0.315 | 0.000 | −0.025 | +0.016 |
| gSSURGO | *D*~1~ | 289 | −1.202 | +0.011 | −0.408 | −0.103 |
| CoGTF | *D*~1~ | 553 | +0.509 | +0.511 | +0.501 | +0.940 |
| POLARIS | V(120) | 573 | +0.029 | +0.050 | +0.035 | +0.605 |
| ROSETTA 3 | V(120) | 554 | +0.239 | +0.248 | +0.234 | +1.242 |
| SOLUS100 + ROSETTA 3 | V(120) | 459 | +0.063 | +0.092 | +0.071 | +0.641 |
| Schaap et al. | V(120) | 228 | −0.215 | +0.050 | +0.002 | +0.303 |
| gSSURGO | V(120) | 289 | −0.057 | +0.058 | +0.020 | +0.415 |
| CoGTF | V(120) | 553 | +0.542 | +0.546 | +0.535 | +0.921 |


**Table 4.** The reference *D*~1~: its reliability, its structure by mapped soil series, and what a prediction reaches at profiles it has not seen. The reliability recomputes the reference 500 times per profile with whole measured-minus-fitted residual curves resampled; an error that displaces a whole curve leaves no residual, so it is a partial estimate.


**(a) Reliability, and each product's Spearman ρ with the reference as computed and as corrected for attenuation by it.**

| Quantity | Value |
|---|---|
| Variance of the reference *D*~1~ across profiles | 88.00 cm^2^ |
| Variance within profiles across replicates | 9.88 cm^2^ |
| **Reliability, 1 − Var(error)/Var(total)** | **0.89** |


| Product | As computed | Disattenuated | Shift |
|---|---|---|---|
| POLARIS | +0.032 | +0.034 | +0.002 |
| ROSETTA 3 | +0.066 | +0.070 | +0.004 |
| SOLUS100 + ROSETTA 3 | +0.001 | +0.002 | 0.000 |
| Schaap et al. | −0.026 | −0.027 | −0.002 |
| gSSURGO | −0.280 | −0.297 | −0.017 |
| CoGTF | +0.720 | +0.764 | +0.044 |


**(b) Structure by mapped soil series: the intraclass correlation (ICC), over the series holding at least two profiles, with the within-series variance.**

| Quantity | ICC | Profiles | Series | Within-series variance |
|---|---|---|---|---|
| Reference *D*~1~ | 0.155 | 525 | 100 | 73.16 cm^2^ |
| Profile sand | 0.589 | 525 | 100 | 3.2 %^2^ |


**(c) Between-series dispersion ratio: the SD of the series means of the prediction over that of the reference.**

| Product | Series | SD of series mean reference (cm) | SD of series mean prediction (cm) | Ratio |
|---|---|---|---|---|
| POLARIS | 100 | 6.44 | 1.23 | 0.192 |
| ROSETTA 3 | 95 | 6.34 | 0.70 | 0.110 |
| SOLUS100 + ROSETTA 3 | 87 | 6.63 | 0.75 | 0.113 |
| Schaap et al. | 40 | 4.39 | 2.85 | 0.649 |
| gSSURGO | 59 | 6.58 | 9.29 | 1.412 |
| CoGTF | 97 | 6.21 | 5.29 | 0.851 |


**(d) Out-of-sample benchmarks over the 578 eligible profiles, each profile predicted without its own value.**

| Benchmark | Profiles | Median error (cm) | Trimmed γ | *r* | Spearman ρ (95% CI) | dbNSE |
|---|---|---|---|---|---|---|
| Map: kriged from other profiles, no exclusion | 578 | −0.3 | 0.545 | +0.483 | +0.479 (+0.41, +0.55) | +0.227 |
| Map: kriged from other profiles, none within 1 km (reported) | 578 | −0.2 | 0.526 | +0.437 | +0.432 (+0.35, +0.50) | +0.180 |
| Map: kriged from other profiles, none within 5 km | 578 | +0.4 | 0.454 | +0.345 | +0.363 (+0.29, +0.44) | +0.109 |
| Map: kriged from other profiles, none within 10 km | 578 | +0.5 | 0.365 | +0.278 | +0.286 (+0.21, +0.36) | +0.069 |
| Series: mean of the other profiles in the same mapped component | 578 | −0.3 | 0.477 | +0.263 | +0.249 (+0.17, +0.32) | −0.027 |
| Texture: measured texture, out of fold | 578 | −0.5 | 0.147 | +0.093 | +0.063 (−0.02, +0.14) | +0.002 |


**(e) The map benchmark on each product's own profiles, beside the product.**

| Product | Profiles | Benchmark ρ (95% CI) | Benchmark dbNSE | Product ρ | Product dbNSE |
|---|---|---|---|---|---|
| POLARIS | 573 | +0.440 (+0.37, +0.51) | +0.187 | +0.032 | −0.029 |
| ROSETTA 3 | 554 | +0.442 (+0.37, +0.51) | +0.188 | +0.066 | −0.001 |
| SOLUS100 + ROSETTA 3 | 459 | +0.424 (+0.34, +0.50) | +0.179 | +0.001 | −0.021 |
| Schaap et al. | 228 | +0.289 (+0.15, +0.41) | +0.023 | −0.026 | −0.315 |
| gSSURGO | 289 | +0.453 (+0.36, +0.54) | +0.196 | −0.280 | −1.202 |
| CoGTF | 553 | +0.418 (+0.34, +0.49) | +0.159 | +0.720 | +0.509 |

**Table 8.** The five constants that decide which profiles are evaluated and how Figure 1b is drawn, with what each rests on. They do not have the same standing, and the difference is stated here rather than left to be inferred.


| Constant | Value | What it rests on |
|---|---|---|
| Layer sand content | 85% | External. The sand content at which the USDA sand class begins (Soil Science Division Staff, 2017). The full class definition adds a condition on silt and clay, so this criterion also admits some loamy sands; applying the strict class leaves the layer-scale result unchanged (Section 3.1) |
| Fraction of layers meeting it | 0.70 | A convention with no external basis, and swept for that reason. Section 3.8 crosses six sand thresholds with three fractions and adds the unfiltered population, 19 definitions in all |
| Minimum measured layers | 2 | Structural. The target integrates over a layered column, and one layer carries no vertical structure. Costs 11 of 1,003 profiles; the thickness rule then reduces the 992 to 989 |
| Grid cell of Figure 1b | 0.50 degrees | Display only. Across cells of 0.25, 0.50 and 1.00 degrees and floors of 3, 5 and 10 profiles, the peninsula-minus-panhandle difference in the share of profiles with a described Bh is 0.19 to 0.24 and positive on all 9 grids |
| Profiles required per cell | 5 | Display only. Swept with the cell size, as in the row above |



**Table 9.** Predicted against measured water content over the layers containing at least 85% sand, after the parameter screen, in the metrics of Nasta et al. (2021). A positive MRE or IMD means the product is systematically too dry, which is their sign convention. IMD integrates over ln(*h*) for each layer and is reported as the median over layers, over the full measured span and over the wet end from 3.5 to 100 cm. Here *r*^2^ is the squared Pearson correlation over the pooled layer-by-head cells, not 1 − SSE/SST. For POLARIS and gSSURGO, MRE and IMD differ in sign: MRE averages relative errors, which are largest at the dry heads, where water contents are small and both products are too wet, while IMD keeps the larger dry bias of the steep interval.


| Product | Layers | RMSE | *r*^2^ | MRE % | IMD, full span | IMD, wet end |
|---|---|---|---|---|---|---|
| POLARIS | 4,072 | 0.0869 | 0.57 | −25.5 | +0.0157 | +0.0308 |
| ROSETTA 3 | 4,062 | 0.0857 | 0.72 | +15.9 | +0.0420 | +0.0476 |
| SOLUS100 + ROSETTA 3 | 3,935 | 0.1022 | 0.62 | +22.8 | +0.0498 | +0.0569 |
| Schaap et al. | 3,120 | 0.1174 | 0.49 | −88.3 | −0.0571 | −0.0444 |
| gSSURGO | 2,035 | 0.0874 | 0.57 | −27.3 | +0.0165 | +0.0345 |
| CoGTF | 3,943 | 0.0695 | 0.75 | −31.6 | −0.0179 | −0.0177 |



**Table 13.** The release depth *D*~1~ in cm, on the clamped saturation reference, over each product's own screened profiles, in the format of Dhungel et al. (2025). MAE is the mean absolute error, the mean absolute difference from the reference, and the SD ratio is the standard deviation of the prediction against that of the reference on those same profiles. In (c) the parametric error is the profile mean of 1 − *P*/*O* over the heads from 3.5 to 100 cm, positive when the product is too dry as in Table 9, and the functional error is the relative *D*~1~ error, (predicted − reference)/reference, positive when the predicted *D*~1~ is too deep; a product that is too dry releases water sooner, so the correlation is negative. Section 3.3 reports the same coupling with both errors as prediction minus measurement, where it is positive.


**(a) Descriptive comparison.**

| Series | n | Mean | SD | Min | Max | Median | MAE | RMSE | Pearson *r* | SD ratio |
|---|---|---|---|---|---|---|---|---|---|---|
| reference | 578 | 31.7 | 9.38 | 12.1 | 67.1 | 31.7 | - | - | - | 1.000 |
| POLARIS | 573 | 18.4 | 1.80 | 15.7 | 35.6 | 17.9 | 13.85 | 16.40 | +0.022 | 0.192 |
| ROSETTA 3 | 554 | 29.7 | 0.90 | 28.6 | 37.0 | 29.4 | 7.73 | 9.61 | +0.041 | 0.096 |
| SOLUS100 + ROSETTA 3 | 459 | 28.5 | 1.29 | 27.1 | 40.0 | 28.2 | 8.01 | 10.04 | −0.010 | 0.136 |
| Schaap et al. | 228 | 36.5 | 4.78 | 29.3 | 55.1 | 35.3 | 8.68 | 10.96 | +0.009 | 0.570 |
| gSSURGO | 289 | 25.6 | 9.69 | 14.8 | 106.9 | 24.8 | 11.58 | 15.60 | −0.103 | 0.998 |
| CoGTF | 553 | 32.9 | 7.04 | 16.1 | 74.9 | 32.6 | 4.87 | 6.54 | +0.715 | 0.760 |

**(b) Share of each sample in fixed depth classes, percent.**

| Series | under 20 | 20 to 30 | 30 to 40 | 40 to 50 | 50 or more |
|---|---|---|---|---|---|
| reference | 11.4 | 33.2 | 37.5 | 14.7 | 3.1 |
| POLARIS | 90.9 | 8.6 | 0.5 | 0.0 | 0.0 |
| ROSETTA 3 | 0.0 | 76.4 | 23.6 | 0.0 | 0.0 |
| SOLUS100 + ROSETTA 3 | 0.0 | 91.7 | 8.3 | 0.0 | 0.0 |
| Schaap et al. | 0.0 | 0.4 | 79.8 | 18.0 | 1.8 |
| gSSURGO | 9.7 | 86.9 | 1.4 | 0.3 | 1.7 |
| CoGTF | 2.7 | 29.7 | 53.5 | 12.8 | 1.3 |

**(c) Does the parametric error predict the functional error?**

| Product | n | Pearson *r* | Spearman ρ |
|---|---|---|---|
| POLARIS | 573 | −0.495 | −0.498 |
| ROSETTA 3 | 554 | −0.552 | −0.506 |
| SOLUS100 + ROSETTA 3 | 459 | −0.500 | −0.481 |
| Schaap et al. | 228 | −0.454 | −0.434 |
| gSSURGO | 289 | −0.534 | −0.567 |
| CoGTF | 553 | −0.313 | −0.219 |


**Table 14.** The spatial half of the functional evaluation: the fitted semi-variograms and the distribution checks behind Figure 6. Whether to transform the target was tested rather than assumed. Ranges are √3 *a*, the lag at which a component reaches 90% of its partial sill; a range of 400 km is the upper bound imposed on the fit, not an estimate. Each product's variogram is fitted on its own profiles, and Sill/reference divides its sill by the sill of the reference fitted on the same profiles; the last column divides it by the reference sill over all 578 profiles. CoGTF was trained on these records and its values are in sample.


**(a) Is a transformation needed?**

| Series | n | Skewness | Excess kurtosis | Skewness, log | Excess kurtosis, log |
|---|---|---|---|---|---|
| reference | 578 | +0.28 | −0.02 | −0.52 | −0.06 |
| POLARIS | 573 | +4.23 | +28.94 | +2.92 | +15.13 |
| ROSETTA 3 | 554 | +2.42 | +10.07 | +2.18 | +7.81 |
| SOLUS100 + ROSETTA 3 | 459 | +3.17 | +17.58 | +2.65 | +12.18 |
| Schaap et al. | 228 | +1.24 | +1.72 | +0.88 | +0.52 |
| gSSURGO | 289 | +6.27 | +43.56 | +3.26 | +19.52 |
| CoGTF | 553 | +0.79 | +3.30 | −0.24 | +0.73 |


**(b) Fitted variograms.**

| Series | Model | Nugget | Sill | Nugget/sill | Range 1, km | Range 2, km | *R*^2^ | Sill/reference, same profiles | Sill/reference, all 578 |
|---|---|---|---|---|---|---|---|---|---|
| reference | nested | 35.65 | 94.44 | 0.38 | 17 | 363 | 0.95 | 1.000 | 1.000 |
| POLARIS | single | 1.17 | 1.56 | 0.75 | 400 (bound) | - | 0.87 | 0.016 | 0.016 |
| ROSETTA 3 | single | 0.20 | 0.50 | 0.39 | 19 | - | 0.60 | 0.005 | 0.005 |
| SOLUS100 + ROSETTA 3 | nested | 0.15 | 0.91 | 0.16 | 9 | 313 | 0.91 | 0.009 | 0.010 |
| Schaap et al. | single | 7.14 | 19.66 | 0.36 | 119 | - | 0.80 | 0.254 | 0.208 |
| gSSURGO | single | 3.72 | 11.41 | 0.33 | 91 | - | 0.86 | 0.126 | 0.121 |
| CoGTF | nested | 3.51 | 51.82 | 0.07 | 16 | 366 | 0.99 | 0.567 | 0.549 |



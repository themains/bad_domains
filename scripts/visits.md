# How we count visits

We count a visit each time a page with a recorded domain appears in the June 2022 RealityMine web file. A person who loads three pages on the same malicious domain has three visits and one distinct malicious domain. A device session summarizing those three pages adds no visits.

The [original analysis](https://github.com/themains/bad_domains/tree/v1.0.0) combined page records and device sessions. Both sources cover the same browsing. For example, every one of the 143,140 mobile sessions starts in the same second as a page record for the same person, domain and device type.

## Exposure

The web file alone contains exactly the same 186,400 person–domain pairs as the archived data. We retain the number of distinct domains flagged by at least two vendors for each of the 1,134 respondents. In all, 582 visited at least one. The median is one and the 95th percentile is eight.

The separate rate gives each respondent equal weight. We divide each person's number of distinct malicious domains by that person's visits, multiply by 100 and average the results. The two archived counts differ by 60,547 records with no domain.

| Records counted for the 1,134 respondents | Total | Mean distinct malicious domains per 100 visits |
|---|---:|---:|
| Pages and sessions, including blank domains | 6,297,381 | 0.09351 |
| Pages and sessions, recorded domains | 6,236,834 | 0.09677 |
| Pages, including blank domains | 4,459,369 | 0.12653 |
| Pages, recorded domains | 4,398,822 | 0.13278 |

The archived rate used the first row and the regression controls used the second. We use the last row for both so that each visit can be linked to a domain. The third row shows how much including blank records matters.

## Demographic differences

The tables use the same respondents, demographic categories and reference groups as the original analysis. Each pair of columns adds total visits and its square in the second column. We scale visits to the interval from zero to one before squaring. Columns 9 and 10 include all four demographic characteristics.

| Difference in mean number of distinct malicious domains, column 10 | Pages and sessions | Pages |
|---|---:|---:|
| Women minus men | −0.624 (0.260) | −0.642 (0.264) |
| African American minus White | 1.556 (0.703) | 1.592 (0.721) |
| College minus high school or below | −0.968 (0.339) | −0.926 (0.338) |
| Postgraduate minus high school or below | −1.039 (0.364) | −1.053 (0.366) |
| Oldest minus youngest age group | −1.598 (0.895) | −1.519 (0.896) |

The age difference is imprecise. In column 8, which adjusts for visits alone, the estimate changes from −1.91 to −1.82 domains (two-sided p = .048 and .059). In column 10 the corresponding p-values are .074 and .091.

At the median the adjusted African American–White difference changes from 0.33 to 0.43 domains. The latter estimate has a bootstrap standard error of 0.22. The usual two-sided test gives p = .046, while the middle 95% of the bootstrap estimates span −0.02 to 0.73. Many respondents have the same count, and the median regression can have multiple solutions. The evidence for a difference at the median depends on how we measure uncertainty.

- [Mean number of distinct malicious domains](../tabs/demo_differences_ols.tex)
- [Probability of visiting at least one](../tabs/demo_differences_prob_mal_extensive_margin_lpm.tex)
- [Median number of distinct malicious domains](../tabs/demo_differences_median_reg.tex)
- [Median number of distinct malicious domains per 100 visits](../tabs/demo_differences_perc_malsites_median_reg.tex)

Standard errors are in parentheses. The mean and probability models use heteroskedasticity-robust standard errors (HC1). Median regressions use 10,000 bootstrap samples of respondents, with the same draws for each specification. Superscripts a, b and c indicate two-sided p-values below .01, .05 and .10, respectively. For the median models these tests use the coefficient divided by its bootstrap standard error.

## Reproduce the tables

Use the [June 2022 RealityMine web CSV](https://doi.org/10.7910/DVN/VIV4TS) (file 6797139) or a Parquet copy of the same file. Keep it outside the repository. The analysis reads only the respondent ID and domain. Install the R packages `data.table`, `R.utils`, `fixest`, `quantreg` and `knitr`. Parquet input also requires `arrow`. Run from the repository root.

```sh
Rscript --vanilla tests/visits.R /path/to/realityMine_web_2022-06-01_2022-06-30.csv
Rscript --vanilla scripts/08_demo_differences.R /path/to/realityMine_web_2022-06-01_2022-06-30.csv
```

The [visit checks](visits.R) require the same respondent and domain pairs before reusing the archived exposure counts. The script also prints the fully adjusted median estimates including pages with blank domains. The archived respondent file alone cannot supply page counts. Recomputing visits and minutes specifically on malicious domains requires the [July 2023 domain classifications](https://doi.org/10.7910/DVN/GMNP04). Those two measures remain as originally reported.

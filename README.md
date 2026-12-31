
<!-- Written by scripts/07_readme.R from README.Rmd; do not edit README.md. -->

### [Bad Domains: Exposure to Malicious Content Online](https://doi.org/10.1080/1369118X.2026.2665253)

Traditional concerns about the digital divide have been exacerbated by concerns about safety. In this paper, we use passively observed browsing data from YouGov and domain classifications from [VirusTotal](https://www.virustotal.com/) to study how exposure to malicious websites varies by gender, race, education, and age. Of the 1,200 Americans in the June 2022 sample, 1,134 had browsing records.

We classify a domain as malicious if at least two security vendors flag it as malicious. Our primary measure of exposure is the number of distinct malicious domains each person visited during the month.[^exposure]

In all, **51% of respondents (582 of 1,134)** visited at least one malicious domain. Exposure was highly skewed. The median user visited one such domain. The number rose to two at the 75th percentile, eight at the 95th, and 16 at the 99th.

#### Exposure to malicious and suspicious websites


|Measure per person         | Mean| Median| p75|  p95|   p99|
|:--------------------------|----:|------:|---:|----:|-----:|
|Unique malicious sites     |  1.9|      1| 2.0|  8.0|  16.0|
|Visits to malicious sites  | 13.0|      1| 5.0| 48.3| 164.4|
|Minutes on malicious sites |  6.9|      0| 1.3| 20.9| 112.0|
|Unique suspicious sites    |  2.9|      2| 4.0| 10.0|  17.7|

A visit is one page with a recorded domain in the RealityMine web export. The separate desktop and mobile exports summarize sessions whose pages are already in the web export. The journal article combines all three, so its visit and time figures are higher (a mean of 21 visits and 14 minutes on malicious sites). The number of distinct sites is the same either way.

#### Number of unique malicious websites visited, by demographic group

On average, men visited more malicious websites than women, African Americans more than other racial and ethnic groups, and people with less education more than those with a college or postgraduate degree. The mean was highest for respondents under 25 and lowest for those aged 35–49. The [regressions](tabs/group_differences.tex) adjust for total visits.


|Group         |Level                         | Respondents| Mean| Median| p75|  p95|
|:-------------|:-----------------------------|-----------:|----:|------:|---:|----:|
|**Gender**    |Male                          |         539|  2.3|      1|   3| 10.0|
|              |Female                        |         595|  1.6|      0|   2|  6.3|
|**Race**      |White                         |         720|  1.8|      0|   2|  7.0|
|              |African American              |         144|  3.2|      1|   3| 12.8|
|              |Hispanic                      |         168|  1.9|      0|   2| 10.3|
|              |Asian                         |          46|  1.5|      0|   2|  6.8|
|              |Other                         |          56|  1.5|      1|   2|  5.0|
|**Education** |High school or below          |         411|  2.3|      1|   2|  9.0|
|              |Some college or 2-year degree |         326|  2.1|      0|   2|  9.8|
|              |College                       |         255|  1.5|      1|   2|  6.0|
|              |Postgraduate                  |         142|  1.4|      0|   1|  7.0|
|**Age**       |Under 25                      |         106|  2.7|      1|   3|  9.5|
|              |25–34                         |         200|  1.9|      1|   2|  9.0|
|              |35–49                         |         291|  1.5|      0|   2|  7.0|
|              |50–64                         |         280|  2.3|      1|   2| 10.0|
|              |65+                           |         257|  1.7|      1|   2|  7.0|

#### Malicious websites visited, by birth year

![Malicious websites visited by the typical respondent, by birth year](figs/exposure_by_birth_year.png)

[^exposure]: A single visit may be enough for a malicious site to cause harm, so we count each domain once per person. The robustness checks include distinct malicious domains per 100 visits. Repeat visits count toward total visits without adding another distinct domain.

#### Robustness

The [robustness checks](docs/robustness.md) repeat the comparisons with other measures and estimators, including those not in the paper.

#### Data

* [YouGov browsing data on Harvard Dataverse](https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi:10.7910/DVN/VIV4TS)
* [VirusTotal responses on Harvard Dataverse](https://doi.org/10.7910/DVN/GMNP04), queried with the notebooks in [this commit](https://github.com/themains/bad_domains/tree/9ae3e944e127/scripts)
* [`data/domains.parquet`](data/domains.parquet): vendor flags and categories read from those responses
* [`data/cps_2022.csv.gz`](data/cps_2022.csv.gz): Current Population Survey extract from [IPUMS](https://cps.ipums.org/)
* [`data/gsb_results_domains.csv`](data/gsb_results_domains.csv) and [`data/gsb_results_subdomains.csv`](data/gsb_results_subdomains.csv): Google Safe Browsing results

#### Reproduce

1. Build the browsing tables with [yougovbrowsing](https://github.com/themains/yougovbrowsing), cloned beside this repository. To keep them elsewhere, set `YOUGOV_BROWSING_DATA` to their folder.
2. Put `payloads_json.tar.gz` from Dataverse in `data/`.
3. Run `make restore`, then `make paper`.

`Rscript scripts/99_run_all.R` runs the numbered scripts in `scripts/`; adding stage numbers, such as `3 4`, runs only those. Functions are in `R/`. The manuscript is [`ms/main.tex`](ms/main.tex), and `make manuscript` compiles it from the saved tables and figures.

#### Authors

Lucas Shen and Gaurav Sood

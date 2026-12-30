
<!-- Written by scripts/06_robustness.R from docs/robustness.Rmd; do not edit. -->

# Robustness checks

These checks repeat the comparisons in the paper with other measures and estimators.

| Finding in the paper | Other mean-based measures that agree in direction |
|:--|:--|
| Women visit fewer malicious sites than men | 6 of 7 (4 with a 95% interval that excludes zero) |
| African Americans visit more than White respondents | 7 of 7 (5 with a 95% interval that excludes zero) |
| People with a postgraduate degree visit fewer than those with high school or less | 7 of 7 (6 with a 95% interval that excludes zero) |
| People 65 and over visit fewer than those under 25, given total visits | 7 of 7 (3 with a 95% interval that excludes zero) |

Differences at the median are smaller, because half the panel visited one malicious site or none. The averages mostly reflect people with more exposure.

## Group differences with other measures

Each row is one regression with HC1 standard errors. Cells show the difference from the reference group (men, White, high school or less, under 25), adjusted for the other groups, total visits and total visits squared, with a 95% interval.


|Outcome                                            |  Mean|Women                |African American    |Postgraduate           |65 and over            |
|:--------------------------------------------------|-----:|:--------------------|:-------------------|:----------------------|:----------------------|
|**Malicious sites (main estimate)**                |  1.93|-0.66 [-1.18, -0.15] |1.60 [0.18, 3.03]   |-1.10 [-1.84, -0.36]   |-1.28 [-2.85, 0.30]    |
|Malicious sites, winsorized at the 99th percentile |  1.75|-0.68 [-1.02, -0.34] |0.91 [0.28, 1.53]   |-0.78 [-1.28, -0.29]   |-0.64 [-1.32, 0.03]    |
|Any malicious site (0 or 1)                        |  0.51|-0.07 [-0.13, -0.02] |0.13 [0.05, 0.22]   |-0.15 [-0.24, -0.06]   |-0.03 [-0.14, 0.08]    |
|Sites flagged by at least one vendor               |  7.77|-1.53 [-2.92, -0.14] |4.18 [0.14, 8.23]   |-2.80 [-4.81, -0.79]   |-1.34 [-6.08, 3.41]    |
|Suspicious sites                                   |  2.92|-0.33 [-0.77, 0.10]  |0.79 [-0.27, 1.84]  |-0.69 [-1.36, -0.01]   |-0.64 [-1.84, 0.55]    |
|Visits to malicious sites                          | 13.05|-2.17 [-11.11, 6.77] |13.62 [0.01, 27.24] |-14.74 [-29.26, -0.22] |-13.32 [-26.38, -0.26] |
|Minutes on malicious sites                         |  6.91|3.45 [-3.83, 10.73]  |2.03 [-6.11, 10.16] |-11.21 [-22.67, 0.25]  |-8.06 [-15.93, -0.20]  |
|Malicious sites per 100 sites visited              |  1.14|-0.47 [-0.73, -0.20] |0.84 [0.28, 1.40]   |-0.80 [-1.17, -0.43]   |-0.82 [-1.43, -0.21]   |

## Group differences at the median

Cells show the adjusted difference in medians, with bootstrap standard errors (10,000 replicates). All ten specifications are in [`robustness_median.tex`](../tabs/robustness_median.tex) and [`robustness_median_per_100_visits.tex`](../tabs/robustness_median_per_100_visits.tex).


|Median of                      |Women          |African American |Postgraduate   |65 and over    |
|:------------------------------|:--------------|:----------------|:--------------|:--------------|
|Malicious sites                |-0.095 (0.082) |0.448 (0.216)    |-0.135 (0.158) |-0.133 (0.191) |
|Malicious sites per 100 visits |-0.001 (0.003) |0.018 (0.013)    |-0.002 (0.005) |-0.001 (0.010) |

## Birth year

The paper's curve down-weights people far from it and describes the typical person. The share visiting any malicious site, which no single person can move much, has the same shape. The averages depend on the most exposed people and are highest for the youngest, with wide intervals. The bottom row uses the paper's smoother with other measures.

![Exposure by birth year, with other measures](../figs/robustness_birth_year.png)

## Whole distributions by group

Each line shows the share of people, or of visits, at or below a value. The last column counts visits to malicious sites.

![Distributions of exposure by group](../figs/robustness_distributions.png)

## What counts as malicious

The paper requires two vendors to flag a domain. Most flagged domains have a single flag:


|Vendors flagging the domain | Domains|
|:---------------------------|-------:|
|1                           |    2995|
|2                           |     492|
|3 to 5                      |     379|
|6 to 10                     |     207|
|11 or more                  |      50|

Google Safe Browsing, queried later, lists only 26 of the visited domains. At least one VirusTotal vendor flagged 11 of them.

Twenty malicious domains drawn at random, with the vendors' categories:


|Domain                    | Flags|Forcepoint                               |alphaMountain              |Sophos         |Bitdefender |
|:-------------------------|-----:|:----------------------------------------|:--------------------------|:--------------|:-----------|
|`cuesingle.com`           |     2|Search Engines                           |Search Engines             |Search Engines |            |
|`scriptvealpatronage.com` |     2|Search Engines                           |                           |Search Engines |            |
|`owewary.com`             |     2|Search Engines                           |                           |Search Engines |            |
|`rdiasimoveis.com`        |     2|Entertainment                            |                           |               |            |
|`optyruntchan.com`        |    11|Malicious                                |Malicious                  |Malware        |            |
|`invisihome.com`          |     8|Business & Economy. Compromised Websites |Malicious                  |               |Parked      |
|`bigosext8s.com`          |     3|                                         |                           |               |            |
|`cyih0e43aty7.com`        |     3|Search Engines                           |Malicious                  |               |            |
|`verifysuper.com`         |     3|                                         |Unrated                    |Streaming      |Parked      |
|`tlprxzujk.com`           |     2|                                         |Malicious                  |               |            |
|`besthotgifs.com`         |     2|Sex                                      |IT, Pornography            |               |Porn        |
|`insecam.org`             |     2|Surveillance                             |IT, Video/Multimedia       |IT             |Videos      |
|`kalmtrees.com`           |     2|IT                                       |Spam                       |               |Parked      |
|`rndskittytor.com`        |     2|IT                                       |                           |CDN            |Parked      |
|`httpsspotify.com`        |     4|                                         |Business/Economy, Phishing |               |            |
|`gisttorn.com`            |     7|                                         |Malicious                  |               |            |
|`nsupdate.info`           |     3|Suspicious                               |                           |IT             |Business    |
|`secureservercdn.net`     |     2|IT                                       |CDN                        |CDN            |            |
|`hmyquickconverter.com`   |     4|IT                                       |PUA                        |IT             |Misc        |
|`tooblycars.com`          |    10|Malicious                                |Malicious                  |Malware        |            |

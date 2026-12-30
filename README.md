### [Bad Domains: Exposure to Malicious Content Online](https://doi.org/10.1080/1369118X.2026.2665253)

Traditional concerns about the digital divide have been exacerbated by concerns about safety. In this paper, we use passively observed browsing data from YouGov and domain classifications from [VirusTotal](https://www.virustotal.com/) to study how exposure to malicious websites varies by gender, race, education, and age. Of the 1,200 Americans in the June 2022 sample, 1,134 had browsing records.

We classify a domain as malicious if at least two security vendors flag it as malicious. Our primary measure of exposure is the number of distinct malicious domains each person visited during the month.[^exposure]

In all, **51% of respondents (582 of 1,134)** visited at least one malicious domain. Exposure was highly skewed. The median user visited one such domain. The number rose to two at the 75th percentile, eight at the 95th, and 16 at the 99th.

#### Exposure to malicious and suspicious websites

| Measure per person | Mean | Median | 75th percentile | 95th percentile | 99th percentile |
|:---|---:|---:|---:|---:|---:|
| Unique malicious sites | 2 | 1 | 2 | 8 | 16 |
| Visits to malicious sites | 21 | 2 | 9 | 73 | 265 |
| Minutes spent on malicious sites | 14 | 0 | 2 | 37 | 206 |
| Unique suspicious sites | 3 | 2 | 4 | 10 | 18 |

Values are rounded to whole numbers, as in the paper. The reported visits and minutes combine page records and device sessions that cover some of the same browsing. Counting pages alone leaves the number of distinct sites unchanged. Recomputing visits and minutes on malicious sites requires the original domain classifications.

#### Number of unique malicious websites visited, by demographic group

On average, men visited more malicious websites than women, African Americans more than other racial and ethnic groups, and people with less education more than those with a college or postgraduate degree. The mean was highest for respondents under 25 and lowest for those aged 35–49. The [page-based regressions](https://github.com/themains/bad_domains/blob/5712b8346b4e621969498e4782b7753ce2e81818/scripts/visits.md) count each page with a recorded domain as one visit, including repeat visits.

| Group | Respondents | Mean | Median | 75th percentile | 95th percentile |
|:---|---:|---:|---:|---:|---:|
| **Gender** | | | | | |
| Female | 595 | 1.6 | 0 | 2 | 6.3 |
| Male | 539 | 2.3 | 1 | 3 | 10.0 |
| **Race** | | | | | |
| White | 720 | 1.8 | 0 | 2 | 7.0 |
| Hispanic | 168 | 1.9 | 0 | 2 | 10.3 |
| African American | 144 | 3.2 | 1 | 3 | 12.8 |
| Other | 56 | 1.5 | 1 | 2 | 5.0 |
| Asian | 46 | 1.5 | 0 | 2 | 6.8 |
| **Education level** | | | | | |
| High school or below | 411 | 2.3 | 1 | 2 | 9.0 |
| Some college | 326 | 2.1 | 0 | 2 | 9.8 |
| College | 255 | 1.5 | 1 | 2 | 6.0 |
| Postgraduate | 142 | 1.4 | 0 | 1 | 7.0 |
| **Age** | | | | | |
| Under 25 | 93 | 2.9 | 1 | 3 | 10.8 |
| 25–34 | 200 | 1.9 | 0.5 | 2 | 9.0 |
| 35–49 | 285 | 1.4 | 0 | 2 | 7.0 |
| 50–64 | 288 | 2.4 | 1 | 2 | 10.0 |
| 65+ | 268 | 1.7 | 1 | 2 | 7.0 |

[^exposure]: A single visit may be enough for a malicious site to cause harm, so we count each domain once per person. A separate analysis measures distinct malicious domains per 100 website visits. Repeat visits count toward total visits without adding another distinct domain.

#### Data

* [Data](data/)
* [YouGov browsing data on Harvard Dataverse](https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi:10.7910/DVN/VIV4TS)
* [VirusTotal domain classifications on Harvard Dataverse](https://doi.org/10.7910/DVN/GMNP04)

#### Scripts

* [Prepare YouGov domains for VirusTotal](scripts/01_rank-chunk.ipynb)
* [Query VirusTotal](scripts/02_query_virustotal.ipynb)
  * [Query VirusTotal via proxy](scripts/02a_query_virustotal_proxy.nbconvert.ipynb)
* [Aggregate and parse VirusTotal results](scripts/03_agg_parse_virustotal.ipynb)
* [Construct respondent-level measures](scripts/06_ind_data.ipynb)
* [Summarize exposure overall and by demographic group](scripts/07_exposure_unique_malicious.ipynb)
* [Estimate demographic differences](scripts/08_demo_differences.R)

#### Authors

Lucas Shen and Gaurav Sood

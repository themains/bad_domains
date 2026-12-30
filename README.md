### [Bad Domains: Exposure to Malicious Content Online](https://doi.org/10.1080/1369118X.2026.2665253)

Traditional concerns about the digital divide have been exacerbated by concerns about safety. In this paper, we use passively observed browsing data from YouGov and domain classifications from [VirusTotal](https://www.virustotal.com/) to study how exposure to malicious websites varies by gender, race, education, and age. Of the 1,200 Americans in the June 2022 sample, 1,134 had browsing records.

We classify a domain as malicious if at least two security vendors flag it as malicious. Our primary measure of exposure is the number of distinct malicious domains each person visited during the month.[^exposure]

In all, **51% of respondents (582 of 1,134)** visited at least one malicious domain. Exposure was highly skewed. The median user visited one such domain. The number rose to two at the 75th percentile, eight at the 95th, and 16 at the 99th.

#### Exposure to malicious and suspicious websites

| Measure per person | Mean | Median | 75th percentile | 95th percentile | 99th percentile |
|:---|---:|---:|---:|---:|---:|
| Unique malicious sites | 1.9 | 1 | 2 | 8 | 16 |
| Visits to malicious sites | 13.0 | 1 | 5 | 48.3 | 164.4 |
| Minutes on malicious sites | 6.9 | 0 | 1.3 | 20.9 | 112.0 |
| Unique suspicious sites | 2.9 | 2 | 4 | 10 | 17.7 |

A visit is one page with a recorded domain in the RealityMine web export. The separate desktop and mobile exports summarize sessions whose pages are already in the web export. The journal article combines all three, so its visit and time figures are higher (a mean of 21 visits and 14 minutes on malicious sites). The number of distinct sites is the same either way.

#### Number of unique malicious websites visited, by demographic group

On average, men visited more malicious websites than women, African Americans more than other racial and ethnic groups, and people with less education more than those with a college or postgraduate degree. The mean was highest for respondents under 25 and lowest for those aged 35–49. The [regressions](tabs/demo_differences_ols.tex) adjust for total visits.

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
| Under 25 | 106 | 2.7 | 1 | 3 | 9.5 |
| 25–34 | 200 | 1.9 | 1 | 2 | 9.0 |
| 35–49 | 291 | 1.5 | 0 | 2 | 7.0 |
| 50–64 | 280 | 2.3 | 1 | 2 | 10.0 |
| 65+ | 257 | 1.7 | 1 | 2 | 7.0 |

#### Malicious websites visited, by birth year

![Malicious websites visited by the typical respondent, by birth year](figs/lowess-unique-mal-birthyr-annotated.png)

[^exposure]: A single visit may be enough for a malicious site to cause harm, so we count each domain once per person. A separate analysis measures distinct malicious domains per 100 website visits. Repeat visits count toward total visits without adding another distinct domain.

#### Data

* [Data](data/)
* [YouGov browsing data on Harvard Dataverse](https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi:10.7910/DVN/VIV4TS)
* [VirusTotal domain classifications on Harvard Dataverse](https://doi.org/10.7910/DVN/GMNP04)

#### Scripts

Place the RealityMine web export and `payloads_json.tar.gz` in `data/`, then run the scripts in order from `scripts/`.

* [Count page visits](scripts/00_build_page_visits.py)
* [List domains for VirusTotal](scripts/01_rank-chunk.ipynb)
* [Query VirusTotal](scripts/02_query_virustotal.ipynb)
  * [Query VirusTotal via proxy](scripts/02a_query_virustotal_proxy.nbconvert.ipynb)
* [Parse VirusTotal responses](scripts/03_agg_parse_virustotal.ipynb)
* [Construct respondent-level measures](scripts/06_ind_data.ipynb)
* [Summarize exposure overall and by demographic group](scripts/07_exposure_unique_malicious.ipynb)
* [Estimate demographic differences](scripts/08_demo_differences.R) (run from the repository root)
* [Time on malicious sites](scripts/11_dwelling_time_malicious_visits.ipynb), [by number of flags](scripts/12_maliciousness_duration.ipynb)
* [Repeat visits and concentration](scripts/13_singleton_concentration.ipynb)
* [Time of day](scripts/14_tod.ipynb)

#### Manuscript

* [Source](ms/main.tex). `make ms` compiles it from the files in `tabs/` and `figs/`.

#### Authors

Lucas Shen and Gaurav Sood

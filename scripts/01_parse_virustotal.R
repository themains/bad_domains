# 01_parse_virustotal.R
# Read vendor verdicts and site categories from the VirusTotal responses in
# https://doi.org/10.7910/DVN/GMNP04.
# Output: data/domains.parquet, one row per domain with a report

domains <- read_payloads(payloads_file)
arrow::write_parquet(domains, domains_file)
cli::cli_inform("{nrow(domains)} domains have a VirusTotal report")

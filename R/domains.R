category_vendors <- c(
  forcepoint = "Forcepoint ThreatSeeker",
  alphamountain = "alphaMountain.ai",
  sophos = "Sophos",
  bitdefender = "BitDefender"
)

#' Verdict counts and site categories from one VirusTotal response
#'
#' Returns `NULL` when the response holds no report.
parse_payload <- function(json) {
  attributes <- tryCatch(
    jsonlite::fromJSON(json)$data$attributes,
    error = \(e) NULL
  )
  verdicts <- attributes$last_analysis_stats
  if (is.null(verdicts) || is.null(attributes$categories)) {
    return(NULL)
  }
  categories <- purrr::map(category_vendors, \(vendor) {
    # alphaMountain appends its own name to some categories.
    stringr::str_remove_all(attributes$categories[[vendor]] %||% NA_character_, " \\(alphaMountain.ai\\)")
  })
  tibble::tibble(
    malicious = verdicts$malicious,
    suspicious = verdicts$suspicious,
    !!!categories
  )
}

read_payloads <- function(archive) {
  folder <- tempfile("payloads_")
  on.exit(unlink(folder, recursive = TRUE))
  utils::untar(archive, exdir = folder)
  # macOS adds ._ files to archives.
  files <- list.files(folder, "^[^.].*\\.json$", recursive = TRUE, full.names = TRUE)
  files |>
    purrr::set_names(\(path) stringr::str_remove(basename(path), "\\.json$")) |>
    purrr::map(\(path) parse_payload(readr::read_file(path))) |>
    purrr::list_rbind(names_to = "private_domain") |>
    dplyr::arrange(private_domain)
}

# A domain is malicious when at least two vendors say so and suspicious when at
# least one does. A clean domain has no flag of either kind. Domains without a
# report are none of the three.
flag_domains <- function(data) {
  dplyr::mutate(data,
    is_malicious = dplyr::coalesce(malicious >= 2, FALSE),
    is_suspicious = dplyr::coalesce(suspicious >= 1, FALSE),
    is_clean = dplyr::coalesce(malicious == 0 & suspicious == 0, FALSE)
  )
}

# Applied in order, after title-casing.
category_abbreviations <- c(
  "Potentially Unwanted (Software|Programs)" = "PUA", "\\. PUA" = ", PUA", "PUA\\. *" = "PUA, ",
  "Information Technology" = "IT", "Search Engines (And |/)?Portals" = "Search Engines",
  "Search Engines/Portals" = "Search Engines", "Malicious Web Sites" = "Malicious",
  "Adult Content" = "Adult", "Advertisements" = "Ads", "Phishing And Other Frauds" = "Phishing",
  "News And Media" = "News", "Web Infrastructure|Content Delivery|Content Servers" = "CDN",
  "Spyware And Malware" = "Malware", "Photo Galleries" = "Photos", "Sexually Explicit" = "Explicit",
  "Video Hosting" = "Streaming", "Onlinedating" = "Online Dating", "Media Sharing" = "Media",
  "Computersandsoftware" = "Computers And Software",
  "Entertainment, (Media, )?Scam/Illegal/Unethical, Video/Multimedia" =
    "Entertainment, Scam/Illegal, Streaming",
  "Suspicious Content" = "Suspicious", "Financial Data And Services" = "Financial",
  "Parked (Site|Domains)" = "Parked", "Phishing And Fraud" = "Phishing/Fraud",
  "Personal Network Storage" = "NAS/Storage", "Dynamic Dns And Isp Sites" = "DNS/ISP",
  "Illegal Content" = "Illegal", "Proxy And Filter Avoidance" = "Proxy/VPN",
  "\\bAnd\\b" = "&", "Urls" = "URL", "Iot" = "IoT"
)

shorten_category <- function(category) {
  stringr::str_replace_all(stringr::str_to_title(category), category_abbreviations)
}

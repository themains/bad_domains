"""00_build_page_visits.py

Count one visit per page with a recorded domain in the RealityMine web export.

The separate desktop and mobile exports are left out. Each of their rows
summarizes a session whose pages are already in the web export, so adding them
counts the same browsing twice.

Usage: python 00_build_page_visits.py path/to/realityMine_web_2022-06-01_2022-06-30.csv

Outputs:
    ../data/page_visits.csv.gz    one row per page (not tracked)
    ../data/yg_ind_domain.csv.gz  seconds and visits per person and domain
"""

import argparse
from pathlib import Path

import pandas as pd

DATA = Path(__file__).resolve().parent.parent / "data"

COLUMNS = {
    "caseid": "caseid",
    "private_domain": "private_domain",
    "category": "category",
    "session_start_time": "visit_time_local",
    "page_duration": "visit_duration",
}


def read_pages(path: Path) -> pd.DataFrame:
    """Read one row per page from the web export (CSV or Parquet)."""
    if path.suffix == ".parquet":
        pages = pd.read_parquet(path, columns=list(COLUMNS))
    else:
        pages = pd.read_csv(path, usecols=list(COLUMNS))
    return pages[list(COLUMNS)].rename(columns=COLUMNS)


def keep_named_pages(pages: pd.DataFrame) -> pd.DataFrame:
    """Drop pages without a domain, which cannot be classified."""
    named = pages["private_domain"].fillna("").ne("")
    return pages[named].reset_index(drop=True)


def count_visits(pages: pd.DataFrame) -> pd.DataFrame:
    """Sum seconds and count pages for each person and domain."""
    return pages.groupby(["caseid", "private_domain"], as_index=False).agg(
        duration=("visit_duration", "sum"),
        visits=("visit_duration", "size"),
    )


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[2])
    parser.add_argument("web_export", type=Path)
    pages = read_pages(parser.parse_args().web_export)

    named = keep_named_pages(pages)
    visits = count_visits(named)
    print(
        f"{len(pages):,} pages, {len(named):,} with a domain, "
        f"{visits['caseid'].nunique():,} people, "
        f"{visits['private_domain'].nunique():,} domains, "
        f"{len(visits):,} person-domain pairs"
    )

    named.to_csv(DATA / "page_visits.csv.gz", index=False)
    visits.to_csv(DATA / "yg_ind_domain.csv.gz", index=False)


if __name__ == "__main__":
    main()

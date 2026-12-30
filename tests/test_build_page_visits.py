"""Check visit counts on synthetic pages. Run: pytest tests"""

import importlib.util
from pathlib import Path

import pandas as pd

SCRIPT = Path(__file__).parent.parent / "scripts" / "00_build_page_visits.py"
spec = importlib.util.spec_from_file_location("build_page_visits", SCRIPT)
build = importlib.util.module_from_spec(spec)
spec.loader.exec_module(build)


def test_counts_each_named_page_once(tmp_path):
    export = tmp_path / "web.csv"
    pd.DataFrame(
        {
            "caseid": [1, 1, 1, 2, 2],
            "private_domain": ["a.test", "a.test", "b.test", "a.test", None],
            "category": ["News"] * 5,
            "session_start_time": ["2022-06-01 09:00:00"] * 5,
            "page_duration": [10, 0, 5, 7, 99],
        }
    ).to_csv(export, index=False)

    visits = build.count_visits(build.keep_named_pages(build.read_pages(export)))

    assert visits.to_dict("list") == {
        "caseid": [1, 1, 2],
        "private_domain": ["a.test", "b.test", "a.test"],
        "duration": [10, 5, 7],
        "visits": [2, 1, 1],
    }


def test_rejects_session_exports(tmp_path):
    export = tmp_path / "desktop.csv"
    pd.DataFrame(
        {"caseid": [1], "private_domain": ["a.test"], "visit_duration": [10]}
    ).to_csv(export, index=False)
    try:
        build.read_pages(export)
    except ValueError:
        return
    raise AssertionError("a session export was read as pages")

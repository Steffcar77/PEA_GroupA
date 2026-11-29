"""Build va/data/pea_g4_va_inputs.zip for the visual-analytics notebook (Group A, PEA project 4).

Run from the PEA_GroupA folder:   python va/build_va_inputs.py
Standard library only. It COPIES existing output files of the R pipeline (run_all_g4.R) into a zip,
with a MANIFEST.csv (source path, size, MD5, date of the final R run). It computes nothing and never
modifies output/. Fixed timestamps inside the zip make the archive reproducible.
"""
import csv
import hashlib
import io
import os
import re
import sys
import zipfile

FILES = [
    "output/tables/table_12_efficiency.csv",            # main frontier: scores, inputs, load, CI flags
    "output/tables/table_12_efficiency_summary.csv",    # estimator and input labels
    "output/tables/table_13_robustness_scores.csv",     # per-observation scores of R1-R9 (R9 = faculty only)
    "output/tables/table_14_conditional_efficiency.csv",  # ratio R of the conditional analysis (g4/14)
    "output/g4_project_panel_2020_2023.csv",            # 2018 field shares (group copy of the project panel)
    "output/sessionInfo.txt",                           # date and software of the final R run
]
OUT = os.path.join("va", "data", "pea_g4_va_inputs.zip")
FIXED_TIME = (2026, 11, 29, 0, 0, 0)


def md5(path):
    h = hashlib.md5()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 16), b""):
            h.update(block)
    return h.hexdigest()


def main():
    if not (os.path.isfile("run_all_g4.R") and os.path.isdir("output")):
        sys.exit("Run this script from the PEA_GroupA folder (python va/build_va_inputs.py).")
    missing = [f for f in FILES if not os.path.isfile(f)]
    if missing:
        sys.exit("Missing output files (run run_all_g4.R first): " + ", ".join(missing))
    with open("output/sessionInfo.txt", encoding="utf-8") as f:
        run = re.search(r"^Run date: (.+)$", f.read(), re.M)
    run_date = run.group(1).strip() if run else "unknown"

    rows = [{"path": f, "bytes": os.path.getsize(f), "md5": md5(f), "r_run_date": run_date} for f in FILES]
    manifest = io.StringIO()
    writer = csv.DictWriter(manifest, fieldnames=["path", "bytes", "md5", "r_run_date"], lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with zipfile.ZipFile(OUT, "w", compression=zipfile.ZIP_DEFLATED) as z:
        for f in FILES:
            info = zipfile.ZipInfo(f, date_time=FIXED_TIME)
            info.compress_type = zipfile.ZIP_DEFLATED
            with open(f, "rb") as src:
                z.writestr(info, src.read())
        info = zipfile.ZipInfo("MANIFEST.csv", date_time=FIXED_TIME)
        info.compress_type = zipfile.ZIP_DEFLATED
        z.writestr(info, manifest.getvalue())
    print(f"Written {OUT}: {len(FILES)} files + MANIFEST.csv (R run {run_date}).")


if __name__ == "__main__":
    main()

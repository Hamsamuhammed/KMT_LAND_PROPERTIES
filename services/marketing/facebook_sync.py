#!/usr/bin/env python3
# Generates Facebook Custom Audience CSV from leads.csv
import csv, os, re, time
from pathlib import Path

ROOT = Path(os.path.expanduser("~/Aqario/services/marketing")).resolve()
SRC = ROOT / "leads.csv"
OUT_DIR = ROOT / "exports"
OUT_DIR.mkdir(parents=True, exist_ok=True)

def norm_phone(s):
    if not s: return ""
    digits = re.sub(r"\D+", "", s)
    if digits.startswith("00"):
        digits = digits[2:]
    return digits

def split_name(full):
    if not full: return ("","")
    parts = re.split(r"\s+", full.strip())
    if len(parts)==1: return (parts[0], "")
    return (parts[0], " ".join(parts[1:]))

ts = time.strftime("%Y%m%d-%H%M%S")
out = OUT_DIR / f"facebook_custom_audience_{ts}.csv"

with SRC.open(newline="", encoding="utf-8") as f, out.open("w", newline="", encoding="utf-8") as w:
    r = csv.DictReader(f)
    fields = ["email","phone","country","fn","ln","city","tag"]
    wr = csv.DictWriter(w, fieldnames=fields)
    wr.writeheader()
    for row in r:
        fn, ln = split_name(row.get("full_name",""))
        wr.writerow({
            "email": (row.get("email","") or "").strip().lower(),
            "phone": norm_phone(row.get("phone","")),
            "country": (row.get("country","") or "").upper(),
            "fn": fn,
            "ln": ln,
            "city": row.get("city",""),
            "tag": row.get("tag",""),
        })
print(out)

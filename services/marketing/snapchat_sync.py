#!/usr/bin/env python3
# Generates Snapchat Customer List CSV from leads.csv
import csv, os, re, time
from pathlib import Path

ROOT = Path(os.path.expanduser("~/Aqario/services/marketing")).resolve()
SRC = ROOT / "leads.csv"
OUT_DIR = ROOT / "exports"
OUT_DIR.mkdir(parents=True, exist_ok=True)

def norm_phone(s):
    if not s: return ""
    digits = re.sub(r"\D+", "", s)
    if digits.startswith("00"): digits = digits[2:]
    return digits

ts = time.strftime("%Y%m%d-%H%M%S")
out = OUT_DIR / f"snapchat_customer_list_{ts}.csv"

with SRC.open(newline="", encoding="utf-8") as f, out.open("w", newline="", encoding="utf-8") as w:
    r = csv.DictReader(f)
    # Snapchat accepts email, phone, first_name, last_name, country, city
    fields = ["email","phone","first_name","last_name","country","city","tag"]
    wr = csv.DictWriter(w, fieldnames=fields)
    wr.writeheader()
    for row in r:
        full = (row.get("full_name","") or "").strip()
        parts = full.split()
        first = parts[0] if parts else ""
        last = " ".join(parts[1:]) if len(parts)>1 else ""
        wr.writerow({
            "email": (row.get("email","") or "").strip().lower(),
            "phone": norm_phone(row.get("phone","")),
            "first_name": first, "last_name": last,
            "country": (row.get("country","") or "").upper(),
            "city": row.get("city",""),
            "tag": row.get("tag",""),
        })
print(out)

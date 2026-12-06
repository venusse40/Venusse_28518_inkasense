import glob
import pandas as pd

files = sorted(glob.glob("data/raw/yield/*.csv"),
               key=lambda p: int(p.replace("\\", "/").split("/")[-1].split(".")[0]))

print("file | rows | blank rows | first date | last date")
parts = []
for f in files:
    d = pd.read_csv(f)
    blank = d.isna().all(axis=1)
    dt = pd.to_datetime(d["time"], format="%Y/%m/%d", errors="coerce")
    print(f"{f.replace(chr(92), '/').split('/')[-1]} | {len(d)} | {blank.sum()} | {dt.min().date()} | {dt.max().date()}")
    parts.append(d)

y = pd.concat(parts, ignore_index=True)
blank = y.isna().all(axis=1)
print("\nfully blank rows:", blank.sum())
print("rows partly missing (not fully blank):", (y.isna().any(axis=1) & ~blank).sum())

y = y[~blank]
print("exact duplicate rows (blanks excluded):", y.duplicated().sum())
print("duplicate (uid, time) with different yield:",
      y.drop_duplicates().duplicated(["uid", "time"]).sum())

lac = pd.read_csv("data/raw/Lactation_period.csv")
print("cows not in Lactation_period (blanks excluded):", len(set(y["uid"].astype(int)) - set(lac["Uid"])))
print("rows in 2017-2022 usable for load:", len(y.drop_duplicates()))
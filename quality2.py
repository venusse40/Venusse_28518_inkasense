import glob
import pandas as pd

lac = pd.read_csv("data/raw/Lactation_period.csv")
known = set(lac["Uid"])

files = sorted(glob.glob("data/raw/yield/*.csv"),
               key=lambda p: int(p.replace("\\", "/").split("/")[-1].split(".")[0]))
parts = [pd.read_csv(f) for f in files]
y = pd.concat(parts, ignore_index=True)

print("=== DAILY YIELD (12 files combined) ===")
print("rows:", len(y))
print("missing uid / time / yield:", y["uid"].isna().sum(), y["time"].isna().sum(), y["yield"].isna().sum())
print("exact duplicate rows:", y.duplicated().sum())
print("duplicate (uid, time):", y.duplicated(["uid", "time"]).sum())
y["d"] = pd.to_datetime(y["time"], format="%Y/%m/%d", errors="coerce")
print("unparseable dates:", y["d"].isna().sum())
print("not zero-padded dates:", (~y["time"].str.match(r"^\d{4}/\d{2}/\d{2}$")).sum())
print("date range:", y["d"].min().date(), "to", y["d"].max().date())
print("distinct cows:", y["uid"].nunique())
print("cows not in Lactation_period:", len(set(y["uid"]) - known))
print("yield min/median/max:", y["yield"].min(), y["yield"].median(), y["yield"].max())
print("yield <= 0:", (y["yield"] <= 0).sum())
print("yield > 80 kg (implausible):", (y["yield"] > 80).sum())
print("uids shared across files:", (pd.concat([p["uid"].drop_duplicates() for p in parts]).duplicated()).sum())

print("\n=== FORMULA (rations) ===")
f = pd.read_excel("data/raw/Formula data.xlsx")
print("rows:", len(f))
print("duplicate Ration ID:", f["Ration ID"].duplicated().sum())
print("distinct feed groups:", f["Feed the Cattle Group"].nunique(), list(f["Feed the Cattle Group"].unique()))
print("missing values per column:")
print(f.isna().sum().to_string())
print("End before Start:", (f["End time"] < f["Start time"]).sum())
f = f.sort_values("Start time")
print("overlapping rations (same group):",
      (f.groupby("Feed the Cattle Group")["Start time"].shift(-1) < f["End time"]).sum())
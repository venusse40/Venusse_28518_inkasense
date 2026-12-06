import pandas as pd

y = pd.read_csv("data/raw/yield/1.csv").head(5)
thi = pd.read_csv("data/raw/THI.csv")
f = pd.read_excel("data/raw/Formula data.xlsx")

y["d"] = pd.to_datetime(y["time"], format="%Y/%m/%d")
thi["d"] = pd.to_datetime(thi["time"], format="%Y/%m/%d")
m = y.merge(thi[["d", "THI"]], on="d", how="left")

def pick(d):
    r = f[(f["Start time"] <= d) & (d <= f["End time"])]
    if len(r) == 0:
        return pd.Series({"Ration ID": None, "Feed the Cattle Group": None, "protein": None, "NEl.Mcal": None})
    return r.iloc[0][["Ration ID", "Feed the Cattle Group", "protein", "NEl.Mcal"]]

m = pd.concat([m, m["d"].apply(pick)], axis=1).drop(columns=["d"])

print("=== COW-DAY wide rows (yield + THI + ration) ===")
print(m.to_string(index=False))

print("\n=== One ration per feed group ===")
cols = ["Ration ID", "Feed the Cattle Group", "Start time", "End time", "protein", "NEl.Mcal"]
print(f.drop_duplicates("Feed the Cattle Group")[cols].to_string(index=False))

print("\n=== Rations per feed group ===")
print(f.groupby("Feed the Cattle Group").size().to_string())
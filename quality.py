import pandas as pd

lac = pd.read_csv("data/raw/Lactation_period.csv")
thi = pd.read_csv("data/raw/THI.csv")
dis = pd.read_excel("data/raw/Disease.xlsx")

def show(label, value):
    print(f"{label}: {value}")

# ---------- Lactation_period ----------
print("=== Lactation_period ===")
for c in ["Begin", "End"]:
    lac[c + "_d"] = pd.to_datetime(lac[c], format="%Y/%m/%d", errors="coerce")
    show(f"{c} unparseable dates", lac[c + "_d"].isna().sum())
    show(f"{c} not zero-padded (e.g. 2017/6/11)",
         (~lac[c].str.match(r"^\d{4}/\d{2}/\d{2}$")).sum())
show("End before Begin", (lac["End_d"] < lac["Begin_d"]).sum())
dur = (lac["End_d"] - lac["Begin_d"]).dt.days
show("duration days min/median/max", f"{dur.min()}/{dur.median()}/{dur.max()}")
show("duration > 500 days", (dur > 500).sum())
show("duplicate (Uid, Begin)", lac.duplicated(["Uid", "Begin"]).sum())
show("duplicate (Uid, Parity)", lac.duplicated(["Uid", "Parity"]).sum())
show("Parity min/max", f"{lac['Parity'].min()}/{lac['Parity'].max()}")
lac = lac.sort_values(["Uid", "Begin_d"])
nxt = lac.groupby("Uid")["Begin_d"].shift(-1)
show("overlapping lactations (next Begin < this End)", (nxt < lac["End_d"]).sum())
show("cows with 1 lactation only", (lac.groupby("Uid").size() == 1).sum())
show("max lactations per cow", lac.groupby("Uid").size().max())

# ---------- THI ----------
print("\n=== THI ===")
thi["d"] = pd.to_datetime(thi["time"], format="%Y/%m/%d", errors="coerce")
show("unparseable dates", thi["d"].isna().sum())
show("date range", f"{thi['d'].min().date()} to {thi['d'].max().date()}")
expected = (thi["d"].max() - thi["d"].min()).days + 1
show("expected days vs rows", f"{expected} vs {len(thi)}")
show("missing days", expected - thi["d"].nunique())
show("THI min/max", f"{thi['THI'].min():.1f}/{thi['THI'].max():.1f}")
show("not zero-padded dates", (~thi["time"].str.match(r"^\d{4}/\d{2}/\d{2}$")).sum())

# ---------- Disease ----------
print("\n=== Disease ===")
dis["uid_n"] = pd.to_numeric(dis["uid"], errors="coerce")
show("uid stored as text", dis["uid"].map(type).eq(str).sum())
show("uid not numeric", dis["uid_n"].isna().sum())
show("duplicate (uid, day)", dis.duplicated(["uid", "day"]).sum())
show("day - begin (distinct values, days)", sorted((dis["day"] - dis["begin"]).dt.days.unique())[:5])
show("end - day (distinct values, days)", sorted((dis["end"] - dis["day"]).dt.days.unique())[:5])
show("disease cows not in Lactation_period", len(set(dis["uid_n"].dropna()) - set(lac["Uid"])))
m = dis.merge(lac[["Uid", "Begin_d", "End_d"]], left_on="uid_n", right_on="Uid", how="left")
m["inside"] = (m["day"] >= m["Begin_d"]) & (m["day"] <= m["End_d"])
ok = m.groupby(["uid", "day"])["inside"].any()
show("disease events outside any lactation", (~ok).sum())
show("disease day range", f"{dis['day'].min().date()} to {dis['day'].max().date()}")
show("disease days not in THI range",
     ((dis["day"] < thi["d"].min()) | (dis["day"] > thi["d"].max())).sum())
import glob
import os
import pandas as pd

base = r"C:\Users\PC\Downloads\Machine-learning-for-lactating-performance\Machine-learning-for-lactating-performance\Data Pre-processing"

print("=== Formula data.xlsx ===")
x = pd.read_excel(os.path.join(base, "Formula data.xlsx"), sheet_name=None)
for sheet, df in x.items():
    print("sheet:", sheet, "| rows:", len(df), "| cols:", list(df.columns))
    print(df.head(8).to_string())

print("\n=== Lactation data/*.csv headers ===")
files = sorted(glob.glob(os.path.join(base, "Lactation data", "*.csv")),
               key=lambda p: int(os.path.basename(p).split(".")[0]))
for f in files:
    df = pd.read_csv(f, nrows=3)
    print(os.path.basename(f), list(df.columns))

print("\n=== Full profile of 1.csv ===")
df = pd.read_csv(files[0])
print("rows:", len(df), "| cols:", len(df.columns))
print("duplicate rows:", df.duplicated().sum())
print("\nColumn | dtype | missing | distinct")
for c in df.columns:
    print(f"{c} | {df[c].dtype} | {df[c].isna().sum()} | {df[c].nunique()}")
print("\nFirst 5 rows:")
print(df.head().to_string())
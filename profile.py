import pandas as pd

files = {
    "Lactation_period": ("data/raw/Lactation_period.csv", "csv"),
    "THI": ("data/raw/THI.csv", "csv"),
    "Disease": ("data/raw/Disease.xlsx", "xlsx"),
}

for name, (path, kind) in files.items():
    df = pd.read_csv(path) if kind == "csv" else pd.read_excel(path)
    print("=" * 60)
    print(name, "| rows:", len(df), "| cols:", len(df.columns))
    print("duplicate rows:", df.duplicated().sum())
    print("\nColumn | dtype | missing | distinct")
    for c in df.columns:
        print(f"{c} | {df[c].dtype} | {df[c].isna().sum()} | {df[c].nunique()}")
    print("\nFirst 5 rows:")
    print(df.head().to_string())
import os
import pandas as pd

os.makedirs("data/staging", exist_ok=True)
os.makedirs("database/dml/loader", exist_ok=True)

# Excel -> text (everything as text, nothing cleaned yet)
pd.read_excel("data/raw/Disease.xlsx", dtype=str).to_csv("data/staging/disease.csv", index=False)
pd.read_excel("data/raw/Formula data.xlsx", dtype=str).to_csv("data/staging/formula.csv", index=False)

loads = {
    "stg_lactation": ("data/raw/Lactation_period.csv",
                      ["uid_txt", "begin_txt", "end_txt", "parity_txt"]),
    "stg_thi": ("data/raw/THI.csv", ["time_txt", "thi_txt"]),
    "stg_disease": ("data/staging/disease.csv",
                    ["uid_txt", "day_txt", "begin_txt", "end_txt"]),
    "stg_formula": ("data/staging/formula.csv",
                    ["ration_id_txt", "group_txt", "start_txt", "end_txt", "protein_txt",
                     "nel_txt", "forage_txt", "ndf_txt", "forage_ndf_txt", "adf_txt",
                     "fat_txt", "uip_txt", "nsc_txt", "starch_txt", "sugar_txt",
                     "soluble_fiber_txt"]),
    "stg_yield": ("data/raw/yield/1.csv", ["uid_txt", "time_txt", "yield_txt"]),
}

for table, (path, cols) in loads.items():
    fields = ",\n  ".join(f"{c} CHAR(100)" for c in cols)
    ctl = f"""OPTIONS (SKIP=1, DIRECT=TRUE)
LOAD DATA
INFILE '{path}'
TRUNCATE
INTO TABLE {table}
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
  {fields}
)
"""
    with open(f"database/dml/loader/{table}.ctl", "w") as f:
        f.write(ctl)

print("done")
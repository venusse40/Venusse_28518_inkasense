OPTIONS (SKIP=1, DIRECT=TRUE)
LOAD DATA
INFILE 'data/staging/formula.csv'
TRUNCATE
INTO TABLE stg_formula
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
  ration_id_txt CHAR(100),
  group_txt CHAR(100),
  start_txt CHAR(100),
  end_txt CHAR(100),
  protein_txt CHAR(100),
  nel_txt CHAR(100),
  forage_txt CHAR(100),
  ndf_txt CHAR(100),
  forage_ndf_txt CHAR(100),
  adf_txt CHAR(100),
  fat_txt CHAR(100),
  uip_txt CHAR(100),
  nsc_txt CHAR(100),
  starch_txt CHAR(100),
  sugar_txt CHAR(100),
  soluble_fiber_txt CHAR(100)
)

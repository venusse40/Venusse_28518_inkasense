OPTIONS (SKIP=1, DIRECT=TRUE)
LOAD DATA
INFILE 'data/raw/Lactation_period.csv'
TRUNCATE
INTO TABLE stg_lactation
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
  uid_txt CHAR(100),
  begin_txt CHAR(100),
  end_txt CHAR(100),
  parity_txt CHAR(100)
)

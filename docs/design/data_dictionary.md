\# Data Dictionary: INKA SENSE



No Oracle data types or sizes (added in Phase IV). PK = primary key, FK = foreign key.



\## COW

One row per cow, identified only by an anonymised number.



| Column | Meaning | Required | Unique | Key |

|---|---|---|---|---|

| cow\_id | anonymised cow number (`uid` in the raw files) | yes | yes | PK |



\## LACTATION

One row per lactation of a cow. A cow has 0 to many.



| Column | Meaning | Required | Unique | Key |

|---|---|---|---|---|

| lactation\_id | surrogate key (cow + parity is not unique in the raw data) | yes | yes | PK |

| cow\_id | the cow | yes | no | FK -> COW |

| begin\_date | first day of the lactation | yes | unique with cow\_id | |

| parity | number of the lactation for that cow | yes | no | |



\## DAILY\_YIELD

One row per cow per day.



| Column | Meaning | Required | Unique | Key |

|---|---|---|---|---|

| cow\_id | the cow | yes | with yield\_date | PK, FK -> COW |

| yield\_date | the day measured | yes | with cow\_id | PK, FK -> THI\_DAILY |

| milk\_yield | milk produced that day | yes | no | |



\## DISEASE\_EVENT

One row per disease event. A cow has 0 to many.



| Column | Meaning | Required | Unique | Key |

|---|---|---|---|---|

| cow\_id | the cow | yes | with event\_date | PK, FK -> COW |

| event\_date | day the disease was recorded (`day` in the raw file) | yes | with cow\_id | PK |



\## THI\_DAILY

One row per day of temperature-humidity index (heat-stress measure).



| Column | Meaning | Required | Unique | Key |

|---|---|---|---|---|

| thi\_date | the day | yes | yes | PK |

| thi\_value | temperature-humidity index of that day | yes | no | |



\## FEED\_GROUP

The 4 feeding groups.



| Column | Meaning | Required | Unique | Key |

|---|---|---|---|---|

| group\_id | surrogate key | yes | yes | PK |

| group\_name | e.g. Early lactation, Peak lactation | yes | yes | |



\## RATION

One row per feed ration, valid for a period.



| Column | Meaning | Required | Unique | Key |

|---|---|---|---|---|

| ration\_id | ration code, e.g. a1 | yes | yes | PK |

| group\_id | the feed group it belongs to | yes | no | FK -> FEED\_GROUP |

| start\_date | first day the ration was fed | yes | no | |

| end\_date | last day the ration was fed | yes | no | |

| protein, nel\_mcal, forage, ndf, forage\_ndf, adf, fat, uip, nsc, starch, sugar, soluble\_fiber | nutrient composition of the ration | yes | no | |



\## Relationships



| Parent | Child | Cardinality | Optionality |

|---|---|---|---|

| COW | LACTATION | one to many | a cow may have no lactation; a lactation needs a cow |

| COW | DAILY\_YIELD | one to many | a cow may have no yield rows; a yield row needs a cow |

| COW | DISEASE\_EVENT | one to many | a cow may have no disease; an event needs a cow |

| THI\_DAILY | DAILY\_YIELD | one to many | a day may have no yield rows; a yield row needs a THI day |

| FEED\_GROUP | RATION | one to many | a group may have no ration; a ration needs a group |



Not enforced by a foreign key: DISEASE\_EVENT -> THI\_DAILY (577 disease days fall outside the THI date range) and DISEASE\_EVENT -> LACTATION (2,950 events fall outside any lactation).


\# Normalization: INKA SENSE



Source files: Lactation\_period.csv, Disease.xlsx, THI.csv, Formula data.xlsx, yield/\*.csv (see data/dataset\_card.md).

All rows below are real rows from the raw files.



\## UNF



Joined by cow `uid`, one cow is one record with three repeating groups (lactations, disease events, daily yields).



| uid | lactations (Begin, End, Parity) | diseases (day, begin, end) |

|---|---|---|

| 4 | (2019/12/21, 2020/12/5, 7), (2021/4/7, 2022/3/23, 8) | (2017-12-29, 2017-11-29, 2018-02-12), (2019-12-26, 2019-11-26, 2020-02-09), (2020-02-14, 2020-01-15, 2020-03-30) |



| uid | yields (time, yield, THI of that day) |

|---|---|

| 6261 | (2018/1/24, 21.4, 30.269434), (2018/1/25, 16.0, 31.686747) |



Repeating groups: one cow holds many lactations, many disease events and many daily yields.



\## 1NF



Each repeating group becomes its own relation, one row per item, every column a single value. Each key now includes the cow `uid`.



LACTATION (key: uid, Begin)



| uid | Begin | End | Parity |

|---|---|---|---|

| 2 | 2017/6/11 | 2018/5/27 | 5 |

| 2 | 2018/5/14 | 2019/4/29 | 6 |

| 2 | 2019/5/26 | 2020/5/10 | 7 |

| 4 | 2019/12/21 | 2020/12/5 | 7 |

| 4 | 2021/4/7 | 2022/3/23 | 8 |



DISEASE (key: uid, day)



| uid | day | begin | end |

|---|---|---|---|

| 2 | 2019-05-31 | 2019-05-01 | 2019-07-15 |

| 2 | 2019-09-03 | 2019-08-04 | 2019-10-18 |

| 4 | 2017-12-29 | 2017-11-29 | 2018-02-12 |

| 4 | 2019-12-26 | 2019-11-26 | 2020-02-09 |

| 4 | 2020-02-14 | 2020-01-15 | 2020-03-30 |



YIELD (key: uid, time)



| uid | time | yield | THI |

|---|---|---|---|

| 1881 | 2018/1/24 | 16.4 | 30.269434 |

| 6261 | 2018/1/24 | 21.4 | 30.269434 |

| 6261 | 2018/1/25 | 16.0 | 31.686747 |

| 9125 | 2018/1/24 | 8.8 | 30.269434 |

| 9125 | 2018/1/25 | 24.6 | 31.686747 |



RATION (key: Ration ID)



| Ration ID | Feed the Cattle Group | Start time | End time | protein | NEl.Mcal |

|---|---|---|---|---|---|

| a1 | Early lactation | 2017-06-28 | 2017-08-04 | 18.2 | 1.84 |

| b1 | Peak lactation | 2017-06-28 | 2017-08-18 | 17.0 | 1.81 |

| c1 | Mid-late lactation with high yield | 2017-06-28 | 2017-08-18 | 16.3 | 1.70 |

| d1 | Mid-late lactation with low yield | 2017-06-28 | 2017-08-18 | 12.4 | 1.53 |



Dependency removed: repeating groups. The `lactations`, `diseases` and `yields` lists moved out of the cow record into one row per item.



\## 2NF



Split: THI moves out of YIELD.



Dependency removed (partial dependency): THI depends only on `time`, not on the full key (uid, time). THI 30.269434 was repeated for cows 1881, 6261 and 9125 on 2018/1/24.



YIELD (key: uid, time)



| uid | time | yield |

|---|---|---|

| 1881 | 2018/1/24 | 16.4 |

| 6261 | 2018/1/24 | 21.4 |

| 6261 | 2018/1/25 | 16.0 |

| 9125 | 2018/1/24 | 8.8 |

| 9125 | 2018/1/25 | 24.6 |



THI\_DAILY (key: time)



| time | THI |

|---|---|

| 2018/1/24 | 30.269434 |

| 2018/1/25 | 31.686747 |



LACTATION, DISEASE and RATION need no 2NF split. In LACTATION and DISEASE, every non-key column depends on the whole (uid, date) key. RATION has a one-column key.



Redundancy removed (not a normal-form rule): three columns are always computable from another, so they are dropped.

\- `Lactation.End` = `Begin` + 350 days (all 36,616 rows, min = max = 350).

\- `Disease.begin` = `day` - 30 days (all 32,044 rows).

\- `Disease.end` = `day` + 45 days (all 32,044 rows).



\## 3NF



Split 1: COW is extracted. `uid` is a repeated value that appears in three tables, so it becomes its own parent table. This also gives a home to the 933 yield cows and 76 disease cows that are missing from Lactation\_period.



COW



| cow\_id |

|---|

| 2 |

| 4 |

| 1881 |

| 6261 |

| 9125 |



Split 2: FEED\_GROUP is extracted. The group name is a long repeated text value: 4 names repeated across 162 rations (Peak lactation alone appears 74 times). One name per group avoids update anomalies and typo variants.



FEED\_GROUP



| group\_id | group\_name |

|---|---|

| 1 | Early lactation |

| 2 | Peak lactation |

| 3 | Mid-late lactation with high yield |

| 4 | Mid-late lactation with low yield |



RATION now holds `group\_id` instead of the name (a1 -> 1, b1 -> 2, c1 -> 3, d1 -> 4).



No true transitive dependency was found in this dataset. After 2NF, every non-key column depends only on its table's key, so no further split is needed. The two splits above come from the rule "repeated values become separate tables".



Many-to-many: none exists in the data, so there is no junction table. A cow eats many rations over time and a ration feeds many cows, but the dataset does not record which feed group a cow belongs to, so that relationship is not modelled.



\## Final 3NF tables (7)



COW, LACTATION, DAILY\_YIELD, DISEASE\_EVENT, THI\_DAILY, FEED\_GROUP, RATION



\## Field mapping and cleaning checklist



| Raw file | Raw field | Target | Conversion / note |

|---|---|---|---|

| Lactation\_period | Uid | COW.cow\_id, LACTATION.cow\_id | none (already integer) |

| Lactation\_period | Begin | LACTATION.begin\_date | text `2017/6/11` to DATE (29,622 not zero-padded) |

| Lactation\_period | End | dropped | derived: Begin + 350 days |

| Lactation\_period | Parity | LACTATION.parity | none (integer); 514 duplicate (cow, parity) pairs to review |

| Disease | uid | DISEASE\_EVENT.cow\_id | text to NUMBER (55 not numeric); 76 cows added to COW |

| Disease | day | DISEASE\_EVENT.event\_date | datetime to DATE |

| Disease | begin | dropped | derived: day - 30 |

| Disease | end | dropped | derived: day + 45 |

| THI | time | THI\_DAILY.thi\_date | text to DATE (1,533 not zero-padded) |

| THI | THI | THI\_DAILY.thi\_value | none (decimal) |

| Formula data | Ration ID | RATION.ration\_id | none (text) |

| Formula data | Feed the Cattle Group | FEED\_GROUP.group\_name, RATION.group\_id | 4 distinct values to lookup table |

| Formula data | Start time | RATION.start\_date | datetime to DATE |

| Formula data | End time | RATION.end\_date | datetime to DATE |

| Formula data | protein, NEl.Mcal, Forage, N.D.F., Forage.NDF, A.D.F., Fat, UIP, NSC, starch, sugar, soluble.fiber | RATION.protein, nel\_mcal, forage, ndf, forage\_ndf, adf, fat, uip, nsc, starch, sugar, soluble\_fiber | none (decimal); names cleaned (no dots) |

| yield/\*.csv | uid | DAILY\_YIELD.cow\_id | 933 cows added to COW |

| yield/\*.csv | time | DAILY\_YIELD.yield\_date | text to DATE (8,039,685 not zero-padded); 230,301 blank rows removed |

| yield/\*.csv | yield | DAILY\_YIELD.milk\_yield | none (decimal); 9,724 values above 80 to review; 158,421 exact duplicates removed |



\## Record trace (class demo)



Raw record: Lactation\_period row `Uid 4, Begin 2019/12/21, End 2020/12/5, Parity 7`



| Raw value | Ends up in |

|---|---|

| 4 | COW.cow\_id = 4, and LACTATION.cow\_id = 4 |

| 2019/12/21 | LACTATION.begin\_date = 2019-12-21 |

| 2020/12/5 | dropped (Begin + 350 days) |

| 7 | LACTATION.parity = 7 |



Raw record: yield row `uid 6261, time 2018/1/24, yield 21.4`



| Raw value | Ends up in |

|---|---|

| 6261 | COW.cow\_id = 6261, and DAILY\_YIELD.cow\_id = 6261 |

| 2018/1/24 | DAILY\_YIELD.yield\_date, and THI\_DAILY.thi\_date |

| 21.4 | DAILY\_YIELD.milk\_yield |

| (THI that day) 30.269434 | THI\_DAILY.thi\_value, reached through the date |


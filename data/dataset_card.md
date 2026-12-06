\# Dataset Card: INKA SENSE



\## Source

\- \*\*Title / authors:\*\* copy from the Mendeley page (https://doi.org/10.17632/6dfz46vh7w.1)

\- \*\*Link:\*\* https://doi.org/10.17632/6dfz46vh7w.1

\- \*\*Licence:\*\* CC BY 4.0

\- \*\*Date collected:\*\* 2026-12-06

\- \*\*Domain:\*\* dairy cattle lactation, milk yield, disease events, heat stress (THI) and feed rations



\## Personal data

None. Cows are identified only by a numeric `uid`. No farmer names, phone numbers or ID numbers.



\## Files (stored as downloaded, never edited)



| File | Format | Size | Rows | One record represents |

|---|---|---|---|---|

| `Lactation\_period.csv` | CSV | 1.0 MB | 36,616 | one lactation of one cow (begin, end, parity) |

| `Disease.xlsx` | XLSX | 0.8 MB | 32,044 | one disease event for one cow (day, begin, end) |

| `THI.csv` | CSV | 41 KB | 1,858 | one day's temperature-humidity index |

| `Formula data.xlsx` | XLSX | 25 KB | 162 | one feed ration (group, dates, nutrient values) |

| `yield/1.csv` ... `12.csv` | CSV | 204 MB total | 9,686,152 | one cow's milk yield (kg) on one day |



Total raw records: 9,756,832. Only `yield/1.csv` (911,704 rows) is committed to this repo. The other 11 files are on the Mendeley page above.



\## Quality report (counts only, nothing fixed yet)



\### Lactation\_period.csv

\- 4,560 cows have only one lactation; the maximum is 8 per cow

\- 29,622 Begin and 29,900 End dates stored as text and not zero-padded (e.g. `2017/6/11`)

\- 514 duplicate (cow, parity) pairs

\- 7,319 lactations overlap the same cow's next lactation

\- Duration is always exactly 350 days, so End is derived from Begin

\- 0 missing values, 0 duplicate rows



\### Disease.xlsx

\- `uid` stored as text in all 32,044 rows; 55 are not numeric

\- 76 cows do not exist in `Lactation\_period`

\- 2,950 disease events fall outside any lactation of that cow

\- 577 disease days fall outside the THI date range

\- `begin` is always day - 30 and `end` is always day + 45, so both are derived

\- 0 missing values, 0 duplicate (uid, day)



\### THI.csv

\- 1,533 of 1,858 dates are not zero-padded text

\- 1,858 rows cover 2017-07-01 to 2022-08-01 with 0 missing days

\- THI ranges from 18.0 to 78.2



\### Formula data.xlsx

\- 162 rations in 4 feed groups, 0 missing values, 0 duplicate Ration IDs, 0 overlapping periods

\- Feed group names are long free text repeated on every row



\### Daily yield (12 files combined)

\- 9,686,152 rows; 230,301 are fully blank (all in `7.csv`)

\- 158,421 exact duplicate rows (after removing blanks)

\- 8,039,685 dates not zero-padded text

\- 9,724 yields above 80 kg (maximum 163.4 kg)

\- 933 cows do not exist in `Lactation\_period`

\- 9,297,430 usable rows after removing blanks and duplicates

\- The files are split by date range, not by cow


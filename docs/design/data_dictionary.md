# Data Dictionary: INKA SENSE (Phase IV, final Oracle tables)

Owner schema: VENUSSE_ADMIN | PDB: d_28518_venusse_inkasense_db | Data tablespace: inkasense_data | Index tablespace: inkasense_idx

Tables 1-7 hold the loaded dairy data. Tables 8-9 (APP_CONFIG, YIELD_ALERT) support the Phase V PL/SQL.

## 1. COW
**Purpose:** one row per animal (anonymised number). **3NF:** one-column key; `created_on` depends only on `cow_id`. The table exists to remove the repeating `uid` that appeared in three source files (repeating value to parent table). **Key:** natural PK, because the source id is stable and already unique.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| cow_id | NUMBER(10) | No | PK pk_cow; CHECK ck_cow_cow_id (> 0) | Identifies the cow; ids are positive integers, so 0 or negative values are typing errors |
| created_on | DATE | No | NOT NULL nn_cow_created_on; DEFAULT SYSDATE | Records when the cow entered the database, filled automatically |

## 2. FEED_GROUP
**Purpose:** the 4 feeding groups (Early lactation, Peak lactation, Mid-late high yield, Mid-late low yield). **3NF:** group names repeated on 162 ration rows were moved here (transitive dependency removed). **Key:** surrogate PK because the natural key is a 34-character text; the name is still UNIQUE.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| group_id | NUMBER(5) | No | PK pk_feed_group (identity) | Small stable number that rations reference |
| group_name | VARCHAR2(60) | No | NOT NULL nn_feed_group_group_name; UNIQUE uq_feed_group_group_name | A group is identified by its name; uniqueness stops spelling variants becoming two groups |

## 3. THI_DAILY
**Purpose:** one heat-stress index (temperature-humidity index) per calendar day. **3NF:** THI depends only on the date, so it was split out of the yield rows (partial dependency removed). **Key:** natural PK (`thi_date`), because one day has exactly one value.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| thi_date | DATE | No | PK pk_thi_daily | The day measured |
| thi_value | NUMBER(9,6) | No | NOT NULL nn_thi_daily_thi_value; CHECK ck_thi_daily_thi_value (0 to 120) | THI; the observed range is 18-78, so values outside 0-120 are errors |

## 4. LACTATION
**Purpose:** one lactation period of one cow. **3NF:** each column depends on `lactation_id`; `end_date` is derived (begin + 350 days, true for all 36,616 rows), so it is a virtual column, not stored. **Key:** surrogate PK, because (cow, parity) is NOT unique in the source (514 duplicates); the real business key is UNIQUE (cow_id, begin_date).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| lactation_id | NUMBER(10) | No | PK pk_lactation (identity) | Surrogate key |
| cow_id | NUMBER(10) | No | FK fk_lactation_cow -> COW; NOT NULL nn_lactation_cow_id; UQ uq_lactation_cow_begin | A lactation cannot exist without its cow |
| begin_date | DATE | No | NOT NULL nn_lactation_begin_date; CHECK ck_lactation_begin_date (2000-2035); part of uq_lactation_cow_begin | Start of the lactation; the range check catches mistyped years |
| parity | NUMBER(2) | No | NOT NULL nn_lactation_parity; CHECK ck_lactation_parity (1 to 20) | Which lactation number this is for the cow |
| end_date | DATE (virtual) | n/a | GENERATED AS (begin_date + 350) | Derived, so it can never disagree with begin_date |

## 5. RATION
**Purpose:** one feed ration (nutrient composition) valid for a period. **3NF:** all nutrients depend on `ration_id`; the group name moved to FEED_GROUP. **Key:** natural PK, the ration code from the source (a1, b1, ...).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| ration_id | VARCHAR2(10) | No | PK pk_ration | Ration code from the farm |
| group_id | NUMBER(5) | Yes | FK fk_ration_feed_group -> FEED_GROUP (ON DELETE SET NULL) | Nullable on purpose: a ration stays on record if its group is retired |
| start_date | DATE | No | NOT NULL nn_ration_start_date | First day fed |
| end_date | DATE | No | NOT NULL nn_ration_end_date; CHECK ck_ration_end_date (end >= start) | Last day fed; cannot end before it starts |
| protein | NUMBER(10,6) | No | NOT NULL; CHECK ck_ration_protein (0 to 100) | Protein %; a value of 181 in the raw file (ration a16) was caught by this check |
| nel_mcal, forage, ndf, forage_ndf, adf, fat, uip, nsc, starch, sugar, soluble_fiber | NUMBER(10,6) | No | NOT NULL (nn_ration_<column>) | Nutrient composition; every ration has all values |

## 6. DAILY_YIELD
**Purpose:** milk produced by one cow on one day. **3NF:** `milk_yield` depends on the whole key (cow, date); THI moved to THI_DAILY. **Key:** natural composite PK (cow_id, yield_date), because one cow gives one record per day.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| cow_id | NUMBER(10) | No | PK pk_daily_yield (part 1); FK fk_daily_yield_cow -> COW | The cow measured |
| yield_date | DATE | No | PK pk_daily_yield (part 2); FK fk_daily_yield_thi_daily -> THI_DAILY | The day; links the yield to that day's THI |
| milk_yield | NUMBER(5,1) | No | NOT NULL nn_daily_yield_milk_yield; CHECK ck_daily_yield_milk_yield (> 0 and <= 200) | Kilograms of milk; zero, negative or over 200 kg is impossible |

## 7. DISEASE_EVENT
**Purpose:** one disease event for one cow on one day. **3NF:** the source columns `begin` (day - 30) and `end` (day + 45) are derived from `day`, so they were dropped. **Key:** natural composite PK (cow_id, event_date); no duplicates exist in the source.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| cow_id | NUMBER(10) | No | PK pk_disease_event (part 1); FK fk_disease_event_cow -> COW (ON DELETE CASCADE) | The sick cow |
| event_date | DATE | No | PK pk_disease_event (part 2) | Day the disease was recorded |

## 8. APP_CONFIG (Phase V)
**Purpose:** business thresholds in one place so the PL/SQL never hard-codes them. **Key:** natural PK (`config_key`).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| config_key | VARCHAR2(40) | No | PK pk_app_config | Name of the setting, e.g. HEAT_STRESS_THI |
| config_value | NUMBER(10,2) | No | NOT NULL; CHECK ck_app_config_config_value (>= 0) | The value; changing it changes behaviour with no code change |
| description | VARCHAR2(200) | Yes | none | Explains the setting to maintainers |

## 9. YIELD_ALERT (Phase V)
**Purpose:** one early-warning alert when a cow's yield drops sharply against her own recent average. **Key:** surrogate PK; business key UNIQUE (cow_id, alert_date), so one alert per cow per day.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| alert_id | NUMBER(10) | No | PK pk_yield_alert (identity) | Surrogate key |
| cow_id | NUMBER(10) | No | FK fk_yield_alert_cow -> COW (ON DELETE CASCADE); UQ uq_yield_alert_cow_date | An alert has no meaning without its cow |
| alert_date | DATE | No | NOT NULL; part of uq_yield_alert_cow_date | Day of the drop |
| milk_yield | NUMBER(5,1) | No | NOT NULL | Yield on that day |
| baseline_yield | NUMBER(6,2) | No | NOT NULL | Average of the previous 7 records |
| drop_pct | NUMBER(5,1) | No | NOT NULL; CHECK ck_yield_alert_drop_pct (0 to 100) | Percentage below the baseline |
| thi_value | NUMBER(9,6) | No | NOT NULL | THI that day, to see if heat is involved |
| severity | VARCHAR2(10) | No | NOT NULL; CHECK ck_yield_alert_severity (WARNING, CRITICAL) | Urgency class |
| created_on | DATE | No | NOT NULL; DEFAULT SYSDATE | When the alert was generated |

## Referential rules (Oracle)

| Rule | Oracle support | What happens when the parent changes | When and why to apply it |
|---|---|---|---|
| ON DELETE CASCADE | Supported | The database deletes every child row of the deleted parent | Use when the child has no meaning without the parent, e.g. a lactation period of a deleted cow |
| ON DELETE SET NULL | Supported (FK column must be nullable) | The child rows stay, but their FK column becomes NULL | Use when the child is valuable history on its own, e.g. a ration whose feed group is retired |
| NO ACTION / RESTRICT | NO ACTION is the default; RESTRICT keyword not supported | The delete is refused (ORA-02292) while child rows exist | Use when history must never be lost silently, e.g. milk records of a cow |
| ON UPDATE CASCADE | Not supported in Oracle | Not available: updating a parent key that has children fails | See "key updates" below |

## Foreign-key decision table

| Foreign key name | Child table | Parent table | Rule chosen | Why this rule |
|---|---|---|---|---|
| fk_lactation_cow | LACTATION | COW | ON DELETE CASCADE | A lactation period cannot exist without its cow |
| fk_disease_event_cow | DISEASE_EVENT | COW | ON DELETE CASCADE | A disease event describes one cow only |
| fk_daily_yield_cow | DAILY_YIELD | COW | NO ACTION | Milk records are the core production history and must never vanish with a cow row |
| fk_daily_yield_thi_daily | DAILY_YIELD | THI_DAILY | NO ACTION | A day's THI is needed to interpret every yield of that day |
| fk_ration_feed_group | RATION | FEED_GROUP | ON DELETE SET NULL | Rations stay on record if a feeding group is retired |
| fk_yield_alert_cow | YIELD_ALERT | COW | ON DELETE CASCADE | Alerts are derived data; they are meaningless without the cow |

**Key updates without ON UPDATE CASCADE.** Primary keys are never changed in place: `cow_id` and `thi_date` come from the source, and the surrogate keys (`lactation_id`, `group_id`, `alert_id`) are generated and never edited. If a key truly must change, the transaction inserts the new parent row, updates the children to point to it, then deletes the old parent. Deferrable constraints are the other Oracle option.

## Indexes (all in inkasense_idx)

| Index | Table (columns) | Justification |
|---|---|---|
| pk_/uq_ indexes | all tables | Created by the PK/UNIQUE constraints; also cover FK columns cow_id (leading column of pk_daily_yield, pk_disease_event, uq_lactation_cow_begin, uq_yield_alert_cow_date) |
| idx_daily_yield_date_cow | DAILY_YIELD (yield_date, cow_id) | Composite; its leading column indexes the FK to THI_DAILY and serves date-range reports |
| idx_daily_yield_month | DAILY_YIELD (TRUNC(yield_date,'MM')) | Function-based; monthly summaries group by month |
| idx_disease_event_event_date | DISEASE_EVENT (event_date) | Disease searches by date |
| idx_ration_group_id | RATION (group_id) | FK index; speeds up the SET NULL delete of a group |
| idx_lactation_parity | LACTATION (parity) | Filters by parity. Plan for `WHERE parity = 11`: cost 69 (TABLE ACCESS FULL) before, cost 2 (INDEX RANGE SCAN) after |
| idx_yield_alert_alert_date | YIELD_ALERT (alert_date) | Alerts are listed and cleared by date range |

## Views

| View | Type | Purpose |
|---|---|---|
| vw_yield_thi_report | Reporting (join) | Each milk record with that day's THI and a heat-stress flag |
| vw_monthly_yield_summary | Summary (GROUP BY) | Cows milked, average and total yield, average THI per month |
| vw_cow_overview | Reporting (3 tables) | Lactations and disease events per cow |
| vw_ration_details | Protected (WITH READ ONLY) | Ration with its group name; reference data may only be changed in the base tables |
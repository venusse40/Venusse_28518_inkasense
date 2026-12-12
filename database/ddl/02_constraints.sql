-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 02_constraints.sql
-- All constraints named; PK/UQ indexes go to inkasense_idx.
-- ============================================================

-- NOT NULL
ALTER TABLE cow         MODIFY (created_on CONSTRAINT nn_cow_created_on NOT NULL);
ALTER TABLE feed_group  MODIFY (group_name CONSTRAINT nn_feed_group_group_name NOT NULL);
ALTER TABLE thi_daily   MODIFY (thi_value  CONSTRAINT nn_thi_daily_thi_value NOT NULL);
ALTER TABLE lactation   MODIFY (cow_id     CONSTRAINT nn_lactation_cow_id NOT NULL,
                                begin_date CONSTRAINT nn_lactation_begin_date NOT NULL,
                                parity     CONSTRAINT nn_lactation_parity NOT NULL);
ALTER TABLE daily_yield MODIFY (milk_yield CONSTRAINT nn_daily_yield_milk_yield NOT NULL);
ALTER TABLE ration MODIFY (
  start_date    CONSTRAINT nn_ration_start_date NOT NULL,
  end_date      CONSTRAINT nn_ration_end_date NOT NULL,
  protein       CONSTRAINT nn_ration_protein NOT NULL,
  nel_mcal      CONSTRAINT nn_ration_nel_mcal NOT NULL,
  forage        CONSTRAINT nn_ration_forage NOT NULL,
  ndf           CONSTRAINT nn_ration_ndf NOT NULL,
  forage_ndf    CONSTRAINT nn_ration_forage_ndf NOT NULL,
  adf           CONSTRAINT nn_ration_adf NOT NULL,
  fat           CONSTRAINT nn_ration_fat NOT NULL,
  uip           CONSTRAINT nn_ration_uip NOT NULL,
  nsc           CONSTRAINT nn_ration_nsc NOT NULL,
  starch        CONSTRAINT nn_ration_starch NOT NULL,
  sugar         CONSTRAINT nn_ration_sugar NOT NULL,
  soluble_fiber CONSTRAINT nn_ration_soluble_fiber NOT NULL);

-- PRIMARY KEYS
ALTER TABLE cow           ADD CONSTRAINT pk_cow           PRIMARY KEY (cow_id)               USING INDEX TABLESPACE inkasense_idx;
ALTER TABLE feed_group    ADD CONSTRAINT pk_feed_group    PRIMARY KEY (group_id)             USING INDEX TABLESPACE inkasense_idx;
ALTER TABLE thi_daily     ADD CONSTRAINT pk_thi_daily     PRIMARY KEY (thi_date)             USING INDEX TABLESPACE inkasense_idx;
ALTER TABLE lactation     ADD CONSTRAINT pk_lactation     PRIMARY KEY (lactation_id)         USING INDEX TABLESPACE inkasense_idx;
ALTER TABLE ration        ADD CONSTRAINT pk_ration        PRIMARY KEY (ration_id)            USING INDEX TABLESPACE inkasense_idx;
ALTER TABLE daily_yield   ADD CONSTRAINT pk_daily_yield   PRIMARY KEY (cow_id, yield_date)   USING INDEX TABLESPACE inkasense_idx;
ALTER TABLE disease_event ADD CONSTRAINT pk_disease_event PRIMARY KEY (cow_id, event_date)   USING INDEX TABLESPACE inkasense_idx;

-- UNIQUE
ALTER TABLE feed_group ADD CONSTRAINT uq_feed_group_group_name UNIQUE (group_name)        USING INDEX TABLESPACE inkasense_idx;
ALTER TABLE lactation  ADD CONSTRAINT uq_lactation_cow_begin   UNIQUE (cow_id, begin_date) USING INDEX TABLESPACE inkasense_idx;

-- CHECK
ALTER TABLE cow         ADD CONSTRAINT ck_cow_cow_id           CHECK (cow_id > 0);
ALTER TABLE lactation   ADD CONSTRAINT ck_lactation_parity     CHECK (parity BETWEEN 1 AND 20);
ALTER TABLE lactation   ADD CONSTRAINT ck_lactation_begin_date CHECK (begin_date BETWEEN DATE '2000-01-01' AND DATE '2035-12-31');
ALTER TABLE thi_daily   ADD CONSTRAINT ck_thi_daily_thi_value  CHECK (thi_value BETWEEN 0 AND 120);
ALTER TABLE daily_yield ADD CONSTRAINT ck_daily_yield_milk_yield CHECK (milk_yield > 0 AND milk_yield <= 200);
ALTER TABLE ration      ADD CONSTRAINT ck_ration_end_date      CHECK (end_date >= start_date);
ALTER TABLE ration      ADD CONSTRAINT ck_ration_protein       CHECK (protein BETWEEN 0 AND 100);

-- FOREIGN KEYS (delete rules)
ALTER TABLE lactation     ADD CONSTRAINT fk_lactation_cow        FOREIGN KEY (cow_id)     REFERENCES cow (cow_id)            ON DELETE CASCADE;
ALTER TABLE disease_event ADD CONSTRAINT fk_disease_event_cow    FOREIGN KEY (cow_id)     REFERENCES cow (cow_id)            ON DELETE CASCADE;
ALTER TABLE daily_yield   ADD CONSTRAINT fk_daily_yield_cow      FOREIGN KEY (cow_id)     REFERENCES cow (cow_id);
ALTER TABLE daily_yield   ADD CONSTRAINT fk_daily_yield_thi_daily FOREIGN KEY (yield_date) REFERENCES thi_daily (thi_date);
ALTER TABLE ration        ADD CONSTRAINT fk_ration_feed_group    FOREIGN KEY (group_id)   REFERENCES feed_group (group_id)   ON DELETE SET NULL;

-- Status proof
SET LINESIZE 200 PAGESIZE 100
COLUMN constraint_name FORMAT A30
COLUMN table_name FORMAT A15
SELECT constraint_name, constraint_type, table_name, status, validated
FROM user_constraints
ORDER BY table_name, constraint_type, constraint_name;
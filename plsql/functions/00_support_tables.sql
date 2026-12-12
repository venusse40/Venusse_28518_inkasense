-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 00_support_tables.sql (run as venusse_admin in the PDB)
-- APP_CONFIG holds business thresholds; YIELD_ALERT stores early-warning alerts.
-- ============================================================
SET SQLBLANKLINES ON
CREATE TABLE app_config (
  config_key   VARCHAR2(40),
  config_value NUMBER(10,2),
  description  VARCHAR2(200)
) TABLESPACE inkasense_data;

ALTER TABLE app_config MODIFY (config_value CONSTRAINT nn_app_config_config_value NOT NULL);
ALTER TABLE app_config ADD CONSTRAINT pk_app_config PRIMARY KEY (config_key) USING INDEX TABLESPACE inkasense_idx;
ALTER TABLE app_config ADD CONSTRAINT ck_app_config_config_value CHECK (config_value >= 0);

INSERT INTO app_config VALUES ('HEAT_STRESS_THI', 72, 'THI at or above this value counts as heat stress');
INSERT INTO app_config VALUES ('YIELD_MIN_KG', 0.1, 'Smallest valid daily milk yield (kg)');
INSERT INTO app_config VALUES ('YIELD_MAX_KG', 200, 'Largest valid daily milk yield (kg)');
INSERT INTO app_config VALUES ('ALERT_DROP_PCT', 20, 'Yield drop (%) below the 7-record baseline that raises an alert');
INSERT INTO app_config VALUES ('SEVERITY_CRITICAL_PCT', 35, 'Drop (%) at or above this value is CRITICAL, below it WARNING');
COMMIT;

CREATE TABLE yield_alert (
  alert_id       NUMBER(10) GENERATED ALWAYS AS IDENTITY,
  cow_id         NUMBER(10),
  alert_date     DATE,
  milk_yield     NUMBER(5,1),
  baseline_yield NUMBER(6,2),
  drop_pct       NUMBER(5,1),
  thi_value      NUMBER(9,6),
  severity       VARCHAR2(10),
  created_on     DATE DEFAULT SYSDATE
) TABLESPACE inkasense_data;

ALTER TABLE yield_alert MODIFY (
  cow_id         CONSTRAINT nn_yield_alert_cow_id NOT NULL,
  alert_date     CONSTRAINT nn_yield_alert_alert_date NOT NULL,
  milk_yield     CONSTRAINT nn_yield_alert_milk_yield NOT NULL,
  baseline_yield CONSTRAINT nn_yield_alert_baseline_yield NOT NULL,
  drop_pct       CONSTRAINT nn_yield_alert_drop_pct NOT NULL,
  thi_value      CONSTRAINT nn_yield_alert_thi_value NOT NULL,
  severity       CONSTRAINT nn_yield_alert_severity NOT NULL,
  created_on     CONSTRAINT nn_yield_alert_created_on NOT NULL);
ALTER TABLE yield_alert ADD CONSTRAINT pk_yield_alert PRIMARY KEY (alert_id) USING INDEX TABLESPACE inkasense_idx;
ALTER TABLE yield_alert ADD CONSTRAINT uq_yield_alert_cow_date UNIQUE (cow_id, alert_date) USING INDEX TABLESPACE inkasense_idx;
ALTER TABLE yield_alert ADD CONSTRAINT ck_yield_alert_drop_pct CHECK (drop_pct BETWEEN 0 AND 100);
ALTER TABLE yield_alert ADD CONSTRAINT ck_yield_alert_severity CHECK (severity IN ('WARNING', 'CRITICAL'));
ALTER TABLE yield_alert ADD CONSTRAINT fk_yield_alert_cow FOREIGN KEY (cow_id) REFERENCES cow (cow_id) ON DELETE CASCADE;
CREATE INDEX idx_yield_alert_alert_date ON yield_alert (alert_date) TABLESPACE inkasense_idx;

-- Give identity-column NOT NULL constraints proper names (no SYS_C names)
BEGIN
  FOR r IN (SELECT c.table_name, c.constraint_name, cc.column_name
            FROM user_constraints c
            JOIN user_cons_columns cc ON cc.constraint_name = c.constraint_name
            WHERE c.constraint_name LIKE 'SYS\_C%' ESCAPE '\'
              AND c.constraint_type = 'C') LOOP
    EXECUTE IMMEDIATE 'ALTER TABLE ' || r.table_name || ' RENAME CONSTRAINT ' || r.constraint_name ||
                      ' TO nn_' || LOWER(r.table_name) || '_' || LOWER(r.column_name);
  END LOOP;
END;
/

-- The heat-stress view now reads its threshold from APP_CONFIG (copy this into 04_views.sql too)
CREATE OR REPLACE VIEW vw_yield_thi_report AS
SELECT y.cow_id, y.yield_date, y.milk_yield, t.thi_value,
       CASE WHEN t.thi_value >= (SELECT config_value FROM app_config WHERE config_key = 'HEAT_STRESS_THI')
            THEN 'HEAT STRESS' ELSE 'COMFORTABLE' END AS heat_status
FROM daily_yield y
JOIN thi_daily t ON t.thi_date = y.yield_date;
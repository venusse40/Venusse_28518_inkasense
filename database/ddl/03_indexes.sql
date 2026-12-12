-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 03_indexes.sql
-- Indexes live in inkasense_idx.
-- FK columns cow_id (daily_yield, disease_event, lactation) are already the leading
-- column of pk_daily_yield, pk_disease_event and uq_lactation_cow_begin, so no extra index.
-- ============================================================

-- Composite + FK index: yield_date (FK to thi_daily) is the leading column; serves date-range reports.
CREATE INDEX idx_daily_yield_date_cow ON daily_yield (yield_date, cow_id) TABLESPACE inkasense_idx;

-- Function-based: monthly summaries filter/group on TRUNC(yield_date,'MM').
CREATE INDEX idx_daily_yield_month ON daily_yield (TRUNC(yield_date, 'MM')) TABLESPACE inkasense_idx;

-- Disease events are searched by date.
CREATE INDEX idx_disease_event_event_date ON disease_event (event_date) TABLESPACE inkasense_idx;

-- FK index for ration.group_id (parent delete / join to feed_group).
CREATE INDEX idx_ration_group_id ON ration (group_id) TABLESPACE inkasense_idx; 

CREATE INDEX idx_lactation_parity ON lactation (parity) TABLESPACE inkasense_idx; 
-- Proof: every FK column has an index that starts with it
SET LINESIZE 200
COLUMN table_name FORMAT A15
COLUMN column_name FORMAT A12
COLUMN constraint_name FORMAT A28
SELECT c.table_name, c.constraint_name, cc.column_name,
       (SELECT MIN(ic.index_name) FROM user_ind_columns ic
         WHERE ic.table_name = c.table_name AND ic.column_name = cc.column_name
           AND ic.column_position = 1) AS leading_index
FROM user_constraints c
JOIN user_cons_columns cc ON cc.constraint_name = c.constraint_name
WHERE c.constraint_type = 'R'
ORDER BY c.table_name;

SELECT index_name, table_name, tablespace_name FROM user_indexes ORDER BY table_name, index_name;
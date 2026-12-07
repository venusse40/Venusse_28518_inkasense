# INKA SENSE: Cattle Health Monitoring and Early Disease Alert System

**Name:** Oganze Venusse 

**Student ID:** 28518

**Course:** INSY 8311, Database Development with PL/SQL

**Instructor:** Eric Maniraguha

## Problem statement
Rising meat and milk prices make every lost cow costly. Farmers often notice disease late, so it spreads through the herd before treatment starts. Sensor readings exist but are not stored, linked to treatments, or used to trigger early alerts.

## Objectives
**Main:** Build an Oracle PL/SQL database that stores cattle sensor readings, diagnoses, and treatments, and raises early disease alerts.

**Specific:**
1. Store readings per cow and per device in a normalized (3NF) schema.
2. Calculate a disease-risk score with a PL/SQL function.
3. Raise automatic alerts with triggers when readings are abnormal.
4. Block milk sales during antibiotic withdrawal periods.

## Data source
Liu, Y. (2025). Machine-learning-for-lactating-performance (data set).

Mendeley Data, V1. https://doi.org/10.17632/6dfz46vh7w.1.

Licence: CC BY 4.0. 

Files used: Lactation_period.csv, Temperature humidity index (THI).csv, Disease.xlsx.

## Innovation
Advanced analytics: a PL/SQL risk-score function that flags cows at risk of illness from milk-yield drops and heat stress, shown on a simple dashboard (tool to be confirmed).

## Planned tables
cow, lactation_period, milk_record, illness_event, thi_reading, heat_stress_level, alert, disease_type, medication, treatment

## Planned PL/SQL features
- Trigger: blocks milk collection from a cow in antibiotic withdrawal.
- Trigger: creates an alert when a reading is out of range.
- Function: calculates the disease-risk score.
- Procedure: records a diagnosis and starts a treatment.
- Cursor: per-farm health report.
- Package: groups the cattle health procedures and functions.
- Scheduled job: flags at-risk cows each night.

## References

https://data.mendeley.com/datasets/6dfz46vh7w/1

## Phase I – Business Process Modeling

**Selected process:** Disease early detection and case management. Sensor readings are checked for anomalies, alerts go to the farmer, a vet diagnoses and treats the cow, and the case is closed and archived on recovery.

**Modeling tool:** draw.io (diagrams.net)

**Published diagram:** [View diagram]https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&highlight=0000ff&edit=_blank&layers=1&nav=1&title=Untitled%20Diagram.drawio&dark=auto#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

**Diagram PDF:** [business_process_diagram.pdf](docs/business_process/business_process_diagram.pdf)

**Supporting explanation:** [business_process_explanation.pdf](docs/business_process/business_process_explanation.pdf)

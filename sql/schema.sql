-- Healthcare Analytics Data Warehouse
-- Author: Zy'Aria Stokley-Nesbitt

-- DROP TABLES IF THEY EXSIST

DROP TABLE IF EXISTS bridge_encounter_procedure;
DROP TABLE IF EXISTS bridge_encounter_diagnosis;
DROP TABLE IF EXISTS fact_encounter;

DROP TABLE IF EXISTS dim_procedure;
DROP TABLE IF EXISTS dim_diagnosis;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_facility;
DROP TABLE IF EXISTS dim_provider;
DROP TABLE IF EXISTS dim_patient;


-- DIMENSIONS

CREATE TABLE dim_patient (
    patient_id BIGSERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name  VARCHAR(50),
    sex VARCHAR(10),
    birth_date DATE,
    zip_code   VARCHAR(10)
);

CREATE TABLE dim_provider (
    provider_id BIGSERIAL PRIMARY KEY,
    provider_name VARCHAR(100),
    specialty VARCHAR(100),
    department VARCHAR(100)
);

CREATE TABLE dim_facility (
    facility_id BIGSERIAL PRIMARY KEY,
    facility_name VARCHAR(150),
    city VARCHAR(100),
    state VARCHAR(50)
);

CREATE TABLE dim_date (
    date_id BIGSERIAL PRIMARY KEY,
    full_date DATE UNIQUE,
    day INT,
    month INT,
    month_name VARCHAR(20),
    quarter INT,
    year INT,
    weekday_name VARCHAR(20),
    is_weekend BOOLEAN
);

CREATE TABLE dim_diagnosis (
    diagnosis_id BIGSERIAL PRIMARY KEY,
    icd10_code VARCHAR(20) UNIQUE,
    diagnosis_description TEXT,
    diagnosis_category VARCHAR(100)
);

CREATE TABLE dim_procedure (
    procedure_id BIGSERIAL PRIMARY KEY,
    cpt_code VARCHAR(20) UNIQUE,
    procedure_description TEXT,
    procedure_category VARCHAR(100)
);

-- FACT TABLE

CREATE TABLE fact_encounter (
    encounter_id BIGSERIAL PRIMARY KEY,

    patient_id BIGINT NOT NULL REFERENCES dim_patient(patient_id),
    provider_id BIGINT NOT NULL REFERENCES dim_provider(provider_id),
    facility_id BIGINT NOT NULL REFERENCES dim_facility(facility_id),

    admit_date_id BIGINT NOT NULL REFERENCES dim_date(date_id),
    discharge_date_id BIGINT REFERENCES dim_date(date_id),

    encounter_type VARCHAR(50), -- ED / inpatient / outpatient
    total_charge NUMERIC(12,2),
    length_of_stay_days INT,

    CONSTRAINT chk_charge_nonneg CHECK (total_charge IS NULL OR total_charge >= 0),
    CONSTRAINT chk_los_nonneg CHECK (length_of_stay_days IS NULL OR length_of_stay_days >= 0)
);

-- BRIDGE TABLES

CREATE TABLE bridge_encounter_diagnosis (
    encounter_id BIGINT NOT NULL REFERENCES fact_encounter(encounter_id) ON DELETE CASCADE,
    diagnosis_id BIGINT NOT NULL REFERENCES dim_diagnosis(diagnosis_id),
    is_primary   BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (encounter_id, diagnosis_id)
);

CREATE TABLE bridge_encounter_procedure (
    encounter_id BIGINT NOT NULL REFERENCES fact_encounter(encounter_id) ON DELETE CASCADE,
    procedure_id BIGINT NOT NULL REFERENCES dim_procedure(procedure_id),
    quantity INT DEFAULT 1,
    PRIMARY KEY (encounter_id, procedure_id),
    CONSTRAINT chk_qty_positive CHECK (quantity IS NULL OR quantity >= 1)
);


-- Fact FK indexes
CREATE INDEX IF NOT EXISTS idx_fact_enc_patient ON fact_encounter(patient_id);
CREATE INDEX IF NOT EXISTS idx_fact_enc_provider ON fact_encounter(provider_id);
CREATE INDEX IF NOT EXISTS idx_fact_enc_facility ON fact_encounter(facility_id);
CREATE INDEX IF NOT EXISTS idx_fact_enc_admit_dt ON fact_encounter(admit_date_id);
CREATE INDEX IF NOT EXISTS idx_fact_enc_dis_dt ON fact_encounter(discharge_date_id);

-- Bridge lookup indexes
CREATE INDEX IF NOT EXISTS idx_bed_diagnosis_id ON bridge_encounter_diagnosis(diagnosis_id);
CREATE INDEX IF NOT EXISTS idx_bep_procedure_id ON bridge_encounter_procedure(procedure_id);


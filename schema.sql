-- Healthcare Analytics Data Warehouse
-- Author: Zy'Aria Stokley-Nesbitt

CREATE TABLE dim_patient (
    patient_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    sex VARCHAR(10),
    birth_date DATE,
    zip_code VARCHAR(10)
);

[README.md.txt](https://github.com/user-attachments/files/25732114/README.md.txt)
# Healthcare Analytics Data Warehouse

A dimensional data warehouse for analyzing healthcare encounters.

## Project Overview
This project models hospital encounter data using a star schema.  
It includes dimension tables for patients, providers, facilities, diagnoses, and procedures.

The warehouse allows analysts to answer questions like:
- Which diagnoses are most common?
- What facilities generate the most revenue?
- What providers perform the most procedures?

## Technologies
- PostgreSQL
- SQL
- Draw.io (schema design)

## Schema
The star schema centers around the `fact_encounter` table.

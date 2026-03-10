# MCU Box Office & Critical Reception Analytics: SQL Data Engineering Project

## Executive Summary
This repository contains a robust, normalized relational database architecture designed to analyze the financial velocity and critical consensus of the Marvel Cinematic Universe (MCU). By synthesizing discrete datasets encompassing production budgets, global gross revenues, and standardized critical reception metrics, this project executes advanced SQL formulations—including partitioned window functions and macro-level aggregations—to extract strategic business intelligence regarding franchise lifecycle profitability.

## Core Architectural Design
The underlying data model adheres to 3rd Normal Form (3NF) relational constraints, rigorously segregating dimensional attributes from variable factual metrics to ensure absolute data integrity.

### Entity Relationship Protocol
1. **`Movies` (Dimension):** The structural backbone housing static metadata, including temporal release data and categorical business unit grouping (`MCU_Phase`).
2. **`BoxOffice` (Fact):** Dedicated repository for absolute financial metrics (Production Budget, Global Gross). Granular separation isolates volatile fiscal reporting from underlying asset metadata.
3. **`Ratings` (Fact):** Normalizes continuous independent variables tracking consumer and critical consensus arrays (IMDb and Rotten Tomatoes scaling).

*(Note: Initial ingestion scripts parameterize a representative cohort of tier-1 chronological releases across Phases 1 through 4 to serve as the baseline analysis sample.)*

## Analytical Methodology & Query Schematics
The analytical engine contained within `mcu_analysis.sql` executes prioritized, multi-table joins and data transformations. The primary reporting directives are configured as follows:

### 1. Asset-Level Fiscal Performance (`Net Profitability & ROI`)
A foundational calculation mapping the absolute Net Profitability alongside percentage-based Return on Investment (ROI) margins per individual asset. This provides baseline evaluation logic for isolating overarching operational success versus specific capital expenditure.

### 2. Macro-Phase Aggregation (`Average Financial Return by Phase`)
A strategic grouping directive (`GROUP BY`) evaluating the holistic financial yield of distinct operational chapters (Phases). By observing aggregate production costs against aggregate global yields, senior leadership can assess whether the franchise business model exhibits scalable returns or diminishing lifecycle efficiency.

### 3. Partitioned Critical Benchmarking (`Top Ranked Films per Phase`)
Deploying an advanced Common Table Expression (CTE) combined with deterministic Window Functions (`DENSE_RANK() OVER (PARTITION BY...)`). This sophisticated metric normalizes disparately scaled rating systems (10-point vs. 100-point) into a unified composite metric, subsequently partitioning the dataset to isolate the premier critically acclaimed asset within each discrete phase. This analysis bypasses overarching skew to provide localized critical benchmarks per operational era.

## Repository Contents
- **`mcu_analysis.sql`**: The master execution script containing DDL (Data Definition Language) table generation, DML (Data Manipulation Language) ingestion parameters, and DQL (Data Query Language) advanced analytics.

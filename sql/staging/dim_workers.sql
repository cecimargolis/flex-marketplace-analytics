-- Grain: one row per worker_id.
-- Normalize mixed boolean formats without treating unknown values as false.
CREATE OR REPLACE VIEW dim_workers AS
SELECT
    worker_id,
    home_metro,
    signup_date,
    DATE_TRUNC('month', signup_date) AS signup_month,
    CASE
        WHEN LOWER(TRIM(CAST(background_check_passed AS VARCHAR))) IN ('true', '1') THEN TRUE
        WHEN LOWER(TRIM(CAST(background_check_passed AS VARCHAR))) IN ('false', '0') THEN FALSE
        ELSE NULL
    END AS background_check_passed,
    status AS worker_status
FROM workers;

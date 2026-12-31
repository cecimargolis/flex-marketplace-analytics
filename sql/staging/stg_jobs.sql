-- Grain: one row per job_id (latest available version).
CREATE OR REPLACE VIEW stg_jobs AS
SELECT *
FROM jobs
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY job_id
    ORDER BY updated_at DESC NULLS LAST
) = 1;

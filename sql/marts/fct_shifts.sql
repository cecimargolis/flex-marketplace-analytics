-- Grain: one row per shift_id.
-- A shift counts as filled once it has >=1 claim, even if later released.
-- Cancelled jobs are intentionally included.
CREATE OR REPLACE VIEW fct_shifts AS
WITH claim_summary AS (
    SELECT
        shift_id,
        COUNT(*) AS claim_count
    FROM claims
    GROUP BY shift_id
)
SELECT
    s.shift_id,
    s.job_id,
    j.metro_code,
    m.metro_name,
    s.day_number,
    s.role,
    s.posted_at,
    s.shift_start_at,
    DATE_TRUNC('week', s.shift_start_at AT TIME ZONE m.timezone) AS shift_week,
    s.hourly_rate,
    j.status AS job_status,
    j.status = 'cancelled' AS is_cancelled_job,
    COALESCE(c.claim_count, 0) AS claim_count,
    COALESCE(c.claim_count, 0) > 0 AS has_claim
FROM shifts s
JOIN stg_jobs j USING (job_id)
JOIN metros m USING (metro_code)
LEFT JOIN claim_summary c USING (shift_id);

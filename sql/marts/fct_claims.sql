-- Grain: one row per claim_id. Preserve releases and replacement claims.
-- Positive hours_before_start means the release happened before shift start.
CREATE OR REPLACE VIEW fct_claims AS
SELECT
    c.claim_id,
    c.shift_id,
    s.job_id,
    j.metro_code,
    s.role,
    s.shift_start_at,
    j.status AS job_status,
    c.worker_id,
    w.signup_date,
    w.signup_month,
    c.claimed_at,
    c.released_at,
    c.release_reason,
    c.hours_worked,
    c.release_reason = 'worker_cancelled' AS is_worker_drop,
    CASE
        WHEN c.release_reason = 'worker_cancelled' AND c.released_at IS NOT NULL
        THEN DATE_DIFF('minute', c.released_at, s.shift_start_at) / 60.0
        ELSE NULL
    END AS hours_before_start
FROM claims c
JOIN shifts s USING (shift_id)
JOIN stg_jobs j USING (job_id)
JOIN dim_workers w USING (worker_id);

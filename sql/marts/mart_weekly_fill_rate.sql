-- Grain: one row per metro_code / local shift_week.
-- Official fill rate includes cancelled jobs and previously released claims.
-- Comparison without cancelled jobs is diagnostic, not the official metric.
CREATE OR REPLACE VIEW mart_weekly_fill_rate AS
SELECT
    metro_code,
    shift_week,
    COUNT(*) AS shifts_posted,
    COUNT(*) FILTER (WHERE has_claim) AS shifts_claimed,
    COUNT(*) FILTER (WHERE is_cancelled_job) AS cancelled_job_shifts,
    COUNT(*) FILTER (WHERE is_cancelled_job AND NOT has_claim) AS unclaimed_cancelled_shifts,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE has_claim)
        / NULLIF(COUNT(*), 0), 1
    ) AS fill_rate_pct,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE has_claim AND NOT is_cancelled_job)
        / NULLIF(COUNT(*) FILTER (WHERE NOT is_cancelled_job), 0), 1
    ) AS fill_rate_excl_cancelled_pct
FROM fct_shifts
GROUP BY metro_code, shift_week;

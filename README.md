# Flex Storage 

## 1. Phoenix Fill Rate — Head of Marketplace

As requested, we confirmed that Phoenix's weekly fill rate declined significantly in September, from mostly above 90% in July and August to **44.6% in the week of September 21**.

**Regarding the August worker cohort,** the data does not support the hypothesis that these workers are less reliable. Workers who signed up in August had the same voluntary drop rate as earlier workers (**11.6%** in both groups). Additionally, under the current fill rate definition, a shift counts as claimed even if the worker subsequently releases it. Therefore, worker drops do not directly affect this metric.

**Cancelled jobs.** Cancellations appear to be an important factor in the decline. In the week of September 21, **32 of the 51 unclaimed shifts** belonged to cancelled jobs. Excluding these jobs increases the fill rate from **44.6% to 66.7%**, although it remains below summer levels. However, the data does not establish whether cancellations were caused by a lack of claims or by other factors.

**Recommendation.** It is not advisable to restrict the August cohort based on the available evidence. A useful next step would be to investigate the reasons behind job cancellations and the decline in claims among non-cancelled jobs. Worker reliability should also be monitored separately, as fill rate alone does not capture whether workers ultimately fulfill their commitments.

## 2. Marketplace Fill Rate Dashboard

An interactive HTML dashboard is available in the `dashboards/` folder to monitor weekly fill rate by metro.

The dashboard includes **Week and Metro filters**, along with the fill rate and its underlying absolute values: posted, claimed, unclaimed, and cancelled job shifts. It also provides weekly trends for fill rate and cancellations, plus a detailed breakdown.

Fill rate is defined as the percentage of posted shifts that received at least one claim, including shifts from cancelled jobs. A comparison excluding cancelled jobs is provided as a diagnostic measure.

The dashboard uses precomputed data from the exercise and serves as an interactive mockup rather than a live reporting solution.

## 3. SQL Models & Design Considerations

The `notebooks/` folder contains the exploratory analysis, reasoning behind the findings, data quality checks, and validations of the SQL models against the original queries.

**Data quality findings.** The analysis identified duplicate job records, inconsistent boolean formats, and minor timestamp inconsistencies. These findings informed the transformations implemented in the `sql/` folder.

**SQL models.** Five reusable views were created:

| Model | Grain | Purpose |
|---|---|---|
| `stg_jobs` | Job | Deduplicates jobs, retaining the most recently updated record. |
| `dim_workers` | Worker | Standardizes worker attributes and identifies signup cohorts. |
| `fct_shifts` | Shift | Consolidates shifts and claim counts to identify whether each shift received at least one claim; supports coverage analysis without double counting. |
| `fct_claims` | Claim | Preserves worker claim and release events, reasons, and lead time before shift start, enabling future worker reliability analysis requested by Operations. |
| `mart_weekly_fill_rate` | Metro / week | Aggregates posted and claimed shifts and tracks cancellations and weekly fill rate for Marketplace reporting. |

**Fill rate definition.** Since no formal definition was provided, fill rate was defined as shifts receiving at least one claim divided by total posted shifts, ensuring consistency with the trend described by the Head of Marketplace. Cancelled jobs remain included, and claims count even if subsequently released. Different approaches to defining this KPI are possible.

**Aggregation considerations.** Fill rate is a non-additive ratio: percentages must not be summed or averaged. The weekly mart retains its additive numerator and denominator, so it can be accurately re-aggregated across metros and weeks. For this exercise, the mart supports the requested reporting dimensions. In a production dashboard with additional filters, the preferred approach would be to define the ratio as a measure in the **BI semantic layer**, calculated from the additive components of `fct_shifts` after filters are applied, rather than creating a separate SQL aggregation for each filter combination. Worker-based filters would also require explicit attribution rules because a shift can have multiple claims.
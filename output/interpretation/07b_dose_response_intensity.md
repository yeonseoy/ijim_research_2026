# 07b Dose-Response: AI Usage Intensity (rec_change log)

## Three intensity measures
1. **daily_ai_share**: daily AI ON minutes / (total_labor × 60) — time-varying, rider-day level
2. **ai_on_minutes**: daily AI ON duration in minutes — time-varying, rider-day level
3. **rider_avg_share**: rider-level mean of daily_ai_share across post-AI days — time-invariant

## Source data
- rec_change: 43,897 on/off log entries from 400 riders (2020-10-26 to 2020-11-30)
- type_auto = 1 → opt-in event; auto_duration = minutes until next opt-out

## Models
- DID: orders_per_hour ~ After × Treat × intensity + FE(rider + station_date) | cluster rider
- DDD: orders_per_hour ~ After × Treat × intensity × prof_group + FE | cluster rider

## Caveat
- Daily AI share is endogenous: riders who are more productive may choose to keep AI on longer,
  or conversely, riders struggling may toggle AI more. Interpret as association, not causal dose-response.
- rider_avg_share is time-invariant but still reflects self-selection into AI usage.

## Reviewer address
- R1-3B: three complementary intensity measures constructed from actual on/off logs, reported as supplementary.

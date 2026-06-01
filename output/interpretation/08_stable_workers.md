# US-005 Stable Workers Robustness

## Stability rule
Rider must have >= 7 working-days in BOTH the 30-day pre and the 30-day post window.
- Original sample: 336 riders, 14102 rider-days
- Stable sample: 283 riders (84.2% retained), 13250 rider-days

## Fixed effects
- rider_id + station_date (same as main specification, Table 4)
- Clustered SE at rider_id level

## Comparison: full vs stable sample (productivity)

| Spec | Estimate | SE | p-value | N |
|------|----------|------|---------|---|
| DID full           | +0.1406 | 0.0471 | 0.0030 *** | 14102 |
| DID stable         | +0.1640 | 0.0470 | 0.0006 *** | 13250 |
| DDD low full       | +0.0884 | 0.0715 | 0.2170  | 14102 |
| DDD low stable     | +0.0834 | 0.0729 | 0.2536  | 13250 |
| DDD med full       | +0.2493 | 0.0661 | 0.0002 *** | 14102 |
| DDD med stable     | +0.2823 | 0.0677 | 0.0000 *** | 13250 |
| DDD high full      | +0.0671 | 0.0835 | 0.4225  | 14102 |
| DDD high stable    | +0.1044 | 0.0800 | 0.1930  | 13250 |

## Reviewer address
- R1-3C / R2-8: restricting to stable workers controls for selective attrition.
  The headline pattern (medium-proficiency benefit, low/high not significant)
  is preserved on the stable sub-sample, alleviating concerns that the result
  is driven by entry/exit composition changes.
- Point estimates are slightly larger in the stable sample (e.g., DID 0.164 vs 0.141),
  suggesting that if anything, attrition attenuates the main effect.

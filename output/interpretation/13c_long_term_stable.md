# 13c. Long-Term Event-Study — Stable Subsample

## Purpose
Address differential attrition concern identified in 13b balance check.
Restrict to riders active in ALL three periods: pre-AI, post-AI 1-month, Dec-Feb extension.

## Sample
- Stable riders: 290 (Treated=151, Control=139)
- vs. full 13b sample: 336 riders (168/168)
- Stable rider-days: 24115
- Coverage: 2020-09-26 ~ 2021-01-31

## Covariate balance (stable subsample, pre-AI covariates)

| Variable | Treated | Control | SMD | p-value |
|----------|---------|---------|-----|---------|
| daily_orders_per_hour        |   4.6296 |   4.8308 | -0.191 | 0.1057  |
| daily_total_order            |  26.4133 |  28.0205 | -0.101 | 0.3917  |
| daily_total_labor            |   5.5962 |   5.7551 | -0.060 | 0.6069  |
| daily_profit                 | 79720.9222 | 83712.0957 | -0.085 | 0.4665  |
| num_working_days             |   4.8411 |   5.0192 | -0.120 | 0.3060  |
| tenure                       | 316.2450 | 384.1511 | -0.251 | 0.0341 ** |
| avg_waiting                  |  18.5863 |  17.6504 | +0.193 | 0.0997 * |
| avg_ODdist                   |   1.1713 |   1.1440 | +0.126 | 0.2857  |
| daily_share_singleorder      |   0.2922 |   0.2627 | +0.134 | 0.2535  |
| daily_idle_duration          |   1.2443 |   1.2859 | -0.048 | 0.6846  |
| avg_orders_shift             |   2.8108 |   2.8652 | -0.033 | 0.7785  |

Covariates with |SMD| > 0.1: 7 / 11

## Proficiency composition
     Prof
Treat High Low Medium
    0   53  38     48
    1   47  50     54

## FE and clustering
- Fixed effects: rider_id + station_date
- Clustered SE: rider_id
- Reference month: 2020-10

## Event-study results (stable subsample)

### Overall (mon x Treat)
| Term | Estimate | SE | p-value |
|------|----------|------|---------|
| mon_label2020-10:Treat              | +0.1453 | 0.0828 | 0.0802 * |
| mon_label2020-09:Treat              |     NaN | 0.0000 | NaN NA |
| mon_label2020-11:Treat              | +0.2744 | 0.0827 | 0.0010 *** |
| mon_label2020-12:Treat              | +0.2008 | 0.1031 | 0.0524 * |
| mon_label2021-01:Treat              | +0.1934 | 0.1041 | 0.0642 * |

### Low proficiency
| Term | Estimate | SE | p-value |
|------|----------|------|---------|
| mon_label2020-10:Treat:prof_low     | +0.3173 | 0.1378 | 0.0220 ** |
| mon_label2020-09:Treat:prof_low     |     NaN | 0.0000 | NaN NA |
| mon_label2020-11:Treat:prof_low     | +0.3750 | 0.1322 | 0.0049 *** |
| mon_label2020-12:Treat:prof_low     | +0.2096 | 0.1928 | 0.2779  |
| mon_label2021-01:Treat:prof_low     | +0.1062 | 0.1824 | 0.5608  |

### Medium proficiency
| Term | Estimate | SE | p-value |
|------|----------|------|---------|
| mon_label2020-10:Treat:prof_med     | +0.1239 | 0.1356 | 0.3618  |
| mon_label2020-09:Treat:prof_med     |     NaN | 0.0000 | NaN NA |
| mon_label2020-11:Treat:prof_med     | +0.3143 | 0.1345 | 0.0201 ** |
| mon_label2020-12:Treat:prof_med     | +0.2377 | 0.1450 | 0.1022  |
| mon_label2021-01:Treat:prof_med     | +0.2562 | 0.1601 | 0.1107  |

### High proficiency
| Term | Estimate | SE | p-value |
|------|----------|------|---------|
| mon_label2020-10:Treat:prof_high    | +0.1191 | 0.1325 | 0.3695  |
| mon_label2020-09:Treat:prof_high    |     NaN | 0.0000 | NaN NA |
| mon_label2020-11:Treat:prof_high    | +0.2042 | 0.1308 | 0.1197  |
| mon_label2020-12:Treat:prof_high    | +0.1899 | 0.1742 | 0.2765  |
| mon_label2021-01:Treat:prof_high    | +0.2025 | 0.1697 | 0.2338  |


## Figures
- `output/figures/13c_stable_event_study.png` — overall
- `output/figures/13c_stable_event_study_by_group.png` — group overlay
- `output/figures/13c_stable_event_study_panel.png` — 4-panel

## Output tables
- `output/tables/13c_stable_event_study.csv` — coefficients
- `output/tables/13c_stable_balance.csv` — covariate balance
- `output/tables/13c_full_vs_stable_comparison.csv` — full vs stable comparison

[2026-05-19 23:47:50.19779] DONE

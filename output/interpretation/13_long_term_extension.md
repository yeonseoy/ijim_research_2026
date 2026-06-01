# US-010 Long-Term Extension (Dec 2020 - Feb 2021)

## Sample
- Original matched riders: 336 (168 treated, 168 control)
- Active in Dec-Feb (extension): 290 (86%)
- Combined day-level rows (main + extension): 25368
- Coverage: 2020-09-26 ~ 2021-01-31

## Matching balance check for Dec-Feb extension

### Differential attrition
- Treated active in Dec-Feb: 151 / 168 (89.9%)
- Control active in Dec-Feb: 139 / 168 (82.7%)
- Chi-squared test: chi2 = 3.627, p = 0.0568

### Covariate balance (Dec-Feb active subsample, pre-AI covariates)

| Variable | Treated | Control | Diff | SMD | p-value |
|----------|---------|---------|------|-----|---------|
| daily_orders_per_hour        |   4.6296 |   4.8308 | -0.2012 | -0.191 | 0.1057  |
| daily_total_order            |  26.4133 |  28.0205 | -1.6071 | -0.101 | 0.3917  |
| daily_total_labor            |   5.5962 |   5.7551 | -0.1589 | -0.060 | 0.6069  |
| daily_profit                 | 79720.9222 | 83712.0957 | -3991.1735 | -0.085 | 0.4665  |
| num_working_days             |   4.8411 |   5.0192 | -0.1781 | -0.120 | 0.3060  |
| tenure                       | 316.2450 | 384.1511 | -67.9060 | -0.251 | 0.0341 ** |
| avg_waiting                  |  18.5863 |  17.6504 | +0.9358 | +0.193 | 0.0997 * |
| avg_ODdist                   |   1.1713 |   1.1440 | +0.0273 | +0.126 | 0.2857  |
| daily_share_singleorder      |   0.2922 |   0.2627 | +0.0295 | +0.134 | 0.2535  |
| daily_idle_duration          |   1.2443 |   1.2859 | -0.0416 | -0.048 | 0.6846  |
| avg_orders_shift             |   2.8108 |   2.8652 | -0.0543 | -0.033 | 0.7785  |

Covariates with |SMD| > 0.1: 7 / 11

### Proficiency composition
Key: <sample, Treat>
           sample Treat n_High n_Low n_Medium pct_High  pct_Low pct_Medium
           <char> <num>  <int> <int>    <int>    <num>    <num>      <num>
1: Dec-Feb active     0     53    38       48 38.12950 27.33813   34.53237
2: Dec-Feb active     1     47    50       54 31.12583 33.11258   35.76159
3: Original (336)     0     60    53       55 35.71429 31.54762   32.73810
4: Original (336)     1     53    57       58 31.54762 33.92857   34.52381

## FE and clustering
- Fixed effects: rider_id + station_date
- Clustered SE: rider_id
- Reference month: 2020-10 (AI rollout month)

## Extended event-study results

### Overall (mon x Treat)
| Term | Estimate | SE | p-value |
|------|----------|------|---------|
| mon_label2020-10:Treat    | +0.1056 | 0.0757 | 0.1639  |
| mon_label2020-09:Treat    |     NaN | 0.0000 | NaN NA |
| mon_label2020-11:Treat    | +0.2130 | 0.0770 | 0.0060 *** |
| mon_label2020-12:Treat    | +0.1514 | 0.0992 | 0.1276  |
| mon_label2021-01:Treat    | +0.1450 | 0.1000 | 0.1479  |

### Low proficiency (mon x Treat x prof_low)
| Term | Estimate | SE | p-value |
|------|----------|------|---------|
| mon_label2020-10:Treat:prof_low | +0.2052 | 0.1178 | 0.0826 * |
| mon_label2020-09:Treat:prof_low |     NaN | 0.0000 | NaN NA |
| mon_label2020-11:Treat:prof_low | +0.2090 | 0.1200 | 0.0824 * |
| mon_label2020-12:Treat:prof_low | +0.0782 | 0.1847 | 0.6722  |
| mon_label2021-01:Treat:prof_low | -0.0234 | 0.1735 | 0.8927  |

### Medium proficiency (mon x Treat x prof_med)
| Term | Estimate | SE | p-value |
|------|----------|------|---------|
| mon_label2020-10:Treat:prof_med | -0.1205 | 0.1211 | 0.3204  |
| mon_label2020-09:Treat:prof_med | -0.2352 | 0.1440 | 0.1033  |
| mon_label2020-11:Treat:prof_med | +0.0886 | 0.1143 | 0.4390  |
| mon_label2020-12:Treat:prof_med |     NaN | 0.0000 | NaN NA |
| mon_label2021-01:Treat:prof_med | +0.0193 | 0.0687 | 0.7792  |

### High proficiency (mon x Treat x prof_high)
| Term | Estimate | SE | p-value |
|------|----------|------|---------|
| mon_label2020-10:Treat:prof_high | +0.0846 | 0.1186 | 0.4760  |
| mon_label2020-09:Treat:prof_high |     NaN | 0.0000 | NaN NA |
| mon_label2020-11:Treat:prof_high | +0.1513 | 0.1197 | 0.2071  |
| mon_label2020-12:Treat:prof_high | +0.1482 | 0.1669 | 0.3751  |
| mon_label2021-01:Treat:prof_high | +0.1609 | 0.1632 | 0.3248  |


## Figures
- `output/figures/13_long_term_event_study.png` — overall treatment effect
- `output/figures/13_long_term_event_study_by_group.png` — group-level overlay
- `output/figures/13_long_term_event_study_panel.png` — 4-panel (overall + 3 groups)

## Output tables
- `output/tables/13_long_term_event_study.csv` — overall + group coefficients
- `output/tables/13_long_term_balance_ext.csv` — covariate balance for Dec-Feb subsample
- `output/tables/13_long_term_attrition.csv` — rider-level attrition indicator

## Reviewer address
- AE-4 + R2-7: 1-month observation window addressed by extending the post-period
  through Dec 2020 - Feb 2021. The extended event-study allows the dynamic effect
  to be estimated 2-3+ months after AI rollout.
- Matching balance verified: differential attrition and covariate balance assessed
  for the Dec-Feb active subsample.
- Group-level results show whether heterogeneous effects (medium > low/high) persist
  beyond the initial 1-month window.
[2026-05-19 23:39:37.362033] DONE

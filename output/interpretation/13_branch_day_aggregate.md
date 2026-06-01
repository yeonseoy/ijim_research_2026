# 13. Branch-Day Aggregate Waiting Time Analysis — Interpretation

**Addresses:** R1-4 ("add platform-level aggregate analyses")

## Approach

Shift-level 대기시간(`avg_waiting`)을 **전체 matched riders (treated + control) pooling** 하여 두 수준으로 집계:

1. **Day-level**: 날짜별 전체 평균 (30 pre-days vs 36 post-days)
2. **Station-day level**: 지점-날짜별 평균 (764 pre vs 902 post station-days)

DID가 아닌 **단순 before/after descriptive comparison**으로, "aggregate 추세가 rider-level DID (Table 7)와 방향적으로 일치하는지" 확인하는 보완적 증거.

## Key Results

### Day-level t-test (30 pre-days vs 36 post-days)

| Outcome | Pre mean | Post mean | Diff | % change | p-value |
|---------|----------|-----------|------|----------|---------|
| All orders | 15.31 | 14.92 | -0.40 | -2.6% | 0.104 |
| **Single-order** | **12.65** | **12.32** | **-0.34** | **-2.7%** | **0.043** |
| Stacked-order | 17.73 | 17.46 | -0.27 | -1.5% | 0.242 |

### Station-day level t-test (764 pre vs 902 post station-days)

| Outcome | Pre mean | Post mean | Diff | % change | p-value |
|---------|----------|-----------|------|----------|---------|
| All orders | 18.32 | 18.02 | -0.29 | -1.6% | 0.139 |
| **Single-order** | **15.90** | **15.38** | **-0.52** | **-3.3%** | **0.008** |
| Stacked-order | 19.99 | 19.97 | -0.03 | -0.1% | 0.894 |

Station-day level에서 single-order 대기시간 감소가 **더 강하게 유의** (p=0.008). Station 간 이질성이 반영된 더 보수적인 검정에서도 결과가 유지됨.

참고: Station-day level 평균(18.3초)이 day-level 평균(15.3초)보다 높은 이유는 소규모 station의 높은 대기시간이 day-level에서는 shift 수 가중으로 희석되지만, station-day level에서는 동일 가중치로 반영되기 때문.

### Weekly trend

- Weeks 0–2 (직후): 대기시간 감소 (all types)
- Weeks 3–4: 대기시간 다시 상승하여 pre-AI 수준에 근접
- 이는 초기 개선 후 점진적 reversion을 시사 → 단기 효과 vs 장기 지속성 논의 필요

### Rider-level Table 7과의 비교

| | Table 7 (rider-level DID) | Day-level t-test | Station-day t-test |
|---|---|---|---|
| All | -0.025 (NS) | -0.40 (NS) | -0.29 (NS) |
| Single | **-0.184** (p=0.03) | **-0.34** (p=0.04) | **-0.52** (p=0.008) |
| Stacked | +0.084 (NS) | -0.27 (NS) | -0.03 (NS) |

→ **Single-order**: 세 수준 모두 유의한 감소. 방향 및 유의성 일관.
→ Stacked-order: 세 수준 모두 NS. Rider-level에서는 미미한 증가, aggregate에서는 미미한 감소 — 실질적 차이 없음.

## Interpretation for manuscript

1. **"Aggregate waiting time trends — at both the daily and station-day level — are directionally consistent with the rider-level estimates."** — 특히 single-order는 모든 집계 수준에서 유의한 감소.
2. **Station-day level이 더 robust한 증거** — station 간 이질성을 반영한 더 보수적인 검정에서 single-order p=0.008로 오히려 강화됨. 이는 single-order 대기시간 감소가 특정 station에 국한되지 않고 광범위한 패턴임을 시사.
3. **Aggregate ≠ causal** — pooled before/after에는 시간 trend, 수요/공급 변동 등 혼재. 인과적 주장은 rider-level DID에 한정.
4. **단기 효과** — weekly trend에서 weeks 0-2 개선 후 weeks 3-4 reversion은 학습 효과 또는 계절 변동 가능성. 장기 분석(Dec-Feb 데이터)에서 추가 확인 필요.
5. **Caveat**: 여전히 matched sample(336 riders) 내에서의 aggregate이며, 전체 플랫폼 라이더를 포함하지 않음.

## Output files

- `output/tables/13_day_level_descriptives.csv`
- `output/tables/13_station_day_descriptives.csv`
- `output/tables/13_aggregate_ttests.csv` — day-level + station-day level 결과 통합
- `output/tables/13_weekly_aggregate_means.csv`
- `output/figures/13_daily_aggregate_waiting.png`
- `output/figures/13_daily_aggregate_single_vs_stacked.png`
- `output/figures/13_weekly_waiting_by_type.png`

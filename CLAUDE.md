# IJIM Research 2026 — OMC Ralph Workspace

## Goal

JJIM-D-25-02826 (*Does AI Benefit All Platform Stakeholders?*) major revision package by **2026-05-30**.

## Read first

1. `docs/01_reviewer_comments_mapped.md` — 25 numbered reviewer comments + address strategy
2. `docs/02_revision_roadmap.md` — Phase 0–5 plan
3. `.omc/prd.json` — 21 user stories for Ralph
4. `.omc/progress.txt` — current state log

## Originals (DO NOT MODIFY)

- `Manuscript/Algorithmic task assignment_manuscript_final.docx`
- `Review/review.docx`
- `previous_resource/**` (R scripts + ISR_submitted ver_data.RData)
- `data/raw/**` (csv files)

## Working folders (write here)

- `code/` — new R analysis scripts (`01_reproduce_results.R`, `02_event_study.R`, ...)
- `output/tables/`, `output/figures/`, `output/interpretation/` — analysis outputs
- `manuscript_revised/` — revised manuscript drafts (markdown then docx)
- `response/` — response letter
- `docs/` — planning + audit notes
- `.omc/` — Ralph state (prd.json, progress.txt)

## Reproduction starting point

Every new analysis starts from:

```r
load("previous_resource/ISR_submitted ver_data.RData")
# Use: data_day_matched1, data_shift_matched1
```

Long-term extension uses `data/raw/recommendation_data_busan_exclusive_dec_feb.csv`.

## OMC Ralph usage

```
/oh-my-claudecode:ralph "address all reviewer comments per .omc/prd.json"
```

Or short form: `/ralph "..."`.

Ralph reads `.omc/prd.json` and iterates story-by-story until all `passes: true`.

## Claims to AVOID (final pass)

- "formal mediation"
- "platform-wide consumer welfare"
- "AI promotes social equality"
- "low-skilled workers benefited the most" (as a blanket claim)
- "single-order waiting time improved" (as a headline result)

## Skill terminology (AE-1)

- "skill" → "proficiency" or "pre-AI performance" everywhere except an explicit definition footnote.

---

## Session log: 2026-05-17

### R1-2 "Clarify what is AI" — 완료된 작업

**핵심 전략**: 세 가지 dispatch 패러다임 구분 (Manual → Standard Automated → AI-Based Task Assignment)

개발자 인터뷰 기반 AI 시스템 핵심 특성:
1. **Learned objective function** — neural network trained on rider acceptance decisions (not distance minimization)
2. **Personalization** — rider-specific preference functions from individual acceptance history
3. **High-dimensional pattern recognition** — spatial + entity + contextual features, non-linear interactions

핵심 argument: "personalization이 heterogeneous treatment effect의 원천이다"
- Standard automated (uniform rule) → uniform effect 예측
- Personalized AI → concentrated gains for medium-proficiency 예측 (실제 결과와 일치)
- Inequality compression (Gini/Theil DID 감소)도 같은 논리

**반영된 파일:**
- `manuscript_revised/section_1_introduction.md` — AI 정의 확장 (3 properties + Section 3.1 forward ref)
- `manuscript_revised/section_2_related_literature.md` — Section 2.2에 testable prediction 추가
- `manuscript_revised/section_3_background.md` — 세 패러다임 비교 Table 1 + "Implications for heterogeneous effects"
- `manuscript_revised/section_5_results.md` — Section 5.3.1에 Figure A2 (group별 event-study) 참조 추가
- `manuscript_revised/section_6_discussion.md` — 6.1 "Why personalization — not mere automation" 소제목 신설
- `manuscript_revised/appendix.md` — Figure A2 신설 (group별 event-study), Figure 번호 재정렬 (A1~A8)
- `manuscript_revised/changelog.md` — 모든 변경사항 반영
- `response/response_letter_v1.md` — R1-2 응답 전면 교체 (3-paradigm + mechanism argument)

**새로 생성/실행된 분석:**
- `code/05_event_study.R` — Part B 추가: group별 event-study + pre-trend F-test
  - Low: F=2.19, p=0.075 (marginal); Med: F=0.48, p=0.751; High: F=1.20, p=0.315
  - Output: `output/tables/05_event_study_by_group.csv`, `05_event_study_pretrend_by_group.csv`
  - Figure: `output/figures/05_event_study_by_group.png`

### R1-3B Dose-response intensity — 진행 중

**새로 생성/실행된 분석:**
- `code/07b_dose_response_intensity.R` — rec_change 로그 기반 AI usage intensity 분석

**세 가지 intensity 변수:**
1. `daily_ai_share` — 일별 AI ON 분 / (total_labor × 60), time-varying rider-day
2. `ai_on_minutes` — 일별 AI ON 분(절대값), time-varying rider-day
3. `rider_avg_share` — post-AI 기간 평균 AI ON 비율, rider-level time-invariant

**결과 요약:**
- Collinearity 문제: AI usage는 post-AI treated에서만 >0이므로 `After×Treat×intensity` 삼중교호항이 `After×Treat`와 공선적 → NaN 발생
- DDD (daily_share × group): Low +0.663** (p=0.004), Med +0.541* (p=0.016), High NaN
- DDD (rider_avg_share × group): Low +0.760* (p=0.023), Med -0.191 (NS), High -0.440 (NS)
- 해석: Low-proficiency에서 AI를 더 많이 활용할수록 생산성 개선 가능성 시사, 단 역인과 caveat 필수
- Output: `output/tables/07b_dose_response_intensity.csv`, `07b_intensity_descriptives.csv`
- Figures: `output/figures/07b_dose_response_intensity.png`, `07b_dose_response_by_group.png`

**AI usage intensity: Group별 descriptive stats + 유의성 검정 (matched sample, 168 treated riders)**

Rider-day level (N=3,800):
| Group | Rider-days | mean share | mean minutes | % Zero |
|-------|------------|------------|--------------|--------|
| Low   | 1,206      | 0.091      | 36.7         | 51.5%  |
| Med   | 1,367      | 0.091      | 45.6         | 50.3%  |
| High  | 1,227      | 0.096      | 38.6         | 56.8%  |

Rider level (N=168):
| Group | n  | mean share | mean minutes | % days AI ON |
|-------|----|------------|--------------|--------------|
| Low   | 57 | 0.133      | 41.8         | 55.9%        |
| Med   | 58 | 0.116      | 51.8         | 51.8%        |
| High  | 53 | 0.112      | 42.8         | 43.9%        |

Group 차이 검정 결과:
- Rider-day KW: daily_ai_share p=0.001, ai_on_minutes p=0.001 (유의)
- Pairwise (Bonferroni): **Low vs High 유의 (share p=0.011, min p=0.017), Med vs High 유의 (share p=0.002, min p=0.001), Low vs Med NS**
- Rider-level KW: mean_share p=0.034 (유의), mean_minutes p=0.087 (NS), pct_days p=0.109 (NS)
- Rider-level pairwise: Low vs High p=0.035 (유의), 나머지 NS

**핵심 발견: High-proficiency가 AI를 유의하게 덜 사용. Low와 Med 간 차이 없음.**
→ Personalization argument와 일관: high는 자체 선택 전략이 이미 효율적 → AI 유인 낮음
→ ai_on_minutes는 extreme skewness (median=0, SD≫mean) → 회귀에서 NaN → 보고에 부적합. daily_ai_share와 rider_avg_share 위주로 보고 권장.

Output:
- `output/tables/07b_intensity_descriptives_by_group.csv`
- `output/tables/07b_intensity_rider_level_descriptives.csv`
- `output/tables/07b_intensity_group_tests.csv`

**TODO (이전 세션에서 이월):**
- [ ] 07b 결과를 본문 Section 5.3.5에 supplementary로 반영 (collinearity caveat + treated-post sub-sample 분석 고려)
- [ ] response_letter_v1.md R1-3B 응답에 rec_change 기반 intensity 결과 추가
- [ ] intensity descriptive stats를 Section 3 또는 5에서 "high-proficiency riders use AI less" 서술적 증거로 언급
- [ ] `code/05_event_study.R`의 setwd 경로 — 현재 yeonseo.kim으로 수정됨 (원래 gujaeseo). 다른 code 파일들도 필요시 경로 확인 필요
- [ ] Figure 번호 변경(A2 신설로 인한 번호 밀림)이 본문 Section 5 내 다른 Figure 참조와 일치하는지 확인
- [ ] docx 변환은 md 확정 후 일괄 수행 예정

---

## Session log: 2026-05-19 ~ 05-20

### R1-4 Branch-Day Aggregate Waiting Time — 완료

**Reviewer 요청**: "consumer-side estimation appears attached to matched rider sample... add platform-level aggregate analyses"

**분석 접근**: 전체 matched riders (treated + control) pooling → day-level 및 station-day level before/after descriptive comparison. DID가 아닌 단순 전후 비교로, rider-level Table 7과의 방향 일치를 확인하는 보완적 증거.

**결과 (Day-level t-test, 30 pre-days vs 36 post-days):**
| Outcome | Pre | Post | Diff | p |
|---------|-----|------|------|---|
| All | 15.31 | 14.92 | -2.6% | 0.104 |
| **Single-order** | **12.65** | **12.32** | **-2.7%** | **0.043** |
| Stacked-order | 17.73 | 17.46 | -1.5% | 0.242 |

**결과 (Station-day level t-test, 764 pre vs 902 post):**
| Outcome | Pre | Post | Diff | p |
|---------|-----|------|------|---|
| All | 18.32 | 18.02 | -1.6% | 0.139 |
| **Single-order** | **15.90** | **15.38** | **-3.3%** | **0.008** |
| Stacked-order | 19.99 | 19.97 | -0.1% | 0.894 |

→ Single-order 대기시간이 day/station-day/rider-level(Table 7) 모든 수준에서 유의하게 감소. 방향 일관.

**생성/수정된 파일:**
- `code/13_branch_day_aggregate.R` — 분석 스크립트
- `output/tables/13_aggregate_ttests.csv` — day + station-day level t-test 통합
- `output/tables/13_day_level_descriptives.csv`, `13_station_day_descriptives.csv`, `13_weekly_aggregate_means.csv`
- `output/figures/13_daily_aggregate_waiting.png`, `13_daily_aggregate_single_vs_stacked.png`, `13_weekly_waiting_by_type.png`
- `output/interpretation/13_branch_day_aggregate.md`

### 08 Stable Workers — 출력 보강

`output/tables/08_stable_workers.csv`에 estimate만 있던 것을 **estimate, std_error, p_value, N, fe** 추가.

| Spec | Estimate | SE | p | N |
|------|----------|------|---|-------|
| DID full | +0.141 | 0.047 | 0.003*** | 14,102 |
| DID stable | +0.164 | 0.047 | 0.001*** | 13,250 |
| DDD med full | +0.249 | 0.066 | <0.001*** | 14,102 |
| DDD med stable | +0.282 | 0.068 | <0.001*** | 13,250 |

FE: rider_id + station_date, cluster: rider_id (main spec과 동일).

**수정된 파일:**
- `code/08_stable_workers.R` — setwd 경로 수정 + 출력 보강
- `output/tables/08_stable_workers.csv`
- `output/interpretation/08_stable_workers.md`

### 13b Long-Term Extension — 그룹별 event-study + 매칭 균형 검증 추가

기존 overall treatment effect만 있던 long-term event-study에 **Low/Medium/High 그룹별 DDD** 및 **Dec-Feb 기간 매칭 균형 검증** 추가.

**Dec-Feb 데이터**: Google Drive에서 다운로드 → `data/raw/recommendation_data_busan_exclusive_dec_feb.csv` (2.6GB)

**Differential attrition**:
- Treated 89.9% 잔류 vs Control 82.7% (Chi-sq p=0.057, marginal)
- Low proficiency control에서 이탈 가장 큼 (71.7% vs Low treated 87.7%)

**Covariate balance (Dec-Feb active 290명)**:
- |SMD| > 0.1인 공변량: 7/11개 (원래 매칭 시 3/11개)
- tenure (SMD=-0.25, p=0.034), avg_waiting (SMD=+0.19, p=0.100) 불균형

**Overall long-term event-study (full 336 riders)**:
| Month | Estimate | p |
|-------|----------|---|
| 2020-11 | +0.213 | 0.006*** |
| 2020-12 | +0.151 | 0.128 |
| 2021-01 | +0.145 | 0.148 |

**생성/수정된 파일:**
- `code/13b_long_term_full.R` — setwd 수정, 그룹별 DDD + balance check + 해석 문서 보강
- `output/tables/13_long_term_event_study.csv` — overall + group 통합
- `output/tables/13_long_term_balance_ext.csv`, `13_long_term_attrition.csv`
- `output/figures/13_long_term_event_study.png`, `13_long_term_event_study_by_group.png`, `13_long_term_event_study_panel.png`
- `output/interpretation/13_long_term_extension.md`

### 13c Long-Term Stable Subsample — 신규

Differential attrition 대응: pre-AI + post-AI 1-month + Dec-Feb **모든 기간에 활동한 290명**만으로 event-study 재추정.

**Overall (stable vs full 비교)**:
| Month | Full (13b) | Stable (13c) |
|-------|-----------|-------------|
| 2020-11 | +0.213 (p=0.006) | **+0.274 (p=0.001)** |
| 2020-12 | +0.151 (p=0.128) | +0.201 (p=0.052*) |
| 2021-01 | +0.145 (p=0.148) | +0.193 (p=0.064*) |

→ Stable subsample에서 point estimate 더 크고, 12월·1월도 marginal significance.

**Group-level (stable)**:
| Group | Oct | Nov | Dec | Jan |
|-------|-----|-----|-----|-----|
| **Low** | +0.317** | **+0.375*** | +0.210 | +0.106 |
| **Medium** | +0.124 | **+0.314** | +0.238 | +0.256 |
| High | +0.119 | +0.204 | +0.190 | +0.202 |

**Balance**: tenure (SMD=-0.25, p=0.034) 여전히 불균형 — caveat 필수.

**생성된 파일:**
- `code/13c_long_term_stable.R`
- `output/tables/13c_stable_event_study.csv`, `13c_stable_balance.csv`, `13c_full_vs_stable_comparison.csv`
- `output/figures/13c_stable_event_study.png`, `13c_stable_event_study_by_group.png`, `13c_stable_event_study_panel.png`
- `output/interpretation/13c_long_term_stable.md`

**TODO (다음 세션):**
- [ ] 13_branch_day_aggregate 결과를 본문 Section 5.2 + response letter R1-4에 반영
- [ ] 13b/13c long-term 결과를 본문 Section 5.3 + appendix + response letter AE-4/R2-7에 반영
- [ ] 13c balance check caveat (tenure 불균형)을 limitation에 명시
- [ ] NaN 문제 있는 DDD 결과에 대해 그룹별 subsample 별도 회귀 검토
- [ ] 07b 결과 본문 반영 (이전 세션 이월)
- [ ] docx 변환은 md 확정 후 일괄 수행 예정

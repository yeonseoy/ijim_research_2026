# R1-1 Novelty Positioning 논의 정리 (2026-05-10)

## 리뷰어 코멘트
> The paper currently reads as "AI improves matching and thus productivity"... what makes this paper different from other platform/operational settings.

---

## 핵심 전략: Augmentation vs. Assignment 대비

### 기존 문헌 (AI Augmentation)
- AI가 worker의 task execution을 *보조*하는 세팅
- 숙련자의 암묵지를 코드화 → 모든 worker에게 동일한 도구 제공
- **일관된 패턴: low-skilled가 가장 큰 이득, 생산성 분포 압축**

| 연구 | 컨텍스트 | Low-skilled 효과 | High-skilled 효과 |
|------|---------|-----------------|-------------------|
| Brynjolfsson et al. (2025) | 고객 서비스 | **+34%** | 미미/일부 하락 |
| Noy & Zhang (2023) | 전문 글쓰기 | 가장 큰 이득 | 작은 이득 |
| Dell'Acqua et al. (2023) | 경영 컨설팅 | **+43%** | +17% |
| Kanazawa et al. (2025) | 택시 | **+7%**, 격차 14%↓ | 미미 |
| Peng et al. (2023) | 소프트웨어 개발 | 가장 큰 이득 | 작은 이득 |

### 본 연구 (AI Assignment)
- AI가 task execution을 보조하는 게 아니라 **task allocation 자체를 결정**
- 라이더 선택권 없는 자동 배정 (cf. ride-hailing은 수락/거절 재량 있음)
- Assignment 이후 downstream execution (stacking, sequencing, routing)은 라이더 재량
- **결과: medium-proficiency가 최대 수혜** (low가 아님)

### 왜 패턴이 다른가
```
Augmentation: AI encodes expert knowledge → distributes to all → low benefits most
Assignment:   AI reallocates tasks → requires execution capability → medium benefits most
```
- Low: 좋은 주문을 받지만 실행 역량 부족 → 시간 더 투입으로 보상 → 생산성(orders/hour) 불변
- Medium: selection bottleneck 해소 + 실행 역량 충분 → 생산성 +5.4%
- High: 이미 ceiling → 변화 없음

---

## Ride-hailing 문헌의 위치 (Augmentation vs. Assignment 스펙트럼)

| 연구 | 컨텍스트 | AI 역할 | 분류 |
|------|---------|---------|------|
| Kanazawa et al. (2025) | 택시 | 수요 예측 경로 추천, 운전자 선택 | Augmentation |
| Knight et al. (2024) | 식료품 배달 | AI 피킹 가이드 | Augmentation |
| Cook et al. (2021) | Uber | 매칭 있으나 수락/거절 재량 | Hybrid |
| **본 연구** | 음식배달 | 라이더 선택권 없는 자동 배정 | **Assignment** |

---

## 세 가지 시사점 (IJIM 독자 대상으로 조정)

### 1. Theoretical contribution
기존 AI-worker 문헌의 "low-skilled 최대 수혜" 패턴은 augmentation 세팅에서 성립.
AI가 assignment를 담당하는 세팅에서는 downstream execution capability에 의해 gain 분배가 조건지어지며, medium-proficiency worker가 최대 수혜자가 된다.

### 2. Empirical contribution: 전략적 행태 + multi-stakeholder tension
- AI assignment → 라이더가 더 많은 주문 → 전략적으로 합배송(stacking) 증가
- 라이더 생산성 ↑ 그러나 개별 고객 대기시간 ↑ 또는 불변
- Worker의 strategic adaptation이 AI의 customer-side 효과를 변형
- **한 stakeholder side의 AI 최적화가 다른 side의 outcome을 보장하지 않음**

### 3. Practical contribution
- 플랫폼은 AI 도입 시 전체 task chain에서 binding constraint 위치를 고려해야
- Assignment AI만으로는 부분적 가치 창출에 그칠 수 있음
- Downstream execution 단계의 보완적 개입이 multi-sided value 실현의 조건이 될 수 있음
- 주의: "모든 단계에 AI를 넣어야 한다"는 prescriptive 주장은 over-claim → "future research" 수준으로 제한

---

## IJIM 맞춤 framing 키워드
- Algorithmic management의 unintended consequences (Kellogg et al. 2020, Möhlmann et al. 2021)
- AI value distribution across platform stakeholders
- Digital platform의 multi-sided complexity — 양면 가치 전달의 비자동성

---

## 다음 단계 (미결)
- [ ] Introduction contribution paragraph 초안 작성
- [ ] Literature review에 augmentation vs. assignment 구분 삽입 (competing views 구조와 통합)
- [ ] Kanazawa et al. (2025)을 핵심 비교 논문으로 추가 인용 검토
- [ ] Practical contribution에서 over-claim 방지 표현 확정

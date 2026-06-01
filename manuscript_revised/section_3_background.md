# Section 3. Background and Data (Revised)

> 변경 매핑: R1-2, AE-3 (changelog.md 참고)

---

## 3.1 Platform overview and the order-assignment AI system

We collaborated with a major food delivery platform in Korea. The platform receives delivery requests from multiple food-ordering platforms and dispatches them to a network of more than 42,200 gig workers across over 500 regional management branches, serving 67,000 restaurants nationwide. As in many food delivery contexts, riders complete either single-order deliveries or *stacked* deliveries — multiple orders within a continuous trip, which we refer to as a "stack." Single deliveries minimize per-customer waiting; stacked deliveries reduce per-rider idle time and can raise rider earnings but typically prolong customer waiting time for individual orders within the stack.

Prior to October 26, 2020, the platform's default order-assignment mechanism in Busan was **manual broadcast dispatch**: each new customer order was broadcast to nearby riders, and the first rider to accept the order received the assignment. Under this scheme, riders had to evaluate, within seconds, several factors simultaneously — current location relative to pick-up and drop-off points, expected fees, time constraints, and how the new order would integrate with in-progress orders within the existing stack. Less-experienced riders were known to miss high-value or well-fitting orders under this regime, whereas more-experienced riders developed heuristics that conferred order-selection advantages.

On October 26, 2020, the platform deployed an **order-assignment AI system** in Busan. The system replaced the broadcast-and-accept loop with automated one-to-one assignment between an incoming order and a candidate rider on the basis of a real-time match-quality score. To clarify what makes this system "AI-driven" rather than a conventional automation of the type many platforms have long employed, we distinguish among three dispatch paradigms: **[R1-2]**

**Standard automated dispatch** — widely adopted across delivery and ride-hailing platforms — assigns orders by minimizing a *pre-specified, engineer-defined cost function*, typically physical distance or estimated time of arrival (ETA). Such systems apply uniform assignment rules: given identical logistical conditions, any two riders receive the same assignment regardless of individual behavioral history. The objective function is fixed and does not adapt to individual riders' decision patterns.

The **AI-based task-assignment system** introduced in our study setting departs from standard automated dispatch in three fundamental respects:

1. **Learned (rather than pre-specified) objective function.** The system employs a neural network trained on riders' historical acceptance decisions as the target variable. The optimization target is not "which assignment minimizes distance?" but "which order will this specific rider most likely accept, given the full situational context?" The objective function is *learned from behavioral data* rather than defined by engineers a priori.

2. **Personalization through revealed-preference learning.** Because the model trains on individual-level acceptance histories, it constructs rider-specific preference functions. The same order, in the same location, at the same time, may be assigned to different riders depending on their demonstrated preference patterns — in contrast to standard automated dispatch, which would assign to whichever rider satisfies the uniform rule (e.g., nearest rider).

3. **High-dimensional contextual pattern recognition.** The input feature space encompasses not only spatial variables (rider, store, and destination locations) but also entity-level characteristics (rider proficiency, store category, order type) and contextual state variables (the number of orders the rider currently holds, the directional trajectory of the rider's intended route, and other context visible to the rider at the moment of decision). The neural network captures non-linear interactions among these features — for instance, a rider's preference for a particular store type may depend on how many orders they currently hold — that cannot be expressed as closed-form assignment rules.

The model was periodically retrained and deployed through A/B testing cycles rather than updated in real time (no online learning). Because routing preferences in the study context exhibited limited temporal drift, the primary improvement pathway was feature enrichment rather than retraining frequency.

Table 1 summarizes the three paradigms.

| | Manual Broadcast Dispatch | Standard Automated Dispatch | AI-Based Task Assignment (this study) |
|---|---|---|---|
| Assignment mechanism | Broadcast; rider self-selects (FCFS) | System assigns via uniform rule | System assigns via personalized prediction |
| Objective function | None (rider discretion) | Pre-specified physical cost (distance, ETA) | Learned from rider acceptance behavior (neural network) |
| Personalization | None | None | Rider-specific preference functions |
| Information utilized | Order visibility to rider | Measurable logistics variables | Logistics + rider context + entity characteristics (high-dimensional) |

**Implications for heterogeneous effects.** The personalization property has a direct empirical implication. A standard automated dispatch system applying uniform rules would be expected to produce relatively *uniform* productivity effects across riders. In contrast, a system that personalizes assignments based on individual behavioral history can differentially relieve binding constraints that vary across proficiency levels. We return to this mechanism in Section 6.

Three points about the system's design objective merit emphasis. First, the system was designed to improve match quality between orders and riders, not to address inequality among riders. **[AE-3]** Second, the system optimizes only the order-to-rider match — the *first* stage of a multi-stage workflow that also includes stacking, pickup and drop-off sequencing, and routing. The AI does not direct or optimize these downstream stages. Third, riders are not required to use AI mode: they can switch it on or off in the rider app at any time. This adoption-decision element introduces the endogeneity that our matched DID/DDD design is built to address.

## 3.2 Data and variables

Our empirical analysis uses an order-level dataset covering one month before and one month after the AI rollout in Busan. The dataset records, for each completed delivery: an anonymized rider identifier, the rider's regional management branch, timestamps for each delivery step (order placement, assignment, pickup, drop-off), service fees, and the assignment mode (AI versus manual). The observation window contains more than 800,000 orders from over 900 riders. We retain riders who joined the platform before the observation window and were active in both periods, yielding 581 candidate riders, which we then propensity-score-match to obtain the 336-rider analytic sample (Section 4).

For the extension analysis in Section 5.3, we additionally use Busan-exclusive Dec 2020 – Feb 2021 order data, which provide approximately three additional months of post-AI activity. Of the 336 riders in the main matched sample, 290 (86%) remain active in this extension window, allowing us to assess whether the productivity effects persist beyond the original one-month post-AI horizon. **[AE-4, R2-7]**

We work at three levels of aggregation: order-level, *stack*-level (where a stack is the set of orders the rider handles within a continuous trip), and *day*-level. Our key dependent variable, **daily productivity**, is defined as completed orders divided by total daily working time, where total daily working time is the sum of working duration and between-stack idle duration. This definition captures a rider's joint ability to (i) complete more orders per stack and (ii) reduce idle time between stacks — both of which are channels through which order-assignment AI can affect productivity.

We classify riders by **pre-AI proficiency**, defined as their average daily productivity over the 30-day pre-AI window. **[AE-1]** Throughout the manuscript, we use the term *proficiency* rather than *skill* to make explicit that the classification reflects pre-treatment performance under the manual broadcast regime rather than a fixed worker trait.¹ Riders are partitioned into terciles based on this measure: low-proficiency (n = 110, mean 3.56 orders/hour), medium-proficiency (n = 113, mean 4.59), and high-proficiency (n = 113, mean 5.91). These pre-AI fixed groupings serve as interaction variables in our DDD specification.

> ¹ Proficiency is operationalized as the rider's average orders/hour during 2020-09-26 to 2020-10-25 under the manual broadcast system. The classification is fixed at the rider level and does not vary over the post-AI period.

## 3.3 Treatment and control

Our treatment indicator equals 1 if the rider ever completes an order assigned by the AI system within the observation window, and 0 otherwise. This binary measure is supplemented in robustness checks by a continuous AI-intensity measure — the daily share of AI-assigned orders (Section 5.3.5). Riders are observed in both pre-AI and post-AI periods, with the After indicator equal to 1 for observations on or after October 26, 2020. The propensity-score matching procedure described next yields the analytic sample of 336 matched riders that supports all main analyses.

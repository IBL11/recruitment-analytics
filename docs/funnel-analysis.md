# Funnel & Drop-off Analysis (Day 3)

**Prepared by:** N. L. Indumini Bhagya
**Queries:** `sql/05_funnel_analysis.sql` (query numbers B1–B12 are shown in brackets)
**Result files:** `reports/sql_outputs/B1_…csv` to `B12b_…csv`
**Definitions:** `docs/kpi-definitions.md` · **As-of date:** 2026-12-15

---

## Key messages for management

1. **Only 8.4% of applications end in a hire**: 135 of 1,600 [B2].
2. **Two steps cause most of the loss:** Shortlisted → Interview Scheduled (349 applications lost) and Interview Attended → Selected (297 lost, the weakest conversion at 52.4%) [B3].
3. **Most "lost" applications were not rejected. They are stuck.** At these two steps, 60–65% of the lost applications are still open and waiting [B6]. Across the whole pipeline, **880 applications are still active, and 705 of them (80%) have had no update for more than 30 days** [B12].
4. **The process is fast, but vacancies are slow.** Each stage move takes about 3 days and time to hire is a median of 24 days [B9, B10]. Yet filled vacancies took a median of **148 days** against an average target of **42 days**, and only 6 of 29 met their target [B11]. The delay comes from **too few candidates reaching the end**, not from slow steps.

---

## 1. Overall funnel [B2, B4]

| Stage | Applications | Step conversion | Drop-off | % of applied |
|---|---|---|---|---|
| Applied | 1,600 | – | – | 100.0% |
| Screened | 1,475 | 92.2% | 7.8% | 92.2% |
| Contacted | 1,358 | 92.1% | 7.9% | 84.9% |
| Shortlisted | 1,096 | 80.7% | 19.3% | 68.5% |
| Interview Scheduled | 747 | 68.2% | **31.8%** | 46.7% |
| Interview Attended | 624 | 83.5% | 16.5% | 39.0% |
| Selected | 327 | 52.4% | **47.6%** | 20.4% |
| Offer Accepted | 226 | 69.1% | 30.9% | 14.1% |
| Joined | 135 | 59.7% | 40.3% | 8.4% |

All rates match the baselines in `kpi-definitions.md`. The KPI "Shortlist conversion" (Shortlisted ÷ Screened) is **74.3%**. The 80.7% step rate in the table uses Contacted as the denominator.

**Interview attendance [B5]:** 624 attended out of 671 (attended + no show) = **93.0%**. In addition, 39 interviews were cancelled and 37 rescheduled (76 in total, 10% of scheduled interviews).

## 2. Where and why applications are lost [B3, B6, B7]

| Stopped at stage | Stopped here | Exited (rejected / withdrawn / no response) | Still waiting |
|---|---|---|---|
| Applied | 125 | 0 | 125 |
| Screened | 117 | 117 | 0 |
| Contacted | 262 | 103 | 159 |
| **Shortlisted** | **349** | 122 | **227** |
| Interview Scheduled | 123 | 123 | 0 |
| **Interview Attended** | **297** | 120 | **177** |
| Selected | 101 | 0 | 101 |
| Offer Accepted | 91 | 0 | 91 |

- **Exits are spread evenly** across stages (103–123 per stage). Of the 585 exits, Rejected makes up 63% (366), No Response 21% (121) and Withdrawn 17% (98) [B7].
- **No application exits after Selected.** The 192 applications at Selected or Offer Accepted are all still "waiting", so offer declines are not being recorded (KPI note A). Offer acceptance (69.1%) and joining rate (59.7%) therefore include pending cases.

## 3. Speed [B9–B11]

| Measure | Result |
|---|---|
| Time to move into each stage | Median **3 days** for every stage (average 2.6–3.2) |
| Time to hire (application → joined) | Median **24 days**, average 22.2, range 0–32 (135 hires). Excluding the 107 applications with squeezed dates (data quality issue #12): average 24.1, range 13–32 |
| Time to fill (Filled vacancies) | Median **148 days**, average 158.2. Average target is 42.2 days, and **only 6 of 29 met it.** |
| Vacancy ageing (Open / On Hold) | Median **359 days**. **26 of 36** have been open for more than 180 days. |

## 4. Stale pipeline [B12]

| Current stage | Active | Median idle days | Idle 30+ days | Idle 90+ days |
|---|---|---|---|---|
| Shortlisted | 227 | 140 | 188 | 140 |
| Interview Attended | 177 | 132 | 139 | 104 |
| Contacted | 159 | 121 | 132 | 97 |
| Applied | 125 | 140 | 102 | 78 |
| Selected | 101 | 89 | 76 | 50 |
| Offer Accepted | 91 | 132 | 68 | 55 |
| **Total** | **880** | | **705 (80%)** | **524 (60%)** |

These applications are most likely **closed in reality but never updated**, or **forgotten**. Either way, the pipeline looks bigger than it really is, and conversion rates look lower than they are.

## 5. Funnel by industry [B8]

| Industry | Applications | Interview → Selected | Placement conversion |
|---|---|---|---|
| BPO & Customer Service | 192 | 55.1% | **12.0%** |
| Engineering | 186 | 58.4% | 10.2% |
| Finance & Banking | 92 | 57.9% | 9.8% |
| Information Technology | 318 | 50.7% | 9.4% |
| Hospitality | 189 | 50.8% | 6.9% |
| Logistics | 265 | 46.3% | 6.8% |
| Manufacturing | 193 | 56.9% | 6.7% |
| Retail | 165 | 47.6% | **6.1%** |

BPO converts **twice as well** as Retail. Logistics and Retail also have the weakest interview-to-selection rates. Every industry has 92+ applications, so there are no low-sample groups.

## 6. Draft recommendations (to be finalised on Day 6)

| # | Recommendation | Evidence |
|---|---|---|
| 1 | Set a **pipeline hygiene rule**: any application idle for 30 days is followed up, or auto-closed with a reason | 705 of 880 active applications idle 30+ days |
| 2 | Set an **interview decision deadline** with clients (e.g. feedback within 5 working days) | 177 applications are stuck after the interview, with a median of 132 idle days |
| 3 | Set a **shortlist-to-interview SLA**, so shortlisted candidates are scheduled within a fixed time | 227 shortlisted applications are waiting, with a median of 140 idle days |
| 4 | **Record offer declines and no-joins** with a reason | No exits are recorded after Selected, so offer loss cannot be measured |
| 5 | **Review the 26 vacancies open for more than 180 days** with clients: re-scope, re-price or close them | Median vacancy age is 359 days |
| 6 | Improve **pre-interview screening for Retail and Logistics** roles | Interview-to-selection rate is 46–48%, against 55–58% for the best industries |

## Limitations

- The data is synthetic training data, and "still waiting" may partly reflect missing status updates rather than real delays.
- Offer acceptance and joining rates include pending applications (KPI note A).
- These queries were tested against the cleaned CSVs in a local SQL engine. The results match the Python reference and the KPI baselines.


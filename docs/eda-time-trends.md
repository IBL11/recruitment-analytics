# EDA: Time to Hire, Time to Fill and Monthly Trends (Day 4)

**Prepared by:** N. L. Indumini Bhagya
**Notebook:** `python/02_eda_time_and_trends.ipynb` · **Charts:** `reports/figures/01–08`
**As-of date:** 2026-12-15

---

## Key messages for management

1. **Hiring a candidate is quick and predictable:** a median of **24 days**, with most hires joining in 19–28 days. Speed is the **same for every industry, employment type, work mode, source and recruiter** (no significant difference).
2. **Vacancies are slow:** a median of **148 days** to fill against a target of 41, and only **6 of 29** met target. **26 of 36** open vacancies are older than 180 days.
3. **Volume grew 12×, but conversion did not:** applications rose from 12.5 to 153 a month, while the hire rate per quarter stayed between 4% and 14%.
4. **Over half of every quarter's applications are still "active",** including applications from 2025. This points to applications not being closed, not to a recent backlog.
5. **Salary expectation does not affect hiring.** 60% of candidates ask for more than the vacancy's maximum, but they are hired at the same rate as everyone else. The Day 2 idea to screen on salary is **not supported**.
6. **New data issue:** stage dates for 107 applications were squeezed onto the extract date (15 Dec 2026). They are excluded from all time measures.

## 1. Data check: squeezed dates (chart 01)

- **481 stage events (5.9%)** are dated 15 Dec 2026, about 13× a normal day (median 37). **All 347 zero-day stage moves** fall on that date.
- This affects **107 applications, including 16 hires.** These are excluded from duration measures. Counts and conversion rates are not affected.
- Effect on the Day 3 time to hire: the median stays at 24 days, but the **average rises from 22.2 to 24.1 days** and the minimum from 0 to 13 days.

## 2. Time to hire (charts 02–03)

| Measure | Result |
|---|---|
| Hires with clean dates | 119 |
| Median / average | **24 / 24.1 days** |
| Range | 13–32 days |

| Part of the journey | Average days | Share |
|---|---|---|
| Applied → Shortlisted | **9.0** | **38%** |
| Shortlisted → Interview attended | 5.9 | 25% |
| Interview attended → Selected | 2.9 | 12% |
| Selected → Joined | 6.2 | 26% |

**Differences between groups (Kruskal-Wallis):** industry p = 0.62, employment type p = 0.32, work mode p = 0.54, source p = 0.42, recruiter p = 0.39. **None are significant**, and group medians are all between 22 and 26 days.

## 3. Time to fill and vacancy ageing (charts 04–05)

- Median time to fill is **148 days** against a median target of 41. The spread is very wide (19–403 days). Only **6 of 29** filled vacancies met their target.
- Time to fill is **not linked** to the number of applications received (Spearman −0.06) or positions requested (−0.20).
- **Permanent** roles: median 79 days, compared with Contract 186 and Fixed-term 200. These are small groups (7–12 vacancies), so this is a lead to check, not a proven result.
- **26 of 36** open or on-hold vacancies are older than 180 days (median 359).

## 4. Monthly trends (charts 06–07)

- Applications grew **12×**, from an average of 12.5 a month (first 6 months) to 153 a month (last 6 months). Hires grew more slowly.
- December 2026 is a part month (1–15 Dec), and its 26 hires include 19 dated on 15 Dec.

| Application quarter | Applications | Hired | Exited | Still active |
|---|---|---|---|---|
| 2025 Q2 | 39 | 12.8% | 35.9% | 51.3% |
| 2025 Q3 | 81 | 4.9% | 35.8% | 59.3% |
| 2025 Q4 | 124 | 13.7% | 35.5% | 50.8% |
| 2026 Q1 | 161 | 4.3% | 41.0% | 54.7% |
| 2026 Q2 | 268 | 9.0% | 30.6% | 60.4% |
| 2026 Q3 | 383 | 9.4% | 35.8% | 54.8% |
| 2026 Q4 | 535 | 7.9% | 38.9% | 53.3% |

(2025 Q1 has only 9 applications and is left out.)

## 5. Salary expectation vs hiring (chart 08)

This tests the Day 2 early finding (60% expect a salary above range).

| Salary expectation | Applications | Hire rate | Offer acceptance (of selected) |
|---|---|---|---|
| Below range | 367 | 6.8% | 64.4% |
| Within range | 268 | 9.7% | 70.0% |
| Above by up to 20% | 161 | 9.9% | 82.9% |
| Above by 20–50% | 222 | 10.8% | 68.0% |
| Above by over 50% | 582 | 7.6% | 67.9% |

- Candidates above range ask for a median of **68% more** than the maximum.
- The differences are **not significant**: hire rate p = 0.35, offer acceptance p = 0.61 (chi-square).
- Every hire's agreed salary is inside the vacancy range (Day 2 check), so high askers still joined at the offered salary.
- **Conclusion:** the stated expectation is not a reliable signal. Filtering on it would remove people who go on to be hired.

## 6. Draft recommendations (to be finalised on Day 6)

| # | Recommendation | Evidence |
|---|---|---|
| 1 | Close or follow up stale applications automatically (e.g. after 30 days with no update), and require a close reason | 51–60% of every quarter is still "active", even after a year |
| 2 | Speed up early screening, e.g. same-week screening or a CV-score cut-off | Applied → Shortlisted is the longest part (9 days, 38%) |
| 3 | Review the 26 vacancies open for more than 180 days with clients | Median vacancy age is 359 days |
| 4 | Fix the data extract so stage dates are not cut off at the extract date | 481 events squeezed onto 15 Dec |
| 5 | Focus improvement on conversion, not speed | Speed is the same everywhere; volume grew 12× without a better hire rate |
| 6 | Do not filter candidates on salary expectation; use it in offer conversations instead | Hire rate is the same in every salary band (p = 0.35) |

## Limitations

- The data is synthetic.
- Durations exclude the 107 applications with squeezed dates.
- Time to fill groups are small (7–12 vacancies per employment type, 2–7 per industry).
- Application dates are not compared with vacancy dates (52% fall outside the vacancy window; data quality issue #1).

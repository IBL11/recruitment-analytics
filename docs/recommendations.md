# Recommendations for Management (Day 6)

**Prepared by:** N. L. Indumini Bhagya, with findings from both team members
**Sources:** `docs/insights-log.md`, `docs/funnel-analysis.md`, `docs/eda-time-trends.md`, Kaveesha's source, recruiter, interview and exit analysis
**Data:** 1,600 applications, 70 vacancies, 135 hires · as of 15 Dec 2026 · synthetic training data
**Chart for slides:** `reports/figures/12_recommendations_impact_effort.png`

---

## The problem in one paragraph

Gamage Recruiters hires **8.4%** of applicants (135 of 1,600). The process is **fast** when it moves (a median of 24 days from application to joining), but **most applications stop moving**. 880 applications are still "active" and **80% of them have had no update for over 30 days**. The two biggest losses come after shortlisting and after the interview, and most of those applications were **never rejected: they are simply waiting.** Vacancies therefore take a median of **148 days** to fill against a 42-day target. Fixing follow-up and decisions is worth more than speeding up the steps or changing sources.

## Summary

| # | Recommendation | Priority | Effort | Estimated impact |
|---|---|---|---|---|
| 1 | Clean up the stale pipeline and add a 30-day idle rule | Quick win | Low | Shows the true pipeline; enables #2 and #3 |
| 2 | Shortlist-to-interview scheduling SLA | Quick win | Low | ~20 extra hires, ~LKR 0.45M |
| 3 | Client interview decision deadline | Quick win | Low–Medium | ~19 extra hires, ~LKR 0.42M |
| 4 | Review the 26 vacancies open for more than 180 days | Quick win | Low | Recruiter time refocused on live demand |
| 5 | Ask shift, location and salary-fit questions at application | Quick win | Low | Up to ~100 fewer late drop-outs |
| 6 | Recruiter coaching and workload rebalancing | Next quarter | Medium | ~12 extra hires, ~LKR 0.26M |
| 7 | Structured interview scoring, starting with Retail and Logistics | Next quarter | Medium | More consistent selection decisions |
| 8 | Faster early screening | Next quarter | Medium | Time to hire from 24 to ~20 days |
| 9 | Test sources before moving budget | Next quarter | Low–Medium | Avoids spending on differences that may be noise |
| 10 | Record offer declines and no-joins with a reason | Foundation | Low | Makes offer loss measurable (91 unexplained) |
| 11 | Standard exit reason codes linked to each stage | Foundation | Low | Removes 30% contradictory reasons |
| 12 | Fix the data extract and client master data | Foundation | Low | Trustworthy dates and client reporting |

**Combined scenario for #2, #3 and #6: up to ~51 extra hires, or about LKR 1.1M in placement fees** (about +38% on today's LKR 2.98M). This is a scenario, not a forecast; see *How the impact was estimated*.

---

## Priority 1: Quick wins (next 30 days)

### 1. Clean up the stale pipeline and add a 30-day idle rule
- **Evidence:** 705 of 880 active applications (80%) have had no update for 30+ days, and 524 (60%) for 90+ days. In every application quarter, including 2025, 51–60% are still marked active.
- **Action:** Go through every application idle for 30+ days: move it forward or close it with a reason. Then add a rule that flags any application after 30 days without an update.
- **Impact:** The pipeline shows its real size, recruiters see who actually needs action, and conversion rates stop being understated. This is also the starting point for #2 and #3.
- **KPI to track:** % of active applications idle 30+ days (today **80.1%**, target **below 20%**).

### 2. Shortlist-to-interview scheduling SLA
- **Evidence:** Shortlisted → Interview Scheduled is the biggest loss (349 applications). Of these, **227 are still waiting**, with a median of 140 idle days. Only 122 were actually rejected.
- **Action:** Schedule every shortlisted candidate within **5 working days**, or close the application with a reason.
- **Impact:** If half of the 227 are scheduled and convert at today's rate (18.1% of scheduled interviews end in a hire), that is **~20 extra hires, about LKR 0.45M.**
- **KPI to track:** Interview scheduling rate (today **68.2%**) and days from shortlist to interview.

### 3. Client interview decision deadline
- **Evidence:** Interview Attended → Selected has the weakest conversion (52.4%). Of the 297 applications lost there, **177 are still waiting for a decision**, with a median of 132 idle days.
- **Action:** Agree with clients that feedback is due within **5 working days** after an interview, and send automatic reminders.
- **Impact:** If half of the 177 get a decision and convert at today's rate (21.6% of attended interviews end in a hire), that is **~19 extra hires, about LKR 0.42M.**
- **KPI to track:** Interview-to-selection rate (today **52.4%**) and days from interview to decision.

### 4. Review the 26 vacancies open for more than 180 days
- **Evidence:** 26 of 36 open or on-hold vacancies are older than 180 days, with a median age of 359 days. Only 6 of 29 filled vacancies met their target.
- **Action:** Review each one with the client: re-scope, re-price or close it.
- **Impact:** Recruiter time moves to vacancies that clients still need, and fill-rate reporting becomes accurate.
- **KPI to track:** Open over 180 days (today **26**) and median vacancy age (today **359 days**).

### 5. Ask shift, location and salary-fit questions at application
- **Evidence:** Shift, location and salary issues cause **36% of exits (208 of 585)**. "Shift unavailable" peaks after interviews are scheduled or attended, so interview slots are being used on candidates who cannot take the job.
- **Action:** Add three short fit questions to the application form and the first screening call.
- **Impact:** If half of these cases are caught at application, that is **up to ~100 fewer late drop-outs** and more interview slots for suitable candidates.
- **KPI to track:** Share of exits for shift, location or salary after the interview stage.
- **Note:** use salary as a *fit conversation*, not a filter (see *What not to do*).

## Priority 2: Bigger improvements (next quarter)

### 6. Recruiter coaching and workload rebalancing
- **Evidence:** Recruiter differences **are** statistically significant (p = 0.04). Recruiters 05 and 06 have join rates of 5.3% and 5.8%, against 12.1% for Recruiter 02. Recruiter 03 handles 24.7% of all applications with a 7.3% join rate.
- **Action:** Pair Recruiters 05 and 06 with Recruiters 02 and 04 for coaching on candidate matching, and move some of Recruiter 03's vacancies to recruiters with capacity.
- **Impact:** If Recruiters 05 and 06 reach the team average (8.4%), that is **~12 extra hires, about LKR 0.26M.**
- **KPI to track:** Join rate per recruiter, reviewed monthly with sample sizes.

### 7. Structured interview scoring, starting with Retail and Logistics
- **Evidence:** Interview scores do not predict selection (p = 0.34), and client feedback has no effect (p = 0.85). Candidates rated "Not Suitable" were selected 52% of the time. Retail and Logistics have the weakest interview-to-selection rates (46–48%, against 55–58% for the best industries).
- **Action:** Introduce a scoring guide with a minimum pass mark, and require a written reason when a "Not Suitable" candidate is selected. Pilot it on Retail and Logistics roles.
- **Impact:** More consistent, explainable selection decisions. Bringing Retail and Logistics up to the average adds only ~3 hires directly, so the main benefit is quality, not volume.
- **KPI to track:** Interview-to-selection rate for Retail and Logistics, and whether scores start to predict selection.

### 8. Faster early screening
- **Evidence:** Applied → Shortlisted is the longest part of the hiring journey: **9 of 24 days (38%)**. Time to hire is otherwise the same for every group.
- **Action:** Screen new applications in the same week, using the CV score to sort the queue.
- **Impact:** Halving this step would cut time to hire from **24 to about 20 days.**
- **KPI to track:** Days from application to shortlist.

### 9. Test sources before moving budget
- **Evidence:** Other Job Board (11.5%) and Employee Referral (10.2%) have the highest join rates, and JobPal brings the most applications (183) but converts at 7.1%. However, **source differences are not statistically significant (p = 0.72).**
- **Action:** Run a 3-month trial of more Other Job Board postings and a small referral bonus pilot, and track join rate by source with sample sizes before moving budget.
- **Impact:** Avoids moving money based on differences that may be random.
- **KPI to track:** Join rate and fee per application by source, each with its number of applications.

## Priority 3: Foundations (data and process)

### 10. Record offer declines and no-joins with a reason
- **Evidence:** No exits are recorded after Selected. 192 applications sit at Selected or Offer Accepted, including **91 who accepted an offer but have not joined**, many of them for 90+ days.
- **Action:** Add "Offer declined" and "Did not join" outcomes with reasons, and follow up the 91 straight away.
- **Impact:** Offer loss becomes measurable. Today, offer acceptance (69.1%) and joining rate (59.7%) include pending cases.
- **KPI to track:** Offer acceptance and joining rate with no pending cases.

### 11. Standard exit reason codes linked to each stage
- **Evidence:** **178 of 585 exit reasons (30%)** contradict the stage where they were recorded, e.g. "Failed interview" for candidates who never attended an interview.
- **Action:** Use a fixed list of reasons for each stage in the ATS, and block reasons that do not fit the stage.
- **KPI to track:** % of contradictory reasons (today **30%**, target **0%**).

### 12. Fix the data extract and client master data
- **Evidence:** 107 applications have stage dates cut off at the extract date (481 events on 15 Dec 2026, 13× a normal day). Client_ID and Client_Name do not match across vacancies.
- **Action:** Correct the extract so real stage dates are kept, and create a single client list with one name per ID.
- **KPI to track:** All data quality checks pass on the next extract (`data/cleaned/data_quality_checks.csv`).

---

## What not to do (the evidence says no)

| Idea | Why not |
|---|---|
| Filter out candidates who expect a high salary | Salary expectation does not affect hiring (p = 0.35) or offer acceptance (p = 0.61). Candidates asking 50%+ above range are still hired at 7.6%. |
| Move budget to the source with the most applications | Volume does not mean conversion, and source differences are not significant (p = 0.72). |
| Make speeding up the whole process the main goal | Speed is already the same across all industries, sources and recruiters. The loss comes from applications that stop moving. |

## How the impact was estimated

- **Average placement fee:** LKR 22,074 (LKR 2,980,000 ÷ 135 placements).
- **Conversion rates are today's actual rates:** 18.1% of scheduled interviews and 21.6% of attended interviews end in a hire, and the team average join rate is 8.4%.
- **Assumption:** half of the stuck applications can be moved forward. This is a planning assumption, not a measured fact.
- **These are scenarios, not forecasts.** The effects may overlap, so the combined figure is an upper estimate.
- **Limitations:** the data is synthetic; some "waiting" applications may already be closed in reality but not updated (which recommendation #1 will reveal); durations exclude the 107 applications with squeezed dates.

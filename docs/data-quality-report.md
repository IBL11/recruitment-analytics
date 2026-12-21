# Data Quality Report

**Project:** Recruitment Performance Analytics & Candidate Conversion Dashboard
**Prepared by:** N. L. Indumini Bhagya
**Stage:** Day 2 – Data profiling and cleaning
**Script:** `python/01_data_cleaning.py`
**Full check list:** `data/cleaned/data_quality_checks.csv`

---

## 1. Summary

The dataset is in good structural shape: no duplicate rows or IDs, no broken links between tables, and the stage history is complete and in the right order. However, several **business-logic inconsistencies** were found, mainly in dates and rejection reasons.

**Approach:** no rows were deleted. Removing them would cut the data by up to half and bias the results. Instead, each problem is **flagged** with a `Flag_` column so it can be filtered in SQL or Power BI, and its effect on the analysis is written down below.

## 2. Dataset overview

The data is synthetic training data. It covers 2025-01-01 to 2026-12-15, and all amounts are in LKR.

| Table | Rows | Grain (one row = …) |
|---|---|---|
| Candidates | 900 | one candidate |
| Vacancies | 70 | one vacancy (job order) from a client |
| Applications | 1,600 | one candidate applying to one vacancy |
| Stage_History | 8,173 | one stage event in an application |
| Interviews | 747 | one interview |
| Placements | 135 | one candidate who joined |

1,600 applications come from **748 unique candidates**, so one candidate can apply more than once.

**Relationships:** Applications → Candidates (Candidate_ID), Applications → Vacancies (Vacancy_ID), and Stage_History, Interviews and Placements → Applications (Application_ID).

## 3. Checks passed ✅

- No exact duplicate rows and no duplicate IDs in any table
- All foreign keys match (no orphan records)
- Every application has stage history, and every history starts with "Applied"
- Stage dates never go backwards, and the funnel order is always correct
- `Current_Stage` always equals the last stage in Stage_History
- City → District mapping is consistent
- Salary_Min ≤ Salary_Max for every vacancy
- Every "Joined" application has exactly one placement record, with the same candidate, vacancy and date
- Agreed salary is always inside the vacancy salary range
- Scores are within 0–100, there are no dates after the as-of date, and there are no extra spaces in text

## 4. Missing values (structural – not errors)

| Table.Column | Missing | Reason | Decision |
|---|---|---|---|
| Vacancies.Vacancy_Close_Date | 36 (51%) | All are Open or On Hold vacancies | Keep blank. Vacancy ageing uses the as-of date 2026-12-15. |
| Applications.Rejection_or_Withdrawal_Reason | 1,015 (63%) | Only exit stages (Rejected, Withdrawn, No Response) have a reason | Keep blank |
| Interviews.Interview_Score / Client_Feedback | 123 (16%) | All are No Show, Cancelled or Rescheduled | Keep blank. Never fill with 0 or the average. |

## 5. Issues found and decisions

| # | Issue | Rows | Flag column | Impact and how to handle |
|---|---|---|---|---|
| 1 | Application date is before the vacancy opened or after it closed | 826 of 1,600 (52%) | `Applications.Flag_Outside_Vacancy_Window` | Too many rows to remove. Use for funnel and source analysis, but **do not** link application timing to vacancy timing. Mention it as a limitation. |
| 2 | Rejection reason contradicts the stage (e.g. "Failed interview" but no interview attended; "Candidate withdrew" but status is Rejected) | 178 (11%) | `Applications.Flag_Reason_Stage_Conflict` | For reason analysis, show results with and without flagged rows. Treat `Current_Stage` as the source of truth. |
| 3 | Same candidate applied to the same vacancy twice (different dates and sources) | 15 pairs (30 rows) | `Applications.Flag_Reapplication` | Kept as genuine re-applications. Count "applications" and "unique candidates" separately. |
| 4 | Years of experience is impossible for the age band (e.g. age 20–24 with 15+ years) | 140 of 900 (16%) | `Candidates.Flag_Exp_Exceeds_Age` | Do not combine age and experience in insights |
| 5 | Students with more than 5 years of experience | 160 (18%) | `Candidates.Flag_Student_High_Exp` | As above; use experience with caution |
| 6 | Vacancy has more placements than positions requested | 11 of 70 | `Vacancies.Flag_Overfilled` | Cap fill rate at 100% in reporting, or explain it |
| 7 | Vacancy status "Filled" but no placement record | 6 of 70 | `Vacancies.Flag_Filled_No_Placement` | Possible status error. Report it as a process/data-entry issue. |
| 8 | Interview date is after the application's last update | 134 of 747 (18%) | `Interviews.Flag_Date_After_Last_Update` | Use Stage_History dates for all timing KPIs |
| 9 | Attended interview date differs from the "Interview Attended" stage date | 435 of 624 (70%) | `Interviews.Flag_Date_Mismatch_Attended_Stage` | As above |
| 10 | Interview score does not match client feedback (e.g. score 45 marked "Strong") | – | – | Score and feedback seem to be recorded independently. Analyse them separately. |
| 11 | `Client_ID` and `Client_Name` do not match: every Client_ID appears with 3–6 different names, and every name with several IDs | All 70 vacancies | – | Use **Client_ID** for any client analysis and do not show Client_Name. Found by Kaveesha (KPI note D); added after Day 2. |
| 12 | Stage dates squeezed onto the as-of date (15 Dec 2026): 481 events on that day (about 13× normal), and all 347 zero-day stage moves fall on it | 107 applications (16 hires) | – | Likely cut off at the extract date. Exclude these applications from duration measures (time to hire, time in stage); counts and conversion rates are not affected. Found on Day 4 (`python/02_eda_time_and_trends.ipynb`). |

## 6. Columns added during cleaning

**Applications**
- `Reached_<Stage>` (0/1) for every stage. Shows if the application **ever** reached that stage, taken from Stage_History. Use these for the funnel (as the KPI guide says), **not** `Current_Stage`.
- `Outcome_Group`: Hired / Offer Stage / Rejected / Withdrawn / No Response / In Progress
- `Salary_Alignment`: candidate expectation vs vacancy range (Below / Within / Above Range)
- `Application_Month`, `Days_In_Process`

**Vacancies:** `Is_Closed`, `Time_To_Fill_Days` (Filled only), `Met_Target_Fill`, `Vacancy_Age_Days` (Open/On Hold only), `Placements_Count`, `Fill_Rate_Pct`

**Stage_History:** `Stage_Order` (1–9 for funnel stages), `Stage_Type` (Funnel/Exit), `Days_From_Previous_Stage`. `Stage_Notes` was removed because it has the same text in every row.

**Candidates:** `Experience_Band` · **Interviews:** `Is_Attended` · **Placements:** `Days_To_Join`

## 7. Agreed KPI definitions (use the same ones in SQL, Python and Power BI)

| KPI | Formula |
|---|---|
| Shortlist conversion | Reached_Shortlisted / Reached_Screened |
| Interview attendance | Attended / (Attended + No Show). Cancelled and Rescheduled are reported separately. |
| Interview-to-selection | Reached_Selected / Reached_Interview_Attended |
| Offer acceptance | Reached_Offer_Accepted / Reached_Selected |
| Placement conversion | Reached_Joined / all applications |
| Time to fill | Close date − open date, Filled vacancies only. Show the median and the average. |
| Vacancy ageing | 2026-12-15 − open date, Open/On Hold only |

## 8. Hand-off to Member 2 (SQL Server load)

- Load the six `*_clean.csv` files from `data/cleaned/` (UTF-8, dates in `YYYY-MM-DD`, flags as 0/1 → `BIT`)
- Primary keys: Candidate_ID, Vacancy_ID, Application_ID, Event_ID, Interview_ID, Placement_ID
- `sql/01_create_tables.sql` was a draft made before the dataset arrived and needs to be updated to match these columns

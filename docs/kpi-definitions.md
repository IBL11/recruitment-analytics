# KPI Definitions

Agreed KPI formulas for the Recruitment Performance Analytics project.
Every SQL query, Python notebook, Power BI measure, report and slide must use these definitions so all numbers match.

**Dataset:** Gamage_Recruiters_Advanced_Recruitment_Analytics_Dataset.xlsx (synthetic training data)
**Data period:** 1 Jan 2025 to 15 Dec 2026
**As-of date:** 15 Dec 2026 (use this as "today" for ageing and waiting time, never the real current date)

---

## 1. Ground rules

| Rule | Meaning |
|---|---|
| Ever reached | A stage counts if the application has that stage **anywhere in Stage_History**, not only if it is the Current_Stage |
| Count applications, not candidates | One candidate can apply to many vacancies. Use distinct Application_ID unless a KPI says Unique candidates |
| Show the denominator | Every rate is reported with its numerator and denominator, for example 135 of 1,600 (8.4%) |
| Small samples | Flag any group with fewer than 30 applications as low sample size |
| Median and average | For time KPIs report both. The median is the headline figure |
| Current_Stage | Only used for "where is the application now" questions such as the active pipeline |

---

## 2. Stage order

| Order | Stage | Type |
|---|---|---|
| 1 | Applied | Funnel |
| 2 | Screened | Funnel |
| 3 | Contacted | Funnel |
| 4 | Shortlisted | Funnel |
| 5 | Interview Scheduled | Funnel |
| 6 | Interview Attended | Funnel |
| 7 | Selected | Funnel |
| 8 | Offer Accepted | Funnel |
| 9 | Joined | Funnel (final success) |
| — | Rejected | Exit |
| — | Withdrawn | Exit |
| — | No Response | Exit |

Note: there is no "Offer Made" stage. Selected is followed directly by Offer Accepted.

---

## 3. KPIs

Baseline = value calculated from the **raw** dataset. Use it to sanity check results after cleaning. Small differences are fine if cleaning removed or fixed records.

### Volume

| KPI | Formula | Denominator | Source | Owner | Baseline |
|---|---|---|---|---|---|
| Applications | Count of Application_ID | — | Applications | Indumini | 1,600 |
| Unique candidates | Distinct Candidate_ID in Applications | — | Applications | Indumini | 748 |
| Placements | Count of Placement_ID | — | Placements | Indumini | 135 |
| Estimated placement fees | Sum of Placement_Fee_LKR | — | Placements | Indumini | LKR 2,980,000 |

### Funnel conversion (Indumini)

| KPI | Formula | Denominator | Source | Baseline |
|---|---|---|---|---|
| Screening rate | Ever Screened ÷ Applications | All applications | Stage_History | 92.2% |
| Shortlist conversion | Ever Shortlisted ÷ Ever Screened | Screened applications | Stage_History | 74.3% |
| Interview scheduling rate | Ever Interview Scheduled ÷ Ever Shortlisted | Shortlisted applications | Stage_History | 68.2% |
| Interview attendance | Attended ÷ (Attended + No Show) | Interviews attended or no show. Cancelled and Rescheduled reported separately | Interviews | 93.0% |
| Interview to selection | Ever Selected ÷ Ever Interview Attended | Applications with an attended interview | Stage_History | 52.4% |
| Offer acceptance | Ever Offer Accepted ÷ Ever Selected | Selected applications | Stage_History | 69.1% (see note A) |
| Joining rate | Ever Joined ÷ Ever Offer Accepted | Offer accepted applications | Stage_History | 59.7% (see note A) |
| Placement conversion | Ever Joined ÷ Applications | All applications | Stage_History | 8.4% |
| Stage drop off % | 1 − (next stage ÷ previous stage) | Previous funnel stage | Stage_History | — |

### Time (Indumini)

| KPI | Formula | Scope | Source | Baseline |
|---|---|---|---|---|
| Time to hire | Joined Stage_Date − Application_Date (days) | Joined applications | Stage_History + Applications | Median 24 days  Average 22.2 |
| Time to fill | Vacancy_Close_Date − Vacancy_Open_Date (days) | Filled vacancies only | Vacancies | Median 148 days  Average 158.2 |
| Vacancy ageing | As-of date − Vacancy_Open_Date (days) | Open and On Hold vacancies | Vacancies | Median 359 days |
| Time in stage | Next Stage_Date − this Stage_Date (days) | Each consecutive stage pair | Stage_History | — |

### Source and recruiter (Kaveesha)

| KPI | Formula | Denominator | Source | Baseline |
|---|---|---|---|---|
| Source volume | Applications per Source_Channel | — | Applications | 139 to 183 per source |
| Source effectiveness | Ever Joined ÷ Applications, per source | Applications from that source | Applications + Stage_History | Best Other Job Board 11.5%  Lowest Facebook 5.4% |
| Source quality | Average CV_Screening_Score and Skills_Match_Pct per source | Applications from that source | Applications | — |
| Recruiter workload | Applications and vacancies per Recruiter_ID | — | Applications + Vacancies | 190 to 395 applications |
| Recruiter conversion | Ever Joined ÷ Applications, per recruiter | Applications handled by that recruiter | Applications + Stage_History | Best Recruiter 02 12.1%  Lowest Recruiter 05 5.3% |
| Recruiter ranking | RANK on conversion, with workload shown beside it | — | Derived | Never rank on volume alone |

### Interviews and drop out reasons (Kaveesha)

| KPI | Formula | Scope | Source |
|---|---|---|---|
| Interview score vs outcome | Average Interview_Score for applications that reached Selected vs those that did not | Attended interviews with a score | Interviews + Stage_History |
| Score by round | Average Interview_Score per Interview_Round | Attended interviews | Interviews |
| Rejection and withdrawal reasons | Count and % of each Rejection_or_Withdrawal_Reason | Applications ending in Rejected  Withdrawn or No Response | Applications |
| Reason by stage | Reasons split by the last funnel stage reached before exit | Exited applications | Applications + Stage_History |

### Salary

| KPI | Formula | Scope | Source |
|---|---|---|---|
| Salary alignment | Share of applications where Salary_Expectation_LKR is below  within or above the vacancy Salary_Min to Salary_Max range | All applications | Applications + Vacancies |

---

## 4. Data notes

| Note | Detail | Impact |
|---|---|---|
| A  No offer decline data | All 101 applications that reached Selected but not Offer Accepted are still at Selected with no reason. All 91 that reached Offer Accepted but not Joined are still at Offer Accepted. None are recorded as declined | Offer acceptance and joining rates include candidates who are still pending. Business question 5 (why candidates reject offers) cannot be answered directly. Use rejection and withdrawal reasons across all stages instead and state this limitation |
| B  Applications before vacancy opened | 350 applications (22%) are dated before their vacancy open date (826 or 52% including those after it closed) | **Decided:** kept and flagged with `Flag_Outside_Vacancy_Window`. Time to hire uses Stage_History dates and time to fill uses vacancy dates, so neither KPI is affected |
| C  Experience vs age band | Some candidates aged 20 to 24 show up to 17.9 years of experience | **Decided:** kept and flagged with `Flag_Exp_Exceeds_Age` (140) and `Flag_Student_High_Exp` (160). Do not combine age and experience in insights |
| D  Client ID and name mismatch | The same Client_ID appears with different Client_Name values | Use Client_ID for any client analysis |
| E  Interviews without a score | 123 interviews have no score. These are exactly the No Show  Cancelled and Rescheduled interviews | Not an error. Exclude from score analysis |
| F  Blank rejection reasons | Reasons are blank for applications still active or successful | Not an error |

---

## 5. Cleaned file and table conventions

Cleaned data is saved as one CSV per table in `data/cleaned/`, keeping the **original column names** so SQL tables and Power BI work without renaming. Helper columns (`Reached_`, `Flag_`, durations) are added on the right; see `docs/data-quality-report.md` section 6.

| File | Primary key | Foreign keys |
|---|---|---|
| candidates_clean.csv | Candidate_ID | — |
| vacancies_clean.csv | Vacancy_ID | — |
| applications_clean.csv | Application_ID | Candidate_ID  Vacancy_ID |
| stage_history_clean.csv | Event_ID | Application_ID |
| interviews_clean.csv | Interview_ID | Application_ID |
| placements_clean.csv | Placement_ID | Application_ID  Candidate_ID  Vacancy_ID |

Dates are written as YYYY-MM-DD. Blank values are left empty, never written as N/A.

---

*Agreed by Indumini and Kaveesha on Day 1. Any change must be agreed by both and updated here.*


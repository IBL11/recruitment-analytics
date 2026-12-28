# Insights Log

Write each finding as soon as you find it. Day 6 recommendations come from here.
Findings marked *(early)* come from data profiling and must be confirmed in the Day 3–4 analysis.

|Date|Member|Finding (with number)|Possible recommendation|
|-|-|-|-|
|2026-12-17|Bhagya|*(early)* 60% of applications (965 of 1,600) expect a salary **above** the vacancy's maximum; only 17% are within range|**Not confirmed on Day 4:** salary expectation does not affect hiring (p = 0.35), so do not screen on it|
|2026-12-17|Bhagya|*(early)* Only 6 of 29 filled vacancies (21%) were filled within their target days. Median time to fill is 148 days vs an average target of \~42 days.|Find the slowest stage and set stage-level SLAs|
|2026-12-17|Bhagya|*(early)* 36 vacancies are still Open/On Hold, with a median age of 359 days|Review old vacancies with clients: re-scope, re-price or close|
|2026-12-17|Bhagya|*(early)* Biggest funnel drop: Shortlisted → Interview Scheduled (1,096 → 747, −32%) and Interview Attended → Selected (624 → 327, −48%)|Day 3: break down by source, recruiter and job role|
|2026-12-17|Bhagya|*(data)* 11% of rejection reasons contradict the stage|Recommend mandatory, validated reason codes in the ATS|
|2026-12-17|Bhagya|*(data)* 15 of 28 job titles have fewer than 5 hires|Compare conversion by industry, not job title; show sample size|
|2026-12-17|Bhagya|*(data)* Monthly volume is uneven (4 to 206 applications per month)|Show counts for trends; use % trends with caution|
|2026-12-18|Kaveesha|Other Job Board has the highest join rate (11.5%, 19 of 165) and the highest fee per application (LKR 2,879)|Trial more Other Job Board postings and track join rate for 3 months before moving budget|
|2026-12-18|Kaveesha|Facebook has the lowest join rate (5.4%, 9 of 167) despite the second highest CV score (69.7). Interview to selection is only 40%|Review how Facebook candidates are screened before interview|
|2026-12-18|Kaveesha|JobPal brings the most applications (183) but ranks 8th of 10 for conversion (7.1%)|Judge sources on join rate, not application volume|
|2026-12-18|Kaveesha|Employee Referral is the second best source (10.2% join rate, 17 of 166)|Pilot a small referral bonus and measure join rate before scaling|
|2026-12-18|Kaveesha|Salary misalignment varies by source. Walk-in has the most candidates above range (68.1%) and Top Jobs the most within range (22.6%)|**Not confirmed on Day 4:** salary does not affect hiring (p 0.35). Show salary ranges in adverts and use expectations in offer talks, not for screening|
|2026-12-18|Kaveesha|Recruiter 03 handles 24.7% of all applications with a 7.3% join rate. Recruiter 02 handles 12.4% with the best rate (12.1%)|Rebalance vacancy allocation across recruiters|
|2026-12-18|Kaveesha|Recruiters 05 and 06 have the lowest join rates (5.3% and 5.8%) and interview to selection rates (about 48%)|Pair them with top recruiters for coaching on candidate matching|
|2026-12-18|Bhagya|Funnel confirmed: 135 of 1,600 applications joined (8.4%). Biggest losses: Shortlisted → Interview Scheduled (349) and Interview Attended → Selected (297, 52.4% conversion)|Focus improvement on these two steps|
|2026-12-18|Bhagya|Most losses are stalled, not rejected: 227 of 349 (Shortlisted) and 177 of 297 (Interview Attended) are still waiting|Shortlist-to-interview SLA and client interview decision deadline|
|2026-12-18|Bhagya|880 applications are still active; 705 (80%) have had no update for 30+ days and 524 (60%) for 90+ days|Follow up or auto-close any application idle 30 days|
|2026-12-18|Bhagya|Every stage move takes a median of 3 days and time to hire is a median of 24 days, but time to fill is a median of 148 days (target \~42)|The problem is pipeline yield, not process speed: source more candidates per vacancy|
|2026-12-18|Bhagya|No exits are recorded after Selected; 192 applications sit at Selected/Offer Accepted|Record offer declines and no-joins with a reason|
|2026-12-18|Bhagya|Placement conversion: BPO 12.0% vs Retail 6.1%; Retail and Logistics have the weakest interview-to-selection rates (46–48%)|Better pre-interview screening for Retail and Logistics roles|
|2026-12-18|Bhagya|26 of 36 open/on-hold vacancies have been open for 180+ days|Review with clients: re-scope, re-price or close|
|2026-12-21|Bhagya|107 applications (16 hires) have stage dates squeezed onto 15 Dec 2026: 481 events that day (13× normal), and all 0-day moves fall on it|Fix the data extract; exclude these from duration KPIs|
|2026-12-21|Bhagya|Time to hire is a median of 24 days (19–28 for most hires) and is the same for every industry, employment type, work mode, source and recruiter (all p > 0.05)|Speed is not the lever; focus on conversion|
|2026-12-21|Bhagya|Applied → Shortlisted is the longest part of the hiring journey: 9 of 24 days (38%)|Same-week screening or a CV-score cut-off|
|2026-12-21|Bhagya|Time to fill (median 148 days) is not linked to applications received (ρ −0.06) or positions requested (ρ −0.20); permanent roles fill faster (79 vs \~190 days, small groups)|Check with recruiters why contract and fixed-term roles stay open|
|2026-12-21|Bhagya|Applications grew 12× (12.5 → 153 a month) but the quarterly hire rate stayed at 4–14%|Growth in volume has not improved conversion|
|2026-12-21|Bhagya|51–60% of every quarter's applications are still "active", including 2025 quarters|Auto-close rule and mandatory close reasons|
|2026-12-21|Bhagya|Salary expectation does not affect hiring: hire rate 6.8–10.8% across all salary bands (p = 0.35), even for candidates asking 50%+ above range; offer acceptance is also the same (p = 0.61)|Do not filter on salary expectation; use it in offer conversations|
|2026-12-21|Kaveesha|Interview scores do not predict selection. Median 73 for selected vs 69 for not selected (p 0.34). Candidates scoring below 50 are still selected 46 percent of the time|Introduce structured interview scoring with a minimum pass mark|
|2026-12-21|Kaveesha|Client feedback has no effect on selection (p 0.85). Candidates rated Not Suitable were selected 52 percent of the time vs 54 percent for Strong|Require written justification when a Not Suitable candidate is selected|
|2026-12-21|Kaveesha|Exits are spread evenly across stages (18 to 21 percent each), so there is no single bottleneck|Improve fit checks across the whole process rather than one stage|
|2026-12-21|Kaveesha|Shift, location and salary issues cause 36 percent of exits (208 of 585). Shift unavailable peaks after interviews are scheduled or attended|Ask shift, location and salary questions at application stage|
|2026-12-21|Kaveesha|30 percent of exit reasons (178 of 585) contradict the stage where they were recorded|Use standard reason codes linked to each stage|
|2026-12-21|Kaveesha|Source differences in join rate are not statistically significant (p 0.72) but recruiter differences are (p 0.04)|Monitor source performance before moving budget. Act on recruiter workload and coaching|
|2026-12-28|Kaveesha|Day 6 review: 3 Day 3 recommendations were revised after Day 4 tests showed source (p 0.72) and salary (p 0.35) differences are not significant|Recommendations in the report and slides use the revised versions|




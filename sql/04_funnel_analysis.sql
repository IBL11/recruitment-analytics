-- =====================================================
-- 04_funnel_analysis.sql
-- Day 3: Funnel conversion, stage drop-off and timing
-- Author: N. L. Indumini Bhagya
--
-- Follows docs/kpi-definitions.md:
--   * "Ever reached" a stage = Reached_ columns (built from Stage_History),
--     never Current_Stage
--   * Every rate is shown with its numerator and denominator
--   * As-of date = 2026-12-15 (never GETDATE())
--   * Groups with fewer than 30 applications are marked Low sample
--
-- Expected results (checked against Python and the KPI baselines) are
-- written in the comments, so anyone can confirm their run is correct.
--
-- Part A creates 3 views for the Power BI dashboard (Day 5).
-- Part B is the analysis queries.
-- =====================================================

USE RecruitmentAnalytics;
GO

-- =====================================================
-- PART A: VIEWS FOR POWER BI
-- =====================================================

-- A1  One row per funnel stage: count, step conversion, drop-off
CREATE OR ALTER VIEW dbo.vw_funnel_overall AS
WITH stage_counts AS (
    SELECT 1 AS Stage_Order, 'Applied' AS Stage, SUM(CAST(Reached_Applied AS INT)) AS Applications FROM dbo.applications
    UNION ALL SELECT 2, 'Screened',            SUM(CAST(Reached_Screened AS INT))            FROM dbo.applications
    UNION ALL SELECT 3, 'Contacted',           SUM(CAST(Reached_Contacted AS INT))           FROM dbo.applications
    UNION ALL SELECT 4, 'Shortlisted',         SUM(CAST(Reached_Shortlisted AS INT))         FROM dbo.applications
    UNION ALL SELECT 5, 'Interview Scheduled', SUM(CAST(Reached_Interview_Scheduled AS INT)) FROM dbo.applications
    UNION ALL SELECT 6, 'Interview Attended',  SUM(CAST(Reached_Interview_Attended AS INT))  FROM dbo.applications
    UNION ALL SELECT 7, 'Selected',            SUM(CAST(Reached_Selected AS INT))            FROM dbo.applications
    UNION ALL SELECT 8, 'Offer Accepted',      SUM(CAST(Reached_Offer_Accepted AS INT))      FROM dbo.applications
    UNION ALL SELECT 9, 'Joined',              SUM(CAST(Reached_Joined AS INT))              FROM dbo.applications
),
with_prev AS (
    SELECT Stage_Order, Stage, Applications,
           LAG(Applications) OVER (ORDER BY Stage_Order)   AS Previous_Stage_Applications,
           FIRST_VALUE(Applications) OVER (ORDER BY Stage_Order) AS Total_Applications
    FROM stage_counts
)
SELECT Stage_Order,
       Stage,
       Applications,
       Previous_Stage_Applications,
       Previous_Stage_Applications - Applications                                        AS Lost_From_Previous,
       CAST(100.0 * Applications / Previous_Stage_Applications AS DECIMAL(5,1))          AS Step_Conversion_Pct,
       CAST(100.0 - 100.0 * Applications / Previous_Stage_Applications AS DECIMAL(5,1))  AS Drop_Off_Pct,
       CAST(100.0 * Applications / Total_Applications AS DECIMAL(5,1))                   AS Pct_Of_Applied
FROM with_prev;
GO

-- A2  One row per application that left the funnel: exit type and the
--     last funnel stage it reached before leaving
CREATE OR ALTER VIEW dbo.vw_funnel_exits AS
WITH last_funnel AS (
    SELECT Application_ID, MAX(Stage_Order) AS Last_Funnel_Order
    FROM dbo.stage_history
    WHERE Stage_Type = 'Funnel'
    GROUP BY Application_ID
)
SELECT s.Application_ID,
       s.Stage            AS Exit_Type,
       s.Stage_Date       AS Exit_Date,
       lf.Last_Funnel_Order,
       CASE lf.Last_Funnel_Order
            WHEN 1 THEN 'Applied'            WHEN 2 THEN 'Screened'
            WHEN 3 THEN 'Contacted'          WHEN 4 THEN 'Shortlisted'
            WHEN 5 THEN 'Interview Scheduled' WHEN 6 THEN 'Interview Attended'
            WHEN 7 THEN 'Selected'           WHEN 8 THEN 'Offer Accepted'
       END                AS Last_Funnel_Stage
FROM dbo.stage_history s
JOIN last_funnel lf ON lf.Application_ID = s.Application_ID
WHERE s.Stage_Type = 'Exit';
GO

-- A3  Active pipeline: applications not yet hired or exited, with idle days
CREATE OR ALTER VIEW dbo.vw_active_pipeline AS
SELECT a.Application_ID,
       a.Current_Stage,
       a.Outcome_Group,
       a.Recruiter_ID,
       a.Source_Channel,
       a.Vacancy_ID,
       a.Last_Updated_Date,
       DATEDIFF(DAY, a.Last_Updated_Date, CAST('2026-12-15' AS DATE)) AS Days_Since_Update,
       CASE
           WHEN DATEDIFF(DAY, a.Last_Updated_Date, CAST('2026-12-15' AS DATE)) <= 30 THEN '0-30 days'
           WHEN DATEDIFF(DAY, a.Last_Updated_Date, CAST('2026-12-15' AS DATE)) <= 90 THEN '31-90 days'
           ELSE '90+ days'
       END AS Idle_Band
FROM dbo.applications a
WHERE a.Outcome_Group IN ('In Progress', 'Offer Stage');
GO


-- =====================================================
-- PART B: ANALYSIS QUERIES
-- =====================================================

-- B1  Volume summary
-- Expected: 1600 applications | 748 unique candidates | 135 placements | LKR 2,980,000 fees
SELECT
    (SELECT COUNT(*) FROM dbo.applications)                     AS Applications,
    (SELECT COUNT(DISTINCT Candidate_ID) FROM dbo.applications) AS Unique_Candidates,
    (SELECT COUNT(*) FROM dbo.placements)                       AS Placements,
    (SELECT SUM(Placement_Fee_LKR) FROM dbo.placements)         AS Placement_Fees_LKR;


-- B2  Overall funnel with drop-off at each step
-- Expected (Applications / Step % / Drop-off %):
--   Applied 1600 | Screened 1475 92.2 7.8 | Contacted 1358 92.1 7.9 | Shortlisted 1096 80.7 19.3
--   Interview Scheduled 747 68.2 31.8 | Interview Attended 624 83.5 16.5 | Selected 327 52.4 47.6
--   Offer Accepted 226 69.1 30.9 | Joined 135 59.7 40.3
SELECT * FROM dbo.vw_funnel_overall ORDER BY Stage_Order;


-- B3  Biggest drop-offs, ranked by number of applications lost
-- Expected top 2: Shortlisted -> Interview Scheduled (349 lost, 31.8%)
--                 Interview Attended -> Selected      (297 lost, 47.6%)
SELECT TOP 8 Transition, Lost_From_Previous, Drop_Off_Pct
FROM (
    SELECT CONCAT(LAG(Stage) OVER (ORDER BY Stage_Order), ' -> ', Stage) AS Transition,
           Lost_From_Previous,
           Drop_Off_Pct
    FROM dbo.vw_funnel_overall
) t
WHERE Lost_From_Previous IS NOT NULL
ORDER BY Lost_From_Previous DESC;


-- B4  Funnel KPIs exactly as named in kpi-definitions.md (numerator / denominator / rate)
-- Expected: Screening 92.2 | Shortlist 74.3 | Interview scheduling 68.2 | Interview to selection 52.4
--           Offer acceptance 69.1 | Joining 59.7 | Placement conversion 8.4
WITH t AS (
    SELECT COUNT(*)                                       AS Applied,
           SUM(CAST(Reached_Screened AS INT))             AS Screened,
           SUM(CAST(Reached_Shortlisted AS INT))          AS Shortlisted,
           SUM(CAST(Reached_Interview_Scheduled AS INT))  AS Scheduled,
           SUM(CAST(Reached_Interview_Attended AS INT))   AS Attended,
           SUM(CAST(Reached_Selected AS INT))             AS Selected,
           SUM(CAST(Reached_Offer_Accepted AS INT))       AS Accepted,
           SUM(CAST(Reached_Joined AS INT))               AS Joined
    FROM dbo.applications
)
SELECT KPI, Numerator, Denominator,
       CAST(100.0 * Numerator / Denominator AS DECIMAL(5,1)) AS Rate_Pct
FROM (
              SELECT 1 AS Sort, 'Screening rate' AS KPI,            Screened AS Numerator, Applied AS Denominator FROM t
    UNION ALL SELECT 2, 'Shortlist conversion',                     Shortlisted, Screened    FROM t
    UNION ALL SELECT 3, 'Interview scheduling rate',                Scheduled,   Shortlisted FROM t
    UNION ALL SELECT 4, 'Interview to selection',                   Selected,    Attended    FROM t
    UNION ALL SELECT 5, 'Offer acceptance (incl. pending)',         Accepted,    Selected    FROM t
    UNION ALL SELECT 6, 'Joining rate (incl. pending)',             Joined,      Accepted    FROM t
    UNION ALL SELECT 7, 'Placement conversion',                     Joined,      Applied     FROM t
) k
ORDER BY Sort;


-- B5  Interview attendance (from the Interviews table)
-- Expected: 624 attended / (624 + 47 no show) = 93.0% ; Cancelled 39 and Rescheduled 37 shown separately
SELECT
    SUM(CASE WHEN Attendance_Status = 'Attended'    THEN 1 ELSE 0 END) AS Attended,
    SUM(CASE WHEN Attendance_Status = 'No Show'     THEN 1 ELSE 0 END) AS No_Show,
    SUM(CASE WHEN Attendance_Status = 'Cancelled'   THEN 1 ELSE 0 END) AS Cancelled,
    SUM(CASE WHEN Attendance_Status = 'Rescheduled' THEN 1 ELSE 0 END) AS Rescheduled,
    CAST(100.0 * SUM(CASE WHEN Attendance_Status = 'Attended' THEN 1 ELSE 0 END)
         / SUM(CASE WHEN Attendance_Status IN ('Attended', 'No Show') THEN 1 ELSE 0 END) AS DECIMAL(5,1)) AS Attendance_Rate_Pct
FROM dbo.interviews;


-- B6  Why is each step losing applications? Split every loss into
--     "exited" (Rejected / Withdrawn / No Response) and "still waiting"
--     (stuck at that stage, not yet moved on)
-- Expected: Shortlisted lost 349 = 122 exited + 227 still waiting
--           Interview Attended lost 297 = 120 exited + 177 still waiting
WITH last_stage AS (
    SELECT a.Application_ID, a.Outcome_Group, lf.Last_Funnel_Order
    FROM dbo.applications a
    JOIN (SELECT Application_ID, MAX(Stage_Order) AS Last_Funnel_Order
          FROM dbo.stage_history WHERE Stage_Type = 'Funnel'
          GROUP BY Application_ID) lf ON lf.Application_ID = a.Application_ID
)
SELECT f.Stage_Order,
       f.Stage                                                   AS Stopped_At_Stage,
       COUNT(l.Application_ID)                                   AS Stopped_Here,
       SUM(CASE WHEN l.Outcome_Group IN ('Rejected', 'Withdrawn', 'No Response') THEN 1 ELSE 0 END) AS Exited,
       SUM(CASE WHEN l.Outcome_Group IN ('In Progress', 'Offer Stage') THEN 1 ELSE 0 END)           AS Still_Waiting
FROM dbo.vw_funnel_overall f
LEFT JOIN last_stage l ON l.Last_Funnel_Order = f.Stage_Order
WHERE f.Stage_Order < 9
GROUP BY f.Stage_Order, f.Stage
ORDER BY f.Stage_Order;


-- B7  Exit type by the last stage reached before leaving
-- Expected totals: 366 Rejected | 98 Withdrawn | 121 No Response (585 exits)
--   Exits are spread evenly (103 to 123) across Screened ... Interview Attended
SELECT Last_Funnel_Stage,
       SUM(CASE WHEN Exit_Type = 'Rejected'    THEN 1 ELSE 0 END) AS Rejected,
       SUM(CASE WHEN Exit_Type = 'Withdrawn'   THEN 1 ELSE 0 END) AS Withdrawn,
       SUM(CASE WHEN Exit_Type = 'No Response' THEN 1 ELSE 0 END) AS No_Response,
       COUNT(*)                                                   AS Total_Exits
FROM dbo.vw_funnel_exits
GROUP BY Last_Funnel_Order, Last_Funnel_Stage
ORDER BY Last_Funnel_Order;


-- B8  Funnel by industry (all groups have 92+ applications, so no low-sample groups)
-- Expected placement conversion: best BPO & Customer Service 12.0% | lowest Retail 6.1%
SELECT v.Industry,
       COUNT(*)                                                  AS Applications,
       SUM(CAST(a.Reached_Shortlisted AS INT))                   AS Shortlisted,
       SUM(CAST(a.Reached_Interview_Attended AS INT))            AS Interview_Attended,
       SUM(CAST(a.Reached_Selected AS INT))                      AS Selected,
       SUM(CAST(a.Reached_Joined AS INT))                        AS Joined,
       CAST(100.0 * SUM(CAST(a.Reached_Shortlisted AS INT)) / COUNT(*) AS DECIMAL(5,1)) AS Shortlist_Pct_Of_Applied,
       CAST(100.0 * SUM(CAST(a.Reached_Selected AS INT))
            / NULLIF(SUM(CAST(a.Reached_Interview_Attended AS INT)), 0) AS DECIMAL(5,1)) AS Interview_To_Selection_Pct,
       CAST(100.0 * SUM(CAST(a.Reached_Joined AS INT)) / COUNT(*) AS DECIMAL(5,1)) AS Placement_Conversion_Pct,
       CASE WHEN COUNT(*) < 30 THEN 'Low sample' ELSE 'OK' END   AS Sample_Note
FROM dbo.applications a
JOIN dbo.vacancies v ON v.Vacancy_ID = a.Vacancy_ID
GROUP BY v.Industry
ORDER BY Placement_Conversion_Pct DESC;


-- B9  Time in stage: days taken to move INTO each stage from the stage before
-- Expected: every stage takes about 3 days (median 3, average 2.6 to 3.2)
--   -> the process itself is fast; there is no single slow step
SELECT Stage, Moves, Avg_Days, Median_Days
FROM (
    SELECT DISTINCT
           Stage,
           COALESCE(Stage_Order, 99)                                             AS Sort_Order,  -- exit stages last
           COUNT(*) OVER (PARTITION BY Stage)                                    AS Moves,
           CAST(AVG(CAST(Days_From_Previous_Stage AS FLOAT)) OVER (PARTITION BY Stage) AS DECIMAL(5,1)) AS Avg_Days,
           PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Days_From_Previous_Stage)
               OVER (PARTITION BY Stage)                                         AS Median_Days
    FROM dbo.stage_history
    WHERE Days_From_Previous_Stage IS NOT NULL
) t
ORDER BY Sort_Order, Stage;


-- B10 Time to hire (application date -> Joined stage date), joined applications only
-- Expected: 135 hires | median 24 days | average 22.2 days | range 0 to 32
WITH tth AS (
    SELECT DATEDIFF(DAY, a.Application_Date, s.Stage_Date) AS Days_To_Hire
    FROM dbo.applications a
    JOIN dbo.stage_history s ON s.Application_ID = a.Application_ID AND s.Stage = 'Joined'
)
SELECT DISTINCT
       COUNT(*) OVER ()                                                     AS Hires,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Days_To_Hire) OVER ()    AS Median_Days,
       CAST(AVG(CAST(Days_To_Hire AS FLOAT)) OVER () AS DECIMAL(5,1))       AS Avg_Days,
       MIN(Days_To_Hire) OVER ()                                            AS Min_Days,
       MAX(Days_To_Hire) OVER ()                                            AS Max_Days
FROM tth;


-- B11 Time to fill: Filled vacancies only
-- Expected: 29 vacancies | median 148 days | average 158.2 | average target 42.2 | 6 met target
SELECT DISTINCT
       COUNT(*) OVER ()                                                         AS Filled_Vacancies,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Time_To_Fill_Days) OVER ()   AS Median_Days,
       CAST(AVG(CAST(Time_To_Fill_Days AS FLOAT)) OVER () AS DECIMAL(6,1))      AS Avg_Days,
       CAST(AVG(CAST(Target_Fill_Days AS FLOAT)) OVER () AS DECIMAL(6,1))       AS Avg_Target_Days,
       SUM(CAST(Met_Target_Fill AS INT)) OVER ()                                AS Met_Target
FROM dbo.vacancies
WHERE Vacancy_Status = 'Filled';


-- B11b Vacancy ageing: Open and On Hold vacancies
-- Expected: 36 vacancies | median 359 days | average 345.3 | 26 older than 180 days
SELECT DISTINCT
       COUNT(*) OVER ()                                                         AS Open_Or_On_Hold,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Vacancy_Age_Days) OVER ()    AS Median_Age_Days,
       CAST(AVG(CAST(Vacancy_Age_Days AS FLOAT)) OVER () AS DECIMAL(6,1))       AS Avg_Age_Days,
       SUM(CASE WHEN Vacancy_Age_Days > 180 THEN 1 ELSE 0 END) OVER ()          AS Older_Than_180_Days
FROM dbo.vacancies
WHERE Vacancy_Status IN ('Open', 'On Hold');


-- B12 Stale pipeline: active applications by stage and idle time (as of 2026-12-15)
-- Expected: 880 active | 705 idle 30+ days | 524 idle 90+ days
--   Biggest: Shortlisted 227 active, 140 idle 90+ days (median idle 140 days)
SELECT DISTINCT
       Current_Stage,
       COUNT(*) OVER (PARTITION BY Current_Stage)                                       AS Active_Applications,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Days_Since_Update)
           OVER (PARTITION BY Current_Stage)                                            AS Median_Idle_Days,
       SUM(CASE WHEN Days_Since_Update > 30 THEN 1 ELSE 0 END) OVER (PARTITION BY Current_Stage) AS Idle_Over_30,
       SUM(CASE WHEN Days_Since_Update > 90 THEN 1 ELSE 0 END) OVER (PARTITION BY Current_Stage) AS Idle_Over_90
FROM dbo.vw_active_pipeline
ORDER BY Active_Applications DESC;

-- B12b Totals
SELECT COUNT(*)                                                 AS Active_Applications,
       SUM(CASE WHEN Days_Since_Update > 30 THEN 1 ELSE 0 END)  AS Idle_Over_30,
       SUM(CASE WHEN Days_Since_Update > 90 THEN 1 ELSE 0 END)  AS Idle_Over_90
FROM dbo.vw_active_pipeline;

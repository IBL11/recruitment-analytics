-- =====================================================
-- 04_source_recruiter_analysis.sql
-- Day 3  Source performance and recruiter ranking
-- Owner  Kaveesha
-- KPI definitions follow docs/kpi-definitions.md
-- Joined = Reached_Joined (ever reached, from Stage_History)
-- =====================================================

USE GamageRecruitment;
GO

-- =====================================================
-- S1  Source funnel conversion and ranking
-- Business question: Which sources bring the best hires?
-- =====================================================
WITH src AS (
    SELECT
        Source_Channel,
        COUNT(*)                                          AS applications,
        SUM(CAST(Reached_Shortlisted        AS INT))      AS shortlisted,
        SUM(CAST(Reached_Interview_Attended AS INT))      AS interviewed,
        SUM(CAST(Reached_Selected           AS INT))      AS selected,
        SUM(CAST(Reached_Joined             AS INT))      AS joined
    FROM dbo.applications
    GROUP BY Source_Channel
)
SELECT
    Source_Channel,
    applications,
    shortlisted,
    interviewed,
    selected,
    joined,
    ROUND(shortlisted * 100.0 / applications, 1)  AS shortlist_rate_pct,
    ROUND(selected    * 100.0 / NULLIF(interviewed, 0), 1) AS interview_to_selection_pct,
    ROUND(joined      * 100.0 / applications, 1)  AS join_rate_pct,
    RANK() OVER (ORDER BY joined * 1.0 / applications DESC) AS join_rate_rank,
    RANK() OVER (ORDER BY applications DESC)                AS volume_rank
FROM src
ORDER BY join_rate_rank;
GO

-- =====================================================
-- S2  Source candidate quality and salary alignment
-- Business question: Do some sources send better matched candidates?
-- =====================================================
SELECT
    Source_Channel,
    COUNT(*)                                   AS applications,
    ROUND(AVG(CAST(CV_Screening_Score AS FLOAT)), 1) AS avg_cv_score,
    ROUND(AVG(CAST(Skills_Match_Pct   AS FLOAT)), 1) AS avg_skills_match_pct,
    ROUND(SUM(CASE WHEN Salary_Alignment = 'Within Range' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS salary_within_range_pct,
    ROUND(SUM(CASE WHEN Salary_Alignment = 'Above Range'  THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS salary_above_range_pct,
    ROUND(SUM(CAST(Reached_Joined AS INT)) * 100.0 / COUNT(*), 1) AS join_rate_pct
FROM dbo.applications
GROUP BY Source_Channel
ORDER BY avg_cv_score DESC;
GO

-- =====================================================
-- S3  Source value  placement fees per source
-- Business question: Which sources generate the most placement revenue
-- for the effort spent processing their applications?
-- =====================================================
SELECT
    a.Source_Channel,
    COUNT(*)                                       AS applications,
    COUNT(p.Placement_ID)                          AS placements,
    ISNULL(SUM(p.Placement_Fee_LKR), 0)            AS total_fees_lkr,
    ROUND(ISNULL(SUM(p.Placement_Fee_LKR), 0) * 1.0 / COUNT(*), 0) AS fee_per_application_lkr,
    RANK() OVER (ORDER BY ISNULL(SUM(p.Placement_Fee_LKR), 0) * 1.0 / COUNT(*) DESC) AS value_rank
FROM dbo.applications a
LEFT JOIN dbo.placements p ON a.Application_ID = p.Application_ID
GROUP BY a.Source_Channel
ORDER BY value_rank;
GO

-- =====================================================
-- R1  Recruiter workload
-- Business question: How is work spread across recruiters?
-- =====================================================
WITH vac AS (
    SELECT Assigned_Recruiter AS Recruiter_ID,
           COUNT(*) AS vacancies_assigned,
           SUM(CASE WHEN Vacancy_Status IN ('Open', 'On Hold') THEN 1 ELSE 0 END) AS vacancies_open
    FROM dbo.vacancies
    GROUP BY Assigned_Recruiter
),
app AS (
    SELECT Recruiter_ID, COUNT(*) AS applications
    FROM dbo.applications
    GROUP BY Recruiter_ID
)
SELECT
    v.Recruiter_ID,
    v.vacancies_assigned,
    v.vacancies_open,
    a.applications,
    ROUND(a.applications * 1.0 / v.vacancies_assigned, 1) AS applications_per_vacancy,
    ROUND(a.applications * 100.0 / SUM(a.applications) OVER (), 1) AS share_of_all_applications_pct
FROM vac v
JOIN app a ON v.Recruiter_ID = a.Recruiter_ID
ORDER BY a.applications DESC;
GO

-- =====================================================
-- R2  Recruiter conversion and ranking
-- Business question: Which recruiters convert best?
-- Ranked on conversion, with workload shown beside it
-- (never rank on volume alone)
-- =====================================================
WITH rec AS (
    SELECT
        a.Recruiter_ID,
        COUNT(*)                                          AS applications,
        SUM(CAST(a.Reached_Interview_Attended AS INT))    AS interviewed,
        SUM(CAST(a.Reached_Selected           AS INT))    AS selected,
        SUM(CAST(a.Reached_Offer_Accepted     AS INT))    AS offer_accepted,
        SUM(CAST(a.Reached_Joined             AS INT))    AS joined
    FROM dbo.applications a
    GROUP BY a.Recruiter_ID
)
SELECT
    Recruiter_ID,
    applications,
    joined,
    ROUND(joined   * 100.0 / applications, 1)               AS join_rate_pct,
    ROUND(selected * 100.0 / NULLIF(interviewed, 0), 1)     AS interview_to_selection_pct,
    ROUND(offer_accepted * 100.0 / NULLIF(selected, 0), 1)  AS offer_acceptance_pct,
    RANK() OVER (ORDER BY joined * 1.0 / applications DESC) AS conversion_rank,
    RANK() OVER (ORDER BY applications DESC)                AS workload_rank,
    CASE WHEN applications < 30 THEN 'Low sample' ELSE 'OK' END AS sample_check
FROM rec
ORDER BY conversion_rank;
GO

-- =====================================================
-- R3  Recruiter speed and revenue
-- Business question: Which recruiters place candidates fastest
-- and generate the most placement fees?
-- =====================================================
WITH plc AS (
    SELECT
        a.Recruiter_ID,
        p.Placement_Fee_LKR,
        p.Days_To_Join,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY p.Days_To_Join)
            OVER (PARTITION BY a.Recruiter_ID) AS median_days_to_join
    FROM dbo.placements p
    JOIN dbo.applications a ON p.Application_ID = a.Application_ID
)
SELECT
    Recruiter_ID,
    COUNT(*)                              AS placements,
    SUM(Placement_Fee_LKR)                AS total_fees_lkr,
    MAX(median_days_to_join)              AS median_days_to_join,
    ROUND(AVG(CAST(Days_To_Join AS FLOAT)), 1) AS avg_days_to_join,
    RANK() OVER (ORDER BY SUM(Placement_Fee_LKR) DESC) AS revenue_rank
FROM plc
GROUP BY Recruiter_ID
ORDER BY revenue_rank;
GO

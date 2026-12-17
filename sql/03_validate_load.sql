-- =====================================================
-- 03_validate_load.sql
-- Confirms the database matches the cleaned CSV files
-- =====================================================

USE RecruitmentAnalytics;
GO

-- 1  Row counts (Expected column = rows in the cleaned CSV)
SELECT Table_Name, Rows_Loaded, Expected,
       CASE WHEN Rows_Loaded = Expected THEN 'Match' ELSE 'MISMATCH' END AS Result
FROM (
    SELECT 'candidates' AS Table_Name, (SELECT COUNT(*) FROM dbo.candidates) AS Rows_Loaded, 900 AS Expected UNION ALL
    SELECT 'vacancies' AS Table_Name, (SELECT COUNT(*) FROM dbo.vacancies) AS Rows_Loaded, 70 AS Expected UNION ALL
    SELECT 'applications' AS Table_Name, (SELECT COUNT(*) FROM dbo.applications) AS Rows_Loaded, 1600 AS Expected UNION ALL
    SELECT 'stage_history' AS Table_Name, (SELECT COUNT(*) FROM dbo.stage_history) AS Rows_Loaded, 8173 AS Expected UNION ALL
    SELECT 'interviews' AS Table_Name, (SELECT COUNT(*) FROM dbo.interviews) AS Rows_Loaded, 747 AS Expected UNION ALL
    SELECT 'placements' AS Table_Name, (SELECT COUNT(*) FROM dbo.placements) AS Rows_Loaded, 135 AS Expected
) x;

-- 2  Orphan checks (all should be 0)
SELECT 'applications without candidate' AS Check_Name, COUNT(*) AS Issue_Rows FROM dbo.applications a LEFT JOIN dbo.candidates c ON a.Candidate_ID = c.Candidate_ID WHERE c.Candidate_ID IS NULL
UNION ALL SELECT 'applications without vacancy', COUNT(*) FROM dbo.applications a LEFT JOIN dbo.vacancies v ON a.Vacancy_ID = v.Vacancy_ID WHERE v.Vacancy_ID IS NULL
UNION ALL SELECT 'stage events without application', COUNT(*) FROM dbo.stage_history s LEFT JOIN dbo.applications a ON s.Application_ID = a.Application_ID WHERE a.Application_ID IS NULL
UNION ALL SELECT 'interviews without application', COUNT(*) FROM dbo.interviews i LEFT JOIN dbo.applications a ON i.Application_ID = a.Application_ID WHERE a.Application_ID IS NULL
UNION ALL SELECT 'placements without application', COUNT(*) FROM dbo.placements p LEFT JOIN dbo.applications a ON p.Application_ID = a.Application_ID WHERE a.Application_ID IS NULL;

-- 3  Key figures (compare with kpi-definitions.md baselines)
SELECT
    (SELECT COUNT(*) FROM dbo.applications)                        AS applications,          -- 1600
    (SELECT COUNT(DISTINCT Candidate_ID) FROM dbo.applications)    AS unique_candidates,     -- 748
    (SELECT SUM(CAST(Reached_Joined AS INT)) FROM dbo.applications) AS joined,               -- 135
    (SELECT COUNT(*) FROM dbo.placements)                          AS placements,            -- 135
    (SELECT SUM(Placement_Fee_LKR) FROM dbo.placements)            AS total_fees_lkr,        -- 2980000
    (SELECT COUNT(*) FROM dbo.vacancies WHERE Vacancy_Close_Date IS NULL)   AS open_vacancies_no_close_date,  -- 36
    (SELECT COUNT(*) FROM dbo.interviews WHERE Interview_Score IS NULL)     AS interviews_no_score;           -- 123

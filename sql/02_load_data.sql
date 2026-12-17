-- =====================================================
-- 02_load_data.sql
-- Loads the cleaned CSV files into the tables
-- STEP 1  Replace the folder path below with your own path to data\cleaned
--         Use Ctrl + H in SSMS to find and replace it in every statement
-- Loaded in dependency order so foreign keys are checked
-- =====================================================

USE RecruitmentAnalytics;
GO

BULK INSERT dbo.candidates
FROM 'C:\GamageData\cleaned\candidates_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001',
    CHECK_CONSTRAINTS,
    TABLOCK
);
GO

BULK INSERT dbo.vacancies
FROM 'C:\GamageData\cleaned\vacancies_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001',
    CHECK_CONSTRAINTS,
    TABLOCK
);
GO

BULK INSERT dbo.applications
FROM 'C:\GamageData\cleaned\applications_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001',
    CHECK_CONSTRAINTS,
    TABLOCK
);
GO

BULK INSERT dbo.stage_history
FROM 'C:\GamageData\cleaned\stage_history_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001',
    CHECK_CONSTRAINTS,
    TABLOCK
);
GO

BULK INSERT dbo.interviews
FROM 'C:\GamageData\cleaned\interviews_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001',
    CHECK_CONSTRAINTS,
    TABLOCK
);
GO

BULK INSERT dbo.placements
FROM 'C:\GamageData\cleaned\placements_clean.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001',
    CHECK_CONSTRAINTS,
    TABLOCK
);
GO


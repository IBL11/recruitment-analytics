-- =====================================================
-- 01_create_tables.sql
-- Creates the RecruitmentAnalytics database and 6 tables
-- with primary keys and foreign keys (SQL Server)
-- Run once. Running again drops and recreates the tables.
-- =====================================================

IF DB_ID('RecruitmentAnalytics') IS NULL
    CREATE DATABASE RecruitmentAnalytics;
GO

USE RecruitmentAnalytics;
GO

-- drop in reverse dependency order so the script can be re-run
DROP TABLE IF EXISTS dbo.placements;
DROP TABLE IF EXISTS dbo.interviews;
DROP TABLE IF EXISTS dbo.stage_history;
DROP TABLE IF EXISTS dbo.applications;
DROP TABLE IF EXISTS dbo.vacancies;
DROP TABLE IF EXISTS dbo.candidates;
GO

CREATE TABLE dbo.candidates (
    Candidate_ID                       VARCHAR(10) NOT NULL PRIMARY KEY,
    City                               NVARCHAR(30) NOT NULL,
    District                           NVARCHAR(30) NOT NULL,
    Age_Band                           VARCHAR(10) NOT NULL,
    Highest_Qualification              NVARCHAR(40) NOT NULL,
    Years_Experience                   DECIMAL(4,1) NOT NULL,
    Current_Employment                 NVARCHAR(30) NOT NULL,
    Notice_Period                      NVARCHAR(20) NOT NULL,
    Expected_Salary_LKR                INT NOT NULL,
    Preferred_Work_Mode                NVARCHAR(20) NOT NULL,
    Preferred_Shift                    NVARCHAR(30) NOT NULL,
    Primary_Skill                      NVARCHAR(40) NOT NULL,
    Secondary_Skill                    NVARCHAR(40) NOT NULL,
    Registration_Date                  DATE NOT NULL,
    Flag_Exp_Exceeds_Age               BIT NOT NULL,
    Flag_Student_High_Exp              BIT NOT NULL,
    Experience_Band                    NVARCHAR(20) NOT NULL
);
GO

CREATE TABLE dbo.vacancies (
    Vacancy_ID                         VARCHAR(10) NOT NULL PRIMARY KEY,
    Client_ID                          VARCHAR(10) NOT NULL,
    Client_Name                        NVARCHAR(40) NOT NULL,
    Job_Title                          NVARCHAR(40) NOT NULL,
    Industry                           NVARCHAR(40) NOT NULL,
    Work_Location                      NVARCHAR(30) NOT NULL,
    District                           NVARCHAR(30) NOT NULL,
    Work_Mode                          NVARCHAR(20) NOT NULL,
    Employment_Type                    NVARCHAR(30) NOT NULL,
    Shift_Pattern                      NVARCHAR(30) NOT NULL,
    Salary_Min_LKR                     INT NOT NULL,
    Salary_Max_LKR                     INT NOT NULL,
    Vacancies_Requested                INT NOT NULL,
    Vacancy_Open_Date                  DATE NOT NULL,
    Target_Fill_Days                   INT NOT NULL,
    Vacancy_Status                     NVARCHAR(20) NOT NULL,
    Vacancy_Close_Date                 DATE,
    Assigned_Recruiter                 VARCHAR(20) NOT NULL,
    Is_Closed                          BIT NOT NULL,
    Time_To_Fill_Days                  DECIMAL(6,1),
    Met_Target_Fill                    DECIMAL(3,1),
    Vacancy_Age_Days                   DECIMAL(6,1),
    Placements_Count                   INT NOT NULL,
    Fill_Rate_Pct                      DECIMAL(6,1) NOT NULL,
    Flag_Overfilled                    BIT NOT NULL,
    Flag_Filled_No_Placement           BIT NOT NULL
);
GO

CREATE TABLE dbo.applications (
    Application_ID                     VARCHAR(12) NOT NULL PRIMARY KEY,
    Candidate_ID                       VARCHAR(10) NOT NULL,
    Vacancy_ID                         VARCHAR(10) NOT NULL,
    Application_Date                   DATE NOT NULL,
    Source_Channel                     NVARCHAR(40) NOT NULL,
    Recruiter_ID                       VARCHAR(20) NOT NULL,
    CV_Screening_Score                 INT NOT NULL,
    Skills_Match_Pct                   INT NOT NULL,
    Salary_Expectation_LKR             INT NOT NULL,
    Current_Stage                      NVARCHAR(30) NOT NULL,
    Rejection_or_Withdrawal_Reason     NVARCHAR(40),
    Last_Updated_Date                  DATE NOT NULL,
    Application_Month                  DATE NOT NULL,
    Reached_Applied                    BIT NOT NULL,
    Reached_Screened                   BIT NOT NULL,
    Reached_Contacted                  BIT NOT NULL,
    Reached_Shortlisted                BIT NOT NULL,
    Reached_Interview_Scheduled        BIT NOT NULL,
    Reached_Interview_Attended         BIT NOT NULL,
    Reached_Selected                   BIT NOT NULL,
    Reached_Offer_Accepted             BIT NOT NULL,
    Reached_Joined                     BIT NOT NULL,
    Reached_Rejected                   BIT NOT NULL,
    Reached_Withdrawn                  BIT NOT NULL,
    Reached_No_Response                BIT NOT NULL,
    Outcome_Group                      NVARCHAR(30) NOT NULL,
    Salary_Alignment                   NVARCHAR(30) NOT NULL,
    Days_In_Process                    INT NOT NULL,
    Flag_Reapplication                 BIT NOT NULL,
    Flag_Outside_Vacancy_Window        BIT NOT NULL,
    Flag_Reason_Stage_Conflict         BIT NOT NULL,
    CONSTRAINT FK_applications_candidates FOREIGN KEY (Candidate_ID) REFERENCES dbo.candidates(Candidate_ID),
    CONSTRAINT FK_applications_vacancies FOREIGN KEY (Vacancy_ID) REFERENCES dbo.vacancies(Vacancy_ID)
);
GO

CREATE TABLE dbo.stage_history (
    Event_ID                           VARCHAR(12) NOT NULL PRIMARY KEY,
    Application_ID                     VARCHAR(12) NOT NULL,
    Stage                              NVARCHAR(30) NOT NULL,
    Stage_Date                         DATE NOT NULL,
    Stage_Owner                        VARCHAR(20) NOT NULL,
    Stage_Order                        DECIMAL(4,1),
    Stage_Type                         VARCHAR(10) NOT NULL,
    Days_From_Previous_Stage           DECIMAL(6,1),
    CONSTRAINT FK_stage_history_applications FOREIGN KEY (Application_ID) REFERENCES dbo.applications(Application_ID)
);
GO

CREATE TABLE dbo.interviews (
    Interview_ID                       VARCHAR(10) NOT NULL PRIMARY KEY,
    Application_ID                     VARCHAR(12) NOT NULL,
    Interview_Round                    NVARCHAR(30) NOT NULL,
    Scheduled_Date                     DATE NOT NULL,
    Interview_Mode                     NVARCHAR(20) NOT NULL,
    Attendance_Status                  NVARCHAR(30) NOT NULL,
    Interview_Score                    DECIMAL(5,1),
    Client_Feedback                    NVARCHAR(30),
    Is_Attended                        BIT NOT NULL,
    Flag_Date_After_Last_Update        BIT NOT NULL,
    Flag_Date_Mismatch_Attended_Stage  BIT NOT NULL,
    CONSTRAINT FK_interviews_applications FOREIGN KEY (Application_ID) REFERENCES dbo.applications(Application_ID)
);
GO

CREATE TABLE dbo.placements (
    Placement_ID                       VARCHAR(10) NOT NULL PRIMARY KEY,
    Application_ID                     VARCHAR(12) NOT NULL,
    Candidate_ID                       VARCHAR(10) NOT NULL,
    Vacancy_ID                         VARCHAR(10) NOT NULL,
    Joining_Date                       DATE NOT NULL,
    Agreed_Monthly_Salary_LKR          INT NOT NULL,
    Placement_Fee_LKR                  INT NOT NULL,
    Replacement_Guarantee_Days         INT NOT NULL,
    Placement_Status                   NVARCHAR(40) NOT NULL,
    Days_To_Join                       INT NOT NULL,
    CONSTRAINT FK_placements_applications FOREIGN KEY (Application_ID) REFERENCES dbo.applications(Application_ID),
    CONSTRAINT FK_placements_candidates FOREIGN KEY (Candidate_ID) REFERENCES dbo.candidates(Candidate_ID),
    CONSTRAINT FK_placements_vacancies FOREIGN KEY (Vacancy_ID) REFERENCES dbo.vacancies(Vacancy_ID),
    CONSTRAINT UQ_placements_application UNIQUE (Application_ID)
);
GO

-- check the tables were created
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE' ORDER BY TABLE_NAME;

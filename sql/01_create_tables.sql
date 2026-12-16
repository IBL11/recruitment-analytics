-- Recruitment Analytics: table setup for SQL Server
-- Adjust column names once the final dataset is confirmed.

CREATE DATABASE RecruitmentAnalytics;
GO
USE RecruitmentAnalytics;
GO

CREATE TABLE Recruiters (
    RecruiterID     VARCHAR(10)  PRIMARY KEY,
    RecruiterName   VARCHAR(100) NOT NULL
);

CREATE TABLE Jobs (
    JobID           VARCHAR(10)  PRIMARY KEY,
    JobTitle        VARCHAR(100) NOT NULL,
    Department      VARCHAR(50),
    ClientCompany   VARCHAR(100)
);

CREATE TABLE Candidates (
    CandidateID     VARCHAR(10)  PRIMARY KEY,
    Gender          VARCHAR(10),
    ExperienceYears INT,
    EducationLevel  VARCHAR(50)
);

-- One row per candidate application, with the date each stage was reached
CREATE TABLE Applications (
    ApplicationID   VARCHAR(10)  PRIMARY KEY,
    CandidateID     VARCHAR(10)  REFERENCES Candidates(CandidateID),
    JobID           VARCHAR(10)  REFERENCES Jobs(JobID),
    RecruiterID     VARCHAR(10)  REFERENCES Recruiters(RecruiterID),
    Source          VARCHAR(50),          -- LinkedIn, Referral, Job board, Walk-in ...
    ApplicationDate DATE NOT NULL,
    ScreeningDate   DATE NULL,
    InterviewDate   DATE NULL,
    OfferDate       DATE NULL,
    HireDate        DATE NULL,
    InterviewScore  DECIMAL(5,2) NULL,
    FinalStatus     VARCHAR(20),          -- Hired, Rejected, Withdrawn, Offer Declined
    RejectionReason VARCHAR(100) NULL
);
GO

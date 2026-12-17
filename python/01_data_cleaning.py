"""
Recruitment Performance Analytics - Data profiling and cleaning
Author: N. L. Indumini Bhagya

What this script does
1. Loads the 6 data sheets from the raw Excel workbook
2. Profiles each table (rows, duplicates, missing values)
3. Runs integrity and business-logic checks across tables
4. Standardises types and adds quality flags + helper columns
5. Saves one clean CSV per table to data/cleaned/ (ready for SQL Server and Power BI)
6. Saves every check result to data/cleaned/data_quality_checks.csv

Rule followed: no rows are deleted. Problem rows are FLAGGED so the team can
decide per analysis whether to include them, and every decision is documented
in docs/data-quality-report.md.

Run from the project root:
    python python/01_data_cleaning.py
"""
from pathlib import Path

import numpy as np
import pandas as pd

RAW_FILE = Path("data/raw/Gamage_Recruiters_Advanced_Recruitment_Analytics_Dataset.xlsx")
OUT_DIR = Path("data/cleaned")
AS_OF_DATE = pd.Timestamp("2026-12-15")  # dataset as-of date (from START_HERE sheet)

SHEETS = ["Candidates", "Vacancies", "Applications", "Stage_History", "Interviews", "Placements"]

FUNNEL_STAGES = [
    "Applied", "Screened", "Contacted", "Shortlisted", "Interview Scheduled",
    "Interview Attended", "Selected", "Offer Accepted", "Joined",
]
EXIT_STAGES = ["Rejected", "Withdrawn", "No Response"]

# Highest age in each band, used to test if years of experience is possible
AGE_BAND_MAX = {"20-24": 24, "25-29": 29, "30-34": 34, "35-39": 39, "40+": 65}
MIN_WORK_AGE = 16

checks = []  # collected check results


def log_check(table, check, issue_rows, total_rows, action):
    checks.append({
        "Table": table,
        "Check": check,
        "Issue_Rows": int(issue_rows),
        "Total_Rows": int(total_rows),
        "Issue_Pct": round(100 * issue_rows / total_rows, 1) if total_rows else 0,
        "Action": action,
    })


# --------------------------------------------------------------------------
# 1. Load and profile
# --------------------------------------------------------------------------
def load():
    data = {s: pd.read_excel(RAW_FILE, sheet_name=s) for s in SHEETS}
    for name, df in data.items():
        # tidy text: strip spaces
        for col in df.columns:
            if df[col].dtype == object or str(df[col].dtype) == "str":
                df[col] = df[col].astype("string").str.strip()
        id_col = df.columns[0]
        log_check(name, "Exact duplicate rows", df.duplicated().sum(), len(df), "None found" if not df.duplicated().any() else "Remove")
        log_check(name, f"Duplicate {id_col}", df[id_col].duplicated().sum(), len(df), "None found" if not df[id_col].duplicated().any() else "Investigate")
        for col, n in df.isna().sum().items():
            if n:
                log_check(name, f"Missing values: {col}", n, len(df), "See report (structural, not imputed)")
    return data


# --------------------------------------------------------------------------
# 2. Referential integrity
# --------------------------------------------------------------------------
def check_integrity(d):
    C, V, A = d["Candidates"], d["Vacancies"], d["Applications"]
    log_check("Applications", "Candidate_ID not in Candidates", (~A.Candidate_ID.isin(C.Candidate_ID)).sum(), len(A), "None found")
    log_check("Applications", "Vacancy_ID not in Vacancies", (~A.Vacancy_ID.isin(V.Vacancy_ID)).sum(), len(A), "None found")
    for t in ["Stage_History", "Interviews", "Placements"]:
        log_check(t, "Application_ID not in Applications", (~d[t].Application_ID.isin(A.Application_ID)).sum(), len(d[t]), "None found")
    log_check("Applications", "Applications with no stage history", (~A.Application_ID.isin(d["Stage_History"].Application_ID)).sum(), len(A), "None found")


# --------------------------------------------------------------------------
# 3. Clean each table + add flags / helper columns
# --------------------------------------------------------------------------
def clean_candidates(C):
    age_max = C.Age_Band.map(AGE_BAND_MAX)
    C["Flag_Exp_Exceeds_Age"] = (C.Years_Experience > (age_max - MIN_WORK_AGE)).astype(int)
    C["Flag_Student_High_Exp"] = ((C.Current_Employment == "Student") & (C.Years_Experience > 5)).astype(int)
    C["Experience_Band"] = pd.cut(
        C.Years_Experience, [-0.1, 2, 5, 10, 15, 100],
        labels=["0-2 yrs", "2-5 yrs", "5-10 yrs", "10-15 yrs", "15+ yrs"],
    ).astype("string")
    log_check("Candidates", "Years_Experience impossible for Age_Band", C.Flag_Exp_Exceeds_Age.sum(), len(C), "Flagged; do not use experience for age-based insights")
    log_check("Candidates", "Student with more than 5 years experience", C.Flag_Student_High_Exp.sum(), len(C), "Flagged")
    return C


def clean_vacancies(V, P):
    V["Is_Closed"] = V.Vacancy_Status.isin(["Filled", "Cancelled"]).astype(int)
    filled = V.Vacancy_Status == "Filled"
    V["Time_To_Fill_Days"] = np.where(filled, (V.Vacancy_Close_Date - V.Vacancy_Open_Date).dt.days, np.nan)
    V["Met_Target_Fill"] = np.where(filled, (V.Time_To_Fill_Days <= V.Target_Fill_Days).astype(int), np.nan)
    still_open = V.Vacancy_Status.isin(["Open", "On Hold"])
    V["Vacancy_Age_Days"] = np.where(still_open, (AS_OF_DATE - V.Vacancy_Open_Date).dt.days, np.nan)
    # whole numbers with blanks -> nullable integers (so CSV shows 402, not 402.0)
    for col in ["Time_To_Fill_Days", "Met_Target_Fill", "Vacancy_Age_Days"]:
        V[col] = V[col].astype("Int64")

    placed = P.groupby("Vacancy_ID").size()
    V["Placements_Count"] = V.Vacancy_ID.map(placed).fillna(0).astype(int)
    V["Fill_Rate_Pct"] = (100 * V.Placements_Count / V.Vacancies_Requested).round(1)
    V["Flag_Overfilled"] = (V.Placements_Count > V.Vacancies_Requested).astype(int)
    V["Flag_Filled_No_Placement"] = (filled & (V.Placements_Count == 0)).astype(int)

    log_check("Vacancies", "Close date missing for Open/On Hold (expected)", V.Vacancy_Close_Date.isna().sum(), len(V), "Kept blank; vacancy ageing uses as-of date")
    log_check("Vacancies", "Close date missing for Filled/Cancelled", (V.Is_Closed.astype(bool) & V.Vacancy_Close_Date.isna()).sum(), len(V), "None found")
    log_check("Vacancies", "Salary_Min greater than Salary_Max", (V.Salary_Min_LKR > V.Salary_Max_LKR).sum(), len(V), "None found")
    log_check("Vacancies", "More placements than positions requested", V.Flag_Overfilled.sum(), len(V), "Flagged")
    log_check("Vacancies", "Status Filled but no placement record", V.Flag_Filled_No_Placement.sum(), len(V), "Flagged")
    return V


def clean_stage_history(S):
    S = S.sort_values(["Application_ID", "Stage_Date", "Event_ID"]).reset_index(drop=True)
    order = {s: i + 1 for i, s in enumerate(FUNNEL_STAGES)}
    S["Stage_Order"] = S.Stage.map(order).astype("Int64")  # exit stages stay blank
    S["Stage_Type"] = np.where(S.Stage.isin(EXIT_STAGES), "Exit", "Funnel")
    S["Days_From_Previous_Stage"] = S.groupby("Application_ID").Stage_Date.diff().dt.days.astype("Int64")
    S = S.drop(columns=["Stage_Notes"])  # same text in every row, no value

    log_check("Stage_History", "Same stage recorded twice for an application", S.duplicated(["Application_ID", "Stage"]).sum(), len(S), "None found")
    first = S.groupby("Application_ID").Stage.first()
    log_check("Stage_History", "First stage is not 'Applied'", (first != "Applied").sum(), len(first), "None found")
    log_check("Stage_History", "Stage date earlier than previous stage", (S.Days_From_Previous_Stage < 0).sum(), len(S), "None found")
    return S


def clean_applications(A, V, S, I):
    A["Application_Month"] = A.Application_Date.dt.to_period("M").dt.to_timestamp()

    # Funnel flags: did the application EVER reach each stage? (source: Stage_History)
    reached = pd.crosstab(S.Application_ID, S.Stage).clip(upper=1)
    for stage in FUNNEL_STAGES + EXIT_STAGES:
        col = "Reached_" + stage.replace(" ", "_")
        A[col] = A.Application_ID.map(reached[stage]).fillna(0).astype(int)

    A["Outcome_Group"] = np.select(
        [
            A.Current_Stage == "Joined",
            A.Current_Stage.isin(["Selected", "Offer Accepted"]),
            A.Current_Stage == "Rejected",
            A.Current_Stage == "Withdrawn",
            A.Current_Stage == "No Response",
        ],
        ["Hired", "Offer Stage", "Rejected", "Withdrawn", "No Response"],
        default="In Progress",
    )

    # Salary expectation vs the vacancy's salary range
    v = A[["Vacancy_ID"]].merge(V[["Vacancy_ID", "Salary_Min_LKR", "Salary_Max_LKR", "Vacancy_Open_Date", "Vacancy_Close_Date"]], on="Vacancy_ID", how="left")
    A["Salary_Alignment"] = np.select(
        [A.Salary_Expectation_LKR < v.Salary_Min_LKR, A.Salary_Expectation_LKR > v.Salary_Max_LKR],
        ["Below Range", "Above Range"], default="Within Range",
    )
    A["Days_In_Process"] = (A.Last_Updated_Date - A.Application_Date).dt.days

    # Quality flags
    A["Flag_Reapplication"] = A.duplicated(["Candidate_ID", "Vacancy_ID"], keep=False).astype(int)
    outside = (A.Application_Date < v.Vacancy_Open_Date) | (A.Application_Date > v.Vacancy_Close_Date)
    A["Flag_Outside_Vacancy_Window"] = outside.fillna(False).astype(int)
    reason = A.Rejection_or_Withdrawal_Reason
    conflict = (
        ((reason == "Failed interview") & (A.Reached_Interview_Attended == 0))
        | ((reason == "No response") & (A.Current_Stage != "No Response"))
        | ((reason == "Candidate withdrew") & (A.Current_Stage != "Withdrawn"))
    )
    A["Flag_Reason_Stage_Conflict"] = conflict.fillna(False).astype(int)

    # Checks
    last = S.groupby("Application_ID").Stage.last()
    log_check("Applications", "Current_Stage differs from last Stage_History stage", (A.Current_Stage != A.Application_ID.map(last)).sum(), len(A), "None found")
    log_check("Applications", "Reason missing for active/positive stages (expected)", reason.isna().sum(), len(A), "Kept blank; reason only applies to exit stages")
    log_check("Applications", "Same candidate applied to same vacancy more than once", A.Flag_Reapplication.sum(), len(A), "Kept as re-applications (different dates/sources); flagged")
    log_check("Applications", "Application date outside vacancy open-close window", A.Flag_Outside_Vacancy_Window.sum(), len(A), "Flagged; not removed (would remove ~half the data)")
    log_check("Applications", "Rejection reason contradicts stage", A.Flag_Reason_Stage_Conflict.sum(), len(A), "Flagged; use reasons with caution")
    log_check("Applications", "CV score or skills match outside 0-100", ((A.CV_Screening_Score < 0) | (A.CV_Screening_Score > 100) | (A.Skills_Match_Pct < 0) | (A.Skills_Match_Pct > 100)).sum(), len(A), "None found")
    return A


def clean_interviews(I, A, S):
    I["Is_Attended"] = (I.Attendance_Status == "Attended").astype(int)
    lu = I.Application_ID.map(A.set_index("Application_ID").Last_Updated_Date)
    I["Flag_Date_After_Last_Update"] = (I.Scheduled_Date > lu).astype(int)
    att_stage = S[S.Stage == "Interview Attended"].set_index("Application_ID").Stage_Date
    I["Flag_Date_Mismatch_Attended_Stage"] = ((I.Is_Attended == 1) & (I.Scheduled_Date != I.Application_ID.map(att_stage))).astype(int)

    log_check("Interviews", "Score/feedback missing when not attended (expected)", I.Interview_Score.isna().sum(), len(I), "Kept blank; no score without an interview")
    log_check("Interviews", "Score missing for attended interview", ((I.Is_Attended == 1) & I.Interview_Score.isna()).sum(), len(I), "None found")
    log_check("Interviews", "Interview date after application's last update", I.Flag_Date_After_Last_Update.sum(), len(I), "Flagged")
    log_check("Interviews", "Attended interview date differs from 'Interview Attended' stage date", I.Flag_Date_Mismatch_Attended_Stage.sum(), int(I.Is_Attended.sum()), "Flagged; use Stage_History dates for timing")
    return I


def clean_placements(P, A, S):
    app = A.set_index("Application_ID")
    P["Days_To_Join"] = (P.Joining_Date - P.Application_ID.map(app.Application_Date)).dt.days
    joined = S[S.Stage == "Joined"].Application_ID
    log_check("Placements", "Placement without 'Joined' stage (and vice versa)", (~P.Application_ID.isin(joined)).sum() + (~joined.isin(P.Application_ID)).sum(), len(P), "None found")
    log_check("Placements", "Candidate/Vacancy differs from application", ((P.Candidate_ID != P.Application_ID.map(app.Candidate_ID)) | (P.Vacancy_ID != P.Application_ID.map(app.Vacancy_ID))).sum(), len(P), "None found")
    return P


# --------------------------------------------------------------------------
# 4. Save
# --------------------------------------------------------------------------
def save(d):
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for name, df in d.items():
        out = df.copy()
        for col in out.columns:
            if pd.api.types.is_datetime64_any_dtype(out[col]):
                out[col] = out[col].dt.strftime("%Y-%m-%d")
        out.to_csv(OUT_DIR / f"{name.lower()}_clean.csv", index=False, encoding="utf-8")
        print(f"  saved {name.lower()}_clean.csv  ({len(out):,} rows, {out.shape[1]} cols)")
    pd.DataFrame(checks).to_csv(OUT_DIR / "data_quality_checks.csv", index=False)
    print(f"  saved data_quality_checks.csv  ({len(checks)} checks)")


def main():
    print("Loading raw workbook ...")
    d = load()
    check_integrity(d)
    d["Candidates"] = clean_candidates(d["Candidates"])
    d["Stage_History"] = clean_stage_history(d["Stage_History"])
    d["Placements"] = clean_placements(d["Placements"], d["Applications"], d["Stage_History"])
    d["Vacancies"] = clean_vacancies(d["Vacancies"], d["Placements"])
    d["Applications"] = clean_applications(d["Applications"], d["Vacancies"], d["Stage_History"], d["Interviews"])
    d["Interviews"] = clean_interviews(d["Interviews"], d["Applications"], d["Stage_History"])
    print("Saving cleaned files ...")
    save(d)

    issues = [c for c in checks if c["Issue_Rows"] and c["Action"] not in ("None found",)]
    print("\nChecks with findings:")
    for c in issues:
        print(f"  [{c['Table']}] {c['Check']}: {c['Issue_Rows']} of {c['Total_Rows']} ({c['Issue_Pct']}%)")


if __name__ == "__main__":
    main()

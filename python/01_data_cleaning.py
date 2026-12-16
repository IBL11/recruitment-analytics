"""Clean the raw recruitment dataset and save it to data/cleaned/.

Run from the project root:
    python python/01_data_cleaning.py data/raw/recruitment_data.csv
"""
import sys
from pathlib import Path

import pandas as pd

DATE_COLS = ["ApplicationDate", "ScreeningDate", "InterviewDate", "OfferDate", "HireDate"]


def clean(df: pd.DataFrame) -> pd.DataFrame:
    # 1. Tidy column names
    df.columns = df.columns.str.strip()

    # 2. Remove exact duplicates
    before = len(df)
    df = df.drop_duplicates()
    print(f"Removed {before - len(df)} duplicate rows")

    # 3. Convert dates
    for col in DATE_COLS:
        if col in df.columns:
            df[col] = pd.to_datetime(df[col], errors="coerce")

    # 4. Tidy text columns
    for col in df.select_dtypes(include="object").columns:
        df[col] = df[col].str.strip()

    # 5. Report missing values (decide how to handle each column as a team)
    print("\nMissing values per column:")
    print(df.isna().sum())

    # 6. Helper column: days from application to hire
    if {"ApplicationDate", "HireDate"} <= set(df.columns):
        df["TimeToHireDays"] = (df["HireDate"] - df["ApplicationDate"]).dt.days

    return df


def main() -> None:
    src = Path(sys.argv[1] if len(sys.argv) > 1 else "data/raw/recruitment_data.csv")
    out = Path("data/cleaned") / f"{src.stem}_cleaned.csv"
    df = clean(pd.read_csv(src))
    df.to_csv(out, index=False)
    print(f"\nSaved {len(df)} rows to {out}")


if __name__ == "__main__":
    main()

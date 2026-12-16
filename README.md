# Recruitment Performance Analytics & Candidate Conversion Dashboard

Analysis of Gamage Recruiters' recruitment data to find ways to improve the recruitment process, candidate selection, interview conversion rates and overall recruitment performance.

**Duration:** 7 working days
**Tools:** Microsoft Excel, SQL Server (SSMS), Python, Power BI

## Team

| Member | Main responsibilities |
|---|---|
| N. L. Indumini Bhagya | Data cleaning (Python), funnel SQL, time-to-hire EDA, dashboard pages 1 & 3, recommendations, report |
| Member 2 | SQL Server tables, source/recruiter SQL, score & rejection EDA, dashboard page 2 & slicers, slides |

## Business questions

1. Where do candidates drop out of the funnel (Application → Screening → Interview → Offer → Hired)?
2. Which sources bring the best hires?
3. Which recruiters and job roles convert best, and which are slow?
4. How long does hiring take, and where are the delays?
5. Why do candidates reject offers?

## KPIs

- Stage-to-stage conversion rate
- Interview-to-offer %
- Offer acceptance %
- Time-to-hire (days)
- Source performance (hires and quality per source)
- Recruiter performance

## Folder structure

```
recruitment-analytics/
├── data/
│   ├── raw/          original dataset (do not edit)
│   └── cleaned/      output of the cleaning script
├── sql/              table scripts and analysis queries
├── python/           cleaning script and EDA notebooks
├── powerbi/          .pbix dashboard
├── reports/          management report and slides
└── docs/             project plan
```

## How we work

- Each member works on their own branch, e.g. `bhagya-sql`, `member2-eda`.
- Merge into `main` through a pull request; the other member reviews it.
- Commit at the end of every day with a clear message, e.g. `Added funnel conversion queries`.
- Write findings in `docs/insights-log.md` as soon as you find them.

See [docs/project-plan.md](docs/project-plan.md) for the day-by-day plan.

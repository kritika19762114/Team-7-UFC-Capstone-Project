# What Makes a Winning UFC Fighter?
### A Data-Driven Scouting and Matchmaking Guide

**Major Capstone Project | Data Analytics for Managers Using Python**
Post Graduate Diploma in Management (PGDM), Term II, Academic Year 2026-27
Fortune Institute of International Business (FIIB), New Delhi
Submitted to: Professor Wajid Ali

---

## Learning Team 7

| S.No | Name | Roll No. |
|---|---|---|
| 1 | Diksha Asija | 26PGDM068 |
| 2 | Shubham Kumar | 26PGDM089 |
| 3 | Yash Sobti | 26PGDM095 |
| 4 | Mayank Raj | 26PGDM098 |
| 5 | Kritika | 26PGDM139 |

---

## Project overview

This project acts as the analytics unit for a fight promotion's **Head of Talent Scouting and Matchmaking**. Using the records, body measurements and UFC fight statistics of **4,111 fighters**, we test which factors actually go with winning and give the scouting team a quick, fair way to shortlist fighters.

The analysis is done in **Python** (cleaning, charts, correlation, regression, PCA) and **SQL** (a four-table SQLite database with 18 shortlist queries).

## Business problems

| No. | Business problem | Main technique |
|---|---|---|
| 1 | Do size and reach go with winning? | Correlation, regression with a control variable |
| 2 | Which fighting style wins more? | Group summaries, multiple regression, moderation test |
| 3 | Does experience or age help or hurt? | Group summaries, negative regression |
| 4 | How well can one number predict win rate? | scikit-learn regression, R-squared, MAE, residuals |
| 5 | Can eight statistics become a scouting scorecard? | PCA, segments, Grappling Index |
| 6 | How do we pull shortlists from a database? | SQLite: keys, JOINs, subqueries, export to Python |

## Key findings

- **Age matters most:** fighters under 30 win 83.3% of their fights against 64.4% for fighters aged 45+ (age explains 22% of win rate).
- **Striking output helps:** the busiest quarter of strikers wins 74.2% against 65.0% for the least active quarter.
- **Grappling adds on top:** each extra takedown per 15 minutes adds about 0.9 points of win rate, even after striking and age.
- **"Complete" fighters win most:** fighters above average in both grappling and striking win 73.2% against 65.3% for fighters below average on both.
- **Size and stance barely matter:** height explains 0.02% and reach 0.3% of win rate; southpaw (70.3%) and orthodox (69.9%) fighters are level.

**Main recommendation:** a three-step scouting screen (striking output, then grappling, then age and career stage), starting with the 10-name SQL prospect shortlist.

> These are associations, not proven causes. The best model explains 27% of win rate, so the scorecard supports scouts' judgement rather than replacing it.

---

## Repository contents

| File | Description |
|---|---|
| `Team7_UFC_Capstone_Python_SQL.ipynb` | Colab notebook: Python first, then SQL; 157 code steps, each with a heading and an inference |
| `UFC_Fighters_Master.xlsx` | Master workbook: original data, cleaned data, data dictionary, cleaning log, quality checks, missing and extreme values, summary tables |
| `Team7_UFC_SQL_Queries.sql` | SQLite script: database design (primary and foreign keys) and all queries |
| `Team7_UFC_Capstone_Report.docx` / `.pdf` | Final capstone report |
| `README.md` | This file |

## How to run the notebook

1. Open the notebook in Google Colab: **[Team 7 Colab notebook](https://colab.research.google.com/drive/1aVc9vlM_Ye_RR-RN-2h7hKB-6xsNhXM8?usp=sharing)** (or upload `Team7_UFC_Capstone_Python_SQL.ipynb` via *File > Upload notebook*).
2. Click the folder icon on the left and upload `UFC_Fighters_Master.xlsx`.
3. Click **Runtime > Run all**.

All libraries used come pre-installed in Colab: pandas, NumPy, Matplotlib, Seaborn, SciPy, statsmodels, scikit-learn and sqlite3.

## Notebook structure

| Part | Notebook steps |
|---|---|
| Python basics and data structures | 1-18 |
| Descriptive statistics and first charts | 19-33 |
| Data quality, outliers and missing values | 34-56 |
| Group summaries and advanced charts | 57-81 |
| Correlation and regression | 82-121 |
| PCA scouting scorecard | 122-134 |
| SQL database and queries | 135-156 |

---

## Dataset

- **Name:** UFC Fighters Statistics
- **Source:** Kaggle, uploaded by asaniczka; scraped from ufcstats.com
- **Link:** https://www.kaggle.com/datasets/asaniczka/ufc-fighters-statistics
- **Licence:** [ODC Attribution License (ODC-By) v1.0](https://opendatacommons.org/licenses/by/1-0/index.html)
- **Size:** 4,111 fighters, 18 original variables (29 after cleaning)

## Data limitations

- Win rate covers the whole MMA career, while fight statistics cover UFC bouts only.
- No opponent quality, fight dates or gender column in the data.
- Age is measured today, not at fight time.
- Reach is missing for 47% of fighters, so it was left blank rather than filled.

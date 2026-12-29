# Job market analysis

![SQL](https://img.shields.io/badge/Language-SQL-blue)
![DuckDB](https://img.shields.io/badge/Database-DuckDB-yellow)
![MotherDuck](https://img.shields.io/badge/Cloud-MotherDuck-orange)
[![License: MIT](https://img.shields.io/badge/License-MIT-green)](LICENSE)

Which skills do employers in the USA ask data scientists for, and which ones come with the highest salaries? I answer these questions with SQL. The data covers 1.6 million job postings from January 2023 to June 2025, and 124,438 of them are for data scientists in the USA.

## Results

| Rank | Most in demand (% of postings) | Highest median yearly salary (USD) | Highest optimal score |
|---|---|---|---|
| 1 | Python (66.7%) | Express (157,000) | Python (1.000) |
| 2 | SQL (46.9%) | Airflow (148,000) | SQL (0.753) |
| 3 | R (39.1%) | PyTorch (142,500) | R (0.579) |
| 4 | Tableau (20.5%) | BigQuery (140,885) | Tableau (0.281) |
| 5 | AWS (17.0%) | Looker (140,625) | AWS (0.255) |

The optimal score combines demand and salary, and the best skill scores 1. Demand here counts only the postings that list a yearly salary:

```math
\text{optimal score} = \frac{\text{demand} \times \text{median salary}}{\max\left(\text{demand} \times \text{median salary}\right)}
```

- **Python, SQL and R lead by far.** No other skill appears in more than 21% of the postings.
- **The best-paid skills are not the most common ones.** None of the five skills with the highest median salary is in the top five for demand.
- **High salaries pull the average up.** For 23 of the 25 best-paid skills, the mean salary is above the median, so I rank by the median.

## How it works

```mermaid
flowchart LR
    A[("All job postings<br/>1.6 million")] --> B["Clean the location,<br/>keep US postings<br/>for data scientists<br/>124,438 postings"]
    B --> C["Most in-demand skills"]
    B --> D["Keep postings with<br/>a yearly salary<br/>10,826 postings"]
    D --> E["Highest-paying skills"]
    D --> F["Optimal skills"]
```

| Script | Question |
|---|---|
| [`top_skills_us_data_scientists.sql`](top_skills_us_data_scientists.sql) | Which skills do the postings ask for most? |
| [`top_paying_skills_us_data_scientists.sql`](top_paying_skills_us_data_scientists.sql) | Which skills have the highest median salary? |
| [`optimal_skills_us_data_scientists.sql`](optimal_skills_us_data_scientists.sql) | Which skills score best on demand and salary together? |

To run them, connect to the course database as described in [How to Run SQL](https://github.com/lukebarousse/SQL_Data_Engineering_Course#how-to-run-sql).

## Data

The database has four tables:

- **`job_postings_fact`** (fact table): one row per job posting.
- **`company_dim`** (dimension table): one row per company. My scripts don't need it.
- **`skills_dim`** (dimension table): one row per skill id, with the skill's name and type.
- **`skills_job_dim`** (bridge table): one row for each skill that a posting asks for. A posting can ask for many skills, and a skill can appear in many postings, so this table connects the two.

```mermaid
%%{init: {"er": {"entityPadding": 8}}}%%
erDiagram
    job_postings_fact }o--|| company_dim : "posted by"
    job_postings_fact ||--o{ skills_job_dim : "asks for"
    skills_dim ||--o{ skills_job_dim : "appears in"
    job_postings_fact {
        integer job_id PK
        integer company_id FK
        varchar job_title_short
        varchar job_title
        varchar job_location
        varchar job_via
        varchar job_schedule_type
        boolean job_work_from_home
        varchar search_location
        timestamp job_posted_date
        boolean job_no_degree_mention
        boolean job_health_insurance
        varchar job_country
        varchar salary_rate
        double salary_year_avg
        double salary_hour_avg
    }
    company_dim {
        integer company_id PK
        varchar name
        varchar link
        varchar link_google
        varchar thumbnail
    }
    skills_job_dim {
        integer job_id PK, FK
        integer skill_id PK, FK
    }
    skills_dim {
        integer skill_id PK
        varchar skills
        varchar type
    }
```

PK is the primary key and FK is a foreign key.

### Problems in the data and how I handled them

- **Wrong country.** Some US postings have Sudan as their country, so I also check the location for "United States", a state name or a state abbreviation.
- **Untidy locations.** I remove endings such as "(+1 other)" before I check the location.
- **Duplicate skills.** Some skills, such as SAS, have two ids. I count each posting once per skill.
- **Missing salaries.** Only 8.7% of the US data scientist postings list a yearly salary. The two salary scripts use only those postings, and only skills that appear in at least 100 of them.

### Limitations

- Most postings list no salary, and they may pay differently from the ones that do.
- Some skill names are also ordinary words (express, spark, go), so their counts may include false matches. I did not check this.
- The optimal score mostly follows demand, because demand varies much more than salary.
- Senior data scientists (a separate title in the data) and hourly pay are not included.

## Tools

DuckDB and MotherDuck. SQL used: CTEs, joins across three tables, scalar subqueries, `COUNT(DISTINCT ...)`, `MEDIAN`, `HAVING` and string functions.

## Credit

The data and the idea for the three questions come from Luke Barousse's [SQL for Data Engineering](https://github.com/lukebarousse/SQL_Data_Engineering_Course) course, which asks them about remote data engineer jobs. The queries, the data cleaning and the findings here are my own.

## License

[MIT](LICENSE). It covers my code and text, but not the course data.

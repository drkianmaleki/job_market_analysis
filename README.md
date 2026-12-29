# Job market analysis

I use SQL to answer my own questions about the data job market,
based on 1.6 million job postings from January 2023 to June 2025.

| Script | Question | Answer |
|---|---|---|
| `top_skills_us_data_scientists.sql` | Which skills do US data scientist postings ask for most? | Python (67%), SQL (47%) and R (39%) |
| `top_paying_skills_us_data_scientists.sql` | Which skills have the highest median salary in US data scientist postings? | express (157k), airflow (148k) and pytorch (142.5k) |
| `optimal_skills_us_data_scientists.sql` | Which skills score best when demand and median salary are combined? | Python (1.0), SQL (0.75) and R (0.58) |

**Tools:** DuckDB, MotherDuck

**Data:** from Luke Barousse's [SQL for Data Engineering](https://github.com/lukebarousse/SQL_Data_Engineering_Course) course. The questions are my own.
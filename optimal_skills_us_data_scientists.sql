/*
What are the most optimal skills for a data scientist in US based on demand and salary?


Assumptions
1- Postings run from January 2023 to June 2025
2- Senior roles are a separate title for example "Data Scientist" != "Senior Data Scientist"
3- Some US job posting have Sudan as their country 
4- If a posting says 'Anywhere' and its job country is not USA, it is left out
5- Note that only 10,826 of the 124,438 (top_skills_us_data_scientists.sql) postings (8.7%) list a yearly salary and hourly pay are not included.

IMPORTANT LIMITATION:
Some skill names are also ordinary words (express, spark, go), so their counts may include false matches. 
This is not checked here.
*/


WITH 
    cleaned_postings AS (
        -- Remove endings such as '(+1 other)' from the location
        SELECT
            job_id,
            job_title_short,
            job_country,
            TRIM(SPLIT_PART(job_location, '(', 1)) AS clean_location,
            salary_year_avg
        FROM job_postings_fact
    ),

    US_Data_Scientists_postings AS (
        SELECT 
            job_id,
            salary_year_avg
        FROM cleaned_postings AS cp
        WHERE
            LOWER(cp.job_title_short) = 'data scientist'
            AND
            salary_year_avg IS NOT NULL
            AND -- This has to be done because some of the US job postings have other countries (such as Sudan) as job_country.
            (   
                LOWER(cp.job_country)
                    IN (
                        'united states',
                        'united states of america',
                        'usa',
                        'us',
                        'u.s.',
                        'u.s.a.'
                        )
                OR cp.clean_location LIKE 'United States%'
                OR  (
                        cp.clean_location LIKE '%, __'
                        AND
                        RIGHT(cp.clean_location, 2)
                            IN (
                                'AL','AK','AZ','AR','CA','CO','CT','DE','FL','GA',
                                'HI','ID','IL','IN','IA','KS','KY','LA','ME','MD',
                                'MA','MI','MN','MS','MO','MT','NE','NV','NH','NJ',
                                'NM','NY','NC','ND','OH','OK','OR','PA','RI','SC',
                                'SD','TN','TX','UT','VT','VA','WA','WV','WI','WY','DC'
                                )
                    )
                OR cp.clean_location
                    IN (
                        'Alabama','Alaska','Arizona','Arkansas','California',
                        'Colorado','Connecticut','Delaware','Florida','Georgia',
                        'Hawaii','Idaho','Illinois','Indiana','Iowa',
                        'Kansas','Kentucky','Louisiana','Maine','Maryland',
                        'Massachusetts','Michigan','Minnesota','Mississippi','Missouri',
                        'Montana','Nebraska','Nevada','New Hampshire','New Jersey',
                        'New Mexico','New York','North Carolina','North Dakota','Ohio',
                        'Oklahoma','Oregon','Pennsylvania','Rhode Island','South Carolina',
                        'South Dakota','Tennessee','Texas','Utah','Vermont',
                        'Virginia','Washington','West Virginia','Wisconsin','Wyoming',
                        'District of Columbia'
                        )

                
            )
    ),    
    posting_skills AS (
        -- we want to have one row per posting and skill. DISTINCT should be used because some skills (e.g. sas) have two ids in skills_dim.
        SELECT DISTINCT
            j.job_id,
            sd.skills,
            j.salary_year_avg
        FROM
            US_Data_Scientists_postings AS j
            INNER JOIN skills_job_dim AS sjd
                ON j.job_id = sjd.job_id
            INNER JOIN skills_dim AS sd
                ON sd.skill_id = sjd.skill_id
    ),
    skills_stats AS (
        SELECT 
            j.skills,
            COUNT(*) AS demand_count, 
            ROUND( MEDIAN(j.salary_year_avg) ,2) AS median_salary
        FROM     
            posting_skills AS j
        GROUP BY j.skills
        HAVING COUNT(*) >= 100

    )

SELECT 
    skills,
    demand_count,
    median_salary,
    ROUND(
        demand_count * median_salary
        / (SELECT MAX(demand_count * median_salary) 
        FROM skills_stats), 3
        ) AS optimal_score
FROM 
    skills_stats

ORDER BY 
    optimal_score DESC,
    demand_count DESC,
    skills 
LIMIT 25
;


/*
┌──────────────┬──────────────┬───────────────┬───────────────┐
│    skills    │ demand_count │ median_salary │ optimal_score │
│   varchar    │    int64     │    double     │    double     │
├──────────────┼──────────────┼───────────────┼───────────────┤
│ python       │         7838 │      130500.0 │           1.0 │
│ sql          │         5928 │      130000.0 │         0.753 │
│ r            │         4626 │      127962.0 │         0.579 │
│ tableau      │         2300 │      125000.0 │         0.281 │
│ aws          │         1965 │      132500.0 │         0.255 │
│ spark        │         1667 │      137000.0 │         0.223 │
│ tensorflow   │         1289 │      137500.0 │         0.173 │
│ azure        │         1343 │      130000.0 │         0.171 │
│ pytorch      │         1041 │      142500.0 │         0.145 │
│ sas          │         1166 │     121231.25 │         0.138 │
│ java         │         1122 │      125000.0 │         0.137 │
│ excel        │         1124 │      113263.5 │         0.124 │
│ hadoop       │          938 │      129890.0 │         0.119 │
│ pandas       │          816 │      136740.0 │         0.109 │
│ scala        │          763 │      140000.0 │         0.104 │
│ power bi     │          919 │      115000.0 │         0.103 │
│ scikit-learn │          721 │      138500.0 │         0.098 │
│ numpy        │          603 │      140000.0 │         0.083 │
│ snowflake    │          654 │      126000.0 │         0.081 │
│ databricks   │          637 │      125000.0 │         0.078 │
│ go           │          558 │      140000.0 │         0.076 │
│ git          │          585 │      125000.0 │         0.071 │
│ oracle       │          585 │      125000.0 │         0.071 │
│ gcp          │          573 │      127275.2 │         0.071 │
│ matlab       │          526 │      137400.0 │         0.071 │
└──────────────┴──────────────┴───────────────┴───────────────┘
The optimal score is calculated by multiplying demand_count and median_salary and then normalized.
Python scores the highest, thanks to its high demand followed by sql and R.
The top 6 scores appear in the same order as demand_count while other move a few spots. It makes sense because higher demand should result in higher score.
The score becomes useful when the demand is not too high and gives us an insight into the mid section of the top 25 skills.
For example, pytorch has lower demand than sas, java and excel but thanks to its higher median, it scores higher.


*/
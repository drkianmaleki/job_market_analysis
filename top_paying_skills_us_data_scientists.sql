/*
What are the highest-paying skills for Data Scientists in USA job market?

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
    )

SELECT 
    j.skills,
    COUNT(*) AS demand_count, 
    (SELECT COUNT(*) FROM US_Data_Scientists_postings) AS total_job_postings,
    ROUND( 100.0 * COUNT(*) /  
    (SELECT COUNT(*) FROM US_Data_Scientists_postings )
    , 2 ) AS pct_of_postings,
    ROUND (MEDIAN(j.salary_year_avg) ,2) AS median_salary,
    ROUND (AVG(j.salary_year_avg) ,2) AS mean_salary,
    ROUND (AVG(j.salary_year_avg) -  MEDIAN(j.salary_year_avg) ) AS mean_minus_median
FROM 
    posting_skills AS j

GROUP BY j.skills
HAVING COUNT(*) >= 100
ORDER BY median_salary DESC,
    demand_count DESC
LIMIT 25
;


/*
┌──────────────┬──────────────┬────────────────────┬─────────────────┬───────────────┬─────────────┬───────────────────┐
│    skills    │ demand_count │ total_job_postings │ pct_of_postings │ median_salary │ mean_salary │ mean_minus_median │
│   varchar    │    int64     │       int64        │     double      │    double     │   double    │      double       │
├──────────────┼──────────────┼────────────────────┼─────────────────┼───────────────┼─────────────┼───────────────────┤
│ express      │          174 │              10826 │            1.61 │      157000.0 │   163549.01 │            6549.0 │
│ airflow      │          227 │              10826 │             2.1 │      148000.0 │   152754.02 │            4754.0 │
│ pytorch      │         1041 │              10826 │            9.62 │      142500.0 │   147919.06 │            5419.0 │
│ bigquery     │          192 │              10826 │            1.77 │      140885.0 │   145709.53 │            4825.0 │
│ looker       │          233 │              10826 │            2.15 │      140625.0 │   152700.56 │           12076.0 │
│ scala        │          763 │              10826 │            7.05 │      140000.0 │   148974.89 │            8975.0 │
│ numpy        │          603 │              10826 │            5.57 │      140000.0 │   145157.01 │            5157.0 │
│ go           │          558 │              10826 │            5.15 │      140000.0 │   147038.27 │            7038.0 │
│ pyspark      │          359 │              10826 │            3.32 │      140000.0 │   142270.64 │            2271.0 │
│ kubernetes   │          286 │              10826 │            2.64 │      140000.0 │   144821.59 │            4822.0 │
│ scikit-learn │          721 │              10826 │            6.66 │      138500.0 │   145677.74 │            7178.0 │
│ tensorflow   │         1289 │              10826 │           11.91 │      137500.0 │   144956.29 │            7456.0 │
│ matlab       │          526 │              10826 │            4.86 │      137400.0 │   137144.05 │            -256.0 │
│ redshift     │          189 │              10826 │            1.75 │      137300.0 │    141345.9 │            4046.0 │
│ spark        │         1667 │              10826 │            15.4 │      137000.0 │   147354.47 │           10354.0 │
│ pandas       │          816 │              10826 │            7.54 │      136740.0 │   140277.91 │            3538.0 │
│ jupyter      │          247 │              10826 │            2.28 │      135519.0 │   139238.55 │            3720.0 │
│ c#           │          143 │              10826 │            1.32 │      135000.0 │   131467.55 │           -3532.0 │
│ matplotlib   │          331 │              10826 │            3.06 │      133250.0 │    133879.2 │             629.0 │
│ aws          │         1965 │              10826 │           18.15 │      132500.0 │   139631.13 │            7131.0 │
│ python       │         7838 │              10826 │            72.4 │      130500.0 │   140612.96 │           10113.0 │
│ sql          │         5928 │              10826 │           54.76 │      130000.0 │   139220.15 │            9220.0 │
│ azure        │         1343 │              10826 │           12.41 │      130000.0 │   135760.74 │            5761.0 │
│ keras        │          353 │              10826 │            3.26 │      130000.0 │    137665.0 │            7665.0 │
│ linux        │          310 │              10826 │            2.86 │      130000.0 │   143848.52 │           13849.0 │
└──────────────┴──────────────┴────────────────────┴─────────────────┴───────────────┴─────────────┴───────────────────┘
In the mentioned job market, express with median (mean) of 157 k (~164k) has the highest median followed by airflow and pytorch.

23 out of 25 of the skills with highest median have higher mean than median (the exceptions are c# and matlab).
This means that in these 23 skills there are some high salary postings that drags the mean up.
*/
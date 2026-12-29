/*
what are the most in-demand skills for a data scientist role in USA job market?

Assumptions
1- Postings run from January 2023 to June 2025
2- Senior roles are a separate title for example "Data Scientist" != "Senior Data Scientist"
3- The total_job_postings includes postings that list no skills. 20,986 of the 124,438 postings list no skills.
4- Some US job posting have Sudan as their country 
5- If a posting says 'Anywhere' and its job country is not USA, it is left out
*/


WITH 
    cleaned_postings AS (
        -- Remove endings such as '(+1 other)' from the location
        SELECT
            job_id,
            job_title_short,
            job_country,
            TRIM(SPLIT_PART(job_location, '(', 1)) AS clean_location
        FROM job_postings_fact
    ),

    US_Data_Scientists_postings AS (
        SELECT job_id
        FROM cleaned_postings AS cp
        WHERE
            LOWER(cp.job_title_short) = 'data scientist'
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
    )

SELECT 
    sd.skills,
    COUNT(DISTINCT j.job_id) AS demand_count,  -- DISTINCT: some skills (e.g. sas) have two ids in skills_dim, so without it, one posting could be counted twice for the same skill.
    (SELECT COUNT(*) FROM US_Data_Scientists_postings) AS total_job_postings,
    ROUND( 100.0 * COUNT(DISTINCT j.job_id) /  
    (SELECT COUNT(*) FROM US_Data_Scientists_postings )
     , 2 ) AS pct_of_postings

FROM 
    US_Data_Scientists_postings AS j    
    INNER JOIN skills_job_dim AS sjd
        ON j.job_id = sjd.job_id
    INNER JOIN skills_dim AS sd
        ON sd.skill_id = sjd.skill_id

GROUP BY sd.skills
ORDER BY demand_count DESC
LIMIT 10
;



/*
┌────────────┬──────────────┬────────────────────┬─────────────────┐
│   skills   │ demand_count │ total_job_postings │ pct_of_postings │
│  varchar   │    int64     │       int64        │     double      │
├────────────┼──────────────┼────────────────────┼─────────────────┤
│ python     │        82979 │             124438 │           66.68 │
│ sql        │        58346 │             124438 │           46.89 │
│ r          │        48677 │             124438 │           39.12 │
│ tableau    │        25546 │             124438 │           20.53 │
│ aws        │        21161 │             124438 │           17.01 │
│ spark      │        18807 │             124438 │           15.11 │
│ tensorflow │        15236 │             124438 │           12.24 │
│ azure      │        14566 │             124438 │           11.71 │
│ java       │        13790 │             124438 │           11.08 │
│ sas        │        13358 │             124438 │           10.73 │
└────────────┴──────────────┴────────────────────┴─────────────────┘


Finding: 
The total number of job posting for Data Scientist in USA is 124438 and Python appears in 82979 of them.
Python is in 66.68% of the job postings, followed by SQL at 46.89% 
*/
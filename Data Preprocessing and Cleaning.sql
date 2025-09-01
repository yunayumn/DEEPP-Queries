-- Creating a database for the dataset

CREATE TABLE main.oct_2019 AS 
SELECT * FROM read_csv_auto('D:\DATA\Cosmetics Ecommerce\2019-Oct.csv')

CREATE TABLE main.nov_2019 AS 
SELECT * FROM read_csv_auto('D:\DATA\Cosmetics Ecommerce\2019-Nov.csv')

CREATE TABLE main.dec_2019 AS 
SELECT * FROM read_csv_auto('D:\DATA\Cosmetics Ecommerce\2019-Dec.csv')

CREATE TABLE main.jan_2020 AS 
SELECT * FROM read_csv_auto('D:\DATA\Cosmetics Ecommerce\2020-Jan.csv')

CREATE TABLE main.feb_2020 AS
SELECT * FROM read_csv_auto('D:\DATA\Cosmetics Ecommerce\2020-Feb.csv')

-- Time for Exploratory Data Analysis!

-- Data merging from two tables

SELECT
	event_time,
	event_type,
	product_id,
	category_id,
	category_code,
	brand,
	price,
	user_id,
	user_session
FROM
	cosmeticsecommerce.main.jan_2020
UNION
SELECT
	event_time,
	event_type,
	product_id,
	category_id,
	category_code,
	brand,
	price,
	user_id,
	user_session
FROM
	cosmeticsecommerce.main.feb_2020;

-- Counting unique rows

WITH all_events AS (
    SELECT event_time
    FROM cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT event_time
    FROM cosmeticsecommerce.main.feb_2020
)
SELECT COUNT(DISTINCT event_time)
FROM all_events;

-- Unique rows: 3.534.945

-- Checking data head

WITH all_events AS (
    SELECT *
    FROM cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT *
    FROM cosmeticsecommerce.main.feb_2020
)
SELECT
	*
FROM all_events
LIMIT 10;

-- Checking the amount of NULL values in category_code and brand column

WITH all_events AS (
    SELECT *
    FROM cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT *
    FROM cosmeticsecommerce.main.feb_2020
)
SELECT
	CAST(
	SUM(CASE
		WHEN category_code IS NULL THEN 1
		ELSE 0
		END
		) AS NUMERIC(10, 5)) * 1.0 / COUNT(*) AS category_code_percentage,
	CAST(
	SUM(CASE
		WHEN brand IS NULL THEN 1
		ELSE 0
		END
		) AS NUMERIC(15, 5)) * 1.0 / COUNT(*) AS brand_null_percentage,
FROM all_events;

-- The percentage of NULL values in:
-- category_code 98.19%
-- brand 42.76%

-- Dropping category_code and brand columns due to multiple NULL values (unneeded)

ALTER TABLE cosmeticsecommerce.main.oct_2019
DROP COLUMN category_code;

ALTER TABLE cosmeticsecommerce.main.nov_2019
DROP COLUMN category_code;

ALTER TABLE cosmeticsecommerce.main.dec_2019
DROP COLUMN category_code;

ALTER TABLE cosmeticsecommerce.main.jan_2020
DROP COLUMN category_code;

ALTER TABLE cosmeticsecommerce.main.feb_2020
DROP COLUMN category_code;

ALTER TABLE cosmeticsecommerce.main.oct_2019
DROP COLUMN brand;

ALTER TABLE cosmeticsecommerce.main.nov_2019
DROP COLUMN brand;

ALTER TABLE cosmeticsecommerce.main.dec_2019
DROP COLUMN brand;

ALTER TABLE cosmeticsecommerce.main.jan_2020
DROP COLUMN brand;

ALTER TABLE cosmeticsecommerce.main.feb_2020
DROP COLUMN brand;

-- Newest data merging from all tables

WITH all_events AS (
    SELECT *
    FROM cosmeticsecommerce.main.oct_2019
    UNION ALL
    SELECT *
    FROM cosmeticsecommerce.main.nov_2019
    UNION ALL
    SELECT *
    FROM cosmeticsecommerce.main.dec_2019
    UNION ALL
    SELECT *
    FROM cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT *
    FROM cosmeticsecommerce.main.feb_2020
)
SELECT *
FROM all_events;

-- Count total number of rows

WITH all_events AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsEcommerce.main.oct_2019
    UNION ALL
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsEcommerce.main.nov_2019
    UNION ALL
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsEcommerce.main.dec_2019
    UNION ALL
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsEcommerce.main.jan_2020
    UNION ALL
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsEcommerce.main.feb_2020
)
SELECT 
    COUNT(*) AS total_duplicates
FROM
    all_events;

-- Total number of rows after merging all data: 20,692,840

-- Number of unique products, categories, and users in this ecommerce platform

WITH all_events AS (
    SELECT *
    FROM cosmeticsecommerce.main.oct_2019
    UNION ALL
    SELECT *
    FROM cosmeticsecommerce.main.nov_2019
    UNION ALL
    SELECT *
    FROM cosmeticsecommerce.main.dec_2019
    UNION ALL
    SELECT *
    FROM cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT *
    FROM cosmeticsecommerce.main.feb_2020
)
SELECT
	COUNT(DISTINCT product_id) AS products,
	COUNT(DISTINCT category_id) AS categories,
	COUNT(DISTINCT user_id) AS users
FROM all_events;

-- Number of
-- products: 54,571
-- categories: 525
-- users: 1,639,358

-- Count the number of rows where price is negative (below 0)

WITH all_events AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsecommerce.main.oct_2019
    UNION ALL
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsecommerce.main.nov_2019
    UNION ALL
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsecommerce.main.dec_2019
    UNION ALL
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsecommerce.main.feb_2020
)
SELECT 
    COUNT(*) AS total_negative_price_entries
FROM
    all_events
WHERE
    price < 0;

-- Total number of rows where price is negative: 131

-- Delete rows where price is negative (below 0)

DELETE FROM cosmeticsecommerce.main.oct_2019
WHERE price < 0;

DELETE FROM cosmeticsecommerce.main.nov_2019
WHERE price < 0;

DELETE FROM cosmeticsecommerce.main.dec_2019
WHERE price < 0;

DELETE FROM cosmeticsecommerce.main.jan_2020
WHERE price < 0;

DELETE FROM cosmeticsecommerce.main.feb_2020
WHERE price < 0;

WITH all_events AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsecommerce.main.oct_2019
    UNION ALL
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsecommerce.main.nov_2019
    UNION ALL
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsecommerce.main.dec_2019
    UNION ALL
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                event_time, event_type, product_id, category_id, price, user_id, user_session
            ORDER BY
                event_time
        ) AS rn
    FROM
        cosmeticsecommerce.main.feb_2020
)
SELECT 
    COUNT(*) AS total_duplicates
FROM
    all_events
WHERE
    rn > 1;

-- Total duplicate rows: 1,109,098

-- Delete duplicate rows:

-- Delete duplicate rows from the oct_2019 table
DELETE FROM cosmeticsecommerce.main.oct_2019
WHERE (
    event_time, event_type, product_id, category_id, price, user_id, user_session
) IN (
    SELECT
        event_time, event_type, product_id, category_id, price, user_id, user_session
    FROM (
        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY
                    event_time, event_type, product_id, category_id, price, user_id, user_session
                ORDER BY
                    event_time
            ) AS rn
        FROM
            cosmeticsEcommerce.main.oct_2019
    ) AS CTE
    WHERE
        rn > 1
);

-- Delete duplicate rows from the nov_2019 table
DELETE FROM cosmeticsecommerce.main.nov_2019
WHERE (
    event_time, event_type, product_id, category_id, price, user_id, user_session
) IN (
    SELECT
        event_time, event_type, product_id, category_id, price, user_id, user_session
    FROM (
        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY
                    event_time, event_type, product_id, category_id, price, user_id, user_session
                ORDER BY
                    event_time
            ) AS rn
        FROM
            cosmeticsEcommerce.main.nov_2019
    ) AS CTE
    WHERE
        rn > 1
);

-- Delete duplicate rows from the dec_2019 table
DELETE FROM cosmeticsecommerce.main.dec_2019
WHERE (
    event_time, event_type, product_id, category_id, price, user_id, user_session
) IN (
    SELECT
        event_time, event_type, product_id, category_id, price, user_id, user_session
    FROM (
        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY
                    event_time, event_type, product_id, category_id, price, user_id, user_session
                ORDER BY
                    event_time
            ) AS rn
        FROM
            cosmeticsEcommerce.main.dec_2019
    ) AS CTE
    WHERE
        rn > 1
);

-- Delete duplicate rows from the jan_2020 table
DELETE FROM cosmeticsecommerce.main.jan_2020
WHERE (
    event_time, event_type, product_id, category_id, price, user_id, user_session
) IN (
    SELECT
        event_time, event_type, product_id, category_id, price, user_id, user_session
    FROM (
        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY
                    event_time, event_type, product_id, category_id, price, user_id, user_session
                ORDER BY
                    event_time
            ) AS rn
        FROM
            cosmeticsEcommerce.main.jan_2020
    ) AS CTE
    WHERE
        rn > 1
);

-- Delete duplicate rows from the feb_2020 table
DELETE FROM cosmeticsecommerce.main.feb_2020
WHERE (
    event_time, event_type, product_id, category_id, price, user_id, user_session
) IN (
    SELECT
        event_time, event_type, product_id, category_id, price, user_id, user_session
    FROM (
        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY
                    event_time, event_type, product_id, category_id, price, user_id, user_session
                ORDER BY
                    event_time
            ) AS rn
        FROM
            cosmeticsEcommerce.main.feb_2020
    ) AS CTE
    WHERE
        rn > 1
);

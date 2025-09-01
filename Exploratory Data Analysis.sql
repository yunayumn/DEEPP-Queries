-- Exploratory Data Analysis (after cleaning)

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
    all_events;

-- Total number of rows after merging all data: 18,538,735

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
-- products: 54,486
-- categories: 525
-- users: 1,639,081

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
	event_type,
	COUNT(event_type)
FROM all_events
GROUP BY event_type;

-- Number of
-- views: 9,655,819
-- cart: 5,563,225
-- purchase: 1,285,085
-- remove_from_cart: 2,034,626

-- Funnel: views -> cart -> purchase/remove from cart

-- Count views, add-to-carts, and purchases per product

WITH cleaned_events AS (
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
),
session_product_events AS (
    SELECT 
        product_id,
        category_id,
        SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS views_count,
        SUM(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS add_to_cart_count,
        SUM(CASE WHEN event_type = 'remove_from_cart' THEN 1 ELSE 0 END) AS remove_from_cart_count,
        SUM(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchase_count
    FROM cleaned_events
    GROUP BY product_id, category_id,
)
SELECT *
FROM session_product_events
ORDER BY purchase_count DESC;

-- Count views, add-to-carts, and purchases per category

WITH cleaned_events AS (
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
),
session_product_events AS (
    SELECT 
        category_id,
        SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS views_count,
        SUM(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS add_to_cart_count,
        SUM(CASE WHEN event_type = 'remove_from_cart' THEN 1 ELSE 0 END) AS remove_from_cart_count,
        SUM(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchase_count
    FROM cleaned_events
    GROUP BY category_id,
)
SELECT *
FROM session_product_events
ORDER BY purchase_count DESC;

-- Session conversion stage on user session level

WITH cleaned_events AS (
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
),
session_product_events AS (
    SELECT 
        category_id,
        SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS views_count,
        SUM(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS add_to_cart_count,
        SUM(CASE WHEN event_type = 'remove_from_cart' THEN 1 ELSE 0 END) AS remove_from_cart_count,
        SUM(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchase_count
    FROM cleaned_events
    GROUP BY category_id,
)
SELECT *,
    CASE
        WHEN purchase_count > 0 THEN 'Purchased'
        WHEN add_to_cart_count > 0 THEN 'Added to Cart'
        WHEN views_count > 0 THEN 'Viewed'
        ELSE 'No Activity'
    END AS session_conversion_stage
FROM session_product_events;

-- Funnel analysis on average, maximum, and minimum by session level

WITH cleaned_events AS (
    SELECT * FROM cosmeticsecommerce.main.oct_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.nov_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.dec_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.feb_2020
),
session_product_events AS (
    SELECT
        user_session,
        product_id,
        category_id,
        SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS views_count,
        SUM(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS add_to_cart_count,
        SUM(CASE WHEN event_type = 'remove_from_cart' THEN 1 ELSE 0 END) AS remove_from_cart_count,
        SUM(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchase_count
    FROM cleaned_events
    GROUP BY user_session, product_id, category_id
),
funnel AS (
    SELECT
        product_id,
        category_id,
        COUNT(DISTINCT CASE WHEN views_count > 0 THEN user_session END) AS view_sessions,
        COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END) AS cart_sessions,
        COUNT(DISTINCT CASE WHEN purchase_count > 0 THEN user_session END) AS purchase_sessions,
        ROUND(
            COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END) * 100.0 /
            NULLIF(COUNT(DISTINCT CASE WHEN views_count > 0 THEN user_session END), 0), 2
        ) AS view_to_cart_rate,
        ROUND(
            COUNT(DISTINCT CASE WHEN purchase_count > 0 THEN user_session END) * 100.0 /
            NULLIF(COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END), 0), 2
        ) AS cart_to_purchase_rate
    FROM session_product_events
    GROUP BY product_id, category_id
)
SELECT
    AVG(view_sessions) AS avg_view_sessions,
    MIN(view_sessions) AS min_view_sessions,
    MAX(view_sessions) AS max_view_sessions,
    AVG(cart_sessions) AS avg_cart_sessions,
    MIN(cart_sessions) AS min_cart_sessions,
    MAX(cart_sessions) AS max_cart_sessions,
    AVG(purchase_sessions) AS avg_purchase_sessions,
    MIN(purchase_sessions) AS min_purchase_sessions,
    MAX(purchase_sessions) AS max_purchase_sessions,
    AVG(view_to_cart_rate) AS avg_view_to_cart_rate,
    MIN(view_to_cart_rate) AS min_view_to_cart_rate,
    MAX(view_to_cart_rate) AS max_view_to_cart_rate,
    AVG(cart_to_purchase_rate) AS avg_cart_to_purchase_rate,
    MIN(cart_to_purchase_rate) AS min_cart_to_purchase_rate,
    MAX(cart_to_purchase_rate) AS max_cart_to_purchase_rate
FROM funnel;


-- Funnel analysis on average, maximum, and minimum by product level

WITH cleaned_events AS (
    SELECT * FROM cosmeticsecommerce.main.oct_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.nov_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.dec_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.feb_2020
),
product_category_events AS (
    SELECT
        product_id,
        category_id,
        SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS total_views,
        SUM(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS total_add_to_cart,
        SUM(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS total_purchases
    FROM cleaned_events
    GROUP BY product_id, category_id
),
funnel AS (
    SELECT
        product_id,
        category_id,
        total_views,
        total_add_to_cart,
        total_purchases,
        ROUND(total_add_to_cart * 100.0 / NULLIF(total_views, 0), 2) AS view_to_cart_rate,
        ROUND(total_purchases * 100.0 / NULLIF(total_add_to_cart, 0), 2) AS cart_to_purchase_rate
    FROM product_category_events
)
SELECT
    AVG(total_views) AS avg_views,
    MIN(total_views) AS min_views,
    MAX(total_views) AS max_views,
    AVG(total_add_to_cart) AS avg_carts,
    MIN(total_add_to_cart) AS min_carts,
    MAX(total_add_to_cart) AS max_carts,
    AVG(total_purchases) AS avg_purchases,
    MIN(total_purchases) AS min_purchases,
    MAX(total_purchases) AS max_purchases,
    AVG(view_to_cart_rate) AS avg_view_to_cart_rate,
    MIN(view_to_cart_rate) AS min_view_to_cart_rate,
    MAX(view_to_cart_rate) AS max_view_to_cart_rate,
    AVG(cart_to_purchase_rate) AS avg_cart_to_purchase_rate,
    MIN(cart_to_purchase_rate) AS min_cart_to_purchase_rate,
    MAX(cart_to_purchase_rate) AS max_cart_to_purchase_rate
FROM funnel;

-- Funnel analysis on average, maximum, and minimum by category level

WITH cleaned_events AS (
    SELECT * FROM cosmeticsecommerce.main.oct_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.nov_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.dec_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.feb_2020
),
category_events AS (
    SELECT
        category_id,
        SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS total_views,
        SUM(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS total_add_to_cart,
        SUM(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS total_purchases
    FROM cleaned_events
    GROUP BY category_id
),
funnel AS (
    SELECT
        category_id,
        total_views,
        total_add_to_cart,
        total_purchases,
        ROUND(total_add_to_cart * 100.0 / NULLIF(total_views, 0), 2) AS view_to_cart_rate,
        ROUND(total_purchases * 100.0 / NULLIF(total_add_to_cart, 0), 2) AS cart_to_purchase_rate
    FROM category_events
)
SELECT
    AVG(total_views) AS avg_views,
    MIN(total_views) AS min_views,
    MAX(total_views) AS max_views,
    AVG(total_add_to_cart) AS avg_carts,
    MIN(total_add_to_cart) AS min_carts,
    MAX(total_add_to_cart) AS max_carts,
    AVG(total_purchases) AS avg_purchases,
    MIN(total_purchases) AS min_purchases,
    MAX(total_purchases) AS max_purchases,
    AVG(view_to_cart_rate) AS avg_view_to_cart_rate,
    MIN(view_to_cart_rate) AS min_view_to_cart_rate,
    MAX(view_to_cart_rate) AS max_view_to_cart_rate,
    AVG(cart_to_purchase_rate) AS avg_cart_to_purchase_rate,
    MIN(cart_to_purchase_rate) AS min_cart_to_purchase_rate,
    MAX(cart_to_purchase_rate) AS max_cart_to_purchase_rate
FROM funnel;


-- Funnel analysis on user session level

WITH cleaned_events AS (
    SELECT * FROM cosmeticsecommerce.main.oct_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.nov_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.dec_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.feb_2020
),
session_product_events AS (
    SELECT
        user_session,
        product_id,
        category_id,
        SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS views_count,
        SUM(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS add_to_cart_count,
        SUM(CASE WHEN event_type = 'remove_from_cart' THEN 1 ELSE 0 END) AS remove_from_cart_count,
        SUM(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchase_count
    FROM cleaned_events
    GROUP BY user_session, product_id, category_id
)
SELECT
    user_session,
    product_id,
    category_id,
    COUNT(DISTINCT CASE WHEN views_count > 0 THEN user_session END) AS view_sessions,
    COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END) AS cart_sessions,
    COUNT(DISTINCT CASE WHEN purchase_count > 0 THEN user_session END) AS purchase_sessions,
    ROUND(
        COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END) * 100.0 /
        NULLIF(COUNT(DISTINCT CASE WHEN views_count > 0 THEN user_session END), 0), 2
    ) AS view_to_cart_rate,
    ROUND(
        COUNT(DISTINCT CASE WHEN purchase_count > 0 THEN user_session END) * 100.0 /
        NULLIF(COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END), 0), 2
    ) AS cart_to_purchase_rate
FROM session_product_events
GROUP BY user_session, product_id, category_id
ORDER BY purchase_sessions DESC;

-- Funnel analysis by product_id and category_id level

WITH cleaned_events AS (
    SELECT * FROM cosmeticsecommerce.main.oct_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.nov_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.dec_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.feb_2020
),
session_product_events AS (
    SELECT
        user_session,
        product_id,
        category_id,
        SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS views_count,
        SUM(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS add_to_cart_count,
        SUM(CASE WHEN event_type = 'remove_from_cart' THEN 1 ELSE 0 END) AS remove_from_cart_count,
        SUM(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchase_count
    FROM cleaned_events
    GROUP BY user_session, product_id, category_id
)
SELECT
    product_id,
    category_id,
    COUNT(DISTINCT CASE WHEN views_count > 0 THEN user_session END) AS view_sessions,
    COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END) AS cart_sessions,
    COUNT(DISTINCT CASE WHEN purchase_count > 0 THEN user_session END) AS purchase_sessions,
    ROUND(
        COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END) * 100.0 /
        NULLIF(COUNT(DISTINCT CASE WHEN views_count > 0 THEN user_session END), 0), 2
    ) AS view_to_cart_rate,
    ROUND(
        COUNT(DISTINCT CASE WHEN purchase_count > 0 THEN user_session END) * 100.0 /
        NULLIF(COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END), 0), 2
    ) AS cart_to_purchase_rate
FROM session_product_events
GROUP BY product_id, category_id
ORDER BY purchase_sessions DESC;

-- Category level

WITH cleaned_events AS (
    SELECT * FROM cosmeticsecommerce.main.oct_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.nov_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.dec_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.feb_2020
),
session_category_events AS (
    SELECT
        user_session,
        category_id,
        SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS views_count,
        SUM(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS add_to_cart_count,
        SUM(CASE WHEN event_type = 'remove_from_cart' THEN 1 ELSE 0 END) AS remove_from_cart_count,
        SUM(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchase_count
    FROM cleaned_events
    GROUP BY user_session, category_id
)
SELECT
    category_id,
    COUNT(DISTINCT CASE WHEN views_count > 0 THEN user_session END) AS view_sessions,
    COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END) AS cart_sessions,
    COUNT(DISTINCT CASE WHEN purchase_count > 0 THEN user_session END) AS purchase_sessions,
    ROUND(
        COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END) * 100.0 /
        NULLIF(COUNT(DISTINCT CASE WHEN views_count > 0 THEN user_session END), 0), 2
    ) AS view_to_cart_rate,
    ROUND(
        COUNT(DISTINCT CASE WHEN purchase_count > 0 THEN user_session END) * 100.0 /
        NULLIF(COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END), 0), 2
    ) AS cart_to_purchase_rate
FROM session_category_events
GROUP BY category_id
ORDER BY purchase_sessions DESC;


-- Product and categories segmentation based on traffic and conversion

WITH cleaned_events AS (
    SELECT * FROM cosmeticsecommerce.main.oct_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.nov_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.dec_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.feb_2020
),
session_category_events AS (
    SELECT
        user_session,
        category_id,
        SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS views_count,
        SUM(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS add_to_cart_count,
        SUM(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchase_count
    FROM cleaned_events
    GROUP BY user_session, category_id
),
category_funnel AS (
    SELECT
        category_id,
        COUNT(DISTINCT CASE WHEN views_count > 0 THEN user_session END) AS view_sessions,
        COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END) AS cart_sessions,
        COUNT(DISTINCT CASE WHEN purchase_count > 0 THEN user_session END) AS purchase_sessions,
        ROUND(
            COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END) * 100.0 /
            NULLIF(COUNT(DISTINCT CASE WHEN views_count > 0 THEN user_session END), 0), 2
        ) AS view_to_cart_rate,
        ROUND(
            COUNT(DISTINCT CASE WHEN purchase_count > 0 THEN user_session END) * 100.0 /
            NULLIF(COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END), 0), 2
        ) AS cart_to_purchase_rate
    FROM session_category_events
    GROUP BY category_id
),
thresholds AS (
    SELECT
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY view_sessions) AS traffic_median,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY view_to_cart_rate) AS conversion_median
    FROM category_funnel
)
SELECT
    f.category_id,
    f.view_sessions,
    f.cart_sessions,
    f.purchase_sessions,
    f.view_to_cart_rate,
    f.cart_to_purchase_rate,
    CASE
        WHEN f.view_sessions >= t.traffic_median AND f.view_to_cart_rate >= t.conversion_median
            THEN 'High Traffic - High Conversion'
        WHEN f.view_sessions >= t.traffic_median AND f.view_to_cart_rate < t.conversion_median
            THEN 'High Traffic - Low Conversion'
        WHEN f.view_sessions < t.traffic_median AND f.view_to_cart_rate >= t.conversion_median
            THEN 'Low Traffic - High Conversion'
        ELSE 'Low Traffic - Low Conversion'
    END AS segment
FROM category_funnel f
CROSS JOIN thresholds t
ORDER BY segment, view_sessions DESC;

-- Count of products per segment

WITH cleaned_events AS (
    SELECT * FROM cosmeticsecommerce.main.oct_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.nov_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.dec_2019
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.jan_2020
    UNION ALL
    SELECT * FROM cosmeticsecommerce.main.feb_2020
),
session_category_events AS (
    SELECT
        user_session,
        category_id,
        SUM(CASE WHEN event_type = 'view' THEN 1 ELSE 0 END) AS views_count,
        SUM(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS add_to_cart_count,
        SUM(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchase_count
    FROM cleaned_events
    GROUP BY user_session, category_id
),
category_funnel AS (
    SELECT
        category_id,
        COUNT(DISTINCT CASE WHEN views_count > 0 THEN user_session END) AS view_sessions,
        COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END) AS cart_sessions,
        COUNT(DISTINCT CASE WHEN purchase_count > 0 THEN user_session END) AS purchase_sessions,
        ROUND(
            COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END) * 100.0 /
            NULLIF(COUNT(DISTINCT CASE WHEN views_count > 0 THEN user_session END), 0), 2
        ) AS view_to_cart_rate,
        ROUND(
            COUNT(DISTINCT CASE WHEN purchase_count > 0 THEN user_session END) * 100.0 /
            NULLIF(COUNT(DISTINCT CASE WHEN add_to_cart_count > 0 THEN user_session END), 0), 2
        ) AS cart_to_purchase_rate
    FROM session_category_events
    GROUP BY category_id
),
thresholds AS (
    SELECT
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY view_sessions) AS traffic_median,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY view_to_cart_rate) AS conversion_median
    FROM category_funnel
),
segmented_categories AS (
    SELECT
        f.category_id,
        CASE
            WHEN f.view_sessions >= t.traffic_median AND f.view_to_cart_rate >= t.conversion_median
                THEN 'High Traffic - High Conversion'
            WHEN f.view_sessions >= t.traffic_median AND f.view_to_cart_rate < t.conversion_median
                THEN 'High Traffic - Low Conversion'
            WHEN f.view_sessions < t.traffic_median AND f.view_to_cart_rate >= t.conversion_median
                THEN 'Low Traffic - High Conversion'
            ELSE 'Low Traffic - Low Conversion'
        END AS segment
    FROM category_funnel f
    CROSS JOIN thresholds t
)
SELECT 
    s.segment,
    COUNT(DISTINCT p.product_id) AS product_count
FROM segmented_categories s
JOIN cleaned_events p
    ON s.category_id = p.category_id
GROUP BY s.segment
ORDER BY product_count DESC;


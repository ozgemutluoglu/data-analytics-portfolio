-- Purpose: long-format funnel data (one row per device and step) for charting
-- Used as the Looker Studio data source
-- Note: non-sequential funnel; multi-device users appear in each device row

WITH funnel_events AS (
  SELECT
    user_pseudo_id,
    device.category AS device_category,
    event_name
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
    AND event_name IN ('view_item', 'add_to_cart', 'begin_checkout',
                       'add_shipping_info', 'add_payment_info', 'purchase')
),
users_by_step AS (
  SELECT
    device_category,
    COUNT(DISTINCT IF(event_name = 'view_item', user_pseudo_id, NULL)) AS view_item,
    COUNT(DISTINCT IF(event_name = 'add_to_cart', user_pseudo_id, NULL)) AS add_to_cart,
    COUNT(DISTINCT IF(event_name = 'begin_checkout', user_pseudo_id, NULL)) AS begin_checkout,
    COUNT(DISTINCT IF(event_name = 'add_shipping_info', user_pseudo_id, NULL)) AS add_shipping_info,
    COUNT(DISTINCT IF(event_name = 'add_payment_info', user_pseudo_id, NULL)) AS add_payment_info,
    COUNT(DISTINCT IF(event_name = 'purchase', user_pseudo_id, NULL)) AS purchase
  FROM funnel_events
  GROUP BY device_category
)
SELECT device_category, 1 AS step_order, '1. view_item' AS step, view_item AS users FROM users_by_step
UNION ALL
SELECT device_category, 2, '2. add_to_cart', add_to_cart FROM users_by_step
UNION ALL
SELECT device_category, 3, '3. begin_checkout', begin_checkout FROM users_by_step
UNION ALL
SELECT device_category, 4, '4. add_shipping_info', add_shipping_info FROM users_by_step
UNION ALL
SELECT device_category, 5, '5. add_payment_info', add_payment_info FROM users_by_step
UNION ALL
SELECT device_category, 6, '6. purchase', purchase FROM users_by_step;

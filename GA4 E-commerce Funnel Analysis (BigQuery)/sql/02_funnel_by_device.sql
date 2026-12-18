-- Purpose: unique users per funnel step by device, with step conversion rates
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
SELECT
  *,
  ROUND(SAFE_DIVIDE(add_to_cart, view_item) * 100, 1) AS view_to_cart_pct,
  ROUND(SAFE_DIVIDE(begin_checkout, add_to_cart) * 100, 1) AS cart_to_checkout_pct,
  ROUND(SAFE_DIVIDE(purchase, begin_checkout) * 100, 1) AS checkout_to_purchase_pct,
  ROUND(SAFE_DIVIDE(purchase, view_item) * 100, 1) AS overall_conversion_pct
FROM users_by_step
ORDER BY view_item DESC;

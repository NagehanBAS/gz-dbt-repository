
WITH orders_margin AS (
    SELECT *
    FROM {{ ref('int_orders_margin') }}
),

ship AS (
    SELECT
        orders_id,
        SAFE_CAST(shipping_fee AS FLOAT64) AS shipping_fee,
        SAFE_CAST(logcost AS FLOAT64) AS logcost,
        SAFE_CAST(ship_cost AS FLOAT64) AS ship_cost
    FROM {{ ref('stg_raw__ship') }}
)

SELECT
    o.orders_id,
    o.date_date,
    ROUND(
        o.margin
        + s.shipping_fee
        - s.logcost
        - s.ship_cost,
        2
    ) AS operational_margin
FROM orders_margin AS o
LEFT JOIN ship AS s
    ON o.orders_id = s.orders_id


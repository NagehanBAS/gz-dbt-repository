
WITH orders AS (
    SELECT
        m.date_date,
        m.orders_id,
        m.revenue,
        m.margin,
        m.purchase_cost,
        m.quantity,
        o.operational_margin,
        s.shipping_fee,
        s.logcost,
        s.ship_cost
    FROM {{ ref('int_orders_margin') }} AS m
    LEFT JOIN {{ ref('int_orders_operational') }} AS o
        ON m.orders_id = o.orders_id
    LEFT JOIN {{ ref('stg_raw__ship') }} AS s
        ON m.orders_id = s.orders_id
)

SELECT
    date_date,
    COUNT(DISTINCT orders_id) AS nb_transactions,
    ROUND(SUM(revenue), 2) AS revenue,
    ROUND(
        SAFE_DIVIDE(SUM(revenue), COUNT(DISTINCT orders_id)),
        2
    ) AS average_basket,
    ROUND(SUM(margin), 2) AS margin,
    ROUND(SUM(operational_margin), 2) AS operational_margin,
    ROUND(SUM(purchase_cost), 2) AS purchase_cost,
    ROUND(SUM(shipping_fee), 2) AS shipping_fee,
    ROUND(SUM(logcost), 2) AS logcost,
    ROUND(SUM(ship_cost), 2) AS ship_cost,
    ROUND(
        SUM(COALESCE(logcost, 0) + COALESCE(ship_cost, 0)),
        2
    ) AS total_logistics_cost,
    SUM(quantity) AS quantity
FROM orders
GROUP BY date_date
ORDER BY date_date DESC


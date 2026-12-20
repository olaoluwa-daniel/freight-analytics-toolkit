USE freight_analytics;
SELECT
    COUNT(*) AS total_shipments,
    SUM(revenue_usd) AS total_revenue,
    AVG(revenue_usd) AS average_revenue
FROM shipments;

SELECT
    shipment_status,
    COUNT(*) AS total_shipments
FROM shipments
GROUP BY shipment_status
ORDER BY total_shipments DESC;

SELECT
    transport_mode,
    COUNT(*) AS total_shipments,
    SUM(revenue_usd) AS total_revenue,
    AVG(revenue_usd) AS average_revenue
FROM shipments
GROUP BY transport_mode
ORDER BY total_revenue DESC;

show tables;
select*from shipments;

select
destination_country,
count(*) as total_shipments,
SUM(revenue_usd) AS total_revenue
from shipments
GROUP BY destination_country
ORDER BY total_revenue desc
;

SELECT
    c.customer_name,
    COUNT(s.shipment_id) AS total_shipments,
    SUM(s.revenue_usd) AS total_revenue
FROM customers c
JOIN shipments s
    ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_revenue DESC;

SELECT
    c.carrier_name,
    c.transport_mode,
    COUNT(s.shipment_id) AS total_shipments,
    SUM(s.revenue_usd) AS total_revenue
FROM carriers c
JOIN shipments s
    ON c.carrier_id = s.carrier_id
GROUP BY
    c.carrier_id,
    c.carrier_name,
    c.transport_mode
ORDER BY total_shipments DESC, total_revenue DESC;

SELECT
    shipment_reference,
    destination_country,
    estimated_arrival,
    actual_arrival,
    DATEDIFF(actual_arrival, estimated_arrival) AS delay_days,
    CASE
        WHEN actual_arrival > estimated_arrival THEN 'Late'
        WHEN actual_arrival = estimated_arrival THEN 'On Time'
        ELSE 'Early'
    END AS delivery_performance
FROM shipments
WHERE shipment_status = 'Delivered'
    AND actual_arrival IS NOT NULL
    AND estimated_arrival IS NOT NULL;
    
    SELECT
    COUNT(*) AS total_delivered,
    SUM(CASE
        WHEN actual_arrival <= estimated_arrival THEN 1
        ELSE 0
    END) AS on_time_deliveries,
    ROUND(
        100.0 * SUM(CASE
            WHEN actual_arrival <= estimated_arrival THEN 1
            ELSE 0
        END) / COUNT(*), 2
    ) AS on_time_delivery_rate
FROM shipments
WHERE shipment_status = 'Delivered'
    AND actual_arrival IS NOT NULL
    AND estimated_arrival IS NOT NULL;
    
    SELECT
    origin_country,
    destination_country,
    transport_mode,
    COUNT(*) AS total_shipments,
    SUM(weight_kg) AS total_weight_kg,
    SUM(revenue_usd) AS total_revenue
FROM shipments
GROUP BY
    origin_country,
    destination_country,
    transport_mode
ORDER BY total_revenue DESC;
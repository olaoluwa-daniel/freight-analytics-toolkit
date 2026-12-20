USE freight_analytics;
CREATE OR REPLACE VIEW vw_shipment_overview AS
SELECT
    s.shipment_id,
    s.shipment_reference,
    c.customer_name,
    cr.carrier_name,
    s.origin_country,
    s.destination_country,
    s.transport_mode,
    s.commodity,
    s.weight_kg,
    s.incoterm,
    s.departure_date,
    s.estimated_arrival,
    s.actual_arrival,
    s.shipment_status,
    s.revenue_usd
FROM shipments s
JOIN customers c
    ON s.customer_id = c.customer_id
JOIN carriers cr
    ON s.carrier_id = cr.carrier_id;
    
SELECT * FROM vw_shipment_overview;

CREATE OR REPLACE VIEW vw_shipment_profitability AS
SELECT
    s.shipment_id,
    s.shipment_reference,
    s.shipment_status,
    s.revenue_usd,
    COALESCE(SUM(sc.cost_amount_usd), 0) AS total_cost,
    s.revenue_usd -
        COALESCE(SUM(sc.cost_amount_usd), 0) AS profit,
    ROUND(
        (s.revenue_usd -
        COALESCE(SUM(sc.cost_amount_usd), 0))
        / NULLIF(s.revenue_usd, 0) * 100, 2
    ) AS profit_margin
FROM shipments s
LEFT JOIN shipment_costs sc
    ON s.shipment_id = sc.shipment_id
GROUP BY
    s.shipment_id,
    s.shipment_reference,
    s.shipment_status,
    s.revenue_usd;
    
    SELECT *
FROM vw_shipment_profitability
ORDER BY profit DESC;

CREATE OR REPLACE VIEW vw_delivery_performance AS
SELECT
    shipment_reference,
    destination_country,
    transport_mode,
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
    
    SELECT * FROM vw_delivery_performance;
    
    CREATE OR REPLACE VIEW vw_customer_performance AS
SELECT
    c.customer_id,
    c.customer_name,
    c.country,
    c.customer_type,
    COUNT(s.shipment_id) AS total_shipments,
    COALESCE(SUM(s.revenue_usd), 0) AS total_revenue,
    COALESCE(SUM(p.total_cost), 0) AS total_cost,
    COALESCE(SUM(p.profit), 0) AS total_profit
FROM customers c
LEFT JOIN shipments s
    ON c.customer_id = s.customer_id
LEFT JOIN vw_shipment_profitability p
    ON s.shipment_id = p.shipment_id
GROUP BY
    c.customer_id,
    c.customer_name,
    c.country,
    c.customer_type;
    
    SELECT *
FROM vw_customer_performance
ORDER BY total_profit DESC;
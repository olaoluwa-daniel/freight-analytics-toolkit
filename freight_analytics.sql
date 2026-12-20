CREATE DATABASE IF NOT EXISTS freight_analytics;

USE freight_analytics;

CREATE TABLE customers
(
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    country VARCHAR(100),
    customer_type VARCHAR(50),
    email VARCHAR(150),
    date_added DATETIME DEFAULT CURRENT_TIMESTAMP
);

SHOW TABLES;

INSERT INTO customers 
(customer_name, country, customer_type, email)
VALUES
('Atlas Mining Supplies', 'Ghana', 'Importer', 'info@atlas.example'),
('Nordic Machinery', 'Sweden', 'Exporter', 'info@nordic.example'),
('Pacific Freight Solutions', 'Singapore', 'Freight Forwarder', 'info@pacific.example'),
('Savannah Agro Industries', 'Kenya', 'Importer', 'info@savannah.example'),
('EuroLink Logistics', 'Germany', 'Freight Forwarder', 'info@eurolink.example');

SELECT *
FROM customers;

CREATE TABLE carriers
(
    carrier_id INT AUTO_INCREMENT PRIMARY KEY,
    carrier_name VARCHAR(100) NOT NULL,
    transport_mode VARCHAR(20) NOT NULL,
    headquarters_country VARCHAR(100)
);

INSERT INTO carriers
(carrier_name, transport_mode, headquarters_country)
VALUES
('Maersk', 'Sea', 'Denmark'),
('MSC', 'Sea', 'Switzerland'),
('CMA CGM', 'Sea', 'France'),
('Emirates SkyCargo', 'Air', 'UAE'),
('Turkish Cargo', 'Air', 'Türkiye'),
('Qatar Airways Cargo', 'Air', 'Qatar');

SELECT *
FROM carriers;

CREATE TABLE shipments
(
    shipment_id INT AUTO_INCREMENT PRIMARY KEY,
    shipment_reference VARCHAR(50) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    carrier_id INT NOT NULL,
    origin_country VARCHAR(100),
    destination_country VARCHAR(100),
    transport_mode VARCHAR(20),
    commodity VARCHAR(100),
    weight_kg DECIMAL(12,2),
    incoterm VARCHAR(10),
    departure_date DATE,
    estimated_arrival DATE,
    actual_arrival DATE,
    shipment_status VARCHAR(30),
    revenue_usd DECIMAL(12,2),

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),

    FOREIGN KEY (carrier_id)
        REFERENCES carriers(carrier_id)
);

INSERT INTO shipments
(
    shipment_reference, customer_id, carrier_id,
    origin_country, destination_country,
    transport_mode, commodity, weight_kg,
    incoterm, departure_date, estimated_arrival,
    actual_arrival, shipment_status, revenue_usd
)
VALUES
('FAT-001', 1, 1, 'Germany', 'Ghana',
 'Sea', 'Mining Equipment', 18500, 'DAP',
 '2026-11-01', '2026-11-25', '2026-11-27',
 'Delivered', 8500),

('FAT-002', 2, 4, 'Sweden', 'Nigeria',
 'Air', 'Machine Spare Parts', 250, 'DAP',
 '2026-12-01', '2026-12-04', '2026-12-04',
 'Delivered', 2400),

('FAT-003', 3, 2, 'Singapore', 'Kenya',
 'Sea', 'Electronic Equipment', 12000, 'CIF',
 '2026-12-05', '2027-01-08', NULL,
 'In Transit', 6200),

('FAT-004', 4, 3, 'France', 'Kenya',
 'Sea', 'Agricultural Machinery', 24000, 'FOB',
 '2026-11-10', '2026-12-15', NULL,
 'Delayed', 9800),

('FAT-005', 5, 6, 'Germany', 'Senegal',
 'Air', 'Industrial Components', 450, 'DAP',
 NULL, '2026-12-28', NULL,
 'Booked', 3100);
 
 SELECT
    s.shipment_reference,
    c.customer_name,
    cr.carrier_name,
    s.destination_country,
    s.shipment_status,
    s.revenue_usd
FROM shipments s
JOIN customers c
    ON s.customer_id = c.customer_id
JOIN carriers cr
    ON s.carrier_id = cr.carrier_id;
    
    CREATE TABLE shipment_costs
(
    cost_id INT AUTO_INCREMENT PRIMARY KEY,
    shipment_id INT NOT NULL,
    cost_type VARCHAR(100) NOT NULL,
    cost_amount_usd DECIMAL(12,2) NOT NULL,
    cost_date DATE,

    FOREIGN KEY (shipment_id)
        REFERENCES shipments(shipment_id)
);

INSERT INTO shipment_costs
(shipment_id, cost_type, cost_amount_usd, cost_date)
VALUES
(1, 'Ocean Freight', 5200, '2026-11-01'),
(1, 'Customs Clearance', 450, '2026-11-25'),
(1, 'Inland Transportation', 800, '2026-11-27'),
(1, 'Handling Charges', 250, '2026-11-25'),

(2, 'Air Freight', 1400, '2026-12-01'),
(2, 'Customs Clearance', 300, '2026-12-04'),
(2, 'Delivery Charges', 200, '2026-12-04'),

(3, 'Ocean Freight', 4100, '2026-12-05'),
(3, 'Documentation', 150, '2026-12-05'),

(4, 'Ocean Freight', 6500, '2026-11-10'),
(4, 'Storage Charges', 1200, '2026-12-16'),
(4, 'Handling Charges', 400, '2026-12-15'),

(5, 'Booking Charges', 100, '2026-12-18');

SELECT
    shipment_id,
    SUM(cost_amount_usd) AS total_cost
FROM shipment_costs
GROUP BY shipment_id;

SELECT
    s.shipment_reference,
    s.shipment_status,
    s.revenue_usd,
    COALESCE(SUM(sc.cost_amount_usd), 0) AS total_cost,
    s.revenue_usd - COALESCE(SUM(sc.cost_amount_usd), 0) AS profit
FROM shipments s
LEFT JOIN shipment_costs sc
    ON s.shipment_id = sc.shipment_id
GROUP BY
    s.shipment_id,
    s.shipment_reference,
    s.shipment_status,
    s.revenue_usd
ORDER BY profit DESC;

CREATE TABLE tracking_events
(
    event_id INT AUTO_INCREMENT PRIMARY KEY,
    shipment_id INT NOT NULL,
    event_status VARCHAR(100) NOT NULL,
    event_location VARCHAR(150),
    event_date DATETIME NOT NULL,
    remarks VARCHAR(255),

    FOREIGN KEY (shipment_id)
        REFERENCES shipments(shipment_id)
);

INSERT INTO tracking_events
(shipment_id, event_status, event_location, event_date, remarks)
VALUES
(1, 'Booked', 'Hamburg, Germany',
 '2026-10-28 09:00:00', 'Booking confirmed'),

(1, 'Departed', 'Hamburg, Germany',
 '2026-11-01 14:00:00', 'Vessel departed'),

(1, 'Arrived', 'Tema, Ghana',
 '2026-11-26 08:30:00', 'Vessel arrived'),

(1, 'Customs Cleared', 'Tema, Ghana',
 '2026-11-27 10:00:00', 'Clearance completed'),

(1, 'Delivered', 'Accra, Ghana',
 '2026-11-27 16:00:00', 'Delivered to consignee'),

(2, 'Departed', 'Stockholm, Sweden',
 '2026-12-01 12:00:00', 'Flight departed'),

(2, 'Arrived', 'Lagos, Nigeria',
 '2026-12-03 09:00:00', 'Cargo arrived'),

(2, 'Delivered', 'Lagos, Nigeria',
 '2026-12-04 14:00:00', 'Delivery completed'),

(3, 'Departed', 'Singapore',
 '2026-12-05 10:00:00', 'Vessel departed'),

(3, 'In Transit', 'Indian Ocean',
 '2026-12-18 08:00:00', 'Shipment en route'),

(4, 'Departed', 'Marseille, France',
 '2026-11-10 11:00:00', 'Vessel departed'),

(4, 'Delayed', 'Mombasa, Kenya',
 '2026-12-16 09:00:00', 'Pending customs clearance'),

(5, 'Booked', 'Frankfurt, Germany',
 '2026-12-18 10:00:00', 'Awaiting departure');
 
 SELECT
    s.shipment_reference,
    t.event_status,
    t.event_location,
    t.event_date,
    t.remarks
FROM shipments s
JOIN tracking_events t
    ON s.shipment_id = t.shipment_id
WHERE s.shipment_reference = 'FAT-001'
ORDER BY t.event_date;
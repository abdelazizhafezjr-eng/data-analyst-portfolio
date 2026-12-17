-- Project 5: Supply Chain & Delivery SLA Bottleneck Analysis
-- Compatible with PostgreSQL / DuckDB

-- 1. Clean raw shipment logs: remove negative-transit scan bugs, deduplicate, standardize carriers
WITH cleaned_shipments AS (
    SELECT DISTINCT
        TRIM(shipment_id) AS shipment_id,
        CAST(ship_date AS DATE) AS ship_date,
        CAST(promised_days AS INTEGER) AS promised_days,
        CAST(actual_transit_days AS DECIMAL(5, 1)) AS actual_transit_days,
        GREATEST(0.0, CAST(actual_transit_days AS DECIMAL(5, 1)) - CAST(promised_days AS INTEGER)) AS delay_days,
        CASE WHEN CAST(actual_transit_days AS DECIMAL(5, 1)) <= CAST(promised_days AS INTEGER) THEN 1 ELSE 0 END AS on_time,
        TRIM(warehouse_id) AS warehouse_id,
        CASE
            WHEN LOWER(TRIM(carrier_name)) = 'bluefreight' THEN 'BlueFreight'
            WHEN LOWER(TRIM(carrier_name)) = 'swiftparcel' THEN 'SwiftParcel'
            WHEN LOWER(TRIM(carrier_name)) = 'metroexpress' THEN 'MetroExpress'
            WHEN LOWER(TRIM(carrier_name)) = 'valueline' THEN 'ValueLine'
            ELSE INITCAP(TRIM(carrier_name))
        END AS carrier_name,
        TRIM(destination_region) AS destination_region,
        CAST(NULLIF(TRIM(weight_kg), '') AS DECIMAL(6, 1)) AS weight_kg,
        CAST(shipping_cost_usd AS DECIMAL(10, 2)) AS shipping_cost_usd,
        CAST(is_damaged AS INTEGER) AS is_damaged
    FROM raw_shipments
    WHERE CAST(actual_transit_days AS DECIMAL(5, 1)) > 0
      AND UPPER(TRIM(shipment_id)) NOT LIKE 'SHP-ERR-%'
)

-- 2. Warehouse SLA Performance & Bottleneck Ranking
SELECT
    warehouse_id,
    COUNT(*) AS total_shipments,
    ROUND(100.0 * SUM(on_time) / COUNT(*), 1) AS otd_pct,
    ROUND(100.0 * SUM(CASE WHEN on_time = 1 AND is_damaged = 0 THEN 1 ELSE 0 END) / COUNT(*), 1) AS otif_pct,
    ROUND(AVG(actual_transit_days), 2) AS avg_transit_days,
    ROUND(AVG(delay_days), 2) AS avg_delay_days
FROM cleaned_shipments
GROUP BY warehouse_id
ORDER BY otd_pct ASC;

-- 3. Carrier Cost vs. Reliability Trade-Off
SELECT
    carrier_name,
    COUNT(*) AS shipments,
    ROUND(100.0 * SUM(on_time) / COUNT(*), 1) AS otd_pct,
    ROUND(AVG(shipping_cost_usd), 2) AS avg_cost_usd,
    ROUND(AVG(actual_transit_days), 2) AS avg_transit_days,
    ROUND(100.0 * SUM(is_damaged) / COUNT(*), 1) AS damage_rate_pct
FROM cleaned_shipments
GROUP BY carrier_name
ORDER BY otd_pct DESC;

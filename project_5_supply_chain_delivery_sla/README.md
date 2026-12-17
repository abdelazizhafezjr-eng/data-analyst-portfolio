# Supply Chain & Delivery SLA Bottleneck Analysis

## Business Context
An operations director saw rising late-delivery complaints despite spending `$120,152` on H2 2025 shipping across `4` warehouses and `4` carriers. The goal was to pinpoint **where SLA breaches originate** and evaluate the **cost vs. reliability trade-off** across carriers.

## Dataset & Data Cleaning
- **Raw Logs:** [raw_shipments.csv](data/raw/raw_shipments.csv) (`5,073` rows)
- **Clean Dataset:** [clean_shipments.csv](data/clean/clean_shipments.csv) (`5,000` valid shipments)
- **Cleaning Steps** ([sql/supply_chain_sla.sql](sql/supply_chain_sla.sql)):
  - Removed `28` scan-error rows with impossible negative transit days (`-2.5` days).
  - Normalized inconsistent carrier casing/whitespace (`" valueline "` → `"ValueLine"`).
  - Deduplicated duplicate warehouse scan records and computed `delay_days` and `on_time` flags.

## Key Findings
1. **Network OTD Stands at 61.0% (OTIF 59.8%):** Out of `5,000` shipments (`$24.03` avg cost, `4.74` days avg transit), `112` arrived damaged and `39.0%` missed promised delivery windows.
2. **ValueLine Is a False Economy:** While cheapest at **`$18.52/shipment`**, ValueLine hit just **`30.8%` OTD** (`6.23` days avg transit) and caused a **`5.3%` damage rate**—nearly **5× higher** than SwiftParcel (`1.1%`).
3. **SwiftParcel Beats the Most Expensive Carrier:** **SwiftParcel** achieved the best OTD (**`76.7%`**) at **`$26.53/parcel`**, outperforming **MetroExpress** (`71.0%` OTD at **`$29.94/parcel`**) while saving `$3.41` per shipment.
4. **WH-Newark Is the Primary Facility Bottleneck:** **WH-Newark** (`1,304` shipments, highest volume) recorded **`53.1%` OTD** (`5.30` days avg transit) compared to **`67.5%` OTD** (`4.40` days) at **WH-Dallas**.

## Business Recommendations
1. **Shift Volume from MetroExpress to SwiftParcel:** Save `~$3.41/shipment` while improving On-Time Delivery by `+5.7` percentage points.
2. **Restrict ValueLine to Non-Fragile, Economy Orders:** Stop using ValueLine on SLA-sensitive SKUs to slash the `5.3%` damage replacement cost.
3. **Audit WH-Newark Pick-Pack Capacity:** Rebalance overflow East Coast SKUs to Chicago/Dallas until Newark's dispatch SLA recovers above `65%`.

## Project Files
- SQL SLA Queries: [supply_chain_sla.sql](sql/supply_chain_sla.sql)
- Power BI DAX Measures: [DAX_Measures.dax](powerbi/DAX_Measures.dax)
- Interactive Dashboard: [supply_chain_dashboard.html](dashboard/supply_chain_dashboard.html)

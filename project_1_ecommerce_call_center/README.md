# E-Commerce Support & Call Center Performance (Power BI)

## Business Context
An e-commerce operations team needed a unified view of inbound call volume, wait times, average handle time (AHT), customer satisfaction (CSAT), escalations, and linked e-commerce order fulfillment across agents and shifts.

## Data Model & DAX Engineering
- **Star Schema:** Central `call_center_tickets` fact table connected to `support_agents`, `customers`, `orders`, and `Date` dimensions.
- **Key DAX Fixes & Measures:**
  - Fixed numeric `Date[Month]` aggregation (`Don't summarize`) and chronological trend sorting.
  - Replaced inverted resolution logic (`<> "Resolved on first call"`) with explicit `First Call Resolution %`.
  - Separated `Avg Wait Time` from `SLA Compliance %` (`wait_time_secs <= 120`) and added `Escalation Rate %` and `Calls MoM %`.
  - Added e-commerce order metrics (`Total Orders`, `Total Revenue`, `Avg Order Value`, `Avg Delivery Days`).

## Report Structure (2 Pages, 1920×1080)
1. **Support Overview:** Title banner, `pageNavigator` tabs, `Year` / `Month` / `Resolution Status` slicers, 5 KPI cards, chronological monthly call trend, resolution donut chart, and horizontal bar charts for AHT by agent, Escalation Rate % by agent, and Call Volume by reason.
2. **Orders & Agent Deep Dive:** Shift / Segment / Order Status slicers, 5 operational KPI cards, full Agent Performance Scorecard table, Calls by Customer Segment, and Orders by Shipping Carrier, Category, and Payment Method.

## Files
- Power BI Project (local): `call-center-portfolio/New.pbib.pbip` (export to `.pbix` / `.pdf` / PNG screenshots from Power BI Desktop)
- Custom Theme JSON: [CallCenter_Portfolio_Theme.json](CallCenter_Portfolio_Theme.json)
- Layout Blueprint: [Dashboard_Blueprint.html](Dashboard_Blueprint.html)
- DAX Reference: [DAX_Measures_and_Fixes.md](DAX_Measures_and_Fixes.md)

# Call Center Portfolio Upgrade Guide (`New.pbix`)

This guide matches the exact tables and fields observed in your `New.pbix` file (`call_center_tickets`, `support_agents`, `customers`, `orders`, `Date`).

---

## 1. Fix Your Data Model First (Model View)
1. Verify one-to-many (`1:*`) single-direction relationships from `Date`, `support_agents`, `customers`, and `orders` into `call_center_tickets`.
2. Right-click `Date` → **Mark as date table** (select your date key column).
3. Select `Date[Month]` → **Column tools → Summarization → Don't summarize**.
   - If you also have a `Month Name` text column (e.g., `"Jan"`, `"Feb"`), select `Month Name` → **Sort by column → `Month`** (numeric month number).

---

## 2. Create a `_Measures` Table & Clean DAX
Go to **Home → Enter Data**, name the table `_Measures`, load it, and add these explicit measures (adjust column values if your table uses `"Yes"`/`TRUE()` instead of `1`):

```dax
Total Calls = COUNTROWS(call_center_tickets)

Escalated Calls =
CALCULATE(
    [Total Calls],
    call_center_tickets[escalated_to_manager] = 1
)

Escalation Rate % =
DIVIDE([Escalated Calls], [Total Calls], 0)

Calls MoM % =
VAR PrevMonth = CALCULATE([Total Calls], DATEADD('Date'[Date], -1, MONTH))
RETURN
DIVIDE([Total Calls] - PrevMonth, PrevMonth)
```

Also clean up your existing measure display names & number formats:
- `AHT` → rename to `Avg Handle Time (min)` (`0.0`)
- `SLA` → rename to `SLA Compliance %` (`0.0%`)
- `AV-CSAT` → rename to `Avg CSAT` (`0.00`)
- `AV.RR` → rename to `Resolution Rate %` (`0.0%`) — and delete unused `RR` if obsolete
- `CALLS` → rename to `Total Calls` (`#,##0`)

---

## 3. Replace & Fix the 10 Visuals on `Page 1`

1. **Apply Theme:** **View → Themes → Browse for themes** → select `CallCenter_Portfolio_Theme.json`.
2. **Add Header Banner (Top `y=0..88`):**
   - Text box title: `Customer Support & Call Center Performance`
   - 2 Dropdown Slicers on top right: `Date[Month]` (or Year-Month) and `call_center_tickets[resolution_status]`.
3. **Top KPI Row (5 `cardVisual` cards instead of 6):**
   - `Total Calls` (with Reference label: `Calls MoM %`)
   - `SLA Compliance %`
   - `Avg Handle Time (min)`
   - `Avg CSAT`
   - `Escalation Rate %`
   *(Optional: keep `Total agent` & `Number of cx` as small subtitle/reference labels rather than full KPI cards.)*
4. **Middle Left — Fix the Chronological Trend:**
   - Change `stackedAreaChart` → **Line Chart** (or **Line and clustered column chart** with `Total Calls` as bars and `SLA Compliance %` as line).
   - Axis: `Date[Month]` (or `Month Name` sorted by `Month Number`).
   - **Click `...` on visual → Sort axis → `Month` → Sort ascending** (NOT by `CALLS`!).
5. **Middle Right — Fix the Agent AHT Chart:**
   - Change `areaChart` → **Clustered Bar Chart** (horizontal).
   - Y-axis: `support_agents[agent_name]`, X-axis: `Avg Handle Time (min)`, sorted descending.
   - Add a **Constant Line** in the Analytics pane for your target AHT.
6. **Bottom Left — Fix the Agent Escalations Pie Chart:**
   - Change `pieChart` → **Clustered Bar Chart** (or **Table/Matrix** with conditional data bars).
   - Y-axis: `support_agents[agent_name]`, X-axis: `Escalation Rate %` (replace implicit `Sum of escalated_to_manager`!).
7. **Bottom Right — Polish Resolution Status:**
   - Change `pieChart` → **Donut Chart** (`call_center_tickets[resolution_status]` + `Total Calls`).
   - Color `Resolved` = `#0F766E`, `Escalated` = `#D97706`, `Pending/Unresolved` = `#94A3B8`.

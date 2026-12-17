// Project 3: Power Query (M) Cleaning Pipeline for Excel / Power BI
// Paste into Power Query Editor -> Home -> Advanced Editor

let
    Source = Csv.Document(File.Contents("data/raw/raw_retail_transactions.csv"), [Delimiter=",", Columns=12, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    // Filter out cancelled returns and missing guest customer IDs
    CompletedOnly = Table.SelectRows(PromotedHeaders, each [order_status] = "Completed" and [customer_id] <> null and Text.Trim([customer_id]) <> ""),
    // Normalize whitespace in Category & parse mixed ISO / US dates
    TrimmedCategory = Table.TransformColumns(CompletedOnly, {{"category", Text.Trim, type text}, {"order_id", Text.Trim, type text}, {"customer_id", Text.Trim, type text}}),
    TypedColumns = Table.TransformColumnTypes(TrimmedCategory, {
        {"order_date", type date},
        {"quantity", Int64.Type},
        {"unit_price", type number},
        {"discount_pct", Percentage.Type},
        {"gross_revenue", Currency.Type},
        {"net_revenue", Currency.Type},
        {"gross_profit", Currency.Type}
    }, "en-US"),
    PositiveQtyOnly = Table.SelectRows(TypedColumns, each [quantity] > 0),
    DeduplicatedOrders = Table.Distinct(PositiveQtyOnly, {"order_id"})
in
    DeduplicatedOrders

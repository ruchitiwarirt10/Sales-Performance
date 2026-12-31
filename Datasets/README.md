# Wheat Flour Manufacturing & Sales — Synthetic Dataset

This package contains a reproducible, statistically calibrated synthetic database for the Wheat Flour Data Analysis project.

## Files

- `wheat_flour_database.sql` — complete MySQL 8.0 database build with table definitions, keys, indexes and INSERT statements.
- `generate_wheat_flour_data.py` — complete generator; rerun with a fixed seed.
- `Material_list.csv`
- `Sale_Order_List.csv`
- `Order_Hearder.csv`
- `Transaction_Table.csv`
- `Sale_Order_Batch.csv`
- `validation_report.txt` — counts, relationships and aggregate checks.

## Generate again

Python 3.10+ is recommended. Install dependencies:

```bash
pip install numpy pandas
python generate_wheat_flour_data.py --output-dir generated
```

The fixed seed is `20261231`. Re-running with the same package versions produces the same data.

## Load into MySQL Workbench

1. Open `wheat_flour_database.sql` in MySQL Workbench.
2. Connect to a MySQL 8.0 server.
3. Execute the script. It creates and selects the `wheat_flour_analytics` database.

## Relational design

The five table names from the source project are preserved. Foreign keys connect product masters, sales orders, production orders, manufacturing transactions and sales batches. `Sale_Order_Batch.Customer` intentionally references `Sale_Order_List.Sale_Order`, matching the join used by the original Q2 query. Batch-level links are validated across production, WIP consumption and sales.

Some extra compatibility columns are included: `Transaction_Table.Posting_Date` is needed by the original time-based production queries; `Sale_Order_Batch.Group_Product` is needed by the original Q1 query; `Transaction_ID` and `Sales_Record_ID` provide row-level primary keys; `Plant` and `Currency` support the original business context.

## Calibration and limitations

The underlying source dataset is not present in the GitHub repository. Therefore, row-level distributions are modelled from explicit assumptions, while the documented aggregates are used as calibration targets. Exact targets are validated for monthly 2022 category sales, annual category sales from 2021 to 2023, monthly 2023 noodle sales, 2022 top-10 customer volumes, and monthly 2023 production quantities and costs. Values not documented by the original project are generated using unequal customer/SKU demand, seasonal patterns, product-specific recipes, yield loss, batch links and signed movement records.

The source SQL uses a particular signed-quantity convention: 261 consumption rows are positive, 262 reversals negative, 101 production receipt rows negative, and 102 reversals positive. This preserves the original query's `SUM(FG.Quantity_Total) * -1` logic. This is a source-data convention for reproducing the analysis, not a claim that every SAP export uses these signs.

The source query labels `FG_Cost - RM_Cost` as profit. The synthetic database preserves those cost totals, but this difference should not be described as verified net profit or sales revenue without business confirmation of what the source `Cost` field means.

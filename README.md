# Smartphone Inventory & Sales Management Analysis Using MySQL

## Overview
The **Smartphone Inventory & Sales Management System (`inventorydb`)** is a normalized relational database and SQL analytics project built in **MySQL** to manage end-to-end electronics retail and procurement operations across **Smartphones**, **Foldable Phones**, and **Feature Phones**.

By centralizing product variants, real-time stock thresholds, supplier purchase orders, customer registrations, sales orders, and checkout transactions, this project uncovers stock shortages, unfulfilled supplier deliveries, high-value open orders, payment channel trends, and top revenue-generating brands.

---

## Database Architecture (`inventorydb`)
The database consists of **12 interconnected tables** standardized with indexed `VARCHAR` primary keys, `NULL`-cleaned self-referencing hierarchies, and **13 foreign key constraints** to enforce full referential integrity:

| Table Name | Records | Description |
| :--- | :---: | :--- |
| **`brands`** | 52 | Smartphone and mobile device manufacturers |
| **`categories`** | 25 | Hierarchical product categories (self-referencing via `parent_id`) |
| **`suppliers`** | 100 | Vendor contact details and procurement partners |
| **`customers`** | 200 | Registered customer profiles and city locations |
| **`products`** | 825 | Base product catalog, SKUs, and base pricing |
| **`product_variants`** | 2,475 | Hardware configurations (RAM, storage, color, SKU variants, price modifiers) |
| **`inventory`** | 2,475 | Variant stock quantities, low-stock thresholds, and expiry tracking |
| **`purchase_orders`** | 100 | Supplier procurement order headers |
| **`purchase_order_items`** | 353 | Line-item ordered vs. received quantities and unit costs |
| **`sales_orders`** | 200 | Customer order headers, status (`pending`, `processing`, etc.), and totals |
| **`sales_order_items`** | 579 | Line-item variant quantities and unit selling prices |
| **`checkouts`** | 579 | Payment methods (`UPI`, `Card`, `Cash`, `Bank Transfer`, `Other`), discounts, and collections |

### Key Relational Design Highlights
* **13 One-to-Many (`1:M`) Foreign Keys** connecting catalog, inventory, procurement, and sales workflows.
* **Self-Referencing Category Hierarchy** (`categories.parent_id -> categories.id`) supporting parent/sub-category organization.
* **Dual-Level Supplier Tracking** linking `suppliers` to both `purchase_orders` and `purchase_order_items`.

---

## Business Questions & Key SQL Insights
Using multi-table `JOIN`s, `GROUP BY`, `HAVING`, `ORDER BY`, and aggregate functions (`COUNT`, `SUM`, `AVG`), the analysis answers 8 core business questions:

1. **Ultra-Premium Flagship Tier (`base_price > 80,000`):** Identifies flagship models priced at `99,999.99` across brands such as Apple, BlackZone, Infinix, and Motorola.
2. **High-Value Open Orders (`pending` / `processing` > `50,000`):** Flags high-ticket open orders (up to `74,564.53`) awaiting completion so operations teams can prioritize dispatch and prevent delivery delays.
3. **Category Distribution & Pricing:** `Smartphones` represent **797 of 825 products** with the highest average base price (`35,188.20`), compared to `Foldable Phones` (19) and `Feature Phones` (9).
4. **Top Customer Hubs:** Pinpoints cities with the highest registered customer density—including Ambarnath, Bhatpara, Bhusawal, Hapur, and Imphal—to guide regional marketing and logistics.
5. **Payment Channel Performance:** **UPI** leads checkout volume with **216 transactions** and **2,53,24,610.71** collected, followed by **Card** (`2,21,96,958.01`), highlighting strong adoption of digital payments.
6. **Supplier Procurement Backlogs:** Highlights unfulfilled purchase orders such as `PO078` (274 pending units) and `PO080` (261 pending units) with zero received stock.
7. **Critical Stock Shortages:** Flags popular SKUs like *Samsung Galaxy S23* and *iQOO Z6 Lite* that have dropped to **0 units** in stock below their `low_stock_threshold`.
8. **Top Revenue-Generating Brands:** 4-table joins (`brands -> products -> product_variants -> sales_order_items`) reveal **Xiaomi** as the top brand with **393 units sold** and **1,72,13,459.26** in gross revenue, followed by **Zanco** and **Tesla**.

---

## Key Recommendations
* **Automate Low-Stock Restocking:** Trigger automated reorder alerts whenever `inventory.quantity` drops below `low_stock_threshold`, prioritizing out-of-stock SKUs (*Samsung Galaxy S23*, *iQOO Z6 Lite*).
* **Expedite Pending Purchase Orders:** Follow up with suppliers on high-deficit orders (`PO078`, `PO080`) to prevent stockouts across high-demand models.
* **Prioritize Top Revenue Brands:** Maintain strong buffer stock for top-performing brands (Xiaomi, Zanco, Tesla) while offering targeted promotions on mid-tier categories.
* **Leverage Digital Payment Channels:** Continue incentivizing UPI and Card checkouts, which generate the highest transaction volumes and collections.
* **Accelerate Open Order Processing:** Closely monitor high-value `processing` sales orders above `50,000` to ensure timely dispatch and customer satisfaction.

---

## Challenges & Learnings
* **Data Cleaning & Normalization:** Converted raw `TEXT` columns into indexed `VARCHAR` keys and replaced empty strings (`''`) with `NULL` in `categories.parent_id` so foreign key constraints could be enforced cleanly.
* **Schema Integrity:** Resolved the disconnected `suppliers` table by introducing the `purchase_orders` header table and linking `supplier_id` across procurement tables.
* **Multi-Table Analytical Querying:** Built 4-table `JOIN` queries to accurately calculate brand-level sales volume and gross revenue.

---

## Tech Stack & Tools
* **Database:** MySQL / MySQL Workbench (EER Modeling & Schema Design)
* **SQL Concepts:** Primary & Foreign Key Constraints, Multi-table `JOIN`s, `GROUP BY`, `HAVING`, `ORDER BY`, Aggregate Functions (`COUNT`, `SUM`, `AVG`)

---

## Author
**A. MadhuSudhan Reddy**  
[LinkedIn](https://www.linkedin.com/in/madhu-sudhan-reddy-658020301/) | [GitHub](https://github.com/Madhu2546)
```[cite: 46, 50]

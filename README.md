# Customer Segmentation Analysis

> Performing **RFM-based customer segmentation** using SQL (MySQL) and Python on 30,000+ transactional records — identifying high-value customers, purchasing behavior patterns, and targeted marketing opportunities.

---

## Project Overview

This project segments customers into meaningful groups using **Recency, Frequency, and Monetary (RFM)** analysis. It uncovers purchasing trends, channel preferences, and revenue contribution by segment, enabling data-driven marketing decisions.

---

## Tools & Technologies

| Tool       | Purpose                                            |
|------------|----------------------------------------------------|
| MySQL / SQL | Data querying, filtering, RFM calculation         |
| Python      | Data processing, EDA, RFM scoring, visualization  |
| Pandas      | Data manipulation and aggregation                  |
| Matplotlib  | Charts and visual reports                          |
| Excel       | Pivot tables, KPI dashboard, segment reports       |

---

## Project Structure

```
customer_segmentation/
│
├── data/
│   ├── customers.csv          # 5,000 customer profiles
│   └── transactions.csv       # 30,000 transaction records
│
├── sql/
│   └── customer_segmentation_queries.sql   # 12 MySQL queries
│
├── scripts/
│   └── segmentation_analysis.py            # RFM + EDA + charts
│
├── reports/
│   ├── segment_distribution.png
│   ├── avg_spend_by_segment.png
│   ├── revenue_by_category.png
│   ├── channel_distribution.png
│   ├── monthly_active_customers.png
│   └── revenue_by_age_group.png
│
├── excel_dashboard/
│   └── customer_segmentation_dashboard.xlsx   # 5-sheet Excel dashboard
│
├── requirements.txt
└── README.md
```

---

## Dataset Details

### customers.csv (5,000 rows)
| Column | Description |
|--------|-------------|
| Customer_ID | Unique customer identifier |
| Age, Gender | Demographics |
| City, Region | Geographic info |
| Join_Date | Acquisition date |
| Loyalty_Points | Points balance |
| Preferred_Channel | Online / In-Store / Mobile App |

### transactions.csv (30,000 rows)
| Column | Description |
|--------|-------------|
| Transaction_ID | Unique transaction |
| Customer_ID | Links to customers |
| Transaction_Date | Purchase date |
| Category, Product_Name | Product info |
| Amount | Net purchase value |
| Channel, Payment_Method | Behavioral data |
| Return_Flag | Yes/No |

---

## RFM Segmentation Results

| Segment | Customers | Avg Spend | Key Trait |
|---------|-----------|-----------|-----------|
| Champions | ~24% | ₹1,56,065 | Recent, frequent, high spend |
| Loyal Customers | ~39% | ₹94,729 | Regular purchasers |
| Potential Loyalists | ~22% | ₹65,232 | Moderate engagement |
| At Risk | — | — | Previously active, now lapsing |
| New Customers | ~1% | ₹10,412 | Recently joined |
| Lost Customers | ~13% | ₹31,841 | Inactive for 9+ months |

---

## SQL Analysis Highlights

Queries in `sql/customer_segmentation_queries.sql` cover:
1. RFM base calculation (Recency, Frequency, Monetary per customer)
2. RFM scoring (1–4 scale per dimension)
3. Customer segment assignment
4. Segment-level revenue summary
5. High-value customer identification (top 100)
6. Revenue by product category
7. Channel preference analysis
8. Monthly purchasing trend
9. Retention: repeat vs one-time buyers
10. Regional customer distribution
11. Payment method analysis
12. Age group segmentation

---

## Excel Dashboard Sheets

The file `excel_dashboard/customer_segmentation_dashboard.xlsx` contains:
- **RFM Scores** — Full RFM table with scores per customer
- **Segment Summary** — Avg recency, frequency, monetary by segment
- **Category Analysis** — Revenue and transaction count per category
- **Monthly Trend** — Month-wise active customers and revenue
- **Regional Summary** — Performance breakdown by region

> To build Pivot Charts: select any sheet → Insert → PivotTable → use the fields described in each sheet.

---

## Power BI / Excel Dashboard (Replication Guide)

### Recommended Visuals
- **Donut Chart** → Segment Distribution (RFM Scores sheet)
- **Bar Chart** → Avg Spend by Segment
- **Line Chart** → Monthly Active Customers
- **Clustered Bar** → Revenue by Category & Channel
- **Slicer** → Filter by Region, Gender, Year

---

## How to Run

```bash
# 1. Install dependencies
pip install -r requirements.txt

# 2. Generate datasets
cd scripts
python3 segmentation_analysis.py

# 3. SQL — load in MySQL Workbench or DBeaver
#    Import data/customers.csv and data/transactions.csv as tables
#    Run sql/customer_segmentation_queries.sql
```

---

## Author

**[Your Name]**  
Data Analyst | SQL · Python · Excel · Power BI  
[LinkedIn](#) | [GitHub](#)

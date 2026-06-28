"""
Customer Segmentation Analysis
================================
Python EDA — RFM Segmentation + Charts + Excel Dashboard
"""

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
import warnings
import os

warnings.filterwarnings('ignore')

DATA_DIR    = '../data'
REPORTS_DIR = '../reports'
EXCEL_DIR   = '../excel_dashboard'
os.makedirs(REPORTS_DIR, exist_ok=True)
os.makedirs(EXCEL_DIR, exist_ok=True)

COLORS = ['#1976D2', '#43A047', '#FB8C00', '#E53935', '#8E24AA', '#00897B']

# ════════════════════════════════════════════════════
# 1. LOAD DATA
# ════════════════════════════════════════════════════
print("=" * 60)
print("CUSTOMER SEGMENTATION ANALYSIS")
print("=" * 60)

customers = pd.read_csv(f'{DATA_DIR}/customers.csv', parse_dates=['Join_Date'])
txn       = pd.read_csv(f'{DATA_DIR}/transactions.csv', parse_dates=['Transaction_Date'])
txn_clean = txn[txn['Return_Flag'] == 'No'].copy()

print(f"\nCustomers   : {len(customers):,}")
print(f"Transactions: {len(txn):,}  |  Valid (no returns): {len(txn_clean):,}")

# ════════════════════════════════════════════════════
# 2. RFM SEGMENTATION
# ════════════════════════════════════════════════════
snapshot_date = pd.Timestamp('2024-01-01')

rfm = txn_clean.groupby('Customer_ID').agg(
    Recency   = ('Transaction_Date', lambda x: (snapshot_date - x.max()).days),
    Frequency = ('Transaction_ID', 'count'),
    Monetary  = ('Amount', 'sum')
).reset_index()

# Score each dimension 1–4
rfm['R_Score'] = pd.cut(rfm['Recency'],   bins=[0,90,180,270,9999], labels=[4,3,2,1]).astype(int)
rfm['F_Score'] = pd.cut(rfm['Frequency'], bins=[0,2,7,14,9999],     labels=[1,2,3,4]).astype(int)
rfm['M_Score'] = pd.cut(rfm['Monetary'],  bins=[0,20000,50000,100000,9999999], labels=[1,2,3,4]).astype(int)
rfm['RFM_Score'] = rfm['R_Score'] + rfm['F_Score'] + rfm['M_Score']

def assign_segment(row):
    s = row['RFM_Score']
    if s >= 10:           return 'Champions'
    elif s >= 8:          return 'Loyal Customers'
    elif s >= 6:          return 'Potential Loyalists'
    elif row['R_Score'] >= 3 and (row['F_Score'] + row['M_Score']) <= 3: return 'New Customers'
    elif row['R_Score'] <= 2 and (row['F_Score'] + row['M_Score']) >= 6: return 'At Risk'
    else:                 return 'Lost Customers'

rfm['Segment'] = rfm.apply(assign_segment, axis=1)

print("\n── RFM Segment Summary ──")
seg_summary = rfm.groupby('Segment').agg(
    Count    = ('Customer_ID','count'),
    Avg_Recency  = ('Recency','mean'),
    Avg_Frequency= ('Frequency','mean'),
    Avg_Monetary = ('Monetary','mean'),
    Total_Revenue= ('Monetary','sum')
).round(2)
print(seg_summary.to_string())

# ════════════════════════════════════════════════════
# 3. CHARTS
# ════════════════════════════════════════════════════
plt.style.use('seaborn-v0_8-whitegrid')

# ── 3a. Customer Segment Distribution (Donut) ──────
seg_counts = rfm['Segment'].value_counts()
fig, ax = plt.subplots(figsize=(8, 7))
wedges, texts, autotexts = ax.pie(
    seg_counts.values, labels=seg_counts.index,
    autopct='%1.1f%%', colors=COLORS[:len(seg_counts)],
    startangle=90, pctdistance=0.80,
    wedgeprops=dict(width=0.55)
)
for t in autotexts: t.set_fontsize(9)
ax.set_title('Customer Segment Distribution (RFM)', fontsize=14, fontweight='bold', pad=14)
plt.tight_layout()
plt.savefig(f'{REPORTS_DIR}/segment_distribution.png', dpi=150)
plt.close()
print("\n[Saved] segment_distribution.png")

# ── 3b. Avg Monetary by Segment (Bar) ──────────────
seg_mon = rfm.groupby('Segment')['Monetary'].mean().sort_values(ascending=True)
fig, ax = plt.subplots(figsize=(9, 5))
bars = ax.barh(seg_mon.index, seg_mon.values / 1000, color=COLORS[:len(seg_mon)], edgecolor='white')
ax.set_title('Average Spend per Customer by Segment (₹K)', fontsize=13, fontweight='bold')
ax.set_xlabel('Avg Monetary Value (₹ Thousands)')
for bar in bars:
    ax.text(bar.get_width() + 0.5, bar.get_y() + bar.get_height()/2,
            f'₹{bar.get_width():.1f}K', va='center', fontsize=9)
plt.tight_layout()
plt.savefig(f'{REPORTS_DIR}/avg_spend_by_segment.png', dpi=150)
plt.close()
print("[Saved] avg_spend_by_segment.png")

# ── 3c. Revenue by Category ────────────────────────
cat_rev = txn_clean.groupby('Category')['Amount'].sum().sort_values(ascending=False)
fig, ax = plt.subplots(figsize=(9, 5))
ax.bar(cat_rev.index, cat_rev.values / 1e6, color=COLORS, edgecolor='white')
ax.set_title('Revenue by Product Category', fontsize=13, fontweight='bold')
ax.set_ylabel('Revenue (₹ Millions)')
plt.xticks(rotation=20)
plt.tight_layout()
plt.savefig(f'{REPORTS_DIR}/revenue_by_category.png', dpi=150)
plt.close()
print("[Saved] revenue_by_category.png")

# ── 3d. Channel Distribution ───────────────────────
channel = txn_clean['Channel'].value_counts()
fig, ax = plt.subplots(figsize=(7, 5))
ax.bar(channel.index, channel.values, color=COLORS[:3], edgecolor='white')
ax.set_title('Transactions by Purchase Channel', fontsize=13, fontweight='bold')
ax.set_ylabel('Number of Transactions')
for i, v in enumerate(channel.values):
    ax.text(i, v + 50, f'{v:,}', ha='center', fontsize=10)
plt.tight_layout()
plt.savefig(f'{REPORTS_DIR}/channel_distribution.png', dpi=150)
plt.close()
print("[Saved] channel_distribution.png")

# ── 3e. Monthly Active Customers ───────────────────
txn_clean['YearMonth'] = txn_clean['Transaction_Date'].dt.to_period('M')
monthly_cust = txn_clean.groupby('YearMonth')['Customer_ID'].nunique()
fig, ax = plt.subplots(figsize=(12, 5))
monthly_cust.plot(ax=ax, marker='o', color=COLORS[0], linewidth=2)
ax.set_title('Monthly Active Customers', fontsize=13, fontweight='bold')
ax.set_xlabel('Month')
ax.set_ylabel('Unique Active Customers')
ax.fill_between(range(len(monthly_cust)), monthly_cust.values, alpha=0.15, color=COLORS[0])
plt.xticks(rotation=45)
plt.tight_layout()
plt.savefig(f'{REPORTS_DIR}/monthly_active_customers.png', dpi=150)
plt.close()
print("[Saved] monthly_active_customers.png")

# ── 3f. Age Group Revenue ──────────────────────────
merged = txn_clean.merge(customers[['Customer_ID','Age','Region','Gender']], on='Customer_ID')
merged['Age_Group'] = pd.cut(merged['Age'],
    bins=[0,25,35,50,100],
    labels=['18–25 (Gen Z)', '26–35 (Millennials)', '36–50 (Gen X)', '50+ (Boomers)'])
age_rev = merged.groupby('Age_Group', observed=True)['Amount'].sum()
fig, ax = plt.subplots(figsize=(8, 5))
ax.bar(age_rev.index, age_rev.values / 1e6, color=COLORS[:4], edgecolor='white')
ax.set_title('Revenue by Age Group', fontsize=13, fontweight='bold')
ax.set_ylabel('Revenue (₹ Millions)')
plt.tight_layout()
plt.savefig(f'{REPORTS_DIR}/revenue_by_age_group.png', dpi=150)
plt.close()
print("[Saved] revenue_by_age_group.png")

# ════════════════════════════════════════════════════
# 4. EXCEL DASHBOARD EXPORT
# ════════════════════════════════════════════════════
with pd.ExcelWriter(f'{EXCEL_DIR}/customer_segmentation_dashboard.xlsx', engine='openpyxl') as writer:
    # RFM full table
    rfm.round(2).to_excel(writer, sheet_name='RFM Scores', index=False)

    # Segment summary
    seg_summary.reset_index().to_excel(writer, sheet_name='Segment Summary', index=False)

    # Category revenue
    cat_summary = txn_clean.groupby('Category').agg(
        Transactions=('Transaction_ID','count'),
        Revenue=('Amount','sum'),
        Avg_Order_Value=('Amount','mean')
    ).round(2).reset_index()
    cat_summary.to_excel(writer, sheet_name='Category Analysis', index=False)

    # Monthly trend
    monthly_trend = txn_clean.groupby(
        [txn_clean['Transaction_Date'].dt.year.rename('Year'),
         txn_clean['Transaction_Date'].dt.month.rename('Month')]
    ).agg(Transactions=('Transaction_ID','count'),
          Revenue=('Amount','sum'),
          Unique_Customers=('Customer_ID','nunique')
    ).round(2).reset_index()
    monthly_trend.to_excel(writer, sheet_name='Monthly Trend', index=False)

    # Regional summary
    reg_summary = merged.groupby('Region').agg(
        Customers=('Customer_ID','nunique'),
        Transactions=('Transaction_ID','count'),
        Revenue=('Amount','sum')
    ).round(2).reset_index()
    reg_summary.to_excel(writer, sheet_name='Regional Summary', index=False)

print("\n[Saved] customer_segmentation_dashboard.xlsx")
print("\n✓ Customer Segmentation Analysis Complete!")

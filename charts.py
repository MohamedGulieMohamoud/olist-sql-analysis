"""
Make the README charts for the Olist SQL project.

Runs 3 queries on the local `olist` MySQL database and saves 3 PNG charts
in the images/ folder.

Before running (PowerShell):
    pip install matplotlib
    $env:MYSQL_PASSWORD="your-mysql-password"
    python charts.py
"""
import os

import matplotlib.pyplot as plt
from matplotlib.ticker import FuncFormatter

try:
    import MySQLdb as mysql      # mysqlclient (already installed with Flask-MySQLdb)
except ImportError:
    import pymysql as mysql      # fallback: pip install pymysql

# ---------- Chart style (one blue, recessive grid, dark text) ----------
BLUE = "#257de0"
TEXT = "#191919"
MUTED = "#666666"
GRID = "#e6e6e6"

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 11,
    "text.color": TEXT,
    "axes.labelcolor": MUTED,
    "axes.edgecolor": GRID,
    "xtick.color": MUTED,
    "ytick.color": MUTED,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.titlesize": 14,
    "axes.titleweight": "bold",
    "axes.titlelocation": "left",
})

OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "images")
os.makedirs(OUT_DIR, exist_ok=True)


def run_query(sql):
    """Run a SQL query on the olist database and return all rows."""
    conn = mysql.connect(host="localhost", user="root",
                         passwd=os.environ.get("MYSQL_PASSWORD", ""),
                         db="olist", charset="utf8mb4")
    cur = conn.cursor()
    cur.execute(sql)
    rows = cur.fetchall()
    cur.close()
    conn.close()
    return rows


def thousands(x, _pos=None, decimals=1):
    """Axis label: 0 -> 0, 950000 -> 950k, 1200000 -> 1.2M"""
    if x == 0:
        return "0"
    return f"{x / 1e6:.{decimals}f}M" if x >= 1e6 else f"{x / 1e3:.0f}k"


def save(fig, name):
    path = os.path.join(OUT_DIR, name)
    fig.savefig(path, dpi=150, bbox_inches="tight", facecolor="white")
    plt.close(fig)
    print("Saved", path)


# ---------- Chart 1: monthly revenue (Business question 1) ----------
rows = run_query("""
    SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
           SUM(i.price) AS revenue
    FROM orders o
    JOIN order_items i ON o.order_id = i.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY month
    HAVING month BETWEEN '2017-01' AND '2018-08'
    ORDER BY month
""")
months = [r[0] for r in rows]
revenue = [float(r[1]) for r in rows]

fig, ax = plt.subplots(figsize=(10, 4.8))
ax.plot(months, revenue, color=BLUE, linewidth=2, marker="o", markersize=5)
ax.yaxis.set_major_formatter(FuncFormatter(thousands))
ax.grid(axis="y", color=GRID, linewidth=0.8)
ax.set_axisbelow(True)
ax.set_ylim(0, max(revenue) * 1.18)
ax.set_xticks(range(0, len(months), 2))
ax.set_xticklabels(months[::2], rotation=45, ha="right")
peak = months.index("2017-11")
ax.annotate("Nov 2017: Black Friday\n+52% vs October",
            xy=(peak, revenue[peak]), xytext=(peak - 6.5, revenue[peak] * 1.06),
            fontsize=10, color=TEXT,
            arrowprops=dict(arrowstyle="-", color=MUTED, linewidth=1))
ax.set_title("Revenue grew fast in 2017, then levelled off in 2018")
ax.set_ylabel("Revenue (delivered orders, BRL)")
save(fig, "monthly_revenue.png")

# ---------- Chart 2: review score vs lateness (Business question 4) ----------
rows = run_query("""
    WITH delivered AS (
        SELECT order_id,
               DATEDIFF(order_delivered_customer_date,
                        order_estimated_delivery_date) AS days_late
        FROM orders
        WHERE order_status = 'delivered'
          AND order_delivered_customer_date IS NOT NULL
    ),
    grouped AS (
        SELECT order_id,
               CASE WHEN days_late <= 0 THEN '1. On time'
                    WHEN days_late <= 3 THEN '2. 1-3 days late'
                    WHEN days_late <= 7 THEN '3. 4-7 days late'
                    ELSE '4. 8+ days late' END AS lateness
        FROM delivered
    )
    SELECT g.lateness, AVG(r.review_score) AS avg_score
    FROM grouped g
    JOIN reviews r ON g.order_id = r.order_id
    GROUP BY g.lateness
    ORDER BY g.lateness
""")
labels = [r[0][3:] for r in rows]          # remove the "1. " ordering prefix
scores = [float(r[1]) for r in rows]

fig, ax = plt.subplots(figsize=(8, 4.8))
bars = ax.bar(labels, scores, color=BLUE, width=0.6)
for bar, score in zip(bars, scores):
    ax.text(bar.get_x() + bar.get_width() / 2, score + 0.08, f"{score:.2f}",
            ha="center", va="bottom", fontsize=11, color=TEXT)
ax.set_ylim(0, 5)
ax.grid(axis="y", color=GRID, linewidth=0.8)
ax.set_axisbelow(True)
ax.set_title("Every day late lowers the review score")
ax.set_ylabel("Average review score (1-5 stars)")
save(fig, "reviews_vs_lateness.png")

# ---------- Chart 3: top 10 categories by revenue (Business question 2) ----------
rows = run_query("""
    SELECT COALESCE(t.product_category_name_english,
                    p.product_category_name, 'unknown') AS category,
           SUM(i.price) AS revenue
    FROM orders o
    JOIN order_items i ON o.order_id = i.order_id
    JOIN products p    ON i.product_id = p.product_id
    LEFT JOIN category_translation t
           ON p.product_category_name = t.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY category
    ORDER BY revenue DESC
    LIMIT 10
""")
categories = [r[0].replace("_", " ") for r in rows][::-1]   # biggest at the top
cat_revenue = [float(r[1]) for r in rows][::-1]

fig, ax = plt.subplots(figsize=(9, 5.2))
bars = ax.barh(categories, cat_revenue, color=BLUE, height=0.6)
for bar, value in zip(bars, cat_revenue):
    ax.text(value + max(cat_revenue) * 0.01, bar.get_y() + bar.get_height() / 2,
            thousands(value, decimals=2), va="center", fontsize=10, color=TEXT)
ax.xaxis.set_major_formatter(FuncFormatter(thousands))
ax.set_xlim(0, max(cat_revenue) * 1.12)
ax.grid(axis="x", color=GRID, linewidth=0.8)
ax.set_axisbelow(True)
ax.set_title("Top 10 categories bring 62% of revenue")
ax.set_xlabel("Revenue (delivered orders, BRL)")
save(fig, "top_categories.png")

print("Done: 3 charts saved in the images folder.")
# Ecommerce Sales Analysis

End-to-end e-commerce sales and profitability analysis on the Superstore dataset using **Python**, **Streamlit**, **MySQL**, and **Power BI**.

## Repository Structure

```text
Ecommerce_Sales_Analysis/
├── Dataset/
│   ├── sample_-_superstore.xls    # Raw Superstore Excel dataset
│   ├── superstore_eda.csv         # Processed dataset exported from Python EDA
│   └── superstore_mysql.csv       # CSV formatted for MySQL import
├── app.py                         # Interactive Streamlit analytics dashboard
├── requirements.txt               # Python dependencies for Streamlit app
├── Ecommerce_Sales_Analysis.ipynb # Exploratory Data Analysis (Python)
├── Ecommerce_Sales_Analysis.sql   # MySQL table setup & analytical SQL queries
└── Ecommerce_Sales_Dashboard.pbix # Interactive Power BI dashboard
```

## Tools & Technologies

- **Python & Streamlit**: `streamlit`, `pandas`, `altair`, `numpy`, `matplotlib`, `seaborn`
- **SQL**: MySQL (`LOAD DATA LOCAL INFILE`, aggregations, profit margin & trend queries)
- **BI & Visualization**: Microsoft Power BI (`.pbix`) & Streamlit Web Dashboard (`app.py`)

## Key Areas Covered

- **Overall KPIs**: Total sales, total profit, profit margin, total orders, unique customers, quantity sold, and average order value (AOV).
- **Category & Sub-Category Performance**: Revenue, profit, profit margin, average discount, and loss-making sub-categories/products.
- **Customer & Segment Analysis**: Order counts, AOV, and top customers by sales and profit.
- **Geographic Analysis**: Sales, profit, and profitability status across regions, states/provinces, and cities.
- **Time Series Trends**: Yearly, quarterly, and monthly sales and profit performance.
- **Discount & Shipping Impact**: Relationship between discount levels, shipping modes, sales, and profit.

## Getting Started

1. **Streamlit Dashboard**:
   ```bash
   pip install -r requirements.txt
   streamlit run app.py
   ```
2. **Python EDA**: Open `Ecommerce_Sales_Analysis.ipynb` in Jupyter Notebook / JupyterLab and update the dataset path if running from a different directory.
3. **MySQL**: Create/select the `ecommerce_sales` database and execute the statements in `Ecommerce_Sales_Analysis.sql` (updating the `LOAD DATA LOCAL INFILE` path to match your local `Dataset/superstore_mysql.csv` location).
4. **Power BI**: Open `Ecommerce_Sales_Dashboard.pbix` in Power BI Desktop.

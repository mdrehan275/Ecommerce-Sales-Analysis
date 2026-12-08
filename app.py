from pathlib import Path

import altair as alt
import pandas as pd
import streamlit as st

st.set_page_config(
    page_title="E-Commerce Sales & Profit Analytics",
    page_icon="📊",
    layout="wide",
    initial_sidebar_state="expanded",
)

DATA_PATH = Path(__file__).parent / "Dataset" / "superstore_eda.csv"


@st.cache_data
def load_data(path: Path) -> pd.DataFrame:
    """Load and enrich the cleaned Superstore dataset."""
    df = pd.read_csv(path)
    df["Order Date"] = pd.to_datetime(df["Order Date"])
    df["Ship Date"] = pd.to_datetime(df["Ship Date"])
    df["Order Year"] = df["Order Date"].dt.year
    df["Order Month Date"] = df["Order Date"].dt.to_period("M").dt.to_timestamp()
    df["Shipping Days"] = (df["Ship Date"] - df["Order Date"]).dt.days
    return df


def format_currency(value: float) -> str:
    """Format numeric values as USD currency."""
    return f"${value:,.2f}"


def make_horizontal_bar(
    data: pd.DataFrame,
    x_col: str,
    y_col: str,
    x_title: str,
    y_title: str,
    color_by_sign: bool = False,
    color_hex: str = "#2563eb",
    height: int = 360,
) -> alt.Chart:
    """Create a sorted horizontal Altair bar chart with tooltips."""
    color_enc = (
        alt.condition(
            alt.datum[x_col] >= 0,
            alt.value("#16a34a"),
            alt.value("#dc2626"),
        )
        if color_by_sign
        else alt.value(color_hex)
    )
    return (
        alt.Chart(data)
        .mark_bar(cornerRadiusTopRight=4, cornerRadiusBottomRight=4)
        .encode(
            x=alt.X(f"{x_col}:Q", title=x_title, axis=alt.Axis(format="$,.0f")),
            y=alt.Y(f"{y_col}:N", sort="-x", title=y_title),
            color=color_enc,
            tooltip=[
                alt.Tooltip(f"{y_col}:N", title=y_title),
                alt.Tooltip(f"{x_col}:Q", title=x_title, format="$,.2f"),
            ],
        )
        .properties(height=height)
    )


def aggregate_metrics(df: pd.DataFrame, group_col: str) -> pd.DataFrame:
    """Aggregate sales, profit, orders, quantity, and profit margin by a dimension."""
    grouped = (
        df.groupby(group_col, as_index=False)
        .agg(
            Sales=("Sales", "sum"),
            Profit=("Profit", "sum"),
            Orders=("Order ID", "nunique"),
            Quantity=("Quantity", "sum"),
            Avg_Discount=("Discount", "mean"),
        )
        .sort_values("Sales", ascending=False)
    )
    grouped["Profit Margin (%)"] = (
        (grouped["Profit"] / grouped["Sales"]) * 100
    ).where(grouped["Sales"] != 0, 0.0)
    return grouped


def render_sidebar(df: pd.DataFrame) -> pd.DataFrame:
    """Render sidebar filters and return the filtered DataFrame."""
    st.sidebar.header("Filters")

    min_date = df["Order Date"].min().date()
    max_date = df["Order Date"].max().date()
    date_range = st.sidebar.date_input(
        "Order Date Range",
        value=(min_date, max_date),
        min_value=min_date,
        max_value=max_date,
    )

    if isinstance(date_range, (tuple, list)) and len(date_range) == 2:
        start_date, end_date = date_range
    else:
        start_date = date_range[0] if isinstance(date_range, (tuple, list)) else date_range
        end_date = max_date

    countries = sorted(df["Country/Region"].dropna().unique())
    selected_countries = st.sidebar.multiselect("Country / Region", countries, default=countries)

    regions = sorted(df["Region"].dropna().unique())
    selected_regions = st.sidebar.multiselect("Region", regions, default=regions)

    categories = sorted(df["Category"].dropna().unique())
    selected_categories = st.sidebar.multiselect("Category", categories, default=categories)

    segments = sorted(df["Segment"].dropna().unique())
    selected_segments = st.sidebar.multiselect("Customer Segment", segments, default=segments)

    ship_modes = sorted(df["Ship Mode"].dropna().unique())
    selected_ship_modes = st.sidebar.multiselect("Ship Mode", ship_modes, default=ship_modes)

    mask = (
        (df["Order Date"].dt.date >= start_date)
        & (df["Order Date"].dt.date <= end_date)
        & (df["Country/Region"].isin(selected_countries))
        & (df["Region"].isin(selected_regions))
        & (df["Category"].isin(selected_categories))
        & (df["Segment"].isin(selected_segments))
        & (df["Ship Mode"].isin(selected_ship_modes))
    )
    return df.loc[mask].copy()


def render_kpis(df: pd.DataFrame) -> None:
    """Display top-level KPI metrics."""
    total_sales = df["Sales"].sum()
    total_profit = df["Profit"].sum()
    profit_margin = (total_profit / total_sales * 100) if total_sales else 0.0
    total_orders = df["Order ID"].nunique()
    total_quantity = int(df["Quantity"].sum())
    aov = (total_sales / total_orders) if total_orders else 0.0
    avg_discount = df["Discount"].mean() * 100

    c1, c2, c3, c4, c5 = st.columns(5)
    c1.metric("Total Sales", format_currency(total_sales))
    c2.metric("Total Profit", format_currency(total_profit))
    c3.metric("Profit Margin", f"{profit_margin:.2f}%")
    c4.metric("Total Orders", f"{total_orders:,}", delta=f"{total_quantity:,} units", delta_color="off")
    c5.metric("Avg Order Value", format_currency(aov), delta=f"{avg_discount:.1f}% avg discount", delta_color="off")


def render_overview_tab(df: pd.DataFrame) -> None:
    """Render time-series trends, category performance, and segment/shipping breakdowns."""
    monthly = (
        df.groupby("Order Month Date", as_index=False)[["Sales", "Profit"]]
        .sum()
        .sort_values("Order Month Date")
    )
    monthly_melted = monthly.melt(
        id_vars="Order Month Date",
        value_vars=["Sales", "Profit"],
        var_name="Metric",
        value_name="Amount",
    )

    st.subheader("Monthly Sales & Profit Trend")
    trend_chart = (
        alt.Chart(monthly_melted)
        .mark_line(point=True)
        .encode(
            x=alt.X("Order Month Date:T", title="Month"),
            y=alt.Y("Amount:Q", title="Amount (USD)", axis=alt.Axis(format="$,.0f")),
            color=alt.Color(
                "Metric:N",
                scale=alt.Scale(domain=["Sales", "Profit"], range=["#2563eb", "#16a34a"]),
            ),
            tooltip=[
                alt.Tooltip("Order Month Date:T", title="Month", format="%b %Y"),
                alt.Tooltip("Metric:N", title="Metric"),
                alt.Tooltip("Amount:Q", title="Amount", format="$,.2f"),
            ],
        )
        .properties(height=340)
    )
    st.altair_chart(trend_chart, width="stretch")

    col1, col2 = st.columns(2)
    cat_df = aggregate_metrics(df, "Category")
    with col1:
        st.subheader("Sales & Profit by Category")
        cat_melted = cat_df.melt(
            id_vars="Category",
            value_vars=["Sales", "Profit"],
            var_name="Metric",
            value_name="Amount",
        )
        cat_chart = (
            alt.Chart(cat_melted)
            .mark_bar(cornerRadiusTopLeft=4, cornerRadiusTopRight=4)
            .encode(
                x=alt.X("Category:N", title="Category"),
                y=alt.Y("Amount:Q", title="Amount (USD)", axis=alt.Axis(format="$,.0f")),
                xOffset="Metric:N",
                color=alt.Color(
                    "Metric:N",
                    scale=alt.Scale(domain=["Sales", "Profit"], range=["#2563eb", "#16a34a"]),
                ),
                tooltip=[
                    alt.Tooltip("Category:N"),
                    alt.Tooltip("Metric:N"),
                    alt.Tooltip("Amount:Q", format="$,.2f"),
                ],
            )
            .properties(height=320)
        )
        st.altair_chart(cat_chart, width="stretch")

    with col2:
        st.subheader("Profit Margin by Category (%)")
        margin_chart = (
            alt.Chart(cat_df)
            .mark_bar(cornerRadiusTopLeft=4, cornerRadiusTopRight=4, color="#0ea5e9")
            .encode(
                x=alt.X("Category:N", title="Category"),
                y=alt.Y("Profit Margin (%):Q", title="Profit Margin (%)"),
                tooltip=[
                    alt.Tooltip("Category:N"),
                    alt.Tooltip("Profit Margin (%):Q", format=".2f"),
                    alt.Tooltip("Sales:Q", format="$,.2f"),
                    alt.Tooltip("Profit:Q", format="$,.2f"),
                ],
            )
            .properties(height=320)
        )
        st.altair_chart(margin_chart, width="stretch")

    col3, col4 = st.columns(2)
    with col3:
        st.subheader("Customer Segment Breakdown")
        seg_df = aggregate_metrics(df, "Segment")
        st.dataframe(
            seg_df[["Segment", "Orders", "Sales", "Profit", "Profit Margin (%)"]],
            hide_index=True,
            width="stretch",
            column_config={
                "Sales": st.column_config.NumberColumn(format="$%,.2f"),
                "Profit": st.column_config.NumberColumn(format="$%,.2f"),
                "Profit Margin (%)": st.column_config.NumberColumn(format="%.2f%%"),
            },
        )

    with col4:
        st.subheader("Shipping Mode Breakdown")
        ship_df = aggregate_metrics(df, "Ship Mode")
        st.dataframe(
            ship_df[["Ship Mode", "Orders", "Sales", "Profit", "Profit Margin (%)"]],
            hide_index=True,
            width="stretch",
            column_config={
                "Sales": st.column_config.NumberColumn(format="$%,.2f"),
                "Profit": st.column_config.NumberColumn(format="$%,.2f"),
                "Profit Margin (%)": st.column_config.NumberColumn(format="%.2f%%"),
            },
        )


def render_products_tab(df: pd.DataFrame) -> None:
    """Render sub-category performance, discount impact, and top/loss-making products."""
    sub_df = aggregate_metrics(df, "Sub-Category")
    col1, col2 = st.columns(2)
    with col1:
        st.subheader("Sales by Sub-Category")
        st.altair_chart(
            make_horizontal_bar(
                sub_df, "Sales", "Sub-Category", "Total Sales (USD)", "Sub-Category", height=440
            ),
            width="stretch",
        )
    with col2:
        st.subheader("Profit by Sub-Category")
        st.altair_chart(
            make_horizontal_bar(
                sub_df,
                "Profit",
                "Sub-Category",
                "Total Profit (USD)",
                "Sub-Category",
                color_by_sign=True,
                height=440,
            ),
            width="stretch",
        )

    st.subheader("Discount Impact on Average Profit & Sales")
    disc_df = (
        df.groupby("Discount", as_index=False)
        .agg(Avg_Sales=("Sales", "mean"), Avg_Profit=("Profit", "mean"), Orders=("Order ID", "nunique"))
        .sort_values("Discount")
    )
    disc_df["Discount Label"] = (disc_df["Discount"] * 100).round(0).astype(int).astype(str) + "%"
    disc_chart = (
        alt.Chart(disc_df)
        .mark_bar(cornerRadiusTopLeft=4, cornerRadiusTopRight=4)
        .encode(
            x=alt.X("Discount Label:N", sort=list(disc_df["Discount Label"]), title="Discount Level"),
            y=alt.Y("Avg_Profit:Q", title="Average Profit (USD)", axis=alt.Axis(format="$,.0f")),
            color=alt.condition(
                alt.datum.Avg_Profit >= 0,
                alt.value("#16a34a"),
                alt.value("#dc2626"),
            ),
            tooltip=[
                alt.Tooltip("Discount Label:N", title="Discount"),
                alt.Tooltip("Avg_Profit:Q", title="Avg Profit", format="$,.2f"),
                alt.Tooltip("Avg_Sales:Q", title="Avg Sales", format="$,.2f"),
                alt.Tooltip("Orders:Q", title="Orders"),
            ],
        )
        .properties(height=300)
    )
    st.altair_chart(disc_chart, width="stretch")

    st.subheader("Product Rankings")
    view_mode = st.radio(
        "View",
        ["Top 10 by Sales", "Top 10 by Profit", "Top 10 Loss-Making Products"],
        horizontal=True,
    )
    prod_df = aggregate_metrics(df, "Product Name")
    if view_mode == "Top 10 by Sales":
        prod_view = prod_df.nlargest(10, "Sales")
        metric_col, color_sign = "Sales", False
    elif view_mode == "Top 10 by Profit":
        prod_view = prod_df.nlargest(10, "Profit")
        metric_col, color_sign = "Profit", True
    else:
        prod_view = prod_df[prod_df["Profit"] < 0].nsmallest(10, "Profit")
        metric_col, color_sign = "Profit", True

    if prod_view.empty:
        st.info("No matching products for the current filter selection.")
    else:
        st.altair_chart(
            make_horizontal_bar(
                prod_view,
                metric_col,
                "Product Name",
                f"Total {metric_col} (USD)",
                "Product",
                color_by_sign=color_sign,
                height=360,
            ),
            width="stretch",
        )


def render_geography_customers_tab(df: pd.DataFrame) -> None:
    """Render regional, state, city, and customer rankings."""
    reg_df = aggregate_metrics(df, "Region")
    st.subheader("Performance by Region")
    st.dataframe(
        reg_df[["Region", "Orders", "Quantity", "Sales", "Profit", "Profit Margin (%)"]],
        hide_index=True,
        width="stretch",
        column_config={
            "Sales": st.column_config.NumberColumn(format="$%,.2f"),
            "Profit": st.column_config.NumberColumn(format="$%,.2f"),
            "Profit Margin (%)": st.column_config.NumberColumn(format="%.2f%%"),
        },
    )

    state_df = aggregate_metrics(df, "State/Province")
    col1, col2 = st.columns(2)
    with col1:
        st.subheader("Top 10 States / Provinces by Sales")
        st.altair_chart(
            make_horizontal_bar(
                state_df.nlargest(10, "Sales"),
                "Sales",
                "State/Province",
                "Total Sales (USD)",
                "State / Province",
            ),
            width="stretch",
        )
    with col2:
        st.subheader("Top 10 States / Provinces by Profit")
        st.altair_chart(
            make_horizontal_bar(
                state_df.nlargest(10, "Profit"),
                "Profit",
                "State/Province",
                "Total Profit (USD)",
                "State / Province",
                color_by_sign=True,
            ),
            width="stretch",
        )

    cust_df = aggregate_metrics(df, "Customer Name")
    col3, col4 = st.columns(2)
    with col3:
        st.subheader("Top 10 Customers by Sales")
        st.altair_chart(
            make_horizontal_bar(
                cust_df.nlargest(10, "Sales"),
                "Sales",
                "Customer Name",
                "Total Sales (USD)",
                "Customer",
                color_hex="#7c3aed",
            ),
            width="stretch",
        )
    with col4:
        st.subheader("Top 10 Cities by Sales")
        city_df = aggregate_metrics(df, "City")
        st.altair_chart(
            make_horizontal_bar(
                city_df.nlargest(10, "Sales"),
                "Sales",
                "City",
                "Total Sales (USD)",
                "City",
                color_hex="#0891b2",
            ),
            width="stretch",
        )


def render_data_tab(df: pd.DataFrame) -> None:
    """Render searchable raw data preview and CSV export."""
    st.subheader("Filtered Dataset Explorer")
    search = st.text_input("Search by Order ID, Customer Name, City, or Product Name", "")
    display_df = df
    if search.strip():
        q = search.strip()
        text_mask = (
            df["Order ID"].astype(str).str.contains(q, case=False, na=False)
            | df["Customer Name"].astype(str).str.contains(q, case=False, na=False)
            | df["City"].astype(str).str.contains(q, case=False, na=False)
            | df["Product Name"].astype(str).str.contains(q, case=False, na=False)
        )
        display_df = df.loc[text_mask]

    st.caption(f"Showing {len(display_df):,} of {len(df):,} filtered rows")
    st.dataframe(display_df, hide_index=True, width="stretch")

    csv_bytes = display_df.to_csv(index=False).encode("utf-8")
    st.download_button(
        label="Download Filtered Data as CSV",
        data=csv_bytes,
        file_name="superstore_filtered.csv",
        mime="text/csv",
    )


def main() -> None:
    """Main Streamlit dashboard entrypoint."""
    st.title("📊 E-Commerce Sales & Profit Analytics")
    st.caption("Interactive Superstore analytics dashboard powered by Python & Streamlit.")

    if not DATA_PATH.exists():
        st.error(f"Dataset not found at `{DATA_PATH}`.")
        st.stop()

    df = load_data(DATA_PATH)
    filtered_df = render_sidebar(df)

    if filtered_df.empty:
        st.warning("No records match the selected filters. Please broaden your filter criteria.")
        st.stop()

    render_kpis(filtered_df)
    st.divider()

    tab_overview, tab_products, tab_geo, tab_data = st.tabs(
        ["Overview & Trends", "Products & Discounts", "Geography & Customers", "Data Explorer"]
    )
    with tab_overview:
        render_overview_tab(filtered_df)
    with tab_products:
        render_products_tab(filtered_df)
    with tab_geo:
        render_geography_customers_tab(filtered_df)
    with tab_data:
        render_data_tab(filtered_df)


if __name__ == "__main__":
    main()

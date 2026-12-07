import pandas as pd
from sqlalchemy import create_engine

# Connect to MySQL
engine = create_engine(
    "mysql+pymysql://root:180301@localhost/sales_performance"
)

# Load sales data
df = pd.read_sql("SELECT * FROM sales_analysis", engine)

# Display data
print(df.head())

# Display total rows and columns
print("Dataset Shape:", df.shape)
print("\nMissing Values:")
print(df.isnull().sum())
print("\nDuplicate Rows:")
print(df.duplicated().sum())
print("\nData Types:")
print(df.dtypes)
# Convert date columns into datetime format

df["Order_Date"] = pd.to_datetime(df["Order_Date"])

df["Ship_Date"] = pd.to_datetime(df["Ship_Date"])

print("\nUpdated Data Types:")
print(df[["Order_Date", "Ship_Date"]].dtypes)
print("\nTotal Sales:", df["Sales"].sum())
print("Total Profit:", df["Profit"].sum())
print("Total Quantity:", df["Quantity"].sum())
category_sales = df.groupby("Category")["Sales"].sum()

print("\nCategory-wise Sales:")
print(category_sales.sort_values(ascending=False))
subcategory_sales = df.groupby("Sub-Category")["Sales"].sum()

print("\nSub-Category-wise Sales:")
print(subcategory_sales.sort_values(ascending=False))
region_sales = df.groupby("Region")["Sales"].sum()

print("\nRegion-wise Sales:")
print(region_sales.sort_values(ascending=False))
segment_sales = df.groupby("Segment")["Sales"].sum()

print("\nSegment-wise Sales:")
print(segment_sales.sort_values(ascending=False))
category_profit = df.groupby("Category")["Profit"].sum()

print("\nCategory-wise Profit:")
print(category_profit.sort_values(ascending=False))
region_profit = df.groupby("Region")["Profit"].sum()

print("\nRegion-wise Profit:")
print(region_profit.sort_values(ascending=False))
df["Month"] = df["Order_Date"].dt.to_period("M")

monthly_sales = df.groupby("Month")["Sales"].sum()

print("\nMonthly Sales:")
print(monthly_sales)
monthly_profit = df.groupby("Month")["Profit"].sum()

print("\nMonthly Profit:")
print(monthly_profit)
discount_analysis = df.groupby("Discount").agg({
    "Sales": "sum",
    "Profit": "sum"
})

print("\nDiscount Analysis:")
print(discount_analysis)
shipping_analysis = df.groupby("Ship Mode").agg({
    "Sales": "sum",
    "Profit": "sum",
    "Order ID": "nunique"
})

print("\nShipping Performance:")
print(shipping_analysis)
top_products = df.groupby("Product Name")["Sales"].sum()

print("\nTop 10 Products by Sales:")
print(top_products.sort_values(ascending=False).head(10))
df.to_csv(
    r"C:\Users\Padmapriya\Desktop\Sales_Performance_Analytics\04_PowerBI\sales_cleaned.csv",
    index=False
)

print("\nCleaned dataset exported successfully!")
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns


df = pd.read_csv(r"C:\Users\User\Downloads\superstore_sales.csv")


print(df.head())
print(df.shape)
df.info()

print(df.columns.tolist())

print(df.isnull().sum())

print("Duplicate Rows:", df.duplicated().sum())

print(df.describe())

print(df["Order Date"].dtype)

df["Order Date"] = pd.to_datetime(df["Order Date"])

print(df["Order Date"].dtype)

print("Missing dates:", df["Order Date"].isnull().sum())

print("Date Range:")
print("First Date:", df["Order Date"].min())
print("Last Date:", df["Order Date"].max())

df = df.drop_duplicates()

print("Rows after removing duplicates:", df.shape[0])

print("Duplicates remaining:", df.duplicated().sum())

total_sales = df["Sales"].sum()
total_profit = df["Profit"].sum()
total_quantity = df["Quantity"].sum()
average_sales = df["Sales"].mean()

print("Total Sales:", total_sales)
print("Total Profit:", total_profit)
print("Total Quantity:", total_quantity)
print("Average Sales:", average_sales)

category_analysis = df.groupby("Category").agg({
    "Sales": "sum",
    "Profit": "sum",
    "Quantity": "sum"
})

print(category_analysis)

region_analysis = df.groupby("Region").agg({
    "Sales": "sum",
    "Profit": "sum",
    "Quantity": "sum"
})

print(region_analysis)

segment_analysis = df.groupby("Segment").agg({
    "Sales": "sum",
    "Profit": "sum",
    "Quantity": "sum"
})

print(segment_analysis)

df["Year"] = df["Order Date"].dt.year

yearly_analysis = df.groupby("Year").agg({
    "Sales": "sum",
    "Profit": "sum",
    "Quantity": "sum"
})

print(yearly_analysis)

df["Month"] = df["Order Date"].dt.month

monthly_analysis = df.groupby("Month").agg({
    "Sales": "sum",
    "Profit": "sum"
})

print(monthly_analysis)

plt.figure(figsize=(8, 5))

sns.barplot(
    data=category_analysis.reset_index(),
    x="Category",
    y="Sales"
)

plt.title("Total Sales by Category")
plt.xlabel("Category")
plt.ylabel("Total Sales")

plt.show()

plt.figure(figsize=(8, 5))

sns.barplot(
    data=category_analysis.reset_index(),
    x="Category",
    y="Profit"
)

plt.title("Total Profit by Category")
plt.xlabel("Category")
plt.ylabel("Total Profit")

plt.show()

plt.figure(figsize=(8, 5))

sns.barplot(
    data=yearly_analysis.reset_index(),
    x="Year",
    y="Sales"
)

plt.title("Total Sales by Year")
plt.xlabel("Year")
plt.ylabel("Total Sales")

plt.show()

plt.figure(figsize=(8, 5))

sns.barplot(
    data=region_analysis.reset_index(),
    x="Region",
    y="Profit"
)

plt.title("Total Profit by Region")
plt.xlabel("Region")
plt.ylabel("Total Profit")

plt.show()

plt.figure(figsize=(8, 5))

sns.barplot(
    data=segment_analysis.reset_index(),
    x="Segment",
    y="Sales"
)

plt.title("Total Sales by Customer Segment")
plt.xlabel("Customer Segment")
plt.ylabel("Total Sales")

plt.show()

plt.figure(figsize=(10, 5))

sns.lineplot(
    data=monthly_analysis.reset_index(),
    x="Month",
    y="Sales",
    marker="o"
)

plt.title("Monthly Sales Trend")
plt.xlabel("Month")
plt.ylabel("Total Sales")

plt.xticks(range(1, 13))

plt.show()

plt.figure(figsize=(10, 5))

sns.lineplot(
    data=monthly_analysis.reset_index(),
    x="Month",
    y="Profit",
    marker="o"
)

plt.title("Monthly Profit Trend")
plt.xlabel("Month")
plt.ylabel("Total Profit")

plt.xticks(range(1, 13))

plt.show()

plt.figure(figsize=(8, 5))

sns.histplot(
    data=df,
    x="Sales",
    bins=30,
    kde=True
)

plt.title("Sales Distribution")
plt.xlabel("Sales")
plt.ylabel("Frequency")

plt.show()

plt.figure(figsize=(8, 5))

sns.histplot(
    data=df,
    x="Profit",
    bins=30,
    kde=True
)

plt.title("Profit Distribution")
plt.xlabel("Profit")
plt.ylabel("Frequency")

plt.show()

plt.figure(figsize=(8, 5))

correlation = df[["Sales", "Profit", "Quantity"]].corr()

sns.heatmap(
    correlation,
    annot=True,
    cmap="coolwarm",
    fmt=".2f"
)

plt.title("Correlation Between Sales, Profit and Quantity")

plt.show()

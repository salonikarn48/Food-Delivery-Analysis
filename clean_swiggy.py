"""Clean the Swiggy restaurant dataset and print a data-quality report.

Usage:  python clean_swiggy.py swiggy.csv swiggy_clean.csv
"""
import sys
import pandas as pd

src = sys.argv[1] if len(sys.argv) > 1 else "swiggy.csv"
dst = sys.argv[2] if len(sys.argv) > 2 else "swiggy_clean.csv"

df = pd.read_csv(src)
report = {"rows_raw": len(df)}

# 1. Standardise column names
df.columns = [c.strip().lower().replace(" ", "_") for c in df.columns]
df = df.rename(columns={"avg_ratings": "avg_rating", "delivery_time": "delivery_time_min"})

# 2. Trim whitespace in text columns
text_cols = ["area", "city", "restaurant", "food_type", "address"]
changed = 0
for c in text_cols:
    stripped = df[c].str.strip()
    changed += (stripped != df[c]).sum()
    df[c] = stripped
report["text_values_trimmed"] = int(changed)

# 3. Missing values (checked, none expected)
report["missing_values"] = int(df.isna().sum().sum())

# 4. Duplicates: identical rows ignoring the ID, then same outlet (name+area+address)
dup_full = df.duplicated(subset=[c for c in df.columns if c != "id"], keep="first")
report["duplicate_rows_removed"] = int(dup_full.sum())
df = df[~dup_full]
dup_outlet = df.duplicated(subset=["restaurant", "area", "address"], keep="first")
report["duplicate_outlets_removed"] = int(dup_outlet.sum())
df = df[~dup_outlet]

# 5. Invalid price (0) -> missing, not deleted (rating/delivery data is still valid)
report["price_zero_set_to_null"] = int((df["price"] == 0).sum())
df.loc[df["price"] == 0, "price"] = pd.NA

# 6. Delivery-time outliers: IQR rule, flagged but kept
q1, q3 = df["delivery_time_min"].quantile([0.25, 0.75])
upper = q3 + 1.5 * (q3 - q1)
df["delivery_outlier"] = df["delivery_time_min"] > upper
report["delivery_outlier_threshold_min"] = float(upper)
report["delivery_outliers_flagged"] = int(df["delivery_outlier"].sum())

# 7. Helper columns
df["price_band"] = pd.cut(df["price"], [0, 200, 400, 800, float("inf")],
                          labels=["Budget (<=200)", "Mid (201-400)", "Premium (401-800)", "Luxury (800+)"])
df["is_late"] = df["delivery_time_min"] > 60  # KPI definition: late = over 60 min

report["rows_clean"] = len(df)
df.to_csv(dst, index=False)

print("DATA QUALITY REPORT")
for k, v in report.items():
    print(f"  {k}: {v}")

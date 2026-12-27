# Data Quality Report: Swiggy Dataset

Script: `clean_swiggy.py`. Input: `raw/swiggy.csv`. Output: `clean/swiggy_clean.csv`.

## 1. Summary
| Item | Count |
|---|---|
| Raw rows | 8,680 |
| Rows removed (duplicates) | 3 |
| **Clean rows** | **8,677** |

## 2. Checks and Actions

| # | Check | Finding | Action |
|---|---|---|---|
| 1 | Column names | Mixed case and spaces | Converted to snake_case (`avg_rating`, `delivery_time_min`) |
| 2 | Extra spaces in text | 7 values had leading/trailing spaces | Trimmed |
| 3 | Missing values | 0 | None needed |
| 4 | Fully duplicated rows (ignoring ID) | 1 | Removed |
| 5 | Duplicate outlets (same restaurant, area and address) | 2 | Removed, first occurrence kept |
| 6 | Invalid price (price = 0) | 5 rows | Set to null, rows kept because rating and delivery data are valid |
| 7 | Delivery-time outliers | 22 outlets above 94 min (Q3 + 1.5 x IQR) | Flagged in `delivery_outlier`, kept in the data |
| 8 | Rating range | All between 2.0 and 5.0 | None needed |

## 3. Derived Columns
| Column | Rule |
|---|---|
| `price_band` | Budget (up to 200), Mid (201 to 400), Premium (401 to 800), Luxury (above 800) |
| `is_late` | True if delivery time is over 60 minutes |
| `delivery_outlier` | True if delivery time is over 94 minutes |

## 4. Decisions and Reasons
- **Outliers were flagged, not deleted.** The longest delivery time is 109 minutes, which is plausible, so removing those outlets would bias the averages for slow cities.
- **Zero prices were nulled, not dropped,** to keep valid delivery and rating data.
- **Missing ratings and duplicate orders were not an issue** in this dataset. The data has no order-level records, only outlet listings.

## 5. Limitations
- Delivery time is an estimate per outlet.
- Total ratings are bucketed, so ranking ties are common (many outlets share a 4.7 rating).

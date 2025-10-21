# 📂 Portfolio Project: Nashville Housing Data Cleaning using SQL

## 🏠 Overview
This **portfolio project** demonstrates how raw real-estate data can be cleaned, standardized, and prepared for analysis using **SQL Server**.  

The dataset — *Nashville Housing Data* — contained multiple data quality issues such as:
- Inconsistent date formats  
- Missing property and owner addresses  
- Duplicate rows  
- Non-standard categorical values (e.g., Y/N instead of Yes/No)  

The goal was to apply **T-SQL data cleaning techniques** to make the dataset **analysis-ready** and maintainable for reporting or visualization (e.g., in Power BI or Tableau).

---

## 🧰 Tools & Technologies
- Microsoft SQL Server  
- T-SQL (Transact-SQL)  
- SQL Server Management Studio (SSMS)  

---

## 🧩 Cleaning Workflow

### 1️⃣ Standardized Date Format
Converted `SaleDate` from datetime to a clean date format:
```sql
ALTER TABLE NashvilleHousing ADD SaleDateUpdated DATE;
UPDATE NashvilleHousing SET SaleDateUpdated = CONVERT(Date, SaleDate);
```

---

### 2️⃣ Populated Missing Property Addresses
Backfilled missing `PropertyAddress` values using a self-join on `ParcelID`.
```sql
UPDATE a
SET a.PropertyAddress = ISNULL(a.PropertyAddress, b.PropertyAddress)
FROM NashvilleHousing a
JOIN NashvilleHousing b
  ON a.ParcelID = b.ParcelID
 AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress IS NULL;
```

---

### 3️⃣ Split Address Fields
Separated address components for both property and owner:
```sql
-- Property
UPDATE NashvilleHousing
SET PropertyAdd  = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) - 1),
    PropertyCity = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress));

-- Owner
UPDATE NashvilleHousing
SET OwnerAdd  = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3),
    OwnerCity = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2),
    OwnerState = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1);
```

---

### 4️⃣ Standardized Boolean Fields
Converted inconsistent flags (Y/N) to Yes/No.
```sql
UPDATE NashvilleHousing
SET SoldAsVacant = CASE
    WHEN SoldAsVacant = 'Y' THEN 'Yes'
    WHEN SoldAsVacant = 'N' THEN 'No'
    ELSE SoldAsVacant
END;
```

---

### 5️⃣ Removed Duplicates
Applied a CTE with `ROW_NUMBER()` to detect and delete duplicates.
```sql
WITH RowNumCTE AS (
  SELECT *,
         ROW_NUMBER() OVER (
             PARTITION BY ParcelID, PropertyAddress, SalePrice, SaleDate, LegalReference
             ORDER BY UniqueID
         ) AS row_num
  FROM NashvilleHousing
)
DELETE FROM RowNumCTE WHERE row_num > 1;
```

---

### 6️⃣ Dropped Unused Columns
Simplified the table by removing irrelevant or redundant fields.
```sql
ALTER TABLE NashvilleHousing
DROP COLUMN PropertyAddress, SaleDate, OwnerAddress, TaxDistrict;
```

---

## 🧮 Final Table Schema
| Column Name | Description | Data Type |
|--------------|-------------|-----------|
| UniqueID | Unique row identifier | INT |
| ParcelID | Property identifier | NVARCHAR(50) |
| SaleDateUpdated | Cleaned sale date | DATE |
| PropertyAdd | Street address | NVARCHAR(255) |
| PropertyCity | City name | NVARCHAR(100) |
| OwnerAdd | Owner street | NVARCHAR(255) |
| OwnerCity | Owner city | NVARCHAR(100) |
| OwnerState | Owner state code | CHAR(2) |
| SoldAsVacant | Standardized Yes/No flag | NVARCHAR(10) |
| SalePrice | Sale price | MONEY |

---

## 🧠 Learnings & Takeaways
- Mastered **data normalization** using SQL string functions.  
- Learned to handle **missing data** via self-joins and conditional updates.  
- Practiced **data deduplication** using window functions.  
- Understood the importance of **schema safety** and **idempotent scripts**.  

---

## 📂 Repository Structure
```
📁 SQL-DataCleaning-NashvilleHousing
│
├── NashvilleHousing.sql             # Main cleaning script
├── Nashville Housing Data.xlsx      # Raw dataset
└── README.md                        # Documentation (this file)

```

---

## 💡 Future Enhancements
- Automate transformations via a **stored procedure**.  
- Add **validation scripts** to flag new anomalies.  
- Integrate cleaned data into **Power BI / Tableau dashboard**.  

---

## 🧾 License
This project is open for educational and portfolio purposes.  
Feel free to fork, study, or reference with attribution.

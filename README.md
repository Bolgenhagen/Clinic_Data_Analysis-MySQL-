# 📊 Clinic Data Analysis – MySQL  
A full SQL-based Exploratory Data Analysis (EDA) and Data Cleaning project using a realistic simulated clinic/hospital database.  
This repository demonstrates **data quality assessment**, **data cleaning automation**, **views for analytics**, and **SQL-based insights** into patient care, departments, diagnoses, and financial operations.

---

## 🔧 Skills and Tools
- **Window Functions** (ROW_NUMBER, RANK)
- **CTEs (WITH clauses)**
- **Stored Procedures**
- **Views for analytics**
- **Joins and subqueries**
- **Data quality validation logic**

---

## 📁 Project Overview
The goal of this project was to conduct a full **Exploratory Data Analysis (EDA)** and build a **data-cleaning pipeline** for a clinic/hospital dataset.  
The main focus was on:

- ✔ Detecting and removing duplicates  
- ✔ Validating and correcting inconsistent data  
- ✔ Creating cleaned tables via automated stored procedures  
- ✔ Building analytical views to answer real-world business and clinical questions  
- ✔ Understanding patient behavior, diagnoses patterns, doctor activity, and billing performance  

---

# 🧹 Data Cleaning Workflow
All cleaning operations were implemented using **Stored Procedures**, allowing automated and reproducible pipelines.

### 1. Patients Cleaning (`clean_patients`)
- Removal of duplicate patients using `ROW_NUMBER()`.
- Phone validation (invalid phone numbers set to NULL).
- Empty emails cleaned.
- Age calculation and creation of **age groups**:
  - Old  
  - Middle Age  
  - Adult  
  - Young Adult  
  - Adolescent  
  - Child  

### 2. Doctors Cleaning (`clean_doctors`)
- Fixing department inconsistencies using joins.
- Correcting specialty typos (e.g., *Nerulogy → Neurology*).
- Filling missing department IDs.
  
### 3. Diagnoses Cleaning (`clean_diagnosis`)
- Removing duplicate diagnosis codes.

### 4. Departments Cleaning (`clean_department`)
- Removal of invalid department rows.

### 5. Visits Cleaning (`clean_visits`)
- Replacing NULL diagnosis IDs with a defined “Unknown diagnosis”.

---

# 🔍 Exploratory Data Analysis (EDA)
A series of SQL views were created to answer key questions about the clinic’s operations.

---

# ❓ Key Business Questions Answered

## 🧑‍⚕️ Doctor & Department Analytics
- ✔ **How many doctors are there per department?**  
  → `doctors_per_department`

- ✔ **How many visits does each department handle?**  
  → `Visits_per_department`

- ✔ **Which doctors have the longest patient stays?**  
  → `AVG_stay_per_doctors`

- ✔ **Which departments have the highest average patient stay?**  
  → `department_highest_stay`

---

## 🧍‍♂️ Patient Data Quality & Behavior
- ✔ **Which patients are missing important contact information?**  
  → `Missing_info_patients`

- ✔ **How many patients lack information per department?**  
  → `Patients_NA_info_department`

- ✔ **What percentage of patients have missing phone/email?**  
  → `Percentage_missing_contacts`

---

## 💰 Financial Metrics
- ✔ **What is the monthly billed amount vs. total collected?**  
  → `variation_stays_month`

- ✔ **What percentage of bills are unpaid?**  
  → `Percentage_unpaid_bills`

- ✔ **Which diagnosis categories generate the highest unpaid debt?**  
  → `Highest_dignosis_debt`

- ✔ **Monthly revenue breakdown**  
  → `Monthlly_revenue`

---

## 🏥 Diagnosis, Age & Gender Patterns
- ✔ **Which diagnoses lead to the longest hospital stays?**  
  → `Longest_dignosis_stay`

- ✔ **Are certain diagnoses more common among specific genders?**  
  → `diagnosis_per_Gender`

- ✔ **Are diagnoses associated with particular age groups?**  
  → `diagnosis_per_Age_Group`

---

# 🧠 Skills Demonstrated

### 🟦 SQL Data Cleaning
- Deduplication with window functions  
- Phone/email validation rules  
- Standardizing categorical fields  
- Building automated pipelines with **stored procedures**

### 🟦 Advanced SQL Analytics
- CTEs for multi-step logic  
- Window ranking functions  
- Aggregate statistics and grouped insights  
- Creating views as analytical dashboards  

### 🟦 Relational Data Understanding
- Joining multiple clinical tables  
- Department/doctor/patient relationships  
- Diagnoses linkage through visits  

### 🟦 Healthcare Data Analysis Concepts
- Patient demographics  
- Visit patterns and length of stay  
- Department operational load  
- Diagnosis prevalence  
- Billing and unpaid revenue tracking  

---

# 📌 How to Use
1. Run the SQL script to execute the cleaning procedures.  
2. Call procedures in this order:

```sql
CALL clean_diagnosis();
CALL clean_department();
CALL clean_doctors();
CALL clean_patients();
CALL clean_visits();
```

3. Query the created **views** to explore the insights.

---

# 📣 Future Improvements
- Adding dashboards (Power BI / Tableau)
- Predictive analytics on length of stay  
- Identifying high-risk patients  
- Doctor workload optimization models  

---

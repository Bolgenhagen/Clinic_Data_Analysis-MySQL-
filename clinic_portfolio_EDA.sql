
----------------------------------------------------------------------
-- Checking the columns from all tables
----------------------------------------------------------------------
select* from departments limit 10;
select* from bills limit 10;
select* from diagnoses limit 10;
select* from doctors limit 10;
select* from numbers limit 10;
select* from patients limit 10;
select* from visits limit 10;



----------------------------------------------------------------------
--GENERAL CHECK PATIENTS TABLE
----------------------------------------------------------------------
SELECT phone,
        CASE 
            WHEN LENGTH(phone) > 11 THEN "Wrong phone number" 
            ELSE phone  
        END as phone_check
    FROM patients_clean;

with dups as (SELECT *, 
        ROW_NUMBER() over(partition by first_name,last_name,birthdate,gender) as row_num
    FROM patients) SELECT * from dups WHERE row_num > 1 ;
----------------------------------------------------------------------
--GENERAL CHECK DOCTORS TABLE
----------------------------------------------------------------------
--Duplicates Check
with dups as (SELECT *, 
     ROW_NUMBER() over(partition by doctor_id,first_name,last_name) as row_num
 FROM doctors) SELECT * from dups WHERE row_num = 2;

SELECT * from doctors_clean where specialty ="General Practice";

select DISTINCT specialty from doctors_clean;

----------------------------------------------------------------------
--DUPLICATES CHECK VISITS TABLE
----------------------------------------------------------------------

with dups as (SELECT *, 
     ROW_NUMBER() over(partition by visit_id,patient_id,doctor_id,visit_date,length_of_stay_days,diagnosis_id,notes) as row_num
 FROM visits) SELECT * from dups WHERE row_num = 2;


----------------------------------------------------------------------
--GENERAL CHECK BILLS TABLE
----------------------------------------------------------------------


select * from bills;
with dups as (SELECT *, 
        ROW_NUMBER() over(partition by amount,issued_date,paid,payment_method,paid_date) as row_num
    FROM bills) SELECT * from dups WHERE row_num = 2;
SELECT distinct issued_date,paid_date from bills 
where issued_date and paid_date not like "%-%";

SELECT distinct paid from bills 
where paid != 1 AND paid != 0;

SELECT distinct paid from bills 
    where paid != 1 AND paid != 0;

SELECT distinct payment_method from bills;





--DATA CLEANING AND VALIDATION

----------------------------------------------------------------------
--CLEANING PATIENTS TABLE
----------------------------------------------------------------------
DELIMITER //
create PROCEDURE clean_patients()
BEGIN
    
    CREATE TABLE patients_clean LIKE patients;
    alter table patients_clean
    add column row_num int;
    insert into patients_clean
    select *,
        ROW_NUMBER() over(partition by first_name,last_name,birthdate,gender) as row_num
    from patients;

    delete from patients_clean
    where row_num > 1;

    UPDATE patients_clean 
        set phone = NULL
        where LENGTH(phone) > 11;

    UPDATE patients_clean 
        set email = NULL
        where email="";

    alter TABLE patients_clean drop COLUMN row_num;

    alter table patients_clean ADD COLUMN Age int;

    UPDATE patients_clean
    SET `Age`= 2025 - year(birthdate);

    alter table patients_clean ADD COLUMN Age_Group VARCHAR(12);
    UPDATE patients_clean
    SET `Age_Group`= CASE 
        WHEN Age >= 60 THEN "Old"
        WHEN Age <=60 and Age > 40 THEN "Middle Age" 
        WHEN Age <= 40 and Age > 25 THEN "Adult"
        WHEN Age <= 25 and Age >18  THEN "Young Adult"
        WHEN Age <= 18 and Age > 14 THEN "Adolescent"
        ELSE "Child"   
    END;
END //

----------------------------------------------------------------------
--CLEANING DIAGNOSES TABLE
----------------------------------------------------------------------
CREATE PROCEDURE clean_diagnosis()
BEGIN
    CREATE TABLE diagnoses_clean LIKE diagnoses;
    alter table diagnoses_clean
    add column row_num int;
    insert into diagnoses_clean
    select *,
        ROW_NUMBER() over(partition by code) as row_num
    from diagnoses ;
    delete from diagnoses_clean
    where row_num > 1;
END //

----------------------------------------------------------------------
--CLEANING DEPARTMENT TABLE
----------------------------------------------------------------------
CREATE PROCEDURE clean_department()
BEGIN
    CREATE TABLE departments_clean LIKE departments;
    insert into departments_clean
    select * 
    from departments;
    delete from departments_clean
    where department_id = 3;
END //

----------------------------------------------------------------------
--CLEANING VISITS TABLE
----------------------------------------------------------------------

CREATE PROCEDURE clean_visits()
BEGIN

    CREATE TABLE visits_clean LIKE visits;
    insert into visits_clean
    select * 
    from visits;

    update visits_clean 
    set diagnosis_id = 10
    where diagnosis_id is NULL;
END //
----------------------------------------------------------------------
--CLEANING DOCTORS TABLE
----------------------------------------------------------------------
CREATE PROCEDURE clean_doctors()
BEGIN
    CREATE TABLE doctors_clean LIKE doctors;
    insert into doctors_clean
    select * 
    from doctors;
    update doctors_clean doc
    join departments_clean dep
        on doc.specialty = dep.name
    set doc.department_id = dep.department_id
    where doc.department_id is null 
    and dep.department_id is not null;
    update doctors_clean 
    set department_id = 7
    where department_id is null 
    and specialty = "General Practice";

    update doctors_clean 
    set specialty = "Neurology"
    where specialty = "Nerulogy";
    update doctors_clean 
    set specialty = "Emergency Medicine"
    where specialty = "Emergency";
END //
DELIMITER ;

----------------------------------------------------------------------
--- PROCEDURES CALLS
----------------------------------------------------------------------
call clean_diagnosis();
call clean_department();
call clean_doctors();
CALL clean_patients();
CALL clean_visits();


----------------------------------------------------------------------
--- EXPLORATORY DATA ANALYSIS (EDA)
----------------------------------------------------------------------

----------------------------------------------------------------------
--- Doctor and Department Statistics
----------------------------------------------------------------------  

--How many doctors per department?
CREATE VIEW doctors_per_department AS
SELECT count(doc.doctor_id) as 'Number of Doctors', dep.name as Department from doctors doc join 
departments dep on doc.specialty = dep.name
GROUP BY dep.name;

--How many visits per department
CREATE VIEW Visits_per_department AS
with dep_doc as (SELECT doc.doctor_id,doc.department_id as Department, dep.name from doctors_clean doc 
join departments dep on doc.department_id = dep.department_id)
SELECT Count(vis.visit_id) as 'Number of Visits',dep_doc.name as Department FROM dep_doc join visits_clean vis 
on dep_doc.doctor_id =vis.doctor_id
GROUP BY dep_doc.Department;

--What is the average patient stay duration per doctor?
CREATE VIEW AVG_stay_per_doctors AS
SELECT 
avg(length_of_stay_days) as 'AVG Patient Stay', 
vis.doctor_id, 
do.first_name,do.last_name
from visits_clean vis join doctors_clean do
on do.doctor_id=vis.doctor_id 
GROUP BY vis.doctor_id
ORDER BY avg(length_of_stay_days) DESC;


--Which departments handle the longest average stays?
CREATE VIEW department_highest_stay AS
with dep_doc as (select doc.doctor_id, dep.department_id, dep.name from doctors_clean doc
join departments_clean dep on dep.department_id = doc.department_id)
SELECT avg(vis.length_of_stay_days) as 'AVG Patient Stay', 
dedo.name as Department
from dep_doc dedo join visits_clean vis
on dedo.doctor_id=vis.doctor_id 
GROUP BY dedo.name;


----------------------------------------------------------------------
--- Patient Data Quality
---------------------------------------------------------------------- 

-- Who are the patients with missing information?
CREATE VIEW Missing_info_patients AS
SELECT first_name, last_name, phone,email from patients_clean 
where phone is NULL or email is NULL;

--How many patients with missing information per department?
CREATE VIEW Patients_NA_info_department AS
with cte_final as (with cte_pre as (with dep_doc as (SELECT doc.doctor_id,doc.department_id as Department, dep.name from doctors_clean doc 
join departments dep on doc.department_id = dep.department_id)
SELECT vis.visit_id,dep_doc.name,vis.patient_id FROM dep_doc join visits_clean vis 
on dep_doc.doctor_id =vis.doctor_id) SELECT cte_pre.patient_id, cte_pre.name, pat.phone, pat.email from cte_pre
join patients_clean pat on pat.patient_id = cte_pre.patient_id where phone is NULL or email is NULL) 
SELECT COUNT(cte_final.patient_id) as 'Number od Patients', cte_final.name as Department from cte_final GROUP BY cte_final.name;

-- What percentage of patients are missing contact info (email or phone)?
CREATE VIEW Percentage_missing_contacts AS
SELECT 
((SELECT COUNT(patient_id) from patients_clean where phone is NULL or email is NULL)
/ count(patient_id))*100 AS '% of Patients (NA)'from patients_clean ;




--Which departments handle the longest average stays?
CREATE VIEW longest_average_stays AS
with dep_doc as (select doc.doctor_id, dep.department_id, dep.name from doctors_clean doc
join departments_clean dep on dep.department_id = doc.department_id)
SELECT avg(vis.length_of_stay_days) as 'AVG Patient Stay', 
dedo.name as Department
from dep_doc dedo join visits_clean vis
on dedo.doctor_id=vis.doctor_id 
GROUP BY dedo.name;

--How does the average stay duration vary by month or season?
SELECT month(visit_date) as 'Month', AVG(length_of_stay_days) as 'AVG Patient Stay' 
from visits_clean
GROUP BY month(visit_date) ORDER BY AVG(length_of_stay_days) DESC;


----------------------------------------------------------------------
--- Financial Metrics
---------------------------------------------------------------------- 

-- What’s the monthly total billed amount vs. total collected?
CREATE VIEW variation_stays_month AS
SELECT MONTHNAME(issued_date) as 'Month', sum(amount) as  'Total € per Month', (SELECT sum(amount) from bills) as 'Total €'
from bills GROUP BY MONTHNAME(issued_date)  ORDER BY sum(amount) DESC;

--What percentage of bills are unpaid?
CREATE VIEW Percentage_unpaid_bills AS
SELECT (SELECT count(paid) from bills where paid = 0)/COUNT(paid) as '% Unpaid Bills' from bills;

--Monthlly revenue bills
CREATE VIEW Monthlly_revenue AS
SELECT MONTHNAME(issued_date) as 'Month', sum(amount) as  'Total € per Month'
from bills GROUP BY MONTHNAME(issued_date) ORDER BY sum(amount) DESC;
--Which diagnosis has the highest unpaid bill total?
CREATE VIEW Highest_dignosis_debt AS
with t2 as (with t1 as (select amount,visit_id,paid from bills) 
SELECT t1.amount,t1.paid,t1.visit_id, vis.diagnosis_id  from t1 join visits_clean vis ON
vis.visit_id=t1.visit_id) SELECT sum(t2.amount),t2.paid,dia.description from t2 
join diagnoses_clean dia on t2.diagnosis_id = dia.diagnosis_id where t2.paid = 0
GROUP BY dia.description ORDER BY sum(t2.amount) DESC;


----------------------------------------------------------------------
--- Diagnosis / Age / Gender Analysis
---------------------------------------------------------------------- 

--Which diagnoses lead to the longest hospital stays?

CREATE VIEW Longest_dignosis_stay AS
SELECT sum(vis.length_of_stay_days),dia.description
 from visits_clean vis join diagnoses_clean dia on dia.diagnosis_id=vis.diagnosis_id 
 GROUP BY dia.description ORDER BY sum(vis.length_of_stay_days) DESC;

--Are certain diagnoses more common in a specific gender or age group?
--GENDER
CREATE VIEW diagnosis_per_Gender AS
with vis_dia as 
(select vis.patient_id,
vis.diagnosis_id, 
gender 
from visits_clean vis 
join patients_clean pat on pat.patient_id=vis.patient_id) 
select 
count(patient_id), 
dia.description,
vis_dia.gender,
RANK() over(PARTITION BY dia.description ORDER BY count(patient_id) DESC) as category
from vis_dia 
join diagnoses_clean dia
on vis_dia.diagnosis_id=dia.diagnosis_id 
GROUP BY dia.description, vis_dia.gender 
ORDER BY dia.description,category;
--AGE GROUP
CREATE VIEW diagnosis_per_Age_Group AS
with vis_dia as 
(select vis.patient_id,
vis.diagnosis_id, 
`Age_Group` 
from visits_clean vis 
join patients_clean pat on pat.patient_id=vis.patient_id) 
select 
count(patient_id), 
dia.description,
vis_dia.`Age_Group`,
RANK() over(PARTITION BY dia.description ORDER BY count(patient_id) DESC) as category
from vis_dia 
join diagnoses_clean dia
on vis_dia.diagnosis_id=dia.diagnosis_id 
GROUP BY dia.description, vis_dia.`Age_Group` 
ORDER BY dia.description,category;















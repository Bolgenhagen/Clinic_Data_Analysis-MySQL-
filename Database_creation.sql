-- clinic_portfolio.sql
-- Realistic simulated clinic/hospital database for SQL portfolio exercises
-- Designed for MySQL 8+ (uses CTEs and window functions).
-- To load: from terminal using MySQL client: mysql -u root -p < path/to/clinic_portfolio.sql
-- Or after connecting: SOURCE /full/path/clinic_portfolio.sql;

-- 0) Safety: drop and recreate database
DROP DATABASE IF EXISTS clinic_portfolio;
CREATE DATABASE clinic_portfolio;
USE clinic_portfolio;

-- 1) Tables (no FOREIGN KEY constraints; FK-like columns exist)
CREATE TABLE departments (
  department_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  description TEXT
) ENGINE=InnoDB;

CREATE TABLE doctors (
  doctor_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  specialty VARCHAR(100),
  department_id INT,
  email VARCHAR(150),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE patients (
  patient_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  birthdate DATE,
  gender ENUM('M','F','Other') DEFAULT 'M',
  phone VARCHAR(30),
  email VARCHAR(150),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE diagnoses (
  diagnosis_id INT AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(20),
  description VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE visits (
  visit_id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT NOT NULL,
  doctor_id INT NOT NULL,
  visit_date DATE NOT NULL,
  length_of_stay_days INT,
  diagnosis_id INT,
  notes TEXT
) ENGINE=InnoDB;

CREATE TABLE bills (
  bill_id INT AUTO_INCREMENT PRIMARY KEY,
  visit_id INT NOT NULL,
  amount DECIMAL(9,2) NOT NULL DEFAULT 0.00,
  issued_date DATE NOT NULL,
  paid BOOLEAN DEFAULT FALSE,
  payment_method VARCHAR(50),
  paid_date DATE
) ENGINE=InnoDB;

-- 2) Seed some manual rows (introduce typos, blanks, duplicates)
INSERT INTO departments (name, description) VALUES
('Cardiology','Heart and vascular care'),
('Neurology','Brain and nervous system'),
('Nerulogy','Typo version of Neurology'),
('Pediatrics','Child health'),
('Oncology','Cancer care'),
('','Unknown / Blank department'),
('Orthopedics','Bone and muscle'),
('Emergency','Emergency care');

INSERT INTO doctors (first_name,last_name,specialty,department_id,email) VALUES
('Alice','Martins','Cardiology',1,'alice.martins@clinic.example'),
('Bob','Smith','Neurology',2,'bob.smith@clinic.example'),
('Carlos','De Souza','Nerulogy',3,'carlos.ds@example.com'),
('Diana','Prince','Pediatrics',4,'diana.p@clinic.example'),
('Evan','Wong','Oncology',5,'evan.w@clinic.example'),
('Fay','Lopez',NULL,NULL,NULL),
('Gina','O''Neil','Orthopedics',7,'gina.oneil@clinic.example'),
('Henry','Khan','Emergency Medicine',8,'henry.khan@clinic.example');

-- Create a helper numbers table (works on MySQL 5.7+ as well)
DROP TABLE IF EXISTS numbers;
CREATE TABLE numbers (n INT PRIMARY KEY);

INSERT INTO numbers (n)
SELECT units.n + tens.n*10 + hundreds.n*100 + thousands.n*1000
FROM
  (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) units,
  (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) tens,
  (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) hundreds,
  (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2) thousands
LIMIT 5000; -- generates 0..4999

-- Insert synthetic doctors (200 additional)
INSERT INTO doctors (first_name,last_name,specialty,department_id,email)
SELECT
  CONCAT('DocFN', n),
  CONCAT('DocLN', n),
  ELT((n MOD 8) + 1,'Cardiology','Neurology','Pediatrics','Oncology','Orthopedics','Emergency','General Practice','Nerulogy'),
  CASE WHEN (n MOD 10)=0 THEN NULL ELSE ((n MOD 8) + 1) END,
  CONCAT('doc',n,'@example.com')
FROM numbers
WHERE n BETWEEN 1 AND 200;

-- Manual patients (duplicates, blanks)
INSERT INTO patients (first_name,last_name,birthdate,gender,phone,email)
VALUES
('John','Doe','1980-05-10','M','+351912000001','johnd@example.com'),
('John','Doe','1980-05-10','M','+351912000002','j.doe@example.com'),
('Maria','Gomes','1992-11-20','F','+351912000003','maria.g@example.com'),
('Marta','Silva','1975-07-01','F',NULL,NULL),
('Luis','Fernandez','1988-03-30','M','+351912000005','luis.f@example.com'),
('Ana','Costa','1988-03-30','F','+351912000006','ana.costa@example.com'),
('Joao','Pereira','2000-12-12','M','+351912000007',''),
('João','Pereira','2000-12-12','M','+351912000008','joao.p@example.com'),
('Paulo','Ramos','1982-09-09','M','+351912000009','paulo.r@example.com');

-- Insert synthetic patients to reach ~2000 total (we already added 9 above)
INSERT INTO patients (first_name,last_name,birthdate,gender,phone,email)
SELECT
  CONCAT('PatFN', n),
  CONCAT('PatLN', n MOD 250),
  DATE_SUB(CURDATE(), INTERVAL (365*(20 + (n MOD 50)) + (n MOD 365)) DAY),
  ELT((n MOD 3)+1,'M','F','Other'),
  CONCAT('+3519', LPAD(100000 + n,6,'0')),
  CASE WHEN (n MOD 7)=0 THEN NULL ELSE CONCAT('patient',n,'@mail.example') END
FROM numbers
WHERE n BETWEEN 1 AND 1991; -- 1991 synthetic + 9 manual = 2000 patients

-- Diagnoses
INSERT INTO diagnoses (code, description) VALUES
('I10','Essential (primary) hypertension'),
('E11','Type 2 diabetes mellitus'),
('J18','Pneumonia'),
('G40','Epilepsy'),
('G40','Epilepsy (duplicate code)'),
('F32','Depressive episode'),
('M54','Back pain'),
('A09','Gastroenteritis'),
('C34','Lung cancer'),
('N/A','Unknown diagnosis'),
('G40','Epilepsy - misspelled Epilepcy');

-- Visits: generate ~8000 visits
INSERT INTO visits (patient_id,doctor_id,visit_date,length_of_stay_days,diagnosis_id,notes)
SELECT
  ((n MOD (SELECT COALESCE(MAX(patient_id),1) FROM patients)) + 1),
  ((n MOD (SELECT COALESCE(MAX(doctor_id),1) FROM doctors)) + 1),
  DATE_SUB(CURDATE(), INTERVAL (n MOD 1095) DAY),
  (n MOD 10),
  CASE WHEN (n MOD 10)=0 THEN NULL ELSE ((n MOD (SELECT COALESCE(MAX(diagnosis_id),1) FROM diagnoses)) + 1) END,
  CONCAT('Visit notes sample #', n, ' -- some typos: Nerulogy, Epilepcy')
FROM numbers
WHERE n BETWEEN 1 AND 8000;

-- Bills for visits
INSERT INTO bills (visit_id, amount, issued_date, paid, payment_method, paid_date)
SELECT
  visit_id,
  ROUND(50 + (RAND()*1200),2),
  visit_date,
  CASE WHEN (visit_id % 7) = 0 THEN 0 ELSE 1 END,
  CASE WHEN (visit_id % 7) = 0 THEN NULL ELSE ELT((visit_id % 5)+1,'Cash','Card','Transfer','Insurance','Check') END,
  CASE WHEN (visit_id % 7) = 0 THEN NULL ELSE DATE_ADD(visit_date, INTERVAL (visit_id % 30) DAY) END
FROM visits;

-- 3) Indexes to optimize queries (exercise: compare before/after creating these indexes)
CREATE INDEX idx_pat_name_bd ON patients (last_name, first_name, birthdate);
CREATE INDEX idx_visits_date ON visits (visit_date);
CREATE INDEX idx_visits_doctor ON visits (doctor_id);
CREATE INDEX idx_bills_paid ON bills (paid);
CREATE INDEX idx_doctors_dept ON doctors (department_id);

-- Same example queries as before (kept as comments for use)
-- A) Find duplicate patients (same name + birthdate)
-- SELECT last_name, first_name, birthdate, COUNT(*) as cnt
-- FROM patients
-- GROUP BY last_name, first_name, birthdate
-- HAVING COUNT(*) > 1;

-- B) Calculate average stay duration by doctor (exclude NULL lengths)
-- SELECT d.doctor_id, d.first_name, d.last_name, AVG(v.length_of_stay_days) AS avg_stay
-- FROM doctors d
-- JOIN visits v ON d.doctor_id = v.doctor_id
-- GROUP BY d.doctor_id, d.first_name, d.last_name
-- ORDER BY avg_stay DESC;

-- C) Identify doctors missing department info
-- SELECT * FROM doctors WHERE department_id IS NULL OR department_id = 0 OR TRIM(COALESCE(department_id,'') ) = '';

-- D) Top 3 most common diagnoses
-- SELECT diag.description, COUNT(*) AS freq
-- FROM visits v
-- JOIN diagnoses diag ON v.diagnosis_id = diag.diagnosis_id
-- GROUP BY diag.description
-- ORDER BY freq DESC
-- LIMIT 3;

-- E) Find unpaid bills with a missing payment method
-- SELECT b.* FROM bills b WHERE b.paid = 0 AND (b.payment_method IS NULL OR TRIM(b.payment_method) = '');

-- F) Use a window function to rank doctors by number of visits
-- SELECT doctor_id, first_name, last_name, visits_count, ROW_NUMBER() OVER (ORDER BY visits_count DESC) AS doctor_rank
-- FROM (
--   SELECT d.doctor_id, d.first_name, d.last_name, COUNT(*) AS visits_count
--   FROM doctors d JOIN visits v ON d.doctor_id = v.doctor_id
--   GROUP BY d.doctor_id, d.first_name, d.last_name
-- ) t;

-- G) Create a view summarizing monthly revenue
-- CREATE OR REPLACE VIEW monthly_revenue AS
-- SELECT
--   YEAR(issued_date) AS year,
--   MONTH(issued_date) AS month,
--   COUNT(*) AS bills_count,
--   SUM(amount) AS total_amount,
--   SUM(CASE WHEN paid THEN amount ELSE 0 END) AS received_amount
-- FROM bills
-- GROUP BY YEAR(issued_date), MONTH(issued_date);

-- H) Use a CTE to find patients with repeated visits (more than 3 visits in 90 days)
-- WITH recent_visits AS (
--   SELECT patient_id, visit_date
--   FROM visits
-- )
-- SELECT p.patient_id, p.first_name, p.last_name, COUNT(*) AS visits_last_90d
-- FROM visits v JOIN patients p ON v.patient_id = p.patient_id
-- WHERE v.visit_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
-- GROUP BY p.patient_id, p.first_name, p.last_name
-- HAVING COUNT(*) > 3;

-- I) Example slow query to optimize: (simulate a query on large visits table without index)
-- EXPLAIN SELECT * FROM visits WHERE visit_date BETWEEN '2023-01-01' AND '2023-12-31' AND doctor_id = 5;
-- After creating idx_visits_date and idx_visits_doctor, rerun EXPLAIN and compare.

-- 5) Small sanity-check outputs you can run right away
-- SELECT 'patients' AS tbl, COUNT(*) FROM patients
-- UNION ALL SELECT 'doctors', COUNT(*) FROM doctors
-- UNION ALL SELECT 'visits', COUNT(*) FROM visits
-- UNION ALL SELECT 'bills', COUNT(*) FROM bills
-- UNION ALL SELECT 'diagnoses', COUNT(*) FROM diagnoses;

-- End of file
-- [Queries omitted for brevity, identical to previous version]

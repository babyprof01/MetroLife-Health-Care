CREATE TABLE Appointments (
appointment_id INT,	
patient_id BIGINT,	
doctor_id	BIGINT,
appointment_date date,	
status	VARCHAR,
visit_reason VARCHAR)
SELECT * FROM appointments;
 
CREATE TABLE billing (
bill_id	INT,
appointment_id INT,	
amount	NUMERIC,
insurance_covered NUMERIC,	
patient_paid NUMERIC
)
SELECT * FROM billing;
 
CREATE TABLE diagnoses (
diagnosis_id	INT,
appointment_id	INT,
diagnosis_code	VARCHAR,
diagnosis_description VARCHAR
)
SELECT * FROM diagnoses;
 
CREATE TABLE doctors (
doctor_id	INT,
doctor_name	VARCHAR,
specialty	VARCHAR,
clinic_location VARCHAR
) 
SELECT * FROM doctors;
 
CREATE TABLE medications (
med_id	INT,
patient_id	BIGINT,
medication_name	VARCHAR,
dosage VARCHAR,
start_date	DATE,
end_date DATE)
SELECT * FROM medications;
 
CREATE TABLE patients (
patient_id BIGINT,
first_name VARCHAR,
last_name	VARCHAR,
gender	CHAR,
date_of_birth	DATE,
city	VARCHAR,
insurance_provider VARCHAR)
SELECT * FROM patients;

--1. List all patients who live in Seattle.
SELECT COUNCONCAT(first_name, '', last_name)) AS full_name, city
FROM patients
WHERE city = 'Seattle';

--2. Find all medications where the dosage is greater than 50mg
SELECT medication_name, dosage
FROM medications
WHERE CAST(TRIM(REPLACE(dosage,'mg','')) AS DECIMAL(10,2)) > 50
ORDER BY dosage DESC;

--3. Get all completed appointments in February 2024.
SELECT * FROM appointments;
SELECT appointment_id, appointment_date
FROM appointments
WHERE status = 'Completed' AND appointment_date BETWEEN '2024-02-01' AND '2024-02-29';

--4. Show each doctor and how many appointments they completed.
SELECT D.doctor_name, COUNT(A.appointment_id) AS appointments
FROM doctors D
JOIN appointments A
ON D.doctor_id = A.doctor_id
WHERE status = 'Completed'
GROUP BY doctor_name
ORDER BY appointments

--5. Find the most common diagnosis in the database.
SELECT * FROM diagnoses;

SELECT COUNT(diagnosis_code) AS diagnosis_count, diagnosis_description AS description
FROM diagnoses
GROUP BY description
ORDER BY diagnosis_count DESC
LIMIT 5;

--6. List the total billing amount per patient.
SELECT CONCAT(P.first_name, ' ', P.last_name) AS Patients, SUM(B.amount) AS total_billing_amount
FROM Patients P
JOIN appointments A
ON P.patient_id = A.appointment_id
JOIN billing B
ON B.appointment_id = A.appointment_id
GROUP BY Patients
ORDER BY total_billing_amount DESC;

--7. Which clinic location has the highest number of appointments?
SELECT D.clinic_location, COUNT(A.appointment_id) AS appointments
FROM doctors D
JOIN appointments A
ON A.doctor_id = D.doctor_id
GROUP BY D.clinic_location
ORDER BY appointments DESC
LIMIT 5;

--8. Identify patients who have more than one diagnosis in 2024.
WITH Patient_diagnosis_count AS (
 
			SELECT CONCAT(P.first_name,' ',P.last_name)AS Patient_name, COUNT(D.diagnosis_code) AS Diagnosis
				FROM patients P
				JOIN appointments A
				ON A.patient_id = P.patient_id
				JOIN diagnoses D
				ON A.appointment_id= D.appointment_id
				WHERE EXTRACT(YEAR FROM appointment_date) = 2024
				GROUP BY Patient_name)
SELECT Patient_name, Diagnosis
FROM Patient_diagnosis_count 
WHERE Diagnosis > 1
ORDER BY Diagnosis DESC;

--9. Rank doctors by total revenue generated.
SELECT D.doctor_name, SUM(B.amount) AS total_revenue
FROM doctors D
JOIN appointments A
ON D.doctor_id = A.doctor_id
JOIN billing B
ON A.appointment_id = B.appointment_id
GROUP BY D.doctor_name
ORDER BY total_revenue DESC;

--10. For each patient, show their most recent appointment.
SELECT 
    CONCAT(P.first_name, ' ', P.last_name) AS full_name,
    MAX(A.appointment_date) AS latest_appointment
FROM patients P
JOIN appointments A
    ON P.patient_id = A.patient_id
GROUP BY full_name
ORDER BY latest_appointment DESC;

--11. Identify patients whose insurance covered less than 70% of their bill.
SELECT 
    CONCAT(P.first_name, ' ', P.last_name) AS patient_name,
    B.amount AS total_amount,
    B.insurance_covered,
    (B.insurance_covered / B.amount) * 100 AS coverage_percentage
FROM billing B
JOIN appointments A
    ON B.appointment_id = A.appointment_id
JOIN patients P
    ON P.patient_id = A.patient_id
WHERE (B.insurance_covered / B.amount) < 0.7;


--12. Identify all diabetic patients and list their last medication renewal date.
SELECT 
    CONCAT(P.first_name, ' ', P.last_name) AS patient_name,
    MAX(M.end_date) AS last_renewal
FROM patients P
JOIN appointments A
    ON P.patient_id = A.patient_id
JOIN diagnoses D
    ON A.appointment_id = D.appointment_id
JOIN medications M
    ON P.patient_id = M.patient_id
WHERE D.diagnosis_code LIKE 'E1%'   -- Diabetic patients
GROUP BY patient_name
ORDER BY last_renewal ASC;

--13. Which doctor has the lowest no‑show rate?
SELECT
    D.doctor_id,
	D.doctor_name,
	COUNT(A.status) AS show_rate
FROM doctors D
JOIN appointments A 
	ON D.doctor_id = A.doctor_id
WHERE status = 'No-show'
GROUP BY D.doctor_id, D.doctor_name
ORDER BY show_rate ASC
LIMIT 3;

--14. Which age group has the highest incidence of hypertension (I10)?
SELECT
    CASE 
        WHEN EXTRACT(YEAR FROM AGE(P.date_of_birth)) BETWEEN 0 AND 17 THEN '0-17'
        WHEN EXTRACT(YEAR FROM AGE(P.date_of_birth)) BETWEEN 18 AND 35 THEN '18-35'
        WHEN EXTRACT(YEAR FROM AGE(P.date_of_birth)) BETWEEN 36 AND 55 THEN '36-55'
        WHEN EXTRACT(YEAR FROM AGE(P.date_of_birth)) BETWEEN 56 AND 75 THEN '56-75'
        ELSE '75+'
    END AS age_group,
    COUNT(*) AS hypertension_cases
FROM patients P
JOIN appointments A 
    ON P.patient_id = A.patient_id
JOIN diagnoses D 
    ON A.appointment_id = D.appointment_id
WHERE D.diagnosis_code = 'I10'
GROUP BY age_group
ORDER BY hypertension_cases DESC;

--15. Which insurance provider covers the highest average amount?
SELECT 
    P.insurance_provider,
    AVG(B.insurance_covered) AS average_insurance_covered
FROM patients P
JOIN appointments A 
    ON P.patient_id = A.patient_id
JOIN billing B 
    ON A.appointment_id = B.appointment_id
GROUP BY P.insurance_provider
ORDER BY average_insurance_covered DESC;

--16. Determine peak days of the week for appointments.
SELECT 
    appointment_date AS day_of_week,
    COUNT(*) AS total_appointments
FROM appointments
GROUP BY day_of_week
ORDER BY total_appointments DESC;

--List patients who have never missed an appointment
SELECT 
    CONCAT(P.first_name, ' ', P.last_name) AS patient_name,
    COUNT(A.appointment_id) AS total_appointments
FROM patients P
JOIN appointments A
    ON P.patient_id = A.patient_id
GROUP BY patient_name
HAVING SUM(CASE WHEN A.status = 'no_show' THEN 1 ELSE 0 END) = 0
ORDER BY total_appointments DESC;

--Top 5 most prescribed drugs
SELECT 
    M.medication_name,
    COUNT(*) AS times_prescribed
FROM medications M
GROUP BY M.medication_name
ORDER BY times_prescribed DESC
LIMIT 5;

--Average bill amount per doctor
SELECT 
    doctor_name,
    AVG(B.amount) AS avg_bill
FROM doctors D
JOIN appointments A
    ON D.doctor_id = A.doctor_id
JOIN billing B
    ON A.appointment_id = B.appointment_id
GROUP BY doctor_name
ORDER BY avg_bill DESC;





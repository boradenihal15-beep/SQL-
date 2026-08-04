-- SQL DML
-- Load this dataset in your database and perform below given tasks.
-- DataSet - https://docs.google.com/spreadsheets/d/e/2PACX-1vRa1wWwXmzxEvqITxj4OQTeLywlGTTsOTbhSRqKj2lPuGefjlci-DQhgLBPpgWXe8AAUu2WUBqY59X1/pub?gid=1030172542&single=true&output=csv

-- Look for data description
-- Kaggle - https://www.kaggle.com/datasets/thedevastator/insurance-claim-analysis-demographic-and-health?select=insurance_data.csv

-- Perform the following queries
-- 1. Show records of 'male' patient from 'southwest' region.
select * from campux.insurance_data
where region='southwast' and gender='male';

-- 2. Show all records having bmi in range 30 to 45 both inclusive.
select * from campux.insurance_data
where bmi between 30 and 45;

-- 3. Show minimum and maximum bloodpressure of diabetic patient who smokes. Make column names as MinBP and MaxBP respectively.
select max(bloodpressure) as 'MaxBP',min(bloodpressure) as 'MinBP' from campux.insurance_data
where diabetic='Yes' and smoker='Yes';

-- 4. Find no of unique patients who are not from southwest region.
select count(distinct PatientID) from campux.insurance_data
where region!='southwest';

-- 5. Total claim amount from male smoker.
select sum(claim) as 'Total claim amount' from campux.insurance_data
where gender='male' and smoker='Yes';

-- 6. Select all records of south region.
select * from campux.insurance_data
where region='southeast' or region='southwest';

-- 7. No of patient having normal blood pressure. Normal range[90-120]
select count(PatientID) as 'Total no.of patient having normal BP' from campux.insurance_data
where bloodpressure between 90 and 120; -- If range is inclusive bcoz between takes >=90 and <=120
-- or
select count(PatientID) as 'Total no.of patient having normal BP' from campux.insurance_data
where bloodpressure>90 and bloodpressure<120; -- If range is exclusive

-- 8. No of pateint below 17 years of age having normal blood pressure as per below formula -
--     - BP normal range = 80+(age in years × 2) to 100 + (age in years × 2)
select count(PatientID) from campux.insurance_data
where age<17 and bloodpressure between 80+(age*2) and 100+(age*2);
-- Note: Formula taken just for practice, don't take in real sense.


-- 9. What is the average claim amount for non-smoking female patients who are diabetic?
select avg(claim) from campux.insurance_data
where gender='female' and smoker='No' and diabetic='Yes';

-- 10. Write a SQL query to update the claim amount for the patient with PatientID = 1234 to 5000.
update campux.insurance_data
set claim=5000 where PatientID=1234;

select *from campux.insurance_data
where PatientID=1234;

-- 11. Write a SQL query to delete all records for patients who are smokers and have no children.
delete from campux.insurance_data
where smoker='yes' and children=0;

select * from campux.insurance_data
where smoker='yes' and children=0;

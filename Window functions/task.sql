-- For the problems use the Health Insurance Claim dataset. You can get the details as well as the dataset from here-(https://www.kaggle.com/datasets/thedevastator/insurance-claim-analysis-demographic-and-health).

-- Problem 1: What are the top 5 patients who claimed the highest insurance amounts?
select * from(
select PatientID,claim,
dense_rank() over(order by claim desc) as 'highest_claim'
from window_function.insurance_data) t
where t.highest_claim<6;

-- Problem 2: What is the average insurance claimed by patients based on the number of children they have?
select distinct children,
avg(claim) over(partition by children) 
from window_function.insurance_data;

-- Problem 3: What is the highest and lowest claimed amount by patients in each region?
select distinct region,
first_value(claim) over(partition by region order by claim desc) as highest_claim,
first_value(claim) over(partition by region order by claim asc) as lowest_claim
from window_function.insurance_data;

-- Problem 4: What is the percentage of smokers in each age group?
select distinct	 age,smoker,
count(*) over(partition by age)*100/count(*) over(partition by age)
from window_function.insurance_data
where smoker='yes';

-- Problem 5: What is the difference between the claimed amount of each patient and the first claimed amount of that patient?


-- Problem 6: For each patient, calculate the difference between their claimed amount and the average claimed amount of patients with the same number of children.
select *,t.claim-avg_claim from(
select PatientID,claim,children,
avg(claim) over(partition by children) as 'avg_claim'
from window_function.insurance_data) t;


-- Problem 7: Show the patient with the highest BMI in each region and their respective rank.
select * from (
select PatientID,region,bmi,
dense_rank() over(partition by region order by bmi desc) as 'rank_by_bmi'
from window_function.insurance_data) t
where t.rank_by_bmi=1;

-- Problem 8: Calculate the difference between the claimed amount of each patient and the claimed amount of the patient who has the highest BMI in their region.
with cte as (
select region,bmi,claim from (
select *,
dense_rank() over(partition by region order by bmi desc) as 'bmi_max'
from window_function.insurance_data) t
where t.bmi_max=1) 

select PatientID,i.region,c.bmi,c.claim,c.claim-i.claim from window_function.insurance_data i
join cte c
on i.region=c.region;

-- Problem 9: For each patient, calculate the difference in claim amount between the patient and the patient with the highest claim amount among patients with the same bmi and smoker status, within the same region. Return the result in descending order difference.
with cte as (
select * from (
select PatientID,bmi,smoker,claim,
dense_rank() over(partition by bmi,smoker order by claim desc) as 'high_claim'
from window_function.insurance_data) t
where t.high_claim=1)

select i.PatientID,c.claim-i.claim from window_function.insurance_data i
join cte c
on i.smoker=c.smoker
order by i.PatientID;

-- Problem 10: For each patient, find the maximum BMI value among their next three records (ordered by age).
select PatientID,age,bmi,
max(bmi) over(order by age rows between current row and 3 following)
from window_function.insurance_data;

-- Problem 11: For each patient, find the rolling average of the last 2 claims.
select PatientID,claim,
avg(claim) over(order by PatientID rows between 1 preceding and current row)
from window_function.insurance_data;

-- Problem 12: Find the first claimed insurance value for male and female patients, within each region order the data by patient age in ascending order, and only include patients who are non-diabetic and have a bmi value between 25 and 30.
select * from (
select age,region,gender,
first_value(claim) over(partition by gender,region order by age) as 'first_value'
from window_function.insurance_data
where diabetic='No' and bmi between 25 and 30)t;

-- For the next problems, you can get the dataset as well as the details [here]-(https://www.kaggle.com/datasets/thedevastator/drug-performance-evaluation?select=Drug_clean.csv) (Use the *cleaned* csv file).

-- Problem-13: For each condition, what is the average satisfaction level of drugs that are "On Label" vs "Off Label"?
select distinct c.Condition,Indication,
avg(Satisfaction) over(partition by c.Condition,Indication)
from window_function.drug_clean c;

-- Problem-14: For each drug type (RX, OTC, RX/OTC), what is the average ease of use and satisfaction level of drugs with a price above the median for their type?
-- cte1 for row number
with cte1 as (
select*,
row_number() over(partition by type order by Price) as'rn',
count(*) over(partition by type) as 'total'
from window_function.drug_clean),
-- cte2 for median
cte2 as (
select type,avg(cte1.Price) as 'median' from cte1
where cte1.rn in 
(floor((cte1.total+1)/2),floor((cte1.total+2)/2))
group by type)
-- join main table and median table to get drugs of price above median
select d.type,avg(d.EaseOfUse),avg(d.Satisfaction)
from window_function.drug_clean d
join cte2 c
on d.type=c.type
where d.Price>c.median
group by d.Type;


-- Problem 15: What is the cumulative distribution of EaseOfUse ratings for each drug type (RX, OTC, RX/OTC)? Show the results in descending order by drug type and cumulative distribution. (Use the built-in method and the manual method by calculating on your own. For the manual method, use the "ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW" and see if you get the same results as the built-in method.)
select *,
cume_dist() over(partition by type order by EaseOfUse) as 'cum_dist'
from window_function.drug_clean
order by type desc ,cum_dist desc;

-- Problem 16: What is the median satisfaction level for each medical condition? Show the results in descending order by median satisfaction level. (Don't repeat the same rows of your result.)
-- ct1 for rownumber ad total
with cte1 as(
select*,
row_number() over(partition by c.Condition order by Satisfaction) as 'rn',
count(*) over(partition by c.Condition) as 'total' 
from window_function.drug_clean c)
-- cte2 for median
select cte1.Condition,avg(cte1.Satisfaction) as 'median' from cte1
where cte1.rn in 
(floor((cte1.total+1)/2),floor((cte1.total+2)/2))
group by cte1.Condition
order by median desc
;



-- Problem 17: What is the running average of the price of drugs for each medical condition? Show the results in ascending order by medical condition and drug name.
-- Problem 18: What is the percentage change in the number of reviews for each drug between the previous row and the current row? Show the results in descending order by percentage change.
-- Problem 19: What is the percentage of total satisfaction level for each drug type (RX, OTC, RX/OTC)? Show the results in descending order by drug type and percentage of total satisfaction.
-- Problem 20: What is the cumulative sum of effective ratings for each medical condition and drug form combination? Show the results in ascending order by medical condition, drug form and the name of the drug.
-- Problem-21: What is the rank of the average ease of use for each drug type (RX, OTC, RX/OTC)? Show the results in descending order by rank and drug type.
-- Problem-22: For each condition, what is the average effectiveness of the top 3 most reviewed drugs?

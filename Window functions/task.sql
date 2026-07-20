-- session36
-- Note: Try to avoid GROUP BY clause to solve the problems
-- Problem 1: What are the top 5 patients who claimed the highest insurance amounts?
select * from
(select *,
row_number() over(order by claim desc) as "Top_5" 
from window_function.insurance_data) t
where t.Top_5<=5;

-- Problem 2: What is the average insurance claimed by patients based on the number of children they have?
select distinct(children),
avg(claim) over(partition by children) as "avg_claim"
from window_function.insurance_data;

-- Problem 3: What is the highest and lowest claimed amount by patients in each region?
select distinct(region),
first_value(claim) over(partition by region order by claim desc) as Highest_claim,
last_value(claim) over(partition by region order by claim desc rows between unbounded preceding and unbounded following) as Lowest_claim
from window_function.insurance_data;

-- Problem 4: What is the percentage of smokers in each age group?
select *,
concat(round((smokers/Total)*100,1),"%") as Percentage
from (select distinct age,smoker,
count(smoker) over(partition by age,smoker) as smokers,
count(PatientID) over(partition by age) as Total
from window_function.insurance_data) t
where t.smoker='yes';

-- Problem 5: What is the difference between the claimed amount of each patient and the first claimed amount of that patient?
select *,round(claim-First_claim,1) as 'Current-first_claim' from 
(select PatientID,claim,
first_value(claim) over(partition by PatientID) as First_claim
from window_function.insurance_data) t;

-- Problem 6: For each patient, calculate the difference between their claimed amount and the average claimed amount of patients with the same number of children.
select *,claim-avg_claim from
(select PatientID,children,claim,
avg(claim) over(partition by children) as avg_claim
from window_function.insurance_data) t;

-- Problem 7: Show the patient with the highest BMI in each region and their respective rank.
-- Problem 8: Calculate the difference between the claimed amount of each patient and the claimed amount of the patient who has the highest BMI in their region.
-- Problem 9: For each patient, calculate the difference in claim amount between the patient and the patient with the highest claim amount among patients with the same bmi and smoker status, within the same region. Return the result in descending order difference.
-- Problem 10: For each patient, find the maximum BMI value among their next three records (ordered by age).
-- Problem 11: For each patient, find the rolling average of the last 2 claims.
-- Problem 12: Find the first claimed insurance value for male and female patients, within each region order the data by patient age in ascending order, and only include patients who are non-diabetic and have a bmi value between 25 and 30.


-- Problem-6: For each condition, what is the average satisfaction level of drugs that are "On Label" vs "Off Label"?
select c.Condition,Indication,avg(Satisfaction) as 'avg_satis' from window_function.drug_clean c
group by c.Condition,Indication;
#or
select distinct c.Condition,Indication,
avg(Satisfaction) over(partition by c.Condition) as 'avg_satis'
from window_function.drug_clean c;

-- Problem-7: For each drug type (RX, OTC, RX/OTC), what is the average ease of use and satisfaction level of drugs with a price above the median for their type?


-- Problem 8: What is the cumulative distribution of EaseOfUse ratings for each drug type (RX, OTC, RX/OTC)? Show the results in descending order by drug type and cumulative distribution. (Use the built-in method and the manual method by calculating on your own. For the manual method, use the "ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW" and see if you get the same results as the built-in method.)
select * from (
select type,EaseOfUse,
cume_dist() over(partition by type order by EaseOfUse) as 'cum_dist'
from window_function.drug_clean) t
order by t.cum_dist desc;

#manully

select *, running_count/total_count as 'cum_dist' from (
select type, 
count(*) over(partition by type order by EaseOfUse rows between unbounded preceding and current row) as 'running_count',
count(*) over(partition by type) as 'total_count'
from window_function.drug_clean) t
order by t.type desc , cum_dist desc;


-- Problem 9: What is the median satisfaction level for each medical condition? Show the results in descending order by median satisfaction level. (Don't repeat the same rows of your result.)
with cte as(
select c.Condition,Satisfaction,
row_number() over(partition by c.Condition order by Satisfaction) as rn,
count(*) over(partition by c.Condition) as total
from window_function.drug_clean c)
select cte.condition,avg(Satisfaction) as 'avg_satisfaction' from cte
where rn in (
floor((total+1)/2),
floor((total+2)/2))
group by cte.Condition
order by avg_satisfaction desc;


-- Problem 10: What is the running average of the price of drugs for each medical condition? Show the results in ascending order by medical condition and drug name.
with cte as (
select c.Condition,Price,Drug,
avg(Price) over(partition by c.Condition order by Drug rows between unbounded preceding and current row) 'cum_avg'
from window_function.drug_clean c)
select cte.Condition,cte.Drug,cum_avg from cte
order by cte.Condition asc;


-- Problem 11: What is the percentage change in the number of reviews for each drug between the previous row and the current row? Show the results in descending order by percentage change.
-- Problem 12: What is the percentage of total satisfaction level for each drug type (RX, OTC, RX/OTC)? Show the results in descending order by drug type and percentage of total satisfaction.
-- Problem 13: What is the cumulative sum of effective ratings for each medical condition and drug form combination? Show the results in ascending order by medical condition, drug form and the name of the drug.
-- Problem-14: What is the rank of the average ease of use for each drug type (RX, OTC, RX/OTC)? Show the results in descending order by rank and drug type.
-- Problem-15: For each condition, what is the average effectiveness of the top 3 most reviewed drugs?



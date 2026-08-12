-- for questions 1-5, you can find the dataset and details about it from here.

-- Problem 1:
-- Find out the average sleep duration of top 15 male candidates who's sleep duration are equal to 7.5 or greater than 7.5.
select avg(Sleep_duration) from (
select  * from campux.sleep_efficiency
where Sleep_duration>=7.5 and Gender='Male' 
order by Sleep_duration desc
limit 15) t;

-- Problem 2: Show avg deep sleep time for both gender. Round result at 2 decimal places.
-- Note: sleep time and deep sleep percentage will give you, deep sleep time.
select Gender,avg(Sleep_duration+Deep_sleep_percentage/100) as 'Avg_DeepSleep' from campux.sleep_efficiency
group by Gender;

-- Problem 3:
-- Find out the lowest 10th to 30th light sleep percentage records where deep sleep percentage values are between 25 to 45. Display age, light sleep percentage and deep sleep percentage columns only.
select Age,Light_sleep_percentage,Deep_sleep_percentage from campux.sleep_efficiency
where Deep_sleep_percentage between 25 and 45
order by Light_sleep_percentage asc
limit 9,20;

-- Problem 4: Group by on exercise frequency and smoking status and show average deep sleep time, average light sleep time and avg rem sleep time.
-- Note the differences in deep sleep time for smoking and non smoking status
-- Problem 5: Group By on Awekning and show AVG Caffeine consumption, AVG Deep sleep time and AVG Alcohol consumption only for people who do exercise atleast 3 days a week. Show result in descending order awekenings

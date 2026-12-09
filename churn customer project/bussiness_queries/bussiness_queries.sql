-- CREATE TABLE churn_customer (
-- Customer_ID  int primary key,
-- Gender VARCHAR(20),
-- Age INT ,
-- City VARCHAR(50),
-- Tenure_Months INT ,
-- Contract_Type VARCHAR(50),
-- Monthly_Charges NUMERIC(2),
-- Total_Charges NUMERIC (2),
-- Internet_Service VARCHAR(50),
-- Tech_Support VARCHAR(50),
-- Online_Security VARCHAR(50),
-- Payment_Method VARCHAR(50),
-- Number_of_Complaints INT,
-- Satisfaction_Score NUMERIC(2),
-- Last_Login_Days NUMERIC(2),
-- Support_Tickets INT,
-- Data_Usage_GB INT,
-- Revenue_Per_User INT,
-- Churn  VARCHAR(20) );

-- SET GLOBAL local_infile=1; 
-- truncate table churn_customer;
-- ALTER TABLE churn_customer
-- MODIFY COLUMN Customer_ID VARCHAR(20),
-- MODIFY COLUMN Monthly_Charges DECIMAL(10, 2),
-- MODIFY COLUMN Total_Charges DECIMAL(10, 2);
-- LOAD DATA LOCAL INFILE "C:/Users/gaura/OneDrive/Desktop/churn customer project/clean_churn_data.csv"
-- INTO TABLE churn_customer
-- FIELDS TERMINATED BY ','
-- ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 ROWS;
-- SELECT * FROM churn_customer;

-- total customers 
SELECT COUNT(*)  AS total_customers FROM churn_customer;

-- total churn customer 
-- SET SQL_SAFE_UPDATES = 0;

-- UPDATE churn_customer
-- SET Churn = TRIM(REPLACE(Churn, '\r', ''));

-- SET SQL_SAFE_UPDATES = 1;
SELECT COUNT(*) AS total_churn  FROM churn_customer WHERE Churn= 'Yes';
-- SELECT Churn,LENGTH(Churn),COUNT(*) FROM churn_customer GROUP BY Churn ;
-- total revenue 
SELECT SUM(Total_Charges) AS total_revenue From churn_customer WHERE churn='No';

-- 	CURRENT CHRUN RATE 
WITH current_churn as ( SELECT COUNT(*) AS total_customer , SUM(CASE WHEN churn='Yes' THEN 1 ELSE 0 END ) as total_churn FROM churn_customer)
SELECT (total_churn/total_customer )*100 AS churn_rate FROM current_churn;
-- average monthly charges
SELECT AVG(Monthly_Charges) AS avg_monthly_charges FROM churn_customer;

-- average sastification score
SELECT AVG(satisfaction_Score) FROM churn_customer;

-- average tenvoure score
SELECT AVG(Tenure_Months)  FROM churn_customer;

-- gender wise customer distribution 
SELECT Gender ,COUNT(*) FROM churn_customer group by Gender;

-- city wise customer distribution 
SELECT City ,COUNT(*) from churn_customer group by City;

-- contract type distribution
 SELECT Contract_Type , COUNT(*) FROM churn_customer GROUP BY Contract_Type;
 
 -- churn rate according contract_type

 WITH curent_churn AS ( select Contract_Type ,count(*) as total_customers , SUM(case when churn='Yes' then 1 else 0 end) as total_churn from churn_customer GROUP BY Contract_Type)
 SELECT Contract_Type, (total_churn/total_customers)*100 As churn_rate FROM curent_churn;

-- churn rate according internet service
WITH curnet_churn as ( SELECT Internet_Service, COUNT(*) AS total_customer , SUM( CASE when Churn='Yes' then 1 else 0 end) as total_churn FROM
churn_customer GROUP BY Internet_Service)
SELECT Internet_Service, ( total_churn/total_customer)*100 as churn_rate from curnet_churn ;

-- churn rate according gender 
with curnet_churn as ( select Gender,count(*) as total_customers , sum(case when Churn='Yes' then 1 else 0 end ) as total_churn from churn_customer
group by Gender)
select Gender,(total_churn/total_customers)*100 as churn_rate from curnet_churn ;

-- churn rate accornding city
with curnet_churn as ( select City,count(*) as total_customers , sum(case when Churn='Yes' then 1 else 0 end ) as total_churn from churn_customer
group by City)
select City,(total_churn/total_customers)*100 as churn_rate from curnet_churn ;

-- churn rate according age 
with curnet_churn as ( select Age,count(*) as total_customers , sum(case when Churn='Yes' then 1 else 0 end ) as total_churn from churn_customer
group by Age)
select Age,(total_churn/total_customers)*100 as churn_rate from curnet_churn ORDER BY Age Desc ;

-- churn behavoir according tensure
select
(case
 when Tenure_Months between 0 and 13 then '0-13 tensure' 
 when Tenure_Months between 14 and 25 then '14-25 tensure'
 when Tenure_Months between 26 and 35 then '26-35 tensure'
 when Tenure_Months between 36 and 45 then '36-45 tensure'
 when Tenure_Months>45 then 'greater than 45 tensure'
 
end ) AS tenure_groups,
COUNT(Customer_ID) as Total_customers,
SUM(case when churn='Yes' then 1 else 0 end ) as total_churn,
(SUM(case when churn='Yes' then 1 else 0 end ) /COUNT(Customer_ID)) As churn_rate
from churn_customer  GROUP BY tenure_groups ;

-- low satisfaction score customers have high churn 

SELECT count(*) as total_customer,
(CASE 
WHEN Satisfaction_Score between 0 and 4 then ' low satisfaction' 
when Satisfaction_Score between 5 and 7 then ' mid satisfaction'
when Satisfaction_Score >7 then 'high satisfaction'
END ) as satis_group, sum( case when churn='Yes' then 1 else 0 end ) as total_churn,
(sum( case when churn='Yes' then 1 else 0 end ) /count(Customer_ID)) *100 as churn_rate
 FROM churn_customer group by satis_group ;
 
 -- do high complaint by customers have high churn rate
 
 SELECT count(Customer_ID) as total_customer , (case
 when Number_of_Complaints between 0 and 2 then 'low complaint'
 when Number_of_Complaints between 3 AND  5 then 'mid complaint'
 when Number_of_complaints>5 then 'high complaint'
 end ) as cmplt_level , sum(case when churn='yes' then 1 else 0 end) as total_churn,
 (sum(case when churn='yes' then 1 else 0 end)/count(Customer_ID))*100 as churn_rate
 from churn_customer group by cmplt_level;
 
 -- what is the relation between last login days and churn 
 SELECT count(Customer_ID) as total_customers ,
 (case 
 when Last_Login_Days between 0 and 15 then 'high active'
 when Last_Login_Days between 16 and 24 then 'mid active'
 when Last_Login_Days >24 then 'low active'
 end ) as active_level,
 sum(case when Churn='Yes' then 1 else 0 end ) as total_churn,
 ( sum(case when Churn='Yes' then 1 else 0 end )/count(Customer_ID)) *100 as churn_rate
 
 from  churn_customer group by active_level;
 
 -- what is revenue lost of company  due to chrun 
 
SELECT SUM(Total_Charges)as total_churn_rev FROM churn_customer where Churn='Yes';

-- top 20 revenue genrating customers

SELECT Customer_ID , SUM(Total_Charges) as Total_rev  FROM churn_customer GROUP BY Customer_ID ORDER BY SUM(Total_Charges) desc LIMIT 10;

-- high value customer those are already churn
SELECT Customer_ID , SUM(Total_Charges) as Total_rev  FROM churn_customer  WHERE Churn='Yes' GROUP BY Customer_ID ORDER BY SUM(Total_Charges) desc LIMIT 10;

-- identify those customer that have possibility of churn
-- low satisfaction + high complaint + inactive cumtomer
SELECT Customer_ID FROM churn_customer WHERE Satisfaction_Score<4 AND Number_of_Complaints>3 AND Last_Login_Days>18 AND Churn='No' ;

-- if those customer actually churn from company then how many revenue loss by them.
SELECT SUM(Total_Charges) as total_rev FROM churn_customer WHERE Satisfaction_Score<4 AND Number_of_Complaints>3 AND Last_Login_Days>18 AND Churn='No' ;

-- high churn rate according contract_type
select Contract_Type,(sum(case when Churn='Yes' then 1 else 0 end)/count(Customer_ID) )*100 as churn_rate from churn_customer 
GROUP BY Contract_Type order by churn_rate desc LIMIT 1;

-- revenue by city
SELECT City,SUM(Total_Charges) as total_rev  from churn_customer group by City;

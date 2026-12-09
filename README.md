# Customer Churn Analysis: Python Cleaning+ SQL + Power BI Dashboard

I built this project to answer one question a subscription business actually asks: who is leaving, why, and who should we call before they go?

Starting from a messy 20,200-row customer file, I cleaned it in Python, loaded it into MySQL to answer the business questions with SQL, then built a 5-page Power BI dashboard that tracks churn, the revenue it costs, the factors behind it, and a list of customers who are about to leave.

Pipeline: Python (generate + clean) → MySQL (business queries) → Power BI (dashboard)

<img width="1192" height="777" alt="update churn customer dashboard" src="https://github.com/user-attachments/assets/c85bd2e0-cc85-435c-9323-c8c1cf83f74f" />
<img width="1220" height="766" alt="part3 churn dashboard" src="https://github.com/user-attachments/assets/f8835497-a08e-43ff-8526-b4c59e5f6da3" />
<img width="1135" height="687" alt="part2 churndashboard" src="https://github.com/user-attachments/assets/92a6381f-7582-4568-a3dd-f71d9093c77d" />

The short version
	
Customers analysed	20,000
Churn rate	26.1% (5,223 customers)
Lifetime revenue of churned customers	₹235.4M of ₹900.7M total (26.1%)
Active customers flagged high-risk	53

Four things explain almost all of the churn: contract type, satisfaction, complaints and login inactivity. 96% of the customers who churned had at least one of these warning signs. Everything else I tested (city, age, gender, plan add-ons, price, data usage) barely moves the churn rate.

What drives churn

Churn rate for each group, compared with the 26.1% average:

Factor	Higher-risk group	Churn rate	Comparison group	Churn rate
Contract	Monthly	32.6%	Annual / Two-Year	18.4% / 18.1%
Satisfaction score	1 to 3	~43%	4 to 10	17% to 20%
Complaints	4 or more	~44%	0 to 3	24% to 25%
Days since last login	More than 20	36%	20 or fewer	~22%

### Some details worth pointing out:

Satisfaction has a cliff, not a slope. Scores 1, 2 and 3 all churn at 42% to 44%. Scores 4 through 10 are all flat at 17% to 20%. A score of 3 and a score of 4 are very different customers.
Complaints have a cliff too. Churn stays near 25% up to 3 complaints and jumps to about 44% at the 4th.
The risks stack. I counted four warning flags per customer (monthly contract, satisfaction below 4, more than 3 complaints, no login for 20+ days):
Flags	0	1	2	3	4
Churn rate	5.0%	22.1%	39.6%	59.1%	70.6%
Customers	4,177	8,702	5,765	1,305	51
Monthly customers are the biggest single pool. They are 55% of customers but 68% of everyone who churned. A monthly customer with satisfaction below 4 churns 49% of the time (3,294 customers).
What does not matter: every city sits between 25% and 27%. Gender, age band, tenure band, internet type, payment method, tech support, online security and data usage are all within a couple of points of the average.
SQL analysis (MySQL)

After cleaning, I loaded clean_churn_data.csv into a MySQL table (churn_customer) with LOAD DATA LOCAL INFILE and wrote 26 queries in sql/business_queries.sql, each one answering a plain business question. I used CASE WHEN to build customer segments and CTEs to calculate churn rates by group.

### Business question	Technique	Result
How many customers and how many churned?	COUNT, filter	20,000 customers, 5,223 churned
What is the overall churn rate?	CTE + conditional SUM	26.1%
How much revenue did churn cost?	SUM with filter	₹235.4M lifetime billed
How much revenue is still with active customers?	SUM with filter	₹665.3M
Which contract type churns most?	CTE, GROUP BY, ORDER BY ... LIMIT 1	Monthly, 32.6% (Annual 18.4%, Two-Year 18.1%)
Does low satisfaction raise churn?	CASE WHEN buckets	Low (0 to 4): 37.3%, Mid (5 to 7): 18.1%, High (8+): 19.1%
Do more complaints raise churn?	CASE WHEN buckets	0 to 2: 24.7%, 3 to 5: 31.8%, 6+: 38.8%
Does inactivity raise churn?	CASE WHEN buckets	Active (0 to 15 days): 22.1%, Mid (16 to 24): 27.3%, Low (25+): 36.6%
Does tenure matter?	Tenure bands	Flat: 24% to 28% in every band
Do city, gender, age or internet type matter?	Churn rate per group	No, all within a few points of the average
Who are the highest-value customers, and which already left?	ORDER BY ... LIMIT 10	2 of the top 10 have churned; the highest-value churned account billed ₹141,219
Who is about to leave?	Multi-condition filter	53 active customers

The at-risk query, which feeds the dashboard's high-risk page:

sql
SELECT Customer_ID
FROM churn_customer
WHERE Satisfaction_Score < 4
  AND Number_of_Complaints > 3
  AND Last_Login_Days > 18
  AND Churn = 'No';

These 53 customers have paid ₹2.37M so far and bill ₹69,513 a month (about ₹0.83M a year). Losing all of them would take that much recurring revenue with it.

The SQL results match the Python and Power BI numbers (same 26.1% churn rate, same ₹235.4M, same 53 customers), which is how I checked that all three tools agree.

## Dashboard (Power BI)

Five pages, all built on one cleaned table:

Page	What it shows
Overview	KPI cards: total customers, churned customers, churn rate, total revenue, revenue lost, high-risk customers
Dashboard	One-screen summary: churn by complaints, contract, satisfaction and login activity; revenue by city and contract; risk split; top-10 customer table
Churn drivers	The four driver charts above, with written takeaways
Revenue	Revenue by city and contract type, plus the ten highest-value customers and whether they churned
High-risk customers	Donut of customers by risk category and the profile of the high-risk group

Risk list. An active customer is high-risk when satisfaction is below 4, complaints are above 3 and they have not logged in for more than 18 days (same rule as the SQL query above). That gives 53 customers who bill about ₹69,500 a month between them (roughly ₹0.83M a year). These are the people a retention team should call first.

Main DAX measures: churn_rate, total_customers, churn_customer, Total_revenue, revenue_lost, high_risk_customers, future revenue loss, plus calculated columns for risk category, complaint group, satisfaction group and login activity group.

## The data

The dataset is synthetic. I generated it myself (create_customer_churn_data.ipynb) so I could control the churn logic and plant realistic data-quality problems to clean. Customers get a base 5% churn probability that rises for monthly contracts, high complaints, low satisfaction and long inactivity.

That means I know what the true drivers are, and the analysis recovers exactly those four while correctly finding nothing in the noise columns. It also means the exact percentages above describe this dataset, not a real company. The method is what carries over to real data.

Columns (19): Customer_ID, Gender, Age, City, Tenure_Months, Contract_Type, Monthly_Charges, Total_Charges, Internet_Service, Tech_Support, Online_Security, Payment_Method, Number_of_Complaints, Satisfaction_Score, Last_Login_Days, Support_Tickets, Data_Usage_GB, Revenue_Per_User, Churn.

Data cleaning (20,200 rows in, 20,000 rows out)

### I injected the problems on purpose, then fixed each one:

Problem in raw data	Count	Fix
Duplicate customers	200	Dropped, keeping the first row per Customer_ID
Gender spelled male / MALE	397	Standardised to Male
YES vs Yes in Tech_Support	200	Standardised
Missing Age	296	Filled with the median (46)
Missing City	298	Labelled Unknown, not guessed
Missing Monthly_Charges	297	Rebuilt from Total_Charges ÷ Tenure_Months, which matched for every one of these rows
Monthly_Charges of 25,000 (about 12x the real maximum)	50	Treated as errors and rebuilt from Total_Charges ÷ Tenure_Months (verified for all 50)
Impossible ages (120)	50	Capped with an outlier rule
Negative Support_Tickets (-5)	30	Set to 0
6,600 blank Internet_Service values	6,600	See below

One catch worth mentioning: the 6,600 "missing" internet values were not missing. The raw file contains the text None (customer has no internet), and pandas reads that as a null. Filling it with the most common value would have quietly turned 6,544 no-internet customers into Fiber customers. I relabelled them No Internet instead.

Outliers in the remaining numeric columns were capped rather than deleted, so no customer rows were lost beyond the duplicates.

What I would recommend
Push monthly customers onto annual plans. Annual customers churn at 18% versus 33%, the largest and cheapest lever in the data.
Trigger outreach when satisfaction is 3 or lower. That is 30% of customers and about half of all churn.
Escalate at the fourth complaint, not the first. That is where churn jumps.
Send a win-back nudge after 20 days without a login.
Work the 53-customer list weekly. Small enough for one person to call.
Skip city-based or demographic targeting. There is no signal there.
Limits and next steps
"Revenue lost" is the lifetime billed amount (Total_Charges) of customers who churned. It is what they paid before leaving, not a forecast of future loss.
Revenue here is spread evenly across customers (the top 1% of customers bring in about 3% of revenue), so there is no "few big accounts" risk in this dataset.
Next: a churn prediction model (logistic regression or gradient boosting) to score every customer instead of using rule-based flags, and a cost-versus-benefit estimate for each retention action.
# Repository
## data/
   customer_churn_raw_20000.csv     # generated raw data (with planted issues)
   clean_churn_data.csv             # cleaned data used by Power BI
## notebooks/
  create_customer_churn_data.ipynb # synthetic data generator
  data_cleaning.ipynb              # EDA + cleaning
 ## sql/
    business_queries.sql             # table setup + 26 business queries (MySQL)
## dashboard/
   CHURN_CUSTOMER_DASHBOARD_2.pbix  # Power BI report
   README.md

### To run it:

Run the two notebooks in order (Python 3, pandas, numpy, matplotlib, seaborn).
In MySQL, create the churn_customer table, load clean_churn_data.csv with the commented setup block at the top of business_queries.sql, then run the queries.
Open the .pbix file in Power BI Desktop. If it asks for the data source, point it at your local clean_churn_data.csv.
Tools

Python (pandas, numpy, matplotlib, seaborn), Jupyter, MySQL (CTEs, CASE WHEN, aggregation, LOAD DATA), Power BI (DAX, data modelling).

Contact

GAURAV ,gauravgurjarpsp2004@gmail.com

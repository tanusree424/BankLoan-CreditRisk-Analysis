SHOW DATABASES;
USE bank_loan_db;
SELECT COUNT(*) AS total_loan FROM loan_analysis;
SELECT * FROM loan_analysis LIMIT 50;
SELECT * FROM customers LIMIT 50;
-- 1 .First validate that loan_analysis contbains one row per loan and valid default flags
SELECT COUNT(*) AS total_rows ,
COUNT(DISTINCT loan_id) AS unique_loans ,
SUM((CASE WHEN 
default_flag IS NULL OR default_flag
 NOT IN(0,1) THEN 1 ELSE 0 END )) AS inavlid_flags 
FROM loan_analysis;

-- 2. What is overall loan default rate ?
SELECT COUNT(*) AS total_loans,
SUM(default_flag) AS total_loan_default,
(COUNT(*) - SUM(default_flag)) AS non_defaulted_loan,
ROUND(AVG(default_flag) *100 ,2) AS default_rate
 FROM loan_analysis; 
-- 3. How much loan principle associated with defaulted loan ?
SELECT SUM(principal_inr) AS total_principle_amount ,
SUM(CASE WHEN default_flag=1 THEN principal_inr ELSE 0 END) AS deafulted_loan_principle,
SUM(CASE WHEN default_flag=1 THEN outstanding_principal_inr ELSE 0 END) AS deafulted_loan_outstanding
 FROM loan_analysis;
-- 4 . What is the distribution of Loan Status
SELECT loan_status ,  COUNT(*) AS total_loans, 
SUM(principal_inr) AS total_loans_amount ,
ROUND(SUM(outstanding_principal_inr),2) AS outstanding_loans_amount 
FROM  loan_analysis
GROUP BY loan_status ORDER BY total_loans_amount  DESC;

-- Phase 2: Customer Risk Analysis
-- 5. Which credit score segment having default rate ?
SELECT c.credit_score_band, COUNT(l.loan_id) AS total_loan ,
 COUNT(DISTINCT c.customer_id) AS total_customers , 
SUM(l.default_flag) AS defaulted_flag,
ROUND(AVG(l.default_flag) *100 ,2) AS defaulted_rate
FROM loan_analysis l LEFT JOIN customers c 
ON c.customer_id = l.customer_id 
GROUP BY c.credit_score_band 
ORDER BY defaulted_rate DESC;

-- 6. Which Income group is more likely default ?
SELECT c.income_band , SUM(l.default_flag) AS total_defaulted_loan,
SUM(l.principal_inr) AS total_loans_amount,
ROUND(AVG(l.default_flag)*100,2) AS defaulted_rate
 FROM loan_analysis l 
 LEFT JOIN customers c 
 ON l.customer_id = c.customer_id 
 GROUP BY c.income_band ORDER BY defaulted_rate DESC;

-- 7. Does employment type influence observed loan defaults?
SELECT c.employment_type , 
SUM(l.annual_income_inr) AS total_loan_default,
COUNT(DISTINCT l.loan_id) AS total_loans,
ROUND(AVG(default_flag)*100,2) AS default_rate
 FROM loan_analysis l 
 LEFT JOIN customers c 
 ON l.customer_id = c.customer_id 
 GROUP BY c.employment_type ORDER BY default_rate DESC;

-- 8.Does employment stability have a relationship with loan default?
SELECT c.employment_years_stability, 
COUNT(DISTINCT l.loan_id) AS total_num_of_loans,
SUM(l.default_flag) AS total_defaulted_loan,
ROUND(AVG(l.default_flag)*100 ,2) AS defaulted_rate
FROM loan_analysis l 
LEFT JOIN customers c 
ON l.customer_id=c.customer_id
GROUP BY c.employment_years_stability
ORDER BY defaulted_rate DESC;

-- Phase 3: Financial Risk Analysis
-- This is probably the most important phase of your project because you have already created several financial features using Python.
-- Q8. Does higher EMI burden correspond to higher default rates?
SELECT emi_burden_band , 
COUNT(DISTINCT loan_id) AS total_loans,
SUM(default_flag) AS defaulted_total_loans,
ROUND(AVG(emi_to_income_pct)*100,2) AS emi_burden_band_percentage,
ROUND(AVG(default_flag)*100,2) AS default_rate,
SUM(principal_inr) AS total_loans_amount
FROM loan_analysis 
GROUP BY emi_burden_band
 ORDER BY default_rate DESC;
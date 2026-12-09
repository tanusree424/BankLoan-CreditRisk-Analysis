SHOW DATABASES;
USE bank_loan_db;
SELECT COUNT(*) AS total_loan FROM loan_analysis;
SELECT * FROM loan_analysis LIMIT 50;
SELECT * FROM customers LIMIT 50;
SELECT * FROM applications LIMIT 50;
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

-- Q9. Does the loan-to-income ratio affect default rates?
WITH  loan_risk AS (
    SELECT loan_id , default_flag , 
    CASE WHEN loan_to_income_ratio IS NULL THEN "Unknown"
    WHEN loan_to_income_ratio < 0.5 
    THEN 'Low'
    WHEN  loan_to_income_ratio < 1 
    THEN 'Medium'
    WHEN  loan_to_income_ratio < 2 
    THEN 'High'
    ELSE 
    'Very High'
    END AS  loan_income_band
    FROM loan_analysis
)
SELECT loan_income_band , 
COUNT(*) AS total_loans, 
SUM(default_flag) AS total_defaulted_loan,
ROUND(AVG(default_flag)*100,2) AS default_rate
FROM loan_risk GROUP BY loan_income_band 
ORDER BY default_rate DESC;

-- Q10. Does existing debt burden increase default risk?
WITH debt_analysis AS (SELECT loan_id, default_flag ,
CASE WHEN debt_stock_to_income_ratio IS  NULL THEN  'Unknown'
WHEN debt_stock_to_income_ratio < 0.25 THEN 'low Debt'
WHEN debt_stock_to_income_ratio < 0.50 THEN 'Moderate Debt'
WHEN debt_stock_to_income_ratio < 1 THEN 'High Debt'
ELSE 'Very High Debt'
END AS Debt_band
FROM loan_analysis)
SELECT Debt_band , 
COUNT(DISTINCT loan_id) AS total_loans,
SUM(default_flag) AS total_defaulted_loans,
ROUND(AVG(default_flag)*100,2) AS default_rate
FROM debt_analysis GROUP BY Debt_band ORDER BY default_rate DESC;

-- Phase 4: Loan Characteristics Analysis
-- Q11. Which loan purpose has the highest default rate?
SELECT a.loan_purpose , 
 COUNT(DISTINCT l.loan_id) , 
 SUM(l.default_flag) AS total_defaulted_loan,
 ROUND(AVG(l.default_flag)*100 ,2) AS default_rate,
 SUM(l.principal_inr) AS total_loan_amount
  
 FROM loan_analysis l 
 LEFT JOIN applications a
 ON l.application_id = a.application_id 
 GROUP BY a.loan_purpose ORDER BY default_rate DESC; 

-- Q12. Which loan amount segment is riskier?
SELECT loan_segment , COUNT(*) AS total_loans ,
SUM(default_flag) AS total_defaulted_loan,
ROUND(AVG(default_flag)*100,2) AS  default_rate
FROM loan_analysis
GROUP BY loan_segment ORDER BY default_rate DESC;

-- Q.13 Does a longer loan term correspond to higher default rates?
SELECT term_months ,
SUM(default_flag) AS total_defaulted_loan,
ROUND(AVG(default_flag)*100,2) AS default_rate
FROM loan_analysis GROUP BY term_months ORDER BY term_months;

-- Q14. Do loans with unusually high or low interest rates default more frequently?
SELECT interest_rate_outlier_flag , default_flag,
SUM(default_flag) AS total_defaulted_loans,
ROUND(AVG(default_flag)*100,2) AS  default_rate
 FROM loan_analysis
  GROUP BY interest_rate_outlier_flag
  ORDER BY default_flag DESC;

-- Phase 5: Repayment Behavior Analysis
-- Q15. What is the relationship between late payments and loan default?

SELECT repayment_delinquency_band ,
COUNT(DISTINCT loan_id) AS total_loans,
 SUM(default_flag) AS total_loan_default_amount,
 ROUND(AVG(default_flag)*100 , 2) AS default_rate
  FROM loan_analysis GROUP BY repayment_delinquency_band
  ORDER BY default_rate DESC; 

-- How does collection performance differ between defaulted and non-defaulted loans?
SELECT default_flag ,
 COUNT(DISTINCT loan_id) AS total_loan_amount,
 SUM(total_scheduled_amount_inr) AS total_scheduled_amount,
 SUM(total_paid_amount) AS total_paid_amount,
 ROUND
 (SUM(total_paid_amount) *100.0 /
  NULLIF(SUM(total_scheduled_amount_inr),0))
  AS collection_ratio 
 FROM loan_analysis GROUP BY default_flag;


-- -- Phase 6: Advanced Combined Risk Analysis
-- Q17. Which combination of credit score and EMI burden has the highest default rate?

SELECT c.credit_score_band ,
l.emi_burden_band , COUNT(*) AS total_loan,
SUM(l.default_flag) AS total_defaulted_loan,
ROUND(AVG(l.default_flag)*100,2) AS default_rate
FROM loan_analysis l 
LEFT JOIN customers c ON l.customer_id = c.customer_id
GROUP BY c.credit_score_band, l.emi_burden_band
HAVING COUNT(*) >= 30 ORDER BY default_rate DESC;

-- Q18. How much riskier is each customer segment compared with the overall portfolio?
WITH overall_defaulted AS( SELECT AVG(default_flag)
 AS overall_default_loan 
 FROM loan_analysis),
segment_risk_analysis AS(SELECT c.credit_score_band ,
 default_flag , 
COUNT(DISTINCT loan_id) AS total_loans,
SUM(l.default_flag) AS segment_risk_defaulted_loan,
AVG(l.default_flag) AS segment_risk_default_loan_rate
 FROM loan_analysis l LEFT JOIN customers c ON l.customer_id =c.customer_id GROUP BY c.credit_score_band )

SELECT s.credit_score_band,  s.total_loans,
 s.segment_risk_defaulted_loan,

ROUND(s.segment_risk_default_loan_rate *100 ,2 ) AS segment_risk_default_percentage,
ROUND(o.overall_default_loan *100 ,2) AS overall_defaulted_percentage,
ROUND(s.segment_risk_default_loan_rate /
 NULLIF(o.overall_default_loan,0),2)
  AS risk_lift
  FROM segment_risk_analysis s
   CROSS JOIN overall_defaulted o  ORDER BY risk_lift DESC;

-- Q19. Total loan Applications
SELECT COUNT(DISTINCT application_id) 
AS total_loan_application  FROM applications;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT loan_id) AS unique_loans,
    SUM(scheduled_amount) AS scheduled_amount,
    SUM(total_paid_amount) AS collected_amount,
    ROUND(
        SUM(total_paid_amount) /
        NULLIF(SUM(total_scheduled_amount), 0) * 100,
        2
    ) AS collection_rate
FROM repayment_performance;
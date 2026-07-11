/*
# 1. Which organizations released the highest number of LLM models between 2020 and 2026?

**Purpose:** Identify the most active AI developers and compare product release strategies.

---

# 2. Which organizations have the highest average benchmark performance across all released models?

**Purpose:** Measure overall model quality and identify the strongest AI providers.

---

# 3. Which individual models achieved the highest average benchmark performance?

**Purpose:** Identify the industry's top-performing LLMs.

---

# 4. Which benchmark categories have the highest and lowest average scores?

**Purpose:** Understand which AI capabilities are strongest and which remain challenging.

---

# 5. How has average benchmark performance changed each year?

**Purpose:** Measure the industry's overall technological progress over time.

---

# 6. Which organizations improved their average benchmark performance the most between their first and latest released models?

**Purpose:** Identify companies making the fastest long-term progress.

---

# 7. Which model types (Chat, Base, Code, MoE, Reasoning, etc.) achieve the highest average benchmark performance?

**Purpose:** Compare the effectiveness of different model architectures.

---

# 8. Which benchmark types show the greatest variation in model performance?

**Purpose:** Identify benchmarks where competition among AI models is strongest.

---

# 9. Which organizations invest the most in model training?

**Purpose:** Compare estimated training expenditure across leading AI companies.

---

# 10. Which organizations achieve the highest benchmark performance despite relatively low training costs?

**Purpose:** Identify organizations developing high-performing models efficiently.

---

# 11. Which models offer the best benchmark performance for their API price?

**Purpose:** Identify the best value-for-money models for enterprise customers.

---

# 12. Which organizations charge the highest average API prices?

**Purpose:** Compare commercial pricing strategies across AI providers.

---

# 13. Which organizations train the largest models based on parameter count?

**Purpose:** Compare scaling strategies adopted by different AI companies.

---

# 14. Which models require the greatest GPU training hours?

**Purpose:** Identify the most computationally intensive AI models.

---

# 15. Which organizations produce the highest CO₂ emissions during model training?

**Purpose:** Compare the environmental impact of large-scale AI development.

---

# 16. Which modalities (Text, Multimodal, Text + Code) achieve the highest average benchmark performance?

**Purpose:** Evaluate whether multimodal models outperform traditional text-only models.

---

# 17. Which access types (Closed API, Open Weights, Research, Closed Internal) achieve the highest average benchmark performance?

**Purpose:** Compare the performance of proprietary and open-source AI models.

---

# 18. Which organizations release models with the largest average context windows?

**Purpose:** Compare long-context capabilities across AI providers.

---

# 19. Which release years saw the largest increase in the number of new AI models?

**Purpose:** Identify periods of accelerated industry growth and competition.

---

# 20. Which organizations combine high benchmark performance with affordable API pricing and relatively low training costs?

**Purpose:** Identify the most balanced AI providers for enterprise adoption based on capability, cost, and development efficiency.


*/


SELECT * FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`;

# 1. Which organizations released the highest number of LLM models between 2020 and 2026?

# **Purpose:** Identify the most active AI developers and compare product release strategies.

SELECT 	
	organization,
    count(DISTINCT  model_name) as llm_model_released
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY 	
	organization
ORDER BY 
	llm_model_released DESC;
---

# 2. Which organizations have the highest average benchmark performance across all released models?

# **Purpose:** Measure overall model quality and identify the strongest AI providers.

SELECT 	
	organization,
    ROUND(AVG(score_pct),2) as avg_score_pct,
    COUNT(DISTINCT  model_name) as llm_model_released
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY 	
	organization
ORDER BY 
	avg_score_pct DESC,
    llm_model_released DESC;
---

# 3. Which individual models achieved the highest average benchmark performance?

# **Purpose:** Identify the industry's top-performing LLMs.
SELECT 	
	model_name,
    ROUND(AVG(score_pct),2) as avg_score_pct,
    COUNT(DISTINCT benchmark) as benchmarks_tested
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY 	
	model_name
ORDER BY 
	avg_score_pct DESC 
LIMIT 10;
---

# 4. Which benchmark categories have the highest and lowest average scores?

# **Purpose:** Understand which AI capabilities are strongest and which remain challenging.

SELECT 	
	benchmark_type,
    ROUND(AVG(score_pct),2) as avg_score_pct,
    COUNT(DISTINCT  model_name) as llm_model_released
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY 	
	benchmark_type
ORDER BY 
	avg_score_pct DESC,
    llm_model_released DESC;
---

# 5. How has average benchmark performance changed each year?

# **Purpose:** Measure the industry's overall technological progress over time.

SELECT 	
	YEAR(release_date) as year,
    ROUND(AVG(score_pct),2) as avg_score_pct,
    COUNT(DISTINCT  model_name) as llm_model_released
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY 	
	year
ORDER BY 
	year ASC;

---

# 6. Which organizations improved their average benchmark performance the most between their first and latest released models?

# **Purpose:** Identify companies making the fastest long-term progress.

WITH llm_summary AS(
SELECT 	
	DISTINCT organization,
	YEAR(release_date) as year,
    ROUND(AVG(score_pct),2) as avg_score_pct,
    COUNT(DISTINCT  model_name) as llm_model_released
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY 
	organization,
	year
ORDER BY 
	organization,
	year)
, llm_year AS (
SELECT 
	DISTINCT organization,
    MIN(year) OVER (PARTITION BY organization) as start_year,
    first_value(avg_score_pct) OVER (PARTITION BY organization ORDER BY year ASC) as start_avg_score_pct ,
    MAX(year) OVER (PARTITION BY organization) as latest_year,
    first_value(avg_score_pct) OVER (PARTITION BY organization ORDER BY year DESC) as latest_avg_score_pct
FROM llm_summary
)
select *,	
		ROUND((latest_avg_score_pct-start_avg_score_pct)*100.0/start_avg_score_pct,2) as pct_difference
FROM llm_year
where start_year<latest_year
ORDER BY pct_difference desc
;
---

# 7. Which model types (Chat, Base, Code, MoE, Reasoning, etc.) achieve the highest average benchmark performance?

# **Purpose:** Compare the effectiveness of different model architectures.
SELECT model_type, ROUND(AVG(score_pct),2) as avg_score_pct, 
COUNT(DISTINCT model_name) as llm_model_released 
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
 GROUP BY model_type 
 ORDER BY avg_score_pct DESC, llm_model_released DESC;
---

# 8. Which benchmark types show the greatest variation in model performance?

# **Purpose:** Identify benchmarks where competition among AI models is strongest.
SELECT
    benchmark_type,
    ROUND(AVG(score_pct),2) AS avg_score_pct,
    ROUND(STDDEV(score_pct),2) AS performance_variation,
    COUNT(DISTINCT model_name) AS models_tested
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY benchmark_type
ORDER BY performance_variation DESC;
---

# 9. Which organizations invest the most in model training?

# **Purpose:** Compare estimated training expenditure across leading AI companies.
SELECT
    organization,
    ROUND(AVG(score_pct),2) AS avg_score_pct,
    ROUND(STDDEV(score_pct),2) AS performance_variation,
    COUNT(DISTINCT model_name) AS models_tested,
    ROUND(Sum(training_cost_usd_est),2) AS total_training_cost_usd_est 
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY organization
ORDER BY total_training_cost_usd_est DESC;
---

# 10. Which organizations achieve the highest benchmark performance despite relatively low training costs?

# **Purpose:** Identify organizations developing high-performing models efficiently.
SELECT
    organization,
    ROUND(AVG(score_pct),2) AS avg_score_pct,
    ROUND(STDDEV(score_pct),2) AS performance_variation,
    COUNT(DISTINCT model_name) AS models_tested,
    ROUND(AVG(training_cost_usd_est),2) AS avg_training_cost_usd_est
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY organization
HAVING
    AVG(score_pct) >
    (
        SELECT AVG(score_pct)
        FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
    )
AND
    AVG(training_cost_usd_est) <
    (
        SELECT AVG(training_cost_usd_est)
        FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
    )
ORDER BY avg_score_pct DESC;
---

# 11. Which models offer the best benchmark performance for their API price?

# **Purpose:** Identify the best value-for-money models for enterprise customers.
SELECT
    model_name,
    ROUND(AVG(score_pct),2) AS avg_score_pct,
    ROUND(STDDEV(score_pct),2) AS performance_variation,
    ROUND(Sum(training_cost_usd_est),2) AS total_training_cost_usd_est ,
    ROUND(Sum(blended_usd_per_1m_tokens),2) AS blended_usd_per_1m_tokens,
    ROUND(AVG(score_pct) / NULLIF(AVG(blended_usd_per_1m_tokens),0), 2) AS performance_per_dollar
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY model_name
ORDER BY performance_per_dollar DESC;
---

# 12. Which organizations charge the highest average API prices?

# **Purpose:** Compare commercial pricing strategies across AI providers.
SELECT
    organization,
    ROUND(AVG(blended_usd_per_1m_tokens),2) AS avg_api_price,
    ROUND(AVG(score_pct),2) AS avg_benchmark_score,
    COUNT(DISTINCT model_name) AS models_with_api_pricing
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
WHERE blended_usd_per_1m_tokens IS NOT NULL
  AND blended_usd_per_1m_tokens > 0
GROUP BY organization
ORDER BY avg_api_price DESC;
---

# 13. Which organizations train the largest models based on parameter count?

# **Purpose:** Compare scaling strategies adopted by different AI companies.
SELECT
    organization,
    ROUND(AVG(params_billions),2) AS avg_params_billions,
    ROUND(MAX(params_billions),2) AS largest_model,
    ROUND(AVG(score_pct),2) AS avg_score,
    COUNT(DISTINCT model_name) AS models
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY organization
ORDER BY avg_params_billions DESC;
---

# 14. Which models require the greatest GPU training hours?

# **Purpose:** Identify the most computationally intensive AI models.
SELECT
    model_name,
    organization,
    ROUND(AVG(gpu_hours_h100_equiv),0) AS gpu_training_hours,
    ROUND(AVG(params_billions),2) AS params_billions,
    ROUND(AVG(score_pct),2) AS avg_benchmark_score
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY
    model_name,
    organization
ORDER BY
    gpu_training_hours DESC;
---

# 15. Which organizations produce the highest CO₂ emissions during model training?

# **Purpose:** Compare the environmental impact of large-scale AI development.
SELECT
    organization,
    ROUND(AVG(co2_tons_est),2) AS avg_co2_tons,
    ROUND(AVG(gpu_hours_h100_equiv),0) AS avg_gpu_hours,
    ROUND(AVG(params_billions),2) AS avg_params_billions,
    ROUND(AVG(score_pct),2) AS avg_benchmark_score,
    COUNT(DISTINCT model_name) AS models_released
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY organization
ORDER BY avg_co2_tons DESC;
---

# 16. Which modalities (Text, Multimodal, Text + Code) achieve the highest average benchmark performance?

# **Purpose:** Evaluate whether multimodal models outperform traditional text-only models.
SELECT
    modality,
    ROUND(AVG(score_pct),2) AS avg_score_pct,
    ROUND(STDDEV(score_pct),2) AS performance_variation,
    ROUND(Sum(training_cost_usd_est),2) AS total_training_cost_usd_est ,
    ROUND(Sum(blended_usd_per_1m_tokens),2) AS blended_usd_per_1m_tokens,
    ROUND(AVG(score_pct) / NULLIF(AVG(blended_usd_per_1m_tokens),0), 2) AS performance_per_dollar
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY modality
ORDER BY avg_score_pct DESC;
---
---

# 17. Which access types (Closed API, Open Weights, Research, Closed Internal) achieve the highest average benchmark performance?

# **Purpose:** Compare the performance of proprietary and open-source AI models.
SELECT
    access_type,
    ROUND(AVG(score_pct),2) AS avg_benchmark_score,
    ROUND(STDDEV(score_pct),2) AS performance_variation,
    COUNT(DISTINCT model_name) AS total_models,
    ROUND(AVG(params_billions),2) AS avg_parameters_billions,
    ROUND(AVG(gpu_hours_h100_equiv),0) AS avg_gpu_training_hours
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY access_type
ORDER BY avg_benchmark_score DESC;
---

# 18. Which organizations release models with the largest average context windows?

# **Purpose:** Compare long-context capabilities across AI providers.
SELECT
    organization,
    ROUND(AVG(context_window_k_tokens),2) AS avg_context_window_k_tokens,
    MAX(context_window_k_tokens) AS max_context_window_k_tokens,
    ROUND(AVG(score_pct),2) AS avg_score_pct,
    ROUND(STDDEV(score_pct),2) AS performance_variation,
    COUNT(DISTINCT model_name) AS models_tested
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY organization
ORDER BY avg_context_window_k_tokens DESC;
---

# 19. Which release years saw the largest increase in the number of new AI models?

# **Purpose:** Identify periods of accelerated industry growth and competition.
with year_inc as(SELECT 	
	YEAR(release_date) as year,
    ROUND(AVG(score_pct),2) as avg_score_pct,
    COUNT(DISTINCT  model_name) as llm_model_released
FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
GROUP BY year
ORDER BY year ASC)
select * ,
round((llm_model_released-LAG(llm_model_released) OVER(Order by year asc))*100.0/
LAG(llm_model_released) OVER(Order by year asc),2) as pct_change
from year_inc
order by pct_change desc; 
---

# 20. Which organizations combine high benchmark performance with affordable API pricing and relatively low training costs?

# **Purpose:** Identify the most balanced AI providers for enterprise adoption based on capability, cost, and development efficiency.
WITH org_metrics AS (
    SELECT
        organization,
        COUNT(DISTINCT model_name) AS total_models,
        ROUND(AVG(score_pct),2) AS avg_benchmark_score,
        ROUND(AVG(blended_usd_per_1m_tokens),2) AS avg_api_price,
        ROUND(AVG(training_cost_usd_est),0) AS avg_training_cost_usd
    FROM `llm benchmarks 2020–2026`.`llm benchmarks 2020–2026`
    WHERE blended_usd_per_1m_tokens IS NOT NULL
      AND blended_usd_per_1m_tokens > 0
    GROUP BY organization
    HAVING COUNT(DISTINCT model_name) >= 2
)

SELECT
    organization,
    total_models,
    avg_benchmark_score,
    avg_api_price,
    avg_training_cost_usd,

    DENSE_RANK() OVER (
        ORDER BY avg_benchmark_score DESC
    ) AS performance_rank,

    DENSE_RANK() OVER (
        ORDER BY avg_api_price ASC
    ) AS pricing_rank,

    DENSE_RANK() OVER (
        ORDER BY avg_training_cost_usd ASC
    ) AS training_cost_rank,

    (
        DENSE_RANK() OVER (ORDER BY avg_benchmark_score DESC) +
        DENSE_RANK() OVER (ORDER BY avg_api_price ASC) +
        DENSE_RANK() OVER (ORDER BY avg_training_cost_usd ASC)
    ) AS overall_rank

FROM org_metrics

ORDER BY
    overall_rank,
    avg_benchmark_score DESC;



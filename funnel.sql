-- Sales Funnel Analysis

SELECT *
FROM user_events1


-- Define Sales funnel and different stages

With funnel_stages AS (
  
  SELECT 
  COUNT(DISTINCT CASE WHEN event_type = 'page_view' THEN user_id END) AS stage_1_views,
  COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END) AS stage_2_cart,
  COUNT(DISTINCT CASE WHEN event_type = 'checkout_start' THEN user_id END) AS stage_3_checkout,
  COUNT(DISTINCT CASE WHEN event_type = 'payment_info' THEN user_id END) AS stage_4_payment,
  COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) AS stage_5_purchase
  
  FROM user_events1
 )
 
--  SELECT * from funnel_stages

-- Find the conversion rates through the funnel 

 SELECT stage_1_views, 
		stage_2_cart, 
        ROUND(stage_2_cart * 100 / stage_1_views) aS view_cart_rate,
        
        stage_3_checkout,
        ROUND(stage_3_checkout * 100 / stage_2_cart) AS cart_checkout_rate,
        
        stage_4_payment,
        ROUND(stage_4_payment * 100 / stage_3_checkout) AS checkout_payment_rate,
        
        stage_5_purchase,
        ROUND(stage_5_purchase * 100 / stage_4_payment) AS payment_purchase_rate 

 FROM funnel_stages
 
 -- insights 
 -- 31% view to cart conversion rate is very low so customers are viewing the website but not advancing to the cart
 -- 91% payment to purchase looks very good 
 -------------------------------------------------------------------------------------------------------------------
 
 -- funnel for marketing channels / traffic source
 -- finding insights about where people are coming from to view our website
 
WITH source_funnel AS (
   SELECT
   traffic_source,
   COUNT(DISTINCT CASE WHEN event_type = 'page_view' THEN user_id END) AS carts,
   COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END) AS views,
   COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) AS purchases
  
  FROM user_events1
  GROUP BY traffic_source
 )
 
 -- SELECT * from source_funnel
 
  SELECT 
  	traffic_source,
    views,
    carts,
    purchases,
    ROUND(carts * 100 / views) AS carts_conversion_rate,
    ROUND(purchases * 100 / views) AS purchases_conversion_rate,
    ROUND(purchases * 100 / carts) AS cart_to_purchase_rate
    
  FROM source_funnel
  ORDER BY purchases DESC
  
  -- Insights:
  -- Social media is bringing in a decent amount of views but it is not really leading to purchases 
  -- Email is bringing in a decent amount of views and also converting those views to purchases 
  ----------------------------------------------------------------------------------------------------
  
  
 -- revenue funnel analysis 
 
 wITH funnel_revenue AS (
   SELECT
   COUNT(DISTINCT CASE WHEN event_type = 'page_view' THEN user_id END) AS total_visitors,
   COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END) AS total_buyers,
   SUM(DISTINCT CASE WHEN event_type = 'purchase' THEN amount END) AS total_revenue,
   COUnt(DISTINCT CASE WHEN event_type = 'purchase' THEN 1 END) AS total_orders
  
  FROM user_events1
 )
 
  SELECT 
  	total_buyers,
    total_buyers,
    total_revenue,
    total_orders,
    total_revenue / total_orders AS average_order_value,
    total_revenue / total_buyers AS rev_per_buyer,
    total_revenue / total_buyers AS rev_per_visitor
   
  FROM funnel_revenue

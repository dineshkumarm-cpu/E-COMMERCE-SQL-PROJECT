Olist E-Commerce SQL Project 

Introduction

The Olist dataset represents a real-world Brazilian e-commerce platform, capturing end-to-end transactional data across customers, orders, products, sellers, and payments. This analysis focuses on uncovering revenue drivers, customer value distribution, operational inefficiencies, and regional performance patterns to support strategic, data-driven business decisions.

Tables Explored:

This analysis integrates multiple relational tables:

olist_orders – Core transactional table capturing order lifecycle and status
olist_order_items – Granular item-level data including pricing and seller mapping
olist_products – Product categorization for performance analysis
olist_customers – Customer geographic segmentation (city/state)
olist_order_payments – Payment behavior and transaction values
olist_sellers – Seller-level operational data.

1. Category Performance

The dvds_blu_ray category (67 orders, 2.99% return rate) demonstrates stable demand with minimal return risk, indicating strong customer satisfaction and making it a reliable category for consistent revenue contribution.

2. Revenue Concentration

São Paulo generates ₹1.91M in revenue, significantly exceeding other cities, indicating a heavy geographic revenue concentration and highlighting the need to both optimize this key market and diversify growth across other regions.

3. Customer Value Distribution

The top 10 customers generate disproportionately high lifetime value (up to ₹13,440), revealing a highly skewed revenue distribution where a small customer segment drives significant revenue, emphasizing the importance of retention and personalized engagement strategies.

4. Operational Efficiency

Certain sellers exhibit extremely high delivery times (up to 190 days), indicating severe inefficiencies in logistics and fulfillment, which can lead to customer dissatisfaction, increased cancellations, and long-term brand impact.

5. Revenue Volatility & Seasonality

Revenue trends show sharp spikes in November (+52.10%) and January (+27.71%), followed by fluctuations and a drastic drop in September (-99.98%), indicating strong seasonal demand patterns combined with a potential data anomaly requiring validation.

6. Payment Behavior

Credit cards dominate among high-value customers (23,648 transactions), indicating a strong preference for credit-based purchasing, which presents opportunities for financial partnerships, EMI offerings, and targeted promotional strategies.

7. Regional Performance Risk

Cities such as governador valadares (4.26%), caieiras (3.92%), and campo velho (3.54%) exhibit the highest return rates, signaling localized operational or delivery challenges that could negatively impact customer satisfaction and retention.

CONCLUSION:
The analysis shows that most revenue comes from a few key cities like São Paulo and a small group of high-value customers, while most product categories perform well with low returns. However, delivery delays and high return rates in some cities indicate operational issues that can affect customer satisfaction. To grow further, the business should improve delivery performance, retain high-value customers, and expand sales beyond major cities.

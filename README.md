This project involves the end-to-end database lifecycle of the Kaggle SuperStore Sales dataset. The primary goal was to move from a flat-file 1NF structure to a fully optimized 3NF relational schema to improve data integrity and query performance.  

Technical Highlights:

Database Normalization: Decomposed a 21-column flat table into four relational tables: Customers, Products, Locations, and Orders.  

Data Integrity: Implemented Primary Keys, Foreign Keys, and IDENTITY columns to ensure referential integrity across 51,290 records. 
 
Analytical Queries: Utilized INNER/LEFT JOINs, subqueries, and GROUP BY aggregations to perform deep-dive analysis on regional profitability and loss-making sub-categories.  

Optimization: Created reusable SQL Views (vw_ProfitableOrders, vw_LossOrders, vw_YearlySummary) for streamlined reporting.  

Key Business Insights:

Identified that 24% of all orders result in financial losses, primarily driven by high discounts (above 50%).  
Discovered that Technology is the most profitable category, while Furniture experiences the highest losses due to shipping costs.  

Tech Stack:
DBMS: Microsoft SQL Server 2025.  
Interface: SQL Server Management Studio (SSMS).

SELECT 
    --  basic identifiers
    user_id,
    created_date,
    
    -- date fields — mostly here so we can group by day/month/year in Looker Studio
    -- (Used for grouping in BI tools like Looker Studio)
    DATE(created_date) AS transaction_date, -- drop the time part so daily grouping works
    FORMAT_TIMESTAMP('%B', created_date) AS month, --  'January'
    FORMAT_TIMESTAMP('%Y', created_date) AS year, --  '2019'
    FORMAT_TIMESTAMP('%B %Y', created_date) AS month_yr, --  'January 2019'
    
    -- transaction info
    transaction_id,
    transactions_type,
    transactions_currency,
    amount_usd,
    
     -- how many txns this user made that day. note: this does NOT collapse rows,
    -- so if a user made 3 txns today, all 3 rows still show up with '3' in this column
    COUNT(transaction_id) OVER (PARTITION BY user_id, DATE(created_date)) AS daily_transaction_count,
    
   -- merchant info
    ea_cardholderpresence,
    ea_merchant_mcc,
    ea_merchant_city,
    
     -- source data has 'ROM' for Romania which isn't a valid ISO code (should be 'ROU')
    -- flagged it to the data team, they said just patch it here for now
    CASE 
        WHEN ea_merchant_country = 'ROM' THEN 'ROU' 
        ELSE ea_merchant_country 
    END AS ea_merchant_country,
    
    -- transaction state stuff
    direction, -- inflow or outflow
    transactions_state, -- completed, declined, pending, etc

FROM `neo-bank-project-509212.raw_data.transactions`

 -- filter out the "dust" — test txns and tiny amounts that mess with the numbers
WHERE amount_usd > 0.01

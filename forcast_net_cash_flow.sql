SELECT 
    --  Identifiers
    user_id,
    
    -- cast to DATE so Looker Studio plots it properly on the time axis
    -- (source is DATETIME with hours/minutes, which breaks the timeseries)
    DATE(activity_month) AS activity_date, 
    
    -- keep it to 2 decimals so the dashboard stays readable
    ROUND(net_cash_flow, 2) AS forecasted_net_cash_flow

FROM `neo-bank-project-509212.mart.mart_net_cash_flow_forecast`

-- restricts the dataset to a specific 3-year window (2018 to 2020) 
-- anything past that is incomplete and throws off the forecast
WHERE DATE(activity_month) BETWEEN DATE('2018-01-01') AND DATE('2020-12-31')

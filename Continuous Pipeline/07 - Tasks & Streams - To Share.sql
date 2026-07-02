-- Prequisite - select Snowflake role, database, and schema  

-- Setup 

    -- Create source table
        CREATE OR REPLACE TABLE APPLIED_PRODUCT_PSA (
            PRODUCT_ID INT,
            PRODUCT_NAME VARCHAR,
            PRODUCT_TYPE_ID INT,
            EFFECTIVE_DATE DATE
            );

    -- Create stream over table (Append only stream) 
        CREATE OR REPLACE STREAM strm_staged_rows ON TABLE APPLIED_PRODUCT_PSA APPEND_ONLY = TRUE;
        
        INSERT INTO APPLIED_PRODUCT_PSA (PRODUCT_ID, PRODUCT_NAME, PRODUCT_TYPE_ID, EFFECTIVE_DATE) VALUES
            (1, 'Basic Auto Coverage', 1, '2024-01-01'),
            (2, 'Premium Homeowners Plan', 2, '2024-02-15'),
            (3, 'Term Life 20-Year', 3, '2024-03-01'),
            (4, 'Family Health Plus', 4, '2024-01-15'),
            (5, 'Short-Term Disability', 5, '2024-04-01'),
            (6, 'General Liability Standard', 6, '2024-05-01'),
            (7, 'Annual Travel Protection', 7, '2024-06-01'),
            (8, 'Small Business Package', 9, '2024-07-01');
            
        SELECT *
        FROM APPLIED_PRODUCT_PSA;
        
        SELECT SYSTEM$STREAM_HAS_DATA('strm_staged_rows');
    
        SELECT *
        FROM strm_staged_rows;
        
        SHOW STREAMS;

    -- Add another row to the source table, and check the stream
        INSERT INTO APPLIED_PRODUCT_PSA (PRODUCT_ID, PRODUCT_NAME, PRODUCT_TYPE_ID, EFFECTIVE_DATE) VALUES
            (9, 'Residential Flood Shield', 10, '2024-08-01');
    
        SELECT *
        FROM strm_staged_rows;

        
    -- Create test Target table 
        CREATE OR REPLACE TABLE SILVER.PRODUCT (
            PRODUCT_ID INT,
            PRODUCT_NAME VARCHAR,
            PRODUCT_TYPE_ID INT,
            EFFECTIVE_DATE DATE,
            LOADED_AT TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
        );


-- don’t use compute resources until the event is triggered
-- DROP TASK IF EXISTS task_process_staged_AS400_products 

    CREATE OR REPLACE TASK task_process_staged_AS400_products
        TARGET_COMPLETION_INTERVAL = '1 MINUTES'  -- minumum 10 seconds
        WHEN SYSTEM$STREAM_HAS_DATA('strm_staged_rows')
    AS
        INSERT INTO SILVER.PRODUCT
            (PRODUCT_ID,
                PRODUCT_NAME,
                PRODUCT_TYPE_ID,
                EFFECTIVE_DATE)
        SELECT PRODUCT_ID,
                PRODUCT_NAME,
                PRODUCT_TYPE_ID,
                EFFECTIVE_DATE
        FROM strm_staged_rows R ;

    SHOW TASKS;
   
 -- Activate the task
    ALTER TASK task_process_staged_AS400_products RESUME;

 -- check for new records in the silver table (may be a slight lag)
    SELECT *
    FROM SILVER.PRODUCT;

-- Check Task history
    SELECT NAME, STATE, SCHEDULED_TIME, COMPLETED_TIME, ERROR_MESSAGE
    FROM TABLE(DEV.INFORMATION_SCHEMA.TASK_HISTORY(TASK_NAME => 'task_process_staged_AS400_products'))
    ORDER BY SCHEDULED_TIME DESC;

-- Stop & drop task 
    ALTER TASK task_process_staged_AS400_products SUSPEND ;
    SHOW TASKS;

    DROP TASK task_process_staged_AS400_products;
    
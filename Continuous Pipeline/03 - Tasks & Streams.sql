
-- Setup 
    USE SCHEMA DEV.PUBLIC;
    CREATE SCHEMA IF NOT EXISTS BRONZE;
    CREATE SCHEMA IF NOT EXISTS SILVER;
    
    
    CREATE OR REPLACE TABLE BRONZE.APPLIED_PRODUCT_PSA (
        PRODUCT_ID INT,
        PRODUCT_NAME VARCHAR,
        PRODUCT_TYPE_ID INT,
        EFFECTIVE_DATE DATE
        );
    
    CREATE OR REPLACE STREAM BRONZE.strm_staged_rows ON TABLE BRONZE.APPLIED_PRODUCT_PSA APPEND_ONLY = TRUE;
    
    INSERT INTO BRONZE.APPLIED_PRODUCT_PSA (PRODUCT_ID, PRODUCT_NAME, PRODUCT_TYPE_ID, EFFECTIVE_DATE) VALUES
        (1, 'Basic Auto Coverage', 1, '2024-01-01'),
        (2, 'Premium Homeowners Plan', 2, '2024-02-15'),
        (3, 'Term Life 20-Year', 3, '2024-03-01'),
        (4, 'Family Health Plus', 4, '2024-01-15'),
        (5, 'Short-Term Disability', 5, '2024-04-01'),
        (6, 'General Liability Standard', 6, '2024-05-01'),
        (7, 'Annual Travel Protection', 7, '2024-06-01'),
        (8, 'Small Business Package', 9, '2024-07-01'),
        (9, 'Residential Flood Shield', 10, '2024-08-01');
    
    SELECT *
    FROM BRONZE.APPLIED_PRODUCT_PSA;
    
    SELECT SYSTEM$STREAM_HAS_DATA('BRONZE.strm_staged_rows');
    
    SELECT *
    FROM BRONZE.strm_staged_rows;
    
    SHOW STREAMS;


-- Target table 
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
        WHEN SYSTEM$STREAM_HAS_DATA('BRONZE.strm_staged_rows')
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
        FROM BRONZE.strm_staged_rows R ;
    
    ALTER TASK task_process_staged_AS400_products RESUME;
    
    SELECT *
    FROM SILVER.PRODUCT;
    
    SELECT NAME, STATE, SCHEDULED_TIME, COMPLETED_TIME, ERROR_MESSAGE
    FROM TABLE(DEV.INFORMATION_SCHEMA.TASK_HISTORY(TASK_NAME => 'task_process_staged_AS400_products'))
    ORDER BY SCHEDULED_TIME DESC;

    
    /*
    INSERT INTO BRONZE.APPLIED_PRODUCT_PSA (PRODUCT_ID, PRODUCT_NAME, PRODUCT_TYPE_ID, EFFECTIVE_DATE) VALUES
    (12, 'Approved Retirement Fund (ARF)', 1, '2026-01-01');
    -- DELETE FROM BRONZE.APPLIED_PRODUCT_PSA WHERE PRODUCT_ID = 12; 
    */
    


-- ============================================
-- DML Examples: Task + Stream patterns
-- ============================================

    /*
    -- 1. INSERT only (append new rows to silver)
    CREATE OR REPLACE TASK task_insert_new
        WAREHOUSE = COMPUTE_WH
        SCHEDULE = '5 MINUTE'
        WHEN SYSTEM$STREAM_HAS_DATA('strm_staged_rows')
    AS
        INSERT INTO silver_status_types (ID, StatusNameId, StatusNameDescr, CreatedDate, loaded_at)
        SELECT ID, StatusNameId, StatusNameDescr, CreatedDate, CURRENT_TIMESTAMP()
        FROM strm_staged_rows
        WHERE METADATA$ACTION = 'INSERT';
    
    -- 2. MERGE / UPSERT (insert new, update existing)
    CREATE OR REPLACE TASK task_merge_upsert
        WAREHOUSE = COMPUTE_WH
        SCHEDULE = '5 MINUTE'
        WHEN SYSTEM$STREAM_HAS_DATA('strm_staged_rows')
    AS
        MERGE INTO silver_status_types tgt
        USING (
            SELECT * FROM strm_staged_rows
            WHERE METADATA$ACTION = 'INSERT' AND METADATA$ISUPDATE = FALSE
               OR METADATA$ACTION = 'INSERT' AND METADATA$ISUPDATE = TRUE
        ) src
        ON tgt.ID = src.ID
        WHEN MATCHED THEN UPDATE SET
            tgt.StatusNameDescr = src.StatusNameDescr,
            tgt.CreatedDate = src.CreatedDate,
            tgt.updated_at = CURRENT_TIMESTAMP()
        WHEN NOT MATCHED THEN INSERT (ID, StatusNameId, StatusNameDescr, CreatedDate, loaded_at)
            VALUES (src.ID, src.StatusNameId, src.StatusNameDescr, src.CreatedDate, CURRENT_TIMESTAMP());
    */
    -- 3. DELETE handling
    /*
    CREATE OR REPLACE TASK task_handle_deletes
        WAREHOUSE = COMPUTE_WH
        SCHEDULE = '5 MINUTE'
        WHEN SYSTEM$STREAM_HAS_DATA('strm_staged_rows')
    AS
        DELETE FROM silver_status_types
        WHERE ID IN (
            SELECT ID FROM strm_staged_rows
            WHERE METADATA$ACTION = 'DELETE' AND METADATA$ISUPDATE = FALSE
        );
    
    */
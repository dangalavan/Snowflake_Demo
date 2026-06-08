USE SCHEMA DEV.PUBLIC;

CREATE OR REPLACE TABLE CUSTOMER_P
    (
    ID                  INT
    ,CustomerName       STRING 
    ,CustomerAddress    STRING 
    ,DOB                DATE 
    ,SOURCE_FILENAME    STRING 
    ,FILE_ROW_NUMBER    NUMBER 
    ,LOAD_SCAN_TIME     DATETIME 
    )

CREATE OR REPLACE FILE FORMAT CSV_TXT_FORMAT
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    NULL_IF = ('NULL', 'null', '')
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    DATE_FORMAT = 'DD/MM/YYYY'
    ;


CREATE OR REPLACE FILE FORMAT CSV_TXT_FORMAT_HDR
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    PARSE_HEADER = TRUE
    NULL_IF = ('NULL', 'null', '')
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    DATE_FORMAT = 'DD/MM/YYYY'
    ;


-- 
LIST @MY_AZURE_STAGE/AS400/ PATTERN = 'Customer[^/]*';

--  Notification Integration reusable across pipes.
CREATE NOTIFICATION INTEGRATION INT_SNOWPIPE_AUTO
  ENABLED = true
  TYPE = QUEUE
  NOTIFICATION_PROVIDER = AZURE_STORAGE_QUEUE
  AZURE_STORAGE_QUEUE_PRIMARY_URI = 'https://stc1dev.queue.core.windows.net/storage-queue-snowpipe'
  AZURE_TENANT_ID = 'f85d4c95-86b4-4724-abcd-a58e250ac073';

DESC NOTIFICATION INTEGRATION INT_SNOWPIPE_DEMO;
-- AZURE_MULTI_TENANT_APP_NAME: onpzcxsnowflakepacint_1780316964275

-- Create pipe 
CREATE OR REPLACE PIPE PIPE_DEMO_AUTO
   AUTO_INGEST = TRUE   
   INTEGRATION = INT_SNOWPIPE_DEMO
  COMMENT = 'Demo Pipe - Auto ingest' 
  AS 
    COPY INTO CUSTOMER_P (ID ,CustomerName, CustomerAddress, DOB, SOURCE_FILENAME, FILE_ROW_NUMBER, LOAD_SCAN_TIME)
    FROM (
           SELECT T.$1::STRING
                , T.$2::STRING
                , T.$3::STRING
                , T.$4::STRING,
                   METADATA$FILENAME::STRING,
                   METADATA$FILE_ROW_NUMBER::NUMBER,
                   METADATA$START_SCAN_TIME::DATETIME
            FROM @MY_AZURE_STAGE/AS400/ (FILE_FORMAT => 'CSV_TXT_FORMAT', PATTERN => 'Customer[^/]*') T
          
    );

SELECT SYSTEM$PIPE_STATUS('PIPE_DEMO_AUTO');

ALTER PIPE PIPE_DEMO_AUTO REFRESH; -- Last 7 days

SELECT *
FROM TABLE(INFORMATION_SCHEMA.PIPE_USAGE_HISTORY(
    DATE_RANGE_START => DATEADD(DAY, -14, CURRENT_TIMESTAMP()),
    DATE_RANGE_END => CURRENT_TIMESTAMP()
));


/*
    SELECT t.$1::STRING, t.$2::STRING, t.$3::STRING, t.$4::STRING,
           METADATA$FILENAME::STRING,
           METADATA$FILE_ROW_NUMBER::NUMBER,
           METADATA$START_SCAN_TIME::DATETIME
    FROM @MY_AZURE_STAGE/AS400/ (FILE_FORMAT => 'CSV_TXT_FORMAT', PATTERN => 'Customer[^/]*') t
*/


-- Load details (failure loads captured here)
-- files already processed : silently skipped.
    SELECT *
    FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
        TABLE_NAME => 'CUSTOMER_P',
        START_TIME => DATEADD(HOUR, -300, CURRENT_TIMESTAMP())
    )) 
    ORDER BY LAST_LOAD_TIME DESC;


-- TRUNCATE TABLE CUSTOMER_P;
    SELECT *
    FROM CUSTOMER_P;


/* 
    Reload options:

    - COPY INTO with FORCE = TRUE
    - Modify the file path/name so Snowpipe treats it as a new file
    - ALTER PIPE .. REFRESH ( scans for files missed in the last 7 days, i.e. not already-loaded )
    - Once the load metadata expires (14 days), Snowpipe still won't reload the file automatically. (auto-ingest triggered by Blob Storage event notification --> no new event, no new load 
    - Files modified and staged again within 14 days - ignored
    - Files modified and staged again after 14 days - reloaded
    
*/
-------------------------------------------------------------------
-- Create alert to monitor Snowpipe COPY_HISTORY for errors 

CREATE OR REPLACE NOTIFICATION INTEGRATION Snowpipe_email_integration
    TYPE = EMAIL
    ENABLED = TRUE;

        
CREATE OR REPLACE ALERT alert_snowpipe_load_failures
    WAREHOUSE = COMPUTE_WH
    SCHEDULE = '60 MINUTE'
    IF (EXISTS (
        SELECT 1
        FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
            TABLE_NAME => 'STATUS_TYPES_PIPED',
            START_TIME => DATEADD(DAY, -1, CURRENT_TIMESTAMP())
        ))
        WHERE UPPER(STATUS) = 'LOAD FAILED'
    ))
    THEN
        CALL SYSTEM$SEND_EMAIL(
            'Snowpipe_email_integration',
            'dan@galavan.com',
            'Snowpipe Load Failures Detected',
            'One or more Snowpipe loads have failed in the last 24 hours. Check COPY_HISTORY for details.'
        );

ALTER ALERT alert_snowpipe_load_failures RESUME;



EXECUTE ALERT alert_snowpipe_load_failures;

ALTER ALERT alert_snowpipe_load_failures SUSPEND;

SELECT *
FROM TABLE(INFORMATION_SCHEMA.ALERT_HISTORY(
    ALERT_NAME => 'alert_snowpipe_load_failures',
    SCHEDULED_TIME_RANGE_START => DATEADD(DAY, -1, CURRENT_TIMESTAMP())
))
ORDER BY SCHEDULED_TIME DESC;

SHOW ALERTS;


SELECT DATEADD(DAY, -15, '2026-06-01'::DATE);

-------------------------------------------------------------------------------------


/* COPY INTO will load the same files again */
    LIST @MY_AZURE_STAGE/AS400/ PATTERN = 'Customer[^/]*';
    
    COPY INTO CUSTOMER_P (ID, CustomerName, CustomerAddress, DOB, SOURCE_FILENAME, FILE_ROW_NUMBER, LOAD_SCAN_TIME)
    FROM (
        SELECT T.$1::STRING
             , T.$2::STRING
             , T.$3::STRING
             , T.$4::STRING
             , METADATA$FILENAME::STRING
             , METADATA$FILE_ROW_NUMBER::NUMBER
             , METADATA$START_SCAN_TIME::DATETIME
        FROM @MY_AZURE_STAGE/AS400/ (FILE_FORMAT => 'CSV_TXT_FORMAT') T
    )
    FILES = ('CustomerD01_01.csv', 'CustomerD02_02.csv');


----------------------------------------------------------
-- Validate pipe
----------------------------------------------------------
    -- Error message, filename, error record 
    select * from table(validate_pipe_load(
      pipe_name=>'DEV.PUBLIC.PIPE_DEMO_AUTO',
      start_time=>dateadd(hour, -1, current_timestamp())));


------------------------------------
--  COPY INTO
------------------------------------
    SELECT *
    FROM CUSTOMER_P;

    COPY INTO CUSTOMER_P (ID 
                        ,CustomerName
                        , CustomerAddress
                        , DOB
                        , SOURCE_FILENAME
                        , FILE_ROW_NUMBER
                        , LOAD_SCAN_TIME)
    FROM (
           SELECT T.$1::STRING
                , T.$2::STRING
                , T.$3::STRING
                , T.$4::STRING,
                   METADATA$FILENAME::STRING,
                   METADATA$FILE_ROW_NUMBER::NUMBER,
                   METADATA$START_SCAN_TIME::DATETIME
            FROM @MY_AZURE_STAGE/AS400/ (FILE_FORMAT => 'CSV_TXT_FORMAT'
                                    , PATTERN => 'Customer[^/]*'
                                    ) T
            )
    FILES = ('CustomerD08 - DQ issue_.csv'),
    --FILES = ('CustomerD08.csv', 'CustomerD09.csv'), 
    ON_ERROR = CONTINUE;

-- VALIDATION_MODE = 'RETURN_ALL_ERRORS';
    -- ID,Customer Name,Customer Address, DOB

    -- 
        COPY INTO CUSTOMER_P
        FROM @MY_AZURE_STAGE/AS400/ 
        FILE_FORMAT = 'CSV_TXT_FORMAT'
        PATTERN = 'Customer[^/]*'
        VALIDATION_MODE = 'RETURN_ALL_ERRORS';

    -- 
        COPY INTO CUSTOMER_P
        FROM @MY_AZURE_STAGE/AS400/ 
        FILE_FORMAT = 'CSV_TXT_FORMAT'
        PATTERN = 'Customer[^/]*'
        -- ABORT_STATEMENT Stop the load operation if any error is found in a data file
     --   ON_ERROR = CONTINUE
--        ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE  -- to pick up with VALIDATE
        ;

        SELECT * 
        FROM TABLE(VALIDATE(CUSTOMER_P, JOB_ID => '_last'))  --  the last load executed during the 
    --WHERE "file" LIKE '%CustomerD08%';  

    SELECT *
    FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
        TABLE_NAME => 'CUSTOMER_P',
        START_TIME => DATEADD(HOUR, -300, CURRENT_TIMESTAMP())
    )) 
    ORDER BY LAST_LOAD_TIME DESC;


    -- Snowpipe ingestion not recored in Load History
    SELECT *
    FROM INFORMATION_SCHEMA.LOAD_HISTORY
    WHERE TABLE_NAME = 'CUSTOMER_P';
    
    TRUNCATE TABLE DEV.PUBLIC.CUSTOMER_P; 


-------------------------------------------
-- V2
--------------------------------------------

--    CREATE OR REPLACE TABLE  COPY_ERRORS (
    CREATE TABLE IF NOT EXISTS COPY_ERRORS (
        ERROR           STRING
        ,FILE           STRING
        ,LINE           NUMBER
        ,CHARACTER      NUMBER
        ,BYTE_OFFSET    NUMBER
        ,CATEGORY       STRING
        ,CODE           NUMBER
        ,SQL_STATE      STRING
        ,COLUMN_NAME    STRING
        ,ROW_NUMBER     NUMBER
        ,ROW_START_LINE NUMBER 
        ,REJECTED_RECORD STRING 
        ,TIMESTAMP_TS   DATETIME
        ,BATCH_ID       INT
);

    -- CSV columns are mapped positionally — $1 goes to the first table column
    

    SET my_timestamp = CURRENT_TIMESTAMP();
    SET BATCH_ID = 1; 

    COPY INTO CUSTOMER_P
    FROM @MY_AZURE_STAGE/AS400/
    FILE_FORMAT = (FORMAT_NAME = 'CSV_TXT_FORMAT' ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE)
    PATTERN = 'Customer[^/]*'
    VALIDATION_MODE = 'RETURN_ALL_ERRORS';


    INSERT INTO COPY_ERRORS
    SELECT * 
            ,$my_timestamp
            ,$BATCH_ID
    FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));

   -- Step 2: If clean, load with metadata via subquery
    COPY INTO CUSTOMER_P (ID, CustomerName, CustomerAddress, DOB, SOURCE_FILENAME, FILE_ROW_NUMBER, LOAD_SCAN_TIME)
    FROM (
        SELECT $1::INT, $2::STRING, $3::STRING, $4::DATE,
               METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
        FROM @MY_AZURE_STAGE/AS400/ (FILE_FORMAT => 'CSV_TXT_FORMAT', PATTERN => 'Customer[^/]*')
    )
    ON_ERROR = CONTINUE; 

    select *
    from COPY_ERRORS;
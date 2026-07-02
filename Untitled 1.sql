-- Create a table to store COPY_HISTORY results and populate it from the INFORMATION_SCHEMA.COPY_HISTORY table function
-- Co-authored with CoCo

-- Step 1: Create the destination table to store copy history results
CREATE OR REPLACE TABLE COPY_HISTORY_LOG (
    FILE_NAME                   VARCHAR,
    STAGE_LOCATION              VARCHAR,
    LAST_LOAD_TIME              TIMESTAMP_LTZ,
    ROW_COUNT                   NUMBER,
    ROW_PARSED                  NUMBER,
    FILE_SIZE                   NUMBER,
    FIRST_ERROR_MESSAGE         VARCHAR,
    FIRST_ERROR_LINE_NUMBER     NUMBER,
    FIRST_ERROR_CHARACTER_POS   NUMBER,
    FIRST_ERROR_COLUMN_NAME     VARCHAR,
    ERROR_COUNT                 NUMBER,
    ERROR_LIMIT                 NUMBER,
    STATUS                      VARCHAR,
    TABLE_CATALOG_NAME          VARCHAR,
    TABLE_SCHEMA_NAME           VARCHAR,
    TABLE_NAME                  VARCHAR,
    PIPE_CATALOG_NAME           VARCHAR,
    PIPE_SCHEMA_NAME            VARCHAR,
    PIPE_NAME                   VARCHAR,
    PIPE_RECEIVED_TIME          TIMESTAMP_LTZ,
    BYTES_BILLED                NUMBER,
    ROW_CREATED_TIMESTAMP       TIMESTAMP_LTZ DEFAULT CURRENT_TIMESTAMP(),
    ROW_CREATED_BY              VARCHAR DEFAULT CURRENT_USER()
);

-- Step 2: Insert data from the COPY_HISTORY table function
-- Replace 'MY_TABLE' with your target table name
-- Adjust START_TIME as needed (example: last 24 hours)
INSERT INTO COPY_HISTORY_LOG
SELECT
    FILE_NAME,
    STAGE_LOCATION,
    LAST_LOAD_TIME,
    ROW_COUNT,
    ROW_PARSED,
    FILE_SIZE,
    FIRST_ERROR_MESSAGE,
    FIRST_ERROR_LINE_NUMBER,
    FIRST_ERROR_CHARACTER_POS,
    FIRST_ERROR_COLUMN_NAME,
    ERROR_COUNT,
    ERROR_LIMIT,
    STATUS,
    TABLE_CATALOG_NAME,
    TABLE_SCHEMA_NAME,
    TABLE_NAME,
    PIPE_CATALOG_NAME,
    PIPE_SCHEMA_NAME,
    PIPE_NAME,
    PIPE_RECEIVED_TIME,
    BYTES_BILLED
FROM TABLE(INFORMATION_SCHEMA.COPY_HISTORY(
    TABLE_NAME => 'MY_TABLE',
    START_TIME => DATEADD(HOURS, -24, CURRENT_TIMESTAMP())
));

INSERT INTO COPY_HISTORY_LOG (FILE_NAME)
SELECT 1;

select *
from COPY_HISTORY_LOG;

select *
from information_schema.columns c
where c.table_name = 'COPY_HISTORY_LOG';
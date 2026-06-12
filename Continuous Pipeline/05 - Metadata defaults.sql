-- Table with metadata columns using DEFAULT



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
    FILES = ('CustomerD08.csv');
    --azure://stc1dev.blob.core.windows.net/ilcn/AS400/CustomerD08.csv

    select *
    from INFORMATION_SCHEMA.LOAD_HISTORY H 
    WHERE H. 
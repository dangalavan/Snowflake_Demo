USE SCHEMA DEV.PUBLIC;

CREATE STREAM strm_staged_rows ON TABLE STATUS_TYPES_PIPED;

SHOW STREAMS;

SELECT *
FROM strm_staged_rows;

INSERT INTO STATUS_TYPES_PIPED (ID, StatusNameId, StatusNameDescr, CreatedDate, SOURCE_FILENAME, FILE_ROW_NUMBER, LOAD_SCAN_TIME)
VALUES (99, 99, 'TestStatus', CURRENT_TIMESTAMP(), 'manual_insert', 1, CURRENT_TIMESTAMP());


SELECT SYSTEM$STREAM_HAS_DATA('strm_staged_rows');

SELECT * EXCLUDE StatusNameID
FROM strm_staged_rows;





/*CREATE OR REPLACE NOTIFICATION INTEGRATION task_error_event_grid
    ENABLED = TRUE
    DIRECTION = OUTBOUND
    TYPE = QUEUE
    NOTIFICATION_PROVIDER = AZURE_EVENT_GRID
    AZURE_EVENT_GRID_TOPIC_ENDPOINT = 'https://<your-topic>.region.eventgrid.azure.net/api/events'
    AZURE_TENANT_ID = '<your-tenant-id>';  */

DESC NOTIFICATION INTEGRATION task_error_event_grid;

CREATE OR REPLACE TASK task_process_stream
    WAREHOUSE = COMPUTE_WH
    SCHEDULE = '5 MINUTE'
    ERROR_INTEGRATION = task_error_event_grid
    WHEN SYSTEM$STREAM_HAS_DATA('strm_staged_rows')
AS
    INSERT INTO my_target_table
    SELECT * FROM strm_staged_rows;

ALTER TASK task_process_stream RESUME;

-- ============================================
-- DML Examples: Task + Stream patterns
-- ============================================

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

-- 3. DELETE handling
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


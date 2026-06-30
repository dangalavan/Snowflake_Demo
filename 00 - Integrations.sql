 CREATE STORAGE INTEGRATION IF NOT EXISTS AZURE_BLOB_INT
    TYPE = EXTERNAL_STAGE
    STORAGE_PROVIDER = 'AZURE'
    ENABLED = TRUE
    AZURE_TENANT_ID = 'f85d4c95-86b4-4724-abcd-a58e250ac073'
    STORAGE_ALLOWED_LOCATIONS = ('azure://stgcndev1.blob.core.windows.net/cmstrge/'); 
    
    
    SELECT SYSTEM$VALIDATE_STORAGE_INTEGRATION(
    'AZURE_BLOB_INT',
    'azure://stgcndev1.blob.core.windows.net/cmstrge/',
    'validate_all.txt', 'all');  

    DESCRIBE STORAGE INTEGRATION AZURE_BLOB_INT;
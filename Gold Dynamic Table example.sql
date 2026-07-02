
USE SCHEMA GOLD_DG;

/*
Ref: 

merge into gold.insurance_client_dim tgt  
using (     
    select  
        s.client_id,    
        s.source_system_code, 
        s.client_number,      
        s.title, s.first_name, s.preferred_first_name, s.surname, s.full_name,      
        s.date_of_birth, s.gender_code, s.marital_status_code,    
        s.occupation_type_code, s.employer_name,      
        s.employment_status,                 -- NEW v0.6    
        s.intended_retirement_date,          -- NEW v0.6    
        s.email_address, s.county, s.county_code, s.eircode,      
        s.is_deleted, s.is_deceased,      
        s.deleted_parent_client_id, s.deleted_by_user,      
        s._record_hash  
    from silver.client s      
) src 
on tgt.client_id = src.client_id and tgt.is_current = TRUE  
when matched and (      
    coalesce(tgt.deleted_by_user,'')      <> coalesce(src.deleted_by_user,'') 
 or coalesce(tgt.title,'')                <> coalesce(src.title,'')     
 or coalesce(tgt.first_name,'')           <> coalesce(src.first_name,'')      
 or coalesce(tgt.surname,'')              <> coalesce(src.surname,'')   
 or coalesce(tgt.full_name,'')            <> coalesce(src.full_name,'') 
 or coalesce(tgt.employment_status,'')    <> coalesce(src.employment_status,'')     
 or coalesce(tgt.intended_retirement_date::string,'') 
        <> coalesce(src.intended_retirement_date::string,'')      
 or coalesce(tgt.marital_status_code,'')  <> coalesce(src.marital_status_code,'')   
 or coalesce(tgt.occupation_type_code,'') <> coalesce(src.occupation_type_code,'')  
 or coalesce(tgt.employer_name,'')        <> coalesce(src.employer_name,'')   
 or coalesce(tgt.email_address,'')        <> coalesce(src.email_address,'')   
 or coalesce(tgt.county,'')               <> coalesce(src.county,'')    
 or coalesce(tgt.county_code,'')          <> coalesce(src.county_code,'')     
 or coalesce(tgt.eircode,'')              <> coalesce(src.eircode,'')   
)     
then update set   
    tgt.is_current             = FALSE,   
    tgt.effective_to_timestamp = current_timestamp(); 
      
-- Step 2: Insert new SCD2 version for new or changed clients.    
insert into gold.insurance_client_dim (   
    client_id, source_system_code, client_number, title, first_name, preferred_first_name,      
    surname, full_name, date_of_birth, gender_code, marital_status_code,      
    occupation_type_code, employer_name, employment_status, intended_retirement_date,     
    email_address, county, county_code, eircode,      
    is_deleted, is_deceased, deleted_parent_client_id, deleted_by_user, 
    effective_from_timestamp, effective_to_timestamp, is_current  
)     
select      
    s.client_id, s.source_system_code, s.client_number, s.title, s.first_name, s.preferred_first_name,      
    s.surname, s.full_name, s.date_of_birth, s.gender_code, s.marital_status_code,  
    s.occupation_type_code, s.employer_name,    
    s.employment_status,                -- NEW v0.6   
    s.intended_retirement_date,         -- NEW v0.6   
    s.email_address, s.county, s.county_code, s.eircode,    
    s.is_deleted, s.is_deceased, s.deleted_parent_client_id, s.deleted_by_user,     
    current_timestamp() as effective_from_timestamp,  
    NULL::timestamp_ntz as effective_to_timestamp,    
    TRUE as is_current  
from silver.client s    
where not exists (      
    select 1 from gold.insurance_client_dim t   
    where t.client_id = s.client_id 
      and t.is_current = TRUE 
);    
*/
show tables;

CREATE OR REPLACE DYNAMIC TABLE gold_dg.insurance_client_dim
    TARGET_LAG = '1 minute'
    WAREHOUSE  = CORNMARKET_ETL_DEV
AS
    SELECT
        s.client_id,
        s.source_system_code,
        s.client_number,
        s.title,
        s.first_name,
        s.preferred_first_name,
        s.surname,
        s.full_name,
        s.date_of_birth,
        s.gender_code,
        s.marital_status_code,
        s.occupation_type_code,
        s.employer_name,
        s.employment_status,
        s.intended_retirement_date,
        s.email_address,
        s.county,
        s.county_code,
        s.eircode,
        s.is_deleted,
        s.is_deceased,
        s.deleted_parent_client_id,
        s.deleted_by_user,
        s._record_hash,
        -- Using _loaded_at for illustrative purposes, as the "valid_from" / "effective_from timestamp"
        -- A business date / timestamp may be more appropriate
        s._load_timestamp AS effective_from_timestamp,
        COALESCE(
            LEAD(s._load_timestamp) OVER (
                PARTITION BY s.client_id
                ORDER BY s._load_timestamp
            ),
            '9999-12-31'::TIMESTAMP_NTZ
        ) AS effective_to_timestamp,
          CASE WHEN effective_to_timestamp = '9999-12-31'::TIMESTAMP_NTZ THEN TRUE
                ELSE FALSE
            END AS is_current
    FROM silver_dg.client s;

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


SELECT *
FROM SILVER_DG.CLIENT C
WHERE C.CLIENT_ID = '7ffecf6e1d7fd522b2e694eb3f75eb4a'

/*
-- Insert a test row into silver_dg.client with changed TITLE and EMPLOYER_NAME
-- to simulate a CDC change for client 7ffecf6e1d7fd522b2e694eb3f75eb4a
INSERT INTO CORNMARKET_DP_DEV.SILVER_DG.CLIENT (
    CLIENT_SK, CLIENT_ID, SOURCE_SYSTEM_CODE, SOURCE_CLIENT_ID, CLIENT_NUMBER,
    TITLE, FIRST_NAME, PREFERRED_FIRST_NAME, SURNAME, MIDDLE_NAME,
    MAIDEN_NAME, FULL_NAME, DATE_OF_BIRTH, GENDER_CODE, MARITAL_STATUS_CODE,
    OCCUPATION_TYPE_CODE, EMPLOYER_NAME, EMPLOYMENT_STATUS, INTENDED_RETIREMENT_DATE,
    ADDRESS_LINE_1, ADDRESS_LINE_2, ADDRESS_LINE_3, ADDRESS_LINE_4,
    COUNTY, COUNTY_CODE, EIRCODE, EMAIL_ADDRESS,
    HOME_PHONE_STD, HOME_PHONE_NUMBER, MOBILE_PHONE_STD, MOBILE_PHONE_NUMBER,
    BUSINESS_PHONE_STD, BUSINESS_PHONE_NUMBER, SOURCE_CODE,
    IS_DELETED, IS_DECEASED, DELETED_DATE, DELETED_PARENT_CLIENT_ID,
    PARENT_CLIENT_NUMBER, DELETED_BY_USER, MERGE_STATUS, IS_DUPLICATE_FLAG,
    DQ_STATUS, CLIENT_REDACTED_FLAG, DATA_PROTECTION_CONSENT,
    CREATED_TIMESTAMP, UPDATED_TIMESTAMP, _LOAD_TIMESTAMP, _SOURCE_FILE_NAME, _RECORD_HASH
)
SELECT
    CLIENT_SK,
    CLIENT_ID,
    SOURCE_SYSTEM_CODE,
    SOURCE_CLIENT_ID,
    CLIENT_NUMBER,
    'DR',                          -- TITLE changed from 'MR' to 'DR'
    FIRST_NAME,
    PREFERRED_FIRST_NAME,
    SURNAME,
    MIDDLE_NAME,
    MAIDEN_NAME,
    FULL_NAME,
    DATE_OF_BIRTH,
    GENDER_CODE,
    MARITAL_STATUS_CODE,
    OCCUPATION_TYPE_CODE,
    'ACME Corp',                   -- EMPLOYER_NAME changed from 'DOJ' to 'ACME Corp'
    EMPLOYMENT_STATUS,
    INTENDED_RETIREMENT_DATE,
    ADDRESS_LINE_1, ADDRESS_LINE_2, ADDRESS_LINE_3, ADDRESS_LINE_4,
    COUNTY, COUNTY_CODE, EIRCODE, EMAIL_ADDRESS,
    HOME_PHONE_STD, HOME_PHONE_NUMBER, MOBILE_PHONE_STD, MOBILE_PHONE_NUMBER,
    BUSINESS_PHONE_STD, BUSINESS_PHONE_NUMBER, SOURCE_CODE,
    IS_DELETED, IS_DECEASED, DELETED_DATE, DELETED_PARENT_CLIENT_ID,
    PARENT_CLIENT_NUMBER, DELETED_BY_USER, MERGE_STATUS, IS_DUPLICATE_FLAG,
    DQ_STATUS, CLIENT_REDACTED_FLAG, DATA_PROTECTION_CONSENT,
    CREATED_TIMESTAMP,
    CURRENT_TIMESTAMP(),           -- UPDATED_TIMESTAMP set to now
    CURRENT_TIMESTAMP(),           -- _LOAD_TIMESTAMP set to now
    _SOURCE_FILE_NAME,
    MD5(CONCAT_WS('|', 'DR', FIRST_NAME, SURNAME, FULL_NAME, 'ACME Corp'))  -- new _RECORD_HASH
FROM CORNMARKET_DP_DEV.SILVER_DG.CLIENT
WHERE CLIENT_ID = '7ffecf6e1d7fd522b2e694eb3f75eb4a'
ORDER BY _LOAD_TIMESTAMP DESC
LIMIT 1; */

--delete from CORNMARKET_DP_DEV.SILVER_DG.CLIENT WHERE _load_timestamp = '2026-06-30 21:27:08.183 +0100'

SELECT *
FROM gold_dg.insurance_client_dim d
where d.client_id = '7ffecf6e1d7fd522b2e694eb3f75eb4a' 


-- Note - Dynamic table creation automatically adds Change tracking to source table
SHOW TABLES LIKE 'CLIENT' IN CORNMARKET_DP_DEV.SILVER_DG
USE DEV.PUBLIC;


CREATE OR REPLACE TABLE PRODUCT_TYPE (
    PRODUCT_TYPE_ID INT,
    PRODUCT_TYPE_NAME VARCHAR
)  ROW_TIMESTAMP = TRUE;

CREATE OR REPLACE TABLE PRODUCT (
    PRODUCT_ID INT,
    PRODUCT_NAME VARCHAR,
    PRODUCT_TYPE_ID INT,
    EFFECTIVE_DATE DATE
)  ROW_TIMESTAMP = TRUE;

INSERT INTO PRODUCT_TYPE (PRODUCT_TYPE_ID, PRODUCT_TYPE_NAME) VALUES
(1, 'Auto Insurance'),
(2, 'Home Insurance'),
(3, 'Life Insurance'),
(4, 'Health Insurance'),
(5, 'Disability Insurance'),
(6, 'Liability Insurance'),
(7, 'Travel Insurance'),
(8, 'Pet Insurance'),
(9, 'Business Insurance'),
(10, 'Flood Insurance');

INSERT INTO PRODUCT (PRODUCT_ID, PRODUCT_NAME, PRODUCT_TYPE_ID, EFFECTIVE_DATE) VALUES
(1, 'Basic Auto Coverage', 1, '2024-01-01'),
(2, 'Premium Homeowners Plan', 2, '2024-02-15'),
(3, 'Term Life 20-Year', 3, '2024-03-01'),
(4, 'Family Health Plus', 4, '2024-01-15'),
(5, 'Short-Term Disability', 5, '2024-04-01'),
(6, 'General Liability Standard', 6, '2024-05-01'),
(7, 'Annual Travel Protection', 7, '2024-06-01'),
(9, 'Small Business Package', 9, '2024-07-01'),
(10, 'Residential Flood Shield', 10, '2024-08-01');




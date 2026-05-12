

ALTER SESSION SET TIMEZONE = 'Europe/Dublin';

CREATE DATABASE IF NOT EXISTS DEMO;

USE DATABASE DEMO;

CREATE SCHEMA IF NOT EXISTS AS400;
CREATE SCHEMA IF NOT EXISTS APPLIED;

CREATE OR REPLACE TABLE AS400.STG_CUSTOMER (
    CUSTOMER_ID         NUMBER          NOT NULL,
    FIRST_NAME          VARCHAR(100),
    LAST_NAME           VARCHAR(100),
    EMAIL               VARCHAR(255),
    PHONE               VARCHAR(50),
    ADDRESS_LINE_1      VARCHAR(255),
    ADDRESS_LINE_2      VARCHAR(255),
    CITY                VARCHAR(100),
    STATE               VARCHAR(50),
    ZIP_CODE            VARCHAR(20),
    COUNTRY             VARCHAR(100),
    DATE_OF_BIRTH       DATE,
    CUSTOMER_STATUS     VARCHAR(20),
    CREATED_AT          TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_AT          TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
);

CREATE OR REPLACE TABLE APPLIED.PORTFOLIO (
    CUSTOMER_ID         NUMBER          NOT NULL,
    FIRST_NAME          VARCHAR(100),
    LAST_NAME           VARCHAR(100),
    EMAIL               VARCHAR(255),
    PHONE               VARCHAR(50),
    ADDRESS_LINE_1      VARCHAR(255),
    ADDRESS_LINE_2      VARCHAR(255),
    CITY                VARCHAR(100),
    STATE               VARCHAR(50),
    ZIP_CODE            VARCHAR(20),
    COUNTRY             VARCHAR(100),
    DATE_OF_BIRTH       DATE,
    CUSTOMER_STATUS     VARCHAR(20),
    CREATED_AT          TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_AT          TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
);

INSERT INTO DEMO.AS400.STG_CUSTOMER (CUSTOMER_ID, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, STATE, ZIP_CODE, COUNTRY, DATE_OF_BIRTH, CUSTOMER_STATUS)
VALUES
    (1, 'James', 'Wilson', 'james.wilson@email.com', '555-0101', '123 Oak St', NULL, 'Dallas', 'TX', '75201', 'US', '1985-03-15', 'ACTIVE'),
    (2, 'Maria', 'Garcia', 'maria.garcia@email.com', '555-0102', '456 Elm Ave', 'Apt 2B', 'Miami', 'FL', '33101', 'US', '1990-07-22', 'ACTIVE'),
    (3, 'Robert', 'Chen', 'robert.chen@email.com', '555-0103', '789 Pine Rd', NULL, 'Seattle', 'WA', '98101', 'US', '1978-11-08', 'INACTIVE'),
    (4, 'Sarah', 'Johnson', 'sarah.johnson@email.com', '555-0104', '321 Maple Dr', 'Suite 100', 'Chicago', 'IL', '60601', 'US', '1992-01-30', 'ACTIVE'),
    (5, 'David', 'Kim', 'david.kim@email.com', '555-0105', '654 Birch Ln', NULL, 'Denver', 'CO', '80201', 'US', '1988-06-14', 'ACTIVE'),
    (6, 'Emily', 'Brown', 'emily.brown@email.com', '555-0106', '987 Cedar Ct', NULL, 'Boston', 'MA', '02101', 'US', '1995-09-03', 'PENDING'),
    (7, 'Michael', 'Patel', 'michael.patel@email.com', '555-0107', '147 Walnut St', 'Unit 5', 'Phoenix', 'AZ', '85001', 'US', '1982-12-19', 'ACTIVE'),
    (8, 'Lisa', 'Thompson', 'lisa.thompson@email.com', '555-0108', '258 Spruce Ave', NULL, 'Portland', 'OR', '97201', 'US', '1991-04-25', 'ACTIVE'),
    (9, 'Daniel', 'Martinez', 'daniel.martinez@email.com', '555-0109', '369 Ash Blvd', NULL, 'Austin', 'TX', '73301', 'US', '1987-08-11', 'INACTIVE'),
    (10, 'Jennifer', 'Lee', 'jennifer.lee@email.com', '555-0110', '480 Willow Way', 'Apt 7A', 'San Diego', 'CA', '92101', 'US', '1993-02-28', 'ACTIVE');

INSERT INTO DEMO.APPLIED.PORTFOLIO (CUSTOMER_ID, FIRST_NAME, LAST_NAME, EMAIL, PHONE, ADDRESS_LINE_1, ADDRESS_LINE_2, CITY, STATE, ZIP_CODE, COUNTRY, DATE_OF_BIRTH, CUSTOMER_STATUS)
VALUES
    (1, 'James', 'Wilson', 'james.wilson@email.com', '555-0101', '123 Oak St', NULL, 'Dallas', 'TX', '75201', 'US', '1985-03-15', 'ACTIVE'),
    (2, 'Maria', 'Garcia', 'maria.garcia@email.com', '555-0102', '456 Elm Ave', 'Apt 2B', 'Miami', 'FL', '33101', 'US', '1990-07-22', 'ACTIVE'),
    (3, 'Robert', 'Chen', 'robert.chen@email.com', '555-0103', '789 Pine Rd', NULL, 'Seattle', 'WA', '98101', 'US', '1978-11-08', 'INACTIVE'),
    (4, 'Sarah', 'Johnson', 'sarah.johnson@email.com', '555-0104', '321 Maple Dr', 'Suite 100', 'Chicago', 'IL', '60601', 'US', '1992-01-30', 'ACTIVE'),
    (5, 'David', 'Kim', 'david.kim@email.com', '555-0105', '654 Birch Ln', NULL, 'Denver', 'CO', '80201', 'US', '1988-06-14', 'ACTIVE'),
    (6, 'Emily', 'Brown', 'emily.brown@email.com', '555-0106', '987 Cedar Ct', NULL, 'Boston', 'MA', '02101', 'US', '1995-09-03', 'PENDING'),
    (7, 'Michael', 'Patel', 'michael.patel@email.com', '555-0107', '147 Walnut St', 'Unit 5', 'Phoenix', 'AZ', '85001', 'US', '1982-12-19', 'ACTIVE'),
    (8, 'Lisa', 'Thompson', 'lisa.thompson@email.com', '555-0108', '258 Spruce Ave', NULL, 'Portland', 'OR', '97201', 'US', '1991-04-25', 'ACTIVE'),
    (9, 'Daniel', 'Martinez', 'daniel.martinez@email.com', '555-0109', '369 Ash Blvd', NULL, 'Austin', 'TX', '73301', 'US', '1987-08-11', 'INACTIVE'),
    (10, 'Jennifer', 'Lee', 'jennifer.lee@email.com', '555-0110', '480 Willow Way', 'Apt 7A', 'San Diego', 'CA', '92101', 'US', '1993-02-28', 'ACTIVE');

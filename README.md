# Data-Warehouse

This repo contain assests for Qore Data platform, currently hosted at AWS Redshift.  
Its purpose is to keep track of all SQL statements to create tables, and stored procedures to normalize/denormalize and manage the data warehouse from raw input data.  
It will also keep migration SQL scripts when changes are needed.

# ELT

As the data warehouse holds a multi tenant application, SQL Stored procedures are used for "Transform and Load" data previously loaded in almost raw format to intermediate schemas. As data must be dived into separate tenants, the usage for SQL stored procedures is preferable than the usage of other frameworks like DBT.

# Schemas

## DG - Dealer Group base schema

This is the single tenant schema that will be replicated for each dealer group.  
A diagram can be found at https://miro.com/app/board/uXjVL-axfhw=/  
Each Dealer Group will have its own schema, named DGx, where x is the ID of the Dealer Group.

### Dealer Group Tables
* Dealers
* Contacts
* Emails
* Phones
* Inventory
* Sales
* Services
* Recomendations

### Pixl - Website visitors enriched data
* visitors
* pageViews
* visitor_Labels
* labels

### DG Stored procedures

This procedures will be used to create a new schema, and to denormalize tables, getting data from other tables and saving redundant information to improve queries performance.

## Luther

This schema contains raw data imported from Luther Postgresql.

### Tables
* customers
* dealerships
* inventory
* sales
* services
* vehicles

### Luther Stored Procedures
 
Luther schema contains raw data imported from Luther's Posgres database.  
The stored procedures are used to read raw data, adjust, and ingest into DG schema, in a better way to be queried.  

## Pixl

This schema contains SmartPixel (web visitors enriched data - https://smartpixl.com/).  
ETL job loads raw data from API to imports table. 
Proceadures will process raw imported data and decompose into other tables inside each schema.  
Pixl_ID is used to define schema, based on bocore.tenants table that binds pixl_id to a given schema.  
Labels contains static data (according to row names in raw import file) and will be copied as it is to each new schema.  

### Tables
* imports
* labels 

## Vault

Vault schema contains raw data form Authenticom Dealer Vault imported data. 
The proceadures will decompose raw data and populate destination tables.  
Destination schema is obtained by DealerVault_ID at bocore.tenants configuration table.  


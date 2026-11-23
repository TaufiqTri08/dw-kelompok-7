-- t01_ekstrak_queries.sql | Query Table input untuk etl/t01_ekstrak.ktr (22 pasang Table input + Table output)
--
-- Jalan di koneksi SUMBER (adventureworks2). Koneksi harus menjalankan SET time_zone = '+05:30' setelah terhubung
-- (Options > "SQL statements to run after connecting"), supaya kolom TIMESTAMP (OrderDate) terbaca sebagai tanggal yang benar.
-- Aturan: kolom ditulis eksplisit, tanpa filter, tanpa transformasi. Penyaringan pesanan reseller (OnlineOrderFlag = 0)
-- dilakukan di transformasi fakta, supaya jumlah baris sumber dan staging bisa dicocokkan satu per satu.

-- 01. sales_salesorderheader  ->  stg_salesorderheader
SELECT SalesOrderID,
       OrderDate,
       DueDate,
       ShipDate,
       OnlineOrderFlag,
       SalesOrderNumber,
       PurchaseOrderNumber,
       CustomerID,
       SalesPersonID,
       TerritoryID,
       ShipMethodID,
       CurrencyRateID
FROM sales_salesorderheader;

-- 02. sales_salesorderdetail  ->  stg_salesorderdetail
SELECT SalesOrderID,
       SalesOrderDetailID,
       ProductID,
       SpecialOfferID,
       OrderQty,
       UnitPrice,
       UnitPriceDiscount
FROM sales_salesorderdetail;

-- 03. sales_customer  ->  stg_customer
SELECT CustomerID,
       StoreID
FROM sales_customer;

-- 04. sales_store  ->  stg_store
SELECT BusinessEntityID,
       Name,
       Demographics
FROM sales_store;

-- 05. person_businessentityaddress  ->  stg_businessentityaddress
SELECT BusinessEntityID,
       AddressID,
       AddressTypeID
FROM person_businessentityaddress;

-- 06. person_address  ->  stg_address
SELECT AddressID,
       City,
       StateProvinceID
FROM person_address;

-- 07. person_stateprovince  ->  stg_stateprovince
SELECT StateProvinceID,
       CountryRegionCode,
       Name
FROM person_stateprovince;

-- 08. person_countryregion  ->  stg_countryregion
SELECT CountryRegionCode,
       Name
FROM person_countryregion;

-- 09. sales_salesperson  ->  stg_salesperson
SELECT BusinessEntityID,
       CommissionPct
FROM sales_salesperson;

-- 10. sales_salesterritoryhistory  ->  stg_salesterritoryhistory
SELECT BusinessEntityID,
       TerritoryID,
       StartDate,
       EndDate
FROM sales_salesterritoryhistory;

-- 11. sales_salesterritory  ->  stg_salesterritory
SELECT TerritoryID,
       Name,
       CountryRegionCode,
       `Group` AS GroupName
FROM sales_salesterritory;

-- 12. person_person  ->  stg_person
SELECT BusinessEntityID,
       FirstName,
       LastName
FROM person_person;

-- 13. humanresources_employee  ->  stg_employee
SELECT BusinessEntityID,
       JobTitle
FROM humanresources_employee;

-- 14. production_product  ->  stg_product
SELECT ProductID,
       Name,
       ProductNumber,
       Color,
       StandardCost,
       ListPrice,
       ProductSubcategoryID,
       SellStartDate
FROM production_product;

-- 15. production_productsubcategory  ->  stg_productsubcategory
SELECT ProductSubcategoryID,
       ProductCategoryID,
       Name
FROM production_productsubcategory;

-- 16. production_productcategory  ->  stg_productcategory
SELECT ProductCategoryID,
       Name
FROM production_productcategory;

-- 17. production_productcosthistory  ->  stg_productcosthistory
SELECT ProductID,
       StartDate,
       EndDate,
       StandardCost
FROM production_productcosthistory;

-- 18. production_productlistpricehistory  ->  stg_productlistpricehistory
SELECT ProductID,
       StartDate,
       EndDate,
       ListPrice
FROM production_productlistpricehistory;

-- 19. sales_specialoffer  ->  stg_specialoffer
SELECT SpecialOfferID,
       Description,
       DiscountPct,
       `Type`,
       `Category`,
       StartDate,
       EndDate,
       MinQty,
       MaxQty
FROM sales_specialoffer;

-- 20. sales_currencyrate  ->  stg_currencyrate
SELECT CurrencyRateID,
       ToCurrencyCode
FROM sales_currencyrate;

-- 21. sales_currency  ->  stg_currency
SELECT CurrencyCode,
       Name
FROM sales_currency;

-- 22. purchasing_shipmethod  ->  stg_shipmethod
SELECT ShipMethodID,
       Name,
       ShipBase,
       ShipRate
FROM purchasing_shipmethod;

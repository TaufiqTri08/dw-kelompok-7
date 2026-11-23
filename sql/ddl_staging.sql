-- ddl_staging.sql | MySQL/MariaDB | Kelompok 7 | Penjualan Reseller | 22 tabel staging (stg_*)
--
-- Dijalankan di database DW (dw_kelompok_7), BUKAN di database sumber. Boleh dijalankan berulang kali.
-- Tabel staging = salinan mentah dari adventureworks2: tanpa primary key, tanpa foreign key, tanpa filter.
-- Satu-satunya tambahan: 4 index biasa di bagian akhir untuk kolom join query fakta (tanpa itu MariaDB memindai
-- tabel berulang-ulang dan langkah fakta bisa berjalan sangat lama). Index tidak mengubah isi data.
-- Isinya dikosongkan dan diisi ulang oleh etl/t01_ekstrak.ktr setiap ETL berjalan (Table output: Truncate table).
--
-- Kenapa dibuat dengan skrip ini, bukan hanya tombol SQL di Pentaho: tombol SQL menebak tipe kolom dari data
-- yang dibaca, dan angka DECIMAL bisa berubah menjadi DOUBLE sehingga jumlah uang berselisih. Dengan skrip ini
-- tipe kolom sama dengan sumber. Kalau memakai tombol SQL, periksa dulu tipe DECIMAL(19,4) pada kolom uang.
--
-- Nama kolom sama dengan sumber (kecuali `Group` di salesterritory menjadi GroupName, karena Group kata terlarang).
-- Yang tidak dimuat: rowguid, ModifiedDate, kolom XML/geometry yang tidak dipakai mapping (lihat docs/staging-kolom.md).

DROP TABLE IF EXISTS stg_salesorderheader;
DROP TABLE IF EXISTS stg_salesorderdetail;
DROP TABLE IF EXISTS stg_customer;
DROP TABLE IF EXISTS stg_store;
DROP TABLE IF EXISTS stg_businessentityaddress;
DROP TABLE IF EXISTS stg_address;
DROP TABLE IF EXISTS stg_stateprovince;
DROP TABLE IF EXISTS stg_countryregion;
DROP TABLE IF EXISTS stg_salesperson;
DROP TABLE IF EXISTS stg_salesterritoryhistory;
DROP TABLE IF EXISTS stg_salesterritory;
DROP TABLE IF EXISTS stg_person;
DROP TABLE IF EXISTS stg_employee;
DROP TABLE IF EXISTS stg_product;
DROP TABLE IF EXISTS stg_productsubcategory;
DROP TABLE IF EXISTS stg_productcategory;
DROP TABLE IF EXISTS stg_productcosthistory;
DROP TABLE IF EXISTS stg_productlistpricehistory;
DROP TABLE IF EXISTS stg_specialoffer;
DROP TABLE IF EXISTS stg_currencyrate;
DROP TABLE IF EXISTS stg_currency;
DROP TABLE IF EXISTS stg_shipmethod;

-- sumber: sales_salesorderheader
CREATE TABLE stg_salesorderheader (
  SalesOrderID           INT,
  OrderDate              DATETIME,
  DueDate                DATETIME,
  ShipDate               DATETIME,
  OnlineOrderFlag        TINYINT(1),
  SalesOrderNumber       VARCHAR(25),
  PurchaseOrderNumber    VARCHAR(50),
  CustomerID             INT,
  SalesPersonID          INT,
  TerritoryID            INT,
  ShipMethodID           INT,
  CurrencyRateID         INT
) ENGINE=InnoDB;

-- sumber: sales_salesorderdetail
CREATE TABLE stg_salesorderdetail (
  SalesOrderID           INT,
  SalesOrderDetailID     INT,
  ProductID              INT,
  SpecialOfferID         INT,
  OrderQty               SMALLINT,
  UnitPrice              DECIMAL(19,4),
  UnitPriceDiscount      DECIMAL(19,4)
) ENGINE=InnoDB;

-- sumber: sales_customer
CREATE TABLE stg_customer (
  CustomerID             INT,
  StoreID                INT
) ENGINE=InnoDB;

-- sumber: sales_store
CREATE TABLE stg_store (
  BusinessEntityID       INT,
  Name                   VARCHAR(100),
  Demographics           TEXT
) ENGINE=InnoDB;

-- sumber: person_businessentityaddress
CREATE TABLE stg_businessentityaddress (
  BusinessEntityID       INT,
  AddressID              INT,
  AddressTypeID          INT
) ENGINE=InnoDB;

-- sumber: person_address
CREATE TABLE stg_address (
  AddressID              INT,
  City                   VARCHAR(30),
  StateProvinceID        INT
) ENGINE=InnoDB;

-- sumber: person_stateprovince
CREATE TABLE stg_stateprovince (
  StateProvinceID        INT,
  CountryRegionCode      VARCHAR(3),
  Name                   VARCHAR(100)
) ENGINE=InnoDB;

-- sumber: person_countryregion
CREATE TABLE stg_countryregion (
  CountryRegionCode      VARCHAR(3),
  Name                   VARCHAR(100)
) ENGINE=InnoDB;

-- sumber: sales_salesperson
CREATE TABLE stg_salesperson (
  BusinessEntityID       INT,
  CommissionPct          DECIMAL(10,4)
) ENGINE=InnoDB;

-- sumber: sales_salesterritoryhistory
CREATE TABLE stg_salesterritoryhistory (
  BusinessEntityID       INT,
  TerritoryID            INT,
  StartDate              DATETIME,
  EndDate                DATETIME
) ENGINE=InnoDB;

-- sumber: sales_salesterritory
CREATE TABLE stg_salesterritory (
  TerritoryID            INT,
  Name                   VARCHAR(100),
  CountryRegionCode      VARCHAR(3),
  GroupName              VARCHAR(50)
) ENGINE=InnoDB;

-- sumber: person_person
CREATE TABLE stg_person (
  BusinessEntityID       INT,
  FirstName              VARCHAR(100),
  LastName               VARCHAR(100)
) ENGINE=InnoDB;

-- sumber: humanresources_employee
CREATE TABLE stg_employee (
  BusinessEntityID       INT,
  JobTitle               VARCHAR(50)
) ENGINE=InnoDB;

-- sumber: production_product
CREATE TABLE stg_product (
  ProductID              INT,
  Name                   VARCHAR(100),
  ProductNumber          VARCHAR(25),
  Color                  VARCHAR(15),
  StandardCost           DECIMAL(19,4),
  ListPrice              DECIMAL(19,4),
  ProductSubcategoryID   INT,
  SellStartDate          DATETIME
) ENGINE=InnoDB;

-- sumber: production_productsubcategory
CREATE TABLE stg_productsubcategory (
  ProductSubcategoryID   INT,
  ProductCategoryID      INT,
  Name                   VARCHAR(100)
) ENGINE=InnoDB;

-- sumber: production_productcategory
CREATE TABLE stg_productcategory (
  ProductCategoryID      INT,
  Name                   VARCHAR(100)
) ENGINE=InnoDB;

-- sumber: production_productcosthistory
CREATE TABLE stg_productcosthistory (
  ProductID              INT,
  StartDate              DATETIME,
  EndDate                DATETIME,
  StandardCost           DECIMAL(19,4)
) ENGINE=InnoDB;

-- sumber: production_productlistpricehistory
CREATE TABLE stg_productlistpricehistory (
  ProductID              INT,
  StartDate              DATETIME,
  EndDate                DATETIME,
  ListPrice              DECIMAL(19,4)
) ENGINE=InnoDB;

-- sumber: sales_specialoffer
CREATE TABLE stg_specialoffer (
  SpecialOfferID         INT,
  Description            VARCHAR(255),
  DiscountPct            DECIMAL(10,4),
  Type                   VARCHAR(50),
  Category               VARCHAR(50),
  StartDate              DATETIME,
  EndDate                DATETIME,
  MinQty                 INT,
  MaxQty                 INT
) ENGINE=InnoDB;

-- sumber: sales_currencyrate
CREATE TABLE stg_currencyrate (
  CurrencyRateID         INT,
  ToCurrencyCode         CHAR(3)
) ENGINE=InnoDB;

-- sumber: sales_currency
CREATE TABLE stg_currency (
  CurrencyCode           CHAR(3),
  Name                   VARCHAR(100)
) ENGINE=InnoDB;

-- sumber: purchasing_shipmethod
CREATE TABLE stg_shipmethod (
  ShipMethodID           INT,
  Name                   VARCHAR(100),
  ShipBase               DECIMAL(19,4),
  ShipRate               DECIMAL(19,4)
) ENGINE=InnoDB;

-- Index untuk join pada query fakta (etl/t10) dan rekonsiliasi. Tabel dibuat ulang di atas, jadi aman diulang.
CREATE INDEX ix_stg_soh_salesorderid ON stg_salesorderheader (SalesOrderID);
CREATE INDEX ix_stg_sod_salesorderid ON stg_salesorderdetail (SalesOrderID);
CREATE INDEX ix_stg_customer_id      ON stg_customer (CustomerID);
CREATE INDEX ix_stg_currencyrate_id  ON stg_currencyrate (CurrencyRateID);

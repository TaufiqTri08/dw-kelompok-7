# Kolom Tabel Staging (22 tabel)

Kelompok : 7
Proses   : Penjualan Reseller
Berkas terkait : `sql/ddl_staging.sql` (pembuatan tabel), `sql/etl/t01_ekstrak_queries.sql` (query), `etl/t01_ekstrak.ktr`

Dokumen ini melengkapi `docs/mapping.md` bagian 4 (daftar 22 tabel staging) dengan kolom yang disalin dan alasannya.

**Aturan staging.** Salinan mentah dari `adventureworks2`: tidak ada filter, tidak ada transformasi, tidak ada constraint. Kolom ditulis eksplisit (tanpa `SELECT *`), hanya kolom yang dipakai mapping. Kolom yang tidak dimuat: `rowguid`, `ModifiedDate`, dan kolom lain yang tidak dipakai (geometri alamat, `AdditionalContactInfo`, dan sebagainya). Dikosongkan dan diisi ulang setiap ETL berjalan (Table output: Truncate table). Jumlah baris tiap tabel staging harus sama dengan tabel sumber (`sql/rekonsiliasi.sql` bagian A).

| No | Tabel staging | Tabel sumber | Kolom yang disalin | Dipakai untuk |
|----|---------------|--------------|--------------------|---------------|
| 1 | `stg_salesorderheader` | `sales_salesorderheader` | `SalesOrderID`, `OrderDate`, `DueDate`, `ShipDate`, `OnlineOrderFlag`, `SalesOrderNumber`, `PurchaseOrderNumber`, `CustomerID`, `SalesPersonID`, `TerritoryID`, `ShipMethodID`, `CurrencyRateID` | Fakta (tanggal, nomor pesanan, PO, key reseller/sales person/wilayah/metode/mata uang) |
| 2 | `stg_salesorderdetail` | `sales_salesorderdetail` | `SalesOrderID`, `SalesOrderDetailID`, `ProductID`, `SpecialOfferID`, `OrderQty`, `UnitPrice`, `UnitPriceDiscount` | Fakta (produk, promosi, jumlah, harga, diskon) |
| 3 | `stg_customer` | `sales_customer` | `CustomerID`, `StoreID` | Fakta (mencari reseller lewat StoreID) |
| 4 | `stg_store` | `sales_store` | `BusinessEntityID`, `Name`, `Demographics` | dim_reseller (nama toko dan teks XML Demographics) |
| 5 | `stg_businessentityaddress` | `person_businessentityaddress` | `BusinessEntityID`, `AddressID`, `AddressTypeID` | dim_reseller (alamat bertipe Main Office, AddressTypeID = 3) |
| 6 | `stg_address` | `person_address` | `AddressID`, `City`, `StateProvinceID` | dim_reseller (kota) |
| 7 | `stg_stateprovince` | `person_stateprovince` | `StateProvinceID`, `CountryRegionCode`, `Name` | dim_reseller (provinsi) |
| 8 | `stg_countryregion` | `person_countryregion` | `CountryRegionCode`, `Name` | dim_reseller (negara), dim_wilayah (nama negara) |
| 9 | `stg_salesperson` | `sales_salesperson` | `BusinessEntityID`, `CommissionPct` | dim_sales_person (persen komisi) |
| 10 | `stg_salesterritoryhistory` | `sales_salesterritoryhistory` | `BusinessEntityID`, `TerritoryID`, `StartDate`, `EndDate` | dim_sales_person (SCD tipe 2, riwayat wilayah) |
| 11 | `stg_salesterritory` | `sales_salesterritory` | `TerritoryID`, `Name`, `CountryRegionCode`, `GroupName` | dim_wilayah, dim_sales_person (nama wilayah tugas) |
| 12 | `stg_person` | `person_person` | `BusinessEntityID`, `FirstName`, `LastName` | dim_sales_person (nama) |
| 13 | `stg_employee` | `humanresources_employee` | `BusinessEntityID`, `JobTitle` | dim_sales_person (jabatan) |
| 14 | `stg_product` | `production_product` | `ProductID`, `Name`, `ProductNumber`, `Color`, `StandardCost`, `ListPrice`, `ProductSubcategoryID`, `SellStartDate` | dim_produk |
| 15 | `stg_productsubcategory` | `production_productsubcategory` | `ProductSubcategoryID`, `ProductCategoryID`, `Name` | dim_produk (subkategori) |
| 16 | `stg_productcategory` | `production_productcategory` | `ProductCategoryID`, `Name` | dim_produk (kategori) |
| 17 | `stg_productcosthistory` | `production_productcosthistory` | `ProductID`, `StartDate`, `EndDate`, `StandardCost` | dim_produk (biaya_standar, SCD tipe 2) |
| 18 | `stg_productlistpricehistory` | `production_productlistpricehistory` | `ProductID`, `StartDate`, `EndDate`, `ListPrice` | dim_produk (harga_jual, SCD tipe 2) |
| 19 | `stg_specialoffer` | `sales_specialoffer` | `SpecialOfferID`, `Description`, `DiscountPct`, `Type`, `Category`, `StartDate`, `EndDate`, `MinQty`, `MaxQty` | dim_promosi |
| 20 | `stg_currencyrate` | `sales_currencyrate` | `CurrencyRateID`, `ToCurrencyCode` | Fakta (mata uang pesanan lewat ToCurrencyCode) |
| 21 | `stg_currency` | `sales_currency` | `CurrencyCode`, `Name` | dim_mata_uang |
| 22 | `stg_shipmethod` | `purchasing_shipmethod` | `ShipMethodID`, `Name`, `ShipBase`, `ShipRate` | dim_metode_kirim |

## Beda dengan keterangan di `docs/mapping.md` bagian 4

Tiga hal berikut berubah setelah membaca halaman pertemuan 12. Kalau `mapping.md` di repo masih menulis yang lama, ganti satu per satu:

1. **Filter `OnlineOrderFlag = 0` dipindah dari staging ke langkah fakta.** Bagian 4 menulis `stg_salesorderheader` hanya berisi pesanan reseller. Halaman pertemuan 12 meminta staging tanpa filter supaya jumlah baris sumber dan staging bisa dicocokkan satu per satu. Sekarang `stg_salesorderheader` berisi 31.465 pesanan dan `stg_salesorderdetail` 121.317 baris. Penyaringan pesanan reseller (60.919 baris) terjadi di query Table input `t10_fact_penjualan_reseller.ktr`.
2. **`Group` di `stg_salesterritory` bernama `GroupName`**, karena `Group` kata terlarang di SQL. Kolom di `dim_wilayah` tetap `grup_wilayah`.
3. **Zona waktu.** Koneksi sumber tetap memakai `SET time_zone = '+05:30'` (di berkas Pentaho sebagai "SQL statements to run after connecting"). Kolom `OrderDate` (TIMESTAMP) disalin sebagai `DATETIME` dengan tanggal yang sudah benar.

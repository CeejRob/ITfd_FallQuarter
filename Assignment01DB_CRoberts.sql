----------------------------------------------------------------------
-- Title: Assignment01
-- Desc: Creating a normalized database from sample data
-- Author: RRoot --Editor Croberts
-- ChangeLog: (When,Who,What)
-- 9/21/2021,,Created Script, 10/12/2025,, Edited Script
-- TODO: <10.12.2025>,<Croberts>,Completed Script
----------------------------------------------------------------------

--[ Create the Database ]--
--********************************************************************--
Use Master;
go
If exists (Select * From sysdatabases Where name='Assignment01DB_Croberts') -- See if the database already exists
  Begin
  	Use [master];
	  Alter Database Assignment01DB_Croberts Set Single_User With Rollback Immediate; -- If so, remove everyone from the DB
		Drop Database Assignment01DB_Croberts; -- then drop the database.
  End
go
Create Database Assignment01DB_Croberts; -- Now, make or remake the database
go
Use Assignment01DB_Croberts; -- and start using it.
go

--[ Create the Tables ]--
--********************************************************************--

/*
-- TODO: Create Multiple tables to hold the following data --
-- Code Hint: Create Table Example(Col1 int, Col2 nvarchar(100));
-- Data: 
    Products,Price,Units,Customer,Address,Date
    Apples,$0.89,12,Bob Smith,123 Main Bellevue Wa,5/5/2006 
    Milk,$1.59,2,Bob Smith,123 Main Bellevue Wa,5/5/2006 
    Bread,$2.28,1,Bob Smith,123 Main Bellevue Wa,5/5/2006

*/

Create Table Products
(ProductID int not null primary key --primary key--
, ProductPrice money not null
, ProductName nvarchar(100) not null
);
go

--insert values to table Products: Apples, 0.89, 12,
--insert values to table Products: Milk, 1.59, 2,
--insert values to table Products: Bread, 2.28, 1,

Create Table dbo.Customers(
CustomerID int not null --primary key--
, CustomerFirstName nvarchar(100) not null
, CustomerLastName nvarchar(100) not null
, CustomerStreet nvarchar(100) not null
, CustomerCity nvarchar(100) not null
, CustomerState nvarchar(100) not null
, CustomerZip nvarchar(100) not null
);
go

--insert values into table Customers: Bob, Smith, 123 Main, Bellevue, Wa, 98005, NVM-5/5/2006

Create Table Sales (
SaleID int primary key not null --primary key--
, SaleDate date not null
, CustomerID int not null --Foreign Key --has one productid, can have multi units
);
go

--insert values to table Sales or column line items: Apples, 0.89, 12, Milk, 1.59, 2, Bread, 2.28, 1

Create Table SaleInfo (
SaleID int not null
, SaleLineItemID int not null
, ProductID int not null --Foreign key
, SaleTotal money not null
, SaleItem int not null
primary key(SaleID, SaleLineItemID)
);
go
-- TODO: Insert the provided data to test your design -- 
-- Code Hint: Insert Into Example(Col1, Col2) Values (1,'Test');

Insert Into Products
( ProductID
, ProductName
, ProductPrice )
Values
(1, 'Apples', 0.89)
,(2, 'Milk', 1.59)
,(3, 'Bread', 2.26);
go

Insert Into Customers(
CustomerId
, CustomerFirstName
, CustomerLastName
, CustomerStreet
, CustomerCity
, CustomerState
, CustomerZip)
Values
(1,'Bob','Smith', '123 Main','Bellevue','Wa','98005')
;
go
Insert Into Sales(
SaleID
, SaleDate
, CustomerId)
Values
(1, '5/5/2006', 1)
go
Insert Into SaleInfo (
SaleID
, SaleLineItemID
, ProductID
, SaleTotal
, SaleItem)
Values
(1,1,1,0.89,12)
,(1,2,2,1.59,2)
,(1,3,3,2.28,1)
;
go

--[ Review the design ]--
--********************************************************************--
-- Note: This is advanced code and it is NOT expected that you should be able to read it yet. 
-- However, you will be able to by the end of the course! :-)
-- Meta Data Query:
With 
TablesAndColumns As (
Select  
  [SourceObjectName] = TABLE_CATALOG + '.' + TABLE_SCHEMA + '.' + TABLE_NAME + '.' + COLUMN_NAME
, [IS_NULLABLE]=[IS_NULLABLE]
, [DATA_TYPE] = Case [DATA_TYPE]
                When 'varchar' Then  [DATA_TYPE] + '(' + IIf(DATA_TYPE = 'int','', IsNull(Cast(CHARACTER_MAXIMUM_LENGTH as varchar(10)), '')) + ')'
                When 'nvarchar' Then [DATA_TYPE] + '(' + IIf(DATA_TYPE = 'int','', IsNull(Cast(CHARACTER_MAXIMUM_LENGTH as varchar(10)), '')) + ')'
                When 'money' Then [DATA_TYPE] + '(' + Cast(NUMERIC_PRECISION as varchar(10)) + ',' + Cast(NUMERIC_SCALE as varchar(10)) + ')'
                When 'decimal' Then [DATA_TYPE] + '(' + Cast(NUMERIC_PRECISION as varchar(10)) + ',' + Cast(NUMERIC_SCALE as varchar(10)) + ')'
                When 'float' Then [DATA_TYPE] + '(' + Cast(NUMERIC_PRECISION as varchar(10)) + ',' + Cast(NUMERIC_SCALE as varchar(10)) + ')'
                Else [DATA_TYPE]
                End                          
, [TABLE_NAME]
, [COLUMN_NAME]
, [ORDINAL_POSITION]
, [COLUMN_DEFAULT]
From Information_Schema.columns 
),
Constraints As (
Select 
 [SourceObjectName] = TABLE_CATALOG + '.' + TABLE_SCHEMA + '.' + TABLE_NAME + '.' + COLUMN_NAME
,[CONSTRAINT_NAME]
From [INFORMATION_SCHEMA].[CONSTRAINT_COLUMN_USAGE]
), 
IdentityColumns As (
Select 
 [ObjectName] = object_name(c.[object_id]) 
,[ColumnName] = c.[name]
,[IsIdentity] = IIF(is_identity = 1, 'Identity', Null)
From sys.columns as c Join Sys.tables as t on c.object_id = t.object_id
) 
Select 
  TablesAndColumns.[SourceObjectName]
, [IsNullable] = [Is_Nullable]
, [DataType] = [Data_Type] 
, [ConstraintName] = IsNull([CONSTRAINT_NAME], 'NA')
, [COLUMN_DEFAULT] = IsNull(IIF([IsIdentity] Is Not Null, 'Identity', [COLUMN_DEFAULT]), 'NA')
--, [ORDINAL_POSITION]
From TablesAndColumns 
Full Join Constraints On TablesAndColumns.[SourceObjectName]= Constraints.[SourceObjectName]
Full Join IdentityColumns On TablesAndColumns.COLUMN_NAME = IdentityColumns.[ColumnName]
                                    And TablesAndColumns.Table_NAME = IdentityColumns.[ObjectName]
Where [TABLE_NAME] Not In (Select [TABLE_NAME] From [INFORMATION_SCHEMA].[VIEWS])
Order By [TABLE_NAME],[ORDINAL_POSITION]


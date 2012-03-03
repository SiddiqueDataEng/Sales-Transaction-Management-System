/*
 * Sales Transaction Management System
 * Table Creation Script
 * SQL Server 2008 R2
 */

USE SalesTransactionDB;
GO

-- Branches Table
CREATE TABLE dbo.Branches
(
    BranchID INT IDENTITY(1,1) PRIMARY KEY,
    BranchCode VARCHAR(10) NOT NULL UNIQUE,
    BranchName VARCHAR(100) NOT NULL,
    Address VARCHAR(255),
    City VARCHAR(50),
    State VARCHAR(50),
    ZipCode VARCHAR(10),
    Phone VARCHAR(20),
    ManagerName VARCHAR(100),
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME DEFAULT GETDATE(),
    ModifiedDate DATETIME DEFAULT GETDATE()
);
GO

-- Customers Table
CREATE TABLE dbo.Customers
(
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerCode VARCHAR(20) NOT NULL UNIQUE,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    CompanyName VARCHAR(100),
    Email VARCHAR(100),
    Phone VARCHAR(20),
    Address VARCHAR(255),
    City VARCHAR(50),
    State VARCHAR(50),
    ZipCode VARCHAR(10),
    CustomerType VARCHAR(20) DEFAULT 'Regular', -- Regular, VIP, Wholesale
    CreditLimit DECIMAL(18,2) DEFAULT 0,
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME DEFAULT GETDATE(),
    ModifiedDate DATETIME DEFAULT GETDATE()
);
GO

-- Sales Representatives Table
CREATE TABLE dbo.SalesRepresentatives
(
    SalesRepID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeCode VARCHAR(20) NOT NULL UNIQUE,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100),
    Phone VARCHAR(20),
    BranchID INT NOT NULL,
    CommissionRate DECIMAL(5,2) DEFAULT 0,
    HireDate DATE,
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (BranchID) REFERENCES dbo.Branches(BranchID)
);
GO

-- Product Categories Table
CREATE TABLE dbo.ProductCategories
(
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryCode VARCHAR(20) NOT NULL UNIQUE,
    CategoryName VARCHAR(100) NOT NULL,
    Description VARCHAR(255),
    IsActive BIT DEFAULT 1
);
GO

-- Products Table
CREATE TABLE dbo.Products
(
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductCode VARCHAR(30) NOT NULL UNIQUE,
    ProductName VARCHAR(200) NOT NULL,
    CategoryID INT NOT NULL,
    Description VARCHAR(500),
    UnitPrice DECIMAL(18,2) NOT NULL,
    CostPrice DECIMAL(18,2) NOT NULL,
    StockQuantity INT DEFAULT 0,
    ReorderLevel INT DEFAULT 10,
    UnitOfMeasure VARCHAR(20) DEFAULT 'PCS',
    IsActive BIT DEFAULT 1,
    CreatedDate DATETIME DEFAULT GETDATE(),
    ModifiedDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (CategoryID) REFERENCES dbo.ProductCategories(CategoryID)
);
GO

-- Sales Transactions Header Table
CREATE TABLE dbo.SalesTransactions
(
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    TransactionNumber VARCHAR(30) NOT NULL UNIQUE,
    TransactionDate DATETIME NOT NULL DEFAULT GETDATE(),
    BranchID INT NOT NULL,
    CustomerID INT NOT NULL,
    SalesRepID INT NOT NULL,
    SubTotal DECIMAL(18,2) NOT NULL DEFAULT 0,
    TaxAmount DECIMAL(18,2) NOT NULL DEFAULT 0,
    DiscountAmount DECIMAL(18,2) NOT NULL DEFAULT 0,
    TotalAmount DECIMAL(18,2) NOT NULL DEFAULT 0,
    PaymentStatus VARCHAR(20) DEFAULT 'Pending', -- Pending, Partial, Paid
    PaymentMethod VARCHAR(30), -- Cash, Credit Card, Check, Bank Transfer
    Notes VARCHAR(500),
    CreatedBy VARCHAR(50),
    CreatedDate DATETIME DEFAULT GETDATE(),
    ModifiedDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (BranchID) REFERENCES dbo.Branches(BranchID),
    FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
    FOREIGN KEY (SalesRepID) REFERENCES dbo.SalesRepresentatives(SalesRepID)
);
GO

-- Sales Transaction Details Table
CREATE TABLE dbo.SalesTransactionDetails
(
    DetailID INT IDENTITY(1,1) PRIMARY KEY,
    TransactionID INT NOT NULL,
    LineNumber INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(18,2) NOT NULL,
    DiscountPercent DECIMAL(5,2) DEFAULT 0,
    DiscountAmount DECIMAL(18,2) DEFAULT 0,
    LineTotal DECIMAL(18,2) NOT NULL,
    FOREIGN KEY (TransactionID) REFERENCES dbo.SalesTransactions(TransactionID),
    FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID)
);
GO

-- Payments Table
CREATE TABLE dbo.Payments
(
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    PaymentNumber VARCHAR(30) NOT NULL UNIQUE,
    TransactionID INT NOT NULL,
    PaymentDate DATETIME NOT NULL DEFAULT GETDATE(),
    PaymentMethod VARCHAR(30) NOT NULL,
    Amount DECIMAL(18,2) NOT NULL,
    ReferenceNumber VARCHAR(50),
    Notes VARCHAR(255),
    CreatedBy VARCHAR(50),
    CreatedDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (TransactionID) REFERENCES dbo.SalesTransactions(TransactionID)
);
GO

-- Audit Log Table
CREATE TABLE dbo.AuditLog
(
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    TableName VARCHAR(50) NOT NULL,
    RecordID INT NOT NULL,
    Action VARCHAR(20) NOT NULL, -- INSERT, UPDATE, DELETE
    OldValue VARCHAR(MAX),
    NewValue VARCHAR(MAX),
    ChangedBy VARCHAR(50),
    ChangedDate DATETIME DEFAULT GETDATE()
);
GO

-- Create Indexes for Performance
CREATE NONCLUSTERED INDEX IX_SalesTransactions_Date 
    ON dbo.SalesTransactions(TransactionDate);
GO

CREATE NONCLUSTERED INDEX IX_SalesTransactions_Customer 
    ON dbo.SalesTransactions(CustomerID);
GO

CREATE NONCLUSTERED INDEX IX_SalesTransactions_Branch 
    ON dbo.SalesTransactions(BranchID);
GO

CREATE NONCLUSTERED INDEX IX_Products_Category 
    ON dbo.Products(CategoryID);
GO

CREATE NONCLUSTERED INDEX IX_SalesTransactionDetails_Transaction 
    ON dbo.SalesTransactionDetails(TransactionID);
GO

PRINT 'Tables created successfully';
GO

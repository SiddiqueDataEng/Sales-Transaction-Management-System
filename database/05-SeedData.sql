/*
 * Sales Transaction Management System
 * Sample Data
 * SQL Server 2008 R2
 */

USE SalesTransactionDB;
GO

-- Insert Branches
INSERT INTO dbo.Branches (BranchCode, BranchName, Address, City, State, ZipCode, Phone, ManagerName)
VALUES
('BR001', 'Downtown Branch', '123 Main St', 'New York', 'NY', '10001', '212-555-0001', 'John Smith'),
('BR002', 'Uptown Branch', '456 Park Ave', 'New York', 'NY', '10002', '212-555-0002', 'Jane Doe'),
('BR003', 'Brooklyn Branch', '789 Atlantic Ave', 'Brooklyn', 'NY', '11201', '718-555-0003', 'Mike Johnson');
GO

-- Insert Product Categories
INSERT INTO dbo.ProductCategories (CategoryCode, CategoryName, Description)
VALUES
('CAT001', 'Electronics', 'Electronic devices and accessories'),
('CAT002', 'Furniture', 'Office and home furniture'),
('CAT003', 'Stationery', 'Office supplies and stationery'),
('CAT004', 'Software', 'Software licenses and subscriptions');
GO

-- Insert Products
INSERT INTO dbo.Products (ProductCode, ProductName, CategoryID, Description, UnitPrice, CostPrice, StockQuantity, ReorderLevel)
VALUES
('PROD001', 'Laptop Dell Inspiron', 1, '15.6 inch, 4GB RAM, 500GB HDD', 599.99, 450.00, 50, 10),
('PROD002', 'Desktop HP ProDesk', 1, 'Intel i5, 8GB RAM, 1TB HDD', 799.99, 600.00, 30, 5),
('PROD003', 'Office Desk Standard', 2, 'Wooden desk 120x60cm', 299.99, 200.00, 25, 5),
('PROD004', 'Office Chair Executive', 2, 'Ergonomic leather chair', 199.99, 120.00, 40, 10),
('PROD005', 'Printer HP LaserJet', 1, 'Monochrome laser printer', 249.99, 180.00, 20, 5),
('PROD006', 'Paper A4 Ream', 3, '500 sheets per ream', 4.99, 3.00, 500, 100),
('PROD007', 'Pen Box Blue', 3, 'Box of 50 pens', 9.99, 6.00, 200, 50),
('PROD008', 'MS Office 2010 License', 4, 'Professional edition', 399.99, 300.00, 100, 20);
GO

-- Insert Customers
INSERT INTO dbo.Customers (CustomerCode, FirstName, LastName, CompanyName, Email, Phone, Address, City, State, ZipCode, CustomerType, CreditLimit)
VALUES
('CUST001', 'Robert', 'Williams', 'ABC Corp', 'robert@abccorp.com', '555-1001', '100 Business Rd', 'New York', 'NY', '10001', 'Wholesale', 10000.00),
('CUST002', 'Sarah', 'Brown', 'XYZ Ltd', 'sarah@xyzltd.com', '555-1002', '200 Commerce St', 'New York', 'NY', '10002', 'VIP', 5000.00),
('CUST003', 'David', 'Miller', NULL, 'david.m@email.com', '555-1003', '300 Residential Ave', 'Brooklyn', 'NY', '11201', 'Regular', 1000.00),
('CUST004', 'Emily', 'Davis', 'Tech Solutions', 'emily@techsol.com', '555-1004', '400 Tech Park', 'New York', 'NY', '10003', 'Wholesale', 15000.00);
GO

-- Insert Sales Representatives
INSERT INTO dbo.SalesRepresentatives (EmployeeCode, FirstName, LastName, Email, Phone, BranchID, CommissionRate, HireDate)
VALUES
('EMP001', 'Tom', 'Anderson', 'tom.a@company.com', '555-2001', 1, 5.00, '2011-01-15'),
('EMP002', 'Lisa', 'Martinez', 'lisa.m@company.com', '555-2002', 1, 5.00, '2011-03-20'),
('EMP003', 'James', 'Taylor', 'james.t@company.com', '555-2003', 2, 4.50, '2011-06-10'),
('EMP004', 'Maria', 'Garcia', 'maria.g@company.com', '555-2004', 3, 5.50, '2011-08-05');
GO

-- Insert Sample Transactions
DECLARE @TxnID INT, @TxnNum VARCHAR(30);

-- Transaction 1
EXEC dbo.usp_CreateSalesTransaction 
    @BranchID = 1, @CustomerID = 1, @SalesRepID = 1,
    @TransactionDate = '2011-09-15', @PaymentMethod = 'Credit Card',
    @Notes = 'Bulk order for office setup', @CreatedBy = 'admin',
    @TransactionID = @TxnID OUTPUT, @TransactionNumber = @TxnNum OUTPUT;

EXEC dbo.usp_AddTransactionDetail @TxnID, 1, 5, 599.99, 10.00;
EXEC dbo.usp_AddTransactionDetail @TxnID, 3, 10, 299.99, 5.00;
EXEC dbo.usp_AddTransactionDetail @TxnID, 4, 10, 199.99, 5.00;

-- Transaction 2
EXEC dbo.usp_CreateSalesTransaction 
    @BranchID = 1, @CustomerID = 2, @SalesRepID = 2,
    @TransactionDate = '2011-09-16', @PaymentMethod = 'Cash',
    @Notes = 'Walk-in customer', @CreatedBy = 'admin',
    @TransactionID = @TxnID OUTPUT, @TransactionNumber = @TxnNum OUTPUT;

EXEC dbo.usp_AddTransactionDetail @TxnID, 5, 2, 249.99, 0;
EXEC dbo.usp_AddTransactionDetail @TxnID, 6, 20, 4.99, 0;

PRINT 'Sample data inserted successfully';
GO

/*
 * Sales Transaction Management System
 * Stored Procedures
 * SQL Server 2008 R2
 */

USE SalesTransactionDB;
GO

-- =============================================
-- Procedure: Create New Sales Transaction
-- =============================================
CREATE PROCEDURE dbo.usp_CreateSalesTransaction
    @BranchID INT,
    @CustomerID INT,
    @SalesRepID INT,
    @TransactionDate DATETIME,
    @PaymentMethod VARCHAR(30),
    @Notes VARCHAR(500),
    @CreatedBy VARCHAR(50),
    @TransactionID INT OUTPUT,
    @TransactionNumber VARCHAR(30) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    
    BEGIN TRY
        -- Generate transaction number
        DECLARE @NextNum INT;
        SELECT @NextNum = ISNULL(MAX(TransactionID), 0) + 1 FROM dbo.SalesTransactions;
        SET @TransactionNumber = 'TXN' + CONVERT(VARCHAR(8), @TransactionDate, 112) + 
                                 RIGHT('00000' + CAST(@NextNum AS VARCHAR(5)), 5);
        
        -- Insert transaction header
        INSERT INTO dbo.SalesTransactions 
        (
            TransactionNumber, TransactionDate, BranchID, CustomerID, SalesRepID,
            SubTotal, TaxAmount, DiscountAmount, TotalAmount, PaymentStatus,
            PaymentMethod, Notes, CreatedBy, CreatedDate
        )
        VALUES 
        (
            @TransactionNumber, @TransactionDate, @BranchID, @CustomerID, @SalesRepID,
            0, 0, 0, 0, 'Pending', @PaymentMethod, @Notes, @CreatedBy, GETDATE()
        );
        
        SET @TransactionID = SCOPE_IDENTITY();
        
        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMessage, 16, 1);
        RETURN -1;
    END CATCH
END
GO

-- =============================================
-- Procedure: Add Transaction Detail Line
-- =============================================
CREATE PROCEDURE dbo.usp_AddTransactionDetail
    @TransactionID INT,
    @ProductID INT,
    @Quantity INT,
    @UnitPrice DECIMAL(18,2),
    @DiscountPercent DECIMAL(5,2) = 0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    
    BEGIN TRY
        DECLARE @LineNumber INT;
        DECLARE @DiscountAmount DECIMAL(18,2);
        DECLARE @LineTotal DECIMAL(18,2);
        
        -- Get next line number
        SELECT @LineNumber = ISNULL(MAX(LineNumber), 0) + 1 
        FROM dbo.SalesTransactionDetails 
        WHERE TransactionID = @TransactionID;
        
        -- Calculate amounts
        SET @DiscountAmount = (@UnitPrice * @Quantity * @DiscountPercent) / 100;
        SET @LineTotal = (@UnitPrice * @Quantity) - @DiscountAmount;
        
        -- Insert detail line
        INSERT INTO dbo.SalesTransactionDetails
        (
            TransactionID, LineNumber, ProductID, Quantity, UnitPrice,
            DiscountPercent, DiscountAmount, LineTotal
        )
        VALUES
        (
            @TransactionID, @LineNumber, @ProductID, @Quantity, @UnitPrice,
            @DiscountPercent, @DiscountAmount, @LineTotal
        );
        
        -- Update transaction totals
        UPDATE dbo.SalesTransactions
        SET SubTotal = (SELECT SUM(LineTotal) FROM dbo.SalesTransactionDetails WHERE TransactionID = @TransactionID),
            TaxAmount = (SELECT SUM(LineTotal) FROM dbo.SalesTransactionDetails WHERE TransactionID = @TransactionID) * 0.10,
            TotalAmount = (SELECT SUM(LineTotal) FROM dbo.SalesTransactionDetails WHERE TransactionID = @TransactionID) * 1.10,
            ModifiedDate = GETDATE()
        WHERE TransactionID = @TransactionID;
        
        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMessage, 16, 1);
        RETURN -1;
    END CATCH
END
GO

-- =============================================
-- Procedure: Get Sales Transaction by ID
-- =============================================
CREATE PROCEDURE dbo.usp_GetSalesTransaction
    @TransactionID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Get header
    SELECT 
        t.TransactionID, t.TransactionNumber, t.TransactionDate,
        b.BranchName, c.FirstName + ' ' + c.LastName AS CustomerName,
        sr.FirstName + ' ' + sr.LastName AS SalesRepName,
        t.SubTotal, t.TaxAmount, t.DiscountAmount, t.TotalAmount,
        t.PaymentStatus, t.PaymentMethod, t.Notes
    FROM dbo.SalesTransactions t
    INNER JOIN dbo.Branches b ON t.BranchID = b.BranchID
    INNER JOIN dbo.Customers c ON t.CustomerID = c.CustomerID
    INNER JOIN dbo.SalesRepresentatives sr ON t.SalesRepID = sr.SalesRepID
    WHERE t.TransactionID = @TransactionID;
    
    -- Get details
    SELECT 
        d.DetailID, d.LineNumber, p.ProductCode, p.ProductName,
        d.Quantity, d.UnitPrice, d.DiscountPercent, d.DiscountAmount, d.LineTotal
    FROM dbo.SalesTransactionDetails d
    INNER JOIN dbo.Products p ON d.ProductID = p.ProductID
    WHERE d.TransactionID = @TransactionID
    ORDER BY d.LineNumber;
END
GO

-- =============================================
-- Procedure: Get Daily Sales Summary
-- =============================================
CREATE PROCEDURE dbo.usp_GetDailySalesSummary
    @StartDate DATE,
    @EndDate DATE,
    @BranchID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        CONVERT(DATE, t.TransactionDate) AS SalesDate,
        b.BranchName,
        COUNT(DISTINCT t.TransactionID) AS TransactionCount,
        SUM(t.SubTotal) AS SubTotal,
        SUM(t.TaxAmount) AS TaxAmount,
        SUM(t.TotalAmount) AS TotalAmount,
        SUM(CASE WHEN t.PaymentStatus = 'Paid' THEN t.TotalAmount ELSE 0 END) AS PaidAmount,
        SUM(CASE WHEN t.PaymentStatus = 'Pending' THEN t.TotalAmount ELSE 0 END) AS PendingAmount
    FROM dbo.SalesTransactions t
    INNER JOIN dbo.Branches b ON t.BranchID = b.BranchID
    WHERE t.TransactionDate BETWEEN @StartDate AND DATEADD(DAY, 1, @EndDate)
        AND (@BranchID IS NULL OR t.BranchID = @BranchID)
    GROUP BY CONVERT(DATE, t.TransactionDate), b.BranchName
    ORDER BY SalesDate DESC, b.BranchName;
END
GO

-- =============================================
-- Procedure: Get Top Selling Products
-- =============================================
CREATE PROCEDURE dbo.usp_GetTopSellingProducts
    @StartDate DATE,
    @EndDate DATE,
    @TopN INT = 10
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT TOP (@TopN)
        p.ProductCode,
        p.ProductName,
        pc.CategoryName,
        SUM(d.Quantity) AS TotalQuantitySold,
        SUM(d.LineTotal) AS TotalRevenue,
        COUNT(DISTINCT d.TransactionID) AS TransactionCount
    FROM dbo.SalesTransactionDetails d
    INNER JOIN dbo.Products p ON d.ProductID = p.ProductID
    INNER JOIN dbo.ProductCategories pc ON p.CategoryID = pc.CategoryID
    INNER JOIN dbo.SalesTransactions t ON d.TransactionID = t.TransactionID
    WHERE t.TransactionDate BETWEEN @StartDate AND DATEADD(DAY, 1, @EndDate)
    GROUP BY p.ProductCode, p.ProductName, pc.CategoryName
    ORDER BY TotalRevenue DESC;
END
GO

-- =============================================
-- Procedure: Record Payment
-- =============================================
CREATE PROCEDURE dbo.usp_RecordPayment
    @TransactionID INT,
    @PaymentDate DATETIME,
    @PaymentMethod VARCHAR(30),
    @Amount DECIMAL(18,2),
    @ReferenceNumber VARCHAR(50),
    @Notes VARCHAR(255),
    @CreatedBy VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    
    BEGIN TRY
        DECLARE @PaymentNumber VARCHAR(30);
        DECLARE @TotalAmount DECIMAL(18,2);
        DECLARE @PaidAmount DECIMAL(18,2);
        DECLARE @NewStatus VARCHAR(20);
        
        -- Generate payment number
        SET @PaymentNumber = 'PAY' + CONVERT(VARCHAR(8), @PaymentDate, 112) + 
                            RIGHT('00000' + CAST(@TransactionID AS VARCHAR(5)), 5);
        
        -- Insert payment
        INSERT INTO dbo.Payments
        (PaymentNumber, TransactionID, PaymentDate, PaymentMethod, Amount, 
         ReferenceNumber, Notes, CreatedBy)
        VALUES
        (@PaymentNumber, @TransactionID, @PaymentDate, @PaymentMethod, @Amount,
         @ReferenceNumber, @Notes, @CreatedBy);
        
        -- Calculate total paid
        SELECT @TotalAmount = TotalAmount FROM dbo.SalesTransactions WHERE TransactionID = @TransactionID;
        SELECT @PaidAmount = SUM(Amount) FROM dbo.Payments WHERE TransactionID = @TransactionID;
        
        -- Update payment status
        IF @PaidAmount >= @TotalAmount
            SET @NewStatus = 'Paid';
        ELSE IF @PaidAmount > 0
            SET @NewStatus = 'Partial';
        ELSE
            SET @NewStatus = 'Pending';
        
        UPDATE dbo.SalesTransactions
        SET PaymentStatus = @NewStatus, ModifiedDate = GETDATE()
        WHERE TransactionID = @TransactionID;
        
        COMMIT TRANSACTION;
        RETURN 0;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorMessage, 16, 1);
        RETURN -1;
    END CATCH
END
GO

PRINT 'Stored procedures created successfully';
GO

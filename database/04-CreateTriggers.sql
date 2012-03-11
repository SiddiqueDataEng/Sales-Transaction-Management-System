/*
 * Sales Transaction Management System
 * Triggers for Automation
 * SQL Server 2008 R2
 */

USE SalesTransactionDB;
GO

-- =============================================
-- Trigger: Update Product Stock on Sale
-- =============================================
CREATE TRIGGER trg_UpdateStockOnSale
ON dbo.SalesTransactionDetails
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    UPDATE p
    SET p.StockQuantity = p.StockQuantity - i.Quantity,
        p.ModifiedDate = GETDATE()
    FROM dbo.Products p
    INNER JOIN inserted i ON p.ProductID = i.ProductID;
END
GO

-- =============================================
-- Trigger: Audit Log for Sales Transactions
-- =============================================
CREATE TRIGGER trg_AuditSalesTransactions
ON dbo.SalesTransactions
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Handle INSERT
    IF EXISTS (SELECT * FROM inserted) AND NOT EXISTS (SELECT * FROM deleted)
    BEGIN
        INSERT INTO dbo.AuditLog (TableName, RecordID, Action, NewValue, ChangedBy, ChangedDate)
        SELECT 'SalesTransactions', TransactionID, 'INSERT', 
               'TxnNo: ' + TransactionNumber + ', Amount: ' + CAST(TotalAmount AS VARCHAR(20)),
               CreatedBy, GETDATE()
        FROM inserted;
    END
    
    -- Handle UPDATE
    IF EXISTS (SELECT * FROM inserted) AND EXISTS (SELECT * FROM deleted)
    BEGIN
        INSERT INTO dbo.AuditLog (TableName, RecordID, Action, OldValue, NewValue, ChangedBy, ChangedDate)
        SELECT 'SalesTransactions', i.TransactionID, 'UPDATE',
               'Status: ' + d.PaymentStatus + ', Amount: ' + CAST(d.TotalAmount AS VARCHAR(20)),
               'Status: ' + i.PaymentStatus + ', Amount: ' + CAST(i.TotalAmount AS VARCHAR(20)),
               i.CreatedBy, GETDATE()
        FROM inserted i
        INNER JOIN deleted d ON i.TransactionID = d.TransactionID;
    END
    
    -- Handle DELETE
    IF EXISTS (SELECT * FROM deleted) AND NOT EXISTS (SELECT * FROM inserted)
    BEGIN
        INSERT INTO dbo.AuditLog (TableName, RecordID, Action, OldValue, ChangedBy, ChangedDate)
        SELECT 'SalesTransactions', TransactionID, 'DELETE',
               'TxnNo: ' + TransactionNumber + ', Amount: ' + CAST(TotalAmount AS VARCHAR(20)),
               CreatedBy, GETDATE()
        FROM deleted;
    END
END
GO

-- =============================================
-- Trigger: Prevent Negative Stock
-- =============================================
CREATE TRIGGER trg_PreventNegativeStock
ON dbo.SalesTransactionDetails
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Check if any product will have negative stock
    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN dbo.Products p ON i.ProductID = p.ProductID
        WHERE p.StockQuantity < i.Quantity
    )
    BEGIN
        RAISERROR('Insufficient stock for one or more products', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
    
    -- If stock is sufficient, proceed with insert
    INSERT INTO dbo.SalesTransactionDetails
    (TransactionID, LineNumber, ProductID, Quantity, UnitPrice, DiscountPercent, DiscountAmount, LineTotal)
    SELECT TransactionID, LineNumber, ProductID, Quantity, UnitPrice, DiscountPercent, DiscountAmount, LineTotal
    FROM inserted;
END
GO

PRINT 'Triggers created successfully';
GO

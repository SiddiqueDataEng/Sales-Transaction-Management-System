/*
 * Sales Transaction Management System
 * Database Creation Script
 * SQL Server 2008 R2
 * Created: 2011
 */

USE master;
GO

-- Drop database if exists
IF EXISTS (SELECT name FROM sys.databases WHERE name = 'SalesTransactionDB')
BEGIN
    ALTER DATABASE SalesTransactionDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE SalesTransactionDB;
END
GO

-- Create database
CREATE DATABASE SalesTransactionDB
ON PRIMARY
(
    NAME = 'SalesTransactionDB_Data',
    FILENAME = 'C:\SQLData\SalesTransactionDB_Data.mdf',
    SIZE = 100MB,
    MAXSIZE = 1GB,
    FILEGROWTH = 10MB
)
LOG ON
(
    NAME = 'SalesTransactionDB_Log',
    FILENAME = 'C:\SQLData\SalesTransactionDB_Log.ldf',
    SIZE = 50MB,
    MAXSIZE = 500MB,
    FILEGROWTH = 5MB
);
GO

-- Set database options
ALTER DATABASE SalesTransactionDB SET RECOVERY SIMPLE;
ALTER DATABASE SalesTransactionDB SET AUTO_SHRINK OFF;
ALTER DATABASE SalesTransactionDB SET AUTO_UPDATE_STATISTICS ON;
GO

USE SalesTransactionDB;
GO

PRINT 'Database SalesTransactionDB created successfully';
GO

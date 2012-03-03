# Sales Transaction Management System

**OLTP Database System**

## Overview
High-volume transactional database designed to manage daily sales operations across multiple branches with real-time transaction processing capabilities.

## Technology Stack (2011-2014)
- **Database**: Microsoft SQL Server 2008 R2
- **Backend**: T-SQL, Stored Procedures, Triggers
- **Application Layer**: C# .NET Framework 4.0, ADO.NET
- **UI**: ASP.NET WebForms 4.0
- **Reporting**: SQL Server Reporting Services (SSRS)

## Features
- Multi-branch sales transaction recording
- Real-time inventory updates
- Customer order management
- Payment processing and tracking
- Sales representative performance tracking
- Automated invoice generation
- Transaction audit trails

## Database Schema
- **Branches**: Store branch information
- **Customers**: Customer master data
- **Products**: Product catalog
- **SalesTransactions**: Main transaction header
- **SalesTransactionDetails**: Line items
- **Payments**: Payment records
- **SalesRepresentatives**: Sales staff data
- **AuditLog**: Transaction audit trail

## Installation
1. Execute `database/01-CreateDatabase.sql` to create database
2. Execute `database/02-CreateTables.sql` to create schema
3. Execute `database/03-CreateStoredProcedures.sql` for business logic
4. Execute `database/04-CreateTriggers.sql` for automation
5. Execute `database/05-SeedData.sql` for sample data
6. Open solution in Visual Studio 2010/2012
7. Update connection string in web.config
8. Build and run application

## Project Structure
```
01-Sales-Transaction-Management-System/
├── database/
│   ├── 01-CreateDatabase.sql
│   ├── 02-CreateTables.sql
│   ├── 03-CreateStoredProcedures.sql
│   ├── 04-CreateTriggers.sql
│   └── 05-SeedData.sql
├── src/
│   ├── SalesTransactionSystem.sln
│   ├── Web/
│   │   ├── Default.aspx
│   │   ├── Transactions/
│   │   ├── Reports/
│   │   └── Web.config
│   └── DataAccess/
│       └── SalesDataAccess.cs
└── README.md
```

## Author
Muhammad Siddique |  dba.siddique@gmail.com

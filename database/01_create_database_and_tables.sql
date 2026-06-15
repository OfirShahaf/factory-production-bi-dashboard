USE FactoryProductionBI;
GO

-- Drop tables in the correct order if they already exist.
-- This is useful while learning, so we can rerun the script safely.
IF OBJECT_ID('dbo.QualityChecks', 'U') IS NOT NULL
    DROP TABLE dbo.QualityChecks;

IF OBJECT_ID('dbo.DowntimeEvents', 'U') IS NOT NULL
    DROP TABLE dbo.DowntimeEvents;

IF OBJECT_ID('dbo.ProductionReports', 'U') IS NOT NULL
    DROP TABLE dbo.ProductionReports;

IF OBJECT_ID('dbo.ProductionOrders', 'U') IS NOT NULL
    DROP TABLE dbo.ProductionOrders;

IF OBJECT_ID('dbo.Products', 'U') IS NOT NULL
    DROP TABLE dbo.Products;

IF OBJECT_ID('dbo.Machines', 'U') IS NOT NULL
    DROP TABLE dbo.Machines;
GO

-- Machines represent production machines or production lines.
CREATE TABLE dbo.Machines
(
    MachineId INT IDENTITY(1,1) PRIMARY KEY,
    MachineName NVARCHAR(100) NOT NULL,
    Department NVARCHAR(100) NOT NULL,
    LineName NVARCHAR(100) NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1
);
GO

-- Products represent items that the factory produces.
CREATE TABLE dbo.Products
(
    ProductId INT IDENTITY(1,1) PRIMARY KEY,
    ProductName NVARCHAR(100) NOT NULL,
    Category NVARCHAR(100) NOT NULL,
    StandardCycleTimeMinutes DECIMAL(10,2) NOT NULL
);
GO

-- ProductionOrders represent planned production orders.
CREATE TABLE dbo.ProductionOrders
(
    OrderId INT IDENTITY(1,1) PRIMARY KEY,
    ProductId INT NOT NULL,
    PlannedQuantity INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NULL,
    Status NVARCHAR(50) NOT NULL,

    CONSTRAINT FK_ProductionOrders_Products
        FOREIGN KEY (ProductId)
        REFERENCES dbo.Products(ProductId)
);
GO

-- ProductionReports represent the actual production reported from the floor.
CREATE TABLE dbo.ProductionReports
(
    ReportId INT IDENTITY(1,1) PRIMARY KEY,
    OrderId INT NOT NULL,
    MachineId INT NOT NULL,
    ReportDate DATE NOT NULL,
    ShiftName NVARCHAR(50) NOT NULL,
    ProducedQuantity INT NOT NULL,
    RejectedQuantity INT NOT NULL,
    OperatorName NVARCHAR(100) NOT NULL,

    -- GoodQuantity is calculated automatically from produced minus rejected.
    GoodQuantity AS (ProducedQuantity - RejectedQuantity) PERSISTED,

    CONSTRAINT FK_ProductionReports_ProductionOrders
        FOREIGN KEY (OrderId)
        REFERENCES dbo.ProductionOrders(OrderId),

    CONSTRAINT FK_ProductionReports_Machines
        FOREIGN KEY (MachineId)
        REFERENCES dbo.Machines(MachineId),

    CONSTRAINT CK_ProductionReports_Quantities
        CHECK (ProducedQuantity >= 0 AND RejectedQuantity >= 0 AND RejectedQuantity <= ProducedQuantity)
);
GO

-- DowntimeEvents represent machine stoppages during production.
CREATE TABLE dbo.DowntimeEvents
(
    DowntimeId INT IDENTITY(1,1) PRIMARY KEY,
    MachineId INT NOT NULL,
    ReportDate DATE NOT NULL,
    ShiftName NVARCHAR(50) NOT NULL,
    Reason NVARCHAR(100) NOT NULL,
    MinutesDown INT NOT NULL,

    CONSTRAINT FK_DowntimeEvents_Machines
        FOREIGN KEY (MachineId)
        REFERENCES dbo.Machines(MachineId),

    CONSTRAINT CK_DowntimeEvents_MinutesDown
        CHECK (MinutesDown >= 0)
);
GO

-- QualityChecks represent defect checks related to production orders.
CREATE TABLE dbo.QualityChecks
(
    CheckId INT IDENTITY(1,1) PRIMARY KEY,
    OrderId INT NOT NULL,
    ReportDate DATE NOT NULL,
    DefectType NVARCHAR(100) NOT NULL,
    DefectQuantity INT NOT NULL,

    CONSTRAINT FK_QualityChecks_ProductionOrders
        FOREIGN KEY (OrderId)
        REFERENCES dbo.ProductionOrders(OrderId),

    CONSTRAINT CK_QualityChecks_DefectQuantity
        CHECK (DefectQuantity >= 0)
);
GO
USE FactoryProductionBI;
GO

-- Clean all existing data in the correct order.
DELETE FROM dbo.QualityChecks;
DELETE FROM dbo.DowntimeEvents;
DELETE FROM dbo.ProductionReports;
DELETE FROM dbo.ProductionOrders;
DELETE FROM dbo.Products;
DELETE FROM dbo.Machines;
GO

-- Reset identity counters.
DBCC CHECKIDENT ('dbo.QualityChecks', RESEED, 0);
DBCC CHECKIDENT ('dbo.DowntimeEvents', RESEED, 0);
DBCC CHECKIDENT ('dbo.ProductionReports', RESEED, 0);
DBCC CHECKIDENT ('dbo.ProductionOrders', RESEED, 0);
DBCC CHECKIDENT ('dbo.Products', RESEED, 0);
DBCC CHECKIDENT ('dbo.Machines', RESEED, 0);
GO

-- Insert machines with fixed IDs so later data can safely reference them.
SET IDENTITY_INSERT dbo.Machines ON;

INSERT INTO dbo.Machines (MachineId, MachineName, Department, LineName, IsActive)
VALUES
(1, N'Extruder 01', N'Extrusion', N'Line A', 1),
(2, N'Extruder 02', N'Extrusion', N'Line A', 1),
(3, N'Cutter 01', N'Cutting', N'Line B', 1),
(4, N'Cutter 02', N'Cutting', N'Line B', 1),
(5, N'Packing 01', N'Packing', N'Line C', 1),
(6, N'Packing 02', N'Packing', N'Line C', 1),
(7, N'Mixer 01', N'Mixing', N'Line D', 1),
(8, N'Mixer 02', N'Mixing', N'Line D', 1);

SET IDENTITY_INSERT dbo.Machines OFF;
GO

-- Insert products with fixed IDs.
SET IDENTITY_INSERT dbo.Products ON;

INSERT INTO dbo.Products (ProductId, ProductName, Category, StandardCycleTimeMinutes)
VALUES
(1, N'Plastic Roll 100m', N'Rolls', 1.20),
(2, N'Plastic Roll 250m', N'Rolls', 1.80),
(3, N'Food Package Small', N'Packaging', 0.75),
(4, N'Food Package Large', N'Packaging', 1.10),
(5, N'Industrial Bag 10kg', N'Bags', 1.50),
(6, N'Industrial Bag 25kg', N'Bags', 2.10),
(7, N'Film Sheet A4', N'Sheets', 0.60),
(8, N'Film Sheet A3', N'Sheets', 0.85);

SET IDENTITY_INSERT dbo.Products OFF;
GO

-- Insert production orders with fixed IDs.
SET IDENTITY_INSERT dbo.ProductionOrders ON;

INSERT INTO dbo.ProductionOrders
(
    OrderId,
    ProductId,
    PlannedQuantity,
    StartDate,
    EndDate,
    Status
)
VALUES
(1, 1, 12000, '2026-01-01', '2026-01-08', N'Closed'),
(2, 2, 9000,  '2026-01-03', '2026-01-12', N'Closed'),
(3, 3, 18000, '2026-01-05', '2026-01-15', N'Closed'),
(4, 4, 15000, '2026-01-10', '2026-01-20', N'Closed'),
(5, 5, 10000, '2026-01-15', '2026-01-28', N'Closed'),
(6, 6, 8500,  '2026-01-20', '2026-02-02', N'Closed'),
(7, 7, 20000, '2026-01-25', '2026-02-08', N'Closed'),
(8, 8, 16000, '2026-02-01', '2026-02-14', N'Closed'),

(9, 1, 14000, '2026-02-05', '2026-02-16', N'Closed'),
(10, 2, 11000, '2026-02-08', '2026-02-20', N'Closed'),
(11, 3, 22000, '2026-02-10', '2026-02-25', N'Closed'),
(12, 4, 17000, '2026-02-14', '2026-02-28', N'Closed'),
(13, 5, 13000, '2026-02-18', '2026-03-05', N'Closed'),
(14, 6, 9500,  '2026-02-22', '2026-03-10', N'Closed'),
(15, 7, 21000, '2026-02-25', '2026-03-12', N'Closed'),
(16, 8, 18000, '2026-03-01', '2026-03-15', N'Closed'),

(17, 1, 15000, '2026-03-05', NULL, N'In Progress'),
(18, 2, 12000, '2026-03-08', NULL, N'In Progress'),
(19, 3, 24000, '2026-03-10', NULL, N'In Progress'),
(20, 4, 18000, '2026-03-12', NULL, N'In Progress'),
(21, 5, 14000, '2026-03-15', NULL, N'In Progress'),
(22, 6, 10000, '2026-03-18', NULL, N'In Progress'),
(23, 7, 22000, '2026-03-20', NULL, N'Open'),
(24, 8, 19000, '2026-03-22', NULL, N'Open');

SET IDENTITY_INSERT dbo.ProductionOrders OFF;
GO

-- Generate production reports for multiple days, machines and shifts.
DECLARE @CurrentDate DATE = '2026-01-01';
DECLARE @EndDate DATE = '2026-06-30';

DECLARE @MachineId INT;
DECLARE @ShiftIndex INT;
DECLARE @ShiftName NVARCHAR(50);
DECLARE @OrderId INT;
DECLARE @ProducedQuantity INT;
DECLARE @RejectedQuantity INT;
DECLARE @OperatorName NVARCHAR(100);

WHILE @CurrentDate <= @EndDate
BEGIN
    SET @MachineId = 1;

    WHILE @MachineId <= 8
    BEGIN
        SET @ShiftIndex = 1;

        WHILE @ShiftIndex <= 3
        BEGIN
            SET @ShiftName =
                CASE @ShiftIndex
                    WHEN 1 THEN N'Morning'
                    WHEN 2 THEN N'Evening'
                    ELSE N'Night'
                END;

            -- Rotate between the 24 production orders.
            SET @OrderId = ((DATEDIFF(DAY, '2026-01-01', @CurrentDate) + @MachineId + @ShiftIndex) % 24) + 1;

            SET @ProducedQuantity =
                350
                + (@MachineId * 25)
                + (@ShiftIndex * 30)
                + (ABS(CHECKSUM(NEWID())) % 180);

            SET @RejectedQuantity =
                CASE
                    WHEN @ShiftName = N'Night' THEN 8 + (ABS(CHECKSUM(NEWID())) % 25)
                    ELSE 3 + (ABS(CHECKSUM(NEWID())) % 18)
                END;

            SET @OperatorName =
                CASE ((@MachineId + @ShiftIndex + DAY(@CurrentDate)) % 6)
                    WHEN 0 THEN N'Avi Cohen'
                    WHEN 1 THEN N'Dana Levi'
                    WHEN 2 THEN N'Yossi Mizrahi'
                    WHEN 3 THEN N'Maya Katz'
                    WHEN 4 THEN N'Noam Peretz'
                    ELSE N'Roni Haddad'
                END;

            INSERT INTO dbo.ProductionReports
            (
                OrderId,
                MachineId,
                ReportDate,
                ShiftName,
                ProducedQuantity,
                RejectedQuantity,
                OperatorName
            )
            VALUES
            (
                @OrderId,
                @MachineId,
                @CurrentDate,
                @ShiftName,
                @ProducedQuantity,
                @RejectedQuantity,
                @OperatorName
            );

            SET @ShiftIndex = @ShiftIndex + 1;
        END

        SET @MachineId = @MachineId + 1;
    END

    SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);
END
GO

-- Generate downtime events.
DECLARE @DowntimeDate DATE = '2026-01-01';
DECLARE @DowntimeMachineId INT;
DECLARE @DowntimeShiftIndex INT;
DECLARE @DowntimeShiftName NVARCHAR(50);
DECLARE @Reason NVARCHAR(100);
DECLARE @MinutesDown INT;

WHILE @DowntimeDate <= '2026-06-30'
BEGIN
    SET @DowntimeMachineId = 1;

    WHILE @DowntimeMachineId <= 8
    BEGIN
        SET @DowntimeShiftIndex = 1;

        WHILE @DowntimeShiftIndex <= 3
        BEGIN
            IF ((DAY(@DowntimeDate) + @DowntimeMachineId + @DowntimeShiftIndex) % 4 = 0)
            BEGIN
                SET @DowntimeShiftName =
                    CASE @DowntimeShiftIndex
                        WHEN 1 THEN N'Morning'
                        WHEN 2 THEN N'Evening'
                        ELSE N'Night'
                    END;

                SET @Reason =
                    CASE ((DAY(@DowntimeDate) + @DowntimeMachineId) % 6)
                        WHEN 0 THEN N'Mechanical Failure'
                        WHEN 1 THEN N'Material Shortage'
                        WHEN 2 THEN N'Setup Change'
                        WHEN 3 THEN N'Quality Issue'
                        WHEN 4 THEN N'Operator Break'
                        ELSE N'Electrical Issue'
                    END;

                SET @MinutesDown = 10 + (ABS(CHECKSUM(NEWID())) % 80);

                INSERT INTO dbo.DowntimeEvents
                (
                    MachineId,
                    ReportDate,
                    ShiftName,
                    Reason,
                    MinutesDown
                )
                VALUES
                (
                    @DowntimeMachineId,
                    @DowntimeDate,
                    @DowntimeShiftName,
                    @Reason,
                    @MinutesDown
                );
            END

            SET @DowntimeShiftIndex = @DowntimeShiftIndex + 1;
        END

        SET @DowntimeMachineId = @DowntimeMachineId + 1;
    END

    SET @DowntimeDate = DATEADD(DAY, 1, @DowntimeDate);
END
GO

-- Generate quality checks.
DECLARE @QualityDate DATE = '2026-01-01';
DECLARE @QualityOrderId INT;
DECLARE @DefectType NVARCHAR(100);
DECLARE @DefectQuantity INT;

WHILE @QualityDate <= '2026-06-30'
BEGIN
    SET @QualityOrderId = ((DATEDIFF(DAY, '2026-01-01', @QualityDate) % 24) + 1);

    SET @DefectType =
        CASE (DAY(@QualityDate) % 5)
            WHEN 0 THEN N'Size Defect'
            WHEN 1 THEN N'Color Defect'
            WHEN 2 THEN N'Sealing Defect'
            WHEN 3 THEN N'Scratch'
            ELSE N'Weight Difference'
        END;

    SET @DefectQuantity = 2 + (ABS(CHECKSUM(NEWID())) % 35);

    INSERT INTO dbo.QualityChecks
    (
        OrderId,
        ReportDate,
        DefectType,
        DefectQuantity
    )
    VALUES
    (
        @QualityOrderId,
        @QualityDate,
        @DefectType,
        @DefectQuantity
    );

    IF DAY(@QualityDate) % 3 = 0
    BEGIN
        SET @QualityOrderId = ((DATEDIFF(DAY, '2026-01-01', @QualityDate) + 5) % 24) + 1;

        SET @DefectType =
            CASE (DAY(@QualityDate) % 4)
                WHEN 0 THEN N'Wrong Label'
                WHEN 1 THEN N'Packaging Damage'
                WHEN 2 THEN N'Contamination'
                ELSE N'Missing Print'
            END;

        SET @DefectQuantity = 1 + (ABS(CHECKSUM(NEWID())) % 20);

        INSERT INTO dbo.QualityChecks
        (
            OrderId,
            ReportDate,
            DefectType,
            DefectQuantity
        )
        VALUES
        (
            @QualityOrderId,
            @QualityDate,
            @DefectType,
            @DefectQuantity
        );
    END

    SET @QualityDate = DATEADD(DAY, 1, @QualityDate);
END
GO

-- Final validation queries.
SELECT COUNT(*) AS MachinesCount FROM dbo.Machines;
SELECT COUNT(*) AS ProductsCount FROM dbo.Products;
SELECT COUNT(*) AS ProductionOrdersCount FROM dbo.ProductionOrders;
SELECT COUNT(*) AS ProductionReportsCount FROM dbo.ProductionReports;
SELECT COUNT(*) AS DowntimeEventsCount FROM dbo.DowntimeEvents;
SELECT COUNT(*) AS QualityChecksCount FROM dbo.QualityChecks;
GO
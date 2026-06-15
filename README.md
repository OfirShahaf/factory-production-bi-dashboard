# Factory Production BI Dashboard

## Project Overview

Factory Production BI Dashboard is a Power BI project that demonstrates an end-to-end Business Intelligence workflow for a manufacturing environment.

The project includes a mock SQL Server database, generated production data, and an interactive Power BI dashboard that analyzes production performance, downtime events, and quality issues.

The goal of this project is to simulate a real factory reporting scenario and show how operational data can be transformed into meaningful business insights.

## Main Goals

This project was built to answer business questions such as:

- How much was produced overall?
- Which departments and machines produce the highest quantity?
- Which products are produced the most?
- What is the rejection rate?
- Which machines have higher rejection percentages?
- What are the main downtime reasons?
- Which shifts are linked to more downtime or quality issues?
- What are the most common defect types?
- Which products have the highest number of defects?

## Tools and Technologies

- SQL Server Express
- SQL Server Management Studio
- Power BI Desktop
- DAX
- Power Query
- SQL

## Project Structure

```text
FactoryProductionBI
│
├── database
│   ├── 01_create_database_and_tables.sql
│   └── 02_insert_sample_data.sql
│
├── powerbi
│   └── FactoryProductionDashboard.pbix
│
├── screenshots
│   ├── executive-overview.png
│   ├── production-analysis.png
│   ├── downtime-analysis.png
│   └── quality-analysis.png
│
└── README.md
```

## Database

The project uses a local SQL Server database named:

```text
FactoryProductionBI
```

The database contains mock manufacturing data for production, downtime, and quality analysis.

### Tables

| Table | Description |
|---|---|
| Machines | Production machines and departments |
| Products | Products manufactured by the factory |
| ProductionOrders | Planned production orders |
| ProductionReports | Actual production reports by date, shift, machine, and order |
| DowntimeEvents | Machine downtime events and downtime reasons |
| QualityChecks | Quality checks and defect quantities |

## Data Model

The Power BI model is based on relationships between production orders, machines, products, production reports, downtime events, and quality checks.

Main relationships:

```text
Products[ProductId] 1 → * ProductionOrders[ProductId]

ProductionOrders[OrderId] 1 → * ProductionReports[OrderId]

ProductionOrders[OrderId] 1 → * QualityChecks[OrderId]

Machines[MachineId] 1 → * ProductionReports[MachineId]

Machines[MachineId] 1 → * DowntimeEvents[MachineId]
```

## Power BI Report Pages

The Power BI report contains four main pages.

## 1. Executive Overview

The Executive Overview page provides a high-level management summary of the factory performance.

### Main KPIs

- Total Produced
- Total Good
- Total Rejected
- Reject %
- Total Downtime Minutes
- Total Defects

### Visuals

- Produced by Department
- Produced by Month
- Downtime by Reason
- Defects by Type

### Filters

- Month
- Department
- Shift

Screenshot:

```text
screenshots/executive-overview.png
```

## 2. Production Analysis

The Production Analysis page focuses on production performance by machine, product, and shift.

### Main KPIs

- Total Produced
- Total Good
- Total Rejected
- Reject %

### Visuals

- Production by Machine
- Production by Product
- Reject % by Machine
- Reject % by Shift

### Filters

- Month
- Department
- Shift

Screenshot:

```text
screenshots/production-analysis.png
```

## 3. Downtime Analysis

The Downtime Analysis page focuses on machine stoppages and downtime behavior.

### Main KPIs

- Total Downtime Minutes
- Downtime Events
- Average Downtime Minutes

### Visuals

- Downtime by Machine
- Downtime by Reason
- Downtime Events by Shift
- Downtime Trend by Month

### Filters

- Month
- Department
- Shift

Screenshot:

```text
screenshots/downtime-analysis.png
```

## 4. Quality Analysis

The Quality Analysis page focuses on quality issues, rejected quantities, and defect analysis.

### Main KPIs

- Total Rejected
- Reject %
- Total Defects
- Defects per 1000 Produced

### Visuals

- Defects by Type
- Defects by Product
- Reject % by Machine
- Reject % by Shift

### Filters

- Month
- Department
- Shift

Screenshot:

```text
screenshots/quality-analysis.png
```

## DAX Measures

The report uses a dedicated `_Measures` table to keep DAX measures organized.

Main measures:

```DAX
Total Produced = SUM(ProductionReports[ProducedQuantity])
```

```DAX
Total Good = SUM(ProductionReports[GoodQuantity])
```

```DAX
Total Rejected = SUM(ProductionReports[RejectedQuantity])
```

```DAX
Reject % =
DIVIDE(
    [Total Rejected],
    [Total Produced],
    0
)
```

```DAX
Total Downtime Minutes = SUM(DowntimeEvents[MinutesDown])
```

```DAX
Downtime Events = COUNTROWS(DowntimeEvents)
```

```DAX
Average Downtime Minutes =
DIVIDE(
    [Total Downtime Minutes],
    [Downtime Events],
    0
)
```

```DAX
Total Defects = SUM(QualityChecks[DefectQuantity])
```

```DAX
Defects per 1000 Produced =
DIVIDE(
    [Total Defects] * 1000,
    [Total Produced],
    0
)
```

## How to Run the Project Locally

### 1. Install Required Tools

Install the following tools:

- SQL Server Express
- SQL Server Management Studio
- Power BI Desktop

### 2. Create the Database

Open SQL Server Management Studio and connect to the local SQL Server instance:

```text
localhost\SQLEXPRESS
```

Create the database:

```sql
CREATE DATABASE FactoryProductionBI;
```

### 3. Create Tables

Run the script:

```text
database/01_create_database_and_tables.sql
```

This script creates all required database tables.

### 4. Insert Sample Data

Run the script:

```text
database/02_insert_sample_data.sql
```

This script inserts mock factory data for production, downtime, and quality analysis.

### 5. Open the Power BI Report

Open the file:

```text
powerbi/FactoryProductionDashboard.pbix
```

If needed, refresh the data connection in Power BI:

```text
Home → Refresh
```

The report is connected to:

```text
Server: localhost\SQLEXPRESS
Database: FactoryProductionBI
```

## Key Learning Points

This project demonstrates:

- Building a mock SQL Server database for BI reporting
- Designing relational tables for manufacturing data
- Loading SQL Server data into Power BI
- Creating relationships between fact and dimension tables
- Building DAX measures
- Creating interactive dashboards with slicers
- Analyzing production, downtime, and quality data
- Presenting operational data in a management-friendly way

## Possible Future Improvements

Possible future improvements include:

- Adding a dedicated Date table
- Adding OEE calculation
- Adding planned vs actual production analysis
- Adding production target tracking
- Adding more realistic downtime patterns
- Adding drill-through pages for machines and products
- Publishing the report to Power BI Service
- Adding a small data entry application for production reports

## Project Status

The project currently includes:

- SQL Server database
- Mock production data
- Power BI data model
- DAX measures
- Four interactive report pages
- Screenshots for documentation

The project is ready to be used as a Power BI portfolio project.

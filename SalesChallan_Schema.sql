/* ============================================================================
   NikunjTextile - Sales Challan Module Schema
   Idempotent creation script for:
     1. dbo.SalesChallanSeries      (Company + Financial Year Challan Series)
     2. dbo.SalesChallanMaster      (Sales Challan Header linked to SaleOrder)
     3. dbo.SalesChallanDetails     (Design-level Challan Rows linked to SaleOrderDetails)
     4. dbo.SalesChallanSubDetails  (Color-Matching Rows linked to SaleOrderSubDetails)
     5. dbo.SubMenuMaster           (Navigation entries for List & Pending Report)
   ============================================================================ */

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* 1. SalesChallanSeries */
IF OBJECT_ID('dbo.SalesChallanSeries', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.SalesChallanSeries (
        SeriesID        INT IDENTITY(1,1) NOT NULL,
        CompanyId       BIGINT NOT NULL,
        FinancialYearID INT NOT NULL,
        Prefix          NVARCHAR(20) NOT NULL,
        FYCode          NVARCHAR(20) NOT NULL,
        LastSeqNo       INT NOT NULL CONSTRAINT DF_SalesChallanSeries_LastSeqNo DEFAULT (0),
        PaddingLength   INT NOT NULL CONSTRAINT DF_SalesChallanSeries_Padding DEFAULT (4),
        IsActive        BIT NOT NULL CONSTRAINT DF_SalesChallanSeries_IsActive DEFAULT (1),
        CreatedDate     DATETIME NOT NULL CONSTRAINT DF_SalesChallanSeries_CreatedDate DEFAULT (GETDATE()),
        CONSTRAINT PK_SalesChallanSeries PRIMARY KEY CLUSTERED (SeriesID),
        CONSTRAINT UQ_SalesChallanSeries_Company_FY UNIQUE (CompanyId, FinancialYearID),
        CONSTRAINT FK_SalesChallanSeries_Company FOREIGN KEY (CompanyId) REFERENCES dbo.CompanyMaster(CompanyId),
        CONSTRAINT FK_SalesChallanSeries_FY FOREIGN KEY (FinancialYearID) REFERENCES dbo.FinancialYearMaster(FinancialYearID),
        CONSTRAINT CK_SalesChallanSeries_LastSeqNo CHECK (LastSeqNo >= 0),
        CONSTRAINT CK_SalesChallanSeries_Padding CHECK (PaddingLength BETWEEN 1 AND 8)
    );
END;
GO

/* 2. SalesChallanMaster */
IF OBJECT_ID('dbo.SalesChallanMaster', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.SalesChallanMaster (
        SalesChallanID      BIGINT IDENTITY(1,1) NOT NULL,
        CompanyId           BIGINT NOT NULL,
        FinancialYearID     INT NOT NULL,
        ChallanNo           NVARCHAR(50) NOT NULL,
        ChallanSeqNo        INT NOT NULL,
        ChallanDate         DATE NOT NULL,
        SaleOrderID         INT NOT NULL,
        PartyId             BIGINT NOT NULL,
        BrokerID            NVARCHAR(50) NULL,
        TransportID         NVARCHAR(50) NULL,
        TotalPcs            DECIMAL(18, 2) NOT NULL CONSTRAINT DF_SalesChallanMaster_TotalPcs DEFAULT (0),
        TotalAmount         DECIMAL(18, 2) NOT NULL CONSTRAINT DF_SalesChallanMaster_TotalAmount DEFAULT (0),
        TermsAndConditions  NVARCHAR(MAX) NULL,
        Remarks             NVARCHAR(500) NULL,
        IsActive            BIT NOT NULL CONSTRAINT DF_SalesChallanMaster_IsActive DEFAULT (1),
        UserAccountId       INT NULL,
        CreatedDate         DATETIME NOT NULL CONSTRAINT DF_SalesChallanMaster_CreatedDate DEFAULT (GETDATE()),
        ModifiedBy          INT NULL,
        ModifiedDate        DATETIME NULL,
        CONSTRAINT PK_SalesChallanMaster PRIMARY KEY CLUSTERED (SalesChallanID),
        CONSTRAINT UQ_SalesChallanMaster_ChallanNo UNIQUE (CompanyId, FinancialYearID, ChallanNo),
        CONSTRAINT FK_SalesChallanMaster_Company FOREIGN KEY (CompanyId) REFERENCES dbo.CompanyMaster(CompanyId),
        CONSTRAINT FK_SalesChallanMaster_FY FOREIGN KEY (FinancialYearID) REFERENCES dbo.FinancialYearMaster(FinancialYearID),
        CONSTRAINT FK_SalesChallanMaster_SaleOrder FOREIGN KEY (SaleOrderID) REFERENCES dbo.SaleOrder(SaleOrderID),
        CONSTRAINT FK_SalesChallanMaster_Party FOREIGN KEY (PartyId) REFERENCES dbo.PartyMaster(PartyId),
        CONSTRAINT CK_SalesChallanMaster_Totals CHECK (TotalPcs >= 0 AND TotalAmount >= 0)
    );

    CREATE NONCLUSTERED INDEX IX_SalesChallanMaster_SaleOrder
        ON dbo.SalesChallanMaster (SaleOrderID, IsActive)
        INCLUDE (CompanyId, ChallanNo, ChallanDate, TotalPcs, TotalAmount);

    CREATE NONCLUSTERED INDEX IX_SalesChallanMaster_Company_Date
        ON dbo.SalesChallanMaster (CompanyId, ChallanDate DESC, IsActive)
        INCLUDE (ChallanNo, SaleOrderID, PartyId, TotalPcs, TotalAmount);

    CREATE NONCLUSTERED INDEX IX_SalesChallanMaster_Party
        ON dbo.SalesChallanMaster (PartyId, IsActive)
        INCLUDE (CompanyId, SaleOrderID, ChallanNo, ChallanDate);
END;
GO

/* 3. SalesChallanDetails */
IF OBJECT_ID('dbo.SalesChallanDetails', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.SalesChallanDetails (
        SalesChallanDetailID BIGINT IDENTITY(1,1) NOT NULL,
        SalesChallanID       BIGINT NOT NULL,
        SaleOrderDetailID    INT NOT NULL,
        DesignID             INT NULL,
        DesignNo             NVARCHAR(100) NOT NULL,
        HSNCode              NVARCHAR(50) NULL,
        Pcs                  DECIMAL(18, 2) NOT NULL CONSTRAINT DF_SalesChallanDetails_Pcs DEFAULT (0),
        Rate                 DECIMAL(18, 2) NOT NULL CONSTRAINT DF_SalesChallanDetails_Rate DEFAULT (0),
        DiscountPerPcs       DECIMAL(18, 2) NOT NULL CONSTRAINT DF_SalesChallanDetails_Discount DEFAULT (0),
        Amount               DECIMAL(18, 2) NOT NULL CONSTRAINT DF_SalesChallanDetails_Amount DEFAULT (0),
        IsActive             BIT NOT NULL CONSTRAINT DF_SalesChallanDetails_IsActive DEFAULT (1),
        CONSTRAINT PK_SalesChallanDetails PRIMARY KEY CLUSTERED (SalesChallanDetailID),
        CONSTRAINT FK_SalesChallanDetails_Master FOREIGN KEY (SalesChallanID) REFERENCES dbo.SalesChallanMaster(SalesChallanID),
        CONSTRAINT FK_SalesChallanDetails_SODetail FOREIGN KEY (SaleOrderDetailID) REFERENCES dbo.SaleOrderDetails(DetailID),
        CONSTRAINT CK_SalesChallanDetails_Values CHECK (Pcs >= 0 AND Rate >= 0 AND DiscountPerPcs >= 0 AND Amount >= 0)
    );

    CREATE NONCLUSTERED INDEX IX_SalesChallanDetails_Master
        ON dbo.SalesChallanDetails (SalesChallanID, IsActive)
        INCLUDE (SaleOrderDetailID, DesignNo, HSNCode, Pcs, Rate, DiscountPerPcs, Amount);

    CREATE NONCLUSTERED INDEX IX_SalesChallanDetails_SODetail
        ON dbo.SalesChallanDetails (SaleOrderDetailID, IsActive)
        INCLUDE (SalesChallanID, Pcs);
END;
GO

/* 4. SalesChallanSubDetails */
IF OBJECT_ID('dbo.SalesChallanSubDetails', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.SalesChallanSubDetails (
        SalesChallanSubDetailID BIGINT IDENTITY(1,1) NOT NULL,
        SalesChallanDetailID    BIGINT NOT NULL,
        SaleOrderSubDetailID    INT NULL,
        ColourID                INT NULL,
        ColourName              NVARCHAR(150) NOT NULL,
        SOQty                   DECIMAL(18, 2) NOT NULL CONSTRAINT DF_SalesChallanSubDetails_SOQty DEFAULT (0),
        ChallanPcs              DECIMAL(18, 2) NOT NULL CONSTRAINT DF_SalesChallanSubDetails_ChallanPcs DEFAULT (0),
        IsManual                BIT NOT NULL CONSTRAINT DF_SalesChallanSubDetails_IsManual DEFAULT (0),
        IsActive                BIT NOT NULL CONSTRAINT DF_SalesChallanSubDetails_IsActive DEFAULT (1),
        CONSTRAINT PK_SalesChallanSubDetails PRIMARY KEY CLUSTERED (SalesChallanSubDetailID),
        CONSTRAINT FK_SalesChallanSubDetails_Detail FOREIGN KEY (SalesChallanDetailID) REFERENCES dbo.SalesChallanDetails(SalesChallanDetailID),
        CONSTRAINT FK_SalesChallanSubDetails_SOSubDetail FOREIGN KEY (SaleOrderSubDetailID) REFERENCES dbo.SaleOrderSubDetails(SubDetailID),
        CONSTRAINT CK_SalesChallanSubDetails_Qty CHECK (SOQty >= 0 AND ChallanPcs >= 0)
    );

    CREATE NONCLUSTERED INDEX IX_SalesChallanSubDetails_Detail
        ON dbo.SalesChallanSubDetails (SalesChallanDetailID, IsActive)
        INCLUDE (SaleOrderSubDetailID, ColourID, ColourName, SOQty, ChallanPcs, IsManual);

    CREATE NONCLUSTERED INDEX IX_SalesChallanSubDetails_SOSubDetail
        ON dbo.SalesChallanSubDetails (SaleOrderSubDetailID, IsActive)
        INCLUDE (SalesChallanDetailID, ChallanPcs);
END;
GO

/* 5. Seed SalesChallanSeries for existing Companies + active Financial Year if missing */
INSERT INTO dbo.SalesChallanSeries (CompanyId, FinancialYearID, Prefix, FYCode, LastSeqNo, PaddingLength, IsActive)
SELECT
    CM.CompanyId,
    FY.FinancialYearID,
    CASE
        WHEN UPPER(LTRIM(RTRIM(CM.CompanyName))) LIKE 'WEAVELANE%' THEN 'WL'
        WHEN UPPER(LTRIM(RTRIM(CM.CompanyName))) LIKE 'NILKANTH%' THEN 'NF'
        WHEN UPPER(LTRIM(RTRIM(CM.CompanyName))) LIKE 'NIKUNJ%' THEN 'NT'
        ELSE UPPER(LEFT(REPLACE(LTRIM(RTRIM(CM.CompanyName)), ' ', ''), 2))
    END AS Prefix,
    CASE
        WHEN LEN(FY.FinancialYear) = 9 AND SUBSTRING(FY.FinancialYear, 5, 1) = '-'
            THEN SUBSTRING(FY.FinancialYear, 3, 2) + '-' + SUBSTRING(FY.FinancialYear, 8, 2)
        ELSE FY.FinancialYear
    END AS FYCode,
    0,
    4,
    1
FROM dbo.CompanyMaster CM
CROSS JOIN dbo.FinancialYearMaster FY
WHERE FY.IsDefault = 1
  AND NOT EXISTS (
      SELECT 1
      FROM dbo.SalesChallanSeries SCS
      WHERE SCS.CompanyId = CM.CompanyId
        AND SCS.FinancialYearID = FY.FinancialYearID
  );
GO

/* 6. Navigation SubMenuMaster entries (idempotent) */
IF NOT EXISTS (SELECT 1 FROM dbo.SubMenuMaster WHERE Controller = 'SalesChallanList' AND Action = 'SalesChallanList')
BEGIN
    INSERT INTO dbo.SubMenuMaster (SubMenu_Id, Menu_Id, SubMenu_Name, SubMenu_Icon, SubMenu_OrderNo, Controller, Action)
    SELECT
        ISNULL(MAX(SubMenu_Id), 0) + 1,
        7,
        'Sales Challan',
        'bi-receipt-cutoff',
        ISNULL((SELECT MAX(SubMenu_OrderNo) FROM dbo.SubMenuMaster WHERE Menu_Id = 7), 0) + 1,
        'SalesChallanList',
        'SalesChallanList'
    FROM dbo.SubMenuMaster;
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.SubMenuMaster WHERE Controller = 'SalesChallanPendingReport' AND Action = 'SalesChallanPendingReport')
BEGIN
    INSERT INTO dbo.SubMenuMaster (SubMenu_Id, Menu_Id, SubMenu_Name, SubMenu_Icon, SubMenu_OrderNo, Controller, Action)
    SELECT
        ISNULL(MAX(SubMenu_Id), 0) + 1,
        6,
        'Sales Challan Pending SO Report',
        'bi-file-earmark-spreadsheet',
        ISNULL((SELECT MAX(SubMenu_OrderNo) FROM dbo.SubMenuMaster WHERE Menu_Id = 6), 0) + 1,
        'SalesChallanPendingReport',
        'SalesChallanPendingReport'
    FROM dbo.SubMenuMaster;
END;
GO

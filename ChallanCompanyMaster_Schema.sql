/* ============================================================================
   NikunjTextile - Challan Company Master Schema & Navigation Script
   Target DB: test_weavelanesoftDBs
   ============================================================================ */

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo.ChallanCompanyMaster', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.ChallanCompanyMaster
    (
        ChallanCompanyId    BIGINT IDENTITY(1,1) NOT NULL,
        CompanyName         NVARCHAR(100) NULL,
        MobileNo            NVARCHAR(15) NOT NULL,
        AlterMobileNo       NVARCHAR(15) NULL,
        Email               NVARCHAR(100) NULL,
        BusinessAddress     NVARCHAR(500) NULL,
        GSTIN               NVARCHAR(20) NULL,
        [State]             VARCHAR(50) NULL,
        BusinessType        VARCHAR(50) NULL,
        BusinessCategory    VARCHAR(50) NULL,
        BusinessDescription VARCHAR(250) NULL,
        BankName            VARCHAR(100) NULL,
        ACNo                NVARCHAR(20) NULL,
        IFSC                NVARCHAR(20) NULL,
        CompanyLogo         NVARCHAR(100) NULL,
        [Sign]              NVARCHAR(100) NULL,
        is_default          TINYINT NULL CONSTRAINT DF_ChallanCompanyMaster_is_default DEFAULT (0),
        UserAccountId       BIGINT NULL,
        BarcodeTitle        NVARCHAR(15) NULL,
        SetCreditPercentage DECIMAL(18, 2) NULL,
        SupportNumber       VARCHAR(10) NULL,
        CONSTRAINT PK_ChallanCompanyMaster PRIMARY KEY CLUSTERED (ChallanCompanyId ASC)
    );
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM dbo.SubMenuMaster
    WHERE Controller = 'ChallanCompanyMaster' AND Action = 'ChallanCompanyMaster'
)
BEGIN
    INSERT INTO dbo.SubMenuMaster
    (
        SubMenu_Id,
        Menu_Id,
        SubMenu_Name,
        SubMenu_Icon,
        SubMenu_OrderNo,
        Action,
        Controller,
        FormColor
    )
    SELECT
        ISNULL(MAX(SubMenu_Id), 0) + 1,
        5,
        'Challan Company Master',
        'bi bi-building-check',
        ISNULL((SELECT MAX(SubMenu_OrderNo) FROM dbo.SubMenuMaster WHERE Menu_Id = 5), 0) + 1,
        'ChallanCompanyMaster',
        'ChallanCompanyMaster',
        '#F8FAFC'
    FROM dbo.SubMenuMaster;
END;
GO

/* Point SalesChallanSeries & SalesChallanMaster CompanyId FKs to dbo.ChallanCompanyMaster */
IF EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'FK_SalesChallanSeries_Company'
      AND referenced_object_id = OBJECT_ID('dbo.CompanyMaster')
)
BEGIN
    ALTER TABLE dbo.SalesChallanSeries DROP CONSTRAINT FK_SalesChallanSeries_Company;
END;
GO

IF OBJECT_ID('dbo.SalesChallanSeries', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_SalesChallanSeries_Company')
BEGIN
    ALTER TABLE dbo.SalesChallanSeries WITH CHECK
        ADD CONSTRAINT FK_SalesChallanSeries_Company
        FOREIGN KEY (CompanyId) REFERENCES dbo.ChallanCompanyMaster(ChallanCompanyId);
END;
GO

IF EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'FK_SalesChallanMaster_Company'
      AND referenced_object_id = OBJECT_ID('dbo.CompanyMaster')
)
BEGIN
    ALTER TABLE dbo.SalesChallanMaster DROP CONSTRAINT FK_SalesChallanMaster_Company;
END;
GO

IF OBJECT_ID('dbo.SalesChallanMaster', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_SalesChallanMaster_Company')
BEGIN
    ALTER TABLE dbo.SalesChallanMaster WITH NOCHECK
        ADD CONSTRAINT FK_SalesChallanMaster_Company
        FOREIGN KEY (CompanyId) REFERENCES dbo.ChallanCompanyMaster(ChallanCompanyId);
END;
GO

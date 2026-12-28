/* ============================================================================
   NikunjTextile - Sales Challan Crystal Report Stored Procedures
   Matches the exact schema expected by Reports\SalesChallanReport.rpt
   ============================================================================ */

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE [test_weavelanesoftDBs].[SPR_GetSalesChallan]
(
    @SalesChallanID BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        SCM.SalesChallanID AS SaleOrderID,
        SCM.CreatedDate AS DateAndTime,
        SCM.ChallanNo AS OrderNo,
        CONVERT(VARCHAR(10), SCM.ChallanDate, 105) AS OrderDate,

        SCM.PartyId AS PartyID,
        PM.PartyName,
        PM.BillingAddress,
        PM.MobileNo AS PartyMobileNo,
        PM.GSTIN AS PartyGSTIN,
        PM.[State] AS PartyState,
        PM.City AS PartyCity,
        PM.Pincode AS PartyPincode,

        BM.BrokerCode,
        BM.BrokerName,

        SCM.TransportID,
        TPM.TransportName,
        TPM.GSTNo AS TransportGST,

        CAST(0 AS DECIMAL(18,2)) AS MarkupPercent,

        ISNULL(D.TotalQty, 0) AS TotalQty,
        ISNULL(D.TotalAmount, 0) AS TotalAmount,

        ISNULL(SO.DiscountPercent, 0) AS DiscountPercent,
        Calc.DiscountAmount,

        Calc.TaxableAmount,
        ISNULL(SO.GSTPercent, 0) AS GSTPercent,
        Calc.GSTAmount,

        Calc.RoundOff,
        Calc.NetAmount,
        dbo.fn_NumberToWordsIndian(Calc.NetAmount) AS AmountInWords,

        ISNULL(SCM.Remarks, '') AS Remark,
        SCM.UserAccountId,
        SCM.FinancialYearID,
        SCM.CompanyId,

        CM.CompanyName,
        CM.BusinessAddress,
        CM.GSTIN AS CompanyGSTIN,
        CM.MobileNo AS CompanyMobileNo,
        CM.[State] AS CompanyState,
        CM.Email,

        CM.BankName,
        CM.ACNo,
        CM.IFSC
    FROM dbo.SalesChallanMaster SCM
    LEFT JOIN dbo.SaleOrder SO ON SO.SaleOrderID = SCM.SaleOrderID
    LEFT JOIN dbo.PartyMaster PM ON SCM.PartyId = PM.PartyId
    LEFT JOIN dbo.BrokerMaster BM ON SCM.BrokerID = CAST(BM.BrokerCode AS NVARCHAR(50))
    LEFT JOIN dbo.TransportMaster TPM ON SCM.TransportID = CAST(TPM.TransportCode AS NVARCHAR(50))
    LEFT JOIN dbo.ChallanCompanyMaster CM ON SCM.CompanyId = CM.ChallanCompanyId
    OUTER APPLY
    (
        SELECT
            SUM(ISNULL(SCD.Pcs, 0)) AS TotalQty,
            SUM(ISNULL(SCD.Pcs, 0) * ISNULL(SCD.Rate, 0)) AS TotalAmount
        FROM dbo.SalesChallanDetails SCD
        WHERE SCD.SalesChallanID = SCM.SalesChallanID AND SCD.IsActive = 1
    ) D
    CROSS APPLY
    (
        SELECT CAST(ISNULL(D.TotalAmount, 0) * ISNULL(SO.DiscountPercent, 0) / 100.0 AS DECIMAL(18,2)) AS DiscountAmount
    ) Disc
    CROSS APPLY
    (
        SELECT
            Disc.DiscountAmount,
            CAST(ISNULL(D.TotalAmount, 0) - Disc.DiscountAmount AS DECIMAL(18,2)) AS TaxableAmount
    ) T
    CROSS APPLY
    (
        SELECT
            T.DiscountAmount,
            T.TaxableAmount,
            CAST(T.TaxableAmount * ISNULL(SO.GSTPercent, 0) / 100.0 AS DECIMAL(18,2)) AS GSTAmount
    ) G
    CROSS APPLY
    (
        SELECT
            G.DiscountAmount,
            G.TaxableAmount,
            G.GSTAmount,
            CAST(ROUND(G.TaxableAmount + G.GSTAmount, 0) AS DECIMAL(18,2)) AS NetAmount,
            CAST(ROUND(G.TaxableAmount + G.GSTAmount, 0) - (G.TaxableAmount + G.GSTAmount) AS DECIMAL(18,2)) AS RoundOff
    ) Calc
    WHERE SCM.SalesChallanID = @SalesChallanID AND SCM.IsActive = 1;
END;
GO

CREATE OR ALTER PROCEDURE [test_weavelanesoftDBs].[SPR_GetSalesChallanDetails]
(
    @SalesChallanID BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        SCD.SalesChallanDetailID AS DetailID,
        SCD.SalesChallanID AS SaleOrderID,
        SCD.DesignID,
        SCD.DesignNo,

        CASE
            WHEN ISNULL(NULLIF(FirstColorPhoto.ColorMatchingPhoto, ''), '') <> ''
                THEN LTRIM(RTRIM(FirstColorPhoto.ColorMatchingPhoto))
            WHEN ISNULL(NULLIF(DEFM.PhotoOfDesign, ''), '') <> ''
                THEN LTRIM(RTRIM(DEFM.PhotoOfDesign))
            ELSE ''
        END AS PhotoOfDesign,

        CASE
            WHEN ISNULL(NULLIF(FirstColorPhoto.ColorMatchingPhoto, ''), '') <> ''
                THEN 'D:\Inetpub\vhosts\chetnanitaxconsultancy.com\weavelanesoft.in\' + LTRIM(RTRIM(FirstColorPhoto.ColorMatchingPhoto))
            WHEN ISNULL(NULLIF(DEFM.PhotoOfDesign, ''), '') <> ''
                THEN 'D:\Inetpub\vhosts\chetnanitaxconsultancy.com\weavelanesoft.in\' + LTRIM(RTRIM(DEFM.PhotoOfDesign))
            ELSE ''
        END AS ImagePath,

        ISNULL(SCD.HSNCode, DEFM.HSNCode) AS HSNCode,
        SOD.ItemType,
        TM.[Type] AS TypeName,
        (SELECT COUNT(*) FROM dbo.SalesChallanSubDetails C WHERE C.SalesChallanDetailID = SCD.SalesChallanDetailID AND C.IsActive = 1) AS NoOfColours,

        Colors = STUFF((
            SELECT
                CHAR(13) + CHAR(10)
                + ISNULL(SCSD.ColourName, '')
                + ' - '
                + CAST(CAST(ISNULL(SCSD.ChallanPcs, 0) AS DECIMAL(18,2)) AS VARCHAR(20))
            FROM dbo.SalesChallanSubDetails SCSD
            WHERE SCSD.SalesChallanDetailID = SCD.SalesChallanDetailID AND SCSD.IsActive = 1
            ORDER BY SCSD.SalesChallanSubDetailID
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 2, ''),

        ISNULL(SCD.Pcs, 0) AS Qty,
        ISNULL(SCD.Rate, 0) AS Rate,
        CAST(ISNULL(SCD.Pcs, 0) * ISNULL(SCD.Rate, 0) AS DECIMAL(18,2)) AS Amount,
        SOD.DesignColorMatchingID,
        ISNULL(SCD.Rate, 0) AS BrokerRate
    FROM dbo.SalesChallanDetails SCD
    LEFT JOIN dbo.SaleOrderDetails SOD ON SOD.DetailID = SCD.SaleOrderDetailID
    LEFT JOIN dbo.TypeMaster TM ON SOD.ItemType = TM.TypeID
    LEFT JOIN dbo.DesignEntryFormMaster DEFM
        ON (SCD.DesignID = DEFM.DesignEntryFormID OR LTRIM(RTRIM(SCD.DesignNo)) = LTRIM(RTRIM(DEFM.DesignNo)))
    OUTER APPLY
    (
        SELECT TOP 1 DCMD.ColorMatchingPhoto
        FROM dbo.SalesChallanSubDetails SCSD2
        INNER JOIN dbo.DesignColorMatchingDetails DCMD
            ON SCSD2.ColourID = DCMD.DesignColorMatchingDetailsID
        WHERE SCSD2.SalesChallanDetailID = SCD.SalesChallanDetailID AND SCSD2.IsActive = 1
        ORDER BY SCSD2.SalesChallanSubDetailID ASC
    ) FirstColorPhoto
    WHERE SCD.SalesChallanID = @SalesChallanID AND SCD.IsActive = 1
    ORDER BY SCD.SalesChallanDetailID;
END;
GO

CREATE OR ALTER PROCEDURE [test_weavelanesoftDBs].[SPR_GetSalesChallanAdditionalCharges]
(
    @SalesChallanID BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        SaleOrderID = CAST(@SalesChallanID AS INT),
        AdditionalCharges = CAST('' AS NVARCHAR(MAX));
END;
GO

CREATE OR ALTER PROCEDURE [test_weavelanesoftDBs].[SPR_GetSalesChallanColors]
(
    @DetailID BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        SCSD.SalesChallanSubDetailID AS SubDetailID,
        SCSD.SalesChallanDetailID AS DetailID,
        SCSD.ColourID,
        SCSD.ColourName,
        ISNULL(SCSD.ChallanPcs, 0) AS Qty
    FROM dbo.SalesChallanSubDetails SCSD
    WHERE SCSD.SalesChallanDetailID = @DetailID AND SCSD.IsActive = 1
    ORDER BY SCSD.SalesChallanSubDetailID;
END;
GO

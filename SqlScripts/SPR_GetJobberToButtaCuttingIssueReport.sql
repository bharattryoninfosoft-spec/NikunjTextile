CREATE OR ALTER PROCEDURE [dbo].[SPR_GetJobberToButtaCuttingIssueReport]
    @ProcessTransactionID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    SELECT
        -- Company Header
        ISNULL(CM.CompanyId, 0) AS CompanyId,
        ISNULL(CM.CompanyName, '') AS CompanyName,
        ISNULL(CM.BusinessAddress, '') AS CompanyAddress,
        ISNULL(CM.GSTIN, '') AS CompanyGSTIN,
        ISNULL(CM.MobileNo, '') AS CompanyMobile,

        -- Challan Header
        PTM.ProcessTransactionID,
        ISNULL(PTM.ProcessTransactionNo, '') AS ChallanNo,
        CONVERT(VARCHAR(10), PTM.TransactionDate, 105) AS ChallanDate,
        PTM.TransactionDate AS ChallanDateTime,
        ISNULL(PTM.TransactionType, 'ISSUE') AS TransactionType,
        ISNULL(PM.ProcessName, 'BUTTA CUTTING') AS ProcessName,
        ISNULL(PTM.Remark, '') AS JobType,

        -- From Jobber
        ISNULL(PTM.FromPartyID, 0) AS FromPartyID,
        ISNULL(NULLIF(PTM.FromPartyName, ''), ISNULL(FromJM.PartyName, '')) AS FromPartyName,
        ISNULL(FromJM.BillingAddress, '') AS FromAddress,
        ISNULL(FromJM.MobileNumber, '') AS FromMobile,
        ISNULL(FromJM.Gstin, '') AS FromGSTIN,

        -- To Processor (Party)
        ISNULL(PTM.ToPartyID, 0) AS PartyId,
        ISNULL(NULLIF(PTM.ToPartyName, ''), ISNULL(ToJM.PartyName, '')) AS PartyName,
        ISNULL(ToJM.BillingAddress, '') AS Address,
        ISNULL(ToJM.MobileNumber, '') AS PartyMobile,
        ISNULL(ToJM.Gstin, '') AS PartyGSTIN,

        -- Detail Rows
        ROW_NUMBER() OVER (ORDER BY PTD.ProcessTransactionDetailID ASC) AS SrNo,
        PTD.ProcessTransactionDetailID,
        ISNULL(PTD.SlipNo, '') AS SlipNo,
        ISNULL(CAST(PTD.MachineNumber AS VARCHAR(20)), '') AS MachineNumber,
        ISNULL(PTD.DesignNo, '') AS DesignNo,
        ISNULL(PTD.ColourMatchingName, '') AS ColourMatchingName,
        CAST(ISNULL(PTD.IssuePCS, ISNULL(PTD.PCS, 0)) AS DECIMAL(18,2)) AS IssuePCS,
        CAST(ISNULL(PTD.ReceivePCS, 0) AS DECIMAL(18,2)) AS ReceivePCS,
        CAST(ISNULL(PTD.ShortPCS, 0) AS DECIMAL(18,2)) AS ShortPCS,

        -- Totals
        COUNT(PTD.ProcessTransactionDetailID) OVER() AS TotalSlips,
        CAST(SUM(ISNULL(PTD.IssuePCS, ISNULL(PTD.PCS, 0))) OVER() AS DECIMAL(18,2)) AS TotalIssuePCS,
        CAST(SUM(ISNULL(PTD.ReceivePCS, 0)) OVER() AS DECIMAL(18,2)) AS TotalReceivePCS,
        CAST(SUM(ISNULL(PTD.ShortPCS, 0)) OVER() AS DECIMAL(18,2)) AS TotalShortPCS

    FROM dbo.ProcessTransactionMaster PTM WITH (NOLOCK)
    INNER JOIN dbo.ProcessTransactionDetail PTD WITH (NOLOCK)
        ON PTD.ProcessTransactionID = PTM.ProcessTransactionID
       AND ISNULL(PTD.IsActive, 1) = 1
    LEFT JOIN dbo.ProcessMaster PM WITH (NOLOCK)
        ON PM.ProcessID = PTM.ProcessID
    LEFT JOIN dbo.JobberMaster FromJM WITH (NOLOCK)
        ON FromJM.Id = PTM.FromPartyID
    LEFT JOIN dbo.JobberMaster ToJM WITH (NOLOCK)
        ON ToJM.Id = PTM.ToPartyID
    OUTER APPLY (
        SELECT TOP (1)
            C.CompanyId,
            C.CompanyName,
            C.BusinessAddress,
            C.GSTIN,
            C.MobileNo
        FROM dbo.CompanyMaster C WITH (NOLOCK)
        WHERE (ISNULL(PTM.CompanyId, 0) > 0 AND C.CompanyId = PTM.CompanyId)
           OR (ISNULL(PTM.CompanyId, 0) = 0 AND ISNULL(C.is_default, 0) = 1)
        ORDER BY C.is_default DESC, C.CompanyId ASC
    ) CM
    WHERE PTM.ProcessTransactionID = @ProcessTransactionID
    ORDER BY PTD.ProcessTransactionDetailID ASC;
END;
GO

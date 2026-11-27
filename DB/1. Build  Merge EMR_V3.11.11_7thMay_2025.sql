--START: Devendra 6-may-2025 Removed hardcoded HospitalId for insert master data in ACC_MST_FiscalYear 
GO
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS  
           WHERE TABLE_NAME = 'ACC_MST_FiscalYears' AND COLUMN_NAME = 'Old_FiscalYearId')  
BEGIN  
    ALTER TABLE ACC_MST_FiscalYears DROP COLUMN Old_FiscalYearId;  
END  
GO
-- END: Bikesh 10-Feb-2025 Remove Old_FiscalYearId  from master table

-- Start: Bikesh 10-Feb-2025 Remove The Dependecies of Depreciated column Old_FiscalYearId
GO
DROP PROCEDURE IF EXISTS SP_ACC_AddNewAccountTenant
GO
CREATE PROCEDURE SP_ACC_AddNewAccountTenant  
  @HospitalShortCode VARCHAR(100)='',
  @HospitalLongName VARCHAR(200)='',
  @SectionIds VARCHAR(100) = '',
  @EmployeeId INT = 1
AS
/* ***********************************************************************
S.No.    UpdatedBy/Date                  Remarks
-------------------------------------------------------------------------
1.       DevN 15th May'24                Script to Add New Account Tenant.
2.		 Bikesh 10th Feb'25				 Removed Old_FiscalYearId reference as it is removed from the master table.
3.       Devendra 6th May'25             Removed hardcoded HospitalId for insert master data in ACC_MST_FiscalYear 
************************************************************************ */
BEGIN
BEGIN TRY
	BEGIN TRANSACTION
	DECLARE @ApplicationId INT;
	SELECT @ApplicationId = ApplicationId FROM RBAC_Application WHERE ApplicationCode='ACC-TENANT'

	--Insert Hospital Permission.
	IF NOT EXISTS(SELECT * FROM RBAC_Permission WHERE ApplicationId = @ApplicationId AND PermissionName='acc-hospital-'+@HospitalShortCode)
	BEGIN
		INSERT INTO RBAC_Permission(PermissionName,ApplicationId,CreatedBy,CreatedOn,IsActive)
		VALUES('acc-hospital-'+@HospitalShortCode,@ApplicationId,@EmployeeId,GETDATE(),1)
	END
	
	--Insert Hospital Info.
	IF NOT EXISTS(SELECT * FROM ACC_MST_Hospital WHERE HospitalShortName=@HospitalShortCode)
	BEGIN
		INSERT INTO ACC_MST_Hospital(HospitalShortName,HospitalLongName,IsActive,PermissionId)
		VALUES(@HospitalShortCode,@HospitalLongName,1,(SELECT PermissionId FROM RBAC_Permission WHERE ApplicationId = @ApplicationId AND PermissionName='acc-hospital-'+@HospitalShortCode))
	END

	DECLARE @HospitalId INT;
	SELECT @HospitalId= HospitalId FROM ACC_MST_Hospital WHERE HospitalShortName=@HospitalShortCode

	--Insert SectionList
	IF NOT EXISTS(SELECT * FROM ACC_MST_SectionList)
	BEGIN
	DELETE FROM ACC_MST_SectionList
	DBCC CHECKIDENT	('ACC_MST_SectionList','RESEED',0);

	SET IDENTITY_INSERT [dbo].[ACC_MST_SectionList] ON 
	INSERT [dbo].[ACC_MST_SectionList] ([Id], [SectionId], [SectionName], [SectionCode], [HospitalId], [IsDefault], [IsActive])
		VALUES 
		(1, 1, N'Inventory',	    N'INV',   @HospitalId, 0, 1),
		(2, 2, N'Billing',			N'BL',    @HospitalId, 1, 1),
		(3, 3, N'Pharmacy',			N'PH',    @HospitalId, 0, 1),
		(4, 4, N'Manual_Voucher',   N'',      @HospitalId, 0, 1),
		(5, 5, N'Incentive',		N'INCTV', @HospitalId, 0, 1)			
	
	SET IDENTITY_INSERT [dbo].[ACC_MST_SectionList] OFF
	END

	--Insert FiscalYear
	IF NOT EXISTS(SELECT * FROM ACC_MST_FiscalYears)
	BEGIN
	DELETE FROM ACC_MST_FiscalYears
	--DBCC CHECKIDENT	('ACC_MST_FiscalYears','RESEED',0);

	--SET IDENTITY_INSERT [dbo].[ACC_MST_FiscalYears] ON 
	INSERT [dbo].[ACC_MST_FiscalYears] ([FiscalYearName], [StartDate], [EndDate], [CreatedOn], [CreatedBy], [IsActive], [NpFiscalYearName], [IsClosed],  [HospitalId], [FiscalYearId])
	VALUES ( N'2074/2075', CAST(N'2017-07-16T00:00:00.000' AS DateTime), CAST(N'2018-07-16T23:59:59.997' AS DateTime),  GETDATE() , @EmployeeId, 1, N'2074/75', 0,@HospitalId, 1),
		   ( N'2075/2076', CAST(N'2018-07-17T00:00:00.000' AS DateTime), CAST(N'2019-07-16T23:59:59.997' AS DateTime),  GETDATE() , @EmployeeId, 1, N'2075/76', 0, @HospitalId, 2),
		   (N'2076/2077', CAST(N'2019-07-17T00:00:00.000' AS DateTime), CAST(N'2020-07-15T23:59:59.997' AS DateTime),  GETDATE() , @EmployeeId, 1, N'2076/77', 0, @HospitalId, 3),
		   (N'2077/2078', CAST(N'2020-07-16T00:00:00.000' AS DateTime), CAST(N'2021-07-15T23:59:59.997' AS DateTime),  GETDATE() , @EmployeeId, 1, N'2077/78', 0, @HospitalId, 4),
		   (N'2078/2079', CAST(N'2021-07-16T00:00:00.000' AS DateTime), CAST(N'2022-07-16T23:59:59.997' AS DateTime),  GETDATE() , @EmployeeId, 1, N'2078/79', 0, @HospitalId, 5),
		   (N'2079/2080', CAST(N'2022-07-17T00:00:00.000' AS DateTime), CAST(N'2023-07-16T23:59:59.997' AS DateTime),  GETDATE() , @EmployeeId, 1, N'2079/80', 0, @HospitalId, 6),
		   (N'2080/2081', CAST(N'2023-07-17T00:00:00.000' AS DateTime), CAST(N'2024-07-15T23:59:59.997' AS DateTime),  GETDATE() , @EmployeeId, 1, N'2080/81', 0, @HospitalId, 7),
		   (N'2081/2082', CAST(N'2024-07-16T00:00:00.000' AS DateTime), CAST(N'2025-07-15T23:59:59.997' AS DateTime),  GETDATE() , @EmployeeId, 1, N'2081/82', 0, @HospitalId, 8),
		   (N'2082/2083', CAST(N'2025-07-16T00:00:00.000' AS DateTime), CAST(N'2026-07-16T23:59:59.997' AS DateTime),  GETDATE() , @EmployeeId, 1, N'2082/83', 0, @HospitalId, 9),
		   (N'2083/2084', CAST(N'2026-07-17T00:00:00.000' AS DateTime), CAST(N'2027-07-16T23:59:59.997' AS DateTime), GETDATE() , @EmployeeId, 1, N'2083/84', 0, @HospitalId, 10),
		   (N'2084/2085', CAST(N'2027-07-17T00:00:00.000' AS DateTime), CAST(N'2028-07-15T23:59:59.997' AS DateTime), GETDATE() , @EmployeeId, 1, N'2084/85', 0, @HospitalId, 11),
		   (N'2085/2086', CAST(N'2028-07-16T00:00:00.000' AS DateTime), CAST(N'2029-07-15T23:59:59.997' AS DateTime), GETDATE() , @EmployeeId, 1, N'2085/86', 0, @HospitalId, 12),
		   (N'2086/2087', CAST(N'2029-07-16T00:00:00.000' AS DateTime), CAST(N'2030-07-16T23:59:59.997' AS DateTime), GETDATE() , @EmployeeId, 1, N'2086/87', 0, @HospitalId, 13),
		   (N'2087/2088', CAST(N'2030-07-17T00:00:00.000' AS DateTime), CAST(N'2031-07-17T23:59:59.997' AS DateTime), GETDATE() , @EmployeeId, 1, N'2087/88', 0, @HospitalId, 14)

	--SET IDENTITY_INSERT [dbo].[ACC_MST_FiscalYears] OFF
	END

	--Update FiscalYear
	UPDATE ACC_MST_FiscalYears SET IsActive=0 WHERE FiscalYearId < 	(SELECT FiscalYearId FROM ACC_MST_FiscalYears WHERE CONVERT(DATE,GETDATE()) BETWEEN CONVERT(DATE,StartDate) AND CONVERT(DATE,EndDate))

	--Insert Vouchers
	INSERT INTO ACC_MST_Vouchers ([VoucherName],[CreatedOn], [CreatedBy], [IsActive], [VoucherCode], [ISCopyDescription],HospitalId)
		VALUES ('Purchase Voucher',  GETDATE(), @EmployeeId, 1, 'PV',   0, @HospitalId),
		       ('Sales Voucher',     GETDATE(), @EmployeeId, 1, 'SV',   0, @HospitalId),
		       ('Journal Voucher',   GETDATE(), @EmployeeId, 1, 'JV',   0, @HospitalId),
		       ('Payment Voucher',   GETDATE(), @EmployeeId, 1, 'PMTV', 1, @HospitalId),
		       ('Receipt Voucher',   GETDATE(), @EmployeeId, 1, 'RV',   0, @HospitalId),
		       ('Contra Voucher',    GETDATE(), @EmployeeId, 1, 'CV',   0, @HospitalId),
		       ('Credit Note',       GETDATE(), @EmployeeId, 1, 'CN',   0, @HospitalId),
		       ('Debit Note',        GETDATE(), @EmployeeId, 1, 'DN',   0, @HospitalId)

	--Insert PrimaryGroup
	IF NOT EXISTS(SELECT * FROM ACC_MST_PrimaryGroup WHERE HospitalId =@HospitalId)
	BEGIN
		INSERT INTO ACC_MST_PrimaryGroup ([PrimaryGroupCode], [PrimaryGroupName], [IsActive], [CreatedOn], [CreatedBy],HospitalId)
		VALUES ('REVENUE',     'Revenue',     1, GETDATE(), @EmployeeId, @HospitalId),
		       ('EXPENSES',    'Expenses',    1, GETDATE(), @EmployeeId, @HospitalId),
		       ('ASSETS',      'Assets',      1, GETDATE(), @EmployeeId, @HospitalId),
		       ('LIABILITIES', 'Liabilities', 1, GETDATE(), @EmployeeId, @HospitalId)
	END

	--Insert ChartOfAccounts
	INSERT ACC_MST_ChartOfAccounts ([ChartOfAccountName], [COACode], [PrimaryGroupId], [CreatedOn], [CreatedBy], [IsActive],[HospitalId],[IsSystemDefault])
		VALUES ('Direct Expense',        'EXPENSES_DIRECTEXPENSE',         (SELECT TOP 1 PrimaryGroupId FROM  ACC_MST_PrimaryGroup WHERE PrimaryGroupCode='EXPENSES' AND HospitalId = @HospitalId),    GETDATE(), 1, @EmployeeId,@HospitalId,1),
		       ('Direct Income',         'REVENUE_DIRECTINCOME',           (SELECT TOP 1 PrimaryGroupId FROM  ACC_MST_PrimaryGroup WHERE PrimaryGroupCode='REVENUE' AND HospitalId = @HospitalId),     GETDATE(), 1, @EmployeeId,@HospitalId,1),
		       ('Indirect Expenses',     'EXPENSES_INDIRECTEXPENSE',       (SELECT TOP 1 PrimaryGroupId FROM  ACC_MST_PrimaryGroup WHERE PrimaryGroupCode='EXPENSES' AND HospitalId = @HospitalId),    GETDATE(), 1, @EmployeeId,@HospitalId,1),
		       ('Indirect Income',       'REVENUE_INDIRECTINCOME',         (SELECT TOP 1 PrimaryGroupId FROM  ACC_MST_PrimaryGroup WHERE PrimaryGroupCode='REVENUE' AND HospitalId = @HospitalId),     GETDATE(), 1, @EmployeeId,@HospitalId,1),
		       ('Purchase',              'EXPENSES_PURCHASE',              (SELECT TOP 1 PrimaryGroupId FROM  ACC_MST_PrimaryGroup WHERE PrimaryGroupCode='EXPENSES' AND HospitalId = @HospitalId),    GETDATE(), 1, @EmployeeId,@HospitalId,1),
		       ('Capital and Equity',    'LIABILITIES_CAPITALANDEQUITY',   (SELECT TOP 1 PrimaryGroupId  FROM ACC_MST_PrimaryGroup WHERE PrimaryGroupCode='LIABILITIES' AND HospitalId = @HospitalId), GETDATE(), 1, @EmployeeId,@HospitalId,1),
			   ('Current Assets',        'ASSETS_CURRENTASSETS',           (SELECT TOP 1 PrimaryGroupId FROM  ACC_MST_PrimaryGroup WHERE PrimaryGroupCode='ASSETS' AND HospitalId = @HospitalId),      GETDATE(), 1, @EmployeeId,@HospitalId,1),
			   ('Current Liabilities',   'LIABILITIES_CURRENTLIABILITIES', (SELECT TOP 1 PrimaryGroupId FROM  ACC_MST_PrimaryGroup WHERE PrimaryGroupCode='LIABILITIES' AND HospitalId = @HospitalId), GETDATE(), 1, @EmployeeId,@HospitalId,1),
			   ('Long Term Liabilities', 'LIABILITIES_LONGTERMLIABILITIES',(SELECT TOP 1 PrimaryGroupId FROM  ACC_MST_PrimaryGroup WHERE PrimaryGroupCode='LIABILITIES' AND HospitalId = @HospitalId), GETDATE(), 1, @EmployeeId,@HospitalId,1),
			   ('Fixed Assets',          'ASSETS_FIXEDASSETS',             (SELECT TOP 1 PrimaryGroupId FROM  ACC_MST_PrimaryGroup WHERE PrimaryGroupCode='ASSETS' AND HospitalId = @HospitalId),      GETDATE(), 1, @EmployeeId,@HospitalId,1)

	--Insert LedgerGroup
	ALTER TABLE ACC_MST_LedgerGroup DISABLE TRIGGER TRG_Update_LedgerGroup
	INSERT [dbo].[ACC_MST_LedgerGroup] ([PrimaryGroup], [COA], [LedgerGroupName], [CreatedBy], [CreatedOn], [IsActive],[Name], [Code], [HospitalId], [COAId],[IsSystemDefault]) 
	VALUES ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='ASSETS'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='ASSETS_CURRENTASSETS'),					'Sundry Debtors',                @EmployeeId, GETDATE(), 1, 'ACA_SUNDRY_DEBTORS',               '401', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='ASSETS_CURRENTASSETS'),1),
	       ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='LIABILITIES'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='LIABILITIES_CURRENTLIABILITIES'),	'CONSULTANT (CREDIT A/C)',       @EmployeeId, GETDATE(), 1, 'LCL_CONSULTANT_(CREDIT_A/C)',      '402', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='LIABILITIES_CURRENTLIABILITIES'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='LIABILITIES'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='LIABILITIES_CURRENTLIABILITIES'),	'Sundry Creditors',              @EmployeeId, GETDATE(), 1, 'LCL_SUNDRY_CREDITORS',             '403', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='LIABILITIES_CURRENTLIABILITIES'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='LIABILITIES'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='LIABILITIES_CAPITALANDEQUITY'),	'RESERVE AND SURPLUSES',         @EmployeeId, GETDATE(), 1, 'LSE_RESERVE_AND_SURPLUSES',        '404', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='LIABILITIES_CAPITALANDEQUITY'),1),
	       ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='ASSETS'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='ASSETS_CURRENTASSETS'),					'Bank',                          @EmployeeId, GETDATE(), 1, 'ACA_BANK',                         '405', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='ASSETS_CURRENTASSETS'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='ASSETS'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='ASSETS_CURRENTASSETS'),					'Cash In Hand',                  @EmployeeId, GETDATE(), 1, 'ACA_CASH_IN_HAND',                 '406', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='ASSETS_CURRENTASSETS'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='ASSETS'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='ASSETS_CURRENTASSETS'),					'Inventory',                     @EmployeeId, GETDATE(), 1, 'ACA_INVENTORY',                    '407', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='ASSETS_CURRENTASSETS'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='ASSETS'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='ASSETS_FIXEDASSETS'),					'Fixed Assets',                  @EmployeeId, GETDATE(), 1, 'ANCA_FIXED_ASSETS',                '408', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='ASSETS_FIXEDASSETS'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='EXPENSES'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='EXPENSES_DIRECTEXPENSE'),				'Cost of Goods Consumed',        @EmployeeId, GETDATE(), 1, 'EDE_COST_OF_GOODS_CONSUMED',       '409', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='EXPENSES_DIRECTEXPENSE'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='EXPENSES'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='EXPENSES_DIRECTEXPENSE'),				'Cost of Goods Sold',            @EmployeeId, GETDATE(), 1, 'EDE_COST_OF_GOODS_SOLD',           '410', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='EXPENSES_DIRECTEXPENSE'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='EXPENSES'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='EXPENSES_INDIRECTEXPENSE'),			'Administration Expenses',       @EmployeeId, GETDATE(), 1, 'EIE_ADMINISTRATION_EXPENSES',      '411', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='EXPENSES_INDIRECTEXPENSE'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='LIABILITIES'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='LIABILITIES_CURRENTLIABILITIES'),	'Duties and Taxes',              @EmployeeId, GETDATE(), 1, 'LCL_DUTIES_AND_TAXES',             '412', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='LIABILITIES_CURRENTLIABILITIES'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='LIABILITIES'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='LIABILITIES_CURRENTLIABILITIES'),	'Patient Deposits (Liability)',  @EmployeeId, GETDATE(), 1, 'LCL_PATIENT_DEPOSITS_(LIABILITY)', '413', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='LIABILITIES_CURRENTLIABILITIES'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='REVENUE'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='REVENUE_DIRECTINCOME'),				'Sales',                         @EmployeeId, GETDATE(), 1, 'RDI_SALES',                        '414', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='REVENUE_DIRECTINCOME'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='REVENUE'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='REVENUE_INDIRECTINCOME'),				'Discount Income',               @EmployeeId, GETDATE(), 1, 'RII_DISCOUNT_INCOME',              '415', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='REVENUE_INDIRECTINCOME'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='ASSETS'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='ASSETS_CURRENTASSETS'),					'Merchandise Inventory',         @EmployeeId, GETDATE(), 1, 'ACA_MERCHANDISE_INVENTORY',        '416', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='ASSETS_CURRENTASSETS'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='EXPENSES'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='EXPENSES_INDIRECTEXPENSE'),			'Medical Direct Expenses',       @EmployeeId, GETDATE(), 1, 'EE_MEDICAL_DIRECT_EXPENSES',       '417', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='EXPENSES_INDIRECTEXPENSE'),1),
		   ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='LIABILITIES'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='LIABILITIES_CURRENTLIABILITIES'),	'Consultant Tds',                @EmployeeId, GETDATE(), 1, 'LCL_CONSULTANT_TDS',               '418', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='LIABILITIES_CURRENTLIABILITIES'),1),
	       ((SELECT PrimaryGroupName FROM ACC_MST_PrimaryGroup WHERE HospitalId = @HospitalId AND PrimaryGroupCode='LIABILITIES'), (SELECT TOP 1 ChartOfAccountName FROM ACC_MST_ChartOfAccounts WHERE HospitalId = @HospitalId AND COACode='LIABILITIES_CAPITALANDEQUITY'),	'Retained Earnings',             @EmployeeId, GETDATE(), 1, 'LSE_RETAINED_EARNINGS',            '419', @HospitalId, (SELECT TOP 1 [ChartOfAccountId] FROM  [ACC_MST_ChartOfAccounts] WHERE HospitalId = @HospitalId AND  COACode='LIABILITIES_CAPITALANDEQUITY'),1)
	ALTER TABLE ACC_MST_LedgerGroup ENABLE TRIGGER TRG_Update_LedgerGroup

	--Insert Ledgers
	ALTER TABLE ACC_Ledger DISABLE TRIGGER TRG_Update_Ledger
	INSERT INTO ACC_Ledger ([LedgerGroupId], [LedgerName], [CreatedOn], [CreatedBy], [IsActive], [OpeningBalance], [DrCr], [Name], [HospitalId],[Code],[IsSystemDefault]) 
	VALUES 
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='ACA_BANK'),							'BANK A/C #',									   GETDATE(), @EmployeeId, 1,0, 0,'ACA_BANK_HAMS_BANK',                                                     @HospitalId,'1001',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='ACA_CASH_IN_HAND'),					'Cash',											   GETDATE(), @EmployeeId, 1,0, 0,'ACA_CASH_IN_HAND_CASH',                                                  @HospitalId,'1002',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='ACA_CASH_IN_HAND'),					'PETTY CASH',									   GETDATE(), @EmployeeId, 1,0, 0,'ACA_CASH_&_BANKPETTY_CASH',                                              @HospitalId,'1003',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='ACA_SUNDRY_DEBTORS'),					'Receivables',									   GETDATE(), @EmployeeId, 1,0, 0,'ACA_SUNDRY_DEBTORS_RECEIVABLES',                                         @HospitalId,'1004',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='ACA_MERCHANDISE_INVENTORY'),			'Merchandise Inventory',						   GETDATE(), @EmployeeId, 1,0, 0,'ACA_MERCHANDISE_INVENTORYMERCHANDISE_INVENTORY',                         @HospitalId,'1005',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='EIE_ADMINISTRATION_EXPENSES'),			'Trade Discount',								   GETDATE(), @EmployeeId, 1,0, 0,'EIE_ADMINISTRATION_EXPENSES_TRADE_DISCOUNT',                             @HospitalId,'1006',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='EE_MEDICAL_DIRECT_EXPENSES'),			'COMMISSION EXPENSES (TECHNICAL DISTRIBUTION)',    GETDATE(), @EmployeeId, 1,0, 0,'EE_MEDICAL_DIRECT_EXPENSESCOMMISSION_EXPENSES_(TECHNICAL_DISTRIBUTION)', @HospitalId,'1007',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='LCL_CONSULTANT_TDS'),                  'CONSULTANT TDS PAYABLE',                          GETDATE(), @EmployeeId, 1,0, 0,'LCL_CONSULTANT_TDSCONSULTANT_TDS_PAYABLE',                               @HospitalId,'1008',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='LCL_DUTIES_AND_TAXES'),                'VAT',                                             GETDATE(), @EmployeeId, 1,0, 0,'LCL_DUTIES_AND_TAXES_VAT',                                               @HospitalId,'1009',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='LCL_PATIENT_DEPOSITS_(LIABILITY)'),    'Advance From Patient',                            GETDATE(), @EmployeeId, 1,0, 0,'LCL_PATIENT_DEPOSITS_(LIABILITY)_ADVANCE_FROM_PATIENT',                  @HospitalId,'1010',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='LSE_RETAINED_EARNINGS'),               'Retained Earnings',                               GETDATE(), @EmployeeId, 1,0, 0,'LSE_RETAINED_EARNINGSRETAINED_EARNINGS',                                 @HospitalId,'1011',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='ACA_INVENTORY'),                       'Inventory Pharmacy',                              GETDATE(), @EmployeeId, 1,0, 0,'ACA_INVENTORY_INVENTORY_PHARMACY',                                       @HospitalId,'1012',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='ACA_INVENTORY'),                       'Fixed Assets',                                    GETDATE(), @EmployeeId, 1,0, 0,'ANCA_FIXED_ASSETS_FIXED_ASSETS',                                         @HospitalId,'1014',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='EDE_COST_OF_GOODS_CONSUMED'),          'COGC',                                            GETDATE(), @EmployeeId, 1,0, 0,'EDE_COST_OF_GOODS_CONSUMED_COGC',                                        @HospitalId,'1015',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='EDE_COST_OF_GOODS_SOLD'),              'COGS',                                            GETDATE(), @EmployeeId, 1,0, 0,'EDE_COST_OF_GOODS_SOLD_COGS',                                            @HospitalId,'1016',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='EIE_ADMINISTRATION_EXPENSES'),         'Cash Discount',                                   GETDATE(), @EmployeeId, 1,0, 0,'EIE_ADMINISTRATION_EXPENSES_CASH_DISCOUNT',                              @HospitalId,'1017',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='LCL_DUTIES_AND_TAXES'),                'TDS Payable',                                     GETDATE(), @EmployeeId, 1,0, 0,'LCL_DUTIES_AND_TAXES_TDS_PAYABLE',                                       @HospitalId,'1018',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='RDI_SALES'),                           'Sales-Pharmacy',                                  GETDATE(), @EmployeeId, 1,0, 0,'RDI_SALES_SALES-PHARMACY',                                               @HospitalId,'1019',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='RII_DISCOUNT_INCOME'),                 'Cash Discount Income',                            GETDATE(), @EmployeeId, 1,0, 0,'RII_DISCOUNT_INCOME_CASH_DISCOUNT_INCOME',                               @HospitalId,'1020',1),
	((SELECT TOP 1 [LedgerGroupId] FROM  [ACC_MST_LedgerGroup] WHERE HospitalId= @HospitalId AND [Name]='RDI_SALES'),                           'Income Service',                                  GETDATE(), @EmployeeId, 1,0, 0,'RR_INCOME_SERVICESINCOME_SERVICES',                                      @HospitalId,'1021',1)
	
	ALTER TABLE ACC_Ledger ENABLE TRIGGER TRG_Update_Ledger

	--Insert SubLedger
	IF((SELECT JSON_VALUE(ParameterValue,'$."EnableSubLedger"') FROM CORE_CFG_Parameters WHERE ParameterName='SubLedgerAndCostCenter') = 'true')
	BEGIN
	INSERT INTO ACC_MST_SubLedger(SubLedgerName,SubLedgerCode,LedgerId,IsActive,CreatedBy,CreatedOn,OpeningBalance,DrCr,HospitalId,IsDefault,IsSystemDefault)
		SELECT 
			LedgerName AS SubLedgerName
			,'10'+ Code AS SubLedgerCode
			,LedgerId
			,1 AS IsActive
			,@EmployeeId AS CreatedBy
			,GETDATE() AS CreatedOn
			,0 AS OpeningBalance
			,1 AS DrCr
			,@HospitalId AS HospitalId
			,1 AS IsDefault
			,1 AS IsSystemDefault
		    FROM ACC_Ledger WHERE IsSystemDefault = 1
	END

	--Insert CodeDetails
	IF NOT EXISTS(SELECT * FROM ACC_MST_CodeDetails WHERE HospitalId=@HospitalId)
	BEGIN
		INSERT INTO [dbo].[ACC_MST_CodeDetails] ([Code], [Name], [Description], [HospitalId]) 
		VALUES ('001', 'REVENUE',									'PrimaryGroup',		@HospitalId),
		       ('002', 'EXPENSES',									'PrimaryGroup',		@HospitalId),
		       ('003', 'EXPENSES_DIRECTEXPENSE',					'COA',				@HospitalId),
			   ('004', 'REVENUE_DIRECTINCOME',						'COA',				@HospitalId),
			   ('005', 'EXPENSES_INDIRECTEXPENSE',					'COA',				@HospitalId),
			   ('006', 'REVENUE_INDIRECTINCOME',					'COA',				@HospitalId),
			   ('007', 'EXPENSES_PURCHASE',							'COA',				@HospitalId),
			   ('008', 'ASSETS',									'PrimaryGroup',		@HospitalId),
			   ('009', 'LIABILITIES',								'PrimaryGroup',		@HospitalId),
			   ('010', 'LIABILITIES_CAPITALANDEQUITY',				'COA',				@HospitalId),
			   ('011', 'ASSETS_CURRENTASSETS',						'COA',				@HospitalId),
			   ('012', 'LIABILITIES_CURRENTLIABILITIES',			'COA',				@HospitalId),
			   ('013', 'LIABILITIES_LONGTERMLIABILITIES',			'COA',				@HospitalId),
			   ('014', 'ASSETS_FIXEDASSETS',						'COA',				@HospitalId),
			   ('015', 'LSE_RESERVE_AND_SURPLUSES',					'LedgerGroup',		@HospitalId),
			   ('016', 'LSE_RETAINED_EARNINGSRETAINED_EARNINGS',    'LedgerName',		@HospitalId),
			   ('021', 'ACA_CASH_IN_HAND',							'LedgerGroupName',	@HospitalId),
			   ('022', 'ACA_BANK',									'LedgerGroupName',	@HospitalId)
	END

	--Insert HospitalFiscalYearMap
	INSERT INTO ACC_MAP_FiscalYearHospital(FiscalYearId,HospitalId,IsClosed,ReadyToClose,ModuleName,CreatedBy,CreatedOn,IsActive)
	SELECT FiscalYearId,@HospitalId,isnull(IsClosed,0),ISNULL(ReadyToClose,0),'ACC',@EmployeeId,GETDATE(),1 FROM ACC_MST_FiscalYears WHERE FiscalYearId NOT IN 
	(SELECT FiscalYearId FROM ACC_MAP_FiscalYearHospital WHERE HospitalId = @HospitalId)

	--Update HospitalFiscalYearMap
	Update ACC_MAP_FiscalYearHospital SET IsClosed=1,ClosedBy=@EmployeeId,ClosedOn=GETDATE()
	WHERE HospitalId = @HospitalId AND FiscalYearId < (SELECT FiscalYearId FROM ACC_MST_FiscalYears WHERE CONVERT(DATE,GETDATE()) BETWEEN CONVERT(DATE,StartDate) AND CONVERT(DATE,EndDate))

	--Map Sections
	UPDATE ACC_MST_SectionList SET HospitalId = @HospitalId WHERE SectionId IN 
	(SELECT CONVERT(INT,VALUE) AS 'SectionId' FROM string_split(@SectionIds, ',') WHERE RTRIM(VALUE) <> '')

	--Insert GroupMapping
	--1.BIL_Income_Voucher
	IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='BIL_Income_Voucher')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('BIL_Income_Voucher',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='BL'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='SV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='SV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--2.INV_ConsumableDispatch
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='INV_ConsumableDispatch')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('INV_ConsumableDispatch',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='INV'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--3.INV_ConsumableDispatchReturn
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='INV_ConsumableDispatchReturn')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('INV_ConsumableDispatchReturn',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='INV'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--4.INV_WriteOff
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='INV_WriteOff')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('INV_WriteOff',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='INV'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--5.INV_StockManageIn
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='INV_StockManageIn')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('INV_StockManageIn',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='INV'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--6.INV_StockManageOut
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='INV_StockManageOut')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('INV_StockManageOut',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='INV'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--7.PHRM_Income_Voucher
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='PHRM_Income_Voucher')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('PHRM_Income_Voucher',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='PH'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='SV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='SV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--8.PHRM_Purchase
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='PHRM_Purchase')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('PHRM_Purchase',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='PH'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='PV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='PV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--9.PHRM_PurchaseReturn
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='PHRM_PurchaseReturn')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('PHRM_PurchaseReturn',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='PH'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='PV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='PV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--10.PHRM_ConsumableDispatch
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='PHRM_ConsumableDispatch')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('PHRM_ConsumableDispatch',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='PH'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--11.PHRM_ConsumableDispatchReturn
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='PHRM_ConsumableDispatchReturn')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('PHRM_ConsumableDispatchReturn',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='PH'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--12.PHRM_WriteOff
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='PHRM_WriteOff')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('PHRM_WriteOff',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='PH'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--13.PHRM_StockManageIn
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='PHRM_StockManageIn')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('PHRM_StockManageIn',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='PH'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--14.PHRM_StockManageOut
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='PHRM_StockManageOut')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('PHRM_StockManageOut',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='PH'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--15.ConsultantIncentive
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='ConsultantIncentive')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('ConsultantIncentive',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='INCTV'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--16.INV_ConsumablePurchase
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='INV_ConsumablePurchase')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('INV_ConsumablePurchase',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='INV'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='PV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='PV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--17.INV_FixedAssetPurchase
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='INV_FixedAssetPurchase')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('INV_FixedAssetPurchase',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='INV'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='PV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='PV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--18.INV_ConsumablePurchaseReturn
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='INV_ConsumablePurchaseReturn')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('INV_ConsumablePurchaseReturn',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='INV'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='PV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='PV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--19.INV_FixedAssetPurchaseReturn
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='INV_FixedAssetPurchaseReturn')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('INV_FixedAssetPurchaseReturn',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='INV'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='PV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='PV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END
	--20.INV_Consumption
		IF NOT EXISTS(SELECT * FROM ACC_MST_GroupMapping WHERE Description='INV_Consumption')
	BEGIN
		INSERT INTO ACC_MST_GroupMapping(Description,Section,VoucherId,CustomVoucherId,HospitalId)
		VALUES('INV_Consumption',(SELECT SectionId FROM ACC_MST_SectionList WHERE SectionCode='INV'),
		(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,(SELECT VoucherId FROM ACC_MST_Vouchers WHERE VoucherCode='JV' AND HospitalId = @HospitalId)
		,@HospitalId)
	END

	--Update GroupMapping
	UPDATE ACC_MST_GroupMapping SET HospitalId = @HospitalId WHERE Section IN 
	(SELECT SectionId FROM ACC_MST_SectionList WHERE HospitalId= @HospitalId)

	--Update voucherId in GroupMapping Table
	UPDATE map
	SET map.VoucherId = (SELECT VoucherId FROM ACC_MST_Vouchers WHERE HospitalId= map.HospitalId AND VoucherCode = voucher.VoucherCode)
	,map.CustomVoucherId = (SELECT VoucherId FROM ACC_MST_Vouchers WHERE HospitalId= map.HospitalId AND VoucherCode = voucher.VoucherCode)
	FROM ACC_MST_GroupMapping map
	JOIN ACC_MST_Vouchers voucher ON map.VoucherId = voucher.VoucherId 

	--Update HospitalRuleInfo
	INSERT INTO ACC_MST_Hospital_TransferRules_Mapping(HospitalId,TransferRuleId,IsActive)
	SELECT @HospitalId,GroupMappingId,1 FROM ACC_MST_GroupMapping WHERE GroupMappingId NOT IN 
	(SELECT TransferRuleId FROM ACC_MST_Hospital_TransferRules_Mapping)

	UPDATE ACC_MST_Hospital_TransferRules_Mapping SET HospitalId= @HospitalId WHERE TransferRuleId IN
	(SELECT GroupMappingId FROM ACC_MST_GroupMapping WHERE HospitalId= @HospitalId)

	--Insert LedgerBalanceHistory
	INSERT INTO ACC_LedgerBalanceHistory(FiscalYearId,LedgerId,OpeningBalance,OpeningDrCr,ClosingBalance,ClosingDrCr,CreatedBy,CreatedOn,HospitalId)
	SELECT (SELECT FiscalYearId FROM ACC_MST_FiscalYears WHERE CONVERT(DATE,GETDATE()) BETWEEN CONVERT(DATE,StartDate) AND CONVERT(DATE,EndDate))
		,LedgerId,0,1,0,1,
		@EmployeeId,GETDATE(),
		@HospitalId FROM ACC_Ledger WHERE LedgerId NOT IN 
	(SELECT LedgerId FROM ACC_LedgerBalanceHistory WHERE HospitalId = @HospitalId AND FiscalYearId = 
	(SELECT FiscalYearId FROM ACC_MST_FiscalYears WHERE CONVERT(DATE,GETDATE()) BETWEEN CONVERT(DATE,StartDate) AND CONVERT(DATE,EndDate)))

	--Insert SubLedgerBalanceHistory
	INSERT INTO ACC_SubLedgerBalanceHistory(FiscalYearId,SubLedgerId,OpeningBalance,OpeningDrCr,ClosingBalance,ClosingDrCr,CreatedBy,CreatedOn,HospitalId)
	SELECT (SELECT FiscalYearId FROM ACC_MST_FiscalYears WHERE CONVERT(DATE,GETDATE()) BETWEEN CONVERT(DATE,StartDate) AND CONVERT(DATE,EndDate))
		,SubLedgerId,0,1,0,1,
		@EmployeeId,GETDATE(),
		@HospitalId FROM ACC_MST_SubLedger WHERE SubLedgerId NOT IN 
	(SELECT SubLedgerId FROM ACC_SubLedgerBalanceHistory WHERE HospitalId = @HospitalId AND FiscalYearId = 
	(SELECT FiscalYearId FROM ACC_MST_FiscalYears WHERE CONVERT(DATE,GETDATE()) BETWEEN CONVERT(DATE,StartDate) AND CONVERT(DATE,EndDate)))

	--Insert CostCenter
	IF NOT EXISTS(SELECT * FROM ACC_MST_CostCenter WHERE HospitalId = @HospitalId AND IsDefault=1)
	BEGIN
		INSERT INTO ACC_MST_CostCenter(CostCenterCode,CostCenterName,ParentCostCenterId,HierarchyLevel,IsActive,IsDefault,CreatedBy,CreatedOn,HospitalId)
		VALUES((SELECT ISNULL(FORMAT(MAX(CostCenterCode)+1,'00000'),'00001') FROM ACC_MST_CostCenter),'CC-'+@HospitalShortCode,0,0,1,1,@EmployeeId,GETDATE(),@HospitalId)
	END

	COMMIT TRANSACTION
END TRY
BEGIN CATCH
	ROLLBACK TRANSACTION

END CATCH
END
GO
--END: Devendra 6-may-2025 Removed hardcoded HospitalId for insert master data in ACC_MST_FiscalYear 

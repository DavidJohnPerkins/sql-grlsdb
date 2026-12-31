USE TestDB
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE object_id = OBJECT_ID(N'GRLS.r_l2_attribute_list') AND [type] IN ('P', 'PC'))
BEGIN 
	DROP PROCEDURE GRLS.r_l2_attribute_list
	PRINT '########## GRLS.r_l2_attribute_list dropped successfully ##########'
END
GO

CREATE PROCEDURE GRLS.r_l2_attribute_list
	@p_input_json		COMMON.json,
	@p_debug			bit = 0,
	@p_execute			bit = 1

AS
BEGIN

	SET NOCOUNT ON

	BEGIN TRY 
		DECLARE @abbrev varchar(5) = (SELECT JSON_VALUE(@p_input_json, '$."abbrev"'))
		DECLARE @format varchar(5) = (SELECT JSON_VALUE(@p_input_json, '$."format"'))

		IF ISNULL(@abbrev, '') = ''
   			RAISERROR ('The abbrev attribute is not present - operation failed.', 16, 1)

		IF ISNULL(@format, '') NOT IN ('FULL', 'SHORT')
   			RAISERROR ('The format attribute must be FULL or SHORT - operation failed.', 16, 1)

		IF NOT EXISTS (SELECT 1 FROM GRLS.attribute_level_1 l1 WHERE l1.abbrev = @abbrev) AND @abbrev != 'ALL'
   			RAISERROR ('Level 1 attribute %s not found or ALL not specified - operation failed.', 16, 1, @abbrev)

		IF @abbrev != 'ALL'
			SET @abbrev = @abbrev + '%'
		ELSE
			SET @abbrev = '%'

		IF @p_debug = 1 
			PRINT @abbrev

		IF @p_execute = 1
		BEGIN
			WITH w_all AS (
				SELECT
					l1.abbrev,
					l2.l2_desc + CONVERT(varchar(10), x.so) COLLATE DATABASE_DEFAULT AS l2_desc,
					l2.l2_sort_order
				FROM
					GRLS.attribute_level_2 l2 
					INNER JOIN GRLS.attribute_level_1 l1 
					ON l2.l1_id = l1.l1_id 
					CROSS APPLY (
						SELECT 
							CASE @format WHEN 'FULL' THEN ' (1.' + CONVERT(varchar,([value])) + ')' ELSE '' END
						FROM
							GENERATE_SERIES(0, CASE WHEN l1.for_aggregation = 0 OR @format = 'SHORT' THEN 0 ELSE 4 END, 1) 
					) x (so)
			)
			SELECT
				w.abbrev,
				w.l2_desc
			FROM
				w_all w 
			WHERE
				w.abbrev LIKE @abbrev
			ORDER BY 
				w.abbrev,
				w.l2_sort_order
		END
	END TRY

	BEGIN CATCH  
		DECLARE @error_message varchar(4000)
		DECLARE @error_severity int  
		DECLARE @error_state int

		SELECT   
			@error_message = ERROR_MESSAGE(),  
			@error_severity = ERROR_SEVERITY(),  
			@error_state = ERROR_STATE();  

		RAISERROR (@error_message,
				@error_severity,
				@error_state
				)
	END CATCH

END
GO
PRINT '########## GRLS.r_l2_attribute_list created successfully ##########'

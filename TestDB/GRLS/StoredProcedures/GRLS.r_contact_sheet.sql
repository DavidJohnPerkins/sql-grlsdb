USE TestDB
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF EXISTS (SELECT 1 FROM sys.objects WHERE object_id = OBJECT_ID(N'GRLS.r_contact_sheet') AND [type] IN ('P', 'PC'))
BEGIN 
	DROP PROCEDURE GRLS.r_contact_sheet
	PRINT '########## GRLS.r_contact_sheet dropped successfully ##########'
END
GO

CREATE PROCEDURE GRLS.r_contact_sheet
	@p_input_json		COMMON.json,
	@p_debug			bit = 0,
	@p_execute			bit = 1

AS
BEGIN

	SET NOCOUNT ON

	DECLARE @added	varchar(5) = (SELECT JSON_VALUE(@p_input_json, '$."added"'))

	DECLARE @images TABLE (
		image_name 	varchar(200),
		model_id	int
	)

	BEGIN TRY 

		IF ISNULL(@added, '') = ''
			RAISERROR ('The added attribute is not present - operation failed.', 16, 1)

		IF @added NOT IN ('yes', 'no', 'all')
			RAISERROR ('The added attribute is yes / no / all - operation failed.', 16, 1)

		IF @p_execute = 1
		BEGIN
			INSERT INTO @images (image_name, model_id)
			SELECT value, 0
			FROM OPENJSON(@p_input_json, '$.images');

			WITH w_sql_image AS (
				SELECT 
					i.image_url,
					im.model_id
				FROM 
					GRLS.image_model im 
					INNER JOIN GRLS.[image] i
					ON im.image_id = i.image_id
				WHERE
					im.image_type_id = 1
			)
			UPDATE 
				i
			SET
				i.model_id = s.model_id
			FROM
				@images i
				INNER JOIN w_sql_image s
				ON i.image_name = s.image_url

			--select * from @images
			IF @added = 'yes'
				DELETE FROM @images WHERE model_id = 0
				
			IF @added = 'no'
				DELETE FROM @images WHERE model_id != 0
				
			SELECT
				i.*
			FROM 
				@images i
			ORDER BY
				i.image_name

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
PRINT '########## GRLS.r_contact_sheet created successfully ##########'

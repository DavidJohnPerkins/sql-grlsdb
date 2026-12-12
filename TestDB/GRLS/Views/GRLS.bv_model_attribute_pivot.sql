USE TestDB
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


IF EXISTS (SELECT 1 FROM sys.objects WHERE object_id = OBJECT_ID(N'GRLS.bv_model_attribute_pivot') AND [type] IN ('V'))
BEGIN 
	DROP VIEW GRLS.bv_model_attribute_pivot
	PRINT '########## GRLS.bv_model_attribute_pivot dropped successfully ##########'
END
GO

CREATE VIEW GRLS.bv_model_attribute_pivot AS

	WITH w_base AS (
		SELECT DISTINCT
			ma.model_id,
			l1.abbrev AS l1_abbrev,
			CONVERT(varchar(255), 
				l2.l2_desc + ' ' + 
				COMMON.paren(ma.standout_factor)) AS sof
		FROM
			GRLS.dv_model_attribute_list ma 
			INNER JOIN GRLS.attribute_level_1 l1 
			ON ma.l1_id = l1.l1_id
			INNER JOIN GRLS.attribute_level_2 l2
			ON ma.l2_id = l2.l2_id
	)
	SELECT 			
		piv.*
	FROM
		w_base b
	PIVOT
	(
		MAX(sof)
		FOR b.l1_abbrev IN (ASHP,ASIZ,ATTR,BILD,BRDR,BRSH,BSIZ,CMPX,ETHN,EYES,HAIR,MONS,NPCL,NPPF,NPSH,NPSZ,PUAT,YTHF)
	) piv;
		
GO

EXEC sys.sp_addextendedproperty @name = N'MS_Description',
	@value = N'Base view model attributes pivoted to level 1 abbreviation.',
	@level0type = 'SCHEMA', @level0name = N'GRLS',
	@level1type = 'VIEW', @level1name = N'bv_model_attribute_pivot';
GO

PRINT '########## GRLS.bv_model_attribute_pivot created successfully ##########'

DECLARE @p_input_json COMMON.json = '
{
	"sobriquet":"ALLA",
	"hq":"10",
	"yob":"1989",
	"names":"Alla|Anfisa",
	"description":"Extremely cute and pretty woman-child - flat breasts with slightly puffy slightly-perts - great mons and PUAT (sometimes hairy) and perfect arse.",
	"imageTH":"alla.jpg",
	"imageFA":"alla-09.jpg",
	"imageRF":"alla-b-11.jpg",
	"imageBR":"zemani_1153_021.jpg",
	"imagePF":"alla-b-02.jpg",
	"imagePR":"zemani_1103_113.jpg",
	"imageAR":"zemani_1103_084.jpg",
	"a_ASHP":"Balanced",
	"a_ASIZ":"Petite",
	"a_ATTR":"Ten",
	"a_BILD":"Extra-Petite",
	"a_BRDR":"None",
	"a_BRSH":"Nubs",
	"a_BSIZ":"Flat",
	"a_CMPX":"Fair",
	"a_ETHN":"White",
	"a_EYES":"Brown",
	"a_HAIR":"Fair",
	"a_MONS":"Plump / Proud",
	"a_NATN":"Ukraine",
	"a_NPCL":"Dark",
	"a_NPPF":"Slightly Puffy",
	"a_NPSH":"Flat",
	"a_NPSZ":"Normal",
	"a_PUAT":"Plump No Protrusion",
	"a_YTHF":"Mid Teens",
	"flag_EXCEPTNL":"false",
	"flag_PUBEHAIR":"false",
	"flag_SMLBRSTS":"false",
	"flag_WMNCHILD":"false"
}'
SET @p_input_json = '
{
	"sobriquet":"ALLA",
	"hq":"10",
	"yob":"1989",
	"names":"Alla|Anfisa",
	"description":"Extremely cute and pretty woman-child - flat breasts with slightly puffy slightly-perts - great mons and PUAT (sometimes hairy) and perfect arse.",
	"imageTH":"alla.jpg",
	"imageFA":"alla-09.jpg",
	"imageRF":"alla-b-11.jpg",
	"imageBR":"zemani_1153_021.jpg",
	"imagePF":"alla-b-02.jpg",
	"imagePR":"zemani_1103_113.jpg",
	"imageAR":"zemani_1103_084.jpg",
	"a_BRDR":"None",
	"a_EYES":"Brown",
	"flag_EXCEPTNL":"false",
	"flag_PUBEHAIR":"false",
	"flag_SMLBRSTS":"false",
	"flag_WMNCHILD":"false"
}'
	DECLARE @mode char(3) = 'ALL';

	DECLARE @hq					int,
			@attribs			COMMON.attrib_add_list,
			@model_names		COMMON.name_add_list,
			@model_images		COMMON.web_image_add_list,
			@model_flags		COMMON.flag_add_list,
			@a					GRLS.kv_pair

		INSERT INTO @a 
		SELECT
			[key],
			[value] 
		FROM OPENJSON (@p_input_json)

		SET @hq = (SELECT
			CONVERT(int, GRLS.get_key_value(@a, 'hq'))
		)

		INSERT INTO @model_names
		SELECT
			[value],
			CASE WHEN [ordinal] = 1 THEN 1 ELSE 0 END
		FROM
			STRING_SPLIT(GRLS.get_key_value(@a, 'names'), '|', 1)

		INSERT INTO @model_images
		SELECT
			SUBSTRING(a.key_value, 6, 2),
			0,
			a.data_value
		FROM
			@a a
		WHERE 
			a.key_value LIKE 'image%'

		INSERT INTO @model_flags
		SELECT
			SUBSTRING(a.key_value, 6, 8)
		FROM
			@a a
		WHERE 
			a.key_value LIKE 'flag%'

		INSERT INTO @attribs
		select 
			l1.abbrev,
			NULL,
			l2.l2_desc,
			0 AS selected
		from 
			GRLS.attribute_level_1 l1
			inner join GRLS.attribute_level_2 l2 
			on l1.l1_id = l2.l1_id
		order by
			l1.abbrev,
			l2.l2_sort_order

		UPDATE 
			a
		SET
			a.selected = 1
		FROM 
			@attribs a
		INNER JOIN (
			SELECT
				SUBSTRING(aa.key_value, 3, 4) AS abbrev,
				aa.data_value
			FROM
				@a aa
			WHERE 
				aa.key_value LIKE 'a[_]%'
		) sq
		ON a.abbrev = sq.abbrev AND a.l2_desc = sq.data_value

--select * from @attribs

	;WITH w_search_attribs AS (
		SELECT
			sa.abbrev 		AS abbrev,
			sa.l2_desc 		AS attrib_value
		FROM
			@attribs sa 
		WHERE
			sa.selected = 1
	),
	w_level_1 AS (
		SELECT  
			ma.model_id,
			SUM(CASE WHEN ma.l2_desc = w.attrib_value COLLATE DATABASE_DEFAULT THEN 1 ELSE 0 END) AS score
		FROM 
			GRLS.bv_model_attribute_simple ma 
			LEFT OUTER JOIN	w_search_attribs w
			ON ma.abbrev = w.abbrev COLLATE DATABASE_DEFAULT
		GROUP BY  
			ma.model_id
	)
	SELECT  
		w.model_id 
	FROM 
		w_level_1 w
	WHERE 
		((w.score != 0 AND @mode = 'ANY') OR 
		(w.score = (SELECT COUNT(DISTINCT abbrev) FROM w_search_attribs) AND @mode = 'ALL'))


USE TestDB
GO

DECLARE @images_json	COMMON.json = '
	{
		"sobriquet":	"NATALIE_HEART",
		"update_type":	"C",
		"images": [
			{
				"image_url":	"natalie-heart.jpg",
				"image_type_abbrev":	"TH"
			},
			{
				"image_url":	"natalie-heart-digital-desire_08.jpg",
				"image_type_abbrev":	"RF"
			},
			{
				"image_url":	"natalie-come-to-my-garden-xart_15.jpg",
				"image_type_abbrev":	"FA"
			},
			{
				"image_url":	"natalie_heart_11507_4.jpg",
				"image_type_abbrev":	"BR"
			},
			{
				"image_url":	"jaslene-jade-natalie-heart-fleeting-passion-passionhd_02.jpg",
				"image_type_abbrev":	"PF"
			},
			{
				"image_url":	"natalie-heart-my-beating-heart-holly-randall_16.jpg",
				"image_type_abbrev":	"PR"
			},
			{
				"image_url":	"natalie-heart-undressing-in-bed-digital-desire_15.jpg",
				"image_type_abbrev":	"AR"
			}
		]
	}
'

EXEC GRLS.c_model_image_web_json @images_json, 0, 1

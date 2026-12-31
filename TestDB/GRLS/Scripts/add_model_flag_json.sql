USE TestDB
GO

DECLARE @json	COMMON.json = '
	{
		"sobriquet":	"LUKKI_LIMA",
		"update_type":	"C",
		"model_flags": [
			{ "flag_abbrev": "SMLBRSTS"}
		]
	}
'
EXEC GRLS.c_model_flag_json @json, 0, 1


--SMLBRSTS
--TOYSOBJS
--WMNCHILD
--LRGBRSTS
--PUBEHAIR
--EXCEPTNL
--HTROPORN
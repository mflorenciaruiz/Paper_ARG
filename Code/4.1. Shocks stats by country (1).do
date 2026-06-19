*------------------------------------------------------------------------------*
** COUNTRY			World
** YEAR				1950-2020
** DATA NAME		CRU/ERA/WB/IPUMS
** SECTION 			Files for dashboard
** PREPARED BY		Melanie Gross / Marcos Puig Insua
**                  mgross@worldbank.org / mpuiginsua@worldbank.org
**                  April 2023
*------------------------------------------------------------------------------*	
	
*------------------------------------------------------------------------------*
*                               	Directories                                *
*------------------------------------------------------------------------------*
/*	
	gl source "E:\CC_Project\Data"
	gl data "$source\DTA"
	gl csv "$source\CSV"
*/	
*------------------------------------------------------------------------------*
*                                   Droughts                                   *	
*------------------------------------------------------------------------------*

	foreach cntry in 110 95 166 56 149 173 75004 75005 75007 184 154 197 244 30 9 39 168 104 54 213 128 14 5 48 209 208 266 99 146 252 211 220 156 258 11 185 183 207 24 210 222 251 75002 101 151 120 7 71 21 189 214 157 60 74578 33364 245 160 58 47 246 148 40 212 163 82 200 91 135 242 90 123 75 141 235 64 201 43 262 224 3 2647 241 142 205 75008 108 83 31 70 105 72 13 87 28 165 69 61 137 76 78 223 121 243 199 144 191 34 27 231 92 63 178 177 237 41 103 20 65 111 18 67 147 62 29 221 180 2648 44 140 23 77 119 147296 126 264 139 253 94 225 97 113 152 248 73 130 240 202 26 217 198 175 19 196 239 89 42 233 255 106 260 153 138 238 122 59 203 114 66 107 249 271 192 269 182 186 256 1 150 194 45 226 170 169 187 85 179 229 49 118 74 270 257 57 171 133 93 236 188 261 172 263 8 116 33 79 254 167 51 117 195 115 35 250 12 84 227 40765 159 234 50 6 155 4 181 132 68 37 145 215 17 147295 204 98{	
	
	use "$data\3. Final\World Bank\drought_`cntry'", clear
	export delimited using "$csv\1. WB wide\drought_`cntry'.csv", replace	
	reshape long da, i(adm0 adm_lst year) string	
	split _j, p("p","a")
	gen w = (_j2!="")
	tostring w, replace
	replace w = "Area" if w=="0"
	replace w = "Population" if w=="1"
	drop _j1 _j2
	split _j, p("15","50")
	gen y = (_j2!="")
	tostring y, replace 
	replace y = "50 years" if y=="0"
	replace y = "15 years" if y=="1"
	replace _j2 = "2.0" if _j2=="20"
	replace _j2 = "2.5" if _j2=="25"
	replace _j2 = "2.0" if _j1=="p5020"
	replace _j2 = "2.5" if _j1=="p5025"
	replace _j2 = "2.0" if _j1=="a5020"
	replace _j2 = "2.5" if _j1=="a5025"	
	rename (_j2 da)(s value)
	drop _j1 _j
	gen s1="Drought"
	bysort w s y year: egen ymax = max(value)
	drop if ymax==0
	drop ymax
	/* Si hago esto igual en el filtro me aparecen todos los anios
	expand 2, gen(dupindicator)
	drop if dup==1 & year<2000
	gen last = "Last 20 years" if dup==1
	replace last = "All years" if dup==0
	drop dup
	*/
	export delimited using "$csv\2. WB long\drought_`cntry'.csv", replace
}

*------------------------------------------------------------------------------*
*                                Excessive rain                                *	
*------------------------------------------------------------------------------*		

foreach cntry in 110 95 166 56 149 173 75004 75005 75007 184 154 197 244 30 9 39 168 104 54 213 128 14 5 48 209 208 266 99 146 252 211 220 156 258 11 185 183 207 24 210 222 251 75002 101 151 120 7 71 21 189 214 157 60 74578 33364 245 160 58 47 246 148 40 212 163 82 200 91 135 242 90 123 75 141 235 64 201 43 262 224 3 2647 241 142 205 75008 108 83 31 70 105 72 13 87 28 165 69 61 137 76 78 223 121 243 199 144 191 34 27 231 92 63 178 177 237 41 103 20 65 111 18 67 147 62 29 221 180 2648 44 140 23 77 119 147296 126 264 139 253 94 225 97 113 152 248 73 130 240 202 26 217 198 175 19 196 239 89 42 233 255 106 260 153 138 238 122 59 203 114 66 107 249 271 192 269 182 186 256 1 150 194 45 226 170 169 187 85 179 229 49 118 74 270 257 57 171 133 93 236 188 261 172 263 8 116 33 79 254 167 51 117 195 115 35 250 12 84 227 40765 159 234 50 6 155 4 181 132 68 37 145 215 17 147295 204 98{	
	
	use "$data\3. Final\World Bank\excessiverain_`cntry'", clear	
	export delimited using "$csv\1. WB wide\excessiverain_`cntry'.csv", replace	
	reshape long ea, i(adm0 adm_lst year) string	
	split _j, p("p","a")
	gen w = (_j2!="")
	tostring w, replace
	replace w = "Area" if w=="0"
	replace w = "Population" if w=="1"
	drop _j1 _j2
	split _j, p("15","50")
	gen y = (_j2!="")
	tostring y, replace
	replace y = "50 years" if y=="0"
	replace y = "15 years" if y=="1"
	replace _j2 = "2.0" if _j2=="20"
	replace _j2 = "2.5" if _j2=="25"
	replace _j2 = "2.0" if _j1=="p5020"
	replace _j2 = "2.5" if _j1=="p5025"
	replace _j2 = "2.0" if _j1=="a5020"
	replace _j2 = "2.5" if _j1=="a5025"	
	rename (_j2 ea)(s value)
	drop _j1 _j
	gen s1="Excessive Rain"
	bysort w s y year: egen ymax = max(value)
	drop if ymax==0
	drop ymax
	export delimited using "$csv\2. WB long\excessiverain_`cntry'.csv", replace
}

*------------------------------------------------------------------------------*
*                                 Intense rain                                 *	
*------------------------------------------------------------------------------*	
	
foreach cntry in 110 95 166 56 149 173 75004 75005 75007 184 154 197 244 30 9 39 168 104 54 213 128 14 5 48 209 208 266 99 146 252 211 220 156 258 11 185 183 207 24 210 222 251 75002 101 151 120 7 71 21 189 214 157 60 74578 33364 245 160 58 47 246 148 40 212 163 82 200 91 135 242 90 123 75 141 235 64 201 43 262 224 3 2647 241 142 205 75008 108 83 31 70 105 72 13 87 28 165 69 61 137 76 78 223 121 243 199 144 191 34 27 231 92 63 178 177 237 41 103 20 65 111 18 67 147 62 29 221 180 2648 44 140 23 77 119 147296 126 264 139 253 94 225 97 113 152 248 73 130 240 202 26 217 198 175 19 196 239 89 42 233 255 106 260 153 138 238 122 59 203 114 66 107 249 271 192 269 182 186 256 1 150 194 45 226 170 169 187 85 179 229 49 118 74 270 257 57 171 133 93 236 188 261 172 263 8 116 33 79 254 167 51 117 195 115 35 250 12 84 227 40765 159 234 50 6 155 4 181 132 68 37 145 215 17 147295 204 98{

	use "$data\3. Final\World Bank\intenserain_`cntry'", clear
	export delimited using "$csv\1. WB wide\intenserain_`cntry'.csv", replace		
	reshape long ia, i(adm0 adm_lst year) string
	split _j, p("p","a")
	gen w = (_j2!="")
	tostring w, replace
	replace w = "Area" if w=="0"
	replace w = "Population" if w=="1"
	drop _j1 _j2	
	split _j, p("a1")	
	gen d = 1 if _j1==""
	gen m = _j2
	drop _j1 _j2
	split _j, p("p1")
	replace d = 1 if _j1==""
	replace m = _j2 if _j2!=""
	drop _j1 _j2
	split _j, p("a5")
	replace d = 5 if _j1==""
	replace m = _j2 if _j2!=""
	drop _j1 _j2
	split _j, p("p5")
	replace d = 5 if _j1==""
	replace m = _j2 if _j2!=""
	drop _j1 _j2
	tostring d, replace
	rename ia value
	drop _j
	gen s1="Intense Rain"
	bysort w d m year: egen ymax = max(value)
	drop if ymax==0
	drop ymax
	export delimited using "$csv\2. WB long\intenserain_`cntry'.csv", replace
}

*------------------------------------------------------------------------------*
*                                   Cold Wave                                  *	
*------------------------------------------------------------------------------*	
	
foreach cntry in 110 95 166 56 149 173 75004 75005 75007 184 154 197 244 30 9 39 168 104 54 213 128 14 5 48 209 208 266 99 146 252 211 220 156 258 11 185 183 207 24 210 222 251 75002 101 151 120 7 71 21 189 214 157 60 74578 33364 245 160 58 47 246 148 40 212 163 82 200 91 135 242 90 123 75 141 235 64 201 43 262 224 3 2647 241 142 205 75008 108 83 31 70 105 72 13 87 28 165 69 61 137 76 78 223 121 243 199 144 191 34 27 231 92 63 178 177 237 41 103 20 65 111 18 67 147 62 29 221 180 2648 44 140 23 77 119 147296 126 264 139 253 94 225 97 113 152 248 73 130 240 202 26 217 198 175 19 196 239 89 42 233 255 106 260 153 138 238 122 59 203 114 66 107 249 271 192 269 182 186 256 1 150 194 45 226 170 169 187 85 179 229 49 118 74 270 257 57 171 133 93 236 188 261 172 263 8 116 33 79 254 167 51 117 195 115 35 250 12 84 227 40765 159 234 50 6 155 4 181 132 68 37 145 215 17 147295 204 98{	

	use "$data\3. Final\World Bank\coldwave_`cntry'_v5", clear
	export delimited using "$csv\1. WB wide\coldwave_`cntry'.csv", replace	
	reshape long cwa, i(adm0 adm_lst year) string
	split _j, p("p","a")
	gen w = (_j2!="")
	tostring w, replace
	replace w = "Area" if w=="0"
	replace w = "Population" if w=="1"
	drop _j1 _j2
	split _j, p("min")
	gen t = "min" if _j2!=""
	replace t = "max" if _j2==""
	replace _j2 = "2.0" if _j2=="20"
	replace _j2 = "2.5" if _j2=="25"
	replace _j2 = "2.0" if _j1=="amax20"
	replace _j2 = "2.5" if _j1=="amax25"
	replace _j2 = "2.0" if _j1=="pmax20"
	replace _j2 = "2.5" if _j1=="pmax25"	
	rename (_j2 cwa)(s value)
	drop _j1 _j	
	gen s1="Cold Wave"
	bysort w s t year: egen ymax = max(value)
	drop if ymax==0
	drop ymax
	export delimited using "$csv\2. WB long\coldwave_`cntry'.csv", replace
}

*------------------------------------------------------------------------------*
*                                   Heat Wave                                  *	
*------------------------------------------------------------------------------*
	
foreach cntry in 110 95 166 56 149 173 75004 75005 75007 184 154 197 244 30 9 39 168 104 54 213 128 14 5 48 209 208 266 99 146 252 211 220 156 258 11 185 183 207 24 210 222 251 75002 101 151 120 7 71 21 189 214 157 60 74578 33364 245 160 58 47 246 148 40 212 163 82 200 91 135 242 90 123 75 141 235 64 201 43 262 224 3 2647 241 142 205 75008 108 83 31 70 105 72 13 87 28 165 69 61 137 76 78 223 121 243 199 144 191 34 27 231 92 63 178 177 237 41 103 20 65 111 18 67 147 62 29 221 180 2648 44 140 23 77 119 147296 126 264 139 253 94 225 97 113 152 248 73 130 240 202 26 217 198 175 19 196 239 89 42 233 255 106 260 153 138 238 122 59 203 114 66 107 249 271 192 269 182 186 256 1 150 194 45 226 170 169 187 85 179 229 49 118 74 270 257 57 171 133 93 236 188 261 172 263 8 116 33 79 254 167 51 117 195 115 35 250 12 84 227 40765 159 234 50 6 155 4 181 132 68 37 145 215 17 147295 204 98{	

	use "$data\3. Final\World Bank\heatwave_`cntry'_v5", clear
	export delimited using "$csv\1. WB wide\heatwave_`cntry'.csv", replace	
	reshape long hwa, i(adm0 adm_lst year) string
	split _j, p("p","a")
	gen w = (_j2!="")
	tostring w, replace
	replace w = "Area" if w=="0"
	replace w = "Population" if w=="1"
	drop _j1 _j2
	split _j, p("35")
	gen t = "35" if _j2!=""
	replace t = "40" if _j2==""
	replace _j2 = "2.0" if _j2=="20"
	replace _j2 = "2.5" if _j2=="25"
	replace _j2 = "2.0" if _j1=="a4020"
	replace _j2 = "2.5" if _j1=="a4025"
	replace _j2 = "2.0" if _j1=="p4020"
	replace _j2 = "2.5" if _j1=="p4025"	
	rename (_j2 hwa)(s value)
	drop _j1 _j	
	gen s1="Heat Wave"
	bysort w s t year: egen ymax = max(value)
	drop if ymax==0
	drop ymax
	export delimited using "$csv\2. WB long\heatwave_`cntry'.csv", replace
}	
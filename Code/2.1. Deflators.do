*------------------------------------------------------------------------------*
** COUNTRY			World
** YEAR				-
** DATA NAME		CIESIN 2020
** DETAILS			Population Population density (old)
** SOURCE			https://sedac.ciesin.columbia.edu/data/set/gpw-v4-populati
**					on-count-rev11/data-download
**					WDI
** RESOLUTION		Global gridded population database Grid 30 seconds
** SECTION 			Population Density	
** PREPARED BY		Melanie Gross / Marcos Puig Insua
**                  mgross@worldbank.org / mpuiginsua@worldbank.org
**                  April 2023
*------------------------------------------------------------------------------*	

*------------------------------------------------------------------------------*
*                                 Directories                                  *
*------------------------------------------------------------------------------*
/*	
	gl source "E:\CC_Project\Data"
	gl csv "$source\CSV"
	gl data "$source\DTA"
	gl shp "$source\SHP\world"
*/	
*------------------------------------------------------------------------------*
*		                    Prepare WDI data for merge		                   *
*------------------------------------------------------------------------------*	
	
	import delimited using "$csv\WDI\Population.csv", clear varnames(1)   
	drop if _n>1330
	forvalues h = 1972(1)2021{
		replace yr`h' = "." if yr`h'==".."
		destring  yr`h', replace
	}
	drop if inlist(countryname,"World","Sub-Saharan Africa","South Asia (IDA & IBRD)","South Asia","Small states","Post-demographic dividend","Pre-demographic dividend","Other small states")
	drop if inlist(countryname,"Pacific island small states","OECD members","Not classified","Middle income"," Middle East & North Africa","Low & middle income","Low income","Lower middle income")
	drop if inlist(countryname,"Late-demographic dividend","Latin America & Caribbean","IBRD only","IDA & IBRD total","IDA blend","IDA only","IDA total","Heavily indebted poor countries (HIPC)")
	drop if inlist(countryname,"High income","Europe & Central Asia","Euro area","East Asia & Pacific","Early-demographic dividend","Central Europe and the Baltics","Caribbean small states")
	drop if inlist(countryname,"Arab World","Africa Western and Central","Africa Eastern and Southern")
	
	drop if inlist(countryname,"East Asia & Pacific (excluding high income)","East Asia & Pacific (IDA & IBRD countries)","Europe & Central Asia (excluding high income)")
	drop if inlist(countryname,"Europe & Central Asia (IDA & IBRD countries)","European Union","Fragile and conflict affected situations","Latin America & Caribbean (excluding high income)")
	drop if inlist(countryname,"Latin America & the Caribbean (IDA & IBRD countries)","Least developed countries: UN classification","Middle East & North Africa")
	drop if inlist(countryname,"Middle East & North Africa (excluding high income)","Middle East & North Africa (IDA & IBRD countries)","North America","Sub-Saharan Africa (excluding high income)")
	drop if inlist(countryname,"Sub-Saharan Africa (IDA & IBRD countries)","Upper middle income")
	
	replace seriesname = "p1" if seriesname=="Population ages 0-14 (% of total population)"
	replace seriesname = "p2" if seriesname=="Population ages 15-64 (% of total population)"
	replace seriesname = "p3" if seriesname=="Population ages 65 and above (% of total population)"
	replace seriesname = "population" if seriesname=="Population, total"
	replace seriesname = "pf" if seriesname=="Population, female (% of total population)"
	reshape long yr, i(countryname countrycode seriesname)
	drop seriescode
	rename _j year
	reshape wide yr, i(countryname countrycode year) j(seriesname) string
	rename yr* *
	replace countryname = "American Samoa (U.S.)" if countryname=="American Samoa"
	replace countryname = "Aruba (Neth.)" if countryname=="Aruba"
	replace countryname = "The Bahamas" if countryname=="Bahamas, The"
	replace countryname = "Bermuda (U.K.)" if countryname=="Bermuda"
	replace countryname = "British Virgin Islands (U.K.)" if countryname=="British Virgin Islands"
	replace countryname = "Cape Verde" if countryname=="Cabo Verde"
	replace countryname = "Cayman Islands (U.K.)" if countryname=="Cayman Islands"
	replace countryname = "Democratic Republic of Congo" if countryname=="Congo, Dem. Rep."
	replace countryname = "Congo" if countryname=="Congo, Rep."
	replace countryname = "Côte d'Ivoire" if countryname=="Cote d'Ivoire"
	replace countryname = "Curaçao (Neth.)" if countryname=="Curacao"
	replace countryname = "Czech Republic" if countryname=="Czechia"
	replace countryname = "Arab Republic of Egypt" if countryname=="Egypt, Arab Rep."
	replace countryname = "Swaziland" if countryname=="Eswatini"
	replace countryname = "Faroe Islands (Den.)" if countryname=="Faroe Islands"
	replace countryname = "French Polynesia (Fr.)" if countryname=="French Polynesia"
	replace countryname = "The Gambia" if countryname=="Gambia, The"
	replace countryname = "Gibraltar (U.K.)" if countryname=="Gibraltar"
	replace countryname = "Greenland (Den.)" if countryname=="Greenland"
	replace countryname = "Guam (U.S.)" if countryname=="Guam"
	replace countryname = "Hong Kong, SAR" if countryname=="Hong Kong SAR, China"
	replace countryname = "Islamic Republic of Iran" if countryname=="Iran, Islamic Rep."
	replace countryname = "Isle of Man (U.K.)" if countryname=="Isle of Man"
	replace countryname = "D. P. R. of Korea" if countryname=="Korea, Dem. People's Rep."
	replace countryname = "Republic of Korea" if countryname=="Korea, Rep."
	replace countryname = "Lao People's Democratic Republic" if countryname=="Lao PDR"
	replace countryname = "Macau, SAR" if countryname=="Macao SAR, China"
	replace countryname = "Federated States of Micronesia" if countryname=="Micronesia, Fed. Sts."
	replace countryname = "FYR of Macedonia" if countryname=="North Macedonia"
	replace countryname = "Northern Mariana Islands (U.S.)" if countryname=="Northern Mariana Islands"
	replace countryname = "Puerto Rico (U.S.)" if countryname=="Puerto Rico"
	replace countryname = "São Tomé and Príncipe" if countryname=="Sao Tome and Principe"
	replace countryname = "Sint Maarten (Neth.)" if countryname=="Sint Maarten (Dutch part)"
	replace countryname = "Saint Kitts and Nevis" if countryname=="St. Kitts and Nevis"
	replace countryname = "Saint Lucia" if countryname=="St. Lucia"
	replace countryname = "Saint-Martin (Fr.)" if countryname=="St. Martin (French part)"
	replace countryname = "Saint Vincent and the Grenadines" if countryname=="St. Vincent and the Grenadines"
	replace countryname = "Turkey" if countryname=="Turkiye"
	replace countryname = "Turks and Caicos Islands (U.K.)" if countryname=="Turks and Caicos Islands"
	replace countryname = "United States of America" if countryname=="United States"
	replace countryname = "R. B. de Venezuela" if countryname=="Venezuela, RB"
	replace countryname = "United States Virgin Islands (U.S.)" if countryname=="Virgin Islands (U.S.)"
	replace countryname = "Republic of Yemen" if countryname=="Yemen, Rep."
	replace countryname = "New Caledonia (Fr.)" if countryname=="New Caledonia"	
	save "$data\3. Final\WDI\stop", replace
	
*------------------------------------------------------------------------------*
*									  IPMUS								       *
*------------------------------------------------------------------------------*	
	
	clear all
	set obs 0
	gen adm0 = .
	gen adm0_lb = ""
	gen original = .	
	save "$data\3. Final\WDI\Deflators_IPUMS", replace	
	foreach cntry in 32 40 50 51 68 72 76 104 112 116 120 152 156 170 188 192 204 214 218 222 231 242 250 275 288 300 320 324 332 340 356 360 364 368 372 376 380 388 400 404 417 418 426 430 454 458 466 480 484 496 504 508 524 558 566 586 591 598 600 604 608 616 620 630 642 643 646 662 686 694 703 704 705 710 716 724 728 729 740 756 764 768 780 792 800 804 818 826 834 854 858 862 894{
	use "$data\0. Key\IPUMS\inter_`cntry'", clear
	collapse (sum) original=p_wgt, by(adm0_lb adm0) 
	append using "$data\3. Final\WDI\Deflators_IPUMS"
	save "$data\3. Final\WDI\Deflators_IPUMS", replace
	}
	recast str adm0_lb
	save "$data\3. Final\WDI\Deflators_IPUMS", replace	

	use "$data\3. Final\WDI\stop", clear
    replace countryname = "Egypt" if countryname=="Arab Republic of Egypt"
    replace countryname = "Iran" if countryname=="Islamic Republic of Iran"
    replace countryname = "Kyrghzstan" if countryname=="Kyrgyz Republic"
    replace countryname = "Palestine" if countryname=="West Bank and Gaza"
    replace countryname = "Puerto Rico" if countryname=="Puerto Rico (U.S.)"
    replace countryname = "Russia" if countryname=="Russian Federation"
    replace countryname = "Slovakia" if countryname=="Slovak Republic"
    replace countryname = "Venezuela" if countryname=="R. B. de Venezuela"	
	rename countryname adm0_lb
	merge m:1 adm0_lb using "$data\3. Final\WDI\Deflators_IPUMS", keep(3) nogen
	gen deflator = population/original
	gen pm = 100-pf
	foreach suf in m f 1 2 3{
	gen deflator_`suf' = (p`suf'/100)*deflator
	}	
	keep adm0 year deflator deflator_m deflator_f deflator_1 deflator_2 deflator_3
	order adm0 year deflator deflator_m deflator_f deflator_1 deflator_2 deflator_3
	lab var deflator "Year deflator"
	lab var deflator_m "Male - year deflator"
	lab var deflator_f "Female - year deflator" 
	lab var deflator_1 "0-14 YoA - year deflator"
	lab var deflator_2 "15-64 YoA - year deflator"
	lab var deflator_3 "65+ YoA - year deflator"
	sort adm0 year 
	save "$data\3. Final\WDI\Deflators_IPUMS", replace
	
*------------------------------------------------------------------------------*
*								  World Bank								   *
*------------------------------------------------------------------------------*	
	
	clear all
	set obs 0
	gen adm0 = .
	gen adm0_lb = ""
	gen original = .		
	save "$data\3. Final\WDI\Deflators_WB", replace
	foreach cntry in 110 95 166 56 149 173 75004 75005 75007 184 154 197 244 30 9 39 168 104 54 213 128 14 5 48 209 208 266 99 146 252 211 220 156 258 11 185 183 207 24 210 222 251 75002 101 151 120 7 71 21 189 214 157 60 74578 33364 245 160 58 47 246 148 40 212 163 82 200 91 135 242 90 123 75 141 235 64 201 43 262 224 3 2647 241 142 205 75008 108 83 31 70 105 72 13 87 28 165 69 61 137 76 78 223 121 243 199 144 191 34 27 231 92 63 178 177 237 41 103 20 65 111 18 67 147 62 29 221 180 2648 44 140 23 77 119 147296 126 264 139 253 94 225 97 113 152 248 73 130 240 202 26 217 198 175 19 196 239 89 42 233 255 106 260 153 138 238 122 59 203 114 66 107 249 271 192 269 182 186 256 1 150 194 45 226 170 169 187 85 179 229 49 118 74 270 257 57 171 133 93 236 188 261 172 263 8 116 33 79 254 167 51 117 195 115 35 250 12 84 227 40765 159 234 50 6 155 4 181 132 68 37 145 215 17 147295 204 98{
	use "$data\0. Key\World Bank\inter_`cntry'", clear	
	collapse (sum) original=p_wgt, by(adm0_lb adm0) 
	append using "$data\3. Final\WDI\Deflators_WB"
	save "$data\3. Final\WDI\Deflators_WB", replace
	}	
	recast str adm0_lb
	save "$data\3. Final\WDI\Deflators_WB", replace	
	
	
	use "$data\3. Final\WDI\stop", clear
	rename countryname adm0_lb
	merge m:1 adm0_lb using "$data\3. Final\WDI\Deflators_WB", keep(2 3) nogen	
	gen deflator = population/original
	gen pm = 100-pf
	foreach suf in m f 1 2 3{
	gen deflator_`suf' = (p`suf'/100)*deflator
	}	
	keep adm0 year deflator deflator_m deflator_f deflator_1 deflator_2 deflator_3
	order adm0 year deflator deflator_m deflator_f deflator_1 deflator_2 deflator_3
	lab var deflator "Year deflator"
	lab var deflator_m "Male - year deflator"
	lab var deflator_f "Female - year deflator" 
	lab var deflator_1 "0-14 YoA - year deflator"
	lab var deflator_2 "15-64 YoA - year deflator"
	lab var deflator_3 "65+ YoA - year deflator"
	sort adm0 year 
	save "$data\3. Final\WDI\Deflators_WB", replace	

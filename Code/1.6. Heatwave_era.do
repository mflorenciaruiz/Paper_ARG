*------------------------------------------------------------------------------*
** COUNTRY			World
** YEAR				1951-2021
** DATA NAME		ERA
** SECTION 			Identify Heat waves at the grid level
** PREPARED BY		Melanie Gross / Marcos Puig Insua
**                  mgross@worldbank.org / mpuiginsua@worldbank.org
**                 	April 2023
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
*				  			 First version (WSDI)	  						   *
*------------------------------------------------------------------------------*	
/*
	use "$data\1. Raw\wsdi_era", clear
	gen hw_d45_ = (days>=45)
	gen hw_d60_ = (days>=60)
	gen hw_d75_ = (days>=75)
	keep hw_d45_ hw_d60_ hw_d75_ id year
	reshape wide hw_d45_ hw_d60_ hw_d75_ , i(id) j(year)
	save "$data\2. Midd\heatwave_era_wb_v1", replace
		
	foreach cntry in 32 40 50 51 68 72 76 104 112 116 120 152 156 170 188 192 204 214 218 222 231 242 250 275 288 300 320 324 332 340 356 360 364 368 372 376 380 388 400 404 417 418 426 430 454 458 466 480 484 496 504 508 524 558 566 586 591 598 600 604 608 616 620 630 642 643 646 662 686 694 703 704 705 710 716 724 728 729 740 756 764 768 780 792 800 804 818 826 834 854 858 862 894{
	use "$data\0. Key\IPUMS\inter_`cntry'", clear
	keep adm0 adm_lst gi id p_wgt g_wgt
	merge m:1 id using "$data\2. Midd\heatwave_era_wb_v1", nogen keep(1 3)
	reshape long hw_d45_ hw_d60_ hw_d75_, i(adm0 adm_lst gi id p_wgt g_wgt)
	rename _j year
	drop if !inrange(year,1987,1991) & inlist(adm0,662)
	drop if !inrange(year,1993,1997) & inlist(adm0,368)
	drop if !inrange(year,1994,1998) & inlist(adm0,586)
	drop if !inrange(year,1996,2000) & inlist(adm0,156,458,496,598,756,764,792,840) 
	drop if !inrange(year,1997,2001) & inlist(adm0,340,388,804,826,862)	
	drop if !inrange(year,1998,2002) & inlist(adm0,320,600,705)		
	drop if !inrange(year,1999,2003) & inlist(adm0,332)
	drop if !inrange(year,2000,2004) & inlist(adm0,400)		
	drop if !inrange(year,2001,2005) & inlist(adm0,120,170,418,558)	
	drop if !inrange(year,2002,2006) & inlist(adm0,426,818,854)			
	drop if !inrange(year,2003,2007) & inlist(adm0,222,231,508,604)
	drop if !inrange(year,2004,2008) & inlist(adm0,116,376,430,454,728,729)	
	drop if !inrange(year,2005,2009) & inlist(adm0,112,356,404,417,466,704)	
	drop if !inrange(year,2006,2010) & inlist(adm0,32,76,214,218,246,288,360,566,591,608,630,643,768,894)	
	drop if !inrange(year,2007,2011) & inlist(adm0,40,50,51,72,124,188,250,300,348,364,380,480,524,528,616,620,642,703,724,780,858)	
	drop if !inrange(year,2008,2012) & inlist(adm0,68,192,646,716,740,834)	
	drop if !inrange(year,2009,2013) & inlist(adm0,204,686)		
	drop if !inrange(year,2010,2014) & inlist(adm0,104,242,324,504,800)		
	drop if !inrange(year,2011,2015) & inlist(adm0,484,694)	
	drop if !inrange(year,2012,2016) & inlist(adm0,372,710)		
	drop if !inrange(year,2013,2017) & inlist(adm0,152,275)		
	rename *_ *
	preserve
	collapse (mean) hw_d45 hw_d60 hw_d75 [aw=g_wgt], by(adm0 adm_lst year)
	rename(hw_d45 hw_d60 hw_d75)(haa45 haa60 haa75)
	save "$data/daa", replace
	restore 	
	collapse (mean) hw_d45 hw_d60 hw_d75 [aw=p_wgt], by(adm0 adm_lst year)
	rename(hw_d45 hw_d60 hw_d75)(hap45 hap60 hap75)
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	save "$data\3. Final\IPUMS\heatwave_`cntry'_v1", replace
	}
	
foreach cntry in 110 129 95 164 265 166 56 149 173 75004 75005 75007 184 38 154 197 244 30 9 39 168 104 54 213 128 14 5 48 209 208 266 99 146 252 211 220 156 258 11 185 183 207 24 210 222 251 75002 101 151 120 7 71 109 21 189 214 157 60 74578 33364 245 160 58 47 246 148 40 212 163 82 200 91 135 242 90 123 75 141 228 235 64 201 43 262 224 3 2647 241 142 205 75008 108 83 31 70 105 72 13 87 88 28 165 69 61 137 76 78 223 121 243 199 144 191 34 27 231 92 63 178 177 237 41 103 20 65 111 18 67 147 62 29 221 180 2648 44 140 23 77 119 147296 126 264 139 253 94 225 97 113 152 248 73 130 240 202 26 217 198 175 19 196 239 89 42 233 255 106 260 153 138 238 122 59 203 114 66 107 249 271 192 269 182 186 256 1 150 194 45 226 170 169 187 85 179 229 49 118 74 270 257 57 171 133 93 236 188 261 172 263 162 8 116 33 79 254 167 51 117 195 115 35 250 12 84 227 40765 159 234 50 6 155 4 181 132 68 37 145 215 17 259 147295 46 98 204{
		
	use "$data\0. Key\World Bank\inter_`cntry'", clear
	keep adm0 adm_lst gi id p_wgt g_wgt
	merge m:1 id using "$data\2. Midd\heatwave_era_wb_v1", nogen keep(1 3)
	reshape long hw_d45_ hw_d60_ hw_d75_, i(adm0 adm_lst gi id p_wgt g_wgt)
	rename _j year
	rename *_ *
	preserve
	collapse (mean) hw_d45 hw_d60 hw_d75 [aw=g_wgt], by(adm0 adm_lst year)
	rename(hw_d45 hw_d60 hw_d75)(haa45 haa60 haa75)
	save "$data/daa", replace
	restore
	collapse (mean) hw_d45 hw_d60 hw_d75 [aw=p_wgt], by(adm0 adm_lst year)
	rename(hw_d45 hw_d60 hw_d75)(hap45 hap60 hap75)
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen
	erase "$data/daa.dta"
	recode hap45 hap60 hap75 (0=.)
	save "$data\3. Final\World Bank\heatwave_`cntry'_v1", replace
	}	
*/	
*------------------------------------------------------------------------------*
*						    Second version (Hd35/40)						   *
*------------------------------------------------------------------------------*	
/*	
	use "$data\1. Raw\hd35_era", clear
	gen quarter = .
	replace quarter = 1 if inrange(month,1,3)
	replace quarter = 2 if inrange(month,4,6)
	replace quarter = 3 if inrange(month,7,9)
	replace quarter = 4 if inrange(month,10,12)
	preserve
	collapse (sum) days, by(id year quarter) 
	collapse (mean) days_mn=days (sd) days_sd=days, by(id quarter)
	save "$data\st", replace
	restore	
	merge m:1 id quarter using "$data\st", nogen
	erase "$data\st.dta"
	gen h3520 = (days>days_mn+2*days_sd) 
	gen h3525 = (days>days_mn+2.5*days_sd) 
	collapse (max) h3520 h3525, by(id year)
	rename(h3520 h3525)(h3520_ h3525_)
	keep h3520_ h3525_ id year
	reshape wide h3520_ h3525_ , i(id) j(year)
	save "$data\2. Midd\heatwave_era_wb_v2", replace
	
	use "$data\1. Raw\hd40_era", clear
	gen quarter = .
	replace quarter = 1 if inrange(month,1,3)
	replace quarter = 2 if inrange(month,4,6)
	replace quarter = 3 if inrange(month,7,9)
	replace quarter = 4 if inrange(month,10,12)
	preserve
	collapse (sum) days, by(id year quarter) 
	collapse (mean) days_mn=days (sd) days_sd=days, by(id quarter)
	save "$data\st", replace
	restore	
	merge m:1 id quarter using "$data\st", nogen
	erase "$data\st.dta"
	gen h4020 = (days>days_mn+2*days_sd) 
	gen h4025 = (days>days_mn+2.5*days_sd) 
	collapse (max) h4020 h4025, by(id year)
	rename(h4020 h4025)(h4020_ h4025_)
	keep h4020_ h4025_ id year
	reshape wide h4020_ h4025_ , i(id) j(year)	
	merge 1:1 id using "$data\2. Midd\heatwave_era_wb_v2", nogen
	aorder 
	order id
	save "$data\2. Midd\heatwave_era_wb_v2", replace 
	
	
	foreach cntry in 32 40 50 51 68 72 76 104 112 116 120 152 156 170 188 192 204 214 218 222 231 242 250 275 288 300 320 324 332 340 356 360 364 368 372 376 380 388 400 404 417 418 426 430 454 458 466 480 484 496 504 508 524 558 566 586 591 598 600 604 608 616 620 630 642 643 646 662 686 694 703 704 705 710 716 724 728 729 740 756 764 768 780 792 800 804 818 826 834 854 858 862 894{
	use "$data\0. Key\IPUMS\inter_`cntry'", clear
	keep adm0 adm_lst gi id p_wgt g_wgt
	merge m:1 id using "$data\2. Midd\heatwave_era_wb_v2", nogen keep(1 3)
	reshape long h3520_ h3525_ h4020_ h4025_, i(adm0 adm_lst gi id p_wgt g_wgt)
	rename _j year
	drop if !inrange(year,1987,1991) & inlist(adm0,662)
	drop if !inrange(year,1993,1997) & inlist(adm0,368)
	drop if !inrange(year,1994,1998) & inlist(adm0,586)
	drop if !inrange(year,1996,2000) & inlist(adm0,156,458,496,598,756,764,792,840) 
	drop if !inrange(year,1997,2001) & inlist(adm0,340,388,804,826,862)	
	drop if !inrange(year,1998,2002) & inlist(adm0,320,600,705)		
	drop if !inrange(year,1999,2003) & inlist(adm0,332)
	drop if !inrange(year,2000,2004) & inlist(adm0,400)		
	drop if !inrange(year,2001,2005) & inlist(adm0,120,170,418,558)	
	drop if !inrange(year,2002,2006) & inlist(adm0,426,818,854)			
	drop if !inrange(year,2003,2007) & inlist(adm0,222,231,508,604)
	drop if !inrange(year,2004,2008) & inlist(adm0,116,376,430,454,728,729)	
	drop if !inrange(year,2005,2009) & inlist(adm0,112,356,404,417,466,704)	
	drop if !inrange(year,2006,2010) & inlist(adm0,32,76,214,218,246,288,360,566,591,608,630,643,768,894)	
	drop if !inrange(year,2007,2011) & inlist(adm0,40,50,51,72,124,188,250,300,348,364,380,480,524,528,616,620,642,703,724,780,858)	
	drop if !inrange(year,2008,2012) & inlist(adm0,68,192,646,716,740,834)	
	drop if !inrange(year,2009,2013) & inlist(adm0,204,686)		
	drop if !inrange(year,2010,2014) & inlist(adm0,104,242,324,504,800)		
	drop if !inrange(year,2011,2015) & inlist(adm0,484,694)	
	drop if !inrange(year,2012,2016) & inlist(adm0,372,710)		
	drop if !inrange(year,2013,2017) & inlist(adm0,152,275)		
	rename *_ *
	preserve
	collapse (mean) h3520 h3525 h4020 h4025 [aw=g_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwaa3520 hwaa3525 hwaa4020 hwaa4025)
	save "$data/daa", replace
	restore 	
	collapse (mean) h3520 h3525 h4020 h4025 [aw=p_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwap3520 hwap3525 hwap4020 hwap4025)
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	save "$data\3. Final\IPUMS\heatwave_`cntry'_v2", replace
	}	
	
	
foreach cntry in 110 95 166 56 149 173 75004 75005 75007 184 154 197 244 30 9 39 168 104 54 213 128 14 5 48 209 208 266 99 146 252 211 220 156 258 11 185 183 207 24 210 222 251 75002 101 151 120 7 71 21 189 214 157 60 74578 33364 245 160 58 47 246 148 40 212 163 82 200 91 135 242 90 123 75 141 235 64 201 43 262 224 3 2647 241 142 205 75008 108 83 31 70 105 72 13 87 28 165 69 61 137 76 78 223 121 243 199 144 191 34 27 231 92 63 178 177 237 41 103 20 65 111 18 67 147 62 29 221 180 2648 44 140 23 77 119 147296 126 264 139 253 94 225 97 113 152 248 73 130 240 202 26 217 198 175 19 196 239 89 42 233 255 106 260 153 138 238 122 59 203 114 66 107 249 271 192 269 182 186 256 1 150 194 45 226 170 169 187 85 179 229 49 118 74 270 257 57 171 133 93 236 188 261 172 263 8 116 33 79 254 167 51 117 195 115 35 250 12 84 227 40765 159 234 50 6 155 4 181 132 68 37 145 215 17 147295 204 98{
qui{	
	use "$data\0. Key\World Bank\inter_`cntry'", clear
	keep adm0 adm_lst gi id p_wgt g_wgt
	merge m:1 id using "$data\2. Midd\heatwave_era_wb_v2", nogen keep(1 3)
	reshape long h3520_ h3525_ h4020_ h4025_, i(adm0 adm_lst gi id p_wgt g_wgt)
	rename _j year	
	rename *_ *
	preserve
	collapse (mean) h3520 h3525 h4020 h4025 [aw=g_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwaa3520 hwaa3525 hwaa4020 hwaa4025)
	save "$data/daa", replace
	restore
 	egen ptot = total(p_wgt)
	if ptot==0{
	drop ptot
	duplicates drop adm0 adm_lst year, force
	keep  adm0 adm_lst year
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	foreach var in hwap3520 hwap3525 hwap4020 hwap4025{
		gen `var' = -999
	}
	save "$data\3. Final\World Bank\heatwave_`cntry'_v2", replace		
	}
	else{
	drop ptot
	collapse (mean) h3520 h3525 h4020 h4025 [aw=p_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwap3520 hwap3525 hwap4020 hwap4025)
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	recode hwap3520 hwap3525 hwap4020 hwap4025 (.=-999)
	save "$data\3. Final\World Bank\heatwave_`cntry'_v2", replace
	}
}	
	tab adm0
	sum hwaa3520 hwaa3525 hwaa4020 hwaa4025 hwap3520 hwap3525 hwap4020 hwap4025
	}	
*/			
*------------------------------------------------------------------------------*
*				  	   Third version (Hd35/40 + WSDI)  						   *
*------------------------------------------------------------------------------*
/*		
	use "$data\1. Raw\hd35_era", clear
	gen quarter = .
	replace quarter = 1 if inrange(month,1,3)
	replace quarter = 2 if inrange(month,4,6)
	replace quarter = 3 if inrange(month,7,9)
	replace quarter = 4 if inrange(month,10,12)
	preserve
	collapse (sum) days, by(id year quarter) 
	collapse (mean) days_mn=days (sd) days_sd=days, by(id quarter)
	save "$data\st", replace
	restore	
	merge m:1 id quarter using "$data\st", nogen
	erase "$data\st.dta"
	gen h3520 = (days>days_mn+2*days_sd) 
	gen h3525 = (days>days_mn+2.5*days_sd) 
	collapse (max) h3520 h3525, by(id year)
	rename(h3520 h3525)(h3520_ h3525_)
	save "$data\2. Midd\heatwave_era_wb_v3", replace
	
	use "$data\1. Raw\hd40_era", clear
	gen quarter = .
	replace quarter = 1 if inrange(month,1,3)
	replace quarter = 2 if inrange(month,4,6)
	replace quarter = 3 if inrange(month,7,9)
	replace quarter = 4 if inrange(month,10,12)
	preserve
	collapse (sum) days, by(id year quarter) 
	collapse (mean) days_mn=days (sd) days_sd=days, by(id quarter)
	save "$data\st", replace
	restore	
	merge m:1 id quarter using "$data\st", nogen
	erase "$data\st.dta"
	gen h4020 = (days>days_mn+2*days_sd) 
	gen h4025 = (days>days_mn+2.5*days_sd) 
	collapse (max) h4020 h4025, by(id year)		
	merge 1:1 id year using "$data\2. Midd\heatwave_era_wb_v3", nogen	
	merge 1:1 id year using "$data\1. Raw\wsdi_era", nogen	
	recode h3520 h3525 h4020 h4025 (1=0) if days<6
	keep id year h3520 h3525 h4020 h4025
	rename (h3520 h3525 h4020 h4025)(h3520_ h3525_ h4020_ h4025_)
	reshape wide h3520_ h3525_ h4020_ h4025_, i(id) j(year)
	save "$data\2. Midd\heatwave_era_wb_v3", replace	
	
	
	
	foreach cntry in 32 40 50 51 68 72 76 104 112 116 120 152 156 170 188 192 204 214 218 222 231 242 250 275 288 300 320 324 332 340 356 360 364 368 372 376 380 388 400 404 417 418 426 430 454 458 466 480 484 496 504 508 524 558 566 586 591 598 600 604 608 616 620 630 642 643 646 662 686 694 703 704 705 710 716 724 728 729 740 756 764 768 780 792 800 804 818 826 834 854 858 862 894{
	use "$data\0. Key\IPUMS\inter_`cntry'", clear
	keep adm0 adm_lst gi id p_wgt g_wgt
	merge m:1 id using "$data\2. Midd\heatwave_era_wb_v3", nogen keep(1 3)
	reshape long h3520_ h3525_ h4020_ h4025_, i(adm0 adm_lst gi id p_wgt g_wgt)
	rename _j year
	drop if !inrange(year,1987,1991) & inlist(adm0,662)
	drop if !inrange(year,1993,1997) & inlist(adm0,368)
	drop if !inrange(year,1994,1998) & inlist(adm0,586)
	drop if !inrange(year,1996,2000) & inlist(adm0,156,458,496,598,756,764,792,840) 
	drop if !inrange(year,1997,2001) & inlist(adm0,340,388,804,826,862)	
	drop if !inrange(year,1998,2002) & inlist(adm0,320,600,705)		
	drop if !inrange(year,1999,2003) & inlist(adm0,332)
	drop if !inrange(year,2000,2004) & inlist(adm0,400)		
	drop if !inrange(year,2001,2005) & inlist(adm0,120,170,418,558)	
	drop if !inrange(year,2002,2006) & inlist(adm0,426,818,854)			
	drop if !inrange(year,2003,2007) & inlist(adm0,222,231,508,604)
	drop if !inrange(year,2004,2008) & inlist(adm0,116,376,430,454,728,729)	
	drop if !inrange(year,2005,2009) & inlist(adm0,112,356,404,417,466,704)	
	drop if !inrange(year,2006,2010) & inlist(adm0,32,76,214,218,246,288,360,566,591,608,630,643,768,894)	
	drop if !inrange(year,2007,2011) & inlist(adm0,40,50,51,72,124,188,250,300,348,364,380,480,524,528,616,620,642,703,724,780,858)	
	drop if !inrange(year,2008,2012) & inlist(adm0,68,192,646,716,740,834)	
	drop if !inrange(year,2009,2013) & inlist(adm0,204,686)		
	drop if !inrange(year,2010,2014) & inlist(adm0,104,242,324,504,800)		
	drop if !inrange(year,2011,2015) & inlist(adm0,484,694)	
	drop if !inrange(year,2012,2016) & inlist(adm0,372,710)		
	drop if !inrange(year,2013,2017) & inlist(adm0,152,275)		
	rename *_ *
	preserve
	collapse (mean) h3520 h3525 h4020 h4025 [aw=g_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwaa3520 hwaa3525 hwaa4020 hwaa4025)
	save "$data/daa", replace
	restore 	
	collapse (mean) h3520 h3525 h4020 h4025 [aw=p_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwap3520 hwap3525 hwap4020 hwap4025)
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	save "$data\3. Final\IPUMS\heatwave_`cntry'_v3", replace
	}	
	
	
foreach cntry in 110 95 166 56 149 173 75004 75005 75007 184 154 197 244 30 9 39 168 104 54 213 128 14 5 48 209 208 266 99 146 252 211 220 156 258 11 185 183 207 24 210 222 251 75002 101 151 120 7 71 21 189 214 157 60 74578 33364 245 160 58 47 246 148 40 212 163 82 200 91 135 242 90 123 75 141 235 64 201 43 262 224 3 2647 241 142 205 75008 108 83 31 70 105 72 13 87 28 165 69 61 137 76 78 223 121 243 199 144 191 34 27 231 92 63 178 177 237 41 103 20 65 111 18 67 147 62 29 221 180 2648 44 140 23 77 119 147296 126 264 139 253 94 225 97 113 152 248 73 130 240 202 26 217 198 175 19 196 239 89 42 233 255 106 260 153 138 238 122 59 203 114 66 107 249 271 192 269 182 186 256 1 150 194 45 226 170 169 187 85 179 229 49 118 74 270 257 57 171 133 93 236 188 261 172 263 8 116 33 79 254 167 51 117 195 115 35 250 12 84 227 40765 159 234 50 6 155 4 181 132 68 37 145 215 17 147295 204 98{
qui{	
	use "$data\0. Key\World Bank\inter_`cntry'", clear
	keep adm0 adm_lst gi id p_wgt g_wgt
	merge m:1 id using "$data\2. Midd\heatwave_era_wb_v3", nogen keep(1 3)
	reshape long h3520_ h3525_ h4020_ h4025_, i(adm0 adm_lst gi id p_wgt g_wgt)
	rename _j year	
	rename *_ *
	preserve
	collapse (mean) h3520 h3525 h4020 h4025 [aw=g_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwaa3520 hwaa3525 hwaa4020 hwaa4025)
	save "$data/daa", replace
	restore
 	egen ptot = total(p_wgt)
	if ptot==0{
	drop ptot
	duplicates drop adm0 adm_lst year, force
	keep  adm0 adm_lst year
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	foreach var in hwap3520 hwap3525 hwap4020 hwap4025{
		gen `var' = -999
	}
	save "$data\3. Final\World Bank\heatwave_`cntry'_v3", replace		
	}
	else{
	drop ptot
	collapse (mean) h3520 h3525 h4020 h4025 [aw=p_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwap3520 hwap3525 hwap4020 hwap4025)
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	recode hwap3520 hwap3525 hwap4020 hwap4025 (.=-999)
	save "$data\3. Final\World Bank\heatwave_`cntry'_v3", replace
	}
}	
	tab adm0
	sum hwaa3520 hwaa3525 hwaa4020 hwaa4025 hwap3520 hwap3525 hwap4020 hwap4025
	}	
*/		
*------------------------------------------------------------------------------*
*			Fourth version (Hd35/40 + Relvant month correction + WSDI)   	   *
*------------------------------------------------------------------------------*
/*		
	use "$data\1. Raw\hd35_era", clear	
	preserve
	collapse (mean) days_mn=days (sd) days_sd=days, by(id month)
	save "$data\st", replace
	restore	
	merge m:1 id month using "$data\st", nogen
	erase "$data\st.dta"
	gen h3520 = (days>days_mn+2*days_sd) 
	gen h3525 = (days>days_mn+2.5*days_sd) 
	replace year = year+1 if month==12
	replace h3520 = . if inlist(month,3,4,5,6,7,8,9,10,11) & latitude<0
	replace h3525 = . if inlist(month,3,4,5,6,7,8,9,10,11) & latitude<0
	replace h3520 = . if inlist(month,1,2,3,4,5,9,10,11,12) & latitude>0
	replace h3525 = . if inlist(month,1,2,3,4,5,9,10,11,12) & latitude>0		
	collapse (max) h3520 h3525, by(id year)
	drop if year==2021
	save "$data\2. Midd\heatwave_era_wb_v4", replace
		
	use "$data\1. Raw\hd40_era", clear
	preserve
	collapse (mean) days_mn=days (sd) days_sd=days, by(id month)
	save "$data\st", replace
	restore	
	merge m:1 id month using "$data\st", nogen
	erase "$data\st.dta"
	gen h4020 = (days>days_mn+2*days_sd) 
	gen h4025 = (days>days_mn+2.5*days_sd) 
	replace year = year+1 if month==12
	replace h4020 = . if inlist(month,3,4,5,6,7,8,9,10,11) & latitude<0
	replace h4025 = . if inlist(month,3,4,5,6,7,8,9,10,11) & latitude<0
	replace h4020 = . if inlist(month,1,2,3,4,5,9,10,11,12) & latitude>0
	replace h4025 = . if inlist(month,1,2,3,4,5,9,10,11,12) & latitude>0				
	collapse (max) h4020 h4025, by(id year)
	drop if year==2021	
	merge 1:1 id year using "$data\2. Midd\heatwave_era_wb_v4", nogen	
	merge 1:1 id year using "$data\1. Raw\wsdi_era", nogen	
	recode h3520 h3525 h4020 h4025 (1=0) if days<6
	keep id year h3520 h3525 h4020 h4025
	rename (h3520 h3525 h4020 h4025)(h3520_ h3525_ h4020_ h4025_)
	reshape wide h3520_ h3525_ h4020_ h4025_, i(id) j(year)
	save "$data\2. Midd\heatwave_era_wb_v4", replace
		
	
	foreach cntry in 32 40 50 51 68 72 76 104 112 116 120 152 156 170 188 192 204 214 218 222 231 242 250 275 288 300 320 324 332 340 356 360 364 368 372 376 380 388 400 404 417 418 426 430 454 458 466 480 484 496 504 508 524 558 566 586 591 598 600 604 608 616 620 630 642 643 646 662 686 694 703 704 705 710 716 724 728 729 740 756 764 768 780 792 800 804 818 826 834 854 858 862 894{
	use "$data\0. Key\IPUMS\inter_`cntry'", clear
	keep adm0 adm_lst gi id p_wgt g_wgt
	merge m:1 id using "$data\2. Midd\heatwave_era_wb_v4", nogen keep(1 3)
	reshape long h3520_ h3525_ h4020_ h4025_, i(adm0 adm_lst gi id p_wgt g_wgt)
	rename _j year
	drop if !inrange(year,1987,1991) & inlist(adm0,662)
	drop if !inrange(year,1993,1997) & inlist(adm0,368)
	drop if !inrange(year,1994,1998) & inlist(adm0,586)
	drop if !inrange(year,1996,2000) & inlist(adm0,156,458,496,598,756,764,792,840) 
	drop if !inrange(year,1997,2001) & inlist(adm0,340,388,804,826,862)	
	drop if !inrange(year,1998,2002) & inlist(adm0,320,600,705)		
	drop if !inrange(year,1999,2003) & inlist(adm0,332)
	drop if !inrange(year,2000,2004) & inlist(adm0,400)		
	drop if !inrange(year,2001,2005) & inlist(adm0,120,170,418,558)	
	drop if !inrange(year,2002,2006) & inlist(adm0,426,818,854)			
	drop if !inrange(year,2003,2007) & inlist(adm0,222,231,508,604)
	drop if !inrange(year,2004,2008) & inlist(adm0,116,376,430,454,728,729)	
	drop if !inrange(year,2005,2009) & inlist(adm0,112,356,404,417,466,704)	
	drop if !inrange(year,2006,2010) & inlist(adm0,32,76,214,218,246,288,360,566,591,608,630,643,768,894)	
	drop if !inrange(year,2007,2011) & inlist(adm0,40,50,51,72,124,188,250,300,348,364,380,480,524,528,616,620,642,703,724,780,858)	
	drop if !inrange(year,2008,2012) & inlist(adm0,68,192,646,716,740,834)	
	drop if !inrange(year,2009,2013) & inlist(adm0,204,686)		
	drop if !inrange(year,2010,2014) & inlist(adm0,104,242,324,504,800)		
	drop if !inrange(year,2011,2015) & inlist(adm0,484,694)	
	drop if !inrange(year,2012,2016) & inlist(adm0,372,710)		
	drop if !inrange(year,2013,2017) & inlist(adm0,152,275)		
	rename *_ *
	preserve
	collapse (mean) h3520 h3525 h4020 h4025 [aw=g_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwaa3520 hwaa3525 hwaa4020 hwaa4025)
	save "$data/daa", replace
	restore 	
	collapse (mean) h3520 h3525 h4020 h4025 [aw=p_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwap3520 hwap3525 hwap4020 hwap4025)
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	save "$data\3. Final\IPUMS\heatwave_`cntry'_v4", replace
	}	
		
foreach cntry in 110 95 166 56 149 173 75004 75005 75007 184 154 197 244 30 9 39 168 104 54 213 128 14 5 48 209 208 266 99 146 252 211 220 156 258 11 185 183 207 24 210 222 251 75002 101 151 120 7 71 21 189 214 157 60 74578 33364 245 160 58 47 246 148 40 212 163 82 200 91 135 242 90 123 75 141 235 64 201 43 262 224 3 2647 241 142 205 75008 108 83 31 70 105 72 13 87 28 165 69 61 137 76 78 223 121 243 199 144 191 34 27 231 92 63 178 177 237 41 103 20 65 111 18 67 147 62 29 221 180 2648 44 140 23 77 119 147296 126 264 139 253 94 225 97 113 152 248 73 130 240 202 26 217 198 175 19 196 239 89 42 233 255 106 260 153 138 238 122 59 203 114 66 107 249 271 192 269 182 186 256 1 150 194 45 226 170 169 187 85 179 229 49 118 74 270 257 57 171 133 93 236 188 261 172 263 8 116 33 79 254 167 51 117 195 115 35 250 12 84 227 40765 159 234 50 6 155 4 181 132 68 37 145 215 17 147295 204 98{
qui{	
	use "$data\0. Key\World Bank\inter_`cntry'", clear
	keep adm0 adm_lst gi id p_wgt g_wgt
	merge m:1 id using "$data\2. Midd\heatwave_era_wb_v4", nogen keep(1 3)
	reshape long h3520_ h3525_ h4020_ h4025_, i(adm0 adm_lst gi id p_wgt g_wgt)
	rename _j year	
	rename *_ *
	preserve
	collapse (mean) h3520 h3525 h4020 h4025 [aw=g_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwaa3520 hwaa3525 hwaa4020 hwaa4025)
	save "$data/daa", replace
	restore
 	egen ptot = total(p_wgt)
	if ptot==0{
	drop ptot
	duplicates drop adm0 adm_lst year, force
	keep  adm0 adm_lst year
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	foreach var in hwap3520 hwap3525 hwap4020 hwap4025{
		gen `var' = -999
	}
	save "$data\3. Final\World Bank\heatwave_`cntry'_v4", replace		
	}
	else{
	drop ptot
	collapse (mean) h3520 h3525 h4020 h4025 [aw=p_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwap3520 hwap3525 hwap4020 hwap4025)
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	recode hwap3520 hwap3525 hwap4020 hwap4025 (.=-999)
	save "$data\3. Final\World Bank\heatwave_`cntry'_v4", replace
	}
}	
	tab adm0
	sum hwaa3520 hwaa3525 hwaa4020 hwaa4025 hwap3520 hwap3525 hwap4020 hwap4025
	}		
*/	
*------------------------------------------------------------------------------*
*     Fith version (Hd35/40 + 6day base + Relvant month correction + WSDI)     *
*------------------------------------------------------------------------------*
		
	use "$data\1. Raw\hd35_era", clear	
	preserve
	collapse (mean) days_mn=days (sd) days_sd=days, by(id month)
	save "$data\st", replace
	restore	
	merge m:1 id month using "$data\st", nogen
	erase "$data\st.dta"
	gen h3520 = (days>days_mn+2*days_sd & days>=6) 
	gen h3525 = (days>days_mn+2.5*days_sd & days>=6) 
	replace year = year+1 if month==12
	replace h3520 = . if inlist(month,3,4,5,6,7,8,9,10,11) & latitude<0
	replace h3525 = . if inlist(month,3,4,5,6,7,8,9,10,11) & latitude<0
	replace h3520 = . if inlist(month,1,2,3,4,5,9,10,11,12) & latitude>0
	replace h3525 = . if inlist(month,1,2,3,4,5,9,10,11,12) & latitude>0		
	collapse (max) h3520 h3525, by(id year)
	drop if year==2021
	save "$data\2. Midd\heatwave_era_wb_v5", replace
		
	use "$data\1. Raw\hd40_era", clear
	preserve
	collapse (mean) days_mn=days (sd) days_sd=days, by(id month)
	save "$data\st", replace
	restore	
	merge m:1 id month using "$data\st", nogen
	erase "$data\st.dta"
	gen h4020 = (days>days_mn+2*days_sd & days>=6) 
	gen h4025 = (days>days_mn+2.5*days_sd & days>=6) 
	replace year = year+1 if month==12
	replace h4020 = . if inlist(month,3,4,5,6,7,8,9,10,11) & latitude<0
	replace h4025 = . if inlist(month,3,4,5,6,7,8,9,10,11) & latitude<0
	replace h4020 = . if inlist(month,1,2,3,4,5,9,10,11,12) & latitude>0
	replace h4025 = . if inlist(month,1,2,3,4,5,9,10,11,12) & latitude>0				
	collapse (max) h4020 h4025, by(id year)
	drop if year==2021	
	merge 1:1 id year using "$data\2. Midd\heatwave_era_wb_v5", nogen	
	merge 1:1 id year using "$data\1. Raw\wsdi_era", nogen	
	recode h3520 h3525 h4020 h4025 (1=0) if days<6
	keep id year h3520 h3525 h4020 h4025
	rename (h3520 h3525 h4020 h4025)(h3520_ h3525_ h4020_ h4025_)
	reshape wide h3520_ h3525_ h4020_ h4025_, i(id) j(year)
	save "$data\2. Midd\heatwave_era_wb_v5", replace
		
	
	foreach cntry in 32 40 50 51 68 72 76 104 112 116 120 152 156 170 188 192 204 214 218 222 231 242 250 275 288 300 320 324 332 340 356 360 364 368 372 376 380 388 400 404 417 418 426 430 454 458 466 480 484 496 504 508 524 558 566 586 591 598 600 604 608 616 620 630 642 643 646 662 686 694 703 704 705 710 716 724 728 729 740 756 764 768 780 792 800 804 818 826 834 854 858 862 894{
	use "$data\0. Key\IPUMS\inter_`cntry'", clear
	keep adm0 adm_lst gi id p_wgt g_wgt
	merge m:1 id using "$data\2. Midd\heatwave_era_wb_v5", nogen keep(1 3)
	reshape long h3520_ h3525_ h4020_ h4025_, i(adm0 adm_lst gi id p_wgt g_wgt)
	rename _j year
	drop if !inrange(year,1987,1991) & inlist(adm0,662)
	drop if !inrange(year,1993,1997) & inlist(adm0,368)
	drop if !inrange(year,1994,1998) & inlist(adm0,586)
	drop if !inrange(year,1996,2000) & inlist(adm0,156,458,496,598,756,764,792,840) 
	drop if !inrange(year,1997,2001) & inlist(adm0,340,388,804,826,862)	
	drop if !inrange(year,1998,2002) & inlist(adm0,320,600,705)		
	drop if !inrange(year,1999,2003) & inlist(adm0,332)
	drop if !inrange(year,2000,2004) & inlist(adm0,400)		
	drop if !inrange(year,2001,2005) & inlist(adm0,120,170,418,558)	
	drop if !inrange(year,2002,2006) & inlist(adm0,426,818,854)			
	drop if !inrange(year,2003,2007) & inlist(adm0,222,231,508,604)
	drop if !inrange(year,2004,2008) & inlist(adm0,116,376,430,454,728,729)	
	drop if !inrange(year,2005,2009) & inlist(adm0,112,356,404,417,466,704)	
	drop if !inrange(year,2006,2010) & inlist(adm0,32,76,214,218,246,288,360,566,591,608,630,643,768,894)	
	drop if !inrange(year,2007,2011) & inlist(adm0,40,50,51,72,124,188,250,300,348,364,380,480,524,528,616,620,642,703,724,780,858)	
	drop if !inrange(year,2008,2012) & inlist(adm0,68,192,646,716,740,834)	
	drop if !inrange(year,2009,2013) & inlist(adm0,204,686)		
	drop if !inrange(year,2010,2014) & inlist(adm0,104,242,324,504,800)		
	drop if !inrange(year,2011,2015) & inlist(adm0,484,694)	
	drop if !inrange(year,2012,2016) & inlist(adm0,372,710)		
	drop if !inrange(year,2013,2017) & inlist(adm0,152,275)		
	rename *_ *
	preserve
	collapse (mean) h3520 h3525 h4020 h4025 [aw=g_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwaa3520 hwaa3525 hwaa4020 hwaa4025)
	save "$data/daa", replace
	restore 	
	collapse (mean) h3520 h3525 h4020 h4025 [aw=p_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwap3520 hwap3525 hwap4020 hwap4025)
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	save "$data\3. Final\IPUMS\heatwave_`cntry'_v5", replace
	}	
	
	
foreach cntry in 32 110 95 166 56 149 173 75004 75005 75007 184 154 197 244 30 9 39 168 104 54 213 128 14 5 48 209 208 266 99 146 252 211 220 156 258 11 185 183 207 24 210 222 251 75002 101 151 120 7 71 21 189 214 157 60 74578 33364 245 160 58 47 246 148 40 212 163 82 200 91 135 242 90 123 75 141 235 64 201 43 262 224 3 2647 241 142 205 75008 108 83 31 70 105 72 13 87 28 165 69 61 137 76 78 223 121 243 199 144 191 34 27 231 92 63 178 177 237 41 103 20 65 111 18 67 147 62 29 221 180 2648 44 140 23 77 119 147296 126 264 139 253 94 225 97 113 152 248 73 130 240 202 26 217 198 175 19 196 239 89 42 233 255 106 260 153 138 238 122 59 203 114 66 107 249 271 192 269 182 186 256 1 150 194 45 226 170 169 187 85 179 229 49 118 74 270 257 57 171 133 93 236 188 261 172 263 8 116 33 79 254 167 51 117 195 115 35 250 12 84 227 40765 159 234 50 6 155 4 181 132 68 37 145 215 17 147295 204 98{
qui{	
	use "$data\0. Key\World Bank\inter_`cntry'", clear
	keep adm0 adm_lst gi id p_wgt g_wgt
	merge m:1 id using "$data\2. Midd\heatwave_era_wb_v5", nogen keep(1 3)
	reshape long h3520_ h3525_ h4020_ h4025_, i(adm0 adm_lst gi id p_wgt g_wgt)
	rename _j year	
	rename *_ *
	preserve
	collapse (mean) h3520 h3525 h4020 h4025 [aw=g_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwaa3520 hwaa3525 hwaa4020 hwaa4025)
	save "$data/daa", replace
	restore
 	egen ptot = total(p_wgt)
	if ptot==0{
	drop ptot
	duplicates drop adm0 adm_lst year, force
	keep  adm0 adm_lst year
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	foreach var in hwap3520 hwap3525 hwap4020 hwap4025{
		gen `var' = -999
	}
	save "$data\3. Final\World Bank\heatwave_`cntry'_v5", replace		
	}
	else{
	drop ptot
	collapse (mean) h3520 h3525 h4020 h4025 [aw=p_wgt], by(adm0 adm_lst year)
	rename(h3520 h3525 h4020 h4025)(hwap3520 hwap3525 hwap4020 hwap4025)
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	recode hwap3520 hwap3525 hwap4020 hwap4025 (.=-999)
	save "$data\3. Final\World Bank\heatwave_`cntry'_v5", replace
	}
}	
	tab adm0
	sum hwaa3520 hwaa3525 hwaa4020 hwaa4025 hwap3520 hwap3525 hwap4020 hwap4025
	}		
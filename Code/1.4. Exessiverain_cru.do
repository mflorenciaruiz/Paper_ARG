*------------------------------------------------------------------------------*
** COUNTRY			World
** YEAR				1901-2021
** DATA NAME		CRU
** SECTION 			Identify excessive rains at the grid level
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
*                              CRU Excessive rains                             *
*------------------------------------------------------------------------------*
	
	clear all
	set maxvar 120000
	use "$data\1. Raw\pr_cru", clear
	
	preserve
	keep id 
	duplicates drop id, force 
	save "$data\2. Midd\excessiverain_cru_wb", replace   
	restore
	
	keep id year month prec	
	forvalues yr = 1951(1)2020{
	foreach hy in "15" "50"{
	
	*--------------------------------------------------------------------------*
	*                                  Quarter                                 *
	*--------------------------------------------------------------------------*
	preserve
	keep if inrange(year,`yr'-`hy',`yr'-1)
	keep id prec year month
	gen quarter = .
	replace quarter = 1 if inrange(month,1,3)
	replace quarter = 2 if inrange(month,4,6)
	replace quarter = 3 if inrange(month,7,9)
	replace quarter = 4 if inrange(month,10,12)
	collapse (sum) prec, by(id year quarter) 
	collapse (mean) prec_mn=prec (sd) prec_sd=prec, by(id quarter)
	save "$data\sta", replace
	restore
	preserve
	keep if year == `yr'
	gen quarter = .
	replace quarter = 1 if inrange(month,1,3)
	replace quarter = 2 if inrange(month,4,6)
	replace quarter = 3 if inrange(month,7,9)
	replace quarter = 4 if inrange(month,10,12)
	collapse (sum) prec, by(id quarter)	
	merge 1:1 id quarter using "$data\sta", nogen
	erase "$data\sta.dta"

	gen er_h`hy'_sd20_`yr'_q = (prec>prec_mn+2*prec_sd)
	gen er_h`hy'_sd25_`yr'_q = (prec>prec_mn+2.5*prec_sd)
	
	keep id quarter er_*
	reshape wide er_h`hy'_sd20_`yr'_q er_h`hy'_sd25_`yr'_q, i(id) j(quarter)
	merge 1:1 id using "$data\2. Midd\excessiverain_cru_wb", nogen
	save "$data\2. Midd\excessiverain_cru_wb", replace
	restore 	
	
	*--------------------------------------------------------------------------*
	*                                    Year                                  *
	*--------------------------------------------------------------------------*
	
	preserve
	keep if inrange(year,`yr'-`hy',`yr'-1)
	collapse (sum) prec, by(id year) 
	collapse (mean) prec_mn=prec (sd) prec_sd=prec, by(id)
	save "$data\sta", replace
	restore
	preserve
	keep if year == `yr'
	collapse (sum) prec, by(id year) 	
	merge 1:1 id using "$data\sta", nogen
	erase "$data\sta.dta"
	gen er_h`hy'_sd20_`yr'_an = (prec>prec_mn+2*prec_sd)
	gen er_h`hy'_sd25_`yr'_an = (prec>prec_mn+2.5*prec_sd)
	keep id er_*
	merge 1:1 id using "$data\2. Midd\excessiverain_cru_wb", nogen
	aorder 
	order id *_an *_q1 *_q2 *_q3 *_q4
	save "$data\2. Midd\excessiverain_cru_wb", replace
	restore
	
	}
	}
	
*------------------------------------------------------------------------------*
*								IPUMS shp estimates							   *
*------------------------------------------------------------------------------*
	
	foreach cntry in 32 40 50 51 68 72 76 104 112 116 120 152 156 170 188 192 204 214 218 222 231 242 250 275 288 300 320 324 332 340 356 360 364 368 372 376 380 388 400 404 417 418 426 430 454 458 466 480 484 496 504 508 524 558 566 586 591 598 600 604 608 616 620 630 642 643 646 662 686 694 703 704 705 710 716 724 728 729 740 756 764 768 780 792 800 804 818 826 834 854 858 862 894{
	use "$data\0. Key\IPUMS\inter_`cntry'", clear
	keep adm0 adm_lst gi id p_wgt g_wgt
	merge m:1 id using "$data\2. Midd\excessiverain_cru_wb", nogen keep(1 3)
	drop *_q1 *_q2 *_q3 *_q4 
	rename *_an *
	reshape long er_h15_sd20_ er_h15_sd25_ er_h50_sd20_ er_h50_sd25_, i(adm0 adm_lst gi id p_wgt g_wgt)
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
	collapse (mean) er_h15_sd20 er_h15_sd25 er_h50_sd20 er_h50_sd25 [aw=g_wgt], by(adm0 adm_lst year)
	rename(er_h15_sd20 er_h15_sd25 er_h50_sd20 er_h50_sd25)(eaa1520 eaa1525 eaa5020 eaa5025)
	save "$data/daa", replace
	restore 	
	collapse (mean) er_h15_sd20 er_h15_sd25 er_h50_sd20 er_h50_sd25 [aw=p_wgt], by(adm0 adm_lst year)
	rename(er_h15_sd20 er_h15_sd25 er_h50_sd20 er_h50_sd25)(eap1520 eap1525 eap5020 eap5025)
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	save "$data\3. Final\IPUMS\excessiverain_`cntry'", replace
	}	
	
*------------------------------------------------------------------------------*
*                           World bank shp estimates                           *
*------------------------------------------------------------------------------*

foreach cntry in 110 95 166 56 149 173 75004 75005 75007 184 154 197 244 30 9 39 168 104 54 213 128 14 5 48 209 208 266 99 146 252 211 220 156 258 11 185 183 207 24 210 222 251 75002 101 151 120 7 71 21 189 214 157 60 74578 33364 245 160 58 47 246 148 40 212 163 82 200 91 135 242 90 123 75 141 235 64 201 43 262 224 3 2647 241 142 205 75008 108 83 31 70 105 72 13 87 28 165 69 61 137 76 78 223 121 243 199 144 191 34 27 231 92 63 178 177 237 41 103 20 65 111 18 67 147 62 29 221 180 2648 44 140 23 77 119 147296 126 264 139 253 94 225 97 113 152 248 73 130 240 202 26 217 198 175 19 196 239 89 42 233 255 106 260 153 138 238 122 59 203 114 66 107 249 271 192 269 182 186 256 1 150 194 45 226 170 169 187 85 179 229 49 118 74 270 257 57 171 133 93 236 188 261 172 263 8 116 33 79 254 167 51 117 195 115 35 250 12 84 227 40765 159 234 50 6 155 4 181 132 68 37 145 215 17 147295 204 98{
qui{	
	use "$data\0. Key\World Bank\inter_`cntry'", clear
	keep adm0 adm_lst gi id p_wgt g_wgt
	merge m:1 id using "$data\2. Midd\excessiverain_cru_wb", nogen keep(1 3)
	drop *_q1 *_q2 *_q3 *_q4 
	rename *_an *
	reshape long er_h15_sd20_ er_h15_sd25_ er_h50_sd20_ er_h50_sd25_, i(adm0 adm_lst gi id p_wgt g_wgt)
	rename _j year
	rename *_ *
	preserve
	collapse (mean) er_h15_sd20 er_h15_sd25 er_h50_sd20 er_h50_sd25 [aw=g_wgt], by(adm0 adm_lst year)
	rename(er_h15_sd20 er_h15_sd25 er_h50_sd20 er_h50_sd25)(eaa1520 eaa1525 eaa5020 eaa5025)
	save "$data/daa", replace
	restore 	
	egen ptot = total(p_wgt)
	if ptot==0{
	drop ptot
	duplicates drop adm0 adm_lst year, force
	keep  adm0 adm_lst year
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 
	erase "$data/daa.dta"
	foreach var in eap1520 eap1525 eap5020 eap5025{
		gen `var' = -999
	}
	save "$data\3. Final\World Bank\excessiverain_`cntry'", replace	
	}
	else{
	drop ptot
	collapse (mean) er_h15_sd20 er_h15_sd25 er_h50_sd20 er_h50_sd25 [aw=p_wgt], by(adm0 adm_lst year)
	rename(er_h15_sd20 er_h15_sd25 er_h50_sd20 er_h50_sd25)(eap1520 eap1525 eap5020 eap5025)
	merge 1:1 adm0 adm_lst year using "$data/daa", nogen 	
	erase "$data/daa.dta"
	recode eap1520 eap1525 eap5020 eap5025 (.=-999)
	save "$data\3. Final\World Bank\excessiverain_`cntry'", replace
	}
}
	tab adm0 
	sum eaa1520 eaa1525 eaa5020 eaa5025 eap1520 eap1525 eap5020 eap5025
	}

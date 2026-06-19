*------------------------------------------------------------------------------*
** COUNTRY			IPUMS census available
** YEAR				
** DATA NAME		IPUMS international
** SECTION 			Create key for population weights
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
*                                     IPUMS                                    *
*------------------------------------------------------------------------------*
	
	*--------------------------------------------------------------------------*	
	*                            Create unified base                           *
	*--------------------------------------------------------------------------*	
	
	/*Add geo2_us2000_2015*/ 

	foreach ctry in geo2_ar1970_2010 geo2_at1971_2011 geo2_bd1991_2011 geo2_bf1996_2006 geo2_bj1979_2013 geo2_bo1976_2012 geo2_br1980_2010 geo2_cl1982_2017 geo2_cm1976_2005 geo2_cn1982_2000 geo2_co1973_2005 geo2_cr1963_2011 geo2_cu2002_2012 geo2_do1960_2010 geo2_ec1962_2010 geo2_eg1986_2006 geo2_es1981_2020 geo2_et1994_2007 geo2_fj1966_2014 geo2_gh2000_2010 geo2_gn1996_2014 geo2_gr1971_2011 geo2_gt1964_2002 geo2_hn1961_2001 geo2_ht1971_2003 geo2_id1971_2010 geo2_il1972_1995 geo2_in1987_2009 geo2_iq1997_1997 geo2_ir2006_2011 geo2_it2014_2020 geo2_jo2004_2004 geo2_ke1969_2009 geo2_kg1999_2009 geo2_kh1998_2013 geo2_lr1974_1974 geo2_ls2006_2006 geo2_ma2014_2014 geo2_ml1987_2009 geo2_mm2014_2014 geo2_mn2000_2000 geo2_mu1990_2011 geo2_mw1998_2008 geo2_mx1960_2015 geo2_my1970_2000 geo2_mz1997_2007 geo2_ng2007_2010 geo2_ni1971_2005 geo2_np2001_2011 geo2_pa1960_2010 geo2_pe1993_2007 geo2_pg1980_2011 geo2_ph1990_2010 geo2_pk1973_1998 geo2_py1962_2002 geo2_rw2012_2012 geo2_sd2008_2008 geo2_sl2004_2015 geo2_sn1988_2013 geo2_ss2008_2008 geo2_sv1992_2007 geo2_tg2010_2010 geo2_th1990_2000 geo2_tr1985_2000 geo2_tz1988_2012 geo2_ua2001_2001 geo2_ug1991_2014 geo2_uy1985_2011 geo2_ve1971_2001 geo2_vn2009_2009 geo2_za2001_2016 geo2_zm1990_2010 geo2_zw2012_2012{	
	import delimited using "$csv/Double intersection/`ctry'.csv", clear stringcols(2)	
	egen adm_main = mode(cntry_code)
	drop if adm_main!=cntry_code
	drop adm_main
	
	gen miss = (d_wgt==.)
	egen am = max(miss)
	if am==1{
		replace d_wgt = 10*d2_wgt if miss==1
		drop am miss d2_wgt
	}
	else {
		drop miss am
	}

	gen pop = (d_wgt*dn)/1000000	
	collapse (sum) p_wgt=pop, by(cntry_name admin_name cntry_code geolevel2 parent id latitude longitude gid g_wgt)

	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ³", "ó",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ¡", "á",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ©", "é",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂº", "ú",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ±", "ñ",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃÂ¢Ã¢âÂ¬ÃÅ", "Ñ",.)	
		
	replace admin_name = "Außerfern, Tiroler Oberland" if strpos(admin_name, "Tiroler Oberland")
	replace admin_name = "Mittelburgenland, Südburgenland" if strpos(admin_name, "urgenland") & strpos(admin_name, "Mittelb")
	replace admin_name = "Mühlviertel" if strpos(admin_name, "hlviertel")
	replace admin_name = "Niederösterreich-Süd" if strpos(admin_name, "Niede")
	replace admin_name = "Oberkärnten" if strpos(admin_name, "rnten") & strpos(admin_name, "Ober")
	replace admin_name = "Sankt Pölten" if strpos(admin_name, "Sankt P")
	replace admin_name = "Unterkärnten" if strpos(admin_name, "Unterk")
	replace admin_name = "West-und Sädsteiermark" if strpos(admin_name, "West- und S")	
	replace admin_name = "Wiener Umland-Südteil" if strpos(admin_name, "Wiener Umland-S")
	replace admin_name = "Östliche Obersteiermark" if strpos(admin_name, "tliche Obersteiermark")
			
	replace admin_name = subinstr(admin_name, "`=char(173)'","@@",.)
	replace admin_name = ustrfix(admin_name)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ�@@", "í",.)
	replace admin_name = subinstr(admin_name, "`=char(226)'","@@",.)	
	replace admin_name = ustrfix(admin_name)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â©","é",.)	
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â¢", "â",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â§", "ç",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â", "Á",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â£", "ã",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â¡", "á",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â³", "ó",.)	
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â´", "ó",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Âº", "ú",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Âª", "ê", .)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â�@@", "í", .)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Âµ", "õ",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã¢â@@��¬Å@@��", "Ó",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â±", "ñ",.)
	replace admin_name = subinstr(admin_name, "ÁÃƒâ@@��šÃ@@��Â", "Á",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã¢â@@��¬Ëœ", "Ñ",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â", "í", .)	
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��", "ã", .)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã¢â@@��¬Å¡", "Â", .)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã¢â@@��¬Â°", "É", .)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��", "â", .)
	
	rename cntry_name adm0_lb
	rename admin_name adm2_lb 
	rename cntry_code adm0 
	destring adm0, replace
	rename geolevel2 adm2 
	rename parent adm1 
	replace adm1 = 1000*adm0+adm1 if adm1<1000
	keep adm0_lb adm0 adm1 adm2_lb adm2 id gid g_wgt p_wgt
	rename adm2 adm_lst
	tostring adm_lst, gen(adm2)
	destring adm2, replace
	*gen adm_lst = adm2
	gen adm_lst_lb = adm2_lb
	drop if adm0==. | adm1==. | adm0==888
	gen adm1_lb = ""
	order adm0_lb adm0 adm1 adm1_lb adm2_lb adm2 adm_lst adm_lst_lb id gid g_wgt p_wgt	
	qui sum adm0, d 
	save "$data\0. Key\IPUMS\inter_`r(max)'", replace 
	}

	/*Add  "geo1_ca1971_2011"*/
	
	foreach ctry in "geo1_am2001_2011" "geo1_bw1981_2011" "geo1_by1999_2009" "geo1_ch1970_2000" "geo1_tt1970_2011" "geo1_de1970_1987" "geo1_fr1962_2011" "geo1_ie1971_2016" "geo1_jm1982_2001" "geo1_la2005_2005" "geo1_lc1980_1991" "geo1_pl2002_2011" "geo1_pr1980_2010" "geo1_ps1997_2017" "geo1_pt1981_2011" "geo1_ro1977_2011" "geo1_ru2002_2010" "geo1_si2002_2002" "geo1_sk1991_2011" "geo1_sr2004_2012" "geo1_uk1991_2001"{

	*import delimited using "$csv/Double intersection/`ctry'.csv", clear stringcols(2) bindquote(strict) 	/*For botswana*/
	import delimited using "$csv/Double intersection/`ctry'.csv", clear stringcols(2) 
	egen adm_main = mode(cntry_code)
	drop if adm_main!=cntry_code
	drop adm_main
	
	gen miss = (d_wgt==.)
	egen am = max(miss)
	if am==1{
		replace d_wgt = 10*d2_wgt if miss==1
		drop am miss d2_wgt
	}
	else {
		drop miss am
	}

	gen pop = (d_wgt*dn)/1000000	
	collapse (sum) p_wgt=pop, by(cntry_name admin_name cntry_code geolevel1 parent id latitude longitude gid g_wgt)
	
	
	replace admin_name = subinstr(admin_name, "ĂĆĂ˘âŹÂŚĂâĂÂĄ" , "š",.)
	replace admin_name = subinstr(admin_name, "Ãƒâ€¦Ã¢â‚¬Âº", "ś",.)
	replace admin_name = subinstr(admin_name, "Ãƒâ€žÃ¢â‚¬Â¦", "ą",.)
	replace admin_name = subinstr(admin_name, "Ãƒâ€¦Ã¢â‚¬Å¡", "ł",.)
	replace admin_name = subinstr(admin_name, "Ãƒâ€¦Ã¢â‚¬Å¾", "ń",.)
	replace admin_name = subinstr(admin_name, "Ãƒâ€¦Ã‚Â ", "ł",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ'Ã‚Â³", "ó",.)
	replace admin_name = subinstr(admin_name, "Ãƒâ€¦Ã‚Â",	"Ł",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ'Ã‚Â³", "ó",.)
	replace admin_name = subinstr(admin_name, "Ãƒâ€¦Ã…Â¡", "Ś",.)
	replace admin_name = subinstr(admin_name, "Ãƒâ€žÃ¢â€žÂ¢", "ę",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ³", "ó",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ¡", "á",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ©", "é",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂº", "ú",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ±", "ñ",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃÂ¢Ã¢âÂ¬ÃÅ", "Ñ",.)	
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ¡", "á",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ­", "í",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ©","é",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂº","ú",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ£","ã",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ³", "ó",.)
	replace admin_name = subinstr(admin_name, "AÃÆÃâÃâÃÂ§", "ç",.)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂµ", "õ",.)
	replace admin_name = subinstr(admin_name, "ĂĆĂâĂâĂÂ˘", "â",.)
	replace admin_name = "Łódzkie" if strpos(admin_name, "Ł") & strpos(admin_name, "dzkie")
	replace admin_name = "Baden-Württemberg" if strpos(admin_name, "Baden-") & strpos(admin_name, "ttemberg")
	replace admin_name = "Außerfern, Tiroler Oberland" if strpos(admin_name, "Tiroler Oberland")
	replace admin_name = "Mittelburgenland, Südburgenland" if strpos(admin_name, "urgenland") & strpos(admin_name, "Mittelb")
	replace admin_name = "Mühlviertel" if strpos(admin_name, "hlviertel")
	replace admin_name = "Niederösterreich-Süd" if strpos(admin_name, "Niede")
	replace admin_name = "Oberkärnten" if strpos(admin_name, "rnten") & strpos(admin_name, "Ober")
	replace admin_name = "Sankt Pölten" if strpos(admin_name, "Sankt P")
	replace admin_name = "Unterkärnten" if strpos(admin_name, "Unterk")
	replace admin_name = "West-und Sädsteiermark" if strpos(admin_name, "West- und S")	
	replace admin_name = "Wiener Umland-Südteil" if strpos(admin_name, "Wiener Umland-S")
	replace admin_name = "Östliche Obersteiermark" if strpos(admin_name, "tliche Obersteiermark")			
	replace admin_name = subinstr(admin_name, "`=char(173)'","@@",.)
	replace admin_name = ustrfix(admin_name)
	replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ�@@", "í",.)
	replace admin_name = subinstr(admin_name, "`=char(226)'","@@",.)	
	replace admin_name = ustrfix(admin_name)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â©","é",.)	
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â¢", "â",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â§", "ç",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â", "Á",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â£", "ã",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â¡", "á",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â³", "ó",.)	
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â´", "ó",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Âº", "ú",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Âª", "ê", .)	
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â�@@½", "ý", .)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â�@@", "í", .)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Âµ", "õ",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã¢â@@��¬Å@@��", "Ó",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â±", "ñ",.)
	replace admin_name = subinstr(admin_name, "ÁÃƒâ@@��šÃ@@��Â", "Á",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã¢â@@��¬Ëœ", "Ñ",.)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â", "í", .)	
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��", "ã", .)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã¢â@@��¬Å¡", "Â", .)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã¢â@@��¬Â°", "É", .)
	replace admin_name = subinstr(admin_name, "ÃƒÆ@@��", "â", .)
	replace admin_name = subinstr(admin_name, "Ãƒâ@@��žÃ@@��Â ", "č", .)
	replace admin_name = subinstr(admin_name, "Ãƒâ@@��¦Ã@@��Â¡", "š", .)
	replace admin_name = subinstr(admin_name, "Ãƒâ@@��¦Ã@@��Â½", "Ž", .)
	replace admin_name = subinstr(admin_name, "í½", "ý", .)
	replace admin_name = "Trenčiansky" if strpos(admin_name, "Tren") & strpos(admin_name, "iansky")

	rename cntry_name adm0_lb
	rename admin_name adm1_lb 
	rename cntry_code adm0 
	destring adm0, replace
	rename geolevel1 adm1 

	keep adm0_lb adm0 adm1 adm1_lb id gid g_wgt p_wgt
	rename adm1 adm_lst
	tostring adm_lst, gen(adm1)
	destring adm1, replace
	*gen adm_lst = adm1
	gen adm_lst_lb = adm1_lb
	drop if adm0==. | adm1==. | adm0==888
	gen adm2 = .
	gen adm2_lb = ""
	order adm0_lb adm0 adm1 adm1_lb adm2 adm2_lb adm_lst adm_lst_lb id gid g_wgt p_wgt	
	qui sum adm0, d 
	save "$data\0. Key\IPUMS\inter_`r(max)'", replace 
	}		
	

*------------------------------------------------------------------------------*	
*                                   World Bank                                 *
*------------------------------------------------------------------------------*
	
	*--------------------------------------------------------------------------*	
	*                            Create unified base                           *
	*--------------------------------------------------------------------------*	
	* No population data: 129 164 265 38 109 228 88	
	* Fail: 162	46 259
	
foreach cntry in 110 129 95 164 265 166 56 149 173 75004 75005 75007 184 38 154 197 244 30 9 39 168 104 54 213 128 14 5 48 209 208 266 99 146 252 211 220 156 258 11 185 183 207 24 210 222 251 75002 101 151 120 7 71 109 21 189 214 157 60 74578 33364 245 160 58 47 246 148 40 212 163 82 200 91 135 242 90 123 75 141 228 235 64 201 43 262 224 3 2647 241 142 205 75008 108 83 31 70 105 72 13 87 88 28 165 69 61 137 76 78 223 121 243 199 144 191 34 27 231 92 63 178 177 237 41 103 20 65 111 18 67 147 62 29 221 180 2648 44 140 23 77 119 147296 126 264 139 253 94 225 97 113 152 248 73 130 240 202 26 217 198 175 19 196 239 89 42 233 255 106 260 153 138 238 122 59 203 114 66 107 249 271 192 269 182 186 256 1 150 194 45 226 170 169 187 85 179 229 49 118 74 270 257 57 171 133 93 236 188 261 172 263 8 116 33 79 254 167 51 117 195 115 35 250 12 84 227 40765 159 234 50 6 155 4 181 132 68 37 145 215 17 147295 204 98{			
	qui import delimited using "$csv/Double intersection/World/WB_`cntry'.csv", clear
   		
	if _N==0{
		disp `cntry'
	}
	else{
		qui{
		forvalues h = 0(1)2{
		replace adm`h'_code = . if adm`h'_name=="Administrative unit not available"
		replace adm`h'_name = "" if adm`h'_name=="Administrative unit not available"
		}
		egen adm_main = mode(adm0_code)
		drop if adm_main!=adm0_code
		drop adm_main
		gen miss = (d_wgt==.)
		egen am = max(miss)
		if am==1{
			replace d_wgt = 10*d2_wgt if miss==1
			drop am miss d2_wgt
		}
		else{
			drop miss
		}

		gen pop = (d_wgt*dn)/1000000		
		collapse (sum) p_wgt=pop, by(adm0_code adm0_name adm1_code adm1_name adm2_code adm2_name id latitude longitude gid g_wgt)
		gen admin_name = ""
		replace admin_name = adm2_name if admin_name=="" & !missing(adm2_code)
		replace admin_name = adm1_name if admin_name=="" & !missing(adm1_code)
		replace admin_name = adm0_name if admin_name=="" & !missing(adm0_code)
		gen admin_code = .
		replace admin_code = adm2_code if admin_code==. & !missing(adm2_code)
		replace admin_code = adm1_code if admin_code==. & !missing(adm1_code)
		replace admin_code = adm0_code if admin_code==. & !missing(adm0_code)

		replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ³", "ó",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ¡", "á",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ©", "é",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂº", "ú",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ±", "ñ",.)
		replace admin_name = subinstr(admin_name, "ÃƒÂ§", "ç",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃâÃÂ¢Ã¢âÂ¬ÃÅ", "Ñ",.)				
		replace admin_name = "Außerfern, Tiroler Oberland" if strpos(admin_name, "Tiroler Oberland")
		replace admin_name = "Mittelburgenland, Südburgenland" if strpos(admin_name, "urgenland") & strpos(admin_name, "Mittelb")
		replace admin_name = "Mühlviertel" if strpos(admin_name, "hlviertel")
		replace admin_name = "Niederösterreich-Süd" if strpos(admin_name, "Niede")
		replace admin_name = "Oberkärnten" if strpos(admin_name, "rnten") & strpos(admin_name, "Ober")
		replace admin_name = "Sankt Pölten" if strpos(admin_name, "Sankt P")
		replace admin_name = "Unterkärnten" if strpos(admin_name, "Unterk")
		replace admin_name = "West-und Sädsteiermark" if strpos(admin_name, "West- und S")	
		replace admin_name = "Wiener Umland-Südteil" if strpos(admin_name, "Wiener Umland-S")
		replace admin_name = "Östliche Obersteiermark" if strpos(admin_name, "tliche Obersteiermark")			
		replace admin_name = subinstr(admin_name, "`=char(173)'","@@",.)
		replace admin_name = ustrfix(admin_name)
		replace admin_name = subinstr(admin_name, "ÃÆÃâÃâÃÂ�@@", "í",.)
		replace admin_name = subinstr(admin_name, "`=char(226)'","@@",.)	
		replace admin_name = ustrfix(admin_name)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â©","é",.)	
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â¢", "â",.)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â§", "ç",.)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â", "Á",.)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â£", "ã",.)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â¡", "á",.)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â³", "ó",.)	
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â´", "ó",.)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Âº", "ú",.)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Âª", "ê", .)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â�@@", "í", .)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Âµ", "õ",.)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã¢â@@��¬Å@@��", "Ó",.)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â±", "ñ",.)
		replace admin_name = subinstr(admin_name, "ÁÃƒâ@@��šÃ@@��Â", "Á",.)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã¢â@@��¬Ëœ", "Ñ",.)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��Â", "í", .)	
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã@@��", "ã", .)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã¢â@@��¬Å¡", "Â", .)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��Ã¢â@@��¬Â°", "É", .)
		replace admin_name = subinstr(admin_name, "ÃƒÆ@@��", "â", .)
		replace admin_name = subinstr(admin_name, "ÃƒÂ³", "ó",.)
		replace admin_name = subinstr(admin_name, "ÃƒÂ¡", "á",.)
		replace admin_name = subinstr(admin_name, "ÃƒÂ©", "é",.)
		replace admin_name = subinstr(admin_name, "ÃƒÂº", "ú",.)
		replace admin_name = subinstr(admin_name, "ÃƒÂ±", "ñ",.)
		replace admin_name = subinstr(admin_name, "ÃƒÂ�@@", "í",.)
		replace admin_name = subinstr(admin_name, "ÃƒÂ©", "é",.)
		replace admin_name = subinstr(admin_name, "ÃƒÂ¨", "é",.)
		replace admin_name = subinstr(admin_name, "ÃƒÂ¢", "â",.) 
		replace admin_name = subinstr(admin_name, "-AÃƒÂ¯", "ï",.)
		replace admin_name = subinstr(admin_name, "ÃƒÂ¯", "ï",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃÂ©", "é",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃÂ¯", "ï",.)
		replace adm0_name = "São Tomé and Príncipe" if adm0_name=="SÃƒÂ£o TomÃƒÂ© and PrÃƒÂ­ncipe"	
		replace adm0_name = "Côte d'Ivoire" if adm0_name=="CÃƒÂ´te d'Ivoire"
		replace admin_name = subinstr(admin_name, "ÃÂ¢Ã¢â¬Å¡ÃÂ¬", "ç",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃÂ¡", "á",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃÂ±", "ñ",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃ¢â¬Ë", "Ñ",.)
		replace admin_name = subinstr(admin_name, "Ãƒâ@@��˜", "Ñ",.)
		replace admin_name = subinstr(admin_name, "ÃâÃÂ¥", "ñ",.)
		replace admin_name = subinstr(admin_name, "ÃâÃÂ¡", "í", .)
		replace admin_name = subinstr(admin_name, "ÃâÃÂ¢", "ó",.)
		replace admin_name = subinstr(admin_name, "ÃÂ¢Ã¢âÂ¬ÃÂ¡", "é",.)
		replace admin_name = subinstr(admin_name, "ÃâÃÂ¤", "ñ",.)
		replace admin_name = subinstr(admin_name, "ÃâÃÂ£", "ú",.)
		replace admin_name = subinstr(admin_name, "ÃâÃÂ ", "á",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃÂ¤", "ä",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃÂµ", "õ",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃÂ¼", "ü",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃ¢â¬Â¢", "E",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃâ", "Ü",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃÂ¶", "a",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃÂ¹", "ú",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃÂ�@@", "í", .)
		replace admin_name = subinstr(admin_name, "ÃÆÃÂ³", "ó",.)
		replace admin_name = subinstr(admin_name, "ÃÆÃÂº", "ú",.)
		replace admin_name = subinstr(admin_name, "ÃÂ¢Ã¢âÂ¬ÃÂ", "ö",.)
		replace admin_name = subinstr(admin_name, "ÃÂ¢Ã¢âÂ¬ÃÂ¾", "ä",.)
		replace admin_name = subinstr(admin_name, "ÃƒÂ", "Á",.)
		replace admin_name = "Dêqên Tibetan" if strpos(admin_name, "D") & strpos(admin_name, "q") & strpos(admin_name, "n Tibetan")
		replace admin_name = "Garzê Tibetan" if strpos(admin_name, "Garz") & strpos(admin_name, "Tibetan")

		replace admin_name = "Wiener Umland-Südteil" if strpos(admin_name, "Wiener Umland-S")		
		rename(adm0_code adm0_name adm1_code adm1_name adm2_code adm2_name admin_code admin_name)(adm0 adm0_lb adm1 adm1_lb adm2 adm2_lb adm_lst adm_lst_lb)
		replace adm2_lb = adm_lst_lb if adm2==adm_lst
		replace adm1_lb = adm_lst_lb if adm1==adm_lst
		replace adm0_lb = adm_lst_lb if adm0==adm_lst
		drop if adm0==. | adm0==888
		order adm0 adm0_lb adm1 adm1_lb adm2_lb adm2 adm_lst adm_lst_lb id gid g_wgt p_wgt	
		save "$data\0. Key\World Bank\inter_`cntry'", replace
		}
	}
	}
	
	
*------------------------------------------------------------------------------*
** COUNTRY			IPUMS geo2
** YEAR				2000-2020
** DATA NAME		IPUMS international Countries witho two census rounds
** SECTION 			Regresions
** PREPARED BY		Melanie Gross / Marcos Puig Insua
**                  mgross@worldbank.org / mpuiginsua@worldbank.org
**                 	April 2023
*------------------------------------------------------------------------------*

*------------------------------------------------------------------------------*
*                               	Directories                                *
*------------------------------------------------------------------------------*
/*	
	gl source "E:\CC_Project\Data"
	gl data "$source\DTA"
	gl regs "$source\Empirical analysis"
	gl csv "$source\CSV"
*/		
*------------------------------------------------------------------------------*
*                      Means by lowest administrative unit                     *
*------------------------------------------------------------------------------*
/*	
	foreach cntry in 710 {	
	*foreach cntry in 32 40 50 51 68 72 76 112 116 120 152 156 170 188 192 204 214 218 222 242 250 275 288 300 320 324 332 340 360 364 372 388 404 417 454 458 466 480 484 504 508 524 558 591 598 600 604 608 616 620 630 642 643 646 686 694 703 710 724 740 756 764 780 792 800 818 826 834 854 858 862 894{	
	use "$data\3. Final\ipums_`cntry'", clear
	collapse (sum) adwgt=perwt, by(adm_last new)
	save "$data\3. Final\adwgt_`cntry'", replace
	
	use "$data\3. Final\ipums_`cntry'", clear
	collapse (mean) own_1 elec_1 water_1 mar_1 mar_1b mar_2 mar_2b hea_1 hea_2 hea_3 hea_3b chi_1 edu_0 edu_0b edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b mig_1 mig_1b mig_2 mig_2b [aw=perwt], by(adm_last new)
	rename * v*
	rename (vadm_last vnew)(adm_last new)
	reshape long v, i(adm_last new) string
	recode v (0=.)	     
	replace _j = "Dwelling tenure: owned" if _j=="own_1"                
	replace _j = "Dwelling with electricity" if _j=="elec_1"             
	replace _j = "Water inside dwelling" if _j=="water_1"             
	replace _j = "Married (Ever)(ages 25+)" if _j=="mar_1"              
	replace _j = "Married (Ever)(ages 15-24)" if _j=="mar_1b"                
	replace _j = "Married (Current)(ages 25+)" if _j=="mar_2"            
	replace _j = "Married (Current)(ages 15-24)" if _j=="mar_2b"             
	replace _j = "Dead HH member" if _j=="hea_1"              
	replace _j = "Dead child" if _j=="hea_2"               
	replace _j = "Disabled (ages 25+)" if _j=="hea_3"              
	replace _j = "Disabled (ages 15-24)" if _j=="hea_3b"       
	replace _j = "Child count: z-score" if _j=="chi_1"                
	replace _j = "Years of education (ages 25+)" if _j=="edu_0"
	replace _j = "Years of education (ages 15-24)" if _j=="edu_0b"               
	replace _j = "Completed primary education (ages 25+)" if _j=="edu_1"             
	replace _j = "Completed primary education (ages 15-24)" if _j=="edu_1b"               
	replace _j = "Completed secondary education (ages 25+)" if _j=="edu_2"          
	replace _j = "Completed secondary education (ages 15-24)" if _j=="edu_2b"      
	replace _j = "Completed university education (ages 25+)" if _j=="edu_3"        
	replace _j = "School attendance (ages 6-14)" if _j=="edu_4"           
	replace _j = "School attendance (ages 15-24)" if _j=="edu_5"
	replace _j = "In labor force (ages 25+)" if _j=="lab_1"    
	replace _j = "In labor force (ages 15-24)" if _j=="lab_1b"
	replace _j = "Employed (ages 25+)" if _j=="lab_2"
	replace _j = "Employed (ages 15-24)" if _j=="lab_2b"
	replace _j = "Internal migration (Any)(ages 25+)" if _j=="mig_1"    
	replace _j = "Internal migration (Any)(ages 15-24)" if _j=="mig_1b"
	replace _j = "Internal migration (ADM1)(ages 25+)" if _j=="mig_2"
	replace _j = "Internal migration (ADM1)(ages 15-24)" if _j=="mig_2b"
	merge m:1 adm_last new using "$data\3. Final\adwgt_`cntry'", nogen
	erase "$data\3. Final\adwgt_`cntry'.dta"
	rename (adm_last _j) (adm_lst outcome)
	drop if missing(v)
	save "$regs\BA_`cntry'.dta", replace
	merge m:1 adm_lst using "$data\3. Final\IPUMS\Treatment_`cntry'", nogen
	drop adm0
	rename da* shda*
	rename ea* shea*
	rename ia* shia*
	rename cwa* shcwa*
	rename hwa* shhwa*
	reshape long sh, i(adm_lst new outcome v adwgt) string
	*drop sh
	gen s1 = ""
	replace s1 = "Drought" if strpos(_j,"da")
	replace s1 = "Excessive rain" if strpos(_j,"ea")
	replace s1 = "Intense rain" if strpos(_j,"ia")
	replace s1 = "Cold wave" if strpos(_j,"cwa")
	replace s1 = "Heat wave" if strpos(_j,"hwa")
	gen s2 = ""
	replace s2 = "Population" if strpos(_j,"ap")
	replace s2 = "Area" if strpos(_j,"aa")
	gen s3 = ""
	foreach val in min max 35 40{
	replace s3 = "`val'" if strpos(_j,"a`val'") 
	replace s3 = "`val'" if strpos(_j,"p`val'") 
	}
	foreach val in 15 50{
	replace s3 = "`val'" if strpos(_j,"a`val'2") 
	replace s3 = "`val'" if strpos(_j,"p`val'2") 
	}
	replace s3 = "1" if strpos(_j,"1100")
	replace s3 = "1" if strpos(_j,"1200") 
	replace s3 = "1" if strpos(_j,"1300") 
	replace s3 = "5" if strpos(_j,"5200")
	replace s3 = "5" if strpos(_j,"5400") 
	replace s3 = "5" if strpos(_j,"5600")
	gen s4 = ""
	replace s4 = "2" if strpos(_j,"20_") 
	replace s4 = "2.5" if strpos(_j,"25_") 
	foreach val in 100 200 300 400 600{
	replace s4 = "`val'" if strpos(_j,"`val'_") 
	}
	split _j, p("_p")
	rename _j2 s5
	drop _j _j1
	gen adm0ip = `cntry'
	gen status = ""
	replace status = "Not-affected" if sh==0
	replace status = "Affected" if sh==1
	drop sh
	lab def new 1"After" 0"Before", replace
	lab val new new
	order adm0ip adm_lst s1 s2 s3 s4 s5 outcome new status v adwgt  
	export delimited using "$csv\3. IPUMS long\BA_long_`cntry'.csv", replace
}
*/

/*Note following countries were excluded: Israel, Lesotho, Vietnam (Different 
adm unit by census rounds; Italy (Different agregation level census and shp)*/

*------------------------------------------------------------------------------*
*                      Means by lowest administrative unit                     *
*                            v2: differentiated vars
*------------------------------------------------------------------------------*

	foreach cntry in 710 {	
	*foreach cntry in 32 40 50 51 68 72 76 112 116 120 152 156 170 188 192 204 214 218 222 242 250 275 288 300 320 324 332 340 360 364 372 388 404 417 454 458 466 480 484 504 508 524 558 591 598 600 604 608 616 620 630 642 643 646 686 694 703 710 724 740 756 764 780 792 800 818 826 834 854 858 862 894{	
	use "$data\3. Final\ipums_`cntry'", clear
	collapse (sum) adwgt=perwt, by(adm_last new)
	save "$data\3. Final\adwgt_`cntry'", replace
	
	use "$data\3. Final\ipums_`cntry'", clear
	collapse (mean) own_1 elec_1 water_1 mar_1 mar_1b mar_2 mar_2b hea_1 hea_2 hea_3 hea_3b chi_1 edu_0 edu_0b edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b mig_1 mig_1b mig_2 mig_2b [aw=perwt], by(adm_last new)
	rename * v*
	rename (vadm_last vnew)(adm_last new)
	reshape long v, i(adm_last new) string
	recode v (0=.)	     
	replace _j = "Dwelling tenure: owned" if _j=="own_1"                
	replace _j = "Dwelling with electricity" if _j=="elec_1"             
	replace _j = "Water inside dwelling" if _j=="water_1"             
	replace _j = "Married (Ever)(ages 25+)" if _j=="mar_1"              
	replace _j = "Married (Ever)(ages 15-24)" if _j=="mar_1b"                
	replace _j = "Married (Current)(ages 25+)" if _j=="mar_2"            
	replace _j = "Married (Current)(ages 15-24)" if _j=="mar_2b"             
	replace _j = "Dead HH member" if _j=="hea_1"              
	replace _j = "Dead child" if _j=="hea_2"               
	replace _j = "Disabled (ages 25+)" if _j=="hea_3"              
	replace _j = "Disabled (ages 15-24)" if _j=="hea_3b"       
	replace _j = "Child count: z-score" if _j=="chi_1"                
	replace _j = "Years of education (ages 25+)" if _j=="edu_0"
	replace _j = "Years of education (ages 15-24)" if _j=="edu_0b"               
	replace _j = "Completed primary education (ages 25+)" if _j=="edu_1"             
	replace _j = "Completed primary education (ages 15-24)" if _j=="edu_1b"               
	replace _j = "Completed secondary education (ages 25+)" if _j=="edu_2"          
	replace _j = "Completed secondary education (ages 15-24)" if _j=="edu_2b"      
	replace _j = "Completed university education (ages 25+)" if _j=="edu_3"        
	replace _j = "School attendance (ages 6-14)" if _j=="edu_4"           
	replace _j = "School attendance (ages 15-24)" if _j=="edu_5"
	replace _j = "In labor force (ages 25+)" if _j=="lab_1"    
	replace _j = "In labor force (ages 15-24)" if _j=="lab_1b"
	replace _j = "Employed (ages 25+)" if _j=="lab_2"
	replace _j = "Employed (ages 15-24)" if _j=="lab_2b"
	replace _j = "Internal migration (Any)(ages 25+)" if _j=="mig_1"    
	replace _j = "Internal migration (Any)(ages 15-24)" if _j=="mig_1b"
	replace _j = "Internal migration (ADM1)(ages 25+)" if _j=="mig_2"
	replace _j = "Internal migration (ADM1)(ages 15-24)" if _j=="mig_2b"
	merge m:1 adm_last new using "$data\3. Final\adwgt_`cntry'", nogen
	erase "$data\3. Final\adwgt_`cntry'.dta"
	rename (adm_last _j) (adm_lst outcome)
	drop if missing(v)
	save "$regs\BA_`cntry'.dta", replace
	merge m:1 adm_lst using "$data\3. Final\IPUMS\Treatment_`cntry'", nogen
	drop adm0
	rename da* shda*
	rename ea* shea*
	rename ia* shia*
	rename cwa* shcwa*
	rename hwa* shhwa*
	reshape long sh, i(adm_lst new outcome v adwgt) string
	*drop sh
	gen s1 = ""
	replace s1 = "Drought" if strpos(_j,"da")
	replace s1 = "Excessive rain" if strpos(_j,"ea")
	replace s1 = "Intense rain" if strpos(_j,"ia")
	replace s1 = "Cold wave" if strpos(_j,"cwa")
	replace s1 = "Heat wave" if strpos(_j,"hwa")
	gen s2 = ""
	replace s2 = "Population" if strpos(_j,"ap")
	replace s2 = "Area" if strpos(_j,"aa")
	gen s3a = ""
	gen s3b = ""
	gen s3c = ""
	gen s3d = ""
	foreach val in min max{
	replace s3a = "`val'" if strpos(_j,"a`val'") 
	replace s3a = "`val'" if strpos(_j,"p`val'") 
	}
	foreach val in 15 50{
	replace s3b = "`val' years" if strpos(_j,"a`val'2") 
	replace s3b = "`val' years" if strpos(_j,"p`val'2") 
	}
	replace s3c = "1" if strpos(_j,"1100")
	replace s3c = "1" if strpos(_j,"1200") 
	replace s3c = "1" if strpos(_j,"1300") 
	replace s3c = "5" if strpos(_j,"5200")
	replace s3c = "5" if strpos(_j,"5400") 
	replace s3c = "5" if strpos(_j,"5600")
	foreach val in 35 40{
	replace s3d = "`val'" if strpos(_j,"a`val'") 
	replace s3d = "`val'" if strpos(_j,"p`val'") 
	}
	gen s4a = ""
	gen s4b = ""
	replace s4a = "2" if strpos(_j,"20_") 
	replace s4a = "2.5" if strpos(_j,"25_") 
	foreach val in 100 200 300 400 600{
	replace s4b = "`val'" if strpos(_j,"`val'_") 
	}
	split _j, p("_p")
	rename _j2 s5
	drop _j _j1
	gen adm0ip = `cntry'
	gen status = ""
	replace status = "Not-affected" if sh==0
	replace status = "Affected" if sh==1
	drop sh
	lab def new 1"After" 0"Before", replace
	lab val new new
	preserve
	collapse (mean) v, by(s1 s2 s3a s3b s3c s3d s4a s4b s5 outcome status new)
	gen w = v
	replace w = -w if new==0
	collapse (sum) w, by(s1 s2 s3a s3b s3c s3d s4a s4b s5 outcome status)
	gen y = w
	replace y = -y if status=="Not-affected"
	collapse (sum) y, by(s1 s2 s3a s3b s3c s3d s4a s4b s5 outcome)
	rename y difindif
	tempfile difindif
	save `difindif'
	restore
	merge m:1 s1 s2 s3a s3b s3c s3d s4a s4b s5 outcome using `difindif', nogen
	preserve
	replace v = -v if new==0
	collapse (sum) v, by(adm0ip adm_lst s1 s2 s3a s3b s3c s3d s4a s4b s5 outcome status)
	rename v diftime
	tempfile dif
	save `dif'
	restore
	merge m:1 adm0ip adm_lst s1 s2 s3a s3b s3c s3d s4a s4b s5 outcome status using `dif', nogen
	order adm0ip adm_lst s1 s2 s3* s4* s5 outcome new v diftime difindif new adwgt 
	export delimited using "$csv\3. IPUMS long\BA_long_`cntry'.csv", replace
}

*------------------------------------------------------------------------------*
*           Difference in time by lowest administrative unit (for map)         *
*------------------------------------------------------------------------------*	
	/*
	import delimited "$csv\3. IPUMS long\BA_long_710.csv", clear
	replace v = -v if new=="Before"
	collapse (sum) v, by(adm0ip adm_lst s1 s2 s3a s3b s3c s3d s4a s4b s5 outcome status)
	export delimited using "$csv\3. IPUMS long\BA_long_710_dif.csv", replace

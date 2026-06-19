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
*/
*------------------------------------------------------------------------------*
*								   Diff in Diff								   *
*------------------------------------------------------------------------------*

	* Model: All shocks in una reg
	* Treatment variables: At least 50% affected population
	* Parameters:Drought & Erain 50y&2sd;Irain 5d+200ml;CW max0°&2sd;HW 35°&2sd

foreach cntry in 32 40 50 51 68 72 76 112 116 120 152 156 170 188 192 204 214 218 222 242 250 275 288 300 320 324 332 340 360 364 372 388 404 417 454 458 466 480 484 504 508 524 558 591 598 600 604 608 616 620 630 642 643 646 686 694 703 710 724 740 756 764 780 792 800 818 826 834 854 858 862 894{
	
	use "$data\3. Final\ipums_`cntry'", clear
	rename (country adm_last)(adm0 adm_lst)		
	merge m:1 adm_lst using "$data\3. Final\IPUMS\Treatment_`cntry'", nogen keepusing(dap5020_p50 eap5020_p50 iap5200_p50 cwapmax20_p50 hwaa3520_p50)	
	foreach var of varlist *_p50 {
	gen new_`var' = (`var'==1 & new==1)
	}	
	gl tr *_p50 new
	gl fe i.adm_lst
	gl controls i.age i.sex		
	foreach var in own_1 elec_1 water_1 mar_1 mar_1b mar_2 mar_2b hea_1 hea_2 hea_3 hea_3b chi_1 edu_0 edu_0b edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b mig_1 mig_1b mig_2 mig_2b{
	qui egen rmax = max(`var')
	qui egen rmin = min(`var')
	gen nvarianze = (rmin==rmax)
	if nvarianze==1 {
		drop rmax rmin nvarianze
	}
	else{
	drop rmax rmin nvarianze
	qui reg `var' $tr $controls $fe [aw=perwt], cluster(adm_lst)
	outreg2 using "$regs\regs_together_p50_`cntry'.xls", keep(new_*)	
	}
	}	
}

*------------------------------------------------------------------------------*
*								 Compile results							   *
*------------------------------------------------------------------------------*

	clear all
	set obs 1
	gen adm0 = . 
	gen shock = ""
	gen share = ""
	gen outcome = ""
	gen effect = .
	gen sig = .
	gen sd = .
	drop if _n>0
	save "$regs\Regression analysis", replace	
foreach cntry in 32 40 50 51 68 72 76 112 116 120 152 156 170 188 192 204 214 218 222 242 250 275 288 300 320 324 332 340 360 364 372 388 404 417 454 458 466 480 484 504 508 524 558 591 598 600 604 608 616 620 630 642 643 646 686 694 703 710 724 740 756 764 780 792 800 818 826 834 854 858 862 894{	
	import delimited using "$regs\regs_together_p50_`cntry'.txt", clear rowrange(4:) varnames(2)
	gen sd = (variables=="")
	replace variables = variables[_n-1] if variables==""
	drop if variables=="Constant" | variables=="R-squared" | variables=="Observations" | variables=="Robust standard errors in parentheses" | variables=="*** p<0.01, ** p<0.05, * p<0.1"
	if _N==0{
		
	}
	else{	
	rename * vl*
	rename (vlvariables vlsd)(variables sd)
	foreach var in _all{
	    tostring `var', replace
	}
	reshape long vl, i(variables sd) string  
	rename _j outcome
	reshape wide vl, i(variable outcome) j(sd) string
	split variables, p("_")
	rename (variables2 variables3) (shock share)
	drop var*
	split vl1, p("(")
	split vl12, p(")")
	rename vl121 sd
	destring sd, replace
	drop vl1*
	gen sig = 1 if strpos(vl0,"*")
	replace sig = 2 if strpos(vl0,"**")
	replace sig = 3 if strpos(vl0,"***")
	replace sig = 0 if missing(sig)
	destring vl0, replace ignore("*")
	drop if missing(vl0)
	rename vl0 effect
	gen adm0 = `cntry'
	order adm0 shock share outcome effect sig sd
	sort adm0 shock share outcome
	append using "$regs\Regression analysis"
	save "$regs\Regression analysis", replace
	}
}

/*Note following countries were excluded: Israel, Lesotho, vietnam (Different 
adm unit by census rounds; Italy (Different agregation level census and shp)*/
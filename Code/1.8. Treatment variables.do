*------------------------------------------------------------------------------*
** COUNTRY			IPUMS geo2
** YEAR				
** DATA NAME		IPUMS international
** SECTION 			Merge Impus+CRU  
** PREPARED BY		Melanie Gross / Marcos Puig Insua
**                  mgross@worldbank.org / mpuiginsua@worldbank.org
**                 	April 2023
*------------------------------------------------------------------------------*

*------------------------------------------------------------------------------*
*                               	Directories                                *
*------------------------------------------------------------------------------*
/*	
	gl source "E:\CC_Project\Data"
	gl csv "$source\CSV"
	gl data "$source\DTA"
	gl shp "$source\SHP\world"
*/	
*------------------------------------------------------------------------------*
*                           Generate binary variables                          *
*------------------------------------------------------------------------------*
	
	foreach cntry in 32 40 50 51 68 72 76 104 112 116 120 152 156 170 188 192 204 214 218 222 231 242 250 275 288 300 320 324 332 340 356 360 364 368 372 376 380 388 400 404 417 418 426 430 454 458 466 480 484 496 504 508 524 558 566 586 591 598 600 604 608 616 620 630 642 643 646 662 686 694 703 704 705 710 716 724 728 729 740 756 764 768 780 792 800 804 818 826 834 854 858 862 894{
	use "$data\3. Final\IPUMS\drought_`cntry'", clear
	merge 1:1 adm0 adm_lst year using "$data\3. Final\IPUMS\excessiverain_`cntry'",nogen
	merge 1:1 adm0 adm_lst year using "$data\3. Final\IPUMS\intenserain_`cntry'",nogen
	merge 1:1 adm0 adm_lst year using "$data\3. Final\IPUMS\coldwave_`cntry'_v5",nogen
	merge 1:1 adm0 adm_lst year using "$data\3. Final\IPUMS\heatwave_`cntry'_v5",nogen
	foreach var in dap1520 dap1525 dap5020 dap5025 daa1520 daa1525 daa5020 daa5025 eap1520 eap1525 eap5020 eap5025 eaa1520 eaa1525 eaa5020 eaa5025 iap1100 iap1200 iap1300 iap5200 iap5400 iap5600 iaa1100 iaa1200 iaa1300 iaa5200 iaa5400 iaa5600 cwapmin20 cwapmin25 cwapmax20 cwapmax25 cwaamin20 cwaamin25 cwaamax20 cwaamax25 hwap3520 hwap3525 hwap4020 hwap4025 hwaa3520 hwaa3525 hwaa4020 hwaa4025{
	gen `var'_p00 = (`var'>0)
	gen `var'_p10 = (`var'>0.1)
	gen `var'_p25 = (`var'>0.25)
	gen `var'_p50 = (`var'>0.5)
	}
	collapse (max) *_p00 *_p10 *_p25 *_p50, by(adm0 adm_lst)
	
	foreach var of varlist da*{
	lab var `var' "Drought:"
	}
	foreach var of varlist ea*{
	lab var `var' "Excessive rain:"
	}
	foreach var of varlist ia*{
	lab var `var' "Intense rain:"
	}	
	foreach var of varlist cw*{
	lab var `var' "Cold Wave:"
	}		
	foreach var of varlist hw*{
	lab var `var' "Heat Wave:"
	}
	foreach var of varlist *20_*{
	local lbl : var lab `var'
	lab var `var' "`lbl' 2sd"
	}	
	foreach var of varlist *25_*{
	local lbl : var lab `var'
	lab var `var' "`lbl' 2.5sd"
	}		
	foreach var of varlist *15*{
	local lbl : var lab `var'
	lab var `var' "`lbl', 15 years"
	}
	foreach var of varlist *502*{
	local lbl : var lab `var'
	lab var `var' "`lbl', 50 years"
	}
	foreach var of varlist *1100*{
	local lbl : var lab `var'
	lab var `var' "`lbl' 1 day, 100ml"
	}
	foreach var of varlist *1200*{
	local lbl : var lab `var'
	lab var `var' "`lbl' 1 day, 200ml"
	}
	foreach var of varlist *1300*{
	local lbl : var lab `var'
	lab var `var' "`lbl' 1 day, 300ml"
	}
	foreach var of varlist *5200*{
	local lbl : var lab `var'
	lab var `var' "`lbl' 5 days, 200ml"
	}	
	foreach var of varlist *5400*{
	local lbl : var lab `var'
	lab var `var' "`lbl' 5 days, 400ml"
	}
	foreach var of varlist *5600*{
	local lbl : var lab `var'
	lab var `var' "`lbl' 5 days, 600ml"
	}
	foreach var of varlist *402*{
	local lbl : var lab `var'
	lab var `var' "`lbl', max temp>40d"
	}	
	foreach var of varlist *35*{
	local lbl : var lab `var'
	lab var `var' "`lbl', max temp>35d"
	}	
	foreach var of varlist *max*{
	local lbl : var lab `var'
	lab var `var' "`lbl', max temp<0d"
	}
	foreach var of varlist *min*{
	local lbl : var lab `var'
	lab var `var' "`lbl', min temp<0d"
	}
	foreach var of varlist *p00{
	local lbl : var lab `var'
	lab var `var' "`lbl' (over 0% of"
	}
	foreach var of varlist *p10{
	local lbl : var lab `var'
	lab var `var' "`lbl' (over 10% of"
	}	
	foreach var of varlist *p25{
	local lbl : var lab `var'
	lab var `var' "`lbl' (over 25% of"
	}
	foreach var of varlist *p50{
	local lbl : var lab `var'
	lab var `var' "`lbl' (over 40% of"
	}
	foreach var of varlist *aa*{
	local lbl : var lab `var'
	lab var `var' "`lbl' area affected)"
	}	
	foreach var of varlist *ap*{
	local lbl : var lab `var'
	lab var `var' "`lbl' population affected)"
	}
	save "$data\3. Final\IPUMS\Treatment_`cntry'", replace 
	}	

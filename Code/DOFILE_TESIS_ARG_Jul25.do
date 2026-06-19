*------------------------------------------------------------------------------*
** COUNTRY			ARG 
** YEAR				2010 
** SURVEY NAME		IPUMS
** SECTION 			Draft results
**                  July 2024
*------------------------------------------------------------------------------*
	clear all 
	set more off
	
	gl pdir "/Users/florenciaruiz/BID 2/Tesis Ine"
	*gl ipums "$pdir\IPUMS INTERNATIONAL"
	*gl source "E:\CC_Project\CCKP"
	*gl csv "$source\CSV\Intersection"
	gl data "$pdir/DTAS"
	*gl shp "$source\SHP\world"
	gl final "$pdir/DTAS"
	gl outp "$pdir/OUTPUT"
	gl final_ipums "$pdir/DTAS/IPUMS"
	
*------------------------------------------------------------------------------*	

	*-------------------------Variables that make sense------------------------*
	/*
	use "$final\ipums_32", clear
	keep if new==1
	gen pop = 1
	collapse (sum) pop, by(adm_last)
	rename adm_last adm_lst
	save "$final\pop_32", replace
	
	use "$final\IPUMS\heatwave_32", clear
	merge 1:1 adm0 adm_lst year using "$final\IPUMS\coldwave_32", nogen
	merge 1:1 adm0 adm_lst year using "$final\IPUMS\drought_32", nogen
	merge 1:1 adm0 adm_lst year using "$final\IPUMS\excessiverain_32", nogen
	merge 1:1 adm0 adm_lst year using "$final\IPUMS\intenserain_32", nogen
	
	foreach var in hap45 hap60 hap75 cap45 cap60 cap75 dap1520 dap1525 dap5020 dap5025 eap1520 eap1525 eap5020 eap5025 iap1100 iap1200 iap1300 iap5200 iap5400 iap5600 {
		gen `var'_l = (`var'>0.2)
		gen `var'_h = (`var'>0.5)
	}
	collapse (max) hap45_l hap45_h hap60_l hap60_h hap75_l hap75_h cap45_l cap45_h cap60_l cap60_h cap75_l cap75_h dap1520_l dap1520_h dap1525_l dap1525_h dap5020_l dap5020_h dap5025_l dap5025_h eap1520_l eap1520_h eap1525_l eap1525_h eap5020_l eap5020_h eap5025_l eap5025_h iap1100_l iap1100_h iap1200_l iap1200_h iap1300_l iap1300_h iap5200_l iap5200_h iap5400_l iap5400_h iap5600_l iap5600_h, by(adm_lst)
	merge 1:1 adm_lst using "$final\pop_32", nogen 
	collapse (mean) hap45_l hap45_h hap60_l hap60_h hap75_l hap75_h cap45_l cap45_h cap60_l cap60_h cap75_l cap75_h dap1520_l dap1520_h dap1525_l dap1525_h dap5020_l dap5020_h dap5025_l dap5025_h eap1520_l eap1520_h eap1525_l eap1525_h eap5020_l eap5020_h eap5025_l eap5025_h iap1100_l iap1100_h iap1200_l iap1200_h iap1300_l iap1300_h iap5200_l iap5200_h iap5400_l iap5400_h iap5600_l iap5600_h [aw=pop]
	rename *_l l_*
	rename *_h h_*
	gen adm0 = 32
	reshape long l_ h_, i(adm0) string
	export excel using "$final\vars_32.xlsx", replace
	*/
	
	*-----------------------------Select form list-----------------------------*
	
	use "$final_ipums/drought_32", clear
	merge 1:1 adm0 adm_lst year using "$final_ipums/excessiverain_32", nogen
	merge 1:1 adm0 adm_lst year using "$final_ipums/intenserain_32", nogen
	keep adm_lst year dap5020 eap5020 iap5200
	foreach var in dap5020 eap5020 iap5200{
		gen `var'_l = (`var'>0.2)
		gen `var'_h = (`var'>0.5)			
	}
	
	collapse (max) dap5020_l dap5020_h eap5020_l eap5020_h iap5200_l iap5200_h, by(adm_lst)
	rename (dap5020_l dap5020_h eap5020_l eap5020_h iap5200_l iap5200_h)(drought_l drought_h erain_l erain_h irain_l irain_h)
	save "$final_ipums/treatment_32", replace
	
	
	use "$final/ipums_32", clear
	foreach var of varlist _all {
    capture assert mi(`var')
     if !_rc {
        drop `var'
	}
	}
	
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final_ipums/treatment_32", nogen

	*gen probaires = (inrange(adm_lst,32006000a,32006999))

	foreach dis in drought_l erain_l irain_l drought_h erain_h irain_h{	
	preserve
	matrix drop _all
	gen disaster = `dis'
	gen disaster_new = (disaster==1 & new==1) 		
	foreach var in edu_0 edu_0b edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b{
	rename `var' outcome
	gl fe i.adm_lst
	gl controls i.age i.sex
	qui reg outcome disaster_new disaster new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)  /* Moví el if antes de las opciones */
	scalar b_`var' = _b[disaster_new]
	scalar se_`var' = _se[disaster_new]
	scalar p_`var' = (2 * ttail(e(df_r), abs(_b[disaster_new]/_se[disaster_new])))
	scalar n_`var' = e(N)
	mat m = nullmat(m) \ (b_`var' , se_`var' , p_`var', n_`var')
	mat list m
	rename outcome `var'
	}			
	drop _all
	mat colnames m = coefficient se pvalue n
	mat rownames m = edu_0 edu_0b edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b
	svmat2 double m, n(col) rn(outcome) // cambie svmat2 por svmat
	order outcome coef se p n
	export excel using "$final/regs.xls", sheet("`dis'") sheetreplace firstrow(variables)

	restore 
	}
*-----------------------------Labor Female vs Male-----------------------------*
	
	foreach dis in drought_l erain_l irain_l drought_h erain_h irain_h{	
	preserve
	matrix drop _all
	gen disaster = `dis'
	gen disaster_new = (disaster==1 & new==1) 		
	foreach var in lab_1 lab_1b lab_2 lab_2b{
	rename `var' outcome
	gl fe i.adm_lst
	gl controls i.age i.sex
	qui reg outcome disaster_new disaster new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)
	scalar b_`var' = _b[disaster_new]
	scalar se_`var' = _se[disaster_new]
	scalar p_`var' = (2 * ttail(e(df_r), abs(_b[disaster_new]/_se[disaster_new])))
	scalar n_`var' = e(N)
	mat m = nullmat(m) \ (b_`var' , se_`var' , p_`var', n_`var')
	mat list m
	rename outcome `var'
	}			
	drop _all
	mat colnames m = coefficient se pvalue n
	mat rownames m = lab_1 lab_1b lab_2 lab_2b
	svmat2 double m, n(col) rn(outcome)
	order outcome coef se p n
	export excel using "$final/labor.xls", sheet("`dis'") sheetreplace firstrow(variables)

	restore 
	}
	
	
	foreach dis in drought_l erain_l irain_l drought_h erain_h irain_h{	
	preserve
	matrix drop _all
	gen disaster = `dis'
	gen disaster_new = (disaster==1 & new==1) 		
	foreach var in lab_1 lab_1b lab_2 lab_2b{
	rename `var' outcome
	gl fe i.adm_lst
	gl controls i.age i.sex
	qui reg outcome disaster_new disaster new $controls $fe [aw=perwt] if sex==1, cluster(adm_lst)
	scalar b_`var' = _b[disaster_new]
	scalar se_`var' = _se[disaster_new]
	scalar p_`var' = (2 * ttail(e(df_r), abs(_b[disaster_new]/_se[disaster_new])))
	scalar n_`var' = e(N)
	mat m = nullmat(m) \ (b_`var' , se_`var' , p_`var', n_`var')
	mat list m
	rename outcome `var'
	}			
	drop _all
	mat colnames m = coefficient se pvalue n
	mat rownames m = lab_1 lab_1b lab_2 lab_2b
	svmat2 double m, n(col) rn(outcome)
	order outcome coef se p n
	export excel using "$final/labor.xls", sheet("`dis'") sheetreplace firstrow(variables)
	restore 
	}		
	

	*-------------------------Variables that make sense------------------------*
	
	// ver que variables de cold waves y heat waves tienen más variación (mas % de población en municipios afectados)
	
	*use "$final\IPUMS\combinedIII_coldwave_32", clear	
	*merge 1:1 adm0 adm_lst year using "$final\IPUMS\combinedIII_heatwave_32", nogen
	use "$final_ipums/coldwave_32_v5", clear	
	merge 1:1 adm0 adm_lst year using "$final_ipums/heatwave_32_v5", nogen
		
	foreach var in cwapmin20 cwapmin25 cwapmax20 cwapmax25 cwaamin20 cwaamin25 cwaamax20 cwaamax25 hwap3520 hwap3525 hwap4020 hwap4025 hwaa3520 hwaa3525 hwaa4020 hwaa4025 {
		gen `var'_l = (`var'>0.2)
		gen `var'_h = (`var'>0.5)
	}
	collapse (max) cwapmin20_l cwapmin20_h cwapmin25_l cwapmin25_h cwapmax20_l cwapmax20_h cwapmax25_l cwapmax25_h cwaamin20_l cwaamin20_h cwaamin25_l cwaamin25_h cwaamax20_l cwaamax20_h cwaamax25_l cwaamax25_h hwap3520_l hwap3520_h hwap3525_l hwap3525_h hwap4020_l hwap4020_h hwap4025_l hwap4025_h hwaa3520_l hwaa3520_h hwaa3525_l hwaa3525_h hwaa4020_l hwaa4020_h hwaa4025_l hwaa4025_h, by(adm_lst)
	merge 1:1 adm_lst using "$final/pop_32", nogen 
	collapse (mean) cwapmin20_l cwapmin20_h cwapmin25_l cwapmin25_h cwapmax20_l cwapmax20_h cwapmax25_l cwapmax25_h cwaamin20_l cwaamin20_h cwaamin25_l cwaamin25_h cwaamax20_l cwaamax20_h cwaamax25_l cwaamax25_h hwap3520_l hwap3520_h hwap3525_l hwap3525_h hwap4020_l hwap4020_h hwap4025_l hwap4025_h hwaa3520_l hwaa3520_h hwaa3525_l hwaa3525_h hwaa4020_l hwaa4020_h hwaa4025_l hwaa4025_h [aw=pop]
	rename *_l l_*
	rename *_h h_*
	gen adm0 = 32
	reshape long l_ h_, i(adm0) string
	export excel using "$final/vars_32.xlsx", replace	
	
	
	*-----------------------------Select form list-----------------------------*
	
	
	*use "$final\IPUMS\combinedIII_coldwave_32", clear	
	*merge 1:1 adm0 adm_lst year using "$final\IPUMS\combinedIII_heatwave_32", nogen
	use "$final_ipums/coldwave_32_v5", clear	
	merge 1:1 adm0 adm_lst year using "$final_ipums/heatwave_32_v5", nogen
	keep adm_lst year cwapmax20 hwaa3520
	foreach var in cwapmax20 hwaa3520{
		gen `var'_l = (`var'>0.2)
		gen `var'_h = (`var'>0.5)			
	}
	
	collapse (max) cwapmax20_l cwapmax20_h hwaa3520_l hwaa3520_h, by(adm_lst)
	rename (cwapmax20_l cwapmax20_h hwaa3520_l hwaa3520_h)(coldwave_l coldwave_h heatwave_l heatwave_h)
	save "$final_ipums/treatmentII_32", replace
	
	
	use "$final/ipums_32", clear
	foreach var of varlist _all {
    capture assert mi(`var')
     if !_rc {
        drop `var'
	}
	}
	
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final_ipums/treatmentII_32", nogen

	
	foreach dis in coldwave_l coldwave_h heatwave_l heatwave_h{	
	preserve
	matrix drop _all
	gen disaster = `dis'
	gen disaster_new = (disaster==1 & new==1) 		
	foreach var in edu_0 edu_0b edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b{
	rename `var' outcome
	gl fe i.adm_lst
	gl controls i.age i.sex
	qui reg outcome disaster_new disaster new $controls $fe [aw=perwt], cluster(adm_lst)
	scalar b_`var' = _b[disaster_new]
	scalar se_`var' = _se[disaster_new]
	scalar p_`var' = (2 * ttail(e(df_r), abs(_b[disaster_new]/_se[disaster_new])))
	scalar n_`var' = e(N)
	mat m = nullmat(m) \ (b_`var' , se_`var' , p_`var', n_`var')
	mat list m
	rename outcome `var'
	}			
	drop _all
	mat colnames m = coefficient se pvalue n
	mat rownames m = edu_0 edu_0b edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b
	svmat2 double m, n(col) rn(outcome)
	order outcome coef se p n
	export excel using "$final/regs.xls", sheet("`dis'") sheetreplace firstrow(variables)
	restore 
	}	
	
	* Hasta acá corre perfecto
*------------------------------------------------------------------------------*
*------------------------------------------------------------------------------*

	use "$final/ipums_32", clear
	foreach var of varlist _all {
    capture assert mi(`var')
     if !_rc {
        drop `var'
	}
	}
	
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final_ipums/treatment_32", nogen	
	merge m:1 adm_lst using "$final_ipums/treatmentII_32", nogen
	
	gl fe i.adm_lst
	gl controls i.age i.sex	
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_l==1 & new==1) 	
	}
	
	foreach var in edu_0b edu_1b edu_2b edu_5 lab_1b lab_2b{
	qui reg `var' drought_new erain_new irain_new coldwave_new heatwave_new drought_l erain_l irain_l coldwave_l heatwave_l new $controls $fe [aw=perwt], cluster(adm_lst)
	outreg2 using "$pdir/Argentina/regs_l_together.xls"
	}

	drop *_new
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_h==1 & new==1) 	
	}	
			
	foreach var in edu_0b edu_1b edu_2b edu_5 lab_1b lab_2b{
	qui reg `var' drought_new erain_new irain_new coldwave_new heatwave_new drought_h erain_h irain_h coldwave_h heatwave_h new $controls $fe [aw=perwt], cluster(adm_lst)
	outreg2 using "$final/regs_h_together.xls"
	}
	
	drop *_new
	
		
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_l==1 & new==1) 	
	}
	
	foreach var in edu_0b edu_1b edu_2b edu_5 lab_1b lab_2b{
	qui reg `var' drought_new erain_new irain_new coldwave_new heatwave_new drought_l erain_l irain_l coldwave_l heatwave_l new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)
	outreg2 using "$pdir/Argentina/regs_lF_together.xls"	
	qui reg `var' drought_new erain_new irain_new coldwave_new heatwave_new drought_l erain_l irain_l coldwave_l heatwave_l new $controls $fe [aw=perwt] if sex==1, cluster(adm_lst)
	outreg2 using "$pdir/Argentina/regs_lM_together.xls"
	}

	drop *_new	
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_h==1 & new==1) 	
	}	
			
	foreach var in edu_0b edu_1b edu_2b edu_5 lab_1b lab_2b{
	qui reg `var' drought_new erain_new irain_new coldwave_new heatwave_new drought_h erain_h irain_h coldwave_h heatwave_h new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)
	outreg2 using "$final/regs_hF_together.xls"
	qui reg `var' drought_new erain_new irain_new coldwave_new heatwave_new drought_h erain_h irain_h coldwave_h heatwave_h new $controls $fe [aw=perwt] if sex==1, cluster(adm_lst)
	outreg2 using "$final/regs_hM_together.xls"	
	}
	
	drop *_new	
	
	*--------------------------------------------------------------------------*
	
	
	use "$data/IPUMS/inter_32", clear	
	collapse (sum) p_wgt g_wgt, by(adm0_lb adm0 adm1 adm1_lb adm2_lb adm2 adm_lst adm_lst_lb)
	gen density = p_wgt/g_wgt
	qui sum density, d
	gen hdens = (density>`r(p75)')
	merge m:1 adm_lst using "$final_ipums/treatment_32", nogen	
	merge m:1 adm_lst using "$final_ipums/treatmentII_32", nogen	
	keep adm_lst hdens
	save "$pdir/Argentina/hdens", replace
	
	*--------------------------------------------------------------------------*
	
	use "$final/ipums_32", clear
	foreach var of varlist _all {
    capture assert mi(`var')
     if !_rc {
        drop `var'
	}
	}
	
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final_ipums/treatment_32", nogen	
	merge m:1 adm_lst using "$final_ipums/treatmentII_32", nogen
	merge m:1 adm_lst using "$pdir/Argentina/hdens", nogen
	
	gl fe i.adm_lst
	gl controls i.age i.sex	
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_l==1 & new==1) 	
	}
	
	foreach var in edu_0b edu_1b edu_2b lab_1b lab_2b{
	qui reg `var' drought_new erain_new irain_new coldwave_new heatwave_new drought_l erain_l irain_l coldwave_l heatwave_l new $controls $fe [aw=perwt] if hdens==0, cluster(adm_lst)	
	outreg2 using "$pdir/Argentina/regs_l_density.xls"
	qui reg `var' drought_new erain_new irain_new coldwave_new heatwave_new drought_l erain_l irain_l coldwave_l heatwave_l new $controls $fe [aw=perwt] if hdens==1, cluster(adm_lst)	
	outreg2 using "$pdir/Argentina/regs_l_density.xls
	}
	
	drop *_new	
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_h==1 & new==1) 	
	}	
	
	foreach var in edu_0b edu_1b edu_2b lab_1b lab_2b{
	qui reg `var' drought_new erain_new irain_new coldwave_new heatwave_new drought_h erain_h irain_h coldwave_h heatwave_h new $controls $fe [aw=perwt] if hdens==0, cluster(adm_lst)	
	outreg2 using "$pdir/Argentina/regs_l_density.xls"
	qui reg `var' drought_new erain_new irain_new coldwave_new heatwave_new drought_h erain_h irain_h coldwave_h heatwave_h new $controls $fe [aw=perwt] if hdens==1, cluster(adm_lst)	
	outreg2 using "$pdir/Argentina/regs_l_density.xls
	}	
	
	*--------------------------------------------------------------------------*
	
	use "$final\IPUMS\treatment_32", clear	
	merge m:1 adm_lst using "$final\IPUMS\treatmentII_32", nogen
	export delimited using "$pdir\Argentina\formaps.csv", replace
	
	*--------------------------------------------------------------------------*
	
	use "$final\ipums_32", clear
	keep if new==0
	keep if inrange(age,12,24)
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final\IPUMS\treatment_32", nogen	
	merge m:1 adm_lst using "$final\IPUMS\treatmentII_32", nogen

	gen aff_h = (drought_h==1 | erain_h==1 | irain_h==1 | coldwave_h==1 | heatwave_h==1)
	gen aff_l = (drought_l==1 | erain_l==1 | irain_l==1 | coldwave_l==1 | heatwave_l==1)
	
	
	
	*--------------------------------------------------*
	*Means
	*--------------------------------------------------*
	
	preserve
	collapse (mean) age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b  [aw=perwt]
	export excel using "$pdir\Argentina\test.xls", sheet("All mean") sheetreplace firstrow(variables)
	restore
	
	preserve
	collapse (mean) age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b [aw=perwt], by(aff_h)
	export excel using "$pdir\Argentina\test.xls", sheet("Aff_h") sheetreplace firstrow(variables)
	restore

	preserve
	collapse (mean) age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b [aw=perwt], by(aff_l)
	export excel using "$pdir\Argentina\test.xls", sheet("Aff_l") sheetreplace firstrow(variables)
	restore	
	
	*--------------------------------------------------*
	*p-values
	*--------------------------------------------------*
	
	
	foreach src in aff_l aff_h{
	preserve
*	keep if gender==2
	foreach var in age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b {
	reg `var' `src' i.age i.adm_lst, cluster(adm_lst)
	*reg `var' `src', robust
	mat t`var' = (_b[`src']/_se[`src'])
	mat p`var' = (2 * ttail(e(df_r), abs(_b[`src']/_se[`src'])))
	}
	mat ps = (page \ psex \ pown_1 \ pwater_1 \ pmar_1b \ pmar_2b \ phea_2 \ pchi_1 \ pedu_0b \ pedu_1b  \ pedu_2b \ pedu_4 \ pedu_5 \ plab_1b \ plab_2b)	
	drop _all
	mat colnames ps = pvalue
	svmat double ps, n(col)
	export excel using "$pdir\Argentina\test.xls", sheet("pvalue `src'") sheetreplace firstrow(variables)
	restore		
	}	

	
	*--------------------------------------------------------------------------*
	
	use "$final\ipums_32", clear
	foreach var of varlist _all {
    capture assert mi(`var')
     if !_rc {
        drop `var'
	}
	}
	
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final\IPUMS\treatment_32", nogen	
	merge m:1 adm_lst using "$final\IPUMS\treatmentII_32", nogen
	merge m:1 adm_lst using "$pdir\Argentina\hdens", nogen
	
	gl fe i.adm_lst
	gl controls i.age i.sex	
		
	gen aff_h = (drought_h==1 | erain_h==1 | irain_h==1 | coldwave_h==1 | heatwave_h==1)
	gen aff_l = (drought_l==1 | erain_l==1 | irain_l==1 | coldwave_l==1 | heatwave_l==1)	
	
	rename aff_l affected
	gen affected_new = (affected==1 & new==1) 	
	
	foreach var in edu_0b edu_1b edu_2b lab_1b lab_2b{
	qui reg `var' affected_new affected new $controls $fe [aw=perwt], cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_fm.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if sex==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_fm.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if hdens==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_de.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if hdens==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_de.xls"
	}
	
	drop *_new		
	rename affected aff_l
	
	rename aff_h affected
	gen affected_new = (affected==1 & new==1) 	
	
	foreach var in edu_0b edu_1b edu_2b lab_1b lab_2b{
	qui reg `var' affected_new affected new $controls $fe [aw=perwt], cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_fm.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if sex==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_fm.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if hdens==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_de.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if hdens==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_de.xls"
	}
	
	drop *_new		
	rename affected aff_h
		
	*--------------------------------------------------------------------------*
	*Any shock, exclude erain May 12
	
	use "$final\ipums_32", clear
	foreach var of varlist _all {
    capture assert mi(`var')
     if !_rc {
        drop `var'
	}
	}
	
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final\IPUMS\treatment_32", nogen	
	merge m:1 adm_lst using "$final\IPUMS\treatmentII_32", nogen
	merge m:1 adm_lst using "$pdir\Argentina\hdens", nogen
	
	gl fe i.adm_lst
	gl controls i.age i.sex	
		
	gen aff_h = (drought_h==1 | irain_h==1 | coldwave_h==1 | heatwave_h==1)
	gen aff_l = (drought_l==1 | irain_l==1 | coldwave_l==1 | heatwave_l==1)	
	
	rename aff_l affected
	gen affected_new = (affected==1 & new==1) 	
	
	foreach var in edu_0b edu_1b edu_2b lab_1b lab_2b{
	qui reg `var' affected_new affected new $controls $fe [aw=perwt], cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_noerain.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_noerain_fm.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if sex==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_noerain_fm.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if hdens==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_noerain_de.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if hdens==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_noerain_de.xls"
	}
	
	drop *_new		
	rename affected aff_l
	
	rename aff_h affected
	gen affected_new = (affected==1 & new==1) 	
	
	foreach var in edu_0b edu_1b edu_2b lab_1b lab_2b{
	qui reg `var' affected_new affected new $controls $fe [aw=perwt], cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_noerain.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_noerain_fm.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if sex==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_noerain_fm.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if hdens==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_noerain_de.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if hdens==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_noerain_de.xls"
	}
	
	drop *_new		
	rename affected aff_h
	
	*--------------------------------------------------------------------------*
	*Any shock, exclude irain  May 12
	
	use "$final\ipums_32", clear
	foreach var of varlist _all {
    capture assert mi(`var')
     if !_rc {
        drop `var'
	}
	}
	
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final\IPUMS\treatment_32", nogen	
	merge m:1 adm_lst using "$final\IPUMS\treatmentII_32", nogen
	merge m:1 adm_lst using "$pdir\Argentina\hdens", nogen
	
	gl fe i.adm_lst
	gl controls i.age i.sex	
		
	gen aff_h = (drought_h==1 | erain_h==1 | coldwave_h==1 | heatwave_h==1)
	gen aff_l = (drought_l==1 | erain_l==1 | coldwave_l==1 | heatwave_l==1)	
	
	rename aff_l affected
	gen affected_new = (affected==1 & new==1) 	
	
	foreach var in edu_0b edu_1b edu_2b lab_1b lab_2b{
	qui reg `var' affected_new affected new $controls $fe [aw=perwt], cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_noirain.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_noirain_fm.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if sex==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_noirain_fm.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if hdens==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_noirain_de.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if hdens==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_l_noirain_de.xls"
	}
	
	drop *_new		
	rename affected aff_l
	
	rename aff_h affected
	gen affected_new = (affected==1 & new==1) 	
	
	foreach var in edu_0b edu_1b edu_2b lab_1b lab_2b{
	qui reg `var' affected_new affected new $controls $fe [aw=perwt], cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_noirain.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_noirain_fm.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if sex==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_noirain_fm.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if hdens==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_noirain_de.xls"
	qui reg `var' affected_new affected new $controls $fe [aw=perwt] if hdens==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\alldis_h_noirain_de.xls"
	}
	
	drop *_new		
	rename affected aff_h
	
	*------------------------------------------------------------------------------*
	*Independent shock, no erain 
	
	use "$final\ipums_32", clear
	foreach var of varlist _all {
    capture assert mi(`var')
     if !_rc {
        drop `var'
	}
	}
	
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final\IPUMS\treatment_32", nogen	
	merge m:1 adm_lst using "$final\IPUMS\treatmentII_32", nogen
	
	gl fe i.adm_lst
	gl controls i.age i.sex	
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_l==1 & new==1) 	
	}
	
	foreach var in edu_0b edu_1b edu_2b edu_5 lab_1b lab_2b{
	qui reg `var' drought_new irain_new coldwave_new heatwave_new drought_l irain_l coldwave_l heatwave_l new $controls $fe [aw=perwt], cluster(adm_lst)
	outreg2 using "$pdir\Argentina\regs_l_together_noerain.xls"
	}

	drop *_new
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_h==1 & new==1) 	
	}	
			
	foreach var in edu_0b edu_1b edu_2b edu_5 lab_1b lab_2b{
	qui reg `var' drought_new irain_new coldwave_new heatwave_new drought_h irain_h coldwave_h heatwave_h new $controls $fe [aw=perwt], cluster(adm_lst)
	outreg2 using "$final\regs_h_together_noerain.xls"
	}
	
	drop *_new
	
		
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_l==1 & new==1) 	
	}
	
	foreach var in edu_0b edu_1b edu_2b edu_5 lab_1b lab_2b{
	qui reg `var' drought_new irain_new coldwave_new heatwave_new drought_l irain_l coldwave_l heatwave_l new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)
	outreg2 using "$pdir\Argentina\regs_lF_together_noerain.xls"	
	qui reg `var' drought_new irain_new coldwave_new heatwave_new drought_l irain_l coldwave_l heatwave_l new $controls $fe [aw=perwt] if sex==1, cluster(adm_lst)
	outreg2 using "$pdir\Argentina\regs_lM_together_noerain.xls"
	}

	drop *_new	
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_h==1 & new==1) 	
	}	
			
	foreach var in edu_0b edu_1b edu_2b edu_5 lab_1b lab_2b{
	qui reg `var' drought_new irain_new coldwave_new heatwave_new drought_h irain_h coldwave_h heatwave_h new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)
	outreg2 using "$final\regs_hF_together_noerain.xls"
	qui reg `var' drought_new irain_new coldwave_new heatwave_new drought_h irain_h coldwave_h heatwave_h new $controls $fe [aw=perwt] if sex==1, cluster(adm_lst)
	outreg2 using "$final\regs_hM_together_noerain.xls"	
	}
	
	drop *_new	
	
	use "$final\ipums_32", clear
	foreach var of varlist _all {
    capture assert mi(`var')
     if !_rc {
        drop `var'
	}
	}
	
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final\IPUMS\treatment_32", nogen	
	merge m:1 adm_lst using "$final\IPUMS\treatmentII_32", nogen
	merge m:1 adm_lst using "$pdir\Argentina\hdens", nogen
	
	gl fe i.adm_lst
	gl controls i.age i.sex	
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_l==1 & new==1) 	
	}
	
	foreach var in edu_0b edu_1b edu_2b lab_1b lab_2b{
	qui reg `var' drought_new irain_new coldwave_new heatwave_new drought_l irain_l coldwave_l heatwave_l new $controls $fe [aw=perwt] if hdens==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\regs_l_density_noerain.xls"
	qui reg `var' drought_new irain_new coldwave_new heatwave_new drought_l irain_l coldwave_l heatwave_l new $controls $fe [aw=perwt] if hdens==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\regs_l_density_noerain.xls" 
	}
	
	drop *_new	
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_h==1 & new==1) 	
	}	
	
	foreach var in edu_0b edu_1b edu_2b lab_1b lab_2b{
	qui reg `var' drought_new irain_new coldwave_new heatwave_new drought_h irain_h coldwave_h heatwave_h new $controls $fe [aw=perwt] if hdens==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\regs_l_density_noerain.xls"
	qui reg `var' drought_new irain_new coldwave_new heatwave_new drought_h irain_h coldwave_h heatwave_h new $controls $fe [aw=perwt] if hdens==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\regs_l_density_noerain.xls"
	}	
	
	*------------------------------------------------------------------------------*
	*Independent shock, no irain 
	
	use "$final\ipums_32", clear
	foreach var of varlist _all {
    capture assert mi(`var')
     if !_rc {
        drop `var'
	}
	}
	
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final\IPUMS\treatment_32", nogen	
	merge m:1 adm_lst using "$final\IPUMS\treatmentII_32", nogen
	
	gl fe i.adm_lst
	gl controls i.age i.sex	
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_l==1 & new==1) 	
	}
	
	foreach var in edu_0b edu_1b edu_2b edu_5 lab_1b lab_2b{
	qui reg `var' drought_new erain_new coldwave_new heatwave_new drought_l erain_l coldwave_l heatwave_l new $controls $fe [aw=perwt], cluster(adm_lst)
	outreg2 using "$pdir\Argentina\regs_l_together_noirain.xls"
	}

	drop *_new
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_h==1 & new==1) 	
	}	
			
	foreach var in edu_0b edu_1b edu_2b edu_5 lab_1b lab_2b{
	qui reg `var' drought_new erain_new coldwave_new heatwave_new drought_h erain_h coldwave_h heatwave_h new $controls $fe [aw=perwt], cluster(adm_lst)
	outreg2 using "$final\regs_h_together_noirain.xls"
	}
	
	drop *_new
	
		
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_l==1 & new==1) 	
	}
	
	foreach var in edu_0b edu_1b edu_2b edu_5 lab_1b lab_2b{
	qui reg `var' drought_new erain_new coldwave_new heatwave_new drought_l erain_l coldwave_l heatwave_l new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)
	outreg2 using "$pdir\Argentina\regs_lF_together_noirain.xls"	
	qui reg `var' drought_new erain_new coldwave_new heatwave_new drought_l erain_l coldwave_l heatwave_l new $controls $fe [aw=perwt] if sex==1, cluster(adm_lst)
	outreg2 using "$pdir\Argentina\regs_lM_together_noirain.xls"
	}

	drop *_new	
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_h==1 & new==1) 	
	}	
			
	foreach var in edu_0b edu_1b edu_2b edu_5 lab_1b lab_2b{
	qui reg `var' drought_new erain_new coldwave_new heatwave_new drought_h erain_h coldwave_h heatwave_h new $controls $fe [aw=perwt] if sex==0, cluster(adm_lst)
	outreg2 using "$final\regs_hF_together_noirain.xls"
	qui reg `var' drought_new erain_new coldwave_new heatwave_new drought_h erain_h coldwave_h heatwave_h new $controls $fe [aw=perwt] if sex==1, cluster(adm_lst)
	outreg2 using "$final\regs_hM_together_noirain.xls"	
	}
	
	drop *_new	
	
	use "$final\ipums_32", clear
	foreach var of varlist _all {
    capture assert mi(`var')
     if !_rc {
        drop `var'
	}
	}
	
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final\IPUMS\treatment_32", nogen	
	merge m:1 adm_lst using "$final\IPUMS\treatmentII_32", nogen
	merge m:1 adm_lst using "$pdir\Argentina\hdens", nogen
	
	gl fe i.adm_lst
	gl controls i.age i.sex	
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_l==1 & new==1) 	
	}
	
	foreach var in edu_0b edu_1b edu_2b lab_1b lab_2b{
	qui reg `var' drought_new erain_new coldwave_new heatwave_new drought_l erain_l coldwave_l heatwave_l new $controls $fe [aw=perwt] if hdens==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\regs_l_density_noirain.xls"
	qui reg `var' drought_new erain_new coldwave_new heatwave_new drought_l erain_l coldwave_l heatwave_l new $controls $fe [aw=perwt] if hdens==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\regs_l_density_noirain.xls" 
	}
	
	drop *_new	
	
	foreach dis in drought erain irain coldwave heatwave{
	gen `dis'_new = (`dis'_h==1 & new==1) 	
	}	
	
	foreach var in edu_0b edu_1b edu_2b lab_1b lab_2b{
	qui reg `var' drought_new erain_new coldwave_new heatwave_new drought_h erain_h coldwave_h heatwave_h new $controls $fe [aw=perwt] if hdens==0, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\regs_l_density_noirain.xls"
	qui reg `var' drought_new erain_new coldwave_new heatwave_new drought_h erain_h coldwave_h heatwave_h new $controls $fe [aw=perwt] if hdens==1, cluster(adm_lst)	
	outreg2 using "$pdir\Argentina\regs_l_density_noirain.xls"
	}	
	
*------------------------------------------------------------------------------*
	*t-test
	
	use "$final\ipums_32", clear
	keep if new==0
	keep if inrange(age,12,24)
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final\IPUMS\treatment_32", nogen	
	merge m:1 adm_lst using "$final\IPUMS\treatmentII_32", nogen

	gen aff_h = (drought_h==1 | erain_h==1 | irain_h==1 | coldwave_h==1 | heatwave_h==1)
	gen aff_l = (drought_l==1 | erain_l==1 | irain_l==1 | coldwave_l==1 | heatwave_l==1)
	
	preserve
	collapse (mean) age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b  [aw=perwt]
	export excel using "$pdir\Argentina\test.xls", sheet("All mean") sheetreplace firstrow(variables)
	restore
	
	preserve
	collapse (mean) age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b [aw=perwt], by(aff_h)
	export excel using "$pdir\Argentina\test.xls", sheet("Aff_h") sheetreplace firstrow(variables)
	restore

	preserve
	collapse (mean) age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b [aw=perwt], by(aff_l)
	export excel using "$pdir\Argentina\test.xls", sheet("Aff_l") sheetreplace firstrow(variables)
	restore	
	
	foreach src in aff_l aff_h{
	preserve
*	keep if gender==2
	foreach var in age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b {
	*reg `var' `src' i.age i.adm_lst, cluster(adm_lst)
	reg `var' `src'
	mat t`var' = (_b[`src']/_se[`src'])
	mat p`var' = (2 * ttail(e(df_r), abs(_b[`src']/_se[`src'])))
	}
	mat ps = (page \ psex \ pown_1 \ pwater_1 \ pmar_1b \ pmar_2b \ phea_2 \ pchi_1 \ pedu_0b \ pedu_1b  \ pedu_2b \ pedu_4 \ pedu_5 \ plab_1b \ plab_2b)	
	drop _all
	mat colnames ps = pvalue
	svmat double ps, n(col)
	export excel using "$pdir\Argentina\test.xls", sheet("pvalue `src'") sheetreplace firstrow(variables)
	restore		
	}	
	
*------------------------------------------------------------------------------*
	*t-test, no erain
	
	use "$final\ipums_32", clear
	keep if new==0
	keep if inrange(age,12,24)
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final\IPUMS\treatment_32", nogen	
	merge m:1 adm_lst using "$final\IPUMS\treatmentII_32", nogen

	gen aff_h = (drought_h==1 | irain_h==1 | coldwave_h==1 | heatwave_h==1)
	gen aff_l = (drought_l==1 | irain_l==1 | coldwave_l==1 | heatwave_l==1)
	
	preserve
	collapse (mean) age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b  [aw=perwt]
	export excel using "$pdir\Argentina\test_noerain.xls", sheet("All mean") sheetreplace firstrow(variables)
	restore
	
	preserve
	collapse (mean) age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b [aw=perwt], by(aff_h)
	export excel using "$pdir\Argentina\test_noerain.xls", sheet("Aff_h") sheetreplace firstrow(variables)
	restore

	preserve
	collapse (mean) age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b [aw=perwt], by(aff_l)
	export excel using "$pdir\Argentina\test_noerain.xls", sheet("Aff_l") sheetreplace firstrow(variables)
	restore	
	
	foreach src in aff_l aff_h{
	preserve
*	keep if gender==2
	foreach var in age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b {
	*reg `var' `src' i.age i.adm_lst, cluster(adm_lst)
	reg `var' `src'
	mat t`var' = (_b[`src']/_se[`src'])
	mat p`var' = (2 * ttail(e(df_r), abs(_b[`src']/_se[`src'])))
	}
	mat ps = (page \ psex \ pown_1 \ pwater_1 \ pmar_1b \ pmar_2b \ phea_2 \ pchi_1 \ pedu_0b \ pedu_1b  \ pedu_2b \ pedu_4 \ pedu_5 \ plab_1b \ plab_2b)	
	drop _all
	mat colnames ps = pvalue
	svmat double ps, n(col)
	export excel using "$pdir\Argentina\test_noerain.xls", sheet("pvalue `src'") sheetreplace firstrow(variables)
	restore		
	}
	
*------------------------------------------------------------------------------*
	*t-test, no irain
	
	use "$final\ipums_32", clear
	keep if new==0
	keep if inrange(age,12,24)
	rename adm2 adm_lst
	merge m:1 adm_lst using "$final\IPUMS\treatment_32", nogen	
	merge m:1 adm_lst using "$final\IPUMS\treatmentII_32", nogen

	gen aff_h = (drought_h==1 | erain_h==1 | coldwave_h==1 | heatwave_h==1)
	gen aff_l = (drought_l==1 | erain_l==1 | coldwave_l==1 | heatwave_l==1)
	
	preserve
	collapse (mean) age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b  [aw=perwt]
	export excel using "$pdir\Argentina\test_noirain.xls", sheet("All mean") sheetreplace firstrow(variables)
	restore
	
	preserve
	collapse (mean) age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b [aw=perwt], by(aff_h)
	export excel using "$pdir\Argentina\test_noirain.xls", sheet("Aff_h") sheetreplace firstrow(variables)
	restore

	preserve
	collapse (mean) age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b [aw=perwt], by(aff_l)
	export excel using "$pdir\Argentina\test_noirain.xls", sheet("Aff_l") sheetreplace firstrow(variables)
	restore	
	
	foreach src in aff_l aff_h{
	preserve
*	keep if gender==2
	foreach var in age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b {
	*reg `var' `src' i.age i.adm_lst, cluster(adm_lst)
	reg `var' `src'
	mat t`var' = (_b[`src']/_se[`src'])
	mat p`var' = (2 * ttail(e(df_r), abs(_b[`src']/_se[`src'])))
	}
	mat ps = (page \ psex \ pown_1 \ pwater_1 \ pmar_1b \ pmar_2b \ phea_2 \ pchi_1 \ pedu_0b \ pedu_1b  \ pedu_2b \ pedu_4 \ pedu_5 \ plab_1b \ plab_2b)	
	drop _all
	mat colnames ps = pvalue
	svmat double ps, n(col)
	export excel using "$pdir\Argentina\test_noirain.xls", sheet("pvalue `src'") sheetreplace firstrow(variables)
	restore		
	}
	
*------------------------------------------------------------------------------*
	*descriptive statistis
	
	use "$final\ipums_32", clear
	keep if inrange(age,12,24)
	rename adm2 adm_lst
	collapse (mean) age sex own_1 water_1 mar_1b mar_2b hea_2 chi_1 edu_0b edu_1b edu_2b edu_4 edu_5 lab_1b lab_2b [aw=perwt], by(new)
	export excel using "$pdir\Argentina\descriptive.xls", sheet("By_year") sheetreplace firstrow(variables)

*------------------------------------------------------------------------------*
** COUNTRY			All Countries with two rounds
** YEAR				2000 + (latest round)
** SURVEY NAME		IPUMS
** SECTION 			Cleaning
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
	gl shp "$source\SHP\world"
	gl ipums "$data\IPUMS"
*/	
*------------------------------------------------------------------------------*
*									   Asia									   *
*------------------------------------------------------------------------------*
	
	use "$ipums\IPUMS_asia_5", clear	
	gen new = 1
	tempfile new
	save `new'	
	use "$ipums\IPUMS_prev_asia_5", clear
	gen new = 0
	compress
	append using `new', force
	lab def new 0"before" 1"after", replace
	lab val new new

	*----------------------------Construct adm_last----------------------------*
	
	drop if inlist(geolev2,116001099,116002099,116003099,116010099,116012099,116013099,116014099,116018099,116020099,496020099)
	replace geolev1 = 376000 if country==376
	tostring geolev1 geolev2, replace
	gen adm_last = "."
	replace adm_last = geolev2 if adm_last=="."
	replace adm_last = geolev1 if adm_last=="."
	destring adm_last, replace 	
	drop if adm_last==.	
	
	*------------------------------Select outcomes-----------------------------*
	
		*--------------------------------Basic---------------------------------*
		
		recode age (999=.)
		recode sex (2=0)
		lab def sex 1"Male" 0"Female", replace
		lab val sex sex 
		
		*-------------------------------Dwelling-------------------------------*
		
		gl dw ownership electric watsup
		gen own_1 = 1 if ownership==1
		replace own_1 = 0 if ownership==2
		gen elec_1 = 1 if electric==1
		replace elec_1 = 0 if electric==2
		gen water_1 = 1 if inlist(watsup,10,11)
		replace water_1 = 0 if inlist(watsup,15,18,20)
		lab var own_1 "Dwelling tenure: owned"
		lab var elec_1 "Dwelling with electricity"
		lab var water_1 "Water inside dwelling"
		
		*-------------------------------Marriage-------------------------------*
				
		gl marriage marst marstd
		gen mar_1 = inlist(marst,2,3,4) if age>24
		recode mar_1 0=. if inlist(marst,.,0,9) & age>24 
		gen mar_1b = inlist(marst,2,3,4) if inrange(age,15,24)
		recode mar_1b 0=. if inlist(marst,.,0,9) & inrange(age,15,24)
		gen mar_2 = inlist(marst,2) if age>24
		recode mar_2 0=. if inlist(marst,.,0,9) & age>24
		gen mar_2b = inlist(marst,2) if inrange(age,15,24)
		recode mar_2b 0=. if inlist(marst,.,0,9) & inrange(age,15,24)
		lab var mar_1 "Married (Ever)(ages 25+)"
		lab var mar_1b "Married (Ever)(ages 15-24)"
		lab var mar_2 "Married (Current)(ages 25+)"	
		lab var mar_2b "Married (Current)(ages 15-24)"
		
		*--------------------------------Health--------------------------------*
				
		gl health disabled disblnd disdeaf chsurv chborn mortnum anymort		
		
		gen hea_1 = (inrange(mortnum,1,7) | inlist(anymort,1))
		recode hea_1 0=. if inlist(mortnum,.,8,9) & inlist(anymort,.,8,9)
		gen hea_2 = (inrange(chsurv,0,50) & inrange(chborn,0,50) & chborn>chsurv)
		recode hea_2 0=. if inlist(chborn,.,0,98,99) & inlist(chsurv,.,98,99)
		gen hea_3 = inlist(disabled,1) if age>24
		recode hea_3 0 = . if inlist(disabled,.,0,9) & age>24
		gen hea_3b = inlist(disabled,1) if inrange(age,15,24)
		recode hea_3b 0 = . if inlist(disabled,.,0,9) & inrange(age,15,24)		
		lab var hea_1 "Dead HH member"
		lab var hea_2 "Dead child"
		lab var hea_3 "Disabled (ages 25+)"
		lab var hea_3b "Disabled (ages 15-24)"
		
		*------------------------------Child count-----------------------------*
		
		gl child chborn
		recode chborn (98 99 = .)	
		preserve
		drop if missing(chborn)
		collapse (mean) childt_m=chborn (sd) childt_sd=chborn, by(age sex)
		save "$ipums\zscore", replace
		restore
		merge m:1 age sex using "$ipums\zscore", nogen
		erase "$ipums\zscore.dta"
		gen chi_1 = (chborn-childt_m)/childt_sd
		lab var chi_1 "Child count: z-score"
		
		*------------------------------Education-------------------------------*
		
		gl education school lit edattain edattaind yrschool
		gen edu_0 = yrschool if age>24
		replace edu_0 = . if inrange(yrschool,90,99)
		gen edu_0b = yrschool if inrange(age,15,24)
		replace edu_0b = . if inrange(yrschool,90,99)
		gen edu_1 = inlist(edattain,2,3,4) if age>24
		recode edu_1 0=. if inlist(edattain,.,0,9) & age>24
		gen edu_1b = inlist(edattain,2,3,4) if inrange(age,15,24)
		recode edu_1b 0=. if inlist(edattain,.,0,9) & inrange(age,15,24)
		gen edu_2 = inlist(edattain,3,4) if age>24
		recode edu_2 0=. if inlist(edattain,.,0,1,9) & age>24
		gen edu_2b = inlist(edattain,3,4) if inrange(age,15,24)
		recode edu_2b 0=. if inlist(edattain,.,0,1,9) & inrange(age,15,24)
		gen edu_3 = inlist(edattain,4) if age>24
		recode edu_3 0=. if inlist(edattain,.,0,1,2,9) & age>24
		gen edu_4 = 1 if school==1 & inrange(age,6,14)
		replace edu_4 = 0 if school==2 & inrange(age,6,14)
		gen edu_5 = 1 if school==1 & inrange(age,15,24)
		replace edu_5 = 0 if school==2 & inrange(age,15,24)		
		lab var edu_0 "Years of education (ages 25+)"
		lab var edu_0b "Years of education (ages 15-24)"
		lab var edu_1 "Completed primary education (ages 25+)"
		lab var edu_1b "Completed primary education (ages 15-24)"
		lab var edu_2 "Completed secondary education (ages 25+)"
		lab var edu_2b "Completed secondary education (ages 15-24)"
		lab var edu_3 "Completed university education (ages 25+)"
		lab var edu_4 "School attendance (ages 6-14)"
		lab var edu_5 "School attendance (ages 15-24)"
		
		*--------------------------------Labor---------------------------------*
		
		gl labor empstat empstatd labforce occisco occ indgen classwk classwkd
		gen lab_1 = inlist(labforce,2) if age>24
		recode lab_1 0=. if inlist(labforce,.,8,9) & age>24
		gen lab_1b = inlist(labforce,2) if inrange(age,15,24)
		recode lab_1b 0=. if inlist(labforce,.,8,9) & inrange(age,15,24)
		gen lab_2 = inlist(empstat,1) if age>24
		recode lab_2 0=. if inlist(empstat,.,0,9) & age>24	
		gen lab_2b = inlist(empstat,1) if inrange(age,15,24)
		recode lab_2b 0=. if inlist(empstat,.,0,9) & inrange(age,15,24)
		lab var lab_1 "In labor force (ages 25+)"
		lab var lab_1b "In labor force (ages 15-24)"
		lab var lab_2 "Employed (ages 25+)"
		lab var lab_2b "Employed (ages 15-24)"
		
		*-------------------------------Migration------------------------------*
		
			*--------------------------Previous reside-------------------------*
			
				*----------------------------Identifible-----------------------*
				
				recode mig2_5_np (524097097 524098098 524099099 = .)
				recode mig1_p_am (51997 51998 51999 = .) 
				recode mig2_p_kh (116997997 116998998 = .)
				
				*----------------------------Missing---------------------------*
				
				*Bangladesh China Fiji Palestine Indonesia Iran Israel Jordan 
				*Kyrgyz Republic Malaysia Mongolia Papua New Guinea Philippines 
				*Thailand Turkey 		
					
				gen prr = "."
				foreach var in mig2_5_np mig1_p_am mig2_p_kh{
				lab val `var'
				tostring `var', replace
				replace prr = `var' if prr=="."
				}			
				gen mcty = inlist(country,51,116,524)
			
			*-------------------------Migration status-------------------------*
			
			gen mig_1 = (inlist(migrate5,12,20))
			recode mig_1 0=. if inlist(migrate5,.,0,30,99)
			replace mig_1 = . if mcty==0			
			gen mig_1p = (inlist(migratep,12,20))
			recode mig_1p 0=. if inlist(migratep,.,0,30,99)
			replace mig_1p = . if mcty==0			
			gen mig_110 = (inlist(migrate0,12,20))
			recode mig_110 0=. if inlist(migrate0,.,0,30,99)
			replace mig_110 = . if mcty==0			
			replace mig_1 = mig_1p if missing(mig_1)
			replace mig_1 = mig_110 if missing(mig_1)			
			gen mig_1b = mig_1 if inrange(age,15,24)
			replace mig_1 = . if age<25			
			drop mig_1p mig_110			
			gen mig_2 = (inlist(migrate5,20))
			recode mig_2 0=. if inlist(migrate5,.,0,30,99)
			replace mig_2 = . if mcty==0			
			gen mig_2p = (inlist(migratep,20))
			recode mig_2p 0=. if inlist(migratep,.,0,30,99)
			replace mig_2p = . if mcty==0			
			gen mig_210 = (inlist(migrate0,20))
			recode mig_210 0=. if inlist(migrate0,.,0,30,99)
			replace mig_210 = . if mcty==0			
			replace mig_2 = mig_2p if missing(mig_2)
			replace mig_2 = mig_210 if missing(mig_2)			
			gen mig_2b = mig_2 if inrange(age,15,24)
			replace mig_2 = . if age<25			
			tostring adm_last, gen(adm_prev)
			replace adm_prev = "." if missing(mig_1)
			replace adm_prev = prr if mig_1==1 & prr!="."
			replace adm_prev = prr if mig_1==1 & prr=="."
			recode mig_1 mig_2 (1=.) if adm_prev=="."
			destring adm_prev, replace			
			drop mig_2p mig_210 prr
			lab var mig_1 "Internal migration (Any)(ages 25+)"
			lab var mig_1b "Internal migration (Any)(ages 15-24)"
			lab var mig_2 "Internal migration (ADM1)(ages 25+)"
			lab var mig_2b "Internal migration (ADM1)(ages 15-24)"
			
	*------------------------------Rename and save----------------------------*	
		
		drop childt_m childt_sd
		rename * zz_*		 
		foreach var in age sex new perwt hhwt country adm_last adm_prev own_1 elec_1 water_1 mar_1 mar_1b mar_2 mar_2b hea_1 hea_2 hea_3 hea_3b childt_m childt_sd chi_1 edu_0 edu_0b edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b mig_1 mig_1b mig_2 mig_2b {
		rename zz_`var' `var'
		}
		lab var adm_last "Current lowest administrative division"
		lab var adm_prev "Previous lowest administrative division"	
		order country adm_last adm_prev new age sex perwt hhwt own_1 elec_1 water_1 mar_1 mar_1b mar_2 mar_2b hea_1 hea_2 hea_3 hea_3b childt_m childt_sd chi_1 edu_0 edu_0b edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b mig_1 mig_1b mig_2 mig_2b zz_*
		drop zz*
		compress
		save "$ipums\all_asia", replace
		
*------------------------------------------------------------------------------*
*									 Africa									   *
*------------------------------------------------------------------------------*
	
	use "$ipums\IPUMS_africa_5", clear
	gen new = 1
	tempfile new
	save `new'	
	use "$ipums\IPUMS_prev_africa_5", clear
	gen new = 0
	append using `new', force
	lab def new 0"before" 1"after", replace
	lab val new new

	*----------------------------Construct adm_last----------------------------*
	
	tostring geolev1 geolev2, replace
	gen adm_last = "."
	replace adm_last = geolev2 if adm_last=="."
	replace adm_last = geolev1 if adm_last=="."
	destring adm_last, replace 
	drop if inlist(adm_last,480011099,480012099,480013099,480014099,480015099,480016099,480017099,480018099,480019099,504001999,504002999,504003999,504004999,504005999,504006999,504007999,504008999,504009999,504010999,504011999,504099099,729061014)
	
	*------------------------------Select outcomes-----------------------------*
	
		*--------------------------------Basic---------------------------------*
		
		recode age (999=.)
		recode sex (2=0)
		lab def sex 1"Male" 0"Female", replace
		lab val sex sex 
		
		*-------------------------------Dwelling-------------------------------*
		
		gl dw ownership electric watsup
		gen own_1 = 1 if ownership==1
		replace own_1 = 0 if ownership==2
		gen elec_1 = 1 if electric==1
		replace elec_1 = 0 if electric==2
		gen water_1 = 1 if inlist(watsup,10,11)
		replace water_1 = 0 if inlist(watsup,15,18,20)
		lab var own_1 "Dwelling tenure: owned"
		lab var elec_1 "Dwelling with electricity"
		lab var water_1 "Water inside dwelling"
		
		*-------------------------------Marriage-------------------------------*
				
		gl marriage marst marstd
		gen mar_1 = inlist(marst,2,3,4) if age>24
		recode mar_1 0=. if inlist(marst,.,0,9) & age>24 
		gen mar_1b = inlist(marst,2,3,4) if inrange(age,15,24)
		recode mar_1b 0=. if inlist(marst,.,0,9) & inrange(age,15,24)
		gen mar_2 = inlist(marst,2) if age>24
		recode mar_2 0=. if inlist(marst,.,0,9) & age>24
		gen mar_2b = inlist(marst,2) if inrange(age,15,24)
		recode mar_2b 0=. if inlist(marst,.,0,9) & inrange(age,15,24)
		lab var mar_1 "Married (Ever)(ages 25+)"
		lab var mar_1b "Married (Ever)(ages 15-24)"
		lab var mar_2 "Married (Current)(ages 25+)"	
		lab var mar_2b "Married (Current)(ages 15-24)"
		
		*--------------------------------Health--------------------------------*
				
		gl health disabled disblnd disdeaf chsurv chborn mortnum anymort				
		gen hea_1 = (inrange(mortnum,1,7) | inlist(anymort,1))
		recode hea_1 0=. if inlist(mortnum,.,8,9) & inlist(anymort,.,8,9)
		gen hea_2 = (inrange(chsurv,0,50) & inrange(chborn,0,50) & chborn>chsurv)
		recode hea_2 0=. if inlist(chborn,.,0,98,99) & inlist(chsurv,.,98,99)
		gen hea_3 = inlist(disabled,1) if age>24
		recode hea_3 0 = . if inlist(disabled,.,0,9) & age>24
		gen hea_3b = inlist(disabled,1) if inrange(age,15,24)
		recode hea_3b 0 = . if inlist(disabled,.,0,9) & inrange(age,15,24)		
		lab var hea_1 "Dead HH member"
		lab var hea_2 "Dead child"
		lab var hea_3 "Disabled (ages 25+)"
		lab var hea_3b "Disabled (ages 15-24)"
		
		*------------------------------Child count-----------------------------*
		
		gl child chborn
		recode chborn (98 99 = .)	
		preserve
		drop if missing(chborn)
		collapse (mean) childt_m=chborn (sd) childt_sd=chborn, by(age sex)
		save "$ipums\zscore", replace
		restore
		merge m:1 age sex using "$ipums\zscore", nogen
		erase "$ipums\zscore.dta"
		gen chi_1 = (chborn-childt_m)/childt_sd
		lab var chi_1 "Child count: z-score"
		
		*------------------------------Education-------------------------------*
		
		gl education school lit edattain edattaind yrschool
		gen edu_0 = yrschool if age>24
		replace edu_0 = . if inrange(yrschool,90,99)
		gen edu_0b = yrschool if inrange(age,15,24)
		replace edu_0b = . if inrange(yrschool,90,99)
		gen edu_1 = inlist(edattain,2,3,4) if age>24
		recode edu_1 0=. if inlist(edattain,.,0,9) & age>24
		gen edu_1b = inlist(edattain,2,3,4) if inrange(age,15,24)
		recode edu_1b 0=. if inlist(edattain,.,0,9) & inrange(age,15,24)
		gen edu_2 = inlist(edattain,3,4) if age>24
		recode edu_2 0=. if inlist(edattain,.,0,1,9) & age>24
		gen edu_2b = inlist(edattain,3,4) if inrange(age,15,24)
		recode edu_2b 0=. if inlist(edattain,.,0,1,9) & inrange(age,15,24)
		gen edu_3 = inlist(edattain,4) if age>24
		recode edu_3 0=. if inlist(edattain,.,0,1,2,9) & age>24
		gen edu_4 = 1 if school==1 & inrange(age,6,14)
		replace edu_4 = 0 if school==2 & inrange(age,6,14)
		gen edu_5 = 1 if school==1 & inrange(age,15,24)
		replace edu_5 = 0 if school==2 & inrange(age,15,24)		
		lab var edu_0 "Years of education (ages 25+)"
		lab var edu_0b "Years of education (ages 15-24)"
		lab var edu_1 "Completed primary education (ages 25+)"
		lab var edu_1b "Completed primary education (ages 15-24)"
		lab var edu_2 "Completed secondary education (ages 25+)"
		lab var edu_2b "Completed secondary education (ages 15-24)"
		lab var edu_3 "Completed university education (ages 25+)"
		lab var edu_4 "School attendance (ages 6-14)"
		lab var edu_5 "School attendance (ages 15-24)"
		
		*--------------------------------Labor---------------------------------*
		
		gl labor empstat empstatd labforce occisco occ indgen classwk classwkd
		gen lab_1 = inlist(labforce,2) if age>24
		recode lab_1 0=. if inlist(labforce,.,8,9) & age>24
		gen lab_1b = inlist(labforce,2) if inrange(age,15,24)
		recode lab_1b 0=. if inlist(labforce,.,8,9) & inrange(age,15,24)
		gen lab_2 = inlist(empstat,1) if age>24
		recode lab_2 0=. if inlist(empstat,.,0,9) & age>24	
		gen lab_2b = inlist(empstat,1) if inrange(age,15,24)
		recode lab_2b 0=. if inlist(empstat,.,0,9) & inrange(age,15,24)
		lab var lab_1 "In labor force (ages 25+)"
		lab var lab_1b "In labor force (ages 15-24)"
		lab var lab_2 "Employed (ages 25+)"
		lab var lab_2b "Employed (ages 15-24)"
		
		*-------------------------------Migration------------------------------*
		
			*--------------------------Previous reside-------------------------*
			
				*Botswana Cameroon Benin Kenya Mali Mozambique Senegal Sierra 
				*Leone South Africa Zimbabwe Togo Tanzania Zambia				
				recode mig1_5_bw (72097 72098 72099 = .)
				recode mig2_5_cm (120097097 120098098 120099099 = .)
				recode mig2_5_mz (508001099 508002099 508003099 508004099 508005099 508006099 508007099 508008099 508009099 508010099 508097097 508098098 508099099 = .)
				recode mig2_5_sn (686001999 686002999 686003999 686004999 686005999 686006999 686007999 686010999 686097997 686099999 = .)
				recode mig2_5_sl (694097097 694098098 694098098 = .) 				
				recode mig2_p_bj (204001099 204002099 204003099 204004099 204005099 204006099 204007099 204009099 204010099 204011099 204012099 204097097 204099099 = .)
				recode mig2_p_ml (466001099 466002099 466003099 466004099 466005099 466006099 466007099 466098098 466099099 = .)
				recode mig2_p_za (710097097 710098098 710099099 = .)
				recode mig2_p_tg (768001099 768002099 768005099 768097097 = .)
				recode mig2_10_zw (716097097 716098098 716099099 = .)	
				recode mig2_1_ke (404097097 404099099 = .)
				recode mig2_1_tz (834097097 834098098 834099099 = .)
				recode mig2_1_zm (894097097 894098098 894099099 = .)
				
				*----------------------------Missing---------------------------*
					
				*Ghana Guinea Lesotho Liberia Malawi Morocco South Sudan Sudan 
				*Uganda Egypt

				*---------------------------Find key---------------------------*

				*Mauritius Rwanda Burkina Faso	
				recode migmu (9997 9998 9999 = .)
				recode migrw2 (97 98 = .)
				recode migbf (97 98 99 = .)
			
			gen prr = "."
			foreach var in mig1_5_bw mig2_5_cm mig2_5_mz mig2_5_sn mig2_5_sl mig2_p_bj mig2_p_ml mig2_p_za mig2_p_tg mig2_10_zw mig2_1_ke mig2_1_tz mig2_1_zm{
			lab val `var'
			tostring `var', replace
			replace prr = `var' if prr=="."
			} 

			gen mcty = inlist(country,72,120,508,686,694,204,466,710,768,716,404,834,894)
			
			*-------------------------Migration status-------------------------*
			
			gen mig_1 = (inlist(migrate5,12,20))
			recode mig_1 0=. if inlist(migrate5,.,0,30,99)
			replace mig_1 = . if mcty==0			
			gen mig_1p = (inlist(migratep,12,20))
			recode mig_1p 0=. if inlist(migratep,.,0,30,99)
			replace mig_1p = . if mcty==0			
			gen mig_110 = (inlist(migrate0,12,20))
			recode mig_110 0=. if inlist(migrate0,.,0,30,99)
			replace mig_110 = . if mcty==0			
			replace mig_1 = mig_1p if missing(mig_1)
			replace mig_1 = mig_110 if missing(mig_1)			
			gen mig_1b = mig_1 if inrange(age,15,24)
			replace mig_1 = . if age<25			
			drop mig_1p mig_110			
			gen mig_2 = (inlist(migrate5,20))
			recode mig_2 0=. if inlist(migrate5,.,0,30,99)
			replace mig_2 = . if mcty==0			
			gen mig_2p = (inlist(migratep,20))
			recode mig_2p 0=. if inlist(migratep,.,0,30,99)
			replace mig_2p = . if mcty==0			
			gen mig_210 = (inlist(migrate0,20))
			recode mig_210 0=. if inlist(migrate0,.,0,30,99)
			replace mig_210 = . if mcty==0			
			replace mig_2 = mig_2p if missing(mig_2)
			replace mig_2 = mig_210 if missing(mig_2)			
			gen mig_2b = mig_2 if inrange(age,15,24)
			replace mig_2 = . if age<25			
			tostring adm_last, gen(adm_prev)
			replace adm_prev = "." if missing(mig_1)
			replace adm_prev = prr if mig_1==1 & prr!="."
			replace adm_prev = prr if mig_1==1 & prr=="."
			recode mig_1 mig_2 (1=.) if adm_prev=="."
			destring adm_prev, replace			
			drop mig_2p mig_210 prr
			lab var mig_1 "Internal migration (Any)(ages 25+)"
			lab var mig_1b "Internal migration (Any)(ages 15-24)"
			lab var mig_2 "Internal migration (ADM1)(ages 25+)"
			lab var mig_2b "Internal migration (ADM1)(ages 15-24)"
			
	*------------------------------Rename and save----------------------------*	
		
		drop childt_m childt_sd
		rename * zz_*		 
		foreach var in age sex new perwt hhwt country adm_last adm_prev own_1 elec_1 water_1 mar_1 mar_1b mar_2 mar_2b hea_1 hea_2 hea_3 hea_3b chi_1 edu_0 edu_0b edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b mig_1 mig_1b mig_2 mig_2b {
		rename zz_`var' `var'
		}		
		lab var adm_last "Current lowest administrative division"
		lab var adm_prev "Previous lowest administrative division"	
		order country adm_last adm_prev new age sex perwt hhwt own_1 elec_1 water_1 mar_1 mar_1b mar_2 mar_2b hea_1 hea_2 hea_3 hea_3b chi_1 edu_0 edu_0b edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b mig_1 mig_1b mig_2 mig_2b zz_*
		drop zz*
		save "$ipums\all_africa", replace	
		
*------------------------------------------------------------------------------*
*									 America								   *
*------------------------------------------------------------------------------*
	
	use "$ipums\IPUMS_america_5", clear
	gen new = 1
	tempfile new
	save `new'	
	use "$ipums\IPUMS_prev_america_5", clear
	gen new = 0
	append using `new', force
	lab def new 0"before" 1"after", replace
	lab val new new

	*----------------------------Construct adm_last----------------------------*
	
	tostring geolev1 geolev2, replace
	gen adm_last = "."
	replace adm_last = geolev2 if adm_last=="."
	replace adm_last = geolev1 if adm_last=="."
	destring adm_last, replace 
	recode adm_last (600001999 = 600001001) (600015999 = 600015001)
	
	*------------------------------Select outcomes-----------------------------*
	
		*--------------------------------Basic---------------------------------*
		
		recode age (999=.)
		recode sex (2=0)
		lab def sex 1"Male" 0"Female", replace
		lab val sex sex 
		
		*-------------------------------Dwelling-------------------------------*
		
		gl dw ownership electric watsup
		gen own_1 = 1 if ownership==1
		replace own_1 = 0 if ownership==2
		gen elec_1 = 1 if electric==1
		replace elec_1 = 0 if electric==2
		gen water_1 = 1 if inlist(watsup,10,11)
		replace water_1 = 0 if inlist(watsup,15,18,20)
		lab var own_1 "Dwelling tenure: owned"
		lab var elec_1 "Dwelling with electricity"
		lab var water_1 "Water inside dwelling"
		
		*-------------------------------Marriage-------------------------------*
				
		gl marriage marst marstd
		gen mar_1 = inlist(marst,2,3,4) if age>24
		recode mar_1 0=. if inlist(marst,.,0,9) & age>24 
		gen mar_1b = inlist(marst,2,3,4) if inrange(age,15,24)
		recode mar_1b 0=. if inlist(marst,.,0,9) & inrange(age,15,24)
		gen mar_2 = inlist(marst,2) if age>24
		recode mar_2 0=. if inlist(marst,.,0,9) & age>24
		gen mar_2b = inlist(marst,2) if inrange(age,15,24)
		recode mar_2b 0=. if inlist(marst,.,0,9) & inrange(age,15,24)
		lab var mar_1 "Married (Ever)(ages 25+)"
		lab var mar_1b "Married (Ever)(ages 15-24)"
		lab var mar_2 "Married (Current)(ages 25+)"	
		lab var mar_2b "Married (Current)(ages 15-24)"
		
		*--------------------------------Health--------------------------------*
				
		gl health disabled disblnd disdeaf chsurv chborn mortnum anymort				
		gen hea_1 = (inrange(mortnum,1,7) | inlist(anymort,1))
		recode hea_1 0=. if inlist(mortnum,.,8,9) & inlist(anymort,.,8,9)
		gen hea_2 = (inrange(chsurv,0,50) & inrange(chborn,0,50) & chborn>chsurv)
		recode hea_2 0=. if inlist(chborn,.,0,98,99) & inlist(chsurv,.,98,99)
		gen hea_3 = inlist(disabled,1) if age>24
		recode hea_3 0 = . if inlist(disabled,.,0,9) & age>24
		gen hea_3b = inlist(disabled,1) if inrange(age,15,24)
		recode hea_3b 0 = . if inlist(disabled,.,0,9) & inrange(age,15,24)		
		lab var hea_1 "Dead HH member"
		lab var hea_2 "Dead child"
		lab var hea_3 "Disabled (ages 25+)"
		lab var hea_3b "Disabled (ages 15-24)"
		
		*------------------------------Child count-----------------------------*
		
		gl child chborn
		recode chborn (98 99 = .)	
		preserve
		drop if missing(chborn)
		collapse (mean) childt_m=chborn (sd) childt_sd=chborn, by(age sex)
		save "$ipums\zscore", replace
		restore
		merge m:1 age sex using "$ipums\zscore", nogen
		erase "$ipums\zscore.dta"
		gen chi_1 = (chborn-childt_m)/childt_sd
		lab var chi_1 "Child count: z-score"
		
		*------------------------------Education-------------------------------*
		
		gl education school lit edattain edattaind yrschool
		gen edu_0 = yrschool if age>24
		replace edu_0 = . if inrange(yrschool,90,99)
		gen edu_0b = yrschool if inrange(age,15,24)
		replace edu_0b = . if inrange(yrschool,90,99)
		gen edu_1 = inlist(edattain,2,3,4) if age>24
		recode edu_1 0=. if inlist(edattain,.,0,9) & age>24
		gen edu_1b = inlist(edattain,2,3,4) if inrange(age,15,24)
		recode edu_1b 0=. if inlist(edattain,.,0,9) & inrange(age,15,24)
		gen edu_2 = inlist(edattain,3,4) if age>24
		recode edu_2 0=. if inlist(edattain,.,0,1,9) & age>24
		gen edu_2b = inlist(edattain,3,4) if inrange(age,15,24)
		recode edu_2b 0=. if inlist(edattain,.,0,1,9) & inrange(age,15,24)
		gen edu_3 = inlist(edattain,4) if age>24
		recode edu_3 0=. if inlist(edattain,.,0,1,2,9) & age>24
		gen edu_4 = 1 if school==1 & inrange(age,6,14)
		replace edu_4 = 0 if school==2 & inrange(age,6,14)
		gen edu_5 = 1 if school==1 & inrange(age,15,24)
		replace edu_5 = 0 if school==2 & inrange(age,15,24)		
		lab var edu_0 "Years of education (ages 25+)"
		lab var edu_0b "Years of education (ages 15-24)"
		lab var edu_1 "Completed primary education (ages 25+)"
		lab var edu_1b "Completed primary education (ages 15-24)"
		lab var edu_2 "Completed secondary education (ages 25+)"
		lab var edu_2b "Completed secondary education (ages 15-24)"
		lab var edu_3 "Completed university education (ages 25+)"
		lab var edu_4 "School attendance (ages 6-14)"
		lab var edu_5 "School attendance (ages 15-24)"
		
		*--------------------------------Labor---------------------------------*
		
		gl labor empstat empstatd labforce occisco occ indgen classwk classwkd
		gen lab_1 = inlist(labforce,2) if age>24
		recode lab_1 0=. if inlist(labforce,.,8,9) & age>24
		gen lab_1b = inlist(labforce,2) if inrange(age,15,24)
		recode lab_1b 0=. if inlist(labforce,.,8,9) & inrange(age,15,24)
		gen lab_2 = inlist(empstat,1) if age>24
		recode lab_2 0=. if inlist(empstat,.,0,9) & age>24	
		gen lab_2b = inlist(empstat,1) if inrange(age,15,24)
		recode lab_2b 0=. if inlist(empstat,.,0,9) & inrange(age,15,24)
		lab var lab_1 "In labor force (ages 25+)"
		lab var lab_1b "In labor force (ages 15-24)"
		lab var lab_2 "Employed (ages 25+)"
		lab var lab_2b "Employed (ages 15-24)"
		
		*-------------------------------Migration------------------------------*
		
			*--------------------------Previous reside-------------------------*
			
				*----------------------------Identifible-----------------------*
				
				recode mig2_5_bo (68997997 68999999=.) 
				recode mig2_5_cl (152997997 152998998 152999999=.) 
				recode mig2_5_cr (188997997 188997997=.) 					
				recode mig2_5_ec (218097097 218099099=.) 			
				recode mig2_5_gt (320097097 320099099=.) 
				recode mig2_5_hn (340001099 340002099 340003099 340004099 340005099 340006099 340007099 340008099 340008099 340010099 340011099 340012099 340013099 340014099 340015099 340016099 340017099 340018099 340097097 340098098 340099999=.) 
				recode mig2_5_ni (558005099 558020099 558025099 558030099 558040099 558050099 558055099 558065099 558075099 558085099 558097097 558098098 558099999=.) 
				recode mig2_5_ve (862097097 862098098 862099099=.) 
				recode mig1_10_tt (780098 780099=.) 				
				recode mig2_p_cu (192997997 192998998=.) 
				recode mig1_p_jm (388098 388099=.) 
				recode mig1_p_sr (740096 740097 740098=.) 
				recode mig2_p_sv (222097097=.) 
				
				*----------------------------Missing---------------------------*
			
				*Argentina Brasil Canada Mexico Paraguay Uruguay
				
				*---------------------------Find key---------------------------*
			
				*Panama Peru Dominican republic Haiti Colombia				
				recode migpa (0 9000 9100 9998 =.) 
				recode migpe (199 299 399 499 599 699 799 899 999 1099 1199 1299 1399 1499 1599 1699 1799 1899 1999 2099 2199 2299 2399 2499 2499 9999=.) 
				recode migdo (5000 9998 9999=.) 
				recode might2 (0 998 999 = .)
				recode migco4 (990 998 999 = .)
				
			gen prr = "."
			foreach var in mig2_5_bo mig2_5_cl mig2_5_cr mig2_5_ec mig2_5_gt mig2_5_hn mig2_5_ni mig2_5_ve mig1_10_tt mig2_p_cu mig1_p_jm mig1_p_sr mig2_p_sv{
			lab val `var'
			tostring `var', replace
			replace prr = `var' if prr=="."
			}			
			gen mcty = inlist(country,68,152,188,192,218,222,320,340,388,558,740,780,862)
			
			*-------------------------Migration status-------------------------*
			
			gen mig_1 = (inlist(migrate5,12,20))
			recode mig_1 0=. if inlist(migrate5,.,0,30,99)
			replace mig_1 = . if mcty==0			
			gen mig_1p = (inlist(migratep,12,20))
			recode mig_1p 0=. if inlist(migratep,.,0,30,99)
			replace mig_1p = . if mcty==0			
			gen mig_110 = (inlist(migrate0,12,20))
			recode mig_110 0=. if inlist(migrate0,.,0,30,99)
			replace mig_110 = . if mcty==0			
			replace mig_1 = mig_1p if missing(mig_1)
			replace mig_1 = mig_110 if missing(mig_1)			
			gen mig_1b = mig_1 if inrange(age,15,24)
			replace mig_1 = . if age<25			
			drop mig_1p mig_110			
			gen mig_2 = (inlist(migrate5,20))
			recode mig_2 0=. if inlist(migrate5,.,0,30,99)
			replace mig_2 = . if mcty==0			
			gen mig_2p = (inlist(migratep,20))
			recode mig_2p 0=. if inlist(migratep,.,0,30,99)
			replace mig_2p = . if mcty==0			
			gen mig_210 = (inlist(migrate0,20))
			recode mig_210 0=. if inlist(migrate0,.,0,30,99)
			replace mig_210 = . if mcty==0			
			replace mig_2 = mig_2p if missing(mig_2)
			replace mig_2 = mig_210 if missing(mig_2)			
			gen mig_2b = mig_2 if inrange(age,15,24)
			replace mig_2 = . if age<25			
			tostring adm_last, gen(adm_prev)
			replace adm_prev = "." if missing(mig_1)
			replace adm_prev = prr if mig_1==1 & prr!="."
			replace adm_prev = prr if mig_1==1 & prr=="."
			recode mig_1 mig_2 (1=.) if adm_prev=="."
			destring adm_prev, replace		
			drop mig_2p mig_210 prr
			lab var mig_1 "Internal migration (Any)(ages 25+)"
			lab var mig_1b "Internal migration (Any)(ages 15-24)"
			lab var mig_2 "Internal migration (ADM1)(ages 25+)"
			lab var mig_2b "Internal migration (ADM1)(ages 15-24)"
			
	*------------------------------Rename and save----------------------------*	
	
		drop childt_m childt_sd
		rename * zz_*		 
		foreach var in age sex new perwt hhwt country adm_last adm_prev own_1 elec_1 water_1 mar_1 mar_1b mar_2 mar_2b hea_1 hea_2 hea_3 hea_3b chi_1 edu_0 edu_0b edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b mig_1 mig_1b mig_2 mig_2b {
		rename zz_`var' `var'
		}		
		lab var adm_last "Current lowest administrative division"
		lab var adm_prev "Previous lowest administrative division"	
		order country adm_last adm_prev new age sex perwt hhwt own_1 elec_1 water_1 mar_1 mar_1b mar_2 mar_2b hea_1 hea_2 hea_3 hea_3b chi_1 edu_0 edu_0b edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b mig_1 mig_1b mig_2 mig_2b zz_*
		drop zz*
		save "$ipums\all_america", replace
		
*------------------------------------------------------------------------------*
*									  Europe								   *
*------------------------------------------------------------------------------*
	
	use "$ipums\IPUMS_europe_5", clear
	gen new = 1
	compress
	/*
	tempfile new
	save `new'	
	use "$ipums\IPUMS_prev_europe_5", clear
	gen new = 0
	compress
	append using `new', force
	*/
	lab def new 0"before" 1"after", replace
	lab val new new

	*----------------------------Construct adm_last----------------------------*
	
	drop if geolev1==705099
	replace geolev1 = 246000 if country==246
	replace geolev1 = 348000 if country==348
	replace geolev1 = 528000 if country==528
	tostring geolev1 geolev2, replace
	gen adm_last = "."
	replace adm_last = geolev2 if adm_last=="."
	replace adm_last = geolev1 if adm_last=="."
	destring adm_last, replace 
	
	*------------------------------Select outcomes-----------------------------*
	
		*--------------------------------Basic---------------------------------*
		
		recode age (999=.)
		recode sex (2=0)
		lab def sex 1"Male" 0"Female", replace
		lab val sex sex 
		
		*-------------------------------Dwelling-------------------------------*
		
		gl dw ownership electric watsup
		gen own_1 = 1 if ownership==1
		replace own_1 = 0 if ownership==2
		gen elec_1 = 1 if electric==1
		replace elec_1 = 0 if electric==2
		gen water_1 = 1 if inlist(watsup,10,11)
		replace water_1 = 0 if inlist(watsup,15,18,20)
		lab var own_1 "Dwelling tenure: owned"
		lab var elec_1 "Dwelling with electricity"
		lab var water_1 "Water inside dwelling"
		
		*-------------------------------Marriage-------------------------------*
				
		gl marriage marst marstd
		gen mar_1 = inlist(marst,2,3,4) if age>24
		recode mar_1 0=. if inlist(marst,.,0,9) & age>24 
		gen mar_1b = inlist(marst,2,3,4) if inrange(age,15,24)
		recode mar_1b 0=. if inlist(marst,.,0,9) & inrange(age,15,24)
		gen mar_2 = inlist(marst,2) if age>24
		recode mar_2 0=. if inlist(marst,.,0,9) & age>24
		gen mar_2b = inlist(marst,2) if inrange(age,15,24)
		recode mar_2b 0=. if inlist(marst,.,0,9) & inrange(age,15,24)
		lab var mar_1 "Married (Ever)(ages 25+)"
		lab var mar_1b "Married (Ever)(ages 15-24)"
		lab var mar_2 "Married (Current)(ages 25+)"	
		lab var mar_2b "Married (Current)(ages 15-24)"
		
		*--------------------------------Health--------------------------------*
						
		gl health disabled disblnd disdeaf chsurv chborn mortnum anymort				
		gen hea_1 = .
		gen hea_2 = .
		gen hea_3 = inlist(disabled,1) if age>24
		recode hea_3 0 = . if inlist(disabled,.,0,9) & age>24
		gen hea_3b = inlist(disabled,1) if inrange(age,15,24)
		recode hea_3b 0 = . if inlist(disabled,.,0,9) & inrange(age,15,24)		
		lab var hea_1 "Dead HH member"
		lab var hea_2 "Dead child"
		lab var hea_3 "Disabled (ages 25+)"
		lab var hea_3b "Disabled (ages 15-24)"
		
		*------------------------------Child count-----------------------------*
		
		gl child chborn
		recode chborn (98 99 = .)	
		preserve
		drop if missing(chborn)
		collapse (mean) childt_m=chborn (sd) childt_sd=chborn, by(age sex)
		save "$ipums\zscore", replace
		restore
		merge m:1 age sex using "$ipums\zscore", nogen
		erase "$ipums\zscore.dta"
		gen chi_1 = (chborn-childt_m)/childt_sd
		lab var chi_1 "Child count: z-score"
		
		*------------------------------Education-------------------------------*
				
		gl education school lit edattain edattaind yrschool
		gen edu_0 = .
		gen edu_0b =.
		gen edu_1 = inlist(edattain,2,3,4) if age>24
		recode edu_1 0=. if inlist(edattain,.,0,9) & age>24
		gen edu_1b = inlist(edattain,2,3,4) if inrange(age,15,24)
		recode edu_1b 0=. if inlist(edattain,.,0,9) & inrange(age,15,24)
		gen edu_2 = inlist(edattain,3,4) if age>24
		recode edu_2 0=. if inlist(edattain,.,0,1,9) & age>24
		gen edu_2b = inlist(edattain,3,4) if inrange(age,15,24)
		recode edu_2b 0=. if inlist(edattain,.,0,1,9) & inrange(age,15,24)
		gen edu_3 = inlist(edattain,4) if age>24
		recode edu_3 0=. if inlist(edattain,.,0,1,2,9) & age>24
		gen edu_4 = 1 if school==1 & inrange(age,6,14)
		replace edu_4 = 0 if school==2 & inrange(age,6,14)
		gen edu_5 = 1 if school==1 & inrange(age,15,24)
		replace edu_5 = 0 if school==2 & inrange(age,15,24)		
		lab var edu_0 "Years of education (ages 25+)"
		lab var edu_0b "Years of education (ages 15-24)"
		lab var edu_1 "Completed primary education (ages 25+)"
		lab var edu_1b "Completed primary education (ages 15-24)"
		lab var edu_2 "Completed secondary education (ages 25+)"
		lab var edu_2b "Completed secondary education (ages 15-24)"
		lab var edu_3 "Completed university education (ages 25+)"
		lab var edu_4 "School attendance (ages 6-14)"
		lab var edu_5 "School attendance (ages 15-24)"
		
		*--------------------------------Labor---------------------------------*
		
		gl labor empstat empstatd labforce occisco occ indgen classwk classwkd
		gen lab_1 = inlist(labforce,2) if age>24
		recode lab_1 0=. if inlist(labforce,.,8,9) & age>24
		gen lab_1b = inlist(labforce,2) if inrange(age,15,24)
		recode lab_1b 0=. if inlist(labforce,.,8,9) & inrange(age,15,24)
		gen lab_2 = inlist(empstat,1) if age>24
		recode lab_2 0=. if inlist(empstat,.,0,9) & age>24	
		gen lab_2b = inlist(empstat,1) if inrange(age,15,24)
		recode lab_2b 0=. if inlist(empstat,.,0,9) & inrange(age,15,24)
		lab var lab_1 "In labor force (ages 25+)"
		lab var lab_1b "In labor force (ages 15-24)"
		lab var lab_2 "Employed (ages 25+)"
		lab var lab_2b "Employed (ages 15-24)"
		
		*-------------------------------Migration------------------------------*
		
			*--------------------------Previous reside-------------------------*
			
				*----------------------------Identifible-----------------------*
				recode mig1_1_ie (372096 372097 372099 = . )
				recode mig1_5_pt (620998 620999 = . )
				recode mig1_1_ru (643997 643998 643999 = . )
				recode mig1_1_uk (826197 826198 826199 = . )
				recode mig1_p_by (112097 112098 112099 = . )
				recode mig1_p_si (705097 = .)
				recode mig2_1_es (724097097 724097099 = . )
								
				*----------------------------Missing---------------------------*
				
				*Austria Finland France Greece Hungary Italy Netherlands Poland 
				*Romania Slovak Republic Switzerland United Kingdom
					
			gen prr = "."
			foreach var in mig1_1_ie mig1_5_pt mig1_1_ru mig1_1_uk mig1_p_by mig1_p_si mig2_1_es {
			lab val `var'
			tostring `var', replace
			replace prr = `var' if prr=="."
			}		
			gen mcty = inlist(country,372,620,643,826,112,705,724)
			
			*-------------------------Migration status-------------------------*
			
			gen mig_1 = (inlist(migrate5,12,20))
			recode mig_1 0=. if inlist(migrate5,.,0,30,99)
			replace mig_1 = . if mcty==0			
			gen mig_1p = (inlist(migratep,12,20))
			recode mig_1p 0=. if inlist(migratep,.,0,30,99)
			replace mig_1p = . if mcty==0			
			gen mig_110 = (inlist(migrate0,12,20))
			recode mig_110 0=. if inlist(migrate0,.,0,30,99)
			replace mig_110 = . if mcty==0			
			replace mig_1 = mig_1p if missing(mig_1)
			replace mig_1 = mig_110 if missing(mig_1)			
			gen mig_1b = mig_1 if inrange(age,15,24)
			replace mig_1 = . if age<25			
			drop mig_1p mig_110			
			gen mig_2 = (inlist(migrate5,20))
			recode mig_2 0=. if inlist(migrate5,.,0,30,99)
			replace mig_2 = . if mcty==0			
			gen mig_2p = (inlist(migratep,20))
			recode mig_2p 0=. if inlist(migratep,.,0,30,99)
			replace mig_2p = . if mcty==0			
			gen mig_210 = (inlist(migrate0,20))
			recode mig_210 0=. if inlist(migrate0,.,0,30,99)
			replace mig_210 = . if mcty==0			
			replace mig_2 = mig_2p if missing(mig_2)
			replace mig_2 = mig_210 if missing(mig_2)			
			gen mig_2b = mig_2 if inrange(age,15,24)
			replace mig_2 = . if age<25			
			tostring adm_last, gen(adm_prev)
			replace adm_prev = "." if missing(mig_1)
			replace adm_prev = prr if mig_1==1 & prr!="."
			replace adm_prev = prr if mig_1==1 & prr=="."
			recode mig_1 mig_2 (1=.) if adm_prev=="."
			destring adm_prev, replace			
			drop mig_2p mig_210 prr
			lab var mig_1 "Internal migration (Any)(ages 25+)"
			lab var mig_1b "Internal migration (Any)(ages 15-24)"
			lab var mig_2 "Internal migration (ADM1)(ages 25+)"
			lab var mig_2b "Internal migration (ADM1)(ages 15-24)"
			
	*------------------------------Rename and save-----------------------------*		
	
		rename * zz_*		 
		foreach var in adm_last adm_prev age sex new perwt hhwt country own_1 elec_1 water_1 mar_1 mar_1b mar_2 mar_2b hea_3 hea_3b chi_1 edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b mig_1 mig_1b mig_2 mig_2b {
		rename zz_`var' `var'
		}		
		lab var adm_last "Current lowest administrative division"
		lab var adm_prev "Previous lowest administrative division"	
		order country adm_last adm_prev new age sex perwt hhwt own_1 elec_1 water_1 mar_1 mar_1b mar_2 mar_2b hea_3 hea_3b chi_1 edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b mig_1 mig_1b mig_2 mig_2b zz_*
		drop zz*
		tempfile new
		save `new'
		
*------------------------------------------------------------------------------*
*								  Europe (previous)							   *
*------------------------------------------------------------------------------*
		
	use "$ipums\IPUMS_prev_europe_5", clear
	gen new = 0
		
	*----------------------------Construct adm_last----------------------------*		
	drop if geolev1==705099
	replace geolev1 = 246000 if country==246
	replace geolev1 = 348000 if country==348
	replace geolev1 = 528000 if country==528
	tostring geolev1 geolev2, replace
	gen adm_last = "."
	replace adm_last = geolev2 if adm_last=="."
	replace adm_last = geolev1 if adm_last=="."
	destring adm_last, replace 
	
	*------------------------------Select outcomes-----------------------------*
		
		*--------------------------------Basic---------------------------------*
		
		recode age (999=.)
		recode sex (2=0)
		lab def sex 1"Male" 0"Female", replace
		lab val sex sex 
		
		*-------------------------------Dwelling-------------------------------*
		
		gl dw ownership electric watsup
		gen own_1 = 1 if ownership==1
		replace own_1 = 0 if ownership==2
		gen elec_1 = 1 if electric==1
		replace elec_1 = 0 if electric==2
		gen water_1 = 1 if inlist(watsup,10,11)
		replace water_1 = 0 if inlist(watsup,15,18,20)
		lab var own_1 "Dwelling tenure: owned"
		lab var elec_1 "Dwelling with electricity"
		lab var water_1 "Water inside dwelling"
		
		*-------------------------------Marriage-------------------------------*
				
		gl marriage marst marstd
		gen mar_1 = inlist(marst,2,3,4) if age>24
		recode mar_1 0=. if inlist(marst,.,0,9) & age>24 
		gen mar_1b = inlist(marst,2,3,4) if inrange(age,15,24)
		recode mar_1b 0=. if inlist(marst,.,0,9) & inrange(age,15,24)
		gen mar_2 = inlist(marst,2) if age>24
		recode mar_2 0=. if inlist(marst,.,0,9) & age>24
		gen mar_2b = inlist(marst,2) if inrange(age,15,24)
		recode mar_2b 0=. if inlist(marst,.,0,9) & inrange(age,15,24)
		lab var mar_1 "Married (Ever)(ages 25+)"
		lab var mar_1b "Married (Ever)(ages 15-24)"
		lab var mar_2 "Married (Current)(ages 25+)"	
		lab var mar_2b "Married (Current)(ages 15-24)"
		
		*--------------------------------Health--------------------------------*
		
		gl health disabled disblnd disdeaf chsurv chborn mortnum anymort				
		gen hea_1 = .
		gen hea_2 = .
		gen hea_3 = inlist(disabled,1) if age>24
		recode hea_3 0 = . if inlist(disabled,.,0,9) & age>24
		gen hea_3b = inlist(disabled,1) if inrange(age,15,24)
		recode hea_3b 0 = . if inlist(disabled,.,0,9) & inrange(age,15,24)		
		lab var hea_1 "Dead HH member"
		lab var hea_2 "Dead child"
		lab var hea_3 "Disabled (ages 25+)"
		lab var hea_3b "Disabled (ages 15-24)"
		
		*------------------------------Child count-----------------------------*
		
		gl child chborn
		recode chborn (98 99 = .)	
		preserve
		drop if missing(chborn)
		collapse (mean) childt_m=chborn (sd) childt_sd=chborn, by(age sex)
		save "$ipums\zscore", replace
		restore
		merge m:1 age sex using "$ipums\zscore", nogen
		erase "$ipums\zscore.dta"
		gen chi_1 = (chborn-childt_m)/childt_sd
		lab var chi_1 "Child count: z-score"
		
		*------------------------------Education-------------------------------*
			
		gl education school lit edattain edattaind yrschool
		gen edu_0 = .
		gen edu_0b = .
		gen edu_1 = inlist(edattain,2,3,4) if age>24
		recode edu_1 0=. if inlist(edattain,.,0,9) & age>24
		gen edu_1b = inlist(edattain,2,3,4) if inrange(age,15,24)
		recode edu_1b 0=. if inlist(edattain,.,0,9) & inrange(age,15,24)
		gen edu_2 = inlist(edattain,3,4) if age>24
		recode edu_2 0=. if inlist(edattain,.,0,1,9) & age>24
		gen edu_2b = inlist(edattain,3,4) if inrange(age,15,24)
		recode edu_2b 0=. if inlist(edattain,.,0,1,9) & inrange(age,15,24)
		gen edu_3 = inlist(edattain,4) if age>24
		recode edu_3 0=. if inlist(edattain,.,0,1,2,9) & age>24
		gen edu_4 = 1 if school==1 & inrange(age,6,14)
		replace edu_4 = 0 if school==2 & inrange(age,6,14)
		gen edu_5 = 1 if school==1 & inrange(age,15,24)
		replace edu_5 = 0 if school==2 & inrange(age,15,24)		
		lab var edu_0 "Years of education (ages 25+)"
		lab var edu_0b "Years of education (ages 15-24)"
		lab var edu_1 "Completed primary education (ages 25+)"
		lab var edu_1b "Completed primary education (ages 15-24)"
		lab var edu_2 "Completed secondary education (ages 25+)"
		lab var edu_2b "Completed secondary education (ages 15-24)"
		lab var edu_3 "Completed university education (ages 25+)"
		lab var edu_4 "School attendance (ages 6-14)"
		lab var edu_5 "School attendance (ages 15-24)"
		
		*--------------------------------Labor---------------------------------*
		
		gl labor empstat empstatd labforce occisco occ indgen classwk classwkd
		gen lab_1 = inlist(labforce,2) if age>24
		recode lab_1 0=. if inlist(labforce,.,8,9) & age>24
		gen lab_1b = inlist(labforce,2) if inrange(age,15,24)
		recode lab_1b 0=. if inlist(labforce,.,8,9) & inrange(age,15,24)
		gen lab_2 = inlist(empstat,1) if age>24
		recode lab_2 0=. if inlist(empstat,.,0,9) & age>24	
		gen lab_2b = inlist(empstat,1) if inrange(age,15,24)
		recode lab_2b 0=. if inlist(empstat,.,0,9) & inrange(age,15,24)
		lab var lab_1 "In labor force (ages 25+)"
		lab var lab_1b "In labor force (ages 15-24)"
		lab var lab_2 "Employed (ages 25+)"
		lab var lab_2b "Employed (ages 15-24)"
		
		*-------------------------------Migration------------------------------*
		
			*--------------------------Previous reside-------------------------*
			
				*----------------------------Identifible-----------------------*
				
				recode mig1_1_ie (372096 372097 372099 = . )
				recode mig1_5_pt (620998 620999 = . )
				*recode mig1_1_ru (643997 643998 643999 = . )
				recode mig1_1_uk (826197 826198 826199 = . )
				recode mig1_p_by (112097 112098 112099 = . )
				*recode mig1_p_si (705097 = .)
				*recode mig2_1_es (724097097 724097099 = . )
								
				*----------------------------Missing---------------------------*
				
				*Austria Finland France Greece Hungary Italy Netherlands Poland 
				*Romania Slovak Republic Switzerland United Kingdom
					
			gen prr = "."
			foreach var in mig1_1_ie mig1_5_pt mig1_1_uk mig1_p_by {
			*foreach var in mig1_1_ie mig1_5_pt mig1_1_ru mig1_1_uk mig1_p_by mig1_p_si mig2_1_es {
			lab val `var'
			tostring `var', replace
			replace prr = `var' if prr=="."
			}		
			gen mcty = inlist(country,372,620,643,826,112,705,724)
			
			*-------------------------Migration status-------------------------*
			
			gen mig_1 = (inlist(migrate5,12,20))
			recode mig_1 0=. if inlist(migrate5,.,0,30,99)
			replace mig_1 = . if mcty==0			
			gen mig_1p = (inlist(migratep,12,20))
			recode mig_1p 0=. if inlist(migratep,.,0,30,99)
			replace mig_1p = . if mcty==0			
			gen mig_110 = (inlist(migrate0,12,20))
			recode mig_110 0=. if inlist(migrate0,.,0,30,99)
			replace mig_110 = . if mcty==0		
			replace mig_1 = mig_1p if missing(mig_1)
			replace mig_1 = mig_110 if missing(mig_1)			
			gen mig_1b = mig_1 if inrange(age,15,24)
			replace mig_1 = . if age<25			
			drop mig_1p mig_110			
			gen mig_2 = (inlist(migrate5,20))
			recode mig_2 0=. if inlist(migrate5,.,0,30,99)
			replace mig_2 = . if mcty==0			
			gen mig_2p = (inlist(migratep,20))
			recode mig_2p 0=. if inlist(migratep,.,0,30,99)
			replace mig_2p = . if mcty==0			
			gen mig_210 = (inlist(migrate0,20))
			recode mig_210 0=. if inlist(migrate0,.,0,30,99)
			replace mig_210 = . if mcty==0			
			replace mig_2 = mig_2p if missing(mig_2)
			replace mig_2 = mig_210 if missing(mig_2)			
			gen mig_2b = mig_2 if inrange(age,15,24)
			replace mig_2 = . if age<25			
			tostring adm_last, gen(adm_prev)
			replace adm_prev = "." if missing(mig_1)
			replace adm_prev = prr if mig_1==1 & prr!="."
			replace adm_prev = prr if mig_1==1 & prr=="."
			recode mig_1 mig_2 (1=.) if adm_prev=="."
			destring adm_prev, replace			
			drop mig_2p mig_210 prr
			lab var mig_1 "Internal migration (Any)(ages 25+)"
			lab var mig_1b "Internal migration (Any)(ages 15-24)"
			lab var mig_2 "Internal migration (ADM1)(ages 25+)"
			lab var mig_2b "Internal migration (ADM1)(ages 15-24)"
		
	*------------------------------Rename and save-----------------------------*		
		
		rename * zz_*		 
		foreach var in adm_last adm_prev age sex new perwt hhwt country own_1 elec_1 water_1 mar_1 mar_1b mar_2 mar_2b hea_3 hea_3b chi_1 edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b mig_1 mig_1b mig_2 mig_2b {
		rename zz_`var' `var'
		}		
		lab var adm_last "Current lowest administrative division"
		lab var adm_prev "Previous lowest administrative division"	
		order country adm_last adm_prev new age sex perwt hhwt own_1 elec_1 water_1 mar_1 mar_1b mar_2 mar_2b hea_3 hea_3b chi_1 edu_1 edu_1b edu_2 edu_2b edu_3 edu_4 edu_5 lab_1 lab_1b lab_2 lab_2b mig_1 mig_1b mig_2 mig_2b zz_*
		drop zz*
		compress
		append using `new', force
		lab def new 0"before" 1"after", replace
		lab val new new		
		save "$ipums\all_europe", replace		
		
*------------------------------------------------------------------------------*
*								Save by country code						   *
*------------------------------------------------------------------------------*
	
	use "$ipums\all_asia", clear
	foreach code in 50 51 104 116 156 242 275 360 364 376 400 417 418 458 496 524 598 608 704 764 792 {
	preserve
	keep if country==`code'
	gen continent = "Asia"
	save "$data\3. Final\ipums_`code'", replace
	restore
	}
	
	use "$ipums\all_america", clear
	foreach code in 32 68 76 124 152 170 188 192 214 218 222 320 332 340 388 484 558 591 600 604 630 740 780 840 858 862 {
	preserve
	keep if country==`code'
	gen continent = "America"
	save "$data\3. Final\ipums_`code'", replace
	restore
	}
	
	use "$ipums\all_africa", clear
	foreach code in 72 120 204 288 324 404 426 430 454 466 480 504 508 646 686 694 710 716 728 729 768 800 818 834 854 894 {
	preserve
	keep if country==`code'
	gen continent = "Africa"
	save "$data\3. Final\ipums_`code'", replace
	restore
	}
	
	use "$ipums\all_europe", clear
	foreach code in 40 112 246 250 300 348 372 380 528 616 620 642 643 703 705 724 756 804 826 {
	preserve
	keep if country==`code'
	gen continent = "Europe"
	save "$data\3. Final\ipums_`code'", replace
	restore
	}

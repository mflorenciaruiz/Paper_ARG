*------------------------------------------------------------------------------*
** COUNTRY			World
** YEAR				1901-2021 (CRU)
**					1950-2020 (ERA5)
** DATA NAME		CCKP [CRU+ERA5]
** SECTION 			Compile and clean raw precipitation & temprature data
** PREPARED BY		Melanie Gross / Marcos Puig Insua
**                  mgross@worldbank.org / mpuiginsua@worldbank.org
**                  April 2023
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
*                                  World grid                                  *
*------------------------------------------------------------------------------*
	
	import delimited using "$shp\world_grid_05.csv", clear
	save "$data\0. Key\coord_key", replace
	
*------------------------------------------------------------------------------*
*                                     CRU                                      *
*------------------------------------------------------------------------------*
	
	*-------------------------------Precipitation------------------------------*
	
	import delimited "$csv\pr_cru.csv", clear
	recode prec (1.00000000e+20=.)
	drop if missing(prec)	
	merge m:1 latitude longitude using "$data\0. Key\coord_key", nogen 
	sort time
	egen t = group(time)
	gen year = .
	forvalues yr = 1901(1)2021{
	replace year = `yr' if inrange(t,`yr'*12-1901*12+1,`yr'*12-1901*12+12)
	}
	gen month = t-12*(year-1901)
	keep id longitude latitude time year month prec
	order id longitude latitude time year month prec	
	save "$data\1. Raw\pr_cru", replace
	
	*------------------------------Mean temprature-----------------------------*
/*	
	import delimited "$csv\tas_cru.csv", clear
	recode temp (1.00000000e+20=.)
	drop if missing(temp)
	merge m:1 latitude longitude using "$data\0. Key\coord_key", nogen 
	sort time
	egen t = group(time)
	gen year = .
	forvalues yr = 1901(1)2021{
	replace year = `yr' if inrange(t,`yr'*12-1901*12+1,`yr'*12-1901*12+12)
	}
	gen month = t-12*(year-1901)
	keep id longitude latitude time year month temp
	order id longitude latitude time year month temp
	save "$data\1. Raw\tas_cru", replace	
*/	
	*------------------------------Max temprature------------------------------*
/*	
	import delimited "$csv\tasmax_cru.csv", clear
	recode temp (1.00000000e+20=.)
	drop if missing(temp)
	merge m:1 latitude longitude using "$data\0. Key\coord_key", nogen 
	sort time
	egen t = group(time)
	gen year = .
	forvalues yr = 1901(1)2021{
	replace year = `yr' if inrange(t,`yr'*12-1901*12+1,`yr'*12-1901*12+12)
	}
	gen month = t-12*(year-1901)
	keep id longitude latitude time year month temp
	order id longitude latitude time year month temp
	save "$data\1. Raw\tasmax_cru", replace
*/
	*------------------------------Min temprature------------------------------*
/*	
	import delimited "$csv\tasmin_cru.csv", clear
	recode temp (1.00000000e+20=.)
	drop if missing(temp)
	merge m:1 latitude longitude using "$data\0. Key\coord_key", nogen 
	sort time
	egen t = group(time)
	gen year = .
	forvalues yr = 1901(1)2021{
	replace year = `yr' if inrange(t,`yr'*12-1901*12+1,`yr'*12-1901*12+12)
	}
	gen month = t-12*(year-1901)
	keep id longitude latitude time year month temp
	order id longitude latitude time year month temp
	save "$data\1. Raw\tasmin_cru", replace
*/	
*------------------------------------------------------------------------------*
*                                     ERA5                                     *
*------------------------------------------------------------------------------*
		
	*--------------------------------Warm spell--------------------------------*
	
	import delimited "$csv\wsdi_era.csv", clear	
	egen check = group(latitude longitude)
	duplicates report check
	drop check
	merge m:1 latitude longitude using "$data\0. Key\coord_key", nogen
	drop if missing(id)
	rename(time stval)(year days)
	keep id longitude latitude year days
	order id longitude latitude year days	
	save "$data\1. Raw\wsdi_era", replace	
	
	*--------------------------------Cold spell--------------------------------*
	
	import delimited "$csv\csdi_era.csv", clear	
	egen check = group(latitude longitude)
	duplicates report check
	drop check
	merge m:1 latitude longitude using "$data\0. Key\coord_key", nogen
	drop if missing(id)
	rename(time stval)(year days)
	keep id longitude latitude year days
	order id longitude latitude year days	
	save "$data\1. Raw\csdi_era", replace
	
	*-------------------------------Intense Rain-------------------------------*
	
	import delimited "$csv\rx5day_era.csv", clear	
	egen check = group(latitude longitude)
	duplicates report check
	drop check
	merge m:1 latitude longitude using "$data\0. Key\coord_key", nogen
	drop if missing(id)
	sort time
	egen t = group(time)
	gen year = .
	forvalues yr = 1950(1)2020{
	replace year = `yr' if inrange(t,`yr'*12-1950*12+1,`yr'*12-1950*12+12)
	}
	gen month = t-12*(year-1950)
	rename stval mm
	keep id longitude latitude year month mm
	order id longitude latitude year month mm	
	save "$data\1. Raw\rx5day_era", replace
	
	*-------------------------------Intense Rain-------------------------------*
	
	import delimited "$csv\rx5day_era.csv", clear	
	egen check = group(latitude longitude)
	duplicates report check
	drop check
	merge m:1 latitude longitude using "$data\0. Key\coord_key", nogen
	drop if missing(id)
	sort time
	egen t = group(time)
	gen year = .
	forvalues yr = 1950(1)2020{
	replace year = `yr' if inrange(t,`yr'*12-1950*12+1,`yr'*12-1950*12+12)
	}
	gen month = t-12*(year-1950)
	rename stval d5
	keep id longitude latitude year month d5
	order id longitude latitude year month d5	
	save "$data\1. Raw\rxday_era", replace
	
	import delimited "$csv\rx1day_era.csv", clear	
	merge m:1 latitude longitude using "$data\coord_key", nogen
	drop if missing(id)
	sort time
	egen t = group(time)
	gen year = .
	forvalues yr = 1950(1)2020{
	replace year = `yr' if inrange(t,`yr'*12-1950*12+1,`yr'*12-1950*12+12)
	}
	gen month = t-12*(year-1950)
	rename stval d1
	keep id longitude latitude year month d1
	order id longitude latitude year month d1	
	merge 1:1 id year month using "$data\1. Raw\rxday_era", nogen 
	save "$data\1. Raw\rxday_era", replace
	
	*----------------------------------Ice Days--------------------------------*
	
	import delimited "$csv\id_era.csv", clear
	rename id days
	merge m:1 latitude longitude using "$data\0. Key\coord_key", nogen 
	drop if missing(id)
	sort time
	egen t = group(time)
	gen year = .
	forvalues yr = 1901(1)2021{
	replace year = `yr' if inrange(t,`yr'*12-1950*12+1,`yr'*12-1950*12+12)
	}
	gen month = t-12*(year-1950)
	keep id longitude latitude time year month days
	order id longitude latitude time year month days	
	save "$data\1. Raw\id_era", replace	
	
	*--------------------------------Freeze Days-------------------------------*
	
	import delimited "$csv\fd_era.csv", clear
	rename fd days
	merge m:1 latitude longitude using "$data\0. Key\coord_key", nogen 
	drop if missing(id)
	sort time
	egen t = group(time)
	gen year = .
	forvalues yr = 1901(1)2021{
	replace year = `yr' if inrange(t,`yr'*12-1950*12+1,`yr'*12-1950*12+12)
	}
	gen month = t-12*(year-1950)
	keep id longitude latitude time year month days
	order id longitude latitude time year month days	
	save "$data\1. Raw\fd_era", replace	
	
	*--------------------------------Hot days 35-------------------------------*
	
	import delimited "$csv\hd35_era.csv", clear
	rename hd35 days
	merge m:1 latitude longitude using "$data\0. Key\coord_key", nogen 
	drop if missing(id)
	sort time
	egen t = group(time)
	gen year = .
	forvalues yr = 1901(1)2021{
	replace year = `yr' if inrange(t,`yr'*12-1950*12+1,`yr'*12-1950*12+12)
	}
	gen month = t-12*(year-1950)
	keep id longitude latitude time year month days
	order id longitude latitude time year month days	
	save "$data\1. Raw\hd35_era", replace			
	
	*--------------------------------Hot days 40-------------------------------*
	
	import delimited "$csv\hd40_era.csv", clear
	rename hd40 days
	merge m:1 latitude longitude using "$data\0. Key\coord_key", nogen 
	drop if missing(id)
	sort time
	egen t = group(time)
	gen year = .
	forvalues yr = 1901(1)2021{
	replace year = `yr' if inrange(t,`yr'*12-1950*12+1,`yr'*12-1950*12+12)
	}
	gen month = t-12*(year-1950)
	keep id longitude latitude time year month days
	order id longitude latitude time year month days	
	save "$data\1. Raw\hd40_era", replace		
	

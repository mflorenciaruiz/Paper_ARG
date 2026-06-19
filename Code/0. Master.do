*------------------------------------------------------------------------------*
** PROJECT          CLIENT
** COUNTRY          Global
** COUNTRYCODE      WLD 
** YEAR             1950-2020
** SECTION          Master do file
** PREPARED BY      Marcos Puig Insua / Melanie Gross
**                  mpuiginsua@worldbank.org / mgross@worldbank.org
**                  April 2023
*------------------------------------------------------------------------------*

	*--------------------------------------------------------------------------*
	*                         Set directories shortcuts                        *
	*--------------------------------------------------------------------------*
	
	gl client "E:\CC_Project"
	gl sts "$client\Scripts\Do files"
	gl source "$client\Data"		
	gl data "$source\DTA"
	gl shp "$source\SHP\world"
	gl regs "$source\Empirical analysis"
	gl ipums "$source\IPUMS"
		
	*--------------------------------------------------------------------------*
	*			 Import impust from QGIS to STATA (CSV to DTA)		   		   *
	*																		   *
	* "1.1. Csv-dta.do" opens the long version of the historic climate data    *
	* transformed to CSV using QGIS, merge coordetates with Grid IDs for future* 
	* merge with SHPs and stores the data in a STATA enviroment				   *
	* "1.2. Cases and weights" import grid intersected SHP tables, cleans adm  *
	* units names and stores correspondance between adm units and rasters	   * 
	* (climate and population), it also estimates weights for future collapse  *
	*--------------------------------------------------------------------------*
	
	do "$sts\1.1. Csv-dta.do"
	do "$sts\1.2. Cases and weights.do"
	
	*--------------------------------------------------------------------------*
	* 			 		Identify shocks at the adm_lst level		   		   *
	* 																		   *
	* All do files in thise section open the grid level datasets clean in the  *
	* prior stage, estimates the shocks at the grid level and finaly merge them*
	* to the cases DTA and collapse the area and population weighted affected  *
	* mean at the lowest administrative unit level. Multiple deffinitons are   *
	* provided by shock. 													   *
	* "1.3. Drought_cru.do" estimates historics stats for monthly precipitation*
	*, later it compares them with current ones (mean and sd) to proporcionate *
	* alternative deffinitons of droughts									   *
	* "1.4. Exessiverain_cru.do" estimates historics stats for monthly         *
	* precipitation, later it compares them with current ones (mean and sd) to *
	* proporcionate alternative deffinitons of exessive rains				   *
	* "1.5. Intenserain_era.do" creates affected dummy variables if the 	   *
	* cumulative precipitation during on or 5 days excedes certain thresholds  *
	* "1.6. Heatwave_era.do" creates multiples deffinitions for heat waves.    *
	* The preffered one is the last where historic stats for extreme hot days  *
	* are estimated and binary variables are created by comparing them with the*
	* actual ones (mean and sd). All definition contemplates a minimum of 6 hot*
	* days and a WSDI above 6.												   *
	* "1.7. Coldwave_era.do" creates multiples deffinitions for cold waves.    *
	* The preffered one is the last where historic stats for extreme cold days *
	* are estimated and binary variables are created by comparing them with the*
	* actual ones (mean and sd). All definition contemplates a minimum of 6    *
	* cold days and a CSDI above 6.											   *
	* "1.8. Treatment variables.do" compiles shock data for countries with 	   *
	* IPUMS microdata (datasets generated with IPUMS shp[s]) and create binary *
	* treatment variables based on affected area or population series. These   *
	* data sets will be later used for empirical analyisis.					   *
	*--------------------------------------------------------------------------*
	
	do "$sts\1.3. Drought_cru.do"
	do "$sts\1.4. Exessiverain_cru.do"
	do "$sts\1.5. Intenserain_era.do"
	do "$sts\1.6. Heatwave_era.do"
	do "$sts\1.7. Coldwave_era.do"
	do "$sts\1.8. Treatment variables.do"
	
	*--------------------------------------------------------------------------*	
	*                  Cuantify (actual) affected population                   *
	*																		   *
	* "2.1. Deflators.do" Affected population estimates are based on      	   *
	* CIESIN 2020 grided data witch is spot and may or may not coincide with   *
	* estimaes presented on WDI. For internal consistency and to provide       *
	* affected population estimates for years for witch grided density data is *
	* not available the do file develop deflator based such that total 		   *
	* population of a country is the same as the one presented in WDI for each *
	* year.
	*--------------------------------------------------------------------------*
	
	do "$sts\2.1. Deflators.do"
	
	*--------------------------------------------------------------------------*
	*					Clean microdata for empirical analysis				   *
	*																		   *
	* "3.1. Ipums_cleaning.do" harmonizes the 5% sample of census microdata for*	
	* all countries with at least two census records in IPUMS being the last   *
	* of 2000 or later. The script is split in 5 sections: the first 4         *
	* correspond to de cleaning of the data extracts downloaded from IPUMS     *
	* international for each contienent (America, Asia, Europe and Africa) 	   *
	* while the final runs a loop to save databases at the country level for   *
	* future empirical analyisis. Data harminization is made by mergeing the   *
	* latest census round available for a country (new round) with the 		   *
	* inmediate previous one (old round). Standardized and binary variables    *
	* are creatd to acount for the following dimensions Dwelling 			   *
	* characteristics (proxy for access to basics), Marriage status, education,*
	* health and migration.													   *
	*--------------------------------------------------------------------------*
	
	do "$sts\3.1. Ipums_cleaning.do"
	
	*--------------------------------------------------------------------------*
	*				   Empirical analysis and visualisations				   *
	*																		   *
	* "4.1. Shocks stats by country.do" uses shocks data beses generated using *
	* WB shp(s) and save it in a convenient way to be used in TABLEAU or 	   *
	* PowerBI for visualisations purposes.									   *
	* "4.2. Human capital stats by country.do" estimaes human capital outcome  *
	* values at the lowest administrative level for countries with census 	   *
	* microdata for each round. Such data is later merged with shocks treatment*
	* variables and saved in a convenient way to be used in TABLEAU or PowerBI *
	* for visualisations purposes.											   *
	* "4.3. Regressions by country.do" uses shocks treatment variables (50% or *
	* more affected population at the moment) to run a "all shocks in one reg" *
	* model for all HC outcomes for those countries with two census rounds of  *
	* microdata.															   *
	*--------------------------------------------------------------------------*
		
	do "$sts\4.1. Shocks stats by country.do"
	do "$sts\4.2. Human capital stats by country.do"
	do "$sts\4.3. Regressions by country.do"
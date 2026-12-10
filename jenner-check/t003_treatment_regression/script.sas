/* mock stand-ins for county_treatment (imported csv) and county_crime_income */
data county_treatment;
	input year county_of_program_location :$12. admissions;
	datalines;
2007 Albany 120
2007 Albany 80
2007 Kings 900
2007 Erie 300
2007 Erie 150
2008 Albany 130
2008 Kings 950
2008 Erie 410
2009 Albany 110
2009 Kings 870
2009 Erie 390
2010 Albany 140
2010 Kings 990
2010 Erie 420
2010 Erie 30
;
run;

data county_crime_income;
	input county :$12. year index_rate median_income;
	incomeinv=1/median_income;
	datalines;
Albany 2007 3000 50000
Albany 2008 2923 51000
Albany 2009 2815 51500
Albany 2010 2739 52500
Kings 2007 2800 48000
Kings 2008 2709 48500
Kings 2009 2619 49000
Kings 2010 2530 49800
Erie 2007 3260 45000
Erie 2008 3149 46000
Erie 2009 3091 46200
Erie 2010 2925 47000
;
run;

proc sql;
	create table treatment as
	select year, county_of_program_location, sum(ct.admissions) as total
		from county_treatment as ct
		group by county_of_program_location,year;
quit;

proc sql;		
	create table county as
	select cci.*,t.total
		from county_crime_income as cci, treatment as t
		where cci.year=t.year and cci.county=t.county_of_program_location;
quit;

/* Perform linear regression */
proc standard DATA=county MEAN=0 STD=1 OUT=stan_county;
	var incomeinv total;
run;

proc sql noprint; select int(count(*)/2) into :num from stan_county; quit; 
proc surveyselect data=stan_county n=&num. method=srs out=train seed=669; run;
proc sql;
	create table test as
	select * from stan_county except
	select * from train;
quit;

title 'Linear regression model';
proc glm data=train;
	model index_rate=incomeinv total;
run;

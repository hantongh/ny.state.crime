/* mock stand-in for the imported county_crime csv (kept columns only) */
data county_crime;
	input county :$12. year population index_count index_rate;
	datalines;
Albany 2007 300000 9000 3000
Albany 2008 301000 8800 2923
Albany 2009 302000 8500 2815
Albany 2010 303000 8300 2739
Kings 2007 2500000 70000 2800
Kings 2008 2510000 68000 2709
Kings 2009 2520000 66000 2619
Kings 2010 2530000 64000 2530
Erie 2007 920000 30000 3260
Erie 2008 921000 29000 3149
Erie 2009 922000 28500 3091
Erie 2010 923000 27000 2925
;
run;

/* mock stand-in for the imported ny_income xlsx (after rename/keep) */
data ny_income;
	input yearchar :$4. income;
	datalines;
2007 54000
2008 55000
2009 55500
2010 56000
;
run;

* Calculate overall New York State crime rate for each year;
proc sql;
	create table ny_crime as
		select year,100000*sum(index_count)/sum(population) as overall_rate label='NYS crime rate (*10,000)'
		/* Rate is inflated	by 100,000 to be consistent with original data set */
			from county_crime
			group by year
			order by year;
quit;

data ny_income;
	set ny_income;
	year=input(yearchar,best12.);
	
	label year='Year' income='Household Income (N.Y. State)';
	drop yearchar;
run;

* Merge income and crime rate;
proc sql;
	create table ny_crime_income as
		select c.year, i.income, c.overall_rate
			from ny_crime as c, ny_income as i
			where c.year=i.year;
quit;

title 'Data Checking for ny_crime_income';
proc contents data=ny_crime_income; run;
proc means data=ny_crime_income missing;
	var income overall_rate;
run;

data ny_incomeinv;
	set ny_crime_income;
	incomeinv=1/income;
	label income='Inverse Income';
run;

title 'Linear relation between income and 1/crime rate';
proc sgplot data=ny_incomeinv;
	scatter x=incomeinv y=overall_rate/
			datalabel=year markerattrs=(symbol=plus) legendlabel='Year';
	reg x=incomeinv y=overall_rate/ markerattrs=(symbol=plus);
	xaxis label='Inverse Income';
run;

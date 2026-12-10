/* mock stand-in for county_crime_income built earlier in the program */
data county_crime_income;
	input county :$12. year index_rate median_income;
	incomeinv=1/median_income;
	datalines;
Albany 2007 3000 50000
Albany 2008 2923 51000
Albany 2009 2815 51500
Kings 2007 2800 48000
Kings 2008 2709 48500
Kings 2009 2619 49000
Hamilton 2007 900 .
Hamilton 2008 850 .
Hamilton 2009 800 .
;
run;

/* Create a macro to plot income*1/crime rate for all counties with 
   at least one non-missing value */ 

%macro plotcounty;

* Proc SQL to check if any county has no observation, if has no
observation, delete county;
proc sql noprint;
	select distinct county into :validcounty separated by ' '
		from county_crime_income
		group by county
		having max(median_income)<>.;
quit;

%let i=1;
%do %until (%scan(&validcounty,&i)= );
	%let cname = %scan(&validcounty,&i);
	
	title "&cname.";
	proc sgplot data=county_crime_income;
		series x=incomeinv y=index_rate/datalabel=year;
		xaxis label="1/Income";
		yaxis label="Crime Rate*100000";
		where county="&cname.";
	run;

	%let i = %eval(&i+1);
%end;

%mend;

%plotcounty;

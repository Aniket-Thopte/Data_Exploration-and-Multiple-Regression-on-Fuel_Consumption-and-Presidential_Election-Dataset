/* data load: the original reads the CSV with proc import from a local path;
   here the first 80 rows of FuelConsumption-DATA.csv are inline */
data fuelc;
infile datalines dsd truncover;
input distance speed temp_outside gas_type rain sun consume;
datalines;
5.4,32,7,1,0,0,3.3
10.5,42,10,1,0,0,3.6
25.5,27,27,1,0,1,3.6
16,43,19,1,0,0,3.6
18.1,36,19,1,0,0,3.6
11.9,33,19,1,0,0,3.7
16,45,17,0,0,0,3.7
25.9,39,21,1,0,0,3.7
16,44,16,1,0,0,3.7
5.5,33,28,1,0,1,3.7
16,39,18,1,0,0,3.7
16.6,49,17,0,0,0,3.7
13.6,33,28,1,0,1,3.7
16,42,17,0,0,0,3.8
15.4,47,24,0,0,0,3.8
21,37,21,0,0,0,3.8
16,40,8,1,0,0,3.8
16,41,12,0,0,0,3.8
22.2,42,15,1,0,0,3.8
16,42,11,1,0,0,3.8
16,42,8,0,0,0,3.8
16,45,19,1,0,0,3.8
16.6,43,16,0,0,0,3.8
16.7,44,23,1,0,1,3.8
32.1,47,26,1,0,0,3.9
12.9,36,14,0,0,0,3.9
36.5,54,18,1,0,1,3.9
17.2,35,16,0,0,0,3.9
4.2,29,18,0,0,1,3.9
16,42,8,1,0,0,3.9
22.1,29,26,1,0,0,3.9
16.5,43,17,0,0,0,3.9
17,46,14,0,0,1,3.9
24.5,50,15,0,0,1,3.9
16,40,10,1,0,0,3.9
9.7,42,8,1,0,0,3.9
28.8,35,15,1,0,1,3.9
16,35,18,1,0,0,3.9
16,43,16,0,0,0,4
12.5,51,13,1,0,0,4
16,42,15,0,0,0,4
16.8,46,8,0,0,0,4
16.5,48,15,1,0,0,4
37.2,45,20,1,0,1,4
18.7,60,13,1,0,0,4
34.8,28,4,1,0,0,4
19.8,56,17,1,0,1,4
16.3,35,23,1,0,0,4
29,27,12,1,0,0,4
16,43,21,1,0,0,4
16,40,10,0,0,0,4
22.9,29,21,0,0,0,4
12.4,55,7,0,1,0,4
24.8,56,11,1,0,0,4
28.5,44,23,1,0,0,4
15.4,45,24,0,0,0,4.1
15.7,32,13,1,0,0,4.1
12.4,57,9,0,0,0,4.1
20.9,33,21,1,0,0,4.1
39,61,16,1,0,0,4.1
16.6,49,26,1,0,1,4.1
11.8,37,10,0,0,0,4.1
31.5,30,16,0,0,1,4.1
7.4,25,18,1,0,1,4.1
5.3,34,9,1,0,0,4.1
25.9,43,24,1,0,0,4.1
17.3,22,25,1,0,1,4.1
16.6,48,30,1,0,1,4.1
16.5,47,14,1,0,0,4.1
14.3,26,20,1,0,0,4.1
16,46,17,1,0,0,4.1
16,45,15,1,0,0,4.1
20.6,38,21,1,0,0,4.1
12.6,33,17,1,0,0,4.1
16,40,10,1,0,0,4.1
12.1,43,4,1,0,0,4.2
12,30,13,0,0,0,4.2
16.6,52,15,1,1,0,4.2
11.6,61,7,1,0,0,4.2
12.5,57,11,1,0,0,4.2
;
run;
proc print data=fuelc;
run;

proc univariate data=fuelc normal plot;
var distance speed temp_outside gas_type rain sun consume;
run;

data outliers;
set fuelc;
if distance < 1 then delete;
if distance > 29.8 then delete;
run;
proc print data=outliers;
run;

proc surveyselect data=outliers
samprate=0.8
out=sample1
outall method=srs;
run;

proc univariate data=outliers normal plot;
var distance speed temp_outside gas_type rain sun consume;
run;

data train;
set sample1;
if(Selected=1) then output;
run;
proc print data=train;
run;

data test;
set sample1;
if(Selected=0) then output;
run;
proc print data=test;
run;

proc reg data=train;
model consume = distance speed temp_outside gas_type rain sun / tol vif collin;
run;

proc reg data=train;
model consume = distance speed temp_outside rain sun / tol vif collin;
run;

proc reg data=train;
model consume = distance speed temp_outside rain / tol vif collin;
plot r.*p.;
run;

data testing;
set test;
y_bar= (7.06682) + (-0.06723)*distance + (-0.01996)*speed + (-0.03845)*temp_outside + (0.58538)*rain;
predicted_err=((consume-y_bar)**2);
run;
proc print data=testing;
run; 

proc means data=testing Mean;
var predicted_err;
run;

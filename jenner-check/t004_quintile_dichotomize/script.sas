/* Adapted from "Table S7.sas" (GuoqiYu2023/Nature-Food-2024), the sensitivity analysis
   that dichotomizes each chemical biomarker at its 80th percentile before logistic
   regression.
   Original: LIBNAME ep 'C:\nus_project\...'; data chemical_diet_final_analysis;
             set ep.chemical_diet_final_analysis; run;
             %macro quint(indata,var,quintvar);
             proc univariate noprint data=&indata;
             var &var;
             output out=quintile pctlpts=20 40 60 80 pctlpre=pct; run;
             data _null_; set quintile;
             call symput('p1',pct20); call symput('p2',pct40);
             call symput('p3',pct60); call symput('p4',pct80); run;
             data &indata; set &indata;
             if &var=. then &quintvar=.;
             else if &var le &p1 then &quintvar=0;
             ... else &quintvar=1;
             run; %mend quint;
             %quint(chemical_diet_final_analysis,log_BetaHCH,log_BetaHCH_g);
             %quint(chemical_diet_final_analysis,log_HCB,log_HCB_g); ... (~90 calls, one
             per chemical) then a logistic regression per dichotomized outcome (omitted
             here as t003 already exercises the shared PROC REG pattern).

   This bundle keeps the %quint macro exactly as written -- PROC UNIVARIATE percentile
   extraction, CALL SYMPUT into macro variables, then a conditional DATA step recode --
   and applies it to 2 representative chemicals, which is the technique this script
   contributes that no other bundle in this set covers (percentile-driven macro-variable
   thresholding). Cohort LIBNAME replaced with synthetic data shaped like
   chemical_diet_final_analysis. */

options obs=100;

data chemical_diet_final_analysis;
  input subject log_HCB log_PCB153;
  datalines;
1001  0.6032  0.3257
1002  0.6211  1.0767
1003 -0.6931  0.7352
1004 -1.6766 -0.0408
1005 -0.0212 -0.5158
1006  0.5573 -0.0440
1007  0.3243  0.1115
1008  0.8679  0.5230
1009 -0.4479  0.6816
1010  0.2078  0.7396
1011  0.3584  1.1013
1012  0.5777  0.8767
1013 -0.5870  0.7424
1014 -0.1404 -0.8843
1015  0.5188  0.9155
1016 -0.3383 -1.0441
1017 -0.0040  0.3457
1018  0.7816  0.9083
1019 -0.4216 -0.2863
1020  0.6200  0.6455
1021  0.8198  0.7309
1022 -0.1244  0.7429
1023  0.4555  0.3954
1024  0.7636  0.8977
;
run;

%macro quint(indata,var,quintvar);
proc univariate noprint data=&indata;
var &var;
output out=quintile pctlpts=20 40 60 80 pctlpre=pct; run;
data _null_;
set quintile;
call symput('p1',pct20) ;
call symput('p2',pct40) ;
call symput('p3',pct60) ;
call symput('p4',pct80) ;
run;

data &indata;
set &indata;
if &var =. then    &quintvar = .;
else if &var le &p1 then &quintvar=0;
else if &var le &p2 then &quintvar=0;
else if &var le &p3 then &quintvar=0;
else if &var le &p4 then &quintvar=0;
else &quintvar=1;
run;
%mend quint;

%quint(chemical_diet_final_analysis,log_HCB,log_HCB_g);
%quint(chemical_diet_final_analysis,log_PCB153,log_PCB153_g);

proc freq data=chemical_diet_final_analysis;
table log_HCB_g log_PCB153_g;
run;

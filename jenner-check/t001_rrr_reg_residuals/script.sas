/* Adapted from RRR.sas (GuoqiYu2023/Nature-Food-2024).
   Original: LIBNAME ep 'C:\nus_project\...'; data chemical_diet_final_analysis;
             set ep.chemical_diet_final_analysis; run;
             %macro RunReg(y); proc reg ...; model &y=momage energy PA_Tot_v0 ...;
             output out=&y residual=phat; run; %mend;
             %RunReg(log_BetaHCH); %RunReg(log_GammaHCH); ... (~90 calls total, one per
             chemical biomarker, then per-chemical rename/keep/merge into one RESIDUAL table).

   This bundle keeps the %RunReg macro and PROC REG model exactly as the authors wrote it,
   and keeps the same rename/keep/merge pattern that follows the regression loop. The
   %RunReg(...) call list is reduced from ~90 chemicals to 4 (one representative analyte
   per chemical class the paper studies: an organochlorine pesticide, a PBDE flame
   retardant, a PCB congener, and a metal), so the run stays small while still exercising
   the covariate-adjustment technique on every class of exposure biomarker in the study.
   The cohort's proprietary LIBNAME is replaced with a small synthetic DATA step shaped
   like chemical_diet_final_analysis (no cohort data leaves the original study). */

options obs=100;

data chemical_diet_final_analysis;
  input subject momage energy PA_Tot_v0 momrace1 momrace2 momrace3
        momBMI_group1 momBMI_group2 momedu1 momedu2
        income_groupnew1 income_groupnew2 income_groupnew3 parity
        Cotinine_group1 Cotinine_group2
        log_HCB log_BDE47 log_PCB153 log_As;
  datalines;
1001 32.8 1435.0 1.38 0 1 0 1 0 0 1 1 0 0 0 0 1  0.6032  1.2991  0.3257 -1.0263
1002 37.4 2462.3 0.80 0 0 1 0 1 1 0 0 1 0 1 1 0  0.6211  1.0726  1.0767 -0.0679
1003 36.6 2265.9 4.31 0 1 0 0 0 1 0 1 0 0 1 1 0 -0.6931  0.7462  0.7352  0.3924
1004 21.4 2289.0 2.67 0 1 0 1 0 0 1 0 0 0 1 0 1 -1.6766  0.6575 -0.0408  1.3002
1005 37.5 1840.5 3.28 0 0 1 0 0 1 0 0 1 0 1 0 0 -0.0212  1.6090 -0.5158  0.6452
1006 37.2 1614.0 0.80 0 0 1 0 0 0 1 0 0 1 0 0 1  0.5573  1.0736 -0.0440 -1.6096
1007 28.7 2035.2 4.77 1 0 0 0 0 1 0 1 0 0 1 0 1  0.3243 -0.6675  0.1115  1.2518
1008 37.6 2564.3 1.54 0 1 0 1 0 0 0 1 0 0 1 0 1  0.8679  0.2255  0.5230  1.3753
1009 38.6 2457.4 3.45 1 0 0 0 1 0 0 0 0 1 1 0 1 -0.4479 -0.1875  0.6816  1.1690
1010 37.2 1499.2 1.19 0 0 1 1 0 0 0 0 1 1 1 1 0  0.2078  1.3326  0.7396 -1.6555
1011 28.1 1875.0 4.31 0 1 0 1 0 0 0 0 0 0 0 1 0  0.3584 -0.3038  1.1013  1.3915
1012 38.5 2588.2 0.83 0 0 1 0 1 0 0 0 0 0 0 0 0  0.5777  1.3342  0.8767 -0.2967
1013 23.8 1704.8 0.29 0 0 0 0 0 1 0 1 0 0 0 0 1 -0.5870  1.1594  0.7424 -1.5804
1014 37.8 1744.7 2.97 0 0 0 0 1 0 0 0 0 1 1 0 0 -0.1404  1.3592 -0.8843  1.4946
1015 39.9 1502.6 1.07 1 0 0 1 0 1 0 0 1 0 0 1 0  0.5188 -0.6070  0.9155  0.3219
1016 38.8 1588.0 0.58 0 0 0 0 0 0 0 1 0 0 1 1 0 -0.3383  1.5254 -1.0441  0.9027
1017 20.9 1867.0 0.65 1 0 0 1 0 0 0 0 0 0 0 0 1 -0.0040  1.0973  0.3457 -0.7237
1018 38.7 2761.1 0.20 1 0 0 1 0 0 0 0 1 0 1 0 1  0.7816  1.5898  0.9083 -1.9132
1019 34.7 1865.1 4.65 0 1 0 0 1 0 0 1 0 0 0 0 0 -0.4216 -0.4845 -0.2863  1.0252
1020 39.3 1790.8 3.21 0 0 1 0 0 0 0 0 1 0 0 0 0  0.6200  0.6534  0.6455 -0.6518
1021 31.5 1756.6 3.54 1 0 0 0 0 0 0 1 0 0 1 0 1  0.8198  1.0268  0.7309  0.4402
1022 31.1 1668.6 3.32 0 0 1 0 0 0 0 1 0 0 1 0 1 -0.1244  0.9155  0.7429  0.7781
1023 39.2 2430.3 3.29 1 0 0 0 0 0 0 0 1 0 0 0 0  0.4555  1.3783  0.3954  0.0148
1024 34.4 1937.6 2.00 0 1 0 0 0 0 0 1 0 0 1 0 1  0.7636  0.9416  0.8977  1.4576
;
run;

%macro RunReg(y);
proc reg data=chemical_diet_final_analysis;
model &y=momage energy PA_Tot_v0 momrace1 momrace2 momrace3 momBMI_group1 momBMI_group2 momedu1 momedu2 income_groupnew1 income_groupnew2 income_groupnew3 parity Cotinine_group1 Cotinine_group2;
output out=&y residual=phat;
run;
%mend;

%RunReg(log_HCB);
%RunReg(log_BDE47);
%RunReg(log_PCB153);
%RunReg(log_As);

data log_HCB;set log_HCB;rename phat=log_HCB_res;label Residual=_res;run;
data log_BDE47;set log_BDE47;rename phat=log_BDE47_res;label Residual=_res;run;
data log_PCB153;set log_PCB153;rename phat=log_PCB153_res;label Residual=_res;run;
data log_As;set log_As;rename phat=log_As_res;label Residual=_res;run;

data log_HCB;set log_HCB;keep subject log_HCB_res;run;
data log_BDE47;set log_BDE47;keep subject log_BDE47_res;run;
data log_PCB153;set log_PCB153;keep subject log_PCB153_res;run;
data log_As;set log_As;keep subject log_As_res;run;

proc sort data=log_HCB; by subject; run;
proc sort data=log_BDE47; by subject; run;
proc sort data=log_PCB153; by subject; run;
proc sort data=log_As; by subject; run;

data RESIDUAL;
merge log_HCB log_BDE47 log_PCB153 log_As;
by subject;
run;

proc print data=RESIDUAL noobs;
run;

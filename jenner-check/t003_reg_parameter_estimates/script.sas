/* Adapted from "Source results for Figure 1a and Table S4.sas" (GuoqiYu2023/Nature-Food-2024),
   the paper's main-results regression (Table 3 in the manuscript).
   Original: LIBNAME ep 'C:\nus_project\...'; data chemical_diet_final_analysis;
             set ep.chemical_diet_final_analysis; run;
             %macro RunReg(y,x);
             PROC reg data=chemical_diet_final_analysis;
             ods output ParameterEstimates=adjust_TEI&y;
             model &y=&x energy momage PA_Tot_v0 momrace1 momrace2 momrace3
                        momBMI_group1 momBMI_group2 momedu1 momedu2
                        income_groupnew1 income_groupnew2 income_groupnew3 parity
                        Cotinine_group1 Cotinine_group2/TOL VIF COLLIN DW INFLUENCE;
             run;
             %mend;
             %RunReg(log_BetaHCH,aMed_noalc); %RunReg(log_GammaHCH,aMed_noalc); ... (~90 calls,
             one per chemical outcome, all regressed on the same dietary-pattern-score
             exposure aMed_noalc plus the same covariate block).

   This bundle keeps the %RunReg macro, the exact model statement (including the
   TOL VIF COLLIN DW INFLUENCE diagnostics the authors requested), and the ODS OUTPUT
   capture of ParameterEstimates, reduced from ~90 chemical outcomes to 2 representative
   ones. The same macro is reused verbatim for Table S5/S6 and the race-stratified
   subgroup file in the original repo with only the model's right-hand side changed, so
   this is the core reusable analysis unit of the whole project. Cohort LIBNAME replaced
   with synthetic data shaped like chemical_diet_final_analysis. */

options obs=100;

data chemical_diet_final_analysis;
  input subject aMed_noalc energy momage PA_Tot_v0
        momrace1 momrace2 momrace3
        momBMI_group1 momBMI_group2 momedu1 momedu2
        income_groupnew1 income_groupnew2 income_groupnew3 parity
        Cotinine_group1 Cotinine_group2
        log_HCB log_PCB153;
  datalines;
1001 4.5 1435.0 32.8 1.38 0 1 0 1 0 0 1 1 0 0 0 0 1  0.6032  0.3257
1002 6.5 2462.3 37.4 0.80 0 0 1 0 1 1 0 0 1 0 1 1 0  0.6211  1.0767
1003 6.7 2265.9 36.6 4.31 0 1 0 0 0 1 0 1 0 0 1 1 0 -0.6931  0.7352
1004 1.8 2289.0 21.4 2.67 0 1 0 1 0 0 1 0 0 0 1 0 1 -1.6766 -0.0408
1005 4.7 1840.5 37.5 3.28 0 0 1 0 0 1 0 0 1 0 1 0 0 -0.0212 -0.5158
1006 5.8 1614.0 37.2 0.80 0 0 1 0 0 0 1 0 0 1 0 0 1  0.5573 -0.0440
1007 6.2 2035.2 28.7 4.77 1 0 0 0 0 1 0 1 0 0 1 0 1  0.3243  0.1115
1008 5.3 2564.3 37.6 1.54 0 1 0 1 0 0 0 1 0 0 1 0 1  0.8679  0.5230
1009 1.8 2457.4 38.6 3.45 1 0 0 0 1 0 0 0 0 1 1 0 1 -0.4479  0.6816
1010 3.4 1499.2 37.2 1.19 0 0 1 1 0 0 0 0 1 1 1 1 0  0.2078  0.7396
1011 6.9 1875.0 28.1 4.31 0 1 0 1 0 0 0 0 0 0 0 1 0  0.3584  1.1013
1012 2.3 2588.2 38.5 0.83 0 0 1 0 1 0 0 0 0 0 0 0 0  0.5777  0.8767
1013 0.6 1704.8 23.8 0.29 0 0 0 0 0 1 0 1 0 0 0 0 1 -0.5870  0.7424
1014 2.4 1744.7 37.8 2.97 0 0 0 0 1 0 0 0 0 1 1 0 0 -0.1404 -0.8843
1015 7.9 1502.6 39.9 1.07 1 0 0 1 0 1 0 0 1 0 0 1 0  0.5188  0.9155
1016 4.0 1588.0 38.8 0.58 0 0 0 0 0 0 0 1 0 0 1 1 0 -0.3383 -1.0441
1017 0.3 1867.0 20.9 0.65 1 0 0 1 0 0 0 0 0 0 0 0 1 -0.0040  0.3457
1018 7.4 2761.1 38.7 0.20 1 0 0 1 0 0 0 0 1 0 1 0 1  0.7816  0.9083
1019 6.4 1865.1 34.7 4.65 0 1 0 0 1 0 0 1 0 0 0 0 0 -0.4216 -0.2863
1020 3.5 1790.8 39.3 3.21 0 0 1 0 0 0 0 0 1 0 0 0 0  0.6200  0.6455
1021 1.0 1756.6 31.5 3.54 1 0 0 0 0 0 0 1 0 0 1 0 1  0.8198  0.7309
1022 4.9 1668.6 31.1 3.32 0 0 1 0 0 0 0 1 0 0 1 0 1 -0.1244  0.7429
1023 7.9 2430.3 39.2 3.29 1 0 0 0 0 0 0 0 1 0 0 0 0  0.4555  0.3954
1024 2.0 1937.6 34.4 2.00 0 1 0 0 0 0 0 1 0 0 1 0 1  0.7636  0.8977
;
run;

%macro RunReg(y,x);
PROC reg data=chemical_diet_final_analysis;
ods output ParameterEstimates=adjust_TEI&y;
model &y=&x energy momage PA_Tot_v0 momrace1 momrace2 momrace3 momBMI_group1 momBMI_group2 momedu1 momedu2 income_groupnew1 income_groupnew2 income_groupnew3 parity Cotinine_group1 Cotinine_group2/TOL VIF COLLIN DW INFLUENCE;
run;
%mend;

%RunReg(log_HCB,aMed_noalc);
%RunReg(log_PCB153,aMed_noalc);

proc print data=adjust_TEIlog_HCB noobs;
run;
proc print data=adjust_TEIlog_PCB153 noobs;
run;

/* Adapted from "Table S8.sas" (GuoqiYu2023/Nature-Food-2024), the sensitivity analysis
   that adds geographical study site as a random intercept.
   Original: LIBNAME ep 'C:\nus_project\...'; data chemical_diet_final_analysis;
             set ep.chemical_diet_final_analysis; run;
             %macro RunReg(y, x);
               PROC GLIMMIX data=chemical_diet_final_analysis;
                 class SITE_ID_fm002 momrace momBMI_group momedu income_groupnew Cotinine_group;
                 model &y = &x energy momage PA_Tot_v0 momrace momBMI_group momedu
                            income_groupnew parity Cotinine_group/ solution ddfm=kr;
                 random intercept / subject=SITE_ID_fm002 type=un;
                 ods output ParameterEstimates=adjust_TEI&y;
               run;
             %mend;
             %RunReg(log_BetaHCH,aMed_noalc); %RunReg(log_GammaHCH,aMed_noalc); ... (~90
             calls, one per chemical outcome).

   This bundle keeps the %RunReg macro and the exact PROC GLIMMIX call -- CLASS block,
   the Kenward-Roger ddfm=kr option, and the random intercept by study site -- applied to
   2 representative chemical outcomes. This is the one mixed-model (site random-effects)
   technique in the repo; every other bundle here uses fixed-effects PROC REG or PROC
   UNIVARIATE, so this exercises a materially different code path. Cohort LIBNAME
   replaced with synthetic data shaped like chemical_diet_final_analysis, using
   non-continuous SITE_ID_fm002/momrace/momBMI_group/momedu/income_groupnew/Cotinine_group
   codes exactly as CLASS'd in the original. */

options obs=100;

data chemical_diet_final_analysis;
  input subject aMed_noalc energy momage PA_Tot_v0
        SITE_ID_fm002 momrace momBMI_group momedu income_groupnew parity Cotinine_group
        log_HCB log_PCB153;
  datalines;
1001 4.5 1435.0 32.8 1.38 2 1 0 0 1 0 1  0.6032  0.3257
1002 6.5 2462.3 37.4 0.80 1 3 1 1 0 1 0  0.6211  1.0767
1003 6.7 2265.9 36.6 4.31 1 1 2 0 1 1 0 -0.6931  0.7352
1004 1.8 2289.0 21.4 2.67 3 1 0 1 3 2 1 -1.6766 -0.0408
1005 4.7 1840.5 37.5 3.28 1 3 2 1 1 2 0 -0.0212 -0.5158
1006 5.8 1614.0 37.2 0.80 2 3 2 0 3 3 1  0.5573 -0.0440
1007 6.2 2035.2 28.7 4.77 3 2 2 0 0 2 1  0.3243  0.1115
1008 5.3 2564.3 37.6 1.54 2 0 0 2 0 0 1  0.8679  0.5230
1009 1.8 2457.4 38.6 3.45 2 2 1 2 2 3 1 -0.4479  0.6816
1010 3.4 1499.2 37.2 1.19 2 3 0 2 1 3 0  0.2078  0.7396
1011 6.9 1875.0 28.1 4.31 1 1 0 0 3 1 0  0.3584  1.1013
1012 2.3 2588.2 38.5 0.83 2 3 1 0 3 0 0  0.5777  0.8767
1013 0.6 1704.8 23.8 0.29 2 0 2 1 0 0 1 -0.5870  0.7424
1014 2.4 1744.7 37.8 2.97 3 0 1 2 2 2 0 -0.1404 -0.8843
1015 7.9 1502.6 39.9 1.07 2 2 0 1 0 1 0  0.5188  0.9155
1016 4.0 1588.0 38.8 0.58 3 0 2 2 1 2 1 -0.3383 -1.0441
1017 0.3 1867.0 20.9 0.65 1 2 0 2 3 3 1 -0.0040  0.3457
1018 7.4 2761.1 38.7 0.20 3 2 0 2 1 0 1  0.7816  0.9083
1019 6.4 1865.1 34.7 4.65 2 1 1 0 0 3 0 -0.4216 -0.2863
1020 3.5 1790.8 39.3 3.21 2 3 2 2 2 0 0  0.6200  0.6455
1021 1.0 1756.6 31.5 3.54 1 0 2 2 1 2 1  0.8198  0.7309
1022 4.9 1668.6 31.1 3.32 3 3 2 2 1 2 1 -0.1244  0.7429
1023 7.9 2430.3 39.2 3.29 3 2 2 2 2 0 0  0.4555  0.3954
1024 2.0 1937.6 34.4 2.00 1 1 2 2 0 2 1  0.7636  0.8977
;
run;

%macro RunReg(y, x);
  PROC GLIMMIX data=chemical_diet_final_analysis;
    class SITE_ID_fm002 momrace momBMI_group momedu income_groupnew Cotinine_group;
    model &y = &x energy momage PA_Tot_v0 momrace momBMI_group momedu income_groupnew parity Cotinine_group/ solution ddfm=kr;
    random intercept / subject=SITE_ID_fm002 type=un;
    ods output ParameterEstimates=adjust_TEI&y;
  run;
%mend;

%RunReg(log_HCB,aMed_noalc);
%RunReg(log_PCB153,aMed_noalc);

proc print data=adjust_TEIlog_HCB noobs;
run;
proc print data=adjust_TEIlog_PCB153 noobs;
run;

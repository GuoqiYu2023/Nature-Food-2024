/* Adapted from "Create restults for Table 1 and Table S3.sas" (GuoqiYu2023/Nature-Food-2024).
   Original: LIBNAME ep 'C:\nus_project\...'; data chemical_diet_final_analysis;
             set ep.chemical_diet_final_analysis;
             <lipid-adjust ~90 chemical biomarkers: X_adjusted = X_sqrt2 / TotalLipid * 100000>;
             run;
             proc sort ...; by amed_median; run;
             PROC MEANS MEAN MEDIAN STD QRANGE MAX MIN DATA=...; VAR X_adjusted--Y_adjusted ...;
             by amed_median; run;
             proc npar1way wilcoxon data=...; class amed_median; var ...; run;
             (repeated for ahei_median and dash_median dietary-pattern-score groups)

   This bundle keeps the authors' lipid-adjustment formula (X_adjusted = X_sqrt2 /
   TotalLipid * 100000) and the exact PROC MEANS / PROC NPAR1WAY WILCOXON comparison
   they run to build Table 1 and Table S3, reduced from ~90 chemicals to 3 representative
   analytes (one organochlorine pesticide, one PBDE, one PCB) and to the aMed dietary
   pattern's median-split group (amed_median), which is the same technique repeated for
   the AHEI and DASH scores in the original. The proprietary LIBNAME is replaced with a
   small synthetic DATA step shaped like chemical_diet_final_analysis. */

options obs=100;

data chemical_diet_final_analysis;
  input subject TotalLipid amed_median
        HCB_sqrt2 BDE47_sqrt2 PCB153_sqrt2;
  datalines;
1001 312.7 0 1.818 3.656 1.375
1002 337.1 0 1.851 2.913 2.925
1003 642.1 1 0.490 2.099 2.076
1004 522.8 1 0.177 1.920 0.950
1005 598.0 1 0.969 4.988 0.587
1006 511.6 1 1.736 2.916 0.947
1007 543.6 0 1.373 0.503 1.108
1008 626.4 1 2.372 1.243 1.677
1009 348.4 0 0.629 0.819 1.967
1010 623.0 0 1.221 3.781 2.085
1011 411.4 0 1.421 0.728 2.998
1012 300.9 0 1.772 3.787 2.393
1013 501.1 1 0.546 3.178 2.091
1014 586.5 0 0.859 3.883 0.403
1015 363.1 1 1.670 0.535 2.488
1016 384.3 0 0.703 4.587 0.342
1017 344.7 1 0.986 2.986 1.403
1018 653.7 0 2.175 4.893 2.470
1019 389.0 1 0.646 0.606 0.741
1020 371.4 1 1.849 1.912 1.897
1021 679.5 1 2.260 2.782 2.067
1022 633.5 0 0.873 2.488 2.092
1023 424.2 1 1.567 3.958 1.475
1024 370.4 1 2.136 2.554 2.444
;
run;

data chemical_diet_final_analysis;
set chemical_diet_final_analysis;
HCB_adjusted=HCB_sqrt2/TotalLipid*100000;
BDE47_adjusted=BDE47_sqrt2/TotalLipid*100000;
PCB153_adjusted=PCB153_sqrt2/TotalLipid*100000;
run;

proc sort data=chemical_diet_final_analysis out=chemical_diet_final_analysis;
by amed_median;
run;

PROC MEANS MEAN MEDIAN STD QRANGE MAX MIN DATA=chemical_diet_final_analysis;
VAR HCB_adjusted BDE47_adjusted PCB153_adjusted;
by amed_median;
RUN;

proc npar1way wilcoxon data=chemical_diet_final_analysis;
Class amed_median;
var HCB_adjusted BDE47_adjusted PCB153_adjusted;
run;

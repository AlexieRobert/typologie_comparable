options obs=100; /* cap input rows for the captured run */

/* stand-in for the Generation 2004 input tables (the real ones are survey microdata) */
libname baseentree "." ;
libname basesortie "." ;

data baseentree.g047seqcomp ;
  length ident $ 8 cal stat_emb stat_fin stat_07 stat_09 $ 2 idnc1-idnc3 $ 2 ;
  input ident $ nseq debut fin duree stat_emb $ stat_fin $ cal $ stat_07 $ stat_09 $ idnc idnc1 $ idnc2 $ idnc3 $ ep25_0407 $ ep25_0709 $ ep25_0911 $ ;
  datalines ;
B0000001 1 1 20 20 01 03 01 .  .  . .  .  .  . . .
B0000001 2 21 60 40 02 01 02 03 .  1 45 .  .  . . .
B0000001 3 61 98 38 01 04 01 03 04 2 70 85 .  . . .
B0000002 1 1 30 30 03 03 02 .  .  . .  .  .  . . .
B0000003 1 1 50 50 01 02 01 03 .  2 .  30 45 . . .
;
run ;

data baseentree.g047indcomp ;
  length ident $ 8 mois1-mois98 $ 4 ;
  array mois(98) mois1-mois98 ;
  input ident $ emp1 emp2 other $ ;
  do i = 1 to 98 ;
    if i >= emp1 and i <= emp2 then mois(i) = "01" ;
    else mois(i) = other ;
  end ;
  drop i emp1 emp2 other ;
  datalines ;
B0000001 1 98 05
B0000002 1 30 07
B0000003 1 50 09
;
run ;

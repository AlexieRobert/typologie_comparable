options obs=100; /* cap input rows for the captured run */

/* stand-in for the Generation 2010 input tables (the real ones are survey microdata) */
libname baseentree "." ;
libname basesortie "." ;

data baseentree.g107seqcomp ;
  length ident $ 8 cal stat_emb stat_fin stat_13 stat_15 $ 2 ;
  input ident $ nseq debut fin duree stat_emb $ stat_fin $ cal $ stat_13 $ stat_15 $ idnc_13 idnc_15 idnc_17 ;
  datalines ;
A0000001 1 1 20 20 01 03 01 .  .  .  .  .
A0000001 2 21 60 40 02 01 02 .  .  40 .  .
A0000001 3 61 98 38 01 02 01 03 04 70 80 90
A0000002 1 1 30 30 03 03 02 .  .  .  .  .
A0000003 1 1 10 10 01 01 03 .  .  .  .  .
A0000003 2 11 50 40 02 04 01 03 .  25 45 .
A0000003 3 60 98 39 01 01 20 .  .  .  .  .
;
run ;

data baseentree.g107indcomp ;
  length ident $ 8 mois1-mois98 $ 4 ;
  array mois(98) mois1-mois98 ;
  input ident $ emp1 emp2 other $ ;
  do i = 1 to 98 ;
    if i >= emp1 and i <= emp2 then mois(i) = "01" ;
    else mois(i) = other ;
  end ;
  drop i emp1 emp2 other ;
  datalines ;
A0000001 1 98 05
A0000002 1 30 05
A0000003 1 50 09
N0000386 1 10 07
;
run ;

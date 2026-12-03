options obs=100; /* cap input rows for the captured run */

/* stand-in for the classified Generation 2010 table: 8 classes, 98 monthly situations cr1-cr98 */
libname basesortie "." ;

data basesortie.laclassifg10 ;
  length ident $ 8 gener $ 2 ;
  array cr(98) cr1-cr98 ;
  gener = "10" ;
  do n = 1 to 40 ;
    ident = cats("C", put(n, z7.)) ;
    class8 = mod(n, 8) + 1 ;
    class1 = 1 ;
    pondefcomp7 = 50 + mod(n * 7, 31) ;
    do i = 1 to 98 ;
      if i <= 6 then cr(i) = 0 ;
      else if class8 in (1, 3) then cr(i) = 1 ;
      else if class8 = 2 then cr(i) = 2 ;
      else if class8 = 4 then cr(i) = 4 ;
      else if class8 in (6, 7) then cr(i) = 3 ;
      else cr(i) = 5 ;
    end ;
    output ;
  end ;
  drop n i ;
run ;

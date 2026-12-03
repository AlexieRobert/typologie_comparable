proc format; 
value sit1b_f
0 = "form ini"
1 = "EDI"
2 = "EDD"
3 = "Form Repetu"
4 = "chomdu"
5 = "inact"
;
run ;

/* Macro pour créer les chronogrammes */
%macro chrono(base,N) ;                                                                                                                        
                                                                                                                                               
data finalsur&N; set _null_;run;                                                                                                               
                                                                                                                                               
%do j=1 %to &N ;                                                                                                                               
data extrait&j ; set &base (where=((class&N = &j))) ;                                                                                          
run ;                                                                                                                                          
                                                                                                                                               
data fusion&j ; set _null_ ; run ;                                                                                                             
data fusion&j ; situ=0;                                                                                                                        
run ;                                                                                                                                          
                                                                                                                                               
%do i=1 %to 98 ;                                                                                                                               
proc freq data = extrait&j ;                                                                                                                   
tables cr&i / missing list nofreq nocum out=out&i ;                                                                                            
weight pondefcomp7;                                                                                                                                 
title " ensemble" ;                                                                                                                            
                                                                                                                                               
data t&i ;                                                                                                                                     
set out&i (keep = cr&i percent) ;                                                                                                              
rename  percent = mois&i                                                                                                                       
        cr&i = situ ;                                                                                                                  
run;                                                                                                                                           
                                                                                                                                               
data fusion&j ;                                                                                                                                
merge fusion&j t&i; by situ;                                                                                                                   
format situ sit1b_f.;                                                                                                                           
run;                                                                                                                                           
%end ;                                                                                                                                         
                                                                                                                                               
data classe&j.sur&N ;                                                                                                                          
length situation $20 ;                                                                                                                         
set fusion&j ;                                                                                                                                 
situation=compress('CL')!!compress(&j.)!!put(situ,sit1b_f.);                                                                                    
drop situ;                                                                                                                                     
run ;                                                                                                                                          
%end ;                                                                                                                                         
                                                                                                                                               
%do p=1 %to &N ;                                                                                                                               
data finalsur&N ; set finalsur&N classe&p.sur&N ; run ;                                                                                        
%end ;                                                                                                                                         
                                                                                                                                               
%mend ;  

/* chronogramme sur l ensemble de la population (class1=1) */
%chrono(basesortie.laclassifg10,1) ;

/* housekeeping: clear the many small WORK tables the macro leaves behind */
proc datasets lib=work kill nolist; run; quit;

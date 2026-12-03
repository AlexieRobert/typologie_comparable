data preparation04 
			(keep = ident nseq statcal dad daf durcal  datchgt1 datchgt2 
					idnc idnc1 idnc2 idnc3 vectidnc check st_inter) ;
set baseentree.G047SEQCOMP
			(keep =  ident nseq debut fin duree stat_emb stat_fin 
					ep25_0407 ep25_0709 ep25_0911 cal stat_07 stat_09
					idnc1 idnc2 idnc3 idnc) ;

length statcal st_inter $ 2 vectidnc $ 3 dad daf durcal datchgt1 datchgt2 3. ; 


if (cal ="20") then stat_emb = '16' ;
if (cal ="20") then stat_fin = '16' ;

vectidnc = compress((idnc1 ne '')!!(idnc2 ne '')!!(idnc3 ne '')) ;

datchgt1 = . ;
datchgt2 = . ;
st_inter = '00' ;

if idnc = 2 and idnc1 ne . then do ;  datchgt1 = idnc1 ; datchgt2 = max(1*idnc2,1*idnc3) ; 
									   st_inter = stat_07 ; end ;
if idnc = 2 and idnc1 = . then do ; datchgt1 = idnc2 ; datchgt2 = idnc3 ; 
										st_inter = stat_09 ; end ;
if idnc = 1 then datchgt1 = max(1*idnc1,1*idnc2,1*idnc3) ; 

/****************************************************************************/

if idnc = 2 then do ; 

	dad=debut;
	daf=datchgt1 - 1 ;
	statcal=put(input(stat_emb,2.),z2.) ; 
	durcal = daf - dad + 1 ; 
	output ;

	dad=datchgt1 ;
	daf=datchgt2 - 1  ;
	statcal=put(input(st_inter,2.),z2.) ;
	durcal = daf - dad + 1 ; 
	output ;

	dad=datchgt2 ;
	daf=fin  ;
	statcal=put(input(stat_fin,2.),z2.) ;
	durcal = daf - dad + 1 ; 
	output ;
end ;

if idnc = 1 then do ; 

	dad=debut;
	daf=datchgt1 - 1 ;
	statcal=put(input(stat_emb,2.),z2.) ; 
	durcal = daf - dad + 1 ; 
	output ;

	dad=datchgt1 ;
	daf=fin  ;
	statcal=put(input(stat_fin,2.),z2.) ;
	durcal = daf - dad + 1 ; 
	output ;

end ;

if idnc = . then do ;

	dad=debut ;
	daf=fin ;
	statcal=put(input(stat_fin,2.),z2.) ;
	durcal = daf - dad + 1 ; 
	output ;
end ;
run ;
/* Pour information : on passe de 36500 à 41400 séquences d'emplois en scindant celles contenant un ou deux changements de contrat */

/* Complétion du calendrier avec les situations d'emploi */
proc sort data=preparation04 ; by ident dad ; run ;
data calcontrat04 (keep=ident m1-m98 mm1-mm98);
set preparation04 ;
by ident dad ;

length m1-m98 $2 ;
array m(98) m1-m98 ;
array mm(98) mm1-mm98 ;

retain m1-m98 mm1-mm98 ; 

if first.ident then do ;
        do i=1 to 98 ;
        m(i)="" ; 
        end ;
end ;

do i=dad to daf ; 
      m(i)=statcal ;
	    if m(i) in ('01','03','04')                            then mm(i) = 1 ; /*EDI*/                                    
        if m(i) not in ('01','03','04','06', '08','')          then mm(i) = 2 ; /*EDD hors alternance */  
        if m(i) in ('06')                                      then mm(i) = 3 ; /*Apprentissage*/                                  
        if m(i) in ('08')                                      then mm(i) = 4 ; /*Contrat Pro*/ 
end ; 
if last.ident then output ; 
run ;

proc sort data=calcontrat04 ; by ident ;
 
data ind04_7 ; set baseentree.G047indcomp ; run ;                                                                                                
proc sort data=ind04_7 ; by ident ; run ;

/* Complétion du calendrier avec les situations autre que de l'emploi */
data ind04_chr ; merge ind04_7 (in=a) calcontrat04 (in=b) ; by ident ; if a ; run ;
 
data calendar04_7 ;                                                                                                                                
set ind04_chr ;
 
length default = 3 ;                                                                                                              
                                                                                                                                               
array c(98) c1-c98 ;
array m(*) m1-m98 ;                                                                                                                   
array mois(*) mois1-mois98 ;                                                                                                                   
array mm(*) mm1-mm98 ;                                                                                                                         
                                                                                                                                               
do i = 1 to 98 ;       

		c(i)=0 ;
		if mm(i) ne . then c(i)=mm(i) ;                                                                                                                                           
				if substr(mois(i),1,2) in ('05','06','11','12','21') 	then c(i) = 7 ; /*chômage ou vacances*/         
       		    if substr(mois(i),1,2) in ('07','08','13','14')		    then c(i) = 8 ; /*inactivité*/                  
        		if substr(mois(i),1,2) in ('09','10','15','16')         then c(i) = 6 ; /*formations */   
        		if substr(mois(i),1,2) in ('17','18')                   then c(i) = 5 ; /*reprises d'etudes */    
end ;                                                                                                                                           
                                                                                                                                       
drop i tape ;
gener="04" ; 
identif="04"!!ident ;                                                                                                                                      
run ;                                                                                                                                          

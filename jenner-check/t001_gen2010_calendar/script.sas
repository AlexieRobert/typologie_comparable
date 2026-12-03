data emplois10 ; set baseentree.g107seqcomp; run ;

/* Division des séquences si il y a eu des changements de contrats au cours de la séquence */
data preparation10 ; 
            
set emplois10
            (keep =  IDENT NSEQ debut fin  duree stat_emb stat_fin
                    cal stat_13 stat_15 idnc_13 idnc_15 idnc_17 ) ;

length statcal st_inter $ 2 dad daf durcal datchgt1 datchgt2 datchgt3 3. ;

/* IDNC est la date de changement en cours de séquence. idnc_13: si changement (DANS UNE MEME SEQUENCE) a eu lieu
pendant l'enquête à 3 ans. idnc_15: changement a eu lieu pendant la 2e vague. idnc_17 idem.
idnc peut être vide quand il n'y a eu aucun changement, dans ce cas pas de division de séquence.
Une séquence peut être au maximum divisée en trois.
Dans le cas le plus compliqué on prend stat_15 quand on n'a pas stat_fin. */


if (cal ="20") then stat_emb = '16' ;
if (cal ="20") then stat_fin = '16' ;

idnct = (idnc_13 ne .)+(idnc_15 ne .)+(idnc_17 ne .) ;

debut=1*debut ;
fin=1*fin ;
checktime=fin-debut+1 ;

datchgt1 = . ;
datchgt2 = . ;
datchgt3 = . ;
st_inter = '00' ;

if idnct = 3 then do ;  datchgt1 = idnc_13 ; datchgt2 = idnc_15 ;  datchgt3 = idnc_17 ; st_inter1 = stat_13 ; st_inter2 = stat_15 ; end ;
if idnct = 2 and idnc_13 ne . and idnc_15 ne . then do ;  datchgt1 = idnc_13 ; datchgt2 = idnc_15 ;  st_inter1 = stat_13 ; end ;
if idnct = 2 and idnc_15 ne . and idnc_17 ne . then do ;  datchgt1 = idnc_15 ; datchgt2 = idnc_17 ;  st_inter1 = stat_15 ; end ;
if idnct = 2 and idnc_13 ne . and idnc_17 ne . then do ;  datchgt1 = idnc_13 ; datchgt2 = idnc_17 ;  st_inter1 = stat_15 ; end ;
if idnct = 1 then datchgt1 = max(1*idnc_13,1*idnc_15,1*idnc_17) ;

if datchgt1<=debut then datchgt1=debut+1 ;

if idnct = 3 then do ;

    dad=debut;
    daf=datchgt1 - 1 ;
    statcal=put(input(stat_emb,2.),z2.) ;
    durcal = daf - dad + 1 ;
    output ;

    dad=datchgt1 ;
    daf=datchgt2 - 1  ;
    statcal=put(input(st_inter1,2.),z2.) ;
    durcal = daf - dad + 1 ;
    output ;

	dad=datchgt2 ;
    daf=datchgt3 - 1  ;
    statcal=put(input(st_inter2,2.),z2.) ;
    durcal = daf - dad + 1 ;
    output ;

    dad=datchgt3 ;
    daf=fin  ;
    statcal=put(input(stat_fin,2.),z2.) ;
    durcal = daf - dad + 1 ;
    output ;

end ;

if idnct = 2 then do ;

    dad=debut;
    daf=datchgt1 - 1 ;
    statcal=put(input(stat_emb,2.),z2.) ;
    durcal = daf - dad + 1 ;
    output ;

    dad=datchgt1 ;
    daf=datchgt2 - 1  ;
    statcal=put(input(st_inter1,2.),z2.) ;
    durcal = daf - dad + 1 ;
    output ;

    dad=datchgt2 ;
    daf=fin  ;
    statcal=put(input(stat_fin,2.),z2.) ;
    durcal = daf - dad + 1 ;
    output ;

end ;


if idnct = 1 then do ;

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


if idnct = 0 then do ;

    dad=debut ;
    daf=fin ;
    statcal=put(input(stat_fin,2.),z2.) ;
    durcal = daf - dad + 1 ;
    output ;

end ;
run ;

/* vérification au cas où : */
data preparation10 ; set preparation10 ;
if durcal<=0 then delete ;
run ;

/* Complétion du calendrier avec les situations d'emploi */
proc sort data=preparation10 ; by ident dad ; run ;

data calcontrat10 (keep=ident mm1-mm98 m1-m98) ;
set preparation10 ;
by ident dad ;

length m1-m98 $2 mm1-mm98 3. ;

array m(98) m1-m98 ;
array mm(98) mm1-mm98 ;                                                                                                                         

retain m1-m98 mm1-mm98 ;

if first.ident then do ;
        do i=1 to 98 ;
        m(i)="" ; mm(i) = . ;
        end ;
end ;

do i=dad to daf ;

      	m(i)=statcal ;

        if m(i) in ('01','03','04')                            then mm(i) = 1 ; /*EDI*/                                    
        if m(i) not in ('01','03','04','06', '08','')          then mm(i) = 2 ; /*EDD hors alternance*/  
        if m(i) in ('06')                                      then mm(i) = 3 ; /*Apprentissage*/                                  
        if m(i) in ('08')                                      then mm(i) = 4 ; /*Contrat Pro*/ 
end ;
                                                                                                                                               
drop i  ;   
if last.ident then output ;
run ;

/* Complétion du calendrier avec les situations autre que de l'emploi */
proc sort data=calcontrat10 ; by ident ; run ;
proc sort data=baseentree.g107indcomp ; by ident ; run ;

data /*basesortie.*/calendar10_7 ; 
merge baseentree.g107indcomp (in=a) calcontrat10 ; by ident ; if a ;

length c1-c98 3. ;

array c(98) c1-c98 ;
array m(98) m1-m98 ;
array mm(98) mm1-mm98 ; 
array mois(98) mois1-mois98 ;

do i=1 to 98 ;
c(i)=0 ;
if mm(i) ne . then c(i)=mm(i) ;
if substr(mois(i),1,2) in ('05','06','11','12','21')                  then c(i) = 7 ; /*chomage ou vacances*/         
if substr(mois(i),1,2) in ('07','08','13','14')                       then c(i) = 8 ; /*inactivité*/         
if substr(mois(i),1,2) in ('09','10','15','16')                       then c(i) = 6 ; /*formations */   
if substr(mois(i),1,2) in ('17','18')                                 then c(i) = 5 ; /*repr etudes */   
end ;

if ident in ("N0000386") then delete ;
gener="10" ;
identif="10"!!ident ;
run ;

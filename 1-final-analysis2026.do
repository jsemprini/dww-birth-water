clear all

import delimited "dww-analyticdata.csv""

order year month date fips bw dgestat conception

drop geste msa mrcityfips cntyres

gen conception_date = date(conception, "YMD") // Replace "YMD" with the appropriate format of your date variable

gen con_month = month(conception_date)
gen con_year = year(conception_date)


gen dww=0
replace dww=1 if fips==19153 & (con_year==1992 & con_month>=3 & con_month<=7) & restatus==1
replace dww=1 if fips==19153 & (con_year==1995 & con_month>=3 & con_month<=7)  & restatus==1
replace dww=1 if fips==19153 & (con_year==1998 & con_month>=3 & con_month<=7)  & restatus==1
replace dww=1 if fips==19153 & (con_year==1999 & con_month>=3 & con_month<=7)  & restatus==1
replace dww=1 if fips==19153 & (con_year==2001 & con_month>=3 & con_month<=7)  & restatus==1
replace dww=1 if fips==19153 & (con_year==2002 & con_month>=3 & con_month<=7)  & restatus==1
replace dww=1 if fips==19153 & (con_year==2003 & con_month>=3 & con_month<=7)  & restatus==1

drop if fips==19999 

***prep outcomes***
replace bw=. if bw==9999
drop if bw==.

gen lbw=0 if bw!=.
replace lbw=1 if bw<2500

tab dgestat
drop if dgestat==99
gen ptb=0
replace ptb=1 if dgestat<37

drop if bw<500
drop if dgest<=20


**prep control variables**
foreach x in alcohol birth_attend cigarettes csex dmeth_rec dplural drinks fage11 frace lbo_rec mar meduc mrace origf origm previs_rec priordead priorlive priorterm rectype restatus tbo_rec tobuse wtgain_rec{
	tab `x', missing
}

gen alc_preg=0
replace alc_preg=1 if alcohol==1

gen ba=0
replace ba=1 if birth_attend==1

gen smoke=1
replace smoke=0 if cigarettes==0

gen male=0
replace male=1 if csex=="1.0" | csex=="M"

gen delivery=0
replace delivery=1 if dmeth_rec==1 | dmeth_rec==2

gen plurality=0
replace plurality=1 if dplural==1

drop drinks

gen known_fage=0 
replace known_fage=1 if fage11<11

gen father_w=0
replace father_w=1 if frace==1

gen m_lowedu=0
replace m_lowedu=1 if meduc<12

gen m_hs=0
replace m_hs=1 if meduc==12

gen m_some=0
replace m_some=1 if meduc>12 & meduc<16

gen m_college=0
replace m_college=1 if meduc>=16 & meduc<99

gen mother_w=0
replace mother_w=1 if mrace==1

gen prior_death=0
replace prior_death=1 if priordead>0 & priordead<99

gen prior_alive=0
replace prior_alive=1 if priorlive>0 & priorlive<99

gen prior_ptb=0
replace prior_ptb=1 if priorterm>0 & priorterm<99

global controls mar tbo_rec wtgain_rec alc_preg ba smoke male delivery plurality known_fage father_w m_lowedu m_hs m_college mother_w prior_death prior_alive prior_ptb

estimates clear 

gen vlbw=0
replace vlbw=1 if bw<1500

drop lbw
gen lbw=0
replace lbw=1 if vlbw==0 & bw<2500

gen nbw=0
replace nbw=1 if bw>=2500 & bw<=4000

gen hbw=0
replace hbw=1 if bw>4000


gen vptb=0
replace vptb=1 if dgest<32

drop ptb
gen ptb=0
replace ptb=1 if dgest>=32 & dgest<37

gen ntb=0
replace ntb=1 if dgest>=37 & dgest<=42

gen ltb=0
replace ltb=1 if dgest>42

estimates clear 

foreach y in vlbw lbw nbw hbw {
	eststo: reghdfe `y' i.dww i.($controls) , vce(cluster fips) absorb(year#month year#fips)
	
	
}

esttab , b(3) ci(3) keep(1.dww)

estimates clear 

foreach y in vptb ptb ntb ltb {
	eststo: reghdfe `y' i.dww i.($controls) , vce(cluster fips) absorb(year#month year#fips)
	
}


esttab , b(3) ci(3) keep(1.dww)

***Sens-1: control for gest age***
estimates clear 

foreach y in vlbw lbw nbw hbw {
	eststo: reghdfe `y' i.dww i.($controls) c.dgest , vce(cluster fips) absorb(year#month year#fips)
	
	
}

esttab , b(3) ci(3) keep(1.dww)

**Sens 2: exclude years without facility operation


gen dww_keep=0

foreach n of numlist 1992 1995 1998 1999 2001 2002 2003{
replace dww_keep=1 if con_year==`n' 
}

estimates clear 

foreach y in vlbw lbw nbw hbw{
	eststo: reghdfe `y' i.dww i.($controls) if dww_keep==1, vce(cluster fips) absorb(year#month year#fips)
}

esttab , b(3) ci(3) keep(1.dww)

estimates clear 

foreach y in vptb ptb ntb ltb{
	eststo: reghdfe `y' i.dww i.($controls) if dww_keep==1, vce(cluster fips) absorb(year#month year#fips)
}

esttab , b(3) ci(3) keep(1.dww)

***Sens 3:  robust 

estimates clear 

foreach y in vlbw lbw nbw hbw  {
	eststo: reg `y' i.dww i.($controls) i.year##i.month i.year##i.fips , vce(hc3) 

	
}

esttab , b(3) ci(3) keep(1.dww)

estimates clear 

foreach y in vptb ptb ntb ltb {
	eststo: reg `y' i.dww i.($controls) i.year##i.month i.year##i.fips , vce(hc3) 
	
}


esttab , b(3) ci(3) keep(1.dww)

***Sens 4: logit


estimates clear 

foreach y in vlbw lbw nbw hbw  {
	logit `y' i.dww i.($controls) i.year##i.month i.year##i.fips, vce(cluster fips)
	
	eststo: margins , dydx(dww) post
	
}

esttab , b(3) ci(3) keep(1.dww)



estimates clear 

foreach y in vptb ptb ntb ltb {
	logit `y' i.dww i.($controls) i.year##i.month i.year##i.fips, vce(cluster fips)
	
	eststo: margins , dydx(dww) post	
}

esttab , b(3) ci(3) keep(1.dww)

****placebo

gen placebo=0
replace placebo=1 if fips==19153 & (con_year==1991 & con_month>=3 & con_month<=7) & restatus==1
replace placebo=1 if fips==19153 & (con_year==1993 & con_month>=3 & con_month<=7) & restatus==1
replace placebo=1 if fips==19153 & (con_year==1994 & con_month>=3 & con_month<=7) & restatus==1
replace placebo=1 if fips==19153 & (con_year==1996 & con_month>=3 & con_month<=7) & restatus==1
replace placebo=1 if fips==19153 & (con_year==1997 & con_month>=3 & con_month<=7) & restatus==1
replace placebo=1 if fips==19153 & (con_year==2000 & con_month>=3 & con_month<=7) & restatus==1




estimates clear 

foreach y in vlbw lbw nbw hbw {
	eststo: reghdfe `y' i.placebo i.($controls) if dww==0, vce(cluster fips) absorb(year#month year#fips)
	
	
}

esttab , b(3) ci(3) keep(1.placebo)

estimates clear 

foreach y in vptb ptb ntb ltb {
	eststo: reghdfe `y' i.placebo i.($controls) if dww==0, vce(cluster fips) absorb(year#month year#fips)
	
}


esttab , b(3) ci(3) keep(1.placebo)


*****

gen prior_cat=1 if tbo==1
replace prior_cat=2 if tbo!=1 & prior_ptb==0
replace prior_cat=3 if prior_ptb==1

gen weight_cat=1 if wtg==1 | wtg==2
replace weight_cat=2 if wtg==3 | wtg==4
replace weight_cat=3 if wtg==5 | wtg==6
replace weight_cat=4 if wtg==7 | wtg==8


gen cat0=1
gen cat1=1 if ba==0
gen cat2=1 if ba==1
gen cat3=1 if smoke==0
gen cat4=1 if smoke==1
gen cat5=1 if male==0
gen cat6=1 if male==1
gen cat7=1 if delivery==0
gen cat8=1 if delivery==1 
gen cat9=1 if m_lowedu==1
gen cat10=1 if m_hs==1
gen cat11=1 if m_college==1
gen cat12=1 if mrace==1
gen cat13=1 if mrace==2
gen cat14=1 if known_fage==0
gen cat15=1 if known_fage==1
gen cat16=1 if prior_cat==1
gen cat17=1 if prior_cat==2
gen cat18=1 if prior_cat==3
gen cat19=1 if mar==2
gen cat20=1 if mar==1
gen cat21=1 if weight_cat==1
gen cat22=1 if weight_cat==2
gen cat23=1 if weight_cat==3
gen cat24=1 if weight_cat==4

gen cat25=1 if m_some==1

*egen con_my=group(con_year con_month )

estimates clear
	foreach y in vlbw lbw nbw hbw vptb ptb ntb ltb{
		foreach n of numlist 25{
eststo: reg `y' if cat`n'==1 & fips==19153 & con_my<=13

}

}
esttab using baseline_update-some.csv, b(3) se(3) replace nostar

***sub*****
estimates clear 
*ptb ntb ltb
foreach y in  vlbw lbw nbw hbw vptb ptb ntb ltb  {
	foreach n of numlist 25{
	eststo: reghdfe `y' 1.dww i.($controls) if cat`n'==1, vce(cluster fips) absorb(year#month year#fips)
	
	
}
}

esttab using subgroupest_update2-some.csv, b(3) se(3) keep(1.dww) replace nostar

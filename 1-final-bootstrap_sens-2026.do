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
	
	boottest 1.dww
	
	
}

esttab , b(3) ci(3) keep(1.dww)

estimates clear 

foreach y in vptb ptb ntb ltb {
	eststo: reghdfe `y' i.dww i.($controls) , vce(cluster fips) absorb(year#month year#fips)
	
	
}


esttab , b(3) ci(3) keep(1.dww)

estimates clear

reghdfe dww i.($controls) , vce(cluster fips) absorb(year#month year#fips) resid

predict r_dww, resid


foreach y in   vlbw lbw nbw hbw vptb ptb ntb ltb  {
	eststo: reg `y' c.r_dww , vce(cluster fips) 
	
	boottest r_dww , reps(9999) seed(12345) weight(webb)
	
	
}

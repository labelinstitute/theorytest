clear all
set more off

// -----------------------------------------------------------------------------
// PROJECT SETUP
// Put this do-file and skewness_paper_data.dta in the same folder.
// Before running the do-file, set Stata's working directory to that folder.
// All input and output paths below are relative to the working directory.
// -----------------------------------------------------------------------------

capture mkdir "Graphs"
use "skewness_paper_data.dta", clear


//#####################################################################################################
//#####################################################################################################
//########################## 			General Variables 				###############################
//#####################################################################################################
//#####################################################################################################

// Treatment labels
label define treatment 1 "NoBet" 2 "Bet" 3 "Bet&Box" 
label values part treatment

//Period 10 dummy
gen per10=0  
replace per10=1 if period==10

//Create wealth quintiles for w>1
bysort eid: egen wpcgr= xtile(w) if part!=1 & w>=1, p(20(20)80)

//Create wealth quintile for w>1 , by part 
bysort eid part: egen wpcgr_pt= xtile(w) if part!=1 & w>=1, p(20(20)80)

//Creating wealth quintiles for individuals, by PART. !!! Notice a difference, we take all w values. This is meant for the boxes. 
bysort eid part: egen wqnl= xtile(w), p(20(20)80)

//Creating wealth quartiles for individuals, by PART. !!! Notice a difference, we take all w values. This is meant for the boxes. 
bysort eid part: egen wqr= xtile(w), p(25(25)75)

//Quartiles for w>1
bysort eid part: egen wqr_m1=xtile(w) if w>=1, p(25(25)75)

//Conditional frequency - aggregate by wealth groups
gen wgr=.
replace wgr=1 if w>=1 & w<3 
replace wgr=2 if w>=3 & w<6 
replace wgr=3 if w>=6 & w<9 
replace wgr=4 if w>=9 & w<12 
replace wgr=5 if w>12  

//Conditional frequency - aggregate by wealth groups
gen wgr_all=.
replace wgr_all=1 if w<3 
replace wgr_all=2 if w>=3 & w<6 
replace wgr_all=3 if w>=6 & w<9 
replace wgr_all=4 if w>=9 & w<12 
replace wgr_all=5 if w>12  

gen lnw=log(w)
sum lnw, detail

// Create Portfolio Moments for each observation
//########################################################################################

// Mean and Volatility on Skewed asset
gen mskew=-0.2
gen vskew=15.36

// Mean and Variance of Portfolios
// Part 1
gen sdpf=sqrt((prisky^2)*var) if part==1
gen mpf=prisky*mu + psafe*r if part==1 

//Part 2 
replace sdpf=sqrt( (prisky^2)*var + ((buybet/w)^2)*vskew) if part!=1
replace mpf= prisky*mu + psafe*r + (buybet/w)*mskew if part!=1 

//Part 2 for buying bet and not activating bar - just 12 obs.
replace sdpf=sqrt( ((buybet/w)^2)*vskew) if active==0 & buybet==1
replace mpf=(buybet/w)*mskew if active==0 & buybet==1

//No activity 
replace sdpf=. if active==0 & buybet==0
replace mpf=. if active==0 & buybet==0   


//#####################################################################################################
//#####################################################################################################
//########################## 			Betting Variables 				###############################
//#####################################################################################################
//#####################################################################################################

//Number of times they bought it - by Individual, Total...
bysort eid : egen n_id_b=total(buybet) 

//and by part
bysort eid part: egen n_id_pt=total(buybet) 

//Conditional (on being available) frequency - what's the proportion of times it was bought - aggregate by path 
egen b_pt=total(buybet), by(part)
egen af_pt=total(w>1), by(part)
gen bf_pt=b_pt/af_pt

//Create nobet: 0 - bet at some point in time 1 - did not bet at all. nobet2 - same as nobet just for part 2 , nobet3 - same as nobet for part 3
//########################################################################################

//How many did not buy bets (overall and bypart). For those that don't buy the bet. Create a dummy.  
gen nb2_temp=.
replace nb2_temp=1 if n_id_pt==0 & part==2
replace nb2_temp=0 if n_id_pt>0 & part==2
bysort eid: egen nb2=max(nb2_temp) 
drop nb2_temp
rename nb2 nobet2

gen nb3_temp=.
replace nb3_temp=1 if n_id_pt==0 & part==3
replace nb3_temp=0 if n_id_pt>0 & part==3
bysort eid: egen nb3=max(nb3_temp) 
drop nb3_temp
rename nb3 nobet3

gen nobet=0
replace nobet=1 if nobet2==1 & nobet3==1

order nobet , before(nobet2)

// By the number of bets
gen b_terc=3
replace b_terc=2 if n_id_b<=10
replace b_terc=1 if n_id_b<=2


// Create Betting types - different classification 
//########################################################################################

//b_type3 is just 3 types - no bet, bet2, bet3
gen b_type3=.
replace b_type3=1 if nobet2==1 & nobet3==1
replace b_type3=2 if nobet2==0 & nobet3==1
replace b_type3=3 if nobet3==0

label define bettype3 1 G1 2 G2 3 G3
label values b_type3 bettype3

 
//##############################################################################
//##############################################################################
//#############			Results - Betting Behavior		 			############
//##############################################################################
//##############################################################################


//#############################################################################
//#############		   Heterogeneity in Demand and Learning        	###########
//#############################################################################

//Proportion of subjects in three groups - G1 (no bets), G2 (stop betting), G3 (bet all the way)
tab b_type3 if path==16 & period==1

//Number of times the bet was not affordable
gen wless1=0
replace wless1=1 if w<1
tab wless1 if part!=1

//Overall frequency of betting (percentage of times bet bought when available)
tabstat buybet if w>=1 & part!=1

//Overall betting frequency by part and Z-test
prtest buybet if w>=1 & part!=1, by(part)

//Number of times subject put all of the remaining wealth in the risky asset
gen riskneutral=0
replace riskneutral=1 if risky/(w-1)>=0.99 
mean riskneutral if buybet==1

//Comparing G2 and G3 average betting 
//across parts 2 and 3
ttest n_id_b if b_type3!=1 & part==2 & path==20 & period==1, by(b_type3)
//just in part 2
ttest n_id_pt if b_type3!=1 & part==2 & path==20 & period==1, by(b_type3)

//#############				Figure 4. Left Panel  				############

//Conditional (on being available) frequency - what's the proportion of times it was bought - aggregate by path 
egen b_pth=total(buybet), by(path)
egen af_pth=total(w>1), by(path)
gen bf_pth=b_pth/af_pth

//Aggregate Graphs: Conditional on Path,Period, and Amount
twoway (connected bf_pth path, lwidth(thick) sort) if eid==1 & period==1 & part!=1, ytitle(Betting Frequency, size(large) margin(small)) ylabel(0(0.05)0.2) xtitle(Path, size(large) margin(small)) xline(25.5) xlabel(16 "1" 17 "2" 18"3" 19 "4" 20 "5" 21 "6" 22"7" 23 "8" 24 "9" 25 "10" 26 "1" 27 "2" 28 "3" 29 "4" 30 "5" 31 "6" 32 "7" 33 "8" 34 "9" 35 "10") text(-0.025 20 "Bet", place(e)) text(-0.025 30 "Bet & Box", place(e)) 
graph export Graphs/fig-TimeSeries.png, replace

//#############				Figure 4. Right Panel  				############

//Create a distribution of subjects' last bets by path
sort eid path period
bysort eid: gen lastbet=sum(buybet) 
bysort eid: egen maxlast=max(lastbet) 
sort eid path period
gen lastbetpath=.
replace lastbetpath=path if lastbet==maxlast
bysort eid: egen lbp=min(lastbetpath)
replace lbp=15 if lbp==1
drop lastbet maxlast lastbetpath

gen lbp2=.
replace lbp2=0 if path>=15 & period==1
replace lbp2=1 if path>=15 & period==1 & lbp==path
bysort path: egen lbp3=sum(lbp2) if period==1

twoway (bar lbp3 path if period==1 & eid==1 & path>=15, bcolor(emerald)) (scatter n_id_b lbp if path==16 & period==1 & nobet==0, mcolor(dknavy) msize(small) xline(25.5) jitter(3) yaxis(2)), ytitle(No. of Subjects, size(large) margin(small) axis(1)) ytitle(No. of Bets, size(large) margin(small) axis(2)) xtitle(Path, size(large) margin(small)) legend(ring(0) position(10) rows(2) bmargin(large) order(1 "Subjects" 2 "Bets")) xlabel(15 "N/A" 16 "1" 17 "2" 18"3" 19 "4" 20 "5" 21 "6" 22"7" 23 "8" 24 "9" 25 "10" 26 "1" 27 "2" 28 "3" 29 "4" 30 "5" 31 "6" 32 "7" 33 "8" 34 "9" 35 "10") text(-3 20 "Bet", place(e)) text(-3 30 "Bet & Box", place(e)) 
graph export Graphs/fig-stopping.png, replace

//################### Beting Behavior Conditional on Winning ##########
//#####################################################################

xtset eid play 

gen betlast=.
replace betlast=0 if play>151 & l.buybet==1
replace betlast=1 if play>151 & l.betwin==1

tab betlast 
tab betlast if w>=1
tab buybet if betlast==0 & w>=1
tab buybet if betlast==1 

prtest buybet if w>=1, by(betlast)


//#####################################################################
//#############		   Relationship to Risk Attitudes   	###########
//#####################################################################

//Risk Attitdue from Treatments 2 and 3, and Correlation To Risk Attitudes from Part 1 
bysort eid: egen pr_m1_temp=mean(prisky) if part==1
bysort eid: egen pr_m1=max(pr_m1_temp) 

bysort eid: egen pr_m2_temp=mean(prisky) if part==2
bysort eid: egen pr_m2=max(pr_m2_temp) 

bysort eid: egen pr_m3_temp=mean(prisky) if part==3
bysort eid: egen pr_m3=max(pr_m3_temp) 

bysort eid: egen pr_m23_temp=mean(prisky) if part!=1
bysort eid: egen pr_m23=max(pr_m23_temp) 


//#############				Figure 5. Left Panel  				############

histogram pr_m23 if play==1, width(0.1) start(0) lcolor(dknavy) fcolor(emidblue) frequency ytitle(No. of Subjects, size(large) margin(small)) xtitle(Proportion Allocated to Asset A, size(large) margin(small)) xlabel(0(0.1)1) addlabel
graph export Graphs/fig-risk.png, replace 



//#############				Figure 5. Right Panel  				############

twoway (scatter pr_m1 n_id_b if path==16 & period==1, mcolor(navy)), ylabel(0(0.2)1) ytitle(Average Allocation to Asset A - NoBet, size(large) margin(small)) xtitle(Bets Bought - Bet and Bet&Box, size(large) margin(small)) text(0.3 65 "rho = 0.076", place(e)) graphregion(color(ltbluishgray)) plotregion(color(white))
graph export Graphs/fig-predict-bet.png, replace

//test of significance
pwcorr pr_m1 n_id_b if path==16 & period==1, sig



//#############				Figure 6. Left Panel  				############

corr pr_m1 pr_m23 if play==1
corr pr_m2 pr_m3 if play==1

twoway (scatter pr_m1 pr_m23 if play==1), xlabel(0(0.2)1) ylabel(0(0.2)1) title("Proportion Allocated to Asset A") ytitle(NoBet, size(large) margin(small)) xtitle(Bet and Bet&Box, size(large) margin(small)) text(0.1 0.8 "rho = 0.81", place(e)) xsize(15) ysize(15) 
graph export Graphs/fig-corr-risk.png, replace

pwcorr pr_m1 pr_m23 if play==1, sig

//#############				Figure 6. Right Panel  				############

//Correlate St. Devs. of Portfolios
bysort eid: egen sdpf_m1_temp=mean(sdpf) if part==1
bysort eid: egen sdpf_m1=max(sdpf_m1_temp)

bysort eid: egen sdpf_m2_temp=mean(sdpf) if part==2
bysort eid: egen sdpf_m2=max(sdpf_m2_temp)

bysort eid: egen sdpf_m3_temp=mean(sdpf) if part==3
bysort eid: egen sdpf_m3=max(sdpf_m3_temp)

bysort eid: egen sdpf_m23_temp=mean(sdpf) if part!=1
bysort eid: egen sdpf_m23=max(sdpf_m23_temp)

corr sdpf_m1 sdpf_m23
corr sdpf_m2 sdpf_m3
twoway (scatter sdpf_m1 sdpf_m23 if play==1), xlabel(0(0.2)1) ylabel(0(0.2)1) title("Portfolio Standard Deviation") ytitle(NoBet, size(large) margin(small)) xtitle(Bet and Bet&Box, size(large) margin(small)) text(0.1 0.8 "rho = 0.64", place(e)) xsize(15) ysize(15) 
graph export Graphs/fig-corr-stdev.png, replace

pwcorr sdpf_m1 sdpf_m23 if play==1, sig


//#####################################################################################################
//#################### 			Wealth Effect on Betting 				###############################
//#####################################################################################################


//Parts 2 & 3 separately
egen n_wpc_b2=total(buybet) if part==2 & nobet2==0, by(wpcgr)
egen af_wpc2=total(w>1) if part==2 & nobet2==0, by(wpcgr)
gen bf_wpc2=n_wpc_b2/af_wpc2 if part==2 & nobet2==0

egen n_wpc_b3=total(buybet) if part==3 & nobet3==0, by(wpcgr)
egen af_wpc3=total(w>1) if part==3 & nobet3==0, by(wpcgr)
gen bf_wpc3=n_wpc_b3/af_wpc3 if part==3 & nobet3==0


//#############				Figure 7. Left Panel  				############

twoway (connected bf_wpc2 wpcgr if part==2 & nobet2==0, mcolor(emerald) lcolor(emerald) lwidth(thick) sort) (connected bf_wpc3 wpcgr if part==3 & nobet3==0, mcolor(dknavy) lcolor(dknavy) lpattern(dash) lwidth(thick) sort), ylabel(0(0.05)0.25) ytitle(Betting Frequency, size(large) margin(small)) xtitle(Wealth Quintiles, size(large) margin(small)) legend (ring(0) position(10) rows(2) bmargin(large) order( 1 "Bet" 2 "Bet&Box")) 
graph export Graphs/fig-wealth.png, replace

//T-tests comparing quintiles betting frequency
ttest buybet if part==2 & nobet2==0 & (wpcgr==1 | wpcgr==2), by(wpcgr)
ttest buybet if part==2 & nobet2==0 & (wpcgr==1 | wpcgr==3), by(wpcgr)
ttest buybet if part==2 & nobet2==0 & (wpcgr==1 | wpcgr==4), by(wpcgr)

ttest buybet if part==2 & nobet2==0 & (wpcgr==5 | wpcgr==1), by(wpcgr)
ttest buybet if part==2 & nobet2==0 & (wpcgr==5 | wpcgr==2), by(wpcgr)
ttest buybet if part==2 & nobet2==0 & (wpcgr==5 | wpcgr==3), by(wpcgr)
ttest buybet if part==2 & nobet2==0 & (wpcgr==5 | wpcgr==4), by(wpcgr)

ttest buybet if part==3 & nobet3==0 & (wpcgr==5 | wpcgr==1), by(wpcgr)
ttest buybet if part==3 & nobet3==0 & (wpcgr==5 | wpcgr==2), by(wpcgr)
ttest buybet if part==3 & nobet3==0 & (wpcgr==5 | wpcgr==3), by(wpcgr)
ttest buybet if part==3 & nobet3==0 & (wpcgr==5 | wpcgr==4), by(wpcgr)
ttest buybet if part==3 & nobet3==0 & (wpcgr==2 | wpcgr==1), by(wpcgr)


//##############################################################################
//###############		Last Period Effect  				####################
//##############################################################################


//#############				Figure 7. Right Panel  				############

//Aggregate - by part
graph bar (mean) buybet if part!=1 & nobet==0 & w>=1, over(period) over(part) ytitle(Betting Frequency, size(large) margin(small))  b1title(Period, size(large) margin(small)) legend(ring(0) position(11) rows(2) bmargin(large) order(1 "Bet" 2 "Bet&Box")) 
graph export Graphs/fig-last-part.png, replace

ttest buybet if part==2 & nobet==0 & w>=1 & (period==9 | period==10) , by(period)
ttest buybet if part==2 & nobet==0 & w>=1 & (period==8 | period==10) , by(period)

ttest buybet if part==3 & nobet==0 & w>=1 & (period==9 | period==10) , by(period)
ttest buybet if part==3 & nobet==0 & w>=1 & (period==8 | period==10) , by(period)


//#############				Figure 8 				############

//Disaggregating by wealth quintiles 
graph bar (mean) buybet if part!=1 & nobet==0 & period>=8 & w>=1, over(period) over(wpcgr) asyvar b1title(Wealth Quintiles, size(large) margin(small)) bar(1, col(navy) fintensity(*0.1))  bar(2, col(navy) fintensity(*0.7))  bar(3, col(navy) fintensity(*1.2)) ytitle(Betting Frequency, size(large) margin(small)) legend(ring(0)  position(12) symxsize(3) bmargin(large) rows(3) order(1 "Period 8" 2 "Period 9" 3 "Period 10"))
graph export Graphs/fig-last-wealth.png, replace 


//Statistical tests for figure 8
ttest buybet if part!=1 & nobet==0 & w>=1 & wpcgr==1 & (period==10 | period==9), by(period)
ttest buybet if part!=1 & nobet==0 & w>=1 & wpcgr==1 & (period==10 | period==8), by(period)

ttest buybet if part!=1 & nobet==0 & w>=1 & wpcgr==2 & (period==10 | period==9), by(period)
ttest buybet if part!=1 & nobet==0 & w>=1 & wpcgr==2 & (period==10 | period==8), by(period)

ttest buybet if part!=1 & nobet==0 & w>=1 & wpcgr==3 & (period==10 | period==9), by(period)
ttest buybet if part!=1 & nobet==0 & w>=1 & wpcgr==3 & (period==10 | period==8), by(period)

ttest buybet if part!=1 & nobet==0 & w>=1 & wpcgr==4 & (period==10 | period==9), by(period)
ttest buybet if part!=1 & nobet==0 & w>=1 & wpcgr==4 & (period==10 | period==8), by(period)

ttest buybet if part!=1 & nobet==0 & w>=1 & wpcgr==5 & (period==10 | period==9), by(period)
ttest buybet if part!=1 & nobet==0 & w>=1 & wpcgr==5 & (period==10 | period==8), by(period)



//##############################################################################
//##############################################################################
//###############				Results - Feedback 				################
//##############################################################################
//##############################################################################

label define box2 1 Min 2 Ave 3 Max  
label values boxview box2

//################# 		Opening boxes				########################
//##############################################################################

//Create a dummy variable - lagging vs. leading. 
gen lead=.

replace lead=0 if boxview==3 & see>w & (period==5 | period==9) & part==3
replace lead=0 if boxview==2 & see>=w & (period==5 | period==9) & part==3
replace lead=0 if boxview==1 & see==w & (period==5 | period==9) & part==3

replace lead=1 if boxview==3 & see==w & (period==5 | period==9) & part==3
replace lead=1 if boxview==2 & see<w & (period==5 | period==9) & part==3
replace lead=1 if boxview==1 & see<w & (period==5 | period==9) & part==3

tab lead if boxview>0 
tab lead if boxview>0 & period==5
tab lead if boxview>0 & period==9

replace boxview=0 if part==3 & (period==5 | period==9) & boxview==. 

//Look at the individual
gen no_boxi=.
replace no_boxi=1 if boxview==0
gen mini=.
replace mini=1 if boxview==1
gen avgi=.
replace avgi=1 if boxview==2
gen maxi=.
replace maxi=1 if boxview==3

// 1- opened box 0 - not opened box 
gen boxi=0 if part==3 & (period==5 | period==9)
replace boxi=1 if boxview!=0 & boxi==0

//No. of different boxes opened by each individual 
bysort eid: egen nobox_n=count(no_boxi)
bysort eid: egen min_n=count(mini)
bysort eid: egen avg_n=count(avgi)
bysort eid: egen max_n=count(maxi)
egen open_n=rowtotal(min_n avg_n max_n)



//Subjects grouped by how many boxes they open in total. Indicator of Interest 
histogram open_n if path==30 & period==1, discrete frequency addlabel xtitle("No. of Boxes Opened") ytitle("No. of Subjects") lcolor(dknavy) fcolor(emidblue)
graph export Graphs/fig-Box.png, replace
//inferred from graph - 2 never open box. 65% open all the time, 86% open at least 90% of the time (graph not shown in the paper) 

// Tabulation of box openings, and cross-tabulation by path and period 
tab boxi
tab path boxi
tab period boxi

//################# 	Box Types being openend 	############################
//##############################################################################

gen type2=""

replace type2="min" if min_n!=0 & avg_n==0 & max_n==0
replace type2="avg" if min_n==0 & avg_n!=0 & max_n==0
replace type2="max" if min_n==0 & avg_n==0 & max_n!=0

replace type2="avg_max" if min_n==0 & avg_n!=0 & max_n!=0
replace type2="min_avg" if min_n!=0 & avg_n!=0 & max_n==0
replace type2="min_max" if min_n!=0 & avg_n==0 & max_n!=0

replace type2="min_avg_max" if min_n!=0 & avg_n!=0 & max_n!=0

//One box or more than one box
gen monot=0 
replace monot=1 if part==3 & (period==5 | period==9) & (type2=="min" | type2=="avg" | type2=="max")
bysort eid: egen mono_temp=max(monot) 
replace monot=mono_temp
drop mono_temp

//Do they open only one box (monot=1) or switch boxes (monot=0)?
tab2 type2 monot if path==26 & period==5



//############### 		   Wealth and Feedback 					################
//##############################################################################

replace mini=0 if boxview>0 & boxview!=1
replace avgi=0 if boxview>0 & boxview!=2
replace maxi=0 if boxview>0 & boxview!=3

tabstat mini if wqnl==1 & boxview>0
tabstat mini if wqnl==1 & boxview>0 & boxview!=.
tabstat avgi if wqnl==1 & boxview>0 & boxview!=.
tabstat maxi if wqnl==1 & boxview>0 & boxview!=.

bysort wqnl: egen m_mini=mean(mini) if boxview>0 & boxview!=.
bysort wqnl: egen m_avgi=mean(avgi) if boxview>0 & boxview!=.
bysort wqnl: egen m_maxi=mean(maxi) if boxview>0 & boxview!=.

bysort wqnl: egen sd_mini=sd(mini) if boxview>0 & boxview!=.
bysort wqnl: egen sd_avgi=sd(avgi) if boxview>0 & boxview!=.
bysort wqnl: egen sd_maxi=mean(maxi) if boxview>0 & boxview!=.

bysort wqnl: egen n=count(mini) if boxview>0 & boxview!=. 

gen ub_mini=m_mini+1.96*sd_mini/sqrt(n)
gen lb_mini=m_mini-1.96*sd_mini/sqrt(n)

gen ub_avgi=m_avgi+1.96*sd_avgi/sqrt(n)
gen lb_avgi=m_avgi-1.96*sd_avgi/sqrt(n)

gen ub_maxi=m_maxi+1.96*sd_maxi/sqrt(n)
gen lb_maxi=m_maxi-1.96*sd_maxi/sqrt(n)

bysort wqnl: egen i_wqnl=seq() if boxview>0 & boxview!=.
prtest mini if (wqnl==2 | wqnl==3) & boxview>0 & boxview!=., by(wqnl)

//#############				Figure 9 				############

twoway (rcap ub_mini lb_mini wqnl, lcolor(blue)) (scatter m_mini wqnl, msymbol(D) mcolor(blue)) (rcap ub_avgi lb_avgi wqnl, lcolor(dknavy)) (scatter m_avgi wqnl, msymbol(S) mcolor(dknavy)) (rcap ub_maxi lb_maxi wqnl, lcolor(emerald)) (scatter m_maxi wqnl, mcolor(emerald)) if boxview>0 & boxview!=. & i_wqnl==1, ylabel(0(0.2)1) ytitle(Proportion) xtitle(Wealth Quintiles) legend(ring(0) position(11) bmargin(large) order(1 "Min 95% CI" 2 "Min mean" 3 "Ave 95% CI" 4 "Ave mean" 5 "Max 95% CI" 6 "Max mean"))
graph export Graphs/fig-box-lookup.png, replace



//############### 	Effect of Feedback on Bet Purchases 		################
//##############################################################################

//T-test comparing bettting frequency in part 3 
// in period 4 and 5 
ttest buybet if part==3 & (period==4 | period==5), by(period)
// in period 8 and 9
ttest buybet if part==3 & (period==8 | period==9), by(period)


//Betting by lagging and Wealth Quintile 
bysort boxview wpcgr_pt lead: egen lagbet=mean(buybet) if boxview>0 & boxview!=.
bysort boxview wpcgr_pt lead: egen i_wow=seq() if boxview>0 & boxview!=. 
tab lagbet if i_wow==1

//#############				Figure 10 				############
twoway (connected lagbet wpcgr_pt if boxview==1 & lead==1, msymbol(D) mcolor(blue) lcolor(blue)) (connected lagbet wpcgr_pt if boxview==1 & lead==0, msymbol(D) mcolor(blue) lcolor(blue) lpattern(dash)) (connected lagbet wpcgr_pt if boxview==2 & lead==1, mcolor(dknavy) msymbol(S) lcolor(dknavy)) (connected lagbet wpcgr_pt if boxview==2 & lead==0, mcolor(dknavy) msymbol(S) lcolor(dknavy) lpattern(dash)) (connected lagbet wpcgr_pt if boxview==3 & lead==1, mcolor(emerald) lcolor(emerald)) (connected lagbet wpcgr_pt if boxview==3 & lead==0, mcolor(emerald) lcolor(emerald) lpattern(dash))  if i_wow==1, xtitle(Wealth Quintile, size(large) margin(small)) ytitle(Betting Frequency, size(large) margin(small)) legend(ring(0) position(11) bmargin(large) order(1 "Min Box - Lead" 2 "Min Box - Lag" 3 "Ave Box - Lead" 4 "Ave Box - Lag" 5 "Max Box - Lead" 6 "Max Box - Lag"))
graph export Graphs/fig-box-leadlag.png,replace


//t-tests for the graph
ttest buybet if boxview==1 & wpcgr_pt==1, by(lead)
ttest buybet if boxview==1 & wpcgr_pt==2, by(lead)
ttest buybet if boxview==1 & wpcgr_pt==3, by(lead)
ttest buybet if boxview==1 & wpcgr_pt==4, by(lead)
ttest buybet if boxview==1 & wpcgr_pt==5, by(lead)
ttest buybet if boxview==1 & (wpcgr_pt==5 | wpcgr_pt==4), by(lead)


ttest buybet if boxview==2 & wpcgr_pt==1, by(lead)
ttest buybet if boxview==2 & wpcgr_pt==2, by(lead)
ttest buybet if boxview==2 & wpcgr_pt==3, by(lead)
ttest buybet if boxview==2 & wpcgr_pt==4, by(lead)
ttest buybet if boxview==2 & wpcgr_pt==5, by(lead)

ttest buybet if boxview==3 & wpcgr_pt==1, by(lead)
ttest buybet if boxview==3 & wpcgr_pt==2, by(lead)
ttest buybet if boxview==3 & wpcgr_pt==3, by(lead)
ttest buybet if boxview==3 & wpcgr_pt==4, by(lead)
ttest buybet if boxview==3 & wpcgr_pt==5, by(lead)

ttest buybet if boxview==1, by(lead)
ttest buybet if boxview==2, by(lead)
ttest buybet if boxview==3, by(lead)


//#############				Table 1 				############

//Period 9 dummy
gen per9=0  
replace per9=1 if period==9

//Column 1
probit buybet lead w avgi maxi if nobet3==0 & w>=1 & (period==5 | period==9 ) & boxview>0, vce(cluster eid)
//Column 2
probit buybet lead w avgi maxi per9 pr_m1 if nobet3==0 & w>=1 & (period==5 | period==9 ) & boxview>0, vce(cluster eid)

//Include in the sample the subjects that did not place bets in the last treatment
//Column 1
probit buybet lead w avgi maxi if w>=1 & (period==5 | period==9 ) & boxview>0, vce(cluster eid)
//Column 2
probit buybet lead w avgi maxi per9 pr_m1 if w>=1 & (period==5 | period==9 ) & boxview>0, vce(cluster eid)



//##############################################################################
//##############################################################################
//#### 		Appendix B. Standard Deviation of the Portfolios			########
//##############################################################################
//##############################################################################


//#############				Figure 12. Left Panel  				############

// SD comparisons - across betting types and treatments
graph bar (mean) sdpf, over(b_type3) asyvar bar(1, col(navy) fintensity(*0.1))  bar(2, col(navy) fintensity(*0.7))  bar(3, col(navy) fintensity(*1.2)) over(part, relabel(1 "NoBet" 2 "Bet" 3 "Bet&Box")) ytitle(Average Portfolio Standard Deviation, size(large) margin(small)) legend(ring(0) position(11) bmargin(large)) 
graph export Graphs/fig-SD.png,replace

// Statistical tests
ttest sdpf if b_type3==1 & part!=3, by(part)
ttest sdpf if b_type3==1 & part!=1, by(part)
ttest sdpf if b_type3==1 & part!=2, by(part)

ttest sdpf if b_type3==2 & part!=3, by(part)
ttest sdpf if b_type3==2 & part!=1, by(part)
ttest sdpf if b_type3==2 & part!=2, by(part)

ttest sdpf if b_type3==3 & part!=3, by(part)
ttest sdpf if b_type3==3 & part!=1, by(part)
ttest sdpf if b_type3==3 & part!=2, by(part)

ttest sdpf if (b_type3==1 | b_type3==2) & part==1, by(b_type3)
ttest sdpf if (b_type3==1 | b_type3==2) & part==3, by(b_type3)

ttest sdpf if (b_type3==1 | b_type3==3) & part==1, by(b_type3)
ttest sdpf if (b_type3==1 | b_type3==3) & part==3, by(b_type3)

ttest sdpf if (b_type3==2 | b_type3==3) & part==1, by(b_type3)
ttest sdpf if (b_type3==2 | b_type3==3) & part==3, by(b_type3)


//#############				Figure 12. Right Panel  				############


// Portfolio SD - by part, across periods
sort eid path period
bysort part period: egen sd_part_per=mean(sdpf) if nobet==0
twoway (connected sd_part_per period if path==1, msize(medium) lwidth(thick) col(emerald)) (connected sd_part_per period if path==16, msize(medium) lwidth(thick) lpattern(longdash) col(dknavy))  (connected sd_part_per period if path==26, msize(medium) lwidth(thick) lpattern(shortdash) col(blue)) if eid==90, ylabel(0(0.1)0.4) xlabel(1(1)10) xtitle(Period, size(large) margin(small)) ytitle(Average Portfolio Standard Deviation, size(large) margin(small))  legend(ring(0) position(7) rows(3) bmargin(large) order( 1 "NoBet" 2 "Bet" 3 "Bet&Box")) 
graph export Graphs/fig-last-SD.png, replace

// Statistical tests
ttest sdpf if period==10 & part!=3 & nobet==0, by(part)
ttest sdpf if period==10 & part!=2 & nobet==0, by(part)
ttest sdpf if period==10 & part!=1 & nobet==0, by(part)


















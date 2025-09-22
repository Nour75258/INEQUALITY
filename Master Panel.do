***************************************
* 0) Setup
***************************************
clear all
set more off


* we'll need kountry exactly once to convert ISO2->ISO3
cap which kountry
if _rc ssc install kountry

***************************************
* 1) WID DOWNLOADS (your code, unchanged)
***************************************

* 1 National Territorial CO2 emission
wid, indicators(entcar) areas(_all) perc(_all) ages(999) population(i) clear
drop variable percentile age pop
rename value NatterrCo2
save "National_terr_Co2_emission_wid.dta", replace

* 2 National Territorial CO2 emission per capita
wid, indicators(kntcar) areas(_all) perc(_all) ages(999) population(i) clear
drop variable percentile age pop
rename value NatterrCo2cap
save "National_terr_Co2_emission_percapita_wid.dta", replace

* 3 National Net imports of CO2
wid, indicators(enncar) areas(_all) perc(_all) ages(999) population(i) clear
drop variable percentile age pop
rename value NatimpoCo2
save "National_netimports_Co2_wid.dta", replace

* 4 National Net imports of CO2 per capita
wid, indicators(knncar) areas(_all) perc(_all) ages(999) population(i) clear
drop variable percentile age pop
rename value NatimpoCo2cap
save "National_netimports_Co2_percapita_wid.dta", replace

* 5 National CO2 Footprint
wid, indicators(enfcar) areas(_all) perc(_all) ages(999) population(i) clear 
drop variable percentile age pop
rename value Natcpf
save "National_Co2_Footprint_wid.dta", replace   // <-- your file really has "Co2" not "Carbon"

***************************************
* 2) WID EMISSIONS: merge on ISO2 (country), THEN convert to ISO3
***************************************
use "National_terr_Co2_emission_wid.dta", clear
merge 1:1 country year using "National_terr_Co2_emission_percapita_wid.dta", nogen
merge 1:1 country year using "National_netimports_Co2_wid.dta", nogen
merge 1:1 country year using "National_netimports_Co2_percapita_wid.dta", nogen
merge 1:1 country year using "National_Co2_Footprint_wid.dta", nogen  // <-- fixed name
tempfile wid_emiss_iso2
save `wid_emiss_iso2', replace

* convert ISO2 -> ISO3, drop aggregates (no ISO3)
kountry country, from(iso2c) to(iso3c)
* kountry creates _ISO3C_ (or iso3c depending on version); handle both safely
capture confirm variable _ISO3C_
if !_rc rename _ISO3C_ countrycode
else {
    capture confirm variable iso3c
    if !_rc rename iso3c countrycode
}
drop if missing(countrycode)
order countrycode country year
save "wid_emissions_iso3.dta", replace


***************************************
* 3) WID PERSONAL FOOTPRINTS (your code) -> build & convert to ISO3
***************************************

* All population (allpcf)
wid, indicators(lpfghg) areas(_all) perc(_all) ages(999) population(i) clear
keep if inlist(percentile,"p0p100")
drop variable age pop
rename value allpcf
save "Allpcf.dta", replace

* All pop per capita
wid, indicators(knfcar) areas(_all) perc(_all) ages(999) population(i) clear
drop variable percentile age pop
rename value allpcpcf
save "Allpcfpercapita.dta", replace

* National Carbon Footprint
wid, indicators(enfghg) areas(_all) perc(_all) ages(999) population(i) clear
drop variable percentile age pop
rename value NatCarbonFp
save "NatCarbonFp.dta", replace

* Merge the 3 above
use "Allpcf.dta", clear
merge 1:1 country year using "Allpcfpercapita.dta", nogen
merge 1:1 country year using "NatCarbonFp.dta", nogen
tempfile wid_pers_iso2
save `wid_pers_iso2', replace

* Convert ISO2 -> ISO3
kountry country, from(iso2c) to(iso3c)
capture confirm variable _ISO3C_
if !_rc rename _ISO3C_ countrycode
else {
    capture confirm variable iso3c
    if !_rc rename iso3c countrycode
}
drop if missing(countrycode)
order countrycode country year
save "wid_personal_iso3.dta", replace

* Top/bot groups (your code, just saving):
wid, indicators(lpfghg) areas(_all) perc(p99p100) ages(999) population(i) clear
drop variable percentile age pop
rename value top1pcf
save "Top1pcf.dta", replace

wid, indicators(lcfghg) areas(_all) perc(p99p100) ages(999) population(i) clear
drop variable percentile age pop
rename value ctop1pcf
save "cTop1pcf.dta", replace

wid, indicators(lifghg) areas(_all) perc(p99p100) ages(999) population(i) clear
drop variable percentile age pop
rename value itop1pcf
save "iTop1pcf.dta", replace

wid, indicators(lpfghg) areas(_all) perc(p90p99) ages(999) population(i) clear
drop variable percentile age pop
rename value top9pcf
save "Top9pcf.dta", replace

wid, indicators(lcfghg) areas(_all) perc(p90p99) ages(999) population(i) clear
drop variable percentile age pop
rename value ctop9pcf
save "cTop9pcf.dta", replace

wid, indicators(lifghg) areas(_all) perc(p90p99) ages(999) population(i) clear
drop variable percentile age pop
rename value itop9pcf
save "iTop9pcf.dta", replace

wid, indicators(lpfghg) areas(_all) perc(p90p100) ages(999) population(i) clear
drop variable percentile age pop
rename value top10pcf
save "Top10pcf.dta", replace

wid, indicators(lcfghg) areas(_all) perc(p90p100) ages(999) population(i) clear
drop variable percentile age pop
rename value ctop10pcf
save "cTop10pcf.dta", replace

wid, indicators(lifghg) areas(_all) perc(p90p100) ages(999) population(i) clear
drop variable percentile age pop
rename value itop10pcf
save "iTop10pcf.dta", replace

wid, indicators(lpfghg) areas(_all) perc(p50p90) ages(999) population(i) clear
drop variable percentile age pop
rename value mid40pcf
save "Mid40pcf.dta", replace

wid, indicators(lcfghg) areas(_all) perc(p50p90) ages(999) population(i) clear
drop variable percentile age pop
rename value cmid40pcf
save "cMid40pcf.dta", replace

wid, indicators(lifghg) areas(_all) perc(p50p90) ages(999) population(i) clear
drop variable percentile age pop
rename value imid40pcf
save "iMid40pcf.dta", replace

wid, indicators(lpfghg) areas(_all) perc(p0p50) ages(999) population(i) clear
drop variable percentile age pop
rename value bot50pcf
save "Bot50pcf.dta", replace

wid, indicators(lcfghg) areas(_all) perc(p0p50) ages(999) population(i) clear
drop variable percentile age pop
rename value cbot50pcf
save "cBot50pcf.dta", replace

wid, indicators(lifghg) areas(_all) perc(p0p50) ages(999) population(i) clear
drop variable percentile age pop
rename value ibot50pcf
save "iBot50pcf.dta", replace

* Merge all groups (still ISO2), then convert once
use "Top1pcf.dta", clear
merge 1:1 country year using "Top9pcf.dta", nogen
merge 1:1 country year using "Top10pcf.dta", nogen
merge 1:1 country year using "Mid40pcf.dta", nogen
merge 1:1 country year using "Bot50pcf.dta", nogen
merge 1:1 country year using "cTop1pcf.dta", nogen
merge 1:1 country year using "cTop9pcf.dta", nogen
merge 1:1 country year using "cTop10pcf.dta", nogen
merge 1:1 country year using "cMid40pcf.dta", nogen
merge 1:1 country year using "cBot50pcf.dta", nogen
merge 1:1 country year using "iTop1pcf.dta", nogen
merge 1:1 country year using "iTop9pcf.dta", nogen
merge 1:1 country year using "iTop10pcf.dta", nogen
merge 1:1 country year using "iMid40pcf.dta", nogen     // <-- your original had 'mid40%' lowercase; fixed
merge 1:1 country year using "iBot50pcf.dta", nogen

* totals
gen Totalcfp   = top1pcf  + top9pcf  + mid40pcf + bot50pcf
gen conTotalcfp= ctop1pcf + ctop9pcf + cmid40pcf + cbot50pcf
gen invTotalcfp= itop1pcf + itop9pcf + imid40pcf + ibot50pcf

* Convert ISO2->ISO3 once
kountry country, from(iso2c) to(iso3c)
capture confirm variable _ISO3C_
if !_rc rename _ISO3C_ countrycode
else {
    capture confirm variable iso3c
    if !_rc rename iso3c countrycode
}
drop if missing(countrycode)
order countrycode country year
save "wid_groups_iso3.dta", replace


***************************************
* 4) WORLD BANK (WB) macro data
***************************************
* Trade openness/exports/imports % GDP
wbopendata, indicator(NE.TRD.GNFS.ZS;NE.EXP.GNFS.ZS;NE.IMP.GNFS.ZS) long clear
drop adminregion adminregionname region lendingtype lendingtypename regionname
rename ne_trd_gnfs_zs trade_open
rename ne_exp_gnfs_zs exports_gdp
rename ne_imp_gnfs_zs imports_gdp
rename countryname country
tempfile trade_pct
save `trade_pct'

* Trade values (US$)
wbopendata, indicator(NE.EXP.GNFS.CD;NE.IMP.GNFS.CD) long clear
drop adminregion adminregionname region lendingtype lendingtypename regionname
rename ne_exp_gnfs_cd exports_CUS
rename ne_imp_gnfs_cd imports_CUS
rename countryname country
tempfile trade_val
save `trade_val'

use `trade_pct', clear
merge 1:1 countrycode year using `trade_val', nogen
save "trade_ready.dta", replace   // has countrycode (ISO3), country (name), incomelevel

* Other WB indicators (each retains countrycode & year)
wbopendata, indicator(NV.IND.TOTL.ZS) long clear
drop region regionname adminregion adminregionname incomelevelname lendingtype lendingtypename
rename nv_ind_totl_zs INDSH
tempfile f1
save `f1'
wbopendata, indicator(BM.KLT.DINV.CD.WD) long clear
drop region regionname adminregion adminregionname incomelevelname lendingtype lendingtypename
rename bm_klt_dinv_cd_wd FDINO
tempfile f2
save `f2'
wbopendata, indicator(BM.KLT.DINV.WD.GD.ZS) long clear
drop region regionname adminregion adminregionname incomelevelname lendingtype lendingtypename
rename bm_klt_dinv_wd_gd_zs FDINOGDP
tempfile f3
save `f3'
wbopendata, indicator(BX.KLT.DINV.CD.WD) long clear
drop region regionname adminregion adminregionname incomelevelname lendingtype lendingtypename
rename bx_klt_dinv_cd_wd FDINI
tempfile f4
save `f4'
wbopendata, indicator(BX.KLT.DINV.WD.GD.ZS) long clear
drop region regionname adminregion adminregionname incomelevelname lendingtype lendingtypename
rename bx_klt_dinv_wd_gd_zs FDINIGDP
tempfile f5
save `f5'
wbopendata, indicator(EG.FEC.RNEW.ZS;EG.GDP.PUSE.KO.PP;EG.IMP.CONS.ZS;EG.USE.COMM.CL.ZS;EG.USE.COMM.FO.ZS;EG.USE.COMM.GD.PP.KD;EG.USE.CRNW.ZS;EG.USE.ELEC.KH.PC;EG.USE.PCAP.KG.OE;EN.ATM.PM25.MC.M3;EN.ATM.PM25.MC.T1.ZS;EN.ATM.PM25.MC.T2.ZS; EN.ATM.PM25.MC.T3.ZS;EN.ATM.PM25.MC.ZS) long clear
drop region regionname adminregion adminregionname incomelevelname lendingtype lendingtypename
rename eg_fec_rnew_zs      ENRCON
rename eg_gdp_puse_ko_pp   GDPperENG
rename eg_imp_cons_zs      ENRIMP
rename eg_use_comm_cl_zs   NUCENR
rename eg_use_comm_fo_zs   FFCON
rename eg_use_comm_gd_pp_kd ENRUSE
rename eg_use_crnw_zs      RENWAS
rename eg_use_elec_kh_pc   ELECCON
rename eg_use_pcap_kg_oe   ENRUSEperCAP
rename en_atm_pm25_mc_m3   AIRPOL
rename en_atm_pm25_mc_t1_zs POLL1
rename en_atm_pm25_mc_t2_zs POLL2
rename en_atm_pm25_mc_t3_zs POLL3
rename en_atm_pm25_mc_zs   POLLEX
tempfile f6
save `f6'

* Merge all WB indicators into one file (key: countrycode year) — DO NOT use incomelevel in the key
use "trade_ready.dta", clear
foreach f in `f1' `f2' `f3' `f4' `f5' `f6' {
    merge 1:1 countrycode year using `f', nogen
}
save "wb_all_macro.dta", replace


***************************************
* 5) FINAL MASTER: WB + all WID (all ISO3 now)
***************************************
use "wb_all_macro.dta", clear
merge 1:1 countrycode year using "wid_emissions_iso3.dta", nogen
merge 1:1 countrycode year using "wid_personal_iso3.dta", nogen
merge 1:1 countrycode year using "wid_groups_iso3.dta", nogen

* Basic tidy
order countrycode country year
compress
gsort countrycode year
label data "Master panel: WB + WID; ISO3 countrycode; yearly"
save "MASTER_panel.dta", replace
use "MASTER_panel.dta", clear






****************************************************
* Do-file: all_regressions.do
* Purpose: Run a comprehensive set of panel regressions
*          on inequality, trade, and emissions with
*          country & year fixed effects and clustered SEs.
* Author: (auto-generated for Nour)
* Date: 2025-09-20
****************************************************

version 17.0
clear all
set more off

****************************************************
* 0) REQUIREMENTS
****************************************************
* You need these packages (first run may install them):
cap which reghdfe
if _rc ssc install reghdfe, replace
cap which ftools
if _rc ssc install ftools, replace
cap which estout
if _rc ssc install estout, replace
* (Optional) boottest for wild cluster bootstrap:
* cap which boottest
* if _rc ssc install boottest, replace

****************************************************
* 1) LOAD MASTER PANEL
****************************************************
* >> EDIT THIS PATH if needed <<
* If you already have a master dataset saved as .dta, use it here.
* Otherwise, run your existing "Master Panel.do" first to build it.
*
* Example:
* do "Master Panel.do"
* use "master_panel.dta", clear
*
* For now we attempt to open a plausible file name; change if different.
cap use "master_panel.dta", clear
if _rc {
    di as error "master_panel.dta not found. Please build or set the correct path, then re-run."
    exit 601
}

****************************************************
* 2) VARIABLE MAP (EDIT NAMES ONLY IF DIFFERENT)
****************************************************
* Set macros to match your dataset variable names.
* If your variable names differ, change ONLY the right-hand side.

* Panel identifiers:
global VAR_ctry      country          // country identifier
global VAR_year      year             // year identifier

* Weights & clustering:
global VAR_pop       population       // population weights
global CLUSTER       country          // cluster level (usually country)

* Income shares (levels or logs as available):
global VAR_top1      top1_share       // share of income to top 1% (0-100 or 0-1)
global VAR_top9      top9_share       // share of income to next 9% (or top 10 minus top1)
global VAR_top10     top10_share      // total top 10% share (optional alternative)

* Trade variables:
global VAR_trade     trade_openness   // (exports+imports)/GDP, or similar
global VAR_imports   imports_gdp      // imports/GDP (or real imports), preferred
global VAR_exports   exports_gdp      // exports/GDP (optional)

* Structural controls (optional but recommended):
global VAR_indshare  industry_share   // industry share of GDP (%), optional
global VAR_gdp_pc    gdp_pc           // GDP per capita (constant USD), optional
global VAR_trendvar  year             // for linear country-specific trends (do not edit)

* Emissions dependent variables (use what you have):
* TOTAL levels:
global Y_foot        co2_footprint_total        // consumption-based CO2 (total)
global Y_foot_pc     co2_footprint_pc           // consumption-based CO2 per capita
global Y_prod        co2_production_total       // territorial CO2 (total)
global Y_prod_pc     co2_production_pc          // territorial CO2 per capita
global Y_impco2      co2_imports_total          // CO2 embodied in imports (total)
global Y_consco2     co2_consumption_total      // CO2 from consumption itemization (if available)
global Y_invco2      co2_investment_total       // CO2 from investment itemization (if available)

* Income group classifications (string or numeric):
global VAR_wbinc     wb_income_group    // "Low", "Lower middle", "Upper middle", "High"
global VAR_imfgrp    imf_group          // "AE" vs "EMDE" (or 1/0)

****************************************************
* 3) BASIC HYGIENE & CONSTRUCTION
****************************************************
* Ensure panel is set correctly:
isid $VAR_ctry $VAR_year, sort
* --- Make panel/time IDs numeric and unique -------------------------------
* If country is string, encode to numeric ID and point VAR_ctry to it
cap confirm string variable $VAR_ctry
if !_rc {
    encode $VAR_ctry, gen(__ctry_id)
    label var __ctry_id "Country (encoded from $VAR_ctry)"
    global VAR_ctry __ctry_id
}

* If you prefer grouping (works the same):
* cap drop __ctry_id
* egen __ctry_id = group($VAR_ctry), label
* global VAR_ctry __ctry_id

* Ensure year is numeric
cap confirm numeric variable $VAR_year
if _rc {
    destring $VAR_year, replace ignore(" -/") force
}
format $VAR_year %9.0g

* Check uniqueness of panel-time keys (helpful if duplicates exist)
cap isid $VAR_ctry $VAR_year, sort
if _rc {
    duplicates tag $VAR_ctry $VAR_year, gen(dups)
    count if dups
    list $VAR_ctry $VAR_year if dups
    * If duplicates are accidental, you can keep one per cell:
    * bysort $VAR_ctry $VAR_year: keep if _n==1
    * Then re-check:
    * isid $VAR_ctry $VAR_year, sort
}

* Now this will work:
xtset $VAR_ctry $VAR_year

* Generate logs where sensible; guard against nonpositive values.
cap drop ln_*

* Helper program: safe log
cap prog drop _safelog
prog define _safelog
    syntax varlist(min=1), GEN(name)
    tempvar pos
    gen double `pos' = .
    quietly replace `pos' = `varlist' if `varlist' > 0
    gen double `gen' = ln(`pos')
    label var `gen' "ln(`varlist')"
end

* Create logs (edit/remove if you prefer levels):
foreach v in $VAR_top1 $VAR_top9 $VAR_top10 $VAR_trade $VAR_imports $VAR_exports ///
             $Y_foot $Y_foot_pc $Y_prod $Y_prod_pc $Y_impco2 $Y_consco2 $Y_invco2 {
    capture confirm variable `v'
    if !_rc {
        _safelog `v', gen(ln_`v')
    }
}

* Standardize shares if needed (convert 0-100 to 0-1)
foreach s in $VAR_top1 $VAR_top9 $VAR_top10 $VAR_trade $VAR_imports $VAR_exports $VAR_indshare {
    cap confirm variable `s'
    if !_rc {
        quietly summ `s' if e(sample), meanonly
        * crude check: if mean > 1, likely in percent (0-100)
        if r(mean) > 1 {
            cap gen double z_`s' = `s'/100
            label var z_`s' "`s' (0-1)"
        }
        else {
            cap gen double z_`s' = `s'
            label var z_`s' "`s' (native scale)"
        }
    }
}

* Interaction terms (we'll rebuild per model in loops as needed)

****************************************************
* 4) GLOBALS FOR LOOPS
****************************************************
* Dependent variables (choose those present in your data)
local DEP_LIST
foreach y in $Y_foot $Y_foot_pc $Y_prod $Y_prod_pc $Y_impco2 $Y_consco2 $Y_invco2 {
    cap confirm variable `y'
    if !_rc local DEP_LIST `DEP_LIST' `y'
}

* Inequality variables to consider
local INEQ_LIST
foreach z in $VAR_top1 $VAR_top9 $VAR_top10 {
    cap confirm variable `z'
    if !_rc local INEQ_LIST `INEQ_LIST' `z'
}

* Trade-side variables to interact with
local TRADE_LIST
foreach t in $VAR_trade $VAR_imports $VAR_exports {
    cap confirm variable `t'
    if !_rc local TRADE_LIST `TRADE_LIST' `t'
}

* Optional controls
local CTRL_LIST
cap confirm variable $VAR_indshare
if !_rc local CTRL_LIST `CTRL_LIST' z_$VAR_indshare
cap confirm variable $VAR_gdp_pc
if !_rc {
    cap gen ln_$VAR_gdp_pc = .
    cap drop ln_$VAR_gdp_pc
    _safelog $VAR_gdp_pc, gen(ln_$VAR_gdp_pc)
    local CTRL_LIST `CTRL_LIST' ln_$VAR_gdp_pc
}

****************************************************
* 5) ESTIMATION SETTINGS
****************************************************
* Fixed effects, clustering, weights
global ABSORB    "$VAR_ctry $VAR_year"
global VCE       "cluster($CLUSTER)"
global WGT       "[$VAR_pop]"

* Keep a clean results folder
cap mkdir "results"
cap mkdir "results/tables"
cap mkdir "results/logs"

* --- Safe dated log filename (Windows-friendly) ---------------------------
* Make sure folders exist
cap mkdir "results"
cap mkdir "results/tables"
cap mkdir "results/logs"

* Sanitize date/time: replace spaces & colons
local d = subinstr("`c(current_date)'"," ","-",.)
local t = subinstr("`c(current_time)'",":","-",.)
* (Optional) also remove commas or anything odd
local d = subinstr("`d'",",","",.)
local t = subinstr("`t'",",","",.)

log using "results/logs/run_`d'_`t'.smcl", replace


****************************************************
* 6) MAIN SPECIFICATIONS
****************************************************
* Model families:
* (A) Baseline: ln(Y) on ln(inequality) + trade var + interaction + controls
* (B) Add country-specific linear time trends
* (C) Robustness: levels specification (no logs) if feasible
*
* We store all models via eststo and export later.

eststo clear

* Loop over outcomes, inequality measures, and trade variables
foreach Y in `DEP_LIST' {
    cap confirm variable ln_`Y'
    local yvar = cond(_rc, "`Y'", "ln_`Y'")   // prefer logs if created

    foreach INEQ in `INEQ_LIST' {
        local ineqvar = cond(missing("`=c(rc)'") | `=c(rc)'!=0, "`INEQ'", "`INEQ'")
        * prefer logs if exist
        cap confirm variable ln_`INEQ'
        if !_rc local ineqvar ln_`INEQ'

        foreach T in `TRADE_LIST' {
            local tvar = "`T'"
            cap confirm variable ln_`T'
            if !_rc local tvar ln_`T'

            * Build interaction on the fly
            cap drop int_ineq_trade
            gen double int_ineq_trade = `ineqvar' * `tvar'
            label var int_ineq_trade "`: var label `ineqvar'' × `: var label `tvar''"

            * Controls string
            local ctrls ""
            if "`CTRL_LIST'" != "" local ctrls "`CTRL_LIST'"

            * ---------- (A) Baseline FE ----------
            eststo clear
            qui reghdfe `yvar' `ineqvar' `tvar' int_ineq_trade `ctrls' ///
                `WGT', absorb($ABSORB) `VCE'
            eststo mA_`Y'_`INEQ'_`T'

            * ---------- (B) Add country-specific linear trends ----------
            * Construct interaction of country FE with a time trend using reghdfe's absorb trick
            * We partial out ctry#c.year via absorb if we first create demeaned trend within country.
            * Easier: include c.year#i.country in absorb (requires reghdfe v6+).
            qui reghdfe `yvar' `ineqvar' `tvar' int_ineq_trade `ctrls' ///
                `WGT', absorb($ABSORB c.$VAR_trendvar#i.$VAR_ctry) `VCE'
            eststo mB_`Y'_`INEQ'_`T'

            * ---------- (C) Levels (if logs unavailable for Y) ----------
            * Only run if we didn't already use levels
            if "`yvar'" == "ln_`Y'" {
                qui reghdfe `Y' `ineqvar' `tvar' int_ineq_trade `ctrls' ///
                    `WGT', absorb($ABSORB) `VCE'
                eststo mC_`Y'_`INEQ'_`T'
            }

            * Save a quick CSV of coefficients for this trio
            esttab mA_`Y'_`INEQ'_`T' mB_`Y'_`INEQ'_`T' mC_`Y'_`INEQ'_`T' using ///
                "results/tables/`Y'_`INEQ'_`T'_main.csv", replace se b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
                label compress nogaps mtitles("Baseline" "FE+Trends" "Levels(if)")

        }
    }
}

****************************************************
* 7) HETEROGENEITY BY INCOME GROUPS
****************************************************
* We estimate Baseline model for sub-samples by World Bank income group and IMF group.

* Helper: run baseline for a condition (subsample)
cap prog drop _run_baseline_subsample
prog define _run_baseline_subsample
    syntax, COND(string)

    foreach Y in `DEP_LIST' {
        local yvar = "`Y'"
        cap confirm variable ln_`Y'
        if !_rc local yvar ln_`Y'

        foreach INEQ in `INEQ_LIST' {
            local ineqvar = "`INEQ'"
            cap confirm variable ln_`INEQ'
            if !_rc local ineqvar ln_`INEQ'

            foreach T in `TRADE_LIST' {
                local tvar = "`T'"
                cap confirm variable ln_`T'
                if !_rc local tvar ln_`T'

                cap drop int_ineq_trade
                gen double int_ineq_trade = `ineqvar' * `tvar'
                local ctrls ""
                if "`CTRL_LIST'" != "" local ctrls "`CTRL_LIST'"

                qui reghdfe `yvar' `ineqvar' `tvar' int_ineq_trade `ctrls' ///
                    `WGT' if `COND', absorb($ABSORB) `VCE'
                eststo sub_`Y'_`INEQ'_`T'
            }
        }
    }
end

* (a) World Bank groups if available (string values assumed)
cap confirm variable $VAR_wbinc
if !_rc {
    levelsof $VAR_wbinc, local(wb_levels)
    foreach g of local wb_levels {
        di as txt ">>> Running WB Income Group: `g'"
        eststo clear
        _run_baseline_subsample, cond($VAR_wbinc == "`g'")
        esttab using "results/tables/WB_`=strtoname("`g'")'.csv", replace se b(3) se(3) ///
            star(* 0.10 ** 0.05 *** 0.01) label compress nogaps ///
            mtitles("By dep/ineq/trade combos")
    }
}

* (b) IMF AE vs EMDE (string or binary). Adjust conditions accordingly.
cap confirm variable $VAR_imfgrp
if !_rc {
    * If string:
    capture count if inlist($VAR_imfgrp, "AE", "EMDE")
    if !_rc & r(N)>0 {
        foreach g in AE EMDE {
            di as txt ">>> Running IMF Group: `g'"
            eststo clear
            _run_baseline_subsample, cond($VAR_imfgrp == "`g'")
            esttab using "results/tables/IMF_`g'.csv", replace se b(3) se(3) ///
                star(* 0.10 ** 0.05 *** 0.01) label compress nogaps
        }
    }
    else {
        * If numeric (e.g., AE=1, EMDE=0). Edit if needed.
        di as txt ">>> Assuming numeric IMF group: 1=AE, 0=EMDE"
        foreach gcode in 1 0 {
            local gname = cond(`gcode'==1, "AE", "EMDE")
            eststo clear
            _run_baseline_subsample, cond($VAR_imfgrp == `gcode')
            esttab using "results/tables/IMF_`gname'.csv", replace se b(3) se(3) ///
                star(* 0.10 ** 0.05 *** 0.01) label compress nogaps
        }
    }
}

****************************************************
* 8) OPTIONAL ROBUSTNESS
****************************************************
* A) Add country-specific linear trends in sub-samples (WB only if available)
cap prog drop _run_with_trends_subsample
prog define _run_with_trends_subsample
    syntax, COND(string)

    foreach Y in `DEP_LIST' {
        local yvar = "`Y'"
        cap confirm variable ln_`Y'
        if !_rc local yvar ln_`Y'

        foreach INEQ in `INEQ_LIST' {
            local ineqvar = "`INEQ'"
            cap confirm variable ln_`INEQ'
            if !_rc local ineqvar ln_`INEQ'

            foreach T in `TRADE_LIST' {
                local tvar = "`T'"
                cap confirm variable ln_`T'
                if !_rc local tvar ln_`T'

                cap drop int_ineq_trade
                gen double int_ineq_trade = `ineqvar' * `tvar'
                local ctrls ""
                if "`CTRL_LIST'" != "" local ctrls "`CTRL_LIST'"

                qui reghdfe `yvar' `ineqvar' `tvar' int_ineq_trade `ctrls' ///
                    `WGT' if `COND', absorb($ABSORB c.$VAR_trendvar#i.$VAR_ctry) `VCE'
                eststo subtr_`Y'_`INEQ'_`T'
            }
        }
    }
end

* Example robustness for WB groups (only run if WB variable exists):
cap confirm variable $VAR_wbinc
if !_rc {
    levelsof $VAR_wbinc, local(wb_levels)
    foreach g of local wb_levels {
        di as txt ">>> Robustness with trends, WB Income Group: `g'"
        eststo clear
        _run_with_trends_subsample, cond($VAR_wbinc == "`g'")
        esttab using "results/tables/WB_`=strtoname("`g'")'_with_trends.csv", replace se b(3) se(3) ///
            star(* 0.10 ** 0.05 *** 0.01) label compress nogaps
    }
}

****************************************************
* 9) NICE SUMMARY TABLES (WIDE OVERVIEW)
****************************************************
* For each dependent variable, export a compact grid of the three model families
* across the inequality × trade combos.

cap prog drop _grid_models
prog define _grid_models
    * This assumes the main spec loops already ran.
    * Rebuild a list of stored estimates that match each Y.
    syntax, YVAR(string)
    local patA mA_`YVAR'_*
    local patB mB_`YVAR'_*
    local patC mC_`YVAR'_*

    quietly: est dir
    local all : r(names)
    local selA
    foreach e of local all {
        if strpos("`e'","mA_`YVAR'_") local selA `selA' `e'
    }
    local selB
    foreach e of local all {
        if strpos("`e'","mB_`YVAR'_") local selB `selB' `e'
    }
    local selC
    foreach e of local all {
        if strpos("`e'","mC_`YVAR'_") local selC `selC' `e'
    }

    if "`selA'" != "" esttab `selA' using "results/tables/`YVAR'_A_baseline.csv", replace se b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label compress nogaps
    if "`selB'" != "" esttab `selB' using "results/tables/`YVAR'_B_trends.csv",   replace se b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label compress nogaps
    if "`selC'" != "" esttab `selC' using "results/tables/`YVAR'_C_levels.csv",   replace se b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) label compress nogaps
end

foreach Y in `DEP_LIST' {
    _grid_models, yvar(`Y')
}

****************************************************
* 10) WRAP UP
****************************************************
log close
di as res "All regressions completed. See results/tables for CSVs."
*/


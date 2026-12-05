/*
			Dell (2010)		
Integrantes
		-
		-
		-
		
 */ 
clear 
cd "C:\Users\Franko\Desktop\Trabajos de universidad\dell2010\dell2010\files3"
 
********************************************************************************
*1. Supuestos de estrategia de identificación 
********************************************************************************

*i. Supuesto de continuidad: realizamos comparaciones en altura, pendiente y etnicidad alrededor del límite de la mita 

//Debemos correr do file 'maketable2' para obtener la base 'consumption'
use enaho01_2001iv_200, clear
keep conglome	vivienda	hogar	ubigeo p203	p207	p208a	p208b

drop if p203==0 /*people who were in the panel before but not in household anymore*/

recode p208b .=0
gen age= p208a + (p208b/12)
drop p208a p208b
tab age

rename 	p203	hhead
rename 	p207	male
recode hhead 2/10=0
egen test=sum(hhead), by (conglome vivienda hogar)
tab test
drop test
recode male 2=0

label var	conglome	"conglomerado"
label var	vivienda	"vivienda"
label var	hogar	"hogar"
label var	ubigeo	"ubicacion geografica"
label var	hhead	"household head"
label var	male	"male"

label define noyes 0 no 1 yes
label values hhead noyes

label define gender 0 female 1 male
label values male gender

/*delete departments not in sample*/
gen ccdd=substr(ubigeo, 1, 2)
tab ccdd
gen ccpp=substr(ubigeo, 3, 2)
tab ccpp
gen ccdi=substr(ubigeo, 5, 2)
tab ccdi
destring ccdd, replace
destring ccpp, replace
destring ccdi, replace
keep if (ccdd==3 | ccdd==4 | ccdd==5 | ccdd==8 | ccdd==21)

save consumption, replace


*HOUSEHOLD CONSUMPTION NET TRANSFERS PER EQUIVALENT MEMBER

*generate a unique household identifier
gen hid = conglome + vivienda + hogar
label var hid "household identifier"

*create a variable which contains the number of members per household
gen var1=1
egen hhmem=sum (var1), by (hid)
tab hhmem
label var hhmem "number of household members"
drop var1
gen lhhmem=ln(hhmem)
label var lhhmem "log number of household members"

*create an age category var
gen age_cat=age
recode age_cat 0/14=1
recode age_cat 15/9999=2
tab age_cat, gen(ac)
egen kids=sum(ac1), by (hid)
drop ac*
tab kids
label var kids "# hh members aged 0 through 14"
gen k_hhmem=kids/hhmem
label var k_hhmem "kids/household members"
drop age_cat

/*(Deaton values)*/
gen age_cat=age
recode age_cat 0/4=1
recode age_cat 5/14=2
recode age_cat 15/9999=3
tab age_cat
label var age_cat "age category"
tab age_cat, gen(ac)
egen infants=sum(ac1), by (hid)
egen children=sum(ac2), by (hid)
egen adults=sum(ac3), by (hid)

*babies count as .4, children as .5, and adults as 1
recode age_cat 1=.4 2=.5 3=1
tab age_cat
egen ces = sum(age_cat), by(hid)
summarize ces
drop age_cat
drop ac*

save consumption, replace

/*HOUSEHOLD CONSUMPTION*/

use sumaria_2001iv, clear

keep conglome	vivienda	hogar	ubigeo	factorto gashog2d /*
*/defesp ingtexhd ingtrahd gru13hd1 gru13hd2 gru13hd3 /*
*/gru23hd1 gru23hd2 gru33hd1 gru33hd2 gru43hd1 gru43hd2 gru53hd1 gru53hd2 /*
*/gru63hd1  gru63hd2 gru73hd1 gru73hd2 gru83hd1 gru83hd2

*Definition of aggregate household consumption
/*GASHOG2D = G05HD + IG06HD + G07HD + IG08HD + SG23 + SIG24 +
GRU11HD + GRU12HD1 + GRU12HD2 + GRU13HD1 +
GRU13HD2 + GRU13HD3 + GRU21HD + GRU22HD1 +
GRU22HD2 + GRU23HD1 + GRU23HD2 + GRU23HD3 +
GRU24HD + GRU31HD + GRU32HD1 + GRU32HD2 +
GRU33HD1 + GRU33HD2 + GRU33HD3 + GRU34HD +
GRU41HD + GRU42HD1 + GRU42HD2 + GRU43HD1 +
GRU43HD2 + GRU43HD3 + GRU44HD + GRU51HD +
GRU52HD1 + GRU52HD2 + GRU53HD1 + GRU53HD2 +
GRU53HD3 + GRU54HD + GRU61HD + GRU62HD1 +
GRU62HD2 + GRU63HD1 + GRU63HD2 + GRU63HD3 +
GRU64HD + GRU71HD + GRU72HD1 + GRU72HD2 +
GRU73HD1 + GRU73HD2 + GRU73HD3 + GRU74HD +
GRU81HD + GRU82HD1 + GRU82HD2 + GRU83HD1 +
GRU83HD2 + GRU83HD3 + GRU84HD*/

/*transfers that I subtract from household consumption
INGTEXHD - Ingreso por transferencias corrientes del extranjero
INGTRAHD - Ingreso por transferencias corrientes monetarias del pa’s
GRU13HD1 - Alimentos - Donaci—n Pœblico
GRU13HD2 - Alimentos - Donaci—n Privada
GRU13HD3 - alimentos donado, regelado, etc
GRU23HD1 - vestido y calzado, donacion publica
GRU23HD2 - vestido y calzado, donacion privada
GRU33HD1 - Alquiler de Vivienda, Combustible, Electricidad y Conservaci—n de la
Vivienda - Donaci—n Pœblica
GRU33HD2 - Alquiler de Vivienda, Combustible, Electricidad y Conservaci—n de la
Vivienda - Donaci—n Privada
GRU43HD1 - Muebles y Enseres, y Mantenimiento de la Vivienda - Donaci—n
Pœblica
GRU43HD2 - Muebles y Enseres, y Mantenimiento de la Vivienda - Donaci—n
Privada
GRU53HD1 - Cuidado, Conservaci—n de la Salud y Servicios MŽdicos - Donaci—n
Pœblica
GRU53HD2 - Cuidado, Conservaci—n de la Salud y Servicios MŽdicos - Donaci—n
Privada
GRU63HD1 - Transportes y Comunicaciones - Donaci—n Pœblica
GRU63HD2 - Transportes y Comunicaciones - Donaci—n Privada
GRU73HD1 - Esparcimiento, Diversi—n, Servicios Culturales y de Ense–anza -
Donado Pœblico
GRU73HD2 - Esparcimiento, Diversi—n, Servicios Culturales y de Ense–anza -
Donado Privado
GRU83HD1 - Otros Bienes y Servicios - Donaci—n Pœblica
GRU83HD2 - Otros Bienes y Servicios - Donaci—n Privada
gashog2d	gasto total trimestral
defesp	    deflactor espacial de precios base a lima metropolitana*/

/*recode system missings to 0*/
recode ingtexhd .=0
recode ingtrahd .=0
recode gru13hd1 .=0
recode gru13hd2 .=0
recode gru13hd3 .=0
recode gru23hd1 .=0
recode gru23hd2 .=0
recode gru33hd1 .=0
recode gru33hd2 .=0
recode gru43hd1 .=0
recode gru43hd2 .=0
recode gru53hd1 .=0
recode gru53hd2 .=0
recode gru63hd1 .=0
recode gru63hd2 .=0
recode gru73hd1 .=0
recode gru73hd2 .=0
recode gru83hd1 .=0
recode gru83hd2 .=0

/*delete departments not in sample*/
gen ccdd=substr(ubigeo, 1, 2)
tab ccdd
gen ccpp=substr(ubigeo, 3, 2)
tab ccpp
gen ccdi=substr(ubigeo, 5, 2)
tab ccdi
gen depprov=substr(ubigeo, 1, 4)
destring depprov, replace
tab depprov
destring ccdd, replace
destring ccpp, replace
destring ccdi, replace
keep if (ccdd==3 | ccdd==4 | ccdd==5 | ccdd==8 | ccdd==21)

sort conglome vivienda hogar
save temp, replace

use consumption, clear
sort conglome vivienda hogar
merge conglome vivienda hogar using temp, uniqusing
tab _merge
drop _merge
save  consumption, replace

/*generated household consumption in normal prices*/
gen hconsump = gashog2d - ingtexhd -ingtrahd -gru13hd1 -gru13hd2 -gru13hd3 -/*
*/gru23hd1 -gru23hd2 -gru33hd1 -gru33hd2 -gru43hd1 -gru43hd2 -gru53hd1 -gru53hd2 -/*
*/gru63hd1 -gru63hd2 -gru73hd1 -gru73hd2 -gru83hd1 -gru83hd2 
drop gru*   factorto ingtrahd ingtexhd gashog2d  

label variable hconsump "household consumption minus transfers"

/*gen hh consumption in lima metropolitan prices*/

gen hconsumplm = (hconsump)/(defesp)
label variable hconsumplm "household consumption minus transfers (Lima prices)"
drop  defesp

/*for Deaton values*/
gen hhequiv= ((hconsumplm/ces))
gen lhhequiv=ln(hhequiv)
recode lhhequiv .=0

/*log household consumption*/
gen lhhconsplm=ln(hconsumplm)
recode lhhconsplm .=0

count

/*keep only household head*/
keep if hhead==1
count
drop hhead

save consumption, replace



*LANGUAGE AND ETHNICITY

use enaho01b_2001iv, clear
keep conglome	vivienda	hogar	ubigeo q21 q24 q25 q231 q232 q233 q28 q301 /*
*/q302 q303 q31 q32 q26a1 q33a1 q26a2 q33a2 q26a3 q33a3 q26a4 q33a4 q26a5 q33a5
/*delete departments not in sample*/
gen ccdd=substr(ubigeo, 1, 2)
tab ccdd
gen ccpp=substr(ubigeo, 3, 2)
tab ccpp
gen ccdi=substr(ubigeo, 5, 2)
tab ccdi
gen depprov=substr(ubigeo, 1, 4)
destring depprov, replace
tab depprov
destring ccdd, replace
destring ccpp, replace
destring ccdi, replace
keep if (ccdd==3 | ccdd==4 | ccdd==5 | ccdd==8 | ccdd==21)

/*Which language do you speak most frequently?*/
rename q231 CAST
replace CAST=1 if q21==1
replace CAST=0 if (q24!=. & q24!=1)
tab CAST

rename q232 QUE
recode QUE 2=1
replace QUE=1 if q21==2
replace QUE=0 if (q24!=. & q24!=2)
tab QUE

rename q233 AYM
recode AYM 3=1
replace AYM=1 if q21==3
replace AYM=0 if (q24!=. & q24!=3)
tab AYM

gen test=CAST+QUE+AYM
tab test
drop test

replace q301=1 if q28==1
replace q301=0 if (q31!=. & q31!=1)
tab q301

recode q302 2=1
replace q302=1 if q28==2
replace q302=0 if (q31!=. & q31!=2)
tab q302

recode q303 3=1
replace q303=1 if q28==3
replace q303=0 if (q31!=. & q31!=3)
tab q303

replace CAST=q301 if CAST==.
replace QUE=q302 if QUE==.
replace AYM=q303 if AYM==.

recode QUE .=0
recode CAST .=0
recode AYM .=0

tab CAST
tab QUE
tab AYM
drop q*
count

sort conglome vivienda hogar
save temp, replace

use consumption, clear
sort conglome vivienda hogar
merge conglome vivienda hogar using temp, unique
tab _merge
drop _merge 
save consumption, replace


*GIS VARS

use gis_dist, clear
sort ubigeo
save temp, replace

use consumption, clear
destring ubigeo, replace
sort ubigeo
merge ubigeo using temp, uniqusing
tab _merge
keep if _merge==3 /*keep only those observations in the study region for which we have consumption data*/
drop _merge
summ
save consumption, replace
//Para verificar si se cumple este supuesto, haremos una regresión de la mita sobre las variables de interés.  

*- 1) Para la altitud del terreno, principal influyente de clima y fertilidad de los suelos
*Realizamos un loop para distancias menores a 100, 75, 50 y 25 km.
use gis_grid, clear 
foreach Y of num 100 75 50 25 { 
	drop if d_bnd>`Y' 
	bys pothuan_mita: summ elev 
	regress elev pothuan_mita, robust 
	outreg2 using pregunta1a_elev.doc, nocons append ctitle(menor a `Y' km)
}

*- 2) Para el relieve o pendiente del terreno.
use gis_grid, clear 
foreach Y of num 100 75 50 25 { 
	drop if d_bnd>`Y'  
	ttest slope, by(pothuan_mita)  
	regress slope pothuan_mita, robust 
	outreg2 using pregunta1a_slope.doc, nocons append ctitle(menor a `Y' km)
}

*- 3) Para la etnicidad, medida como el porcentaje de hogares cuya lengua materna es indígena (quechua)

use consumption, clear 
foreach Y of num 100 75 50 25 {
	ttest QUE if (d_bnd<`Y' & cusco!=1), by(pothuan_mita) 
	regress QUE pothuan_mita if (d_bnd<`Y' & cusco!=1), robust cluster (ubigeo)
	outreg2 using pregunta1a_que.doc, nocons append ctitle(menor a `Y' km)
}

/*Las variables de altitud y etnicidad son estadísticamente idénticas fuera y dentro del límite de la mita. Esto no pasa,
con la variable relieve. Territorio dentro de la mita tiene menos relieve que fuera de ella. */

*ii. Supuesto de no selección

//Para verificar si se cumple este supuesto, la autora verifica diferencias del efecto controlando por migración.
//Para esto, la autora saca de la estimación el 4.8% de las personas con consumo equivalente más alto, y menor retraso en el crecimiento
use consumption, clear
drop if cusco==1 
drop if d_bnd>50 
egen rank=rank(hhequiv), by (pothuan_mita) track 
egen count=count(hhequiv), by (pothuan_mita) 
gen ptile=rank/count //Generamos percentiles de acuerdo al nivel de consumo equivalente.
drop rank count
drop if (pothuan_mita==0 & ptile>(1-.048))  //Sacamos de la muestra a estas personas con mayor consumo y que no se encontraron dentro de la mita, quienes lograron migrar


 regress lhhequiv pothuan_mita x y x2 y2 xy x3 y3 x2y xy2  /*
*/infants children adults elv_sh slope    /*
*/  bfe4*  if (cusco!=1 & d_bnd<50), /*
*/robust cluster (ubigeo)	

outreg2 using pregunta1b.doc, replace  ctitle (Controlando migracion)

 
********************************************************************************
*2. Prueba placebo
********************************************************************************
//Debemos correr do file 'maketable5' para obtener las bases de tributos y de población de 1572
//Para verificar si se cumple este supuesto, el efecto de la mita no debe haber sido significativo en variables de población en 1572. 

insheet using tribute1572.csv, clear

*label variables
label var	poblado	"centro poblado"
label var eid "encomienda id"
label var	ccdd	"department"
label var	ccpp	"province"
label var	ccdi	"district"
label var	trib_pop	"Tributary Pop."
label var	oro	"Oro"
label var	plata	"Plata"
label var	ropa_abasca	"ropa de abasca"
label var	carnero	"Carneros de la tierra"
label var	ropa_algadon	"ropa de algadon"
label var	chuno	"chuno"
label var	maiz	"maiz"
label var	hechura	"hechura"
label var	aves	"aves"
label var	pescado	"pescado seco"
label var	costales	"costales"
label var	papas	"papas"
label var	pacos	"pacos"
label var	trigo	"trigo"
label var	ropa_cumbi	"ropa de cumbi"
label var	puercos	"puercos"
label var	alpargatas	"alpargatas"
label var	cebada	"cebada"
label var	sal	"sal"
label var yana "yanacona"

/*convert all numerical vars to byte*/
destring ccdd, replace
destring ccpp, replace
destring ccdi, replace

/*recode tribute type vars so that system missing is changed to zero*/
recode	oro	.=0
recode	plata	.=0
recode	ropa_abasca	.=0
recode	carnero	.=0
recode	ropa_algadon .=0
recode	chuno .=0
recode	maiz	.=0
recode	hechura	.=0
recode	aves	.=0
recode	pescado	.=0
recode	costales .=0
recode	papas .=0
recode	pacos .=0
recode	trigo .=0
recode	ropa_cumbi .=0
recode	puercos .=0
recode	alpargatas .=0
recode	cebada .=0
recode	sal .=0

gen trib_tot= oro+plata+ropa_abasca	+carnero+ropa_algadon+chuno+maiz+hechura+aves/*
*/+pescado+costales+papas+pacos+trigo+ropa_cumbi+puercos+alpargatas+cebada+sal

/*drop yanaconas (special religious servant tribute category)*/
drop if yana==1

gen num=1

/*aggregate encomiendas by district*/
collapse (sum) trib_pop	num oro	plata	ropa_abasca	carnero	ropa_algadon chuno /*
*/maiz	hechura	aves	pescado	costales	papas	pacos	trigo	ropa_cumbi	/*
*/puercos	alpargatas	cebada	sal	trib_tot match_pcap, by (ccdd ccpp ccdi)

gen trib_rate=trib_tot/trib_pop

/*take log of the tribute rate*/

gen ltrib_rate=ln(trib_rate)

sort ccdd ccpp ccdi
save spec_check1572, replace

*MERGE WITH GIS AND TREATMENT DATA

use gis_dist, clear
sort ubigeo
save temp, replace

use spec_check1572, clear
gen ubigeo=ccdi+100*ccpp+10000*ccdd
sort ubigeo
merge ubigeo using temp, unique
tab _merge 
keep if _merge==3
drop _merge
sum
save spec_check1572, replace


*Generamos el número de personas, según sexo, que tributaban en 1572 por distrito.
insheet using 1572demographic.csv, clear 
collapse (sum) trib_pop old_men boys women tot_other, by(ccdd ccpp ccdi) 
egen total_pop=rowtotal( trib_pop old_men boys women) 
egen temp=rowtotal(trib_pop tot_other) 
replace total_pop=temp if total_pop==.
drop temp 

*Calculamos las proporciones en base a la población total
gen sh_trib=trib_pop/total_pop 
gen sh_oldmen=old_men/total_pop 
gen sh_boys=boys/total_pop 
gen sh_women=women/total_pop 
sort ccdd ccpp ccdi
save temp, replace 

*Usamos la base con variables geográficas y de tributos de 15723
use spec_check1572, clear 
keep if d_bnd<100 
keep pothuan_mita elv_sh slope dpot dpot2 dbnd_sh dbnd_sh2 /*
*/ bfe4* cusco ubigeo d_bnd ccdd ccpp ccdi x* y*
sort ccdd ccpp ccdi 
mmerge ccdd ccpp ccdi using temp, type(1:1) 
keep if _merge==3
drop _merge
keep if sh_trib<.
save dem1572, replace

*Realizamos las regresiones.
*- 1. Sobre los hombres de 18 a 50 años.
 regress sh_trib pothuan_mita x y x2 y2 xy x3 y3 x2y xy2 /*
*/ elv_sh slope   /*
*/   bfe4* if (cusco!=1 & d_bnd<50) [aw=total_pop], /*
*/robust cluster (ubigeo)		
outreg2 using pregunta2.doc, replace ctitle(Hombres)

*-2. Sobre los niños varones
 regress sh_boys pothuan_mita x y x2 y2 xy x3 y3 x2y xy2 /*
*/ elv_sh slope   /*
*/  bfe4* if (cusco!=1 & d_bnd<50) [aw=total_pop], /*
*/robust cluster (ubigeo)		
outreg2 using pregunta2.doc, append ctitle(Menores varones)

*-3. Sobre las mujeres:
 regress sh_women pothuan_mita x y x2 y2 xy x3 y3 x2y xy2 /*
*/ elv_sh slope   /*
*/  bfe4* if (cusco!=1 & d_bnd<50) [aw=total_pop], /*
*/robust cluster (ubigeo)		
outreg2 using pregunta2.doc, append ctitle(Mujeres)

*==============================================================================
* GRÁFICOS RD (a nivel de hogar y de grilla, con las bases de Dell)
*==============================================================================
capture which rdrobust
if _rc ssc install rdrobust, replace      // (si hace falta: net install desde GitHub de rdpackages)
global verde "11 108 87"

*--- 0. Distancia con signo a la frontera: + dentro de la mita, - fuera
use consumption, clear
drop if cusco==1
keep if d_bnd < 50
gen dist_s = cond(pothuan_mita==1, d_bnd, -d_bnd)
label var dist_s "Distancia a la frontera (km; + = mita)"
save consumo_rd, replace

*--- A. Mapa de hogares según coordenadas (x, y), mita vs no mita
twoway (scatter y x if pothuan_mita==0, mcolor(gs10) msymbol(Oh) msize(vsmall)) ///
       (scatter y x if pothuan_mita==1, mcolor("$verde") msymbol(o) msize(vsmall)), ///
       legend(order(1 "No mita" 2 "Mita") position(6) rows(1)) ///
       title("Hogares a ambos lados de la frontera") aspectratio(1)
graph export "mapa_hogares.png", replace width(1600)

*--- B. El salto en consumo en la frontera
use consumo_rd, clear
rdplot lhhequiv dist_s, c(0) p(1) nbins(20 20) ///
    graph_options(title("Consumo del hogar y distancia a la frontera") ///
    ytitle("Log del consumo equivalente") legend(off))
graph export "rdplot_consumo.png", replace width(1600)

*--- C. Estimación RD con errores agrupados por distrito
rdrobust lhhequiv dist_s, c(0) vce(cluster ubigeo)

*--- D. Sensibilidad al ancho de banda
quietly rdrobust lhhequiv dist_s, c(0) vce(cluster ubigeo)
local hopt = e(h_l)
matrix R = J(7,4,.)
local i = 0
foreach m in 0.5 0.75 1 1.25 1.5 2 3 {
    local ++i
    quietly rdrobust lhhequiv dist_s, c(0) vce(cluster ubigeo) h(`=`m'*`hopt'')
    matrix R[`i',1] = `m'*`hopt'
    matrix R[`i',2] = e(tau_cl)
    matrix R[`i',3] = e(ci_l_rb)
    matrix R[`i',4] = e(ci_r_rb)
}
preserve
clear
svmat R
rename (R1 R2 R3 R4) (h coef lo hi)
twoway (rcap lo hi h, lcolor("$verde")) (scatter coef h, mcolor("$verde")), ///
    yline(0, lcolor(gs10) lpattern(dash)) legend(off) ///
    title("Efecto de la mita según el ancho de banda") ///
    xtitle("Ancho de banda h (km)") ytitle("Efecto sobre el consumo (log)")
graph export "sens_h_consumo.png", replace width(1600)
restore

*--- E. Balance en la frontera: lengua indígena (QUE)
rdplot QUE dist_s, c(0) p(1) nbins(15 15) ///
    graph_options(title("Lengua indígena en el hogar") legend(off))
graph export "balance_QUE.png", replace width(1600)

*--- F. Balance: elevación y pendiente (grilla)
use gis_grid, clear
drop if d_bnd > 50
gen dist_s = cond(pothuan_mita==1, d_bnd, -d_bnd)
rdplot elev dist_s, c(0) p(1) graph_options(title("Altitud") legend(off))
graph export "balance_elev.png", replace width(1600)
rdplot slope dist_s, c(0) p(1) graph_options(title("Pendiente") legend(off))
graph export "balance_slope.png", replace width(1600)


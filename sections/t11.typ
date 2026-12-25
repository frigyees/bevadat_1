#import "../macros.typ": *

= Klaszterezés II.

#vazlat[
  (1) A középalapú módszerek változatai: K-közép színkvantálásra, K-medoid (robusztusság), fuzzy C-közép (célfüggvény, frissítési szabályok, példa). (2) Gauss-keverékmodell: komponensek, sűrűség, log-likelihood, posterior tagság. (3) EM-algoritmus: miért iteratív, az E- és az M-lépés képletei, számpélda, konvergencia; analógia a K-középpel; előnyök, korlátok. (4) DBSCAN: magpont, határpont, zaj; az algoritmus; kézi példa; paraméterválasztás (k-távolság ábra); kapcsolat a single linkage-dzsel; előnyök, korlátok. (5) Validáció: mit jelent; klaszterek véletlen adatban; külső: Rand-index, ARI; belső: távolság- és klasztermátrix, SSE és nullmodell, sziluett; a zaj kezelése.
]

== A középalapú módszerek változatai

*K-közép színkvantálásra.* Egy rekord egy pixel RGB-hármasa. $K$ színklasztert képzünk, majd minden pixelt a centroidja színével helyettesítünk; kisebb $K$ kevesebb színt és nagyobb torzítást ad. Egy $1000 times 1000$ pixeles kép nyersen $10^6 dot 3$ bájt $= 3$ MB. 16 színű indexelt képként pixelenként 4 bit kell, ami $10^6 dot 4/8 = 500 000$ bájt, plusz a $16 dot 3 = 48$ bájtos paletta. A tömörítetlen adatméret így kb. 3 MB-ról 0.5 MB-ra csökken.

#definicio(name: [K-medoid])[
  A klaszter reprezentánsa, a _medoid_ mindig a klaszter egy tényleges adatpontja: az, amelyik a klaszter többi pontjához vett _össztávolságot_ minimalizálja.
]
A K-medoid olyan objektumoknál is használható, amelyeknek az átlaga nem értelmezhető, például szövegeknél vagy kategorikus rekordoknál, mert csak távolságmátrix kell hozzá. Robusztusabb a kiugró pontokra is, mert négyzetes eltérés helyett távolságot összegez.

#pelda(name: [egy kiugró pont hatása])[
  Legyen $d(x,y) = |x - y|$. A ${0, 2, 3, 4}$ halmaz átlaga $2.25$, medoidja 2 vagy 3, 5 össztávolsággal. A ${0, 2, 3, 4, 20}$ halmaz átlaga $5.8$, medoidja 3, 22 össztávolsággal. Az átlag tehát $3.55$-öt mozdult, a 3-as pont viszont mindkét esetben optimális medoid.
]

#definicio(name: [Fuzzy C-közép])[
  Legyen adott $n$ pont, $K$ klaszter és az $U = (u_(i j))$ tagsági mátrix, ahol $0 <= u_(i j) <= 1$ és $sum_(j=1)^K u_(i j) = 1$ minden $i$-re. $m > 1$ fuzzysági kitevővel (gyakran $m = 2$) a célfüggvény
  $ J_m (U, mu) = sum_(i=1)^n sum_(j=1)^K u_(i j)^m ||x_i - mu_j||_2^2. $
  Felváltva frissítünk. Rögzített tagság mellett a centroid súlyozott átlag:
  $ mu_j = (sum_(i=1)^n u_(i j)^m x_i)/(sum_(i=1)^n u_(i j)^m). $
  Rögzített centroidok mellett, $d_(i j) = ||x_i - mu_j||_2 > 0$ esetén
  $ u_(i j) = 1/(sum_(ell=1)^K (d_(i j)/d_(i ell))^(2\/(m-1))). $
]
A centroid képlete ugyanúgy adódik, mint a K-középnél, mert a súlyozott négyzetösszeget a súlyozott átlag minimalizálja. A tagsági képlet a $sum_j u_(i j) = 1$ feltétel melletti szélsőérték-feladat megoldása Lagrange-multiplikátorral. Kisebb távolsághoz nagyobb tagság tartozik; pontos egybeesésnél ($d = 0$) a pont teljes tagsággal abba a klaszterbe kerül. $m -> 1$ esetén a tagságok 0/1-hez tartanak, és a K-közepet kapjuk, nagy $m$-nél egyenletessé válnak. A tagságokat és a centroidokat felváltva frissítjük, amíg stabilizálódnak.

#pelda(name: [tagság két centroiddal])[
  Legyen $x = 2$, $mu_1 = 0$, $mu_2 = 6$ és $m = 2$, tehát a kitevő $2/(m-1) = 2$. A távolságok $d_1 = 2$ és $d_2 = 4$, így
  $ u_1 = 1/(1 + (2/4)^2) = 1/1.25 = 0.8, quad u_2 = 1/((4/2)^2 + 1) = 1/5 = 0.2. $
  Összegük 1. A centroid számításakor a súlyok $u^2$, vagyis $0.64$, illetve $0.04$.
]

== Gauss-keverékmodell

Feltesszük, hogy az adatok több valószínűségi komponensből származnak. A komponensek paramétereit az adatokból becsüljük, a komponenscímke viszont _rejtett_: nem tudjuk, melyik komponens generálta az adott pontot.

#definicio(name: [Gauss-keverékmodell])[
  A $D$ dimenziós normális sűrűség
  $ phi(x; mu, Sigma) = 1/((2 pi)^(D\/2) |Sigma|^(1\/2)) exp(-1/2 (x - mu)^T Sigma^(-1) (x - mu)), $
  ahol $mu in RR^D$ az átlagvektor, $Sigma$ pozitív definit kovarianciamátrix, $|Sigma|$ a determinánsa. A keverék sűrűsége
  $ p(x | theta) = sum_(j=1)^K pi_j phi(x; mu_j, Sigma_j), quad pi_j >= 0, quad sum_j pi_j = 1, $
  ahol $theta$ az összes $pi_j, mu_j, Sigma_j$ paraméter.
]
A kovariancia az ellipszis alakú szintvonalak méretét és irányát is meghatározza, így a komponensek eltérő irányú és méretű elliptikus csoportokat írhatnak le. A cél a megfigyelt adat _log-likelihoodjának_ maximalizálása:
$ log L(theta) = sum_(i=1)^n log [sum_(j=1)^K pi_j phi(x_i; mu_j, Sigma_j)]. $
Klaszterezéskor egy pontot a legnagyobb _posterior_ valószínűségű komponenshez sorolunk; a posterior annak valószínűsége, hogy $x$ megfigyelése után a $j$-edik komponens generálta.

*Az iteratív becslés oka.* Ha ismernénk a tagságokat, a paraméterbecslés egyszerű lenne: komponensenként átlagot és kovarianciát számolnánk. Ha ismernénk a paramétereket, a tagságok a Bayes-tétellel kiszámolhatók lennének. Egyiket sem ismerjük, egymástól függenek, és a logaritmus alatti összeg miatt nincs zárt alakú optimum. Az EM-algoritmus (expectation–maximization) ezért felváltva becsül.

#definicio(name: [EM a Gauss-keverékre])[
  *E-lépés.* A jelenlegi paraméterekkel minden pontra kiszámoljuk a _felelősségi súlyokat_, vagyis a posterior tagsági valószínűségeket:
  $ r_(i j) = PP(Z_i = j | x_i, theta) = (pi_j phi(x_i; mu_j, Sigma_j))/(sum_(ell=1)^K pi_ell phi(x_i; mu_ell, Sigma_ell)), $
  ahol $Z_i$ a rejtett komponenscímke; pontonként $sum_j r_(i j) = 1$.
  *M-lépés.* Az $r_(i j)$ értékeket rögzítve súlyozott becslést végzünk:
  $ N_j = sum_i r_(i j), quad pi_j^"új" = N_j/n, quad mu_j^"új" = 1/N_j sum_i r_(i j) x_i, quad Sigma_j^"új" = 1/N_j sum_i r_(i j) (x_i - mu_j^"új")(x_i - mu_j^"új")^T. $
]
Az E-lépés a Bayes-tétel: a számláló a komponens súlyának és $x_i$-beli sűrűségének szorzata, a nevező ugyanez az összes komponensre összegezve. Az M-lépés az a becslés, amelyet ismert tagságok mellett végeznénk, csak egész darabszám helyett $r_(i j)$ súlyokkal; $N_j$ az effektív elemszám.

#pelda(name: [egy EM-lépés három ponton])[
  Az adatok ${0, 2, 4}$, a kiinduló paraméterek $pi_1 = pi_2 = 0.5$, $mu_1 = 0$, $mu_2 = 4$, $sigma_1^2 = sigma_2^2 = 4$.
  *E-lépés.* $phi(0; 0, 4) = 1/sqrt(8 pi) approx 0.19947$ és $phi(0; 4, 4) = 0.19947 e^(-2) approx 0.02700$; a közös $0.5$ szorzó kiesik:
  $ r_1(0) = 0.19947/(0.19947 + 0.02700) approx 0.8808. $
  Szimmetria miatt $r_1(2) = 0.5$ és $r_1(4) approx 0.1192$, továbbá $r_2 = 1 - r_1$.
  *M-lépés.* Az első komponensre $N_1 = 0.8808 + 0.5 + 0.1192 = 1.5$, $pi_1 = 1.5/3 = 0.5$, $mu_1 = (0 dot 0.8808 + 2 dot 0.5 + 4 dot 0.1192)/1.5 = 1.4768/1.5 approx 0.9845$. Az átlag a 0-ról a többi pont felé mozdult, mert a 2-es és a 4-es pont is részben hozzá tartozik.
]

*Konvergencia.* Az EM minden iterációban legalább annyira növeli a log-likelihoodot, mint az előző értéke; az első lépések nagy, a későbbiek kisebb javulást hoznak. Akkor állunk meg, ha a log-likelihood növekedése egy küszöb alá csökken. Az eljárás csak lokális optimumot garantál, más indítás más megoldáshoz vezethet.

=== Analógia a K-középpel

#table(
  columns: 4,
  [], [*K-közép*], [*Fuzzy C-közép*], [*Gauss-keverék + EM*],
  [tagság], [0 vagy 1, legközelebbi centroid], [távolságarányokból kapott fok], [posterior valószínűség (Bayes)],
  [frissítés], [csoportátlag], [$u^m$-mel súlyozott átlag], [$r$-rel súlyozott átlag, kovariancia, keveréksúly],
  [cél], [SSE], [$u^m$-mel súlyozott SSE], [log-likelihood],
)
Az EM puha K-közép. Ha minden komponens kovarianciája $sigma^2 I$, a súlyok egyenlők és $sigma -> 0$, a felelősségek 0/1-é válnak, mert a legközelebbi átlag kap mindent, és az EM a K-középbe megy át. A fuzzy tagsági fok nem automatikusan valószínűségi komponenstagság.

*Előnyök.* A modell eltérő irányú és méretű elliptikus komponenseket ír le, posterior tagságot ad, amely a bizonytalanságot is kifejezi, és sűrűségmodellt is ad, amely anomáliadetektálásra is használható.

*Korlátok.* Meg kell választani $K$-t és a kovarianciamodellt; az eredmény indításfüggő, és lokális optimumban akadhat el. Kiugró pontok, kevés adat vagy elfajuló kovariancia esetén egy komponens egyetlen pontra húzódhat össze: $|Sigma| -> 0$, és a likelihood végtelenhez tart. A likelihood növelése önmagában nem igazolja a klaszterek tartalmi jelentését.

== DBSCAN

A DBSCAN (Density-Based Spatial Clustering of Applications with Noise) sűrűségalapú módszer, amely a zajt is felismeri.

#definicio(name: [Ponttípusok])[
  Legyen $N_epsilon (x) = {y : d(x,y) <= epsilon}$, amelyben a pont maga is benne van. A paraméterek az $epsilon$ sugár és a MinPts darabszám.
  - _Magpont_ (core): $|N_epsilon (x)| >= "MinPts"$.
  - _Határpont_ (border): nem magpont, de egy magpont $epsilon$-környezetében van.
  - _Zaj_ (noise): sem magpont, sem határpont.
]
#definicio(name: [DBSCAN])[
  + Meghatározzuk a magpontokat.
  + Az egymástól legfeljebb $epsilon$ távolságra lévő magpontokat összekötjük; a magpontgráf összefüggő komponensei a klaszterek magjai.
  + A határpontokat egy szomszédos magkomponenshez rendeljük.
  + A maradék pontok zajok.
]
Határpont nem kapcsol össze két külön magkomponenst, mert az összekapcsolás csak magpontokon terjed (#fref(<fig-dbscan>) ábra). A klaszterszámot nem kell előre megadni, $epsilon$-t és MinPts-et viszont igen.

#abra(plot("t11-dbscan"))[Ponttípusok $"MinPts" = 4$ mellett. A magpont $epsilon$-környezetében legalább négy pont van; a határpontéban kevesebb, de benne van egy magpont; a zajpontéban nincs magpont.] <fig-dbscan>

#feladat[
  Adatok ${0, 1, 2, 3, 4, 8}$, euklideszi távolság, $epsilon = 1.1$, $"MinPts" = 3$. Határozd meg a ponttípusokat és a klasztereket!
]
#megoldas[
  Pontonként felírjuk az $epsilon$-környezetet önmagával együtt, és összevetjük MinPts-szel:
  #align(center, table(
    columns: 4,
    [*pont*], [*$epsilon$-környezet*], [*darab*], [*típus*],
    [0], [${0, 1}$], [2], [határ (1 magpont szomszédja)],
    [1], [${0, 1, 2}$], [3], [mag],
    [2], [${1, 2, 3}$], [3], [mag],
    [3], [${2, 3, 4}$], [3], [mag],
    [4], [${3, 4}$], [2], [határ],
    [8], [${8}$], [1], [zaj],
  ))
  A magpontok láncot alkotnak, így $1 - 2 - 3$ egy komponens. A 0 az 1-hez, a 4 a 3-hoz csatlakozik. Az eredmény egy ${0, 1, 2, 3, 4}$ klaszter és a ${8}$ zaj; a 8-ast nem kényszerítjük klaszterbe.
]

*$epsilon$ választása: a k-távolság ábra.* Pontonként kiszámoljuk a $k$-adik (másik) szomszéd távolságát, ahol $k = "MinPts" - 1$, ha MinPts a saját pontot is számolja. Ezeket sorba rendezve ábrázoljuk; a görbe törésének környéke jó kiinduló $epsilon$, mert alatta a pontok sűrű régióban vannak, fölötte zajok. A ${0,1,2,3,4,8}$ adatokon $"MinPts" = 3$, tehát $k = 2$ mellett a 2. szomszéd távolsága $2, 1, 1, 1, 2, 5$, rendezve $1, 1, 1, 2, 2, 5$. A törés a 2 és az 5 között van; $epsilon = 2$-vel a 0–4 pontok mind magpontok, a 8 zaj. A skálázást, a zaj arányát és a közeli paraméterek stabilitását is ellenőrizzük, mert már két közeli $epsilon$ is eltérő felosztást adhat.

*Kapcsolat a single linkage-dzsel.* $"MinPts" = 1$ esetén minden pont magpont, mert környezete önmagát tartalmazza. Így $"DBSCAN"(epsilon, 1)$ a ${d(x,y) <= epsilon}$ küszöbgráf összefüggő komponenseit adja, ami a single linkage dendrogram $epsilon$ szintű vágása. Nagyobb MinPts helyi sűrűségi feltételt szab a kapcsolatnak: az összekapcsolás csak magpontláncon terjed, ezért néhány ritka köztes pont nem köt össze két csoportot, és a DBSCAN kevésbé hajlamos a láncképződésre.

*Előnyök.* Nem kell minden pontot besorolni, a módszer zajt is jelöl, összetett, nem konvex alakú csoportokat (félholdat, kanyargó alakzatot) is felismer, és a klaszterszám automatikusan adódik.

*Korlátok.* Különböző helyi sűrűségeknél egyetlen $epsilon$ nehezen választható. $epsilon$, MinPts, a skálázás és a távolság együtt számít. Nagy dimenzióban a távolságok kontrasztja romlik.

#abra(placement: none, plot("t11-model-choice"))[A feladat három adathalmaza; a jelölés a szakértő által megadott két csoport.] <fig-model-choice>

#feladat[
  Két klasztert keresünk a szakértő által jelzett csoportok szerint (#fref(<fig-model-choice>) ábra). Hasonlítsd össze a single és a complete linkage-et, a K-közepet, a Gauss-keveréket és a DBSCAN-t! Mely feltételezés illik az alakhoz? Hol marad bizonytalan a besorolás?
]
#megoldas[
  Mindhárom esetben azt kell eldönteni, mit tekint a módszer csoportnak: kompakt, gömbszerű tartományt (K-közép, complete linkage), elliptikus valószínűségi komponenst (Gauss-keverék), vagy egy sűrű, összefüggő tartományt (single linkage, DBSCAN).

  (a) Két hosszú, párhuzamos sáv, amelyek távolsága kisebb a hosszuknál. Egy sávon belül a szomszédos pontok közel vannak, a két sáv között viszont rés van, ezért a single linkage és a DBSCAN a sávokat adja. A K-közép és a complete linkage kompakt csoportokat keres; ha a sávok elég hosszúak, a bal és jobb félre bontás SSE-je kisebb, ezért keresztben vágnak. A teljes kovarianciájú Gauss-keverék két vízszintesen elnyújtott komponenssel jól leírja a sávokat; ennek a megoldásnak nagyobb a likelihoodja, de az EM rossz indításból a bal–jobb felosztásban is elakadhat, ezért több indítás kell. A besorolás itt nem bizonytalan.

  (b) Két egymáshoz közeli, kerek, egyenletes sűrűségű csoport. Ez a K-közép, a complete linkage és a Gauss-keverék feltételezéséhez illik, ezek jól szétválasztják. A single linkage-et néhány közeli pontpár a két csoport között összekötheti, és ilyenkor egy nagy klasztert és néhány különálló pontot kapunk. A DBSCAN-nél a két csoport között nincs sűrűségi rés, ezért könnyen egyetlen klaszterré olvadnak. A besorolás a két csoport érintkezésénél bizonytalan.

  (c) Két egymást keresztező, eltérő irányú és szélességű elliptikus felhő, amelyek a közepükön átfednek. Ezt csak a teljes kovarianciájú Gauss-keverék modellezi, mert a komponensek iránya és alakja különbözhet. A távolságalapú módszerek térbeli részekre vágnak, a DBSCAN pedig a sűrű közepen összeolvasztja a két csoportot. A középső átfedésben a besorolás eleve bizonytalan: ott a Gauss-keverék posterior valószínűségei is közel 0.5-ösek, és ezt egy kemény hozzárendelés nem tudja kifejezni.
]

== A klaszterezés validációja

A validáció négy kérdést vizsgál. Az _összehasonlítás_ azt, hogy két felosztás közül melyik hasznosabb; a _szerkezet_ azt, hogy több-e a csoportképződés, mint amit véletlenül várnánk; a _stabilitás_ azt, hogy megmarad-e a felosztás kisebb adat- vagy paraméterváltozásra; a _külső tudás_ azt, hogy van-e független tartalmi értelmezés. A klaszterezés egyenletes véletlen adatban is mindig ad eredményt, ezért az algoritmus által adott címke nem független bizonyíték a csoport létezésére.

=== Külső validáció: Rand-index és ARI

Ugyanazon az $n$ ponton két felosztást hasonlítunk össze, például egy referenciát (szakértői címkéket) és az eredményt. Minden rendezetlen pontpárt egyszer nézünk, összesen $N = binom(n,2)$ párt.

#definicio(name: [Rand-index])[
  Legyen $a$ a mindkét felosztásban együtt lévő, $b$ a mindkét felosztásban külön lévő pontpárok száma. A _Rand-index_ $"RI" = (a + b)/N$.
]
Azonos felosztásoknál $"RI" = 1$, és a címkék átnevezése nem változtat rajta, mert pontpárokat hasonlít, nem címkéket. Hátránya, hogy véletlen felosztásokra is nagy lehet, mert sok pár mindkettőben külön van.

#definicio(name: [Korrigált Rand-index (ARI)])[
  Legyen $A$ a referenciában, $B$ az eredményben együtt lévő pontpárok száma. A klaszterméreteket megőrző véletlen modellben $EE[a] = A B \/ N$, és
  $ "ARI" = (a - EE[a])/(1/2 (A + B) - EE[a]) = (a - A B \/ N)/(1/2(A+B) - A B \/ N). $
]
Azonos felosztásoknál $"ARI" = 1$, a véletlen modellben várható értéke 0, és negatív is lehet. A nyers címkeegyezés félrevezető: $(0,0,1,1)$ és $(1,1,0,0)$ ugyanaz a felosztás, a nyers egyezés mégis 0%, az ARI pedig 1.

#feladat[
  Referencia: ${1,2,3} | {4,5,6}$; eredmény: ${1,2} | {3,4,5,6}$. Számold ki a Rand-indexet és az ARI-t!
]
#megoldas[
  $N = binom(6,2) = 15$. Mindkettőben együtt van $1 2$, $4 5$, $4 6$ és $5 6$, tehát $a = 4$. Csak a referenciában van együtt $1 3$ és $2 3$ (2 pár), csak az eredményben $3 4$, $3 5$ és $3 6$ (3 pár). Mindkettőben külön van $15 - 4 - 2 - 3 = 6 = b$ pár.
  A Rand-index $"RI" = (4 + 6)/15 = 2/3 approx 0.667$.
  Az ARI-hoz $A = 3 + 3 = 6$ (referencia), $B = 1 + 6 = 7$ (eredmény) és $EE[a] = 42/15 = 2.8$, így
  $ "ARI" = (4 - 2.8)/(6.5 - 2.8) = 1.2/3.7 = 12/37 approx 0.324. $
  Ugyanerre a referenciára a $(0,1,0,1,0,1)$ címkesorral $"RI" = 7/15$, de $"ARI" = (2 - 2.4)/(6 - 2.4) = -1/9$, ami rosszabb a véletlennél.
]

=== Belső validáció

*Távolság- és klasztermátrix.* Legyen $A_(i j) = 1$, ha $i$ és $j$ azonos klaszterben van, különben 0. Ha a pontokat klaszterenként rendezve ábrázoljuk a távolság- vagy hasonlóságmátrixot, jó klaszterezésnél blokkos szerkezet látszik: klaszteren belül kicsi a távolság, illetve nagy a hasonlóság. Számszerűen az $i < j$ párok távolságai és $A_(i j)$ értékei között Pearson-korrelációt számolunk, amely jó klaszterezésnél erősen negatív, hasonlóságnál pozitív. Véletlen adatnál nincs éles blokkosodás. Az ábra olvasása előtt tisztázzuk, hogy a szín nagy távolságot vagy nagy hasonlóságot jelent.

*SSE és nullmodell.* Az SSE önmagában keveset mond, mert függ $K$-tól és a skálától. A _nullmodell_ előre rögzített véletlen referencia, például ugyanannyi pont egyenletesen ugyanazon a téglalapon. Sok ilyen véletlen adathalmazt generálunk, és mindegyiken ugyanazzal az eljárással ($K$, skálázás, algoritmus, indításszám) kiszámoljuk az SSE-t. Ha az eredeti SSE a véletlen SSE-k eloszlásához képest szokatlanul kicsi, a választott nullmodellhez képest valódi csoportszerkezet van.

#definicio(name: [Sziluett])[
  Az $i$-edik pontra $a_i$ a saját klaszterének többi pontjától vett átlagos távolsága (kohézió), $b_i$ a többi klaszterhez számolt átlagtávolságok közül a legkisebb (szeparáltság). Ekkor
  $ s_i = (b_i - a_i)/max(a_i, b_i) in [-1, 1]. $
]
Ha $s_i$ közel 1, a pont jól elkülönül; ha közel 0, a két átlagtávolság hasonló, és a pont a határon van; ha $s_i < 0$, egy másik klaszter átlagosan közelebb van, tehát a pont valószínűleg rossz helyen van. A klaszterezés pontszáma az $s_i$ értékek átlaga, és egytagú klaszter sziluettjét szokás szerint 0-nak vesszük. A legnagyobb átlagos sziluett $K$ választására is használható.

#pelda(name: [sziluett egy pontra])[
  A pontok ${0, 1, 5, 6}$, és az $x = 0$ pontot vizsgáljuk. A ${0,1} | {5,6}$ felosztásnál $a = 1$, $b = (5+6)/2 = 5.5$, így $s = 4.5/5.5 approx 0.818$. A ${0,5} | {1,6}$ felosztásnál $a = 5$, $b = (1 + 6)/2 = 3.5$, így $s = (3.5 - 5)/5 = -0.3$, vagyis a pont rossz helyen van.
]

*A sziluett korlátai.* A sziluett a kompakt, elkülönülő klasztereket jutalmazza, de nem minden jó csoportalak ilyen; félholdakra a DBSCAN jó eredményét alulértékelheti. A távolság és a skálázás is megváltoztatja. A zaj kezelése külön döntés: a DBSCAN fenti példájában ($epsilon = 1.1$, $"MinPts" = 3$) egy klaszter és egy zajpont van. Ha a zajt kihagyjuk, csak egy klaszter marad, és a sziluett nem értelmezhető; ha a zajt külön klaszternek vesszük, az más értékelési kérdés. A sziluett mellé ezért meg kell adni a besorolt pontok arányát (itt $5/6 approx 83.3%$) és a zaj kezelésének módját.

Jain és Dubes szerint „The validation of clustering structures is the most difficult and frustrating part of cluster analysis.” Mindig meg kell kérdezni, milyen _külön_ bizonyíték támasztja alá, hogy a kapott csoportosítás hasznos.

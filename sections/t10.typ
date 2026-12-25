#import "../macros.typ": *

= Klaszterezés I.

#vazlat[
  (1) A klaszterezés feladata és céljai, példák; ugyanaz az adat több értelmes felosztást enged. (2) Típusok: particionáló és hierarchikus; kizáró, átfedő, fuzzy; az algoritmusok csoportosítása: középalapú, gráf- és érintkezésalapú, sűrűségalapú, célfüggvényes. (3) A lehetséges klaszterezések száma, másodfajú Stirling-szám bizonyítással (rekurzió és zárt képlet). (4) Elvárt tulajdonságok: skálainvariancia, konzisztencia, gazdagság; Kleinberg lehetetlenségi tétele és bizonyítása. (5) K-közép: algoritmus, célfüggvény, miért az átlag, monotonitás; a mértékegység hatása; kezdőpontok, több indítás, K-means++; $K$ választása (könyök); üres klaszter; kettévágó K-közép; előnyök, hátrányok. (6) Hierarchikus összevonó klaszterezés: dendrogram, klaszterek távolsága (single, complete, average, centroid, Ward), kidolgozott példa, láncképződés, értékelés.
]

== A klaszterezés feladata

#definicio(name: [Klaszterezés])[
  A _klaszterezés_ hasonló rekordok csoportosítása előre megadott osztálycímkék nélkül (felügyelet nélküli tanulás). A csoport neve az eredmény értelmezésekor születik.
]
A feladat megfogalmazásakor el kell dönteni, milyen változókat és milyen hasonlóságot használunk, hány csoportot keresünk, és mire használjuk az eredményt. A klaszterezés lehet önálló feladat (ügyfélszegmentálás), felderítő elemzés (mintázatok, alcsoportok keresése), rendszerezés, vizualizáció vagy tömör leírás (például színkvantálás, 11. tétel). Csoportosíthatunk vásárlókat a vásárlásaik alapján piaci szegmensekre, dokumentumokat kulcsszavak alapján témákra, képeket színek és textúrák alapján a hasonló képek kereséséhez. Ugyanazok az objektumok más attribútumokkal más csoportokat alkotnak, és ugyanaz a pontfelhő is többféleképpen, értelmesen osztható fel, például 2, 4 vagy 6 csoportra. A klaszterszám és a jó eredmény a felhasználási céltól függ; a csoportok léte és a felosztás hasznossága külön kérdés.

=== Klaszterezések típusai

- *Particionáló.* Egyetlen felosztást ad; teljes, kizáró partíciónál minden pont pontosan egy klaszterbe kerül.
- *Hierarchikus.* Egymásba ágyazott klasztereket ad, amelyeket _dendrogram_ ábrázol: levelei az adatpontok, belső csúcsai az összevonások. Egy vízszintes vágás egy felosztást választ ki.
- *Tagság szerint.* Egy klaszterezés lehet _kizáró_ (egy pont egy csoportban), _átfedő_ (egy pont több csoportban) vagy _fuzzy_ (folytonos tagsági fokkal, például 0.8 és 0.2).

=== Az algoritmusok csoportosítása

- *Középalapú* (prototípus-alapú). Minden klasztert egy reprezentáns ír le, és a pont a legközelebbi reprezentánshoz kerül. A _centroid_ a koordinátánkénti átlag, a _medoid_ a klaszter egy tényleges adatpontja. Ilyen a K-közép és a K-medoid.
- *Gráf- és érintkezésalapú.* A csúcsok az adatpontok. Küszöbgráfban él van, ha $d(x,y) <= epsilon$, és a klaszterek az összefüggő komponensek. Súlyozott gráfon közösségeket keresünk, amelyek között is lehetnek élek. Ilyen a single linkage.
- *Sűrűségalapú.* Nagy pontsűrűségű tartományokat kis sűrűségű részek választanak el. Ilyen a DBSCAN (11. tétel).
- *Célfüggvényes.* Minden megengedett felosztáshoz számot rendelünk, és ezt optimalizáljuk, például a csoportok közti legkisebb távolságot növeljük, a csoporton belüli legnagyobb távolságot csökkentjük, vagy a K-középhez hasonlóan az SSE-t minimalizáljuk.

*A jó klaszterezés.* Elsősorban a kitűzött feladathoz legyen hasznos. Egy erős elvárás az _erős szeparáltság_: minden klaszteren belüli távolság kisebb, mint bármely klaszterek közötti. Sok adathalmaz ezt nem teljesíti.

== A lehetséges klaszterezések száma

#definicio(name: [Másodfajú Stirling-szám])[
  $S(n, k)$ egy $n$ elemű halmaz felosztásainak száma $k$ nemüres, címkézetlen részhalmazra. A részek neve és felsorolási sorrendje nem számít: ${1,2} | {3,4}$ és ${3,4} | {1,2}$ ugyanaz.
]
Például az ${1,2,3,4}$ halmazt két csoportra bontva 4 olyan felosztás van, amelyben egy pont egyedül áll (ez a pont négyféle lehet), és 3 olyan, amelyben két pár van (az 1-es pont párja háromféle lehet), így $S(4,2) = 7$. Az összes lehetséges klaszterezés száma tetszőleges számú csoporttal a _Bell-szám_: $B_n = sum_(k=1)^n S(n,k)$.

#tetel(name: [Rekurzió])[
  $S(n, n) = 1$, $S(n, 1) = 1$, $S(n, 0) = 0$ ($n >= 1$), és $1 <= k <= n - 1$-re
  $ S(n, k) = S(n-1, k-1) + k S(n-1, k). $
]
#biz[
  Osztályozzuk az $n$ elemű halmaz $k$ részre bontásait aszerint, hogy az $n$-edik elem egyedül alkot-e részt.
  - Ha egyedül van, a többi $n - 1$ elem $k - 1$ nemüres részre bomlik, és ez a megfeleltetés kölcsönösen egyértelmű. Ez $S(n-1, k-1)$ eset.
  - Ha nincs egyedül, akkor elhagyva továbbra is $k$ nemüres rész marad, vagyis az első $n - 1$ elem egy $k$ részes felosztását kapjuk. Megfordítva, az $n-1$ elem bármely $k$ részes felosztásából az $n$-edik elemet a $k$ rész bármelyikéhez hozzáadva pontosan egy ilyen felosztás keletkezik. A $k$ választás különböző felosztást ad, mert a részek nemüresek és különböző elemeket tartalmaznak, tehát megkülönböztethetők. Ez $k S(n-1, k)$ eset.
  A két eset diszjunkt és lefedi az összeset, így a számok összeadódnak.
]
Például $S(4, 2) = S(3, 1) + 2 S(3, 2) = 1 + 2 dot 3 = 7$.

#tetel(name: [Zárt képlet])[
  $ S(n, k) = 1/k! sum_(j=0)^k (-1)^j binom(k, j) (k - j)^n. $
]
#biz[
  Számoljuk meg a $k$ _címkézett_ nemüres részre bontásokat, vagyis a szürjektív $f: {1, dots, n} -> {1, dots, k}$ függvényeket. Az összes függvény száma $k^n$. Legyen $A_i$ azon függvények halmaza, amelyek az $i$ értéket nem veszik fel; a nem szürjektív függvények száma $|A_1 union dots union A_k|$. $j$ rögzített érték elkerülése $(k - j)^n$ függvényt jelent, és a $j$ értéket $binom(k,j)$-féleképpen választhatjuk, így a szitaformula szerint
  $ \#"szürjekció" = sum_(j=0)^k (-1)^j binom(k,j) (k-j)^n. $
  Minden címkézetlen felosztásból a $k!$ címkézés pontosan $k!$ különböző szürjekciót ad, ezért $k!$-sal osztunk.
]
Nagy $n$-re a $j = 0$ tag dominál, így $S(n,k) approx k^n \/ k!$. Például 25 pont 5 csoportba osztására $S(25, 5) approx 5^25 \/ 120 approx 2.5 dot 10^15$, pontosan $approx 2.44 dot 10^15$. A teljes keresés tehát reménytelen, célzott algoritmus kell.

== Elvárt tulajdonságok és Kleinberg tétele

#definicio(name: [Klaszterezőfüggvény])[
  Legyen $S = {1, dots, n}$ a rögzített pontazonosítók halmaza. A bemenet a páronkénti $d(i,j)$ távolságok táblázata, ahol $d(i,j) = d(j,i)$, $d(i,i) = 0$, és $i != j$ esetén $d(i,j) > 0$; háromszög-egyenlőtlenséget nem követelünk. A _klaszterezőfüggvény_ $f(S, d) = Gamma$, ahol $Gamma$ az $S$ egy partíciója.
]
#definicio(name: [Kleinberg-axiómák])[
  - *Skálainvariancia.* Minden $alpha > 0$-ra $f(S, alpha d) = f(S, d)$, vagyis a mértékegység nem számít.
  - *Konzisztencia.* Legyen $Gamma = f(S, d)$. Ha $d'$-ben az azonos $Gamma$-klaszterbeli pontok távolsága nem nő ($d'(i,j) <= d(i,j)$), a különböző klaszterbelieké nem csökken ($d'(i,j) >= d(i,j)$), akkor $f(S, d') = Gamma$. Ha tehát a klasztereken belül közelebb, kívül távolabb kerülnek a pontok, a felosztás nem változik.
  - *Gazdagság.* Minden $Gamma$ partícióhoz létezik $d$, amelyre $f(S, d) = Gamma$, vagyis minden felosztás elérhető kimenet.
]
Rögzített $k$ klaszterszámot előíró módszertől teljes gazdagságot eleve nem várunk.

#pelda(name: [Single linkage három megállítási szabállyal])[
  #table(
    columns: 3,
    [*Megállás*], [*Teljesül*], [*Elvész*],
    [pontosan $k$ klaszter], [skálainvariancia, konzisztencia], [gazdagság],
    [él, ha $d <= r$, $r$ rögzített], [gazdagság, konzisztencia], [skálainvariancia],
    [él, ha $d <= alpha dot max d$], [skálainvariancia, gazdagság], [konzisztencia],
  )
  Rögzített $r = 2$ küszöbnél a 0, 1, 5 pontokra ${0,1} | {5}$ adódik; minden távolságot tízszerezve (0, 10, 50) a felosztás ${0} | {10} | {50}$-ra változik. Relatív küszöbnél, $alpha = 0.5$ mellett legyen $d(P,Q) = 6$ és $d(P,R) = d(Q,R) = 10$. A küszöb 5, így minden pont külön klaszter. Ha a klaszterek közti $P R$ és $Q R$ távolságot 20-ra _növeljük_, ami a konzisztencia szerint nem változtathatna a felosztáson, a küszöb 10 lesz, és a változatlan $P Q$ él bekerül: ${P, Q} | {R}$.
]

#tetel(name: [Kleinberg lehetetlenségi tétele])[
  $n >= 2$ pontra nem létezik olyan klaszterezőfüggvény, amely egyszerre skálainvariáns, konzisztens és gazdag.
]
A bizonyítás kulcsa a finomítás fogalma. $Gamma_0$ a $Gamma_1$ _finomítása_, ha $Gamma_0$ minden klasztere $Gamma_1$ valamelyik klaszterének része. Egy partíciócsalád _antilánc_, ha nincs benne két különböző elem, amelyek közül az egyik a másik finomítása.

#allitas[
  Skálainvariáns és konzisztens $f$ értékkészlete antilánc.
]
#biz[
  Indirekt tegyük fel, hogy $Gamma_0 != Gamma_1$ mindkettő elérhető, $f(d_0) = Gamma_0$, $f(d_1) = Gamma_1$, és $Gamma_0$ a $Gamma_1$ finomítása. Konstruálunk egy $d$ távolságot, amelyre a két tulajdonság szerint egyszerre $f(d) = Gamma_0$ és $f(d) = Gamma_1$, ami ellentmondás. Legyen
  $ d(i,j) = cases(epsilon & "ha" i\, j "egy" Gamma_0"-klaszterben vannak", 1 & "ha egy" Gamma_1"-klaszterben, de különböző" Gamma_0"-klaszterben", b & "ha különböző" Gamma_1"-klaszterben"), $
  ahol $epsilon = (min d_0)/(max d_0)$ és $b = (max d_1)/(min d_1) >= 1$.
  - *$f(d) = Gamma_0$.* Tekintsük a $c' d_0$ skálázást, $c' = 1/max d_0$ mellett; skálainvariancia miatt $f(c' d_0) = Gamma_0$. Minden távolsága $[epsilon, 1]$-ben van. $Gamma_0$-klaszteren belül $d = epsilon <= c' d_0$, kívül $d in {1, b} >= 1 >= c' d_0$, így konzisztencia miatt $f(d) = Gamma_0$.
  - *$f(d) = Gamma_1$.* Tekintsük a $c d_1$ skálázást, $c = 1/min d_1$ mellett; minden távolsága $[1, b]$-ben van, és $f(c d_1) = Gamma_1$. $Gamma_1$-klaszteren belül $d in {epsilon, 1} <= 1 <= c d_1$, kívül $d = b >= c d_1$, így konzisztencia miatt $f(d) = Gamma_1$.
]
#biz(name: [a tételé])[
  Gazdagság esetén minden partíció elérhető, köztük a csupa egyelemű klaszterből álló partíció és egy tőle különböző partíció, például az összes pontot egy klaszterbe tevő. Az előbbi az utóbbi finomítása, tehát az értékkészlet nem antilánc, ellentmondásban az állítással. A dia ábrája ugyanezt $n = 6$-ra a hat egyelemű és egy $4 + 2$-es felosztással mutatja.
]
A tétel metrikus távolságokra korlátozva is igaz, és a konzisztencia gyengítése finomítás-konzisztenciára, amelyben a felosztás finomodhat, sem oldja fel. A tétel üzenete, hogy nincs tökéletes klaszterezés: minden módszer valamilyen kompromisszumot köt.

== K-közép (K-means)

#definicio(name: [K-közép algoritmus])[
  Adott $n$ pont $RR^d$-ben és a $K$ klaszterszám.
  0. *Inicializálás.* $K$ kezdő centroidot választunk.
  1. *Hozzárendelés.* Minden pont a hozzá legközelebbi centroid klaszterébe kerül.
  2. *Frissítés.* Minden centroid a klaszterébe tartozó pontok átlaga lesz.
  Az 1–2. lépést addig ismételjük, amíg a hozzárendelés (vagy a centroidok) nem változik.
]
#definicio(name: [A K-közép célfüggvénye])[
  $ J = "SSE" = sum_(j=1)^K sum_(x_i in C_j) ||x_i - mu_j||_2^2, $
  ahol $C_j$ a $j$-edik klaszter és $mu_j$ a centroidja.
]

#allitas(name: [miért az átlag a centroid?])[
  Rögzített $C$ klaszterre, ha $overline(x)$ a pontjainak átlaga és $c$ tetszőleges,
  $ sum_(x in C) ||x - c||^2 = sum_(x in C) ||x - overline(x)||^2 + |C| dot ||overline(x) - c||^2. $
  Így rögzített tagság mellett az SSE-t az átlag minimalizálja.
]
#biz[
  $||x - c||^2 = ||(x - overline(x)) + (overline(x) - c)||^2 = ||x - overline(x)||^2 + 2 (x - overline(x))^T (overline(x) - c) + ||overline(x) - c||^2$. Összegezve a középső tag eltűnik, mert $sum_(x in C) (x - overline(x)) = 0$. Az első tag $c$-től független, a második nemnegatív, és pontosan $c = overline(x)$-nél nulla.
]

#allitas[
  A K-közép minden lépésben legfeljebb csökkenti az SSE-t, és véges sok lépésben megáll; a kapott megoldás nem feltétlenül globálisan optimális.
]
#biz[
  A hozzárendelésnél rögzített centroidok mellett minden pont a legkisebb négyzetes távolságú centroidot választja, ami tagonként nem növeli az SSE-t. A frissítésnél rögzített tagság mellett az átlag az optimális az előző állítás szerint. Az SSE tehát monoton nem nő. A lehetséges hozzárendelések száma véges, és rögzített holtversenykezelés mellett egy hozzárendelés nem ismétlődhet úgy, hogy közben az SSE szigorúan csökkent, így az algoritmus megáll. Lokális optimumban azonban elakadhat.
]
Más távolsághoz más középpont- vagy frissítési szabály kell, például abszolút távolsághoz a medián, K-medoidnál egy adatpont.

#feladat[
  $K = 2$, kezdő centroidok $c_1 = (0.5, 0.25)$, $c_2 = (1.25, 0.75)$. A pontok: $x = 0.25$: $y = 0.25, 0.5$; $x = 0.5$: $y = 1$; $x = 0.75$: $y = 0.25, 0.5$; $x = 1$: $y = 0.5, 1$; $x = 2$: $y = 0.5, 1$; $x = 2.5$: $y = 0.25, 0.5, 1$. Futtasd a K-közepet a megállásig!
]
#megoldas[
  *1. hozzárendelés.* Négyzetes távolságokat számolunk, mert a gyökvonás a sorrendet nem változtatja. A határ a $c_1 c_2$ szakasz felezőmerőlegese (#fref(<fig-kmeans>) ábra): $||p - c_1||^2 = ||p - c_2||^2$ átrendezve $2 p^T (c_2 - c_1) = ||c_2||^2 - ||c_1||^2$, azaz $1.5 x + y = 1.8125$; alatta $C_1$, fölötte $C_2$ van.
  #align(center, table(
    columns: 8,
    [*pont*], [$d_1^2$], [$d_2^2$], [], [*pont*], [$d_1^2$], [$d_2^2$], [],
    [(0.25, 0.25)], [0.0625], [1.25], [$C_1$], [(1, 1)], [0.8125], [0.125], [$C_2$],
    [(0.25, 0.5)], [0.125], [1.0625], [$C_1$], [(2, 0.5)], [2.3125], [0.625], [$C_2$],
    [(0.5, 1)], [0.5625], [0.625], [$C_1$], [(2, 1)], [2.8125], [0.625], [$C_2$],
    [(0.75, 0.25)], [0.0625], [0.5], [$C_1$], [(2.5, 0.25)], [4], [1.8125], [$C_2$],
    [(0.75, 0.5)], [0.125], [0.3125], [$C_1$], [(2.5, 0.5)], [4.0625], [1.625], [$C_2$],
    [(1, 0.5)], [0.3125], [0.125], [$C_2$], [(2.5, 1)], [4.5625], [1.625], [$C_2$],
  ))
  $C_1$-be 5, $C_2$-be 7 pont kerül.

  *1. frissítés.* $mu_1 = ((0.25 + 0.25 + 0.5 + 0.75 + 0.75)/5, (0.25 + 0.5 + 1 + 0.25 + 0.5)/5) = (0.5, 0.5)$ és $mu_2 = (13.5/7, 4.75/7) approx (1.9286, 0.6786)$. A $c_2$ messze jobbra mozdult, mert a jobb oldali hat pont húzza.

  *2. hozzárendelés.* Most az $(1, 0.5)$ és az $(1, 1)$ pont $mu_1$-hez van közelebb, például $(1, 0.5)$-re $0.25$ a $approx 0.894$-gyel szemben, így átkerülnek. $C_1$-ben 7, $C_2$-ben 5 pont van.

  *2. frissítés.* $C_1$-ben $Sigma x = 4.5$, $Sigma y = 4$, így $mu_1 = (0.643, 0.571)$; $C_2$-ben $Sigma x = 11.5$, $Sigma y = 3.25$, így $mu_2 = (2.30, 0.65)$. Mindkét centroid jobbra mozdul, mert $C_1$ két jobb oldali pontot kapott, $C_2$ pedig elvesztette a két bal szélsőt.

  *3. hozzárendelés.* A hozzárendelés nem változik, az algoritmus megáll. A két klaszter az $x <= 1$ és az $x >= 2$ pontokból áll, és $"SSE" = 109/56 approx 1.946$. Minden pont a saját centroidjához van közelebb, mert a két csoport között, $x = 1$ és $x = 2$ között nagy rés van, a centroidok pedig a csoportok közepén ülnek.
]

#abra(plot("t10-kmeans"))[A feladat K-közép futása. (a) A kezdő centroidok és az első hozzárendelés; a szaggatott egyenes a két centroid felezőmerőlegese. (b) A megállás utáni állapot; a vékony vonal a centroidok útja.] <fig-kmeans>

*Kézi számolás.* A K-közép egy futását a következő lépésekben végezzük.
+ Pontonként táblázatba írjuk a $d_1^2, dots, d_K^2$ értékeket, és a minimum dönt. Gyorsabb, ha felírjuk a felezőmerőlegest, és csak a határ közeli pontokat számoljuk.
+ Klaszterenként kiszámoljuk $Sigma x$-et, $Sigma y$-t és a darabszámot; az átlag az új centroid.
+ Addig ismételjük, amíg a hozzárendelés változik.
+ A végén kiszámoljuk az SSE-t klaszterenként $sum ||x - mu||^2$-ként, vagy koordinátánként $sum x^2 - n overline(x)^2$-ként.

=== Mértékegység és skálázás

Legyen A ügyfél 30 éves, 300 000 Ft jövedelemmel, B 40 éves, 310 000 Ft jövedelemmel. Ekkor $d^2(A,B) = 10^2 + 10000^2$, vagyis a jövedelem teljesen elnyomja az életkort. Ezer forintban mérve $d^2 = 10^2 + 10^2 = 200$, és a két változó egyenlő súllyal számít. A változónkénti skálázás nem azonos minden távolság közös szorzásával, ami a skálainvariancia tárgya, hanem a geometriát változtatja meg, így a klaszterezést is.

=== Kezdőpontok, több indítás, $K$ választása

A K-közép különböző kezdő centroidokból különböző stabil felosztásokhoz, lokális optimumokhoz juthat. Ezért többször futtatjuk eltérő kezdőpontokkal, és azonos $K$ mellett a legkisebb SSE-jű futást választjuk. A _K-means++_ inicializálásnál az első centroid egy véletlen adatpont; a további centroidok választásakor egy pont azzal a valószínűséggel kerül sorra, amely a legközelebbi már választott centroidtól vett négyzetes távolságával arányos. Így a kezdőpontok jellemzően szétszórtak.

*$K$ választása.* $K$ a felhasználási célhoz igazodik; több értéket próbálunk, mindegyiket több indítással. Az optimális SSE $K$ növelésével nem nő, és $K = n$-nél 0, ezért a puszta SSE mindig több klaszter felé tolna. A _könyökszabály_ szerint ott választjuk $K$-t, ahol az SSE csökkenése jelentősen lelassul. A fenti 12 ponton a minimális SSE $K = 1, 2, 3, 4$-re $9.974, 1.946, 1.380, 0.964$. A csökkenés $8.03$, majd $0.57$ és $0.42$, tehát a könyök $K = 2$-nél van. A könyök nem mindig létezik, vagy nem egyértelmű; alternatíva a sziluett (11. tétel).

*Üres klaszter.* Előfordulhat, hogy egy centroidhoz egy pont sem kerül, például egy $c_3 = (4,4)$ kezdőpont a fenti adatoktól messze. Az üres halmaznak nincs átlaga, ezért külön szabály kell: az új centroid lehet egy nagy hibájú pont, vagy a legnagyobb SSE-jű klaszter egy pontja. Az újraindítást és a holtversenykezelést következetesen rögzítjük.

*Kettévágó K-közép* (bisecting). Egyetlen klaszterből indulunk. Kiválasztunk egy klasztert, a legnagyobbat vagy a legnagyobb SSE-jűt, és azon $K = 2$-vel, több indítással futtatunk K-közepet, a többi klasztert változatlanul hagyva. Ezt addig ismételjük, amíg $K$ klaszter lesz. A kapott centroidok egy teljes K-közép futtatás kezdőpontjai is lehetnek. A módszer kevésbé érzékeny a kezdőpontokra, és hierarchiát is ad.

=== Milyen szerkezetnek kedvez?

A K-közép a centroidokhoz vett négyzetes távolságot minimalizálja, ezért a klaszterek a centroidok Voronoi-cellái: konvexek és hasonló kiterjedésűek. Kompakt, hasonló méretű csoportokra jó választás. A következő esetekben félrevezető lehet.
- *Eltérő méret.* Az SSE csökkenthető a nagy csoport felosztásával és a kicsik összevonásával.
- *Eltérő sűrűség.* A középpontok nem a sűrűségi határokat keresik.
- *Nem gömbszerű alak.* Elnyújtott, kanyargó vagy félhold alakú csoportot egy centroid nem ír le jól, és a K-közép keresztben vághat.
- *Kiugró pontok.* Az átlag érzékeny rájuk.
Nagyobb $K$-val egy összetett csoport több kompakt részre bontható, de a részek összekapcsolásához külön szabály kell. A módszer előnye, hogy egyszerű, gyors ($O(n K d)$ iterációnként), és jól skálázódik.

#abra(placement: none, diagram("t10-kmeans-shapes"))[A feladat öt adathalmaza; a pontok egyenletesen töltik ki a rajzolt alakzatokat.] <fig-kmeans-shapes>

#feladat[
  Vázold a klaszterhatárokat és a végső centroidokat euklideszi távolsággal (#fref(<fig-kmeans-shapes>) ábra)! (a) egyetlen kör alakú, egyenletes felhő, $K = 2$; (b) két egyforma, egymástól távoli kör, $K = 3$; (c) két egyforma, egymást érintő kör, $K = 3$; (d) két egymás feletti, vízszintesen elnyújtott ellipszis, $K = 2$; (e) egy nagy kör, felette két kicsi, $K = 3$. Hol lehet több stabil megoldás? Melyik csökkentheti jobban az SSE-t?
]
#megoldas[
  Mindig az SSE-t, vagyis a centroidokhoz vett négyzetes távolságok összegét mérlegeljük. Stabil az a felosztás, amelyben minden pont a saját centroidjához van a legközelebb, és minden centroid a saját pontjainak átlaga.
  (a) A kört egy átmérő két félkörre vágja, a két centroid a félkörök súlypontjában van. Szimmetria miatt bármely átmérő egyformán jó SSE-t ad, tehát végtelen sok stabil megoldás van.
  (b) Három centroid jut két csoportra, ezért az egyik kör két félre bomlik, a másik egy centroidot kap. Hogy melyik kör bomlik ketté, az indításon múlik, és a két megoldás SSE-je szimmetria miatt egyenlő. Ha a két kör nem egyforma, a nagyobb csoport kettévágása csökkenti jobban az SSE-t.
  (c) A két érintkező kör nem válik el élesen. A diák megoldásában a két külső centroid a körök külső részén, a harmadik az érintkezési pontnál van, így a sík három függőleges sávra oszlik, és a középső sáv mindkét körből kap pontokat. A szomszédos csoportok határán összevont középső klaszter csökkentheti a teljes hibát.
  (d) A természetes felosztás, a felső és az alsó ellipszis, stabil, de a diák szerint csak _lokális_ minimum. Ha az ellipszisek elég hosszúak és közel vannak egymáshoz, a keresztirányú, bal és jobb félre bontó felosztás SSE-je kisebb, és ez a _globális_ minimum. A K-közép tehát itt optimumban sem a kívánt csoportokat adja.
  (e) A _globális_ minimumban mindhárom csoport saját centroidot kap. Egy _lokális_ minimumban a nagy kör két centroidot kap, és kettévágjuk, a két kis kör pedig egyetlen közös centroidon osztozik, amely a kettő között, a semmiben áll. Ezt rossz indítás okozhatja, és több indítással, az SSE összevetésével kiszűrhető.
  A rajz csak intuíciót ad; egzakt optimumot csak a teljes pontadatból igazolhatunk.
]

== Hierarchikus klaszterezés

A hierarchikus klaszterezés egymásba ágyazott klasztereket hoz létre. Az _összevonó_ (agglomeratív) változat sok kis klaszterből egyre nagyobbakat készít, a _felosztó_ (divizív) változat nagy klasztereket bont kisebbekre, például kettévágó K-középpel. A dendrogram vágásával választjuk ki a részletességet.

#definicio(name: [Összevonó hierarchikus klaszterezés])[
  Kezdetben minden pont külön klaszter, és kiszámoljuk a páronkénti távolságmátrixot. Minden lépésben a két legközelebbi klasztert összevonjuk, és frissítjük az új klaszter távolságát a többitől. A teljes hierarchiához addig ismételjük, amíg egy klaszter marad.
]
A döntő kérdés, hogy mit jelent két klaszter távolsága; ezt a _kapcsolási szabály_ adja meg.
#table(
  columns: (auto, 1fr),
  [*Módszer*], [*$A$ és $B$ távolsága*],
  [single linkage (MIN)], [a két legközelebbi pontjuk távolsága],
  [complete linkage (MAX)], [a két legtávolabbi pontjuk távolsága],
  [average linkage], [az összes $A$–$B$ pontpár távolságának átlaga],
  [centroidmódszer], [a két centroid euklideszi távolsága],
  [Ward-módszer], [a belső SSE növekedése az összevonáskor: $Delta"SSE"(A,B) = (|A| |B|)/(|A| + |B|) ||mu_A - mu_B||^2$],
)
A Ward-képlet a centroidra vonatkozó fenti felbontásból jön: az összevont klaszter SSE-je a két régi SSE és a két centroid közös centroidtól vett eltérésének súlyozott négyzete.

#pelda(name: [Ward])[
  Legyen $A = {(0,0), (0,2)}$, $B = {(3,0), (3,2)}$, $C = {(9,0), (9,2)}$; kezdetben $"SSE" = 3 dot 2 = 6$. $A$ és $B$ összevonásakor $Delta = (2 dot 2)/4 dot 3^2 = 9$, és az új SSE 15; $B$ és $C$ összevonásakor $Delta = 1 dot 6^2 = 36$. A Ward-módszer tehát $A$-t és $B$-t vonja össze.
]

#feladat[
  Rajzold meg a single és a complete linkage dendrogramját! A mátrix _hasonlóságot_ tartalmaz (nagyobb érték = szorosabb kapcsolat):
  #align(center, table(
    columns: 6,
    [], [*1*], [*2*], [*3*], [*4*], [*5*],
    [*1*], [1], [0.15], [0.60], [0.15], [0.95],
    [*2*], [0.15], [1], [0.50], [0.20], [0.20],
    [*3*], [0.60], [0.50], [1], [0.05], [0.70],
    [*4*], [0.15], [0.20], [0.05], [1], [0.85],
    [*5*], [0.95], [0.20], [0.70], [0.85], [1],
  ))
]
#megoldas[
  Hasonlóságnál minden fordítva működik: a _legnagyobb_ hasonlóságú párt vonjuk össze. Single linkage-nél két klaszter hasonlósága a legnagyobb pontpár-hasonlóság (max), complete linkage-nél a legkisebb (min).

  *Közös első lépés.* $s(1,5) = 0.95$ a maximum, így ${1} + {5} -> {1,5}$. A frissítéshez ${1,5}$ és a 2 között az eredeti értékek 0.15 és 0.20, így single linkage-nél 0.20, complete-nél 0.15; a 3-mal 0.60 és 0.70, így single 0.70, complete 0.60; a 4-gyel 0.15 és 0.85, így single 0.85, complete 0.15.

  *Single linkage.* A maximum $s({1,5}, 4) = 0.85$, így 0.85-ön ${1,4,5}$ keletkezik. Ezután $s({1,4,5}, 3) = max(0.70, 0.05) = 0.70$ a legnagyobb, így 0.70-en ${1,3,4,5}$ jön létre. Végül a 2-es 0.50-en csatlakozik, mert a legnagyobb hasonlósága a 3-mal vett 0.50. A szintek: 0.95; 0.85; 0.70; 0.50.

  *Complete linkage.* A maradék hasonlóságok: ${1,5}$–2: 0.15; ${1,5}$–3: 0.60; ${1,5}$–4: 0.15; 2–3: 0.50; 2–4: 0.20; 3–4: 0.05. A maximum 0.60, így ${1,3,5}$ keletkezik. Frissítés után ${1,3,5}$–2: $min(0.15, 0.50) = 0.15$, ${1,3,5}$–4: $min(0.15, 0.05) = 0.05$, 2–4: 0.20. A maximum 0.20, így ${2,4}$ jön létre. Végül ${1,3,5}$ és ${2,4}$ hasonlósága $min(0.15, 0.05, 0.20, 0.50, dots) = 0.05$. A szintek: 0.95; 0.60; 0.20; 0.05.

  A két eredmény (#fref(<fig-dendrogram>) ábra) azért tér el, mert a 4-es pont az 5-össel erősen (0.85), az 1-essel gyengén (0.15) hasonlít. A single linkage-nek egyetlen erős pár elég, a complete linkage-nél a leggyengébb keresztpár dönt.
]

#abra(plot("t10-dendrogram"))[A feladat dendrogramjai. A függőleges tengely a hasonlóság, amely felfelé csökken; egy vízszintes vágás egy felosztást ad.] <fig-dendrogram>

*A dendrogram értelmezése.* A magasság az összevonás szintje: távolságnál felfelé nő, hasonlóságnál csökken. Egy vízszintes vágás a megmaradó ágak szerint csoportosít. A levelek vízszintes távolsága nem az adatpontok távolsága.

*A kapcsolási szabály hatása.* A szabályok különböző szerkezeteknek kedveznek.
- *Single linkage.* Egyetlen közeli pontpár elég két csoport összekapcsolásához, ezért hosszú, nem gömbszerű csoportokat, például félholdakat is egyben tart. _Láncképződésre_ viszont hajlamos: néhány köztes pont két sűrű csoportot összeköthet, és egy távoli pont külön klaszterként maradhat.
- *Complete linkage.* A legtávolabbi keresztpár számít, ezért kevésbé láncol, és kompakt csoportokat ad. A szélső pontok azonban erősen befolyásolják, és a hosszú alakzatokat, például a félholdakat szétvághatja.
- *Average linkage.* Minden keresztpár beleszámít, ezért a kettő közötti kompromisszum.

#abra(placement: none, plot("t10-linkage-datasets"))[A feladat három adathalmaza.] <fig-linkage-data>

#feladat[
  Mindhárom adathalmazon két klasztert kérünk ($K = 2$), euklideszi távolsággal (#fref(<fig-linkage-data>) ábra). Vázold a K-közép, a single és a complete linkage felosztását! Mi történik a félholdakkal, az összekötő pontokkal és a távoli ponttal?
]
#megoldas[
  (a) Két kompakt, jól elkülönülő csoportnál mindhárom módszer a két csoportot adja, mert itt minden szempont, a centroidtávolság, a legközelebbi és a legtávolabbi pontpár is ugyanazt a felosztást jutalmazza.

  (b) A K-közép két konvex Voronoi-cellára vág, ezért a félholdakat keresztben elvágja, és mindkét klaszterbe mindkét félholdból kerülnek pontok. A single linkage a félholdakat egyben tartja, mert egy félholdon belül a szomszédos pontok közel vannak, a két félhold legközelebbi pontjai pedig távolabb. A complete linkage a legtávolabbi pontpárt nézi, ezért kis átmérőjű, kompakt részeket részesít előnyben, és a hosszú félholdakat szintén felbontja.

  (c) A single linkage-nél az összekötő pontok láncot alkotnak, amely alacsony szinten összeköti a két sűrű csoportot. A távoli pont kerül legkésőbb egy klaszterbe, így $K = 2$ mellett az egyik klaszter a távoli pont egymagában, a másik minden más pont. A K-közép a két sűrű csoportot választja szét, a láncot nagyjából a felénél vágja el, a távoli pont pedig a közelebbi centroidhoz kerül, és azt kissé maga felé húzza. A complete linkage-nél sem lánc, sem egyetlen távoli pont nem marad külön: jellemzően a két oldalt választja szét, és a távoli pont az egyik oldalhoz kerül, megnövelve annak átmérőjét.
]

*Értékelés.* A szokásos eljárás a mohó összevonásokat nem vonja vissza. A teljes hierarchia rendszertani (taxonómiai) feladatnál hasznos lehet, a klaszterszám a dendrogram ismeretében utólag választható, és nem kell kezdőpont. A módszer K-középpel kombinálható: egy kisebb mintán talált csoportok centroidjai kezdőpontok lehetnek. A naiv eljárás $O(n^3)$ időt igényel, az optimalizált változatok $O(n^2)$ időt és memóriát; nagy $n$-re a távolságmátrix miatt drága.

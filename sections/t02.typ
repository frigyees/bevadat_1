#import "../macros.typ": *

= Adatfeltárás, hasonlósági mértékek

#vazlat[
  (1) A felderítő elemzés célja; összegző statisztikák (helyzet, szóródás, kovariancia, korreláció) és egyszerű ábrák (szórásdiagram, hisztogram, boxplot). (2) Adatelőkészítés az értékek, a sorok és az oszlopok szintjén: mintavételezés, aggregáció, az attribútumszám csökkentése, skálázás, logaritmizálás, diszkretizálás, one-hot kódolás. (3) Hasonlóság és különbözőség, a metrika axiómái. (4) Attribútumonkénti távolságok típusonként, aggregálás. (5) A Minkowski-távolság és speciális esetei; Mahalanobis-távolság. (6) Koszinusz-hasonlóság; bináris vektorokra SMC, Jaccard, Hamming. (7) Vegyes típusú rekordok. (8) Idősorok távolsága: DTW dinamikus programozással.
]

== Felderítő adatelemzés

A felderítő elemzés a CRISP-DM adatmegértési fázisához tartozik. Azt kérdezi, melyek a fontos változók, látszik-e érdekes mintázat, és van-e orvosolandó probléma, például hiányzó adat vagy outlier. Eszközei az összegző statisztikák és az egyszerű ábrák.

=== Összegző statisztikák

*Helyzet.* Kategorikus változónál gyakoriságokat és móduszt (a leggyakoribb értéket) adunk meg. Numerikus változó helyzetét átlaggal, mediánnal és kvantilisekkel írjuk le. A _medián_ az 50%-os kvantilis: a rendezett $x_((1)) <= dots <= x_((m))$ mintára $m = 2r + 1$ esetén $x_((r+1))$, $m = 2r$ esetén $(x_((r)) + x_((r+1)))/2$. Percentilisekre többféle interpolációs konvenció létezik. Gyakori az ötszámos összegzés: minimum, 25., 50. és 75. percentilis, maximum. Az átlag érzékeny a kiugró értékekre, a medián robusztusabb: $(1, 2, 3, 100)$ átlaga 26.5, mediánja 2.5.

*Szóródás.* Egy $X_1, dots, X_m$ mintán a következő mértékeket használjuk.
- A _terjedelem_ (range) $max - min$.
- A _tapasztalati szórásnégyzet_ $S_X^2 = 1/(m-1) sum_(i=1)^m (X_i - overline(X))^2$, a szórás ennek gyöke. Kiugró értékekre érzékeny.
- Az _átlagos abszolút eltérés_ $1/m sum_(i=1)^m |X_i - overline(X)|$.

*Kovariancia és korreláció.* A $j$-edik és a $k$-adik oszlop _tapasztalati kovarianciája_ és _korrelációja_
$ q_(j k) = 1/(m-1) sum_(i=1)^m (X_(i j) - overline(X)_j)(X_(i k) - overline(X)_k), quad r_(j k) = q_(j k) / (s_j s_k). $
A $q_(j k)$ értékekből a szimmetrikus kovarianciamátrix, az $r_(j k)$ értékekből a korrelációs mátrix épül fel. Mindkettő _lineáris_ összefüggést mér, és kiugró értékekre nem robusztus; ilyenkor rangkorreláció (Spearman, Kendall) használható helyettük.

=== Egyszerű vizualizációk

- *Szórásdiagram* (scatter plot). A rekordokat két vagy három kiválasztott attribútum szerint pontként ábrázolja. Szín, alak és méret további dimenziókat kódolhat; összesen kb. 5–6 dimenzió fér el, de 4 fölött az ábra nehezen olvasható.
- *Hisztogram.* Numerikus változó eloszlását mutatja: az értékeket csoportokba osztja, és a csoportba esők számát vagy sűrűségét ábrázolja (diszkretizált tapasztalati sűrűség). Kategorikus változóra oszlopdiagramot, két változó együttes eloszlására kétdimenziós hisztogramot használunk.
- *Boxplot* (Tukey). A doboz az alsó és a felső kvartilis ($Q_1$, $Q_3$) között helyezkedik el, benne a medián; $"IQR" = Q_3 - Q_1$. A bajuszok a $[Q_1 - 1.5 "IQR", Q_3 + 1.5 "IQR"]$ tartományba eső legszélső adatpontig érnek, az ezen kívüli pontokat outlierként külön jelöljük.

== Adatelőkészítés

#table(
  columns: (auto, 1fr),
  [*Szint*], [*Teendők*],
  [Értékek], [hibák azonosítása és javítása, hiányzó értékek pótlása (1. tétel)],
  [Sorok], [duplikátumok törlése, outlierek detektálása, mintavételezés, aggregáció],
  [Oszlopok], [változókiválasztás, dimenziócsökkentés, új változók, transzformáció, skálázás, diszkretizálás, one-hot kódolás],
)

=== Mintavételezés és aggregáció

#kieg[A tételsor kulcsszava; a diasor csak említi.]

*Mintavételezés.* A teljes adat helyett egy részhalmazzal dolgozunk, mert a teljes adat feldolgozása drága, vagy mert részhalmazokat (tanító- és teszthalmazt) kell képezni. A minta akkor jó, ha _reprezentatív_, vagyis a vizsgált tulajdonságok szempontjából hasonlít a teljes adatra. Egyszerű véletlen mintát vehetünk visszatevés nélkül vagy visszatevéssel (bootstrap, 9. tétel). _Rétegzett_ mintavételnél csoportonként (például osztályonként) külön mintázunk, így a ritka csoportok aránya megmarad. Időbeli adatnál a felosztás az időrendet követi.

*Aggregáció.* Több rekordot vagy attribútumot egyetlenbe vonunk össze, például napi eladásokból havi összeget, városi adatokból megyeit képzünk. Így kevesebb az adat, kisebb a zaj, stabilabbak az értékek (az átlagok kevésbé szórnak), és magasabb szintű nézőpontot kapunk. Az ára az, hogy a részletek elvesznek.

=== Az attribútumok számának csökkentése

*Indokok.* Kevesebb attribútummal gyorsabb a futás, kisebb a tárigény, könnyebb az ábrázolás és az értelmezés. Emellett a _dimenzió átka_ (12. tétel) miatt nagy dimenzióban a legtöbb modell rosszul teljesít.

*Módszerek.* Elhagyhatjuk a redundáns oszlopokat (például az árat és a rögzített kulccsal számolt áfát), kiszűrhetjük az irreleváns oszlopokat, összevonhatunk oszlopokat, bevezethetünk jobb attribútumokat, vagy dimenziócsökkentő módszert (PCA, ICA) alkalmazhatunk. $d$ változónak $2^d$ részhalmaza van, ezért a teljes keresés drága. A nagy korreláció önmagában nem kötelező törlési szabály. A kiválasztást validációval ellenőrizzük, az illesztést csak a tanítóadaton végezzük.

*Új attribútumok* (feature extraction, feature engineering). Sokszor kifejezőbb változót keresünk, ami háttértudást igényel. Képfeldolgozásnál például a nyers pixelek helyett az „on” pixelek befoglaló téglalapjának helyzetét és a pixelek számát, tömeg és térfogat helyett pedig a sűrűséget használhatjuk.

=== Skálázás és transzformációk

A skála minden távolságra épülő modellnél (kNN, klaszterezés) és a regularizált modelleknél számít.
- *Min–max skálázás.* $x' = (x - min_"train")/(max_"train" - min_"train")$ a tanítóhalmaz tartományát $[0,1]$-be viszi. A minimum és a maximum miatt érzékeny a kiugró értékekre, és új adat kieshet $[0,1]$-ből.
- *Standardizálás.* $z = (x - overline(x)_"train")/s_"train"$. Ez is érzékeny a kiugró értékekre, és nem teszi normálissá az eloszlást.
- *Logaritmizálás.* Pozitív, erősen jobbra ferde változónál (például jövedelemnél) hasznos. A logaritmikus különbség arányt fejez ki: $log a - log b = log(a/b)$. Csökkentheti a ferdeséget, de normalitást nem garantál, és csak $x > 0$-ra értelmezett.

A skálázás beállításait (minimum, maximum, átlag, szórás) csak a tanítóhalmazból számoljuk.

#feladat[
  Hogyan transzformálnád egy embert leíró attribútumvektor változóit, ha a komponensek: magasság (1.5–1.8 m), súly (40–120 kg), éves jövedelem (10 ezer–1 millió \$)?
]
#megoldas[
  A nyers értékek nagyságrendje nagyon eltér, így bármely távolságban a jövedelem dominálna: egy 1000 \$-os eltérés több ezerszer nagyobb, mint a teljes magasságtartomány. Ezért mindhárom változót közös skálára hozzuk min–max skálázással:
  $ x'_1 = (x_1 - 1.5)/0.3, quad x'_2 = (x_2 - 40)/80, quad x'_3 = (log_10 x_3 - 4)/2. $
  A jövedelmet előbb logaritmizáljuk, mert a jövedelemre „csökkenő határhaszon” érvényes: 10 000 \$ növekedés mást jelent annak, aki 50 000 \$-t keres, és annak, aki 500 000-et. A logaritmus után az eltérés arányt mér, és a ferde eloszlás is kiegyenlítettebb lesz. A $log_10 x_3$ értékkészlete $[4, 6]$, ezt skálázzuk $[0,1]$-re.
]

=== Diszkretizálás és one-hot kódolás

*Diszkretizálás* (binning). Folytonos változóból diszkrétet képzünk. Erre akkor van szükség, ha az algoritmus diszkrét változót igényel (asszociációs szabályok, a naiv Bayes gyakorisági becslése); emellett csökken a tárigény, gyorsul a futás, és az adat letisztultabb lesz (alacsony, közepes, magas). A határokat többféleképpen választhatjuk: egyenletes (ekvidisztáns) felosztással, egyenlő darabszámú csoportokkal a kvantilisek mentén, vagy kiválasztott kvantiliseknél (10, 30, 70, 90). Ha az értékkészletben nagy, ritkán lakott ugrás van, ott érdemes vágni.

*One-hot kódolás.* Egy $k$ értékű kategorikus változóból $k$ bináris változót képzünk; az $i$-edik pontosan akkor 1, ha az eredeti érték az $i$-edik kategória. A diák példájában a `color` oszlopból `color_red`, `color_blue` és `color_green` lesz: red $= (1,0,0)$, blue $= (0,1,0)$, green $= (0,0,1)$. Bármely két különböző szín euklideszi távolsága így egyaránt $sqrt(2)$, vagyis a kategóriák nem kapnak hamis sorrendet és távolságot. Az 1, 2, 3 kódolás ezzel szemben azt sugallná, hogy a 3 távolabb van az 1-től, mint a 2.

== Hasonlóság és távolság

Sok algoritmus (kNN, klaszterezés, anomáliadetektálás, ajánlórendszer) igényli, hogy két rekord hasonlóságát számszerűsítsük. A _hasonlóság_ annál nagyobb, minél jobban hasonlít a két rekord, és gyakran $[0,1]$-beli. A _különbözőség_ annál nagyobb, minél jobban különböznek, és azonos rekordokra általában 0. Mindkettő általában szimmetrikus.

#definicio(name: [Metrika])[
  A $d: X times X -> [0, infinity)$ függvény _metrika_ (távolság), ha minden $x, y, z in X$-re
  + $d(x,y) >= 0$ (nemnegativitás),
  + $d(x,y) = 0 <=> x = y$,
  + $d(x,y) = d(y,x)$ (szimmetria),
  + $d(x,z) <= d(x,y) + d(y,z)$ (háromszög-egyenlőtlenség).
]
Egy különbözőségi mértéktől nem mindig követeljük meg a metrikaaxiómákat, de sokszor valódi metrikát használunk.

=== Attribútumonkénti távolság

A szokásos megközelítés az, hogy attribútumonként definiálunk távolságot, majd ezeket összesítjük.
- *Kategorikus attribútum.* A hasonlóság 1, ha az értékek egyeznek, különben 0; a különbözőség fordítva. Ha a kategóriák között finomabb kapcsolat van (aminosavak, végzettségek), a páronkénti hasonlóságokat _pontozómátrixban_ tároljuk.
- *Ordinális attribútum $1, dots, n$ értékekkel.* A különbözőség $abs(x-y)\/(n-1) in [0,1]$, a hasonlóság $1 - abs(x-y)\/(n-1)$.
- *Korlátlan numerikus attribútum.* A különbözőség $|x - y| in [0, infinity)$, a hasonlóság például $-|x-y|$ vagy $1/(1+|x-y|) in (0,1]$.

Azonos típusú attribútumoknál az oszloponkénti értékeket összeadjuk, átlagoljuk vagy súlyozottan összegezzük. Előtte átskálázunk, hogy az oszlopok azonos nagyságrendűek legyenek.

== Minkowski-távolság és speciális esetei

#definicio(name: [Minkowski- vagy $L_r$-távolság])[
  $p, q in RR^n$ esetén
  $ d_r (p, q) = (sum_(i=1)^n |p_i - q_i|^r)^(1\/r), quad r >= 1. $
  A súlyozott változat $(sum_i w_i |p_i - q_i|^r)^(1\/r)$; ez minden $w_i > 0$ esetén metrika.
]
$r >= 1$ esetén $d_r$ metrika; a háromszög-egyenlőtlenség ekkor a Minkowski-egyenlőtlenség. Minél nagyobb $r$, annál inkább a legnagyobb koordinátaeltérés dominál, és annál fontosabb a skálázás (#fref(<fig-unit-balls>) ábra).
- $r = 1$: _Manhattan-távolság_ (taxi, $L_1$), $sum_i |p_i - q_i|$. Az $(1,2)$ és a $(7,0)$ pont távolsága $6 + 2 = 8$, ennyi „sarkot” kell megtenni.
- $r = 2$: _euklideszi távolság_, $sqrt(sum_i (p_i - q_i)^2)$. Ez a leggyakoribb, ha a rekordok térbeli pontként értelmezhetők.
- $r = infinity$: _Csebisev-távolság_ ($L_max$), $max_i |p_i - q_i|$.

#abra(diagram("t02-unit-balls"))[Az origótól 1 távolságra lévő pontok (egységgömbök) Manhattan-, euklideszi és Csebisev-távolság szerint.] <fig-unit-balls>

A diák euklideszi példájában $p_1 = (0,2)$, $p_2 = (2,0)$, $p_3 = (3,1)$, $p_4 = (5,1)$. A távolságmátrix szimmetrikus, és a főátlója 0:
#align(center, table(
  columns: 5,
  [], [$p_1$], [$p_2$], [$p_3$], [$p_4$],
  [$p_1$], [0], [2.828], [3.162], [5.099],
  [$p_2$], [2.828], [0], [1.414], [3.162],
  [$p_3$], [3.162], [1.414], [0], [2],
  [$p_4$], [5.099], [3.162], [2], [0],
))
Például $d(p_1, p_4) = sqrt(5^2 + 1^2) = sqrt(26) approx 5.099$.

#feladat[
  Bizonyítsd be, hogy $lim_(r -> infinity) (sum_(i=1)^d |p_i - q_i|^r)^(1\/r) = max_i |p_i - q_i|$.
]
#megoldas[
  A legnagyobb tag alulról és felülről is becsüli az összeget, és a két becslés $r$-edik gyöke ugyanoda tart. Legyen $M = max_i |p_i - q_i|$. Ha $M = 0$, mindkét oldal 0. Különben
  $ M^r <= sum_(i=1)^d |p_i - q_i|^r <= d dot M^r, $
  mert az összeg tartalmazza a maximális tagot, és mind a $d$ tag legfeljebb $M^r$. $r$-edik gyököt vonva $M <= d_r (p,q) <= d^(1\/r) M$. Mivel $r -> infinity$ esetén $d^(1\/r) -> 1$, a rendőrelv szerint $d_r (p,q) -> M$.
]

#feladat[
  Bizonyítsd be, hogy $L_1(p,q) = sum_i |p_i - q_i|$ metrika, de $L_2^2 (p,q) = sum_i (p_i - q_i)^2$ nem az.
]
#megoldas[
  $L_1$ esetén a nemnegativitás és a szimmetria nyilvánvaló. $L_1(p,q) = 0$ pontosan akkor teljesül, ha minden tag 0, vagyis $p = q$. A háromszög-egyenlőtlenség koordinátánként a valós abszolút értékre vonatkozó $|p_i - r_i| <= |p_i - q_i| + |q_i - r_i|$ egyenlőtlenségből következik, ezeket összegezve kész.

  $L_2^2$ az első három axiómát teljesíti, ezért a háromszög-egyenlőtlenségre keresünk ellenpéldát. A négyzetre emelés a nagy távolságot felnagyítja, ezért egy egyenesen fekvő három pont elég: $n = 1$, $p = 0$, $q = 1$, $r = 2$ esetén $L_2^2(p,r) = 4 > 1 + 1 = L_2^2(p,q) + L_2^2(q,r)$.
]

== Mahalanobis-távolság

A Minkowski-távolság nem veszi figyelembe, hogy az attribútumok összefügghetnek. Szélsőséges esetben egy oszlop kétszer szerepel, és a hozzá tartozó eltérés duplán számít. Ezt a változók átdefiniálásával vagy olyan távolsággal kezelhetjük, amely a korreláltságot kompenzálja.

#definicio(name: [Mahalanobis-távolság])[
  $Sigma$ pozitív definit (tapasztalati) kovarianciamátrix mellett
  $ "Mahal"(p, q) = sqrt((p - q) Sigma^(-1) (p - q)^T). $
]
#megjegyzes[Gyök nélkül a $(p - q) Sigma^(-1) (p - q)^T$ mennyiség a Mahalanobis-távolság négyzete. Ez nem metrika, mert az $L_2^2$-höz hasonlóan sérül rá a háromszög-egyenlőtlenség. Az anomáliadetektálásnál (15. tétel) a $d_M^2$ négyzetes alakot használjuk.]

A Mahalanobis-távolság a kovariancia szerinti „természetes” egységekben mér. Ha $Sigma = I$, az euklideszi távolságot kapjuk. Ha a változók erősen pozitívan korrelálnak, a közös mozgás irányában, vagyis a pontfelhő hossztengelye mentén mért eltérés „olcsó”, a rá merőleges irányban mért „drága”.

#feladat[
  $X$ és $Y$ kovarianciamátrixa $Sigma = mat(0.3, 0.2; 0.2, 0.3)$. Számold ki $"Corr"(X,Y)$-t és $"Mahal"(A,B)$-t, ahol $A = (0.5, 0.5)$, $B = (0, 1)$!
]
#megoldas[
  A korreláció $"Corr"(X,Y) = "Cov"(X,Y)/sqrt("Var" X "Var" Y) = 0.2/sqrt(0.3 dot 0.3) = 2/3$.

  A Mahalanobis-távolsághoz előbb invertálunk. $det Sigma = 0.09 - 0.04 = 0.05$, ezért
  $ Sigma^(-1) = 1/0.05 mat(0.3, -0.2; -0.2, 0.3) = mat(6, -4; -4, 6). $
  Legyen $v = A - B = (0.5, -0.5)$. Ekkor $v Sigma^(-1) v^T = 6 dot 0.25 + 6 dot 0.25 - 2 dot 4 dot 0.5 dot (-0.5) = 1.5 + 1.5 + 2 = 5$, így $"Mahal"(A,B) = sqrt(5)$.
  Összevetésül $C = (1.5, 1.5)$-re $A - C = (-1,-1)$, és $6 + 6 - 8 = 4$, tehát $"Mahal"(A,C) = 2 < sqrt(5)$, pedig euklideszi értelemben $C$ van messzebb ($sqrt(2)$, szemben $sqrt(0.5)$-del). Ennek oka, hogy az $A -> C$ irány a korreláció irányába mutat, az $A -> B$ irány ellene.
]

#feladat[
  Hogyan számolnád ki két embert reprezentáló vektor távolságát, ha a komponensek magasság (1.5–1.8 m), súly (40–120 kg), éves jövedelem (10 ezer–1 millió \$)?
]
#megoldas[
  Előbb a fenti módon transzformálunk (min–max skálázás, a jövedelemnél előtte $log_10$), utána euklideszi vagy Manhattan-távolságot számolunk. Skálázás nélkül a jövedelem eltérése elnyomná a másik két attribútumot. Ha a magasság és a súly korrelációját is kompenzálni akarjuk, Mahalanobis-távolságot használunk.
]

== Koszinusz-hasonlóság

#definicio(name: [Koszinusz-hasonlóság])[
  Nemnulla $p, q$ vektorokra $cos(p, q) = (p dot q)/(||p|| dot ||q||) in [-1, 1]$.
]
A koszinusz-hasonlóság csak az irányt hasonlítja össze, a hosszat nem: azonos irányú vektorokra 1, merőlegesekre 0, ellentétesekre $-1$. Nagy dimenziós, nemnegatív vektoroknál használjuk, például dokumentum–szó gyakorisági mátrixnál, ahol egy kétszer hosszabb, de ugyanolyan arányú szöveg ugyanannyira hasonló. A belőle képzett különbözőség $1 - cos(p,q)$, de ez nem metrika, mert sérül rá a háromszög-egyenlőtlenség.

#pelda[
  $d_1 = (3,2,0,5,0,0,0,2,0,0)$, $d_2 = (1,0,0,0,0,0,0,1,0,2)$. $d_1 dot d_2 = 3 + 2 = 5$, $||d_1|| = sqrt(42) approx 6.48$, $||d_2|| = sqrt(6) approx 2.45$, $cos(d_1, d_2) = 5/(6.48 dot 2.45) approx 0.31$.
]

== Bináris vektorok hasonlósága

Két $n$ hosszú bináris vektorra jelölje $M_(a b)$ azon koordináták számát, ahol $p$ értéke $a$ és $q$ értéke $b$ ($a, b in {0,1}$). A bináris adat gyakran ritka (dokumentum–szó vagy tranzakciós mátrix), és ilyenkor a sok közös 0 elfedheti a lényeges különbséget. A mértéket ezért a 0 és az 1 _jelentése_ alapján választjuk.

#definicio(name: [SMC, Jaccard, Hamming])[
  $ "SMC" = (M_00 + M_11)/(M_00 + M_01 + M_10 + M_11), quad J = M_11/(M_01 + M_10 + M_11), quad H = M_01 + M_10. $
  A belőlük képzett távolságok $"SMD" = 1 - "SMC"$ és a Jaccard-távolság, $1 - J$. Két csupa nulla vektorra megállapodás szerint $J = 1$.
]
- *SMC* (simple matching coefficient). Az egyező koordináták aránya. Akkor megfelelő, ha a 0 és az 1 ugyanannyi információt hordoz (szimmetrikus attribútum, például a nem), és az adat nem ritka.
- *Jaccard-együttható.* A közös előfordulások aránya az összes előforduláshoz; a közös nullák nem számítanak. Ritka adatra (vásárlásokra, szavakra) ez a megfelelő mérték: két vásárlót nem tesz hasonlóvá, hogy egyikük sem vett meg ezer terméket.
- *Hamming-távolság.* Az eltérő koordináták száma, vagyis $p "XOR" q$ egyeseinek száma. Ha a bináris vektorokat a hiperkocka csúcsainak tekintjük, ez a Manhattan-távolságuk. $010$ és $111$ távolsága 2, $100$ és $011$ távolsága 3.

#pelda(name: [SMC és Jaccard eltérése])[
  $p = 1000000000$, $q = 0000001001$: $M_00 = 7$, $M_01 = 2$, $M_10 = 1$, $M_11 = 0$. $"SMC" = 7/10 = 0.7$, de $J = 0/3 = 0$. A két vektornak nincs egyetlen közös egyese sem, az SMC mégis 70%-ban hasonlónak mondja őket a közös nullák miatt.
]

*Kézi számolás.* A két vektort egymás alá írjuk, és koordinátánként besoroljuk a négy eset ($M_11, M_10, M_01, M_00$) egyikébe; ellenőrzésképpen az összegük $n$. Utána csak a képletbe helyettesítünk. Bináris vektorok koszinuszához $p dot q = M_11$, $||p||^2 = M_11 + M_10$ és $||q||^2 = M_11 + M_01$.

#feladat[
  Három dokumentum 8 dimenziós vektorral (szavak: ant, bee, cat, dog, eel, fox, gnu, hog): $d_1$: „ant bee”, $d_2$: „dog bee hog ant”, $d_3$: „cat gnu dog eel fox”. Számold ki $d_1$ és $d_2$ SMC- és Jaccard-együtthatóját és a megfelelő távolságokat! Melyik felel meg jobban az elvárásainknak?
]
#megoldas[
  $d_1 = (1,1,0,0,0,0,0,0)$, $d_2 = (1,1,0,1,0,0,0,1)$. A közös egyesek az ant és a bee, tehát $M_11 = 2$. Csak $d_2$-ben szerepel a dog és a hog, így $M_01 = 2$; csak $d_1$-ben nem szerepel semmi, $M_10 = 0$; végül $M_00 = 4$.
  $ "SMC" = (4 + 2)/8 = 0.75, quad "SMD" = 0.25; quad J = 2/(0 + 2 + 2) = 0.5, quad 1 - J = 0.5. $
  A Jaccard-együttható felel meg jobban, mert az, hogy egyik dokumentumban sincs „cat”, nem teszi őket hasonlóbbá. Valós szótárban, százezres nagyságrendű szóval, az SMC gyakorlatilag minden dokumentumpárra 1 közeli lenne, a Jaccard-együttható viszont érzékeny marad.
]

#feladat[
  Jelölje $"tf"_(i j)$ a dokumentum–szó mátrix elemét ($"tf"_11 = 1$, szó$""_1$ = „ant”). Legyen $"df"_j$ a $j$-edik oszlop nemnulla elemeinek száma, $m$ a dokumentumok száma, és $"tf.idf"_(i j) = "tf"_(i j) dot log(m/"df"_j)$. Mi a transzformáció hatása, mi a célja, mit takar a rövidítés?
]
#megoldas[
  Az előző három dokumentumra $m = 3$ és $"df" = (2, 2, 1, 2, 1, 1, 1, 1)$, mert az ant, a bee és a dog két dokumentumban szerepel, a többi szó egyben. A szorzó természetes alapú logaritmussal $log(3/2) approx 0.405$ a két dokumentumban előforduló szavakra és $log 3 approx 1.099$ az egyedi szavakra. Így
  $d_1 = (0.405, 0.405, 0, 0, 0, 0, 0, 0)$, $d_2 = (0.405, 0.405, 0, 0.405, 0, 0, 0, 1.099)$, $d_3 = (0, 0, 1.099, 0.405, 1.099, 1.099, 1.099, 0)$.
  A transzformáció csökkenti a sok dokumentumban előforduló szavak súlyát, és növeli a ritka, megkülönböztető szavakét. Egy _minden_ dokumentumban szereplő szó szorzója $log 1 = 0$, vagyis eltűnik. Valós szövegnél a cél a gyakori, tartalmatlan szavak („a”, „the”, „és”) elnyomása, hogy a hasonlóságot a témára jellemző szavak határozzák meg. A tf a term frequency (szógyakoriság a dokumentumban), az idf az inverse document frequency (fordított dokumentumgyakoriság) rövidítése.
]

#feladat[
  Felhasználók vásárlásai (a–h termékek): $A = (1,1,0,1,1,0,1,1)$, $B = (0,1,1,1,1,1,1,0)$. Számold ki $A$ és $B$ Jaccard- és koszinusz-hasonlóságát!
]
#megoldas[
  Mindkét felhasználó megvette a b, d, e és g terméket, tehát $M_11 = 4$. Csak $A$ vette meg az a és h terméket ($M_10 = 2$), csak $B$ a c és f terméket ($M_01 = 2$), és $M_00 = 0$.
  $J = 4/(2+2+4) = 0.5$. A koszinuszhoz $A dot B = 4$ és $||A|| = ||B|| = sqrt(6)$, így $cos = 4/6 approx 0.667$.
]

== Különböző típusú attribútumok

Vegyes típusú rekordnál (bináris, folytonos és kategorikus attribútumokkal) az azonos típusú attribútumokat csoportosítjuk, csoportonként hasonlóságot vagy különbözőséget számolunk, és ezeket súlyozva összegezzük. Hasonlóságot és különbözőséget nem keverünk: előbb mindet ugyanarra a fajtára alakítjuk.

== Idősorok távolsága: DTW

Az indexenkénti összehasonlítás, amely például Minkowski-távolsággal az $i$-edik elemet az $i$-edikkel veti össze, nem kezeli, ha a mintázat eltolódik, megnyúlik vagy összenyomódik. A _dinamikus idővetemítés_ (Dynamic Time Warping, DTW) az egyik sor elemeit monoton módon a másik sor elemeihez rendeli, egy elemet akár többször is. Az egymáshoz rendelt párok eltéréseinek összegét minimalizálja a legjobb _vetemítő út_ (warping path) mentén. Rokon dinamikus programozási eljárás a Levenshtein-távolság és a Smith–Waterman-illesztés.

A DTW-hez kell egy belső távolság a két idősor elemei között, legegyszerűbben $c(x[i], y[j]) = |x[i] - y[j]|$, valamint a nyújtás és az összenyomás költsége ($c_"ny"$, $c_"ö"$), legegyszerűbben 0.

#definicio(name: [DTW-rekurzió])[
  $"DTW"(i,j)$ az $x[0..i]$ és $y[0..j]$ prefixumok DTW-távolsága. $"DTW"(0,0) = c(x[0], y[0])$, és
  $ "DTW"(i,j) = c(x[i], y[j]) + min cases("DTW"(i, j-1) + c_"ö", "DTW"(i-1, j) + c_"ny", "DTW"(i-1, j-1)). $
  Az első sorban csak balról, az első oszlopban csak felülről léphetünk. A két sor DTW-távolsága a jobb alsó cella értéke.
]
A vízszintes lépésnél az egyik sor eleme ismétlődik, a függőlegesnél a másiké, az átlós lépésnél mindkét sorban továbblépünk. A futásidő $O(n m)$, ami gyorsítható, ha csak a főátló környékét számoljuk. A módszer különböző hosszú sorokra is működik. Kézírás-felismerésben, beszédfeldolgozásban és szenzorjelek elemzésében alkalmazzák.

*Kézi számolás.* A DTW-táblázatot a következő lépésekben töltjük ki.
+ Az egyik sort a táblázat sorai, a másikat az oszlopai mellé írjuk.
+ Kitöltjük az első sort balról kumulált összeggel, az első oszlopot felülről kumulált összeggel.
+ Soronként haladva minden cellába a saját eltérés és a bal, a felső és a bal felső szomszéd minimumának összege kerül.
+ A jobb alsó cella értéke a távolság.
+ Az utat visszafelé olvassuk ki: mindig abba a szomszédba lépünk, amelyikből a minimum származott. Az út cellái adják az összerendelést.

#feladat[
  Nulla nyújtási/összenyomási költséggel és $|x - y|$ belső távolsággal számold ki $t_1 = (3,2,5,7,8,9)$ és $t_2 = (2,3,2,3,6,8)$ DTW-távolságát és a vetemítő utat!
]
#megoldas[
  A sorokhoz $t_1$, az oszlopokhoz $t_2$ kerül. Az első sor $|3-2| = 1$, majd $1 + |3-3| = 1$, $1 + 1 = 2$, $2 + 0 = 2$, $2 + 3 = 5$, $5 + 5 = 10$. A többi cellát a rekurzióval töltjük ki. Például a 0-tól indexelt $(2, 2)$ cellában (5 és 2) az érték $|5 - 2| + min(3, 1, 2) = 3 + 1 = 4$, ahol a bal, a felső és a bal felső szomszéd értéke 3, 1 és 2.
  #align(center, table(
    columns: 7,
    [], [*2*], [*3*], [*2*], [*3*], [*6*], [*8*],
    [*3*], [1], [1], [2], [2], [5], [10],
    [*2*], [1], [2], [1], [2], [6], [11],
    [*5*], [4], [3], [4], [3], [3], [6],
    [*7*], [9], [7], [8], [7], [4], [4],
    [*8*], [15], [12], [13], [12], [6], [4],
    [*9*], [22], [18], [19], [18], [9], [*5*],
  ))
  A DTW-távolság 5. Egy optimális út, visszafelé kiolvasva és megfordítva: $3 harpoon.rt 2$, $3 harpoon.rt 3$, $2 harpoon.rt 2$, $5 harpoon.rt 3$, $7 harpoon.rt 6$, $8 harpoon.rt 8$, $9 harpoon.rt 8$, költségei $1 + 0 + 0 + 2 + 1 + 0 + 1 = 5$. A $t_1$ első eleme (3) két $t_2$-elemhez, a $t_2$ utolsó eleme (8) két $t_1$-elemhez illeszkedik; ezek a nyújtások. Indexenkénti $L_1$-távolsággal $1 + 1 + 3 + 4 + 2 + 1 = 12$ jönne ki, vagyis a DTW elnyeli az eltolódást.
]

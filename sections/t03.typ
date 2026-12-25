#import "../macros.typ": *

= kNN és döntési fa

#vazlat[
  A kNN-ről: (1) az elv és a három eldöntendő kérdés (távolság, $k$, döntési szabály); (2) a $k$ hatása: kis $k$ mellett nagy a variancia, nagy $k$ mellett nagy a torzítás; (3) többségi és súlyozott szavazás, regresszió; (4) előnyök, hátrányok, Voronoi-cellák; (5) gyorsítás k-d fával és CNN-nel (Hart); (6) hibaráta, Bayes-osztályozó, Bayes-döntési határ, Bayes-hibaráta. A döntési fáról: (7) definíció, predikció, tengelyekkel párhuzamos felosztás; (8) a Hunt-algoritmus és kérdései; (9) vágások attribútumtípus szerint; (10) inhomogenitási mértékek (félreosztályozási hiba, Gini, entrópia) és a nyereség; (11) folytonos attribútum vágása, az azonosító szerinti vágás problémája; (12) leállás, előnyök, hátrányok.
]

== A legközelebbi szomszédok módszere (kNN)

„Ha valami úgy totyog, mint egy kacsa, úgy hápog, mint egy kacsa, és úgy néz ki, mint egy kacsa, akkor valószínűleg kacsa.” A rekordokat a $d$ dimenziós tér pontjainak tekintjük, ahol $d$ a címkén kívüli attribútumok száma. Egy új rekord célváltozóját a tanítóhalmaz hozzá _legközelebbi $k$ rekordja_ alapján határozzuk meg. A módszer osztályozásra és regresszióra is alkalmas. Használatához három kérdést kell eldönteni.

*A távolság megválasztása.* A távolság akkor jó, ha azokat a rekordokat mondja közelinek, amelyeket a feladatban valóban hasonlónak tartunk (2. tétel). Több távolság is kipróbálható, a választást validációval ellenőrizzük. Az attribútumok skálázása döntő, mert a nagy skálájú attribútum uralja a távolságot.

*A $k$ megválasztása.* A $k$ a variancia és a torzítás közötti egyensúlyt szabályozza.
- Túl kicsi $k$ mellett a jóslat érzékeny a zajra és a tanítóhalmaz véletlen részleteire, vagyis _nagy a variancia_. $k = 1$ esetén egyetlen hibás címkéjű pont körül saját „sziget” alakul ki.
- Túl nagy $k$ mellett távoli, eltérő pontok is beleszólnak a döntésbe, a modell nem elég rugalmas, vagyis _nagy a torzítás_. Szélső esetben, $k = N$ mellett, súlyozatlan szavazással mindenhol a többségi osztályt jósoljuk.
- Nagyobb $k$ simább döntési határt ad (#fref(<fig-knn-k>) ábra). A megfelelő $k$-t (kereszt)validációval választjuk.

#abra(plot("t03-knn-k"))[A kNN döntési tartományai ugyanazon az adaton $k = 1$ és $k = 15$ mellett. Kis $k$-nál a határ a zajos pontokat is követi, nagy $k$-nál sima.] <fig-knn-k>

*A döntési szabály.* Osztályozásnál a $k$ szomszéd címkéi közül _többségi szavazással_ választunk. Bináris, súlyozatlan esetben páratlan $k$ mellett nem lehet döntetlen. _Súlyozott szavazásnál_ a közelebbi szomszéd többet ér, például $w_i = 1/d_i^2$ súllyal, ahol $d_i > 0$ az $i$-edik szomszéd távolsága; a 0 távolságú találatot külön kell kezelni. Regressziónál a szomszédok célértékeinek (súlyozott) _átlagát_ adjuk.

=== Előnyök és hátrányok

*Előnyök.* A módszer egyszerű, könnyen érthető és implementálható, és megfelelő feltételek mellett elméleti garanciák is adhatók rá. A kNN „lusta” tanuló (lazy learner): nem illeszt előre explicit modellt, a tanítás a tanítóhalmaz eltárolásából áll.

*Hátrányok.* Nagy adaton egy rekord osztályozása lassú, mert minden tanítóponttól távolságot kell számolni. A módszer csak ott működik jól, ahol elegendő közeli tanítópont van; nagy dimenzióban ugyanekkora lokális lefedettséghez exponenciálisan több adat kellhet (a dimenzió átka). Érzékeny a korrelált és az irreleváns attribútumokra: egy irreleváns, nagy szórású változó elrontja a távolságot. Ugyanígy érzékeny a távolság megválasztására és az előfeldolgozásra.

*Voronoi-diagram.* Az 1NN osztályozó a teret cellákra bontja: minden tanítóponthoz azon helyek cellája tartozik, amelyekhez ez a pont van a legközelebb. A döntési határ a különböző címkéjű szomszédos cellák közös határa. Ez a térfelosztás a gyors keresést is segítheti.

=== A szomszédok gyors megtalálása

A naiv módszer minden tanítóponttól kiszámolja a távolságot, ami lekérdezésenként $O(d N)$ műveletet jelent $N$ tanítópont és $d$ dimenzió esetén. Gyorsabb, ha a teret korlátozás és szétválasztás (branch and bound) elvén felosztjuk, például _k-d fával_. Kis, rögzített dimenzióban és kedvező eloszlás mellett így az átlagos keresési idő $O(log N)$; ez nem legrosszabb eseti korlát. Közelítő eljárások is léteznek: ezek megengedik, hogy a visszaadott szomszéd távolsága legfeljebb $c$-szerese ($c >= 1$) legyen a valódi legközelebbiének. A közelítés gyorsít, de a predikciós teljesítményt külön ellenőrizni kell.

#definicio(name: [k-d fa])[
  Bináris fa, amelynek minden belső csúcsa egy koordináta mentén, egy küszöbértéknél (tipikusan a medián közelében) kettévágja a hozzá tartozó pontokat. A koordinátát szintenként váltogatjuk ($x$, $y$, $x$, ...). A levelek kevés pontot tartalmazó, téglalap alakú cellák.
]

*Keresés k-d fában.* A legközelebbi szomszédot a következő lépésekben keressük.
+ A gyökértől indulva lemegyünk abba a levélbe, amelynek cellája a lekérdezett pontot tartalmazza. Ott kiszámoljuk a távolságokat; az eddigi legjobb távolságot $delta$ jelöli.
+ Visszafelé haladva minden csúcsnál megnézzük, milyen messze van a lekérdezett pont a vágó egyenestől (síktól). Ha ez a távolság kisebb $delta$-nál, a túloldali ágban is lehet közelebbi pont, ezért azt is bejárjuk, és szükség szerint frissítjük $delta$-t. Ha nagyobb, az egész ágat kihagyjuk; ez a korlátozás (bound).
+ A keresés akkor ér véget, amikor visszaértünk a gyökérhez.

#feladat[
  Építs k-d fát a $(1,9), (2,3), (4,1), (3,7), (5,4), (6,8), (7,2), (8,8), (7,9), (9,6)$ pontokra, és keresd meg a $(7,4)$ legközelebbi szomszédját!
]
#megoldas[
  *Építés.* A gyökérben $x$ szerint, a medián közelében, $x = 6$-nál vágunk. Bal oldalra az $x < 6$ pontok kerülnek, $(1,9), (2,3), (4,1), (3,7), (5,4)$, jobbra a többi öt. A második szinten $y$ szerint vágunk. A bal ágat $y = 4$-nél vágjuk: az $y < 4$ levél ${(2,3), (4,1)}$, az $y >= 4$ levél ${(1,9), (3,7), (5,4)}$. A jobb ágat $y = 8$-nál vágjuk: az $y < 8$ levél ${(7,2), (9,6)}$, az $y >= 8$ levél ${(6,8), (8,8), (7,9)}$.

  *Keresés.* A $(7,4)$ pontra $x = 7 >= 6$, ezért jobbra lépünk; $y = 4 < 8$, így a ${(7,2), (9,6)}$ levélbe jutunk. Itt $d((7,4),(7,2)) = 2$ és $d((7,4),(9,6)) = sqrt(8) approx 2.83$, tehát $delta = 2$.
  Visszalépünk az $y = 8$ csúcshoz. A lekérdezett pont távolsága ettől a vágóegyenestől $|4 - 8| = 4 > 2$, ezért a túloldali ágat kihagyjuk.
  Visszalépünk a gyökérhez. Az $x = 6$ vágóegyenes távolsága $|7 - 6| = 1 < 2$, ezért a bal ágat be kell járni (#fref(<fig-kdtree>) ábra). Ott az $y = 4$ egyenes távolsága 0, így mindkét levelet megnézzük. A távolságok: $(5,4)$: 2; $(3,7)$: 5; $(1,9)$: $sqrt(61)$; $(2,3)$: $sqrt(26)$; $(4,1)$: $sqrt(18)$.

  *Eredmény.* A legközelebbi szomszéd távolsága 2, és két pont van ilyen messze, $(7,2)$ és $(5,4)$. A lekérdezett pont saját levelében talált jelölt tehát nem feltétlenül az egyetlen legjobb: ha a pont közel van egy vágóegyeneshez, a szomszédos cellákat is ellenőrizni kell.
]

#abra(diagram("t03-kdtree"))[A feladat k-d fájának síkfelosztása és a $q = (7, 4)$ lekérdezés. A $q$ körüli 2 sugarú kör metszi az $x = 6$ vágóegyenest, ezért a bal ágat is be kell járni; a két legközelebbi pont be van karikázva.] <fig-kdtree>

#definicio(name: [Kondenzált legközelebbi szomszéd (CNN, Hart-algoritmus)])[
  A cél egy kisebb _prototípushalmaz_, amely megőrzi a tanítóhalmaz 1NN-osztályozását. Egy (például egyetlen) prototípusból indulunk. Bejárjuk a tanítóhalmazt, és prototípusnak vesszük fel minden olyan pontot, amelyet a jelenlegi prototípusok 1NN alapján _rosszul_ osztályoznak. A bejárást addig ismételjük, amíg a halmaz már nem változik.
]
Az elhagyott pontokat a prototípusok helyesen osztályozzák. Ezek tipikusan az osztályok belsejében vannak, a határ közeli pontok prototípusok maradnak. A kapott halmaz nem feltétlenül minimális méretű. Új pontot csak a prototípusok alapján osztályozunk, ami gyorsabb. Az outlierek kiszűrése külön lépés, nem része a Hart-algoritmusnak.

== Osztályozási hibaráta és a Bayes-osztályozó

A legegyszerűbb jóságmérték a _hibaráta_, a rosszul osztályozott rekordok aránya: $1/n sum_(i=1)^n I(y_i != hat(y)_i)$. A tanítóhalmazon mérve azt mutatja, mennyire illeszkedik a modell. A tanításban és a modellválasztásban nem használt _teszthalmazon_ mérve azt mutatja, mennyire általánosít.

#definicio(name: [Bayes-osztályozó])[
  0–1 veszteség mellett a várható hibaráta akkor minimális, ha minden $x_0$-t a legvalószínűbb osztályba sorolunk:
  $ hat(y)(x_0) = arg max_j PP(Y = j | X = x_0). $
  Bináris esetben ez azt jelenti, hogy akkor mondunk 1-et, ha $PP(Y = 1 | X = x_0) > 0.5$.
]
Az optimalitás oka egyszerű. Ha egy rögzített $x$-nél a $j$ osztályt mondjuk, a tévedés valószínűsége $1 - PP(Y = j | X = x)$, ami akkor a legkisebb, ha $PP(Y = j | X = x)$ a legnagyobb. A szabály tehát minden pontban optimális, így $X$ eloszlása szerint átlagolva is az.

A valódi feltételes valószínűségek általában ismeretlenek; csak ismert háttéreloszlásból generált adatnál számolhatók ki. A Bayes-osztályozó ezért elméleti viszonyítási pont, amelyet a gyakorlati módszerek (kNN, naiv Bayes, logisztikus regresszió) közelítenek. A kNN például $PP(Y = j | X = x_0)$-t a $k$ szomszéd közötti $j$ címkéjűek arányával becsli.

*Bayes-döntési határ.* Bináris esetben, 0–1 veszteség mellett a határ ott húzódik, ahol $PP(Y = 1 | X = x) = PP(Y = 0 | X = x) = 0.5$.

#definicio(name: [Bayes-hibaráta])[
  Az adott háttéreloszlás mellett elérhető legkisebb várható osztályozási hibaráta (0–1 veszteség):
  $ 1 - EE(max_j PP(Y = j | X)), $
  ahol a várható értéket $X$ eloszlása szerint vesszük.
]
A Bayes-hibaráta pozitív, ha az osztályok átfednek, vagyis ugyanahhoz az $x$-hez több osztály is pozitív valószínűséggel tartozik. Ez a „redukálhatatlan” hiba. Nem alsó korlátja minden véges tesztminta _megfigyelt_ hibarátájának, mert egy szerencsés minta alá eshet.

*A kNN hibagörbéi.* A tanítóhiba $k = 1$-nél 0, és $k$ növelésével nő. A teszthiba $k$ függvényében U alakú: kis $k$-nál a variancia, nagy $k$-nál a torzítás miatt nagy, alulról pedig a Bayes-hibaráta közelíti. Ez a modellbonyolultság általános képe: a tanítóhiba a bonyolultsággal csökken, a teszthiba előbb csökken, majd nő (4. tétel).

== Döntési fa

#definicio(name: [Döntési fa])[
  Gyökeres, lefelé irányított, legtöbbször bináris fa. Belső csúcsai egy attribútummal és egy hozzá tartozó feltétellel (például $"Jövedelem" < 80"K"$), levelei a célváltozó egy értékével vannak címkézve.
]
*Predikció.* A gyökértől indulva minden belső csúcsban az attribútum értéke szerint a megfelelő ágra lépünk, és a levél címkéjét adjuk vissza. A döntési fa az egyik legrégebbi gépi tanulási módszer. Osztályozásra és regresszióra, folytonos és kategorikus attribútumokkal is működik. Ugyanarra az adatra több, vele konzisztens fa is létezik.

*Az attribútumtér felosztása.* Egyváltozós küszöbvágásoknál a döntési határok párhuzamosak a tengelyekkel, a fa tehát téglalap (magasabb dimenzióban téglatest) alakú tartományokra bontja a teret. Ferde döntési határt ezért csak lépcsőzetesen, sok vágással tud közelíteni.

#feladat[
  1. Hány Boole-függvény van $N$ bináris attribútumon, és melyek ezek $N = 2$-re? 2. Reprezentálható-e minden Boole-függvény döntési fával? Add meg az $A or B$, $A and B$, $A xor B$ fáját!
]
#megoldas[
  1. Egy $f: {0,1}^N -> {0,1}$ függvényt az értéktáblázata határoz meg. A $2^N$ bemenet mindegyikéhez két kimenet tartozhat, így $2^(2^N)$ függvény van. $N = 2$ esetén ez $2^4 = 16$: a négy bemenetre $(00, 01, 10, 11)$ adott 16 lehetséges kimenetvektor. Ezek a konstans 0 és 1; $A$, $B$, $not A$, $not B$; $A and B$, $A or B$, $A xor B$, $A <-> B$; $not(A and B)$, $not(A or B)$; $A and not B$, $not A and B$, $A -> B$, $B -> A$.

  2. Igen. A teljes, $N$ mélységű fa minden szinten egy-egy attribútum szerint vág, így $2^N$ levele egy-egy bemenetnek felel meg, és mindegyikbe az értéktáblázat szerinti kimenetet írjuk. Sok függvényhez ennél jóval kisebb fa is elég.
  - $A or B$: a gyökér $A$. Ha $A = 1$, a levél 1; ha $A = 0$, $B$ szerint vágunk, és a levelek $B$ értékét kapják.
  - $A and B$: a gyökér $A$. Ha $A = 0$, a levél 0; ha $A = 1$, $B$ szerint vágunk.
  - $A xor B$: a gyökér $A$, és mindkét ágon $B$ szerint kell vágni; $A = 0$ esetén a levél $B$, $A = 1$ esetén $not B$. Itt a teljes fa szükséges.
  Az $A xor B$ esetében egyik attribútum sem dönt egymagában, ezért egyenként egyik vágás sem javít a tisztaságon. Ez a mohó faépítés gyenge pontja.
]

=== Faépítés: a Hunt-algoritmus

A lehetséges fák száma exponenciális, és a „legjobb” fa fogalma sem egyértelmű. Ezért nem optimumot keresünk, hanem _mohó módon, lokális döntésekkel_ gyorsan építünk egy elég jó fát. Az általános váz a Hunt-algoritmus; változatai a CART, az ID3, a C4.5 (J48), a SLIQ és a SPRINT.

#definicio(name: [Hunt-algoritmus])[
  Kezdetben egyetlen csúcs van, ide tartozik minden rekord, és a címkéje a többségi címke. Ezután ismételten kiválasztunk egy levelet, amelyet érdemes szétvágni, és valamely attribútum mentén két vagy több részre vágjuk; az új levelek többségi címkét kapnak. Az algoritmus akkor áll meg, amikor már sehol sem érdemes vágni.
]
Az algoritmus négy kérdést hagy nyitva.
- *Melyik levelet vágjuk?* Valamilyen bejárási sorrend szerint, szélességi vagy mélységi bejárással.
- *Mikor nem érdemes vágni?* Ha a levélben minden rekord címkéje azonos, ha a címkén kívül minden attribútum megegyezik (nincs lehetséges vágás), vagy ha elértük a megengedett mélységet.
- *Hogyan vágunk?* Azzal a vágással, amely a célváltozó szerinti homogenitást (tisztaságot) leginkább növeli.
- *Hogyan címkézünk?* Osztályozásnál többségi döntéssel, regressziónál átlaggal.

*Vágások attribútumtípus szerint.* Bináris attribútum két ágat ad. Nominális attribútumnál vághatunk többfelé, minden értéknek egy ágat adva, vagy kétfelé, az értékeket két csoportra osztva; $k$ értékből $2^(k-1) - 1$ ilyen bináris vágás képezhető. Ordinális attribútum bináris vágásánál a csoportosítás nem sértheti a sorrendet: {Small, Medium} | {Large, XL} megengedett, {Small, Large} | {Medium, XL} nem. Folytonos attribútumnál küszöbvágást használunk: $x < v$, illetve $x >= v$.

=== Inhomogenitási mértékek

Jó az a vágás, amely a gyerekcsúcsok _súlyozott_ inhomogenitását a szülőhöz képest csökkenti, vagyis a tisztaságot növeli. A gyerekeknek nem kell azonos méretűnek lenniük; a túl kicsi leveleket külön méretkorláttal kerüljük el.

Legyen $t$ egy csúcs (rekordhalmaz), a célváltozó $c$ értéket vehessen fel, és jelölje $p(i|t)$ az $i$ címkéjű rekordok relatív gyakoriságát $t$-ben.

#definicio(name: [Inhomogenitási mértékek])[
  $ "Hiba"(t) = 1 - max_i p(i|t), quad "Gini"(t) = 1 - sum_(i=1)^c p(i|t)^2, quad "Entrópia"(t) = - sum_(i=1)^c p(i|t) log_2 p(i|t), $
  ahol $0 log_2 0 := 0$ (határérték).
]
Mindhárom mérték 0, ha a csúcs tiszta (egyetlen osztályt tartalmaz), és akkor maximális, ha a rekordok egyenletesen oszlanak el az osztályok között. A maximum a félreosztályozási hibánál és a Gininél $1 - 1/c$, az entrópiánál $log_2 c$. Bináris esetben, $c = 2$ és $p = p(1|t)$ mellett $"Hiba" = min(p, 1-p)$, $"Gini" = 2p(1-p)$ és $"Entrópia" = -p log_2 p - (1-p) log_2(1-p)$; mindhárom szimmetrikus, és $p = 0.5$-nél maximális.

A félreosztályozási hiba szakaszonként lineáris, a másik kettő szigorúan konkáv (#fref(<fig-impurity>) ábra), ezért a Gini és az entrópia érzékenyebb a tisztaság változására. Előfordulhat, hogy két vágás félreosztályozási hibája egyenlő, a Gini vagy az entrópia mégis az egyiket jobbnak mondja.

#abra(plot("t03-impurity"))[A három inhomogenitási mérték két osztály esetén, a $p$ arány függvényében.] <fig-impurity>

#pelda[
  Két osztály, hat rekord. $(0, 6)$: $H = 0$, $"Gini" = 0$. $(1, 5)$: $H = -1/6 log_2 1/6 - 5/6 log_2 5/6 approx 0.65$, $"Gini" = 1 - 1/36 - 25/36 approx 0.278$, $"Hiba" = 1/6$. $(2, 4)$: $H approx 0.92$, $"Gini" = 1 - 4/36 - 16/36 approx 0.444$, $"Hiba" = 1/3$.
]

A közgazdaságtani Gini-index, amely a jövedelemegyenlőtlenséget méri a Lorenz-görbéből ($A/(A+B)$), más fogalom. Az entrópia az információelméletben egy forrás átlagos információtartalma; a termodinamikai entrópiával csak a neve és a matematikai alakja közös.

#definicio(name: [Nyereség])[
  Ha a szülő $n$ rekordját a vágás $k$ gyerekre bontja, és az $i$-edik gyerekben $n_i$ rekord van, a vágás nyeresége
  $ Delta = I("szülő") - sum_(i=1)^k n_i/n I("gyerek"_i), $
  ahol $I$ a három mérték egyike. A legnagyobb nyereségű vágást választjuk, ami ugyanaz, mint a gyerekek súlyozott inhomogenitását minimalizálni. Entrópiával számolva a nyereséget _információnyereségnek_ nevezzük.
]

*Kézi számolás.* Egy csúcs legjobb vágását a következő lépésekben keressük.
+ Kiszámoljuk a szülő osztályeloszlását és inhomogenitását.
+ Minden jelölt vágásra megszámoljuk a gyerekek osztályeloszlását; ez egy-egy kis kontingenciatáblázat.
+ Gyerekenként kiszámoljuk az inhomogenitást, majd ezek elemszámmal súlyozott összegét.
+ A nyereség a szülő inhomogenitásának és a súlyozott összegnek a különbsége; a legnagyobb nyereségű vágást választjuk.

Félreosztályozási hibával darabszámokkal kényelmes számolni: a súlyozott hiba a gyerekekben lévő kisebbségi rekordok számának összege osztva $n$-nel.

*Folytonos attribútum vágása.* A rekordokat az attribútum szerint rendezzük. Vágási helynek két szomszédos, különböző érték közötti pontot veszünk, például a felezőpontot. Minden jelölt helyre kiszámoljuk a súlyozott inhomogenitást, és a legjobbat választjuk. Rendezés után a vágási helyeken végighaladva a gyerekek osztálygyakoriságai egyesével frissíthetők, így az összes jelölt egyetlen menetben kiértékelhető.

#pelda(name: [Vágás az éves jövedelem szerint, Gini])[
  Tíz rekord, jövedelem szerint rendezve: 60 (N), 70 (N), 75 (N), 85 (Y), 90 (Y), 95 (Y), 100 (N), 120 (N), 125 (N), 220 (N). A 97-es vágásnál bal oldalon 6 rekord van, 3 Y és 3 N, így $"Gini" = 1 - 0.5^2 - 0.5^2 = 0.5$; jobb oldalon 4 rekord van, mind N, így $"Gini" = 0$. A súlyozott Gini $6/10 dot 0.5 + 4/10 dot 0 = 0.300$, és ez a legkisebb az összes jelölt közül. A szélső vágások 0.420-at adnak, ami éppen a szülő Ginije: $1 - 0.3^2 - 0.7^2 = 0.42$.
]

*Vágás azonosító szerint.* Ha minden egyedi azonosítóértékhez külön ágat hozunk létre, minden levél tiszta, és a tanítómintán mért nyereség maximális. Ez egy általános jelenség szélső esete: a sokértékű attribútumok indokolatlan előnyhöz jutnak. Egy egyedi azonosító megtanulása azonban nem ad új rekordokra használható szabályt, és a túl kicsi levelek túlilleszkedéshez vezetnek. A probléma többféleképpen kezelhető: a nem kívánt attribútumokat kiszűrjük, korlátozzuk az ágak számát és a levélméretet, vagy módosított vágási kritériumot használunk. Ilyen a _nyereségarány_, amely a nyereséget a vágás saját entrópiájával osztja.

#feladat[
  Az alábbi adatokra ($A, B, C$ bináris attribútumok, osztályonkénti rekordszám) építs kétmélységű döntési fát félreosztályozási hibával! Mindhárom attribútumra számítsd ki a nyereséget; melyik szerint vágunk először?
  #align(center, table(
    columns: 5,
    [*A*], [*B*], [*C*], [*+*], [*−*],
    [T], [T], [T], [5], [0],
    [F], [T], [T], [0], [20],
    [T], [F], [T], [20], [0],
    [F], [F], [T], [0], [5],
    [T], [T], [F], [0], [0],
    [F], [T], [F], [25], [0],
    [T], [F], [F], [0], [0],
    [F], [F], [F], [0], [25],
  ))
]
#megoldas[
  *Gyökér.* Összesen 50 pozitív és 50 negatív rekord van, $n = 100$. A szülő hibája $0.5$, mert 50 rekordot osztályoznánk rosszul.
  - $A$ szerint: $A = T$ esetén $(25+, 0-)$, hiba 0; $A = F$ esetén $(25+, 50-)$, 25 rossz. A súlyozott hiba $25/100 = 0.25$, a nyereség $0.25$.
  - $B$ szerint: $B = T$ esetén $(30+, 20-)$, 20 rossz; $B = F$ esetén $(20+, 30-)$, 20 rossz. A súlyozott hiba $0.4$, a nyereség $0.1$.
  - $C$ szerint: $C = T$ és $C = F$ esetén is $(25+, 25-)$, összesen 50 rossz, a nyereség 0.
  A gyökérben tehát $A$ szerint vágunk.

  *Második szint.* Az $A = T$ ág tiszta, ez egy $+$ levél. Az $A = F$ ágban $(25+, 50-)$ van, a hibája 25 rekord.
  - $B$ szerint: $B = T$ esetén $(25+, 20-)$, 20 rossz; $B = F$ esetén $(0+, 30-)$, 0 rossz. Összesen 20 rossz, a nyereség $(25 - 20)/75 = 1/15$.
  - $C$ szerint: $C = T$ esetén $(0+, 25-)$, 0 rossz; $C = F$ esetén $(25+, 25-)$, 25 rossz. A nyereség 0.
  Itt tehát $B$ szerint vágunk. A kész fa: $A = T -> +$; $A = F, B = T -> +$ (25 a 20 ellen); $A = F, B = F -> -$. A tanítóhiba 20/100.

  *Tanulság.* Ha a gyökérben $C$ szerint vágnánk, aminek a nyeresége 0, majd a $C = T$ ágon $A$, a $C = F$ ágon $B$ szerint, _hibátlan_ kétmélységű fát kapnánk. A mohó algoritmus csak egy lépésre néz előre, ezért ezt a fát nem találja meg. A 4. tételben, a kiértékelésnél erre visszatérünk.
]

=== Leállási feltételek, értékelés

Egy levélnél megállunk, ha a rekordjai (közel) homogének, vagy ha az attribútumok alapján nem lehet tovább differenciálni. Ezen felül globális korlátokat is szabhatunk a levelek számára és a mélységre. A tanítóadatokra legjobban illeszkedő fa önmagában nem általánosít jól; a túltanulást és a visszametszést a 4. tétel tárgyalja. A globálisan optimális fa megkeresése számításigényes.

*Előnyök.* Egy kis fa könnyen értelmezhető és ábrázolható, és közel áll az emberi döntési folyamathoz. Az elkészült fával gyors a predikció. A fa implicit változókiválasztást végez, bár az irreleváns attribútumokra nem teljesen érzéketlen. Osztályozásra és regresszióra, folytonos és kategorikus attribútumokkal is működik, és nem igényel skálázást.

*Hátrányok.* A döntési határok párhuzamosak a tengelyekkel. A vágások mohók és csak lokálisan optimálisak, ahogy a XOR és a fenti feladat mutatja. A fa hajlamos a túltanulásra, és instabil: a tanítóadat kis változása egészen más fát adhat. Ezt az instabilitást használja ki a bagging és a véletlen erdő (9. tétel). Több hiperparamétert előre meg kell adni: a bejárási sorrendet, a mértéket, a vágás ágainak számát, a mélységet és a levélméretet.

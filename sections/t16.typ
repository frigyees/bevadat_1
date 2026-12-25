#import "../macros.typ": *

= Hálózatok, PageRank

#vazlat[
  (1) Hálózatok mindenütt; gráf és hálózat; irányított, súlyozott gráfok; reprezentációk (szomszédsági lista és mátrix). (2) Valós hálózatok példái és közös tulajdonságai: nagy méret, ritkaság, kis világ, nagy klaszterezettség, közösségek, skálafüggetlenség (hatványeloszlás, miért „skálafüggetlen”). (3) Modellek: Erdős–Rényi, preferenciális kapcsolódás (Barabási–Albert), tulajdonságaik összevetése. (4) Csúcsok fontossága: fokszám, közelségi centralitás, PageRank. (5) PageRank: alapötlet, random surfer, Markov-láncok, állapotvektor, stacionárius eloszlás és egyértelműsége, hatványmódszer; a PageRank-bolyongás (nyelők kezelése, teleportáció, $P''$); a teleportáció és a csillapítási tényező szerepe; manipulálhatóság; személyre szabott PageRank. (6) Kidolgozott feladatok.
]

== Hálózatok és reprezentációik

A _hálózat_ egymással kapcsolatban álló valós objektumok rendszere. A komplex hálózatok kutatása interdiszciplináris, empirikus, kvantitatív és számítási tudományterület lett (Barabási és Albert, 1999; Watts és Strogatz, 1998). A _gráf_ és a _hálózat_ szót nagyjából felcserélhetően használjuk: hálózatról beszélünk, ha a valós természetet, gráfról, ha a matematikai tulajdonságokat hangsúlyozzuk. A gráf lehet _irányított_, mint a web, ahol a link iránya számít, és _súlyozott_, ha az élekhez erősség tartozik.

*Reprezentációk.* Két szokásos tárolási mód van.
- *Szomszédsági lista.* Csúcsonként a szomszédok tömbjét tároljuk. Egy csúcs kimenő élei gyorsan lekérhetők, és új él gyorsan hozzáadható; él törléséhez vagy létezésének ellenőrzéséhez viszont végig kell olvasni a csúcs listáját.
- *Szomszédsági mátrix.* $A_(i j) = 1$ vagy az él súlya, ha van $i -> j$ él. Az élellenőrzés $O(1)$, de a tárhely $n^2$. A valós hálózatok ritkák, ezért _ritka mátrixként_ tároljuk.

*Valós hálózatok.* Ilyen az internet (routerek és fizikai kapcsolatok), a web (oldalak és irányított linkek), a társszerzőségi hálózat (Erdős-szám), a színészhálózat (közös film), az ismeretségi hálózat (ahol kérdés, mit jelent az „ismeri”), a sejtbeli fehérje-kölcsönhatási hálózat és a szervezeti kapcsolatok hálózata. Szaddám Huszeint régi családi fotókból rekonstruált kapcsolati háló alapján fogták el, ami mutatja, hogy a hálózatok stabilak és prediktívek. A topológia számos statikus és dinamikus tulajdonságot meghatároz, például az információ és a járvány terjedését.

=== A valós hálózatok közös tulajdonságai

- *Nagy méret.* A web több milliárd oldal, a Földön 7.6 milliárd ember él.
- *Ritkaság.* A csúcsok fokszáma kicsi a gráf méretéhez képest; egy ember kb. 150 társas kapcsolatot tart fenn.
- *Kis világ.* Az átlagos távolság a csúcsszám logaritmusával nő („hat lépés távolság”).
- *Nagy klaszterezettség.* Valószínű, hogy egy csúcs két szomszédja egymással is szomszédos: a barátom barátja nagy eséllyel az én barátom is. Egy csúcs _klaszterezési együtthatója_ a szomszédai között ténylegesen meglévő élek aránya a lehetséges $binom(k, 2)$-höz.
- *Közösségi szerkezet.* Sűrűn összekötött, egymás közt ritkán kapcsolódó csoportok vannak.
- *Skálafüggetlenség.* A fokszámeloszlás hatványfüggvényt követ: kevés csúcsnak (hubnak) nagyon sok, soknak kevés éle van.

#definicio(name: [Skálafüggetlen hálózat])[
  Egy hálózat _skálafüggetlen_, ha a $k$ fokszámú csúcsok $P(k)$ aránya nagy $k$-ra hatványfüggvényt követ: $P(k) tilde k^(-gamma)$, tipikusan $2 < gamma < 3$.
]
*Az elnevezés oka.* Ha $P(k) = k^(-gamma)$, akkor $P(lambda k) = lambda^(-gamma) k^(-gamma) = lambda^(-gamma) P(k) prop P(k)$, vagyis az argumentum skálázása a függvényt csak arányosan skálázza, és nincs kitüntetett, tipikus fokszám. Log-log ábrán az eloszlás egyenes, $-gamma$ meredekséggel. Egy exponenciális vagy Poisson-eloszlásnak ezzel szemben van jellemző skálája, és a nagy fokszámok valószínűsége gyorsan eltűnik.

== Hálózatmodellek

A modellezés célja olyan mesterséges objektum, amely matematikailag hasonló a valóshoz, és pontos elemzést enged. Két megközelítés van: statikus pillanatképek leírása vagy a valós építési folyamat utánzása.

#definicio(name: [Erdős–Rényi-modell])[
  A $G(n, p)$ gráfnak $n$ csúcsa van, és minden $(i, j)$ pár egymástól függetlenül $p$ valószínűséggel él.
]
Egy csúcs fokszáma $n - 1$ független $"Bernoulli"(p)$ változó összege:
$ P(k) = binom(n-1, k) p^k (1 - p)^(n - 1 - k), $
amelynek átlaga $(n-1)p$. Nagy $n$-re, $n p = "konstans"$ mellett az eloszlás Poisson, a ritka események törvénye szerint. A klaszterezési együttható $p$, mert két szomszéd egymástól függetlenül $p$ eséllyel szomszédos; ritka gráfban ez kicsi. A modellnek gazdag matematikai elmélete van; például $n p > 1$-nél megjelenik az óriáskomponens.

#definicio(name: [Preferenciális kapcsolódás (Barabási–Albert)])[
  A hálózat növekszik: a csúcsok egyenként érkeznek, mindegyik néhány éllel, és az új csúcs egy már meglévő csúcshoz annak _aktuális fokszámával arányos_ valószínűséggel kapcsolódik.
]
A népszerűség tehát vonzó, a gazdag gazdagabb lesz (kumulatív előny): a korán érkezett, sok kapcsolatú csúcsok még többet kapnak. Így hubok alakulnak ki, és a fokszámeloszlás $gamma = 3$ kitevőjű hatványfüggvény.

#table(
  columns: 3,
  [*Tulajdonság*], [*Erdős–Rényi*], [*Barabási–Albert*],
  [kis világ (kis átlagos úthossz)], [igen], [igen],
  [klaszterezési együttható], [kicsi], [nagyobb, mint ER-nél, de a mérettel csökken],
  [skálafüggetlen], [nem (Poisson)], [igen],
)

*Algoritmusok gráfokon.* Ilyen a legrövidebb utak keresése (Dijkstra), a közösségkeresés (Girvan–Newman) és a fontos csúcsok keresése (PageRank). Gyakori könyvtárak a NetworkX és az igraph, vizualizációra a Gephi és a Graphviz.

== Csúcsok fontossága

A cél fontos, központi csúcsok azonosítása, például a legbefolyásosabb személyé, egy egy fontos infrastruktúra-csomóponté vagy egy szuperterjesztőé. A fontosság definíciófüggő.
- *Fokszám* (be- és kifok). A legegyszerűbb mérték, de nem veszi figyelembe, _kik_ a szomszédok.
- *Közelségi centralitás.* $C(x) = 1/(sum_y d(y, x))$, ahol $d(y,x)$ a csúcsok távolsága; az a csúcs központi, amelyik mindenkihez közel van.
- *PageRank.* Eredetileg a webgráfra készült, de más hálózatok csúcsainak fontosságát is méri.

== PageRank

A PageRanket Larry Page és Sergey Brin dolgozta ki a Stanfordon 1996-ban; ez volt a Google első rangsoroló algoritmusa, amely a linkek számát és _minőségét_ is figyelembe veszi. Az alapötlet az, hogy egy oldal fontos, ha fontos oldalak mutatnak rá. Ez önhivatkozó (rekurzív) definíció, amelyet egy iteratív frissítés stacionárius pontja old fel.

*Random surfer modell.* A szörfölő egy oldalról indul, és véletlen bolyongást végez: $alpha$ valószínűséggel, ahol $alpha$ a csillapítási tényező, az aktuális oldal egy véletlen kimenő linkjét követi, $1 - alpha$ valószínűséggel pedig _teleportál_, vagyis egy véletlen oldal címét írja be. Kimenő link nélküli oldalról csak teleportál. Egyes oldalakat gyakrabban látogat, mégpedig azokat, amelyekre sok, gyakran látogatott oldal mutat. Egy csúcs fontossága annak valószínűsége, hogy hosszú idő után éppen ott vagyunk.

=== Markov-láncok

#definicio(name: [Markov-lánc])[
  A _Markov-lánc_ diszkrét idejű sztochasztikus folyamat az $S = {s_1, dots, s_n}$ állapotokon, amelyet a $P = (P_(i j))$ átmenetmátrix ír le; $P_(i j)$ annak valószínűsége, hogy az $i$ állapotból $j$-be lépünk. $P$ négyzetes, elemei nemnegatívak, sorösszegei 1 (sztochasztikus mátrix). A folyamat _emlékezetnélküli_: a következő állapot csak a jelenlegitől függ, a múlttól nem.
]
Gráfon a véletlen bolyongás Markov-lánc: az állapotok a csúcsok, és $P_(i j) = 1/"kifok"(i)$, ha van $i -> j$ él, különben 0.

*Állapotvektor.* $q^t = (q_1^t, dots, q_n^t)$, ahol $q_i^t$ annak valószínűsége, hogy a $t$-edik lépésben az $i$ állapotban vagyunk; elemei $[0,1]$-beliek, összegük 1. A teljes valószínűség tétele szerint
$ q_j^(t+1) = sum_i q_i^t P_(i j), quad "azaz" quad q^(t+1) = q^t P, quad q^t = q^0 P^t. $

#pelda(name: [öt oldal])[
  A linkek (#fref(<fig-web>) ábra): $v_1 -> v_2, v_3$; $v_2 -> v_5$; $v_3 -> v_2$; $v_4 -> v_1, v_2, v_3$; $v_5 -> v_1, v_4$.
  $ P = mat(0, 1/2, 1/2, 0, 0; 0, 0, 0, 0, 1; 0, 1, 0, 0, 0; 1/3, 1/3, 1/3, 0, 0; 1/2, 0, 0, 1/2, 0). $
  A $q^(t+1) = q^t P$ frissítés oszloponként $q_1^(t+1) = 1/3 q_4^t + 1/2 q_5^t$, $q_2^(t+1) = 1/2 q_1^t + q_3^t + 1/3 q_4^t$, $q_3^(t+1) = 1/2 q_1^t + 1/3 q_4^t$, $q_4^(t+1) = 1/2 q_5^t$ és $q_5^(t+1) = q_2^t$. Egy csúcs új valószínűsége tehát a rá mutató csúcsok kifokkal osztott valószínűségeinek összege.
]

#definicio(name: [Stacionárius eloszlás])[
  A $pi$ valószínűségi eloszlás _stacionárius_, ha $pi = pi P$.
]
#tetel(name: [egyértelműség, konvergencia])[
  Ha a lánc _irreducibilis_ (bolyongásnál: a gráf erősen összefüggő) és _aperiodikus_ (bolyongásnál: a gráf köreinek hosszai relatív prímek, legnagyobb közös osztójuk 1; páros gráf például nem ilyen), akkor egyértelmű stacionárius eloszlása van, és bármely $q^0$-ból $q^0 P^t -> pi$. $pi_i$ az $i$ állapotban töltött idő aránya $t -> infinity$ esetén.
]
$pi$ a $P$ _bal oldali_ sajátvektora az 1 sajátértékhez. Sztochasztikus mátrix legnagyobb sajátértéke 1, ehhez tartozik a fő sajátvektor.

*A stacionárius eloszlás kiszámítása.* Kis láncon a $pi = pi P$, $sum pi_i = 1$ lineáris egyenletrendszert oldjuk meg. Nagy láncon, például a weben, a _hatványmódszert_ használjuk: tetszőleges $q^0$-ból $q^t = q^(t-1) P$ szerint iterálunk, amíg $q^t approx pi$. A konvergencia sebességét a _második legnagyobb_ abszolút értékű sajátérték határozza meg: a hiba nagyjából $|lambda_2|^t$-vel csökken.

#feladat[
  Számold ki a fenti öt oldal stacionárius eloszlását!
]
#megoldas[
  A gráf erősen összefüggő ($1 -> 2 -> 5 -> 1$, $5 -> 4 -> 3$, ...) és aperiodikus, mert van 3 hosszú kör ($1 -> 2 -> 5 -> 1$) és 4 hosszú kör ($1 -> 3 -> 2 -> 5 -> 1$), így egyértelmű $pi$ létezik. A fenti egyenletekben $q^t = q^(t+1) = pi$. Ebből $pi_5 = pi_2$ és $pi_4 = pi_5/2 = pi_2/2$, továbbá $pi_3 = pi_1/2 + pi_4/3 = pi_1/2 + pi_2/6$. $pi_1 = pi_4/3 + pi_5/2 = pi_2/6 + pi_2/2 = 2/3 pi_2$, így $pi_3 = pi_2/3 + pi_2/6 = pi_2/2$. A második egyenlettel ellenőrizve $pi_1/2 + pi_3 + pi_4/3 = pi_2/3 + pi_2/2 + pi_2/6 = pi_2$. A normáláshoz a $pi_2$ együtthatóinak összege $2/3 + 1 + 1/2 + 1/2 + 1 = 11/3$, így
  $ pi = (2, 3, 1.5, 1.5, 3)/11 approx (0.182, 0.273, 0.136, 0.136, 0.273). $
  $v_2$ és $v_5$ a legfontosabb: $v_2$-re három oldal mutat, $v_5$ pedig $v_2$ teljes fontosságát megkapja, mert az $v_2$ egyetlen kimenő linkje.
]

#abra(diagram("t16-web-graph"))[Az öt oldal linkgráfja. A csúcsok mérete és a mellettük álló szám a stacionárius eloszlás.] <fig-web>

=== A PageRank-bolyongás

A webgráfon a sima bolyongás két okból nem működik.
+ *Nyelők.* A kimenő link nélküli csúcsok sora a mátrixban csupa 0, így a mátrix nem sztochasztikus, és a bolyongás elakad. Ezért a nyelők sorát egy $v$ eloszlásvektorral, tipikusan az egyenletessel helyettesítjük: $P' = P + d v^T$, ahol $d_i = 1$, ha $i$ nyelő, különben 0.
+ *Az irreducibilitás és az aperiodicitás hiánya.* Zsákutca-részgráfok és periodikus szerkezet is előfordul. Ezért $1 - alpha$ valószínűséggel $v$ szerinti véletlen ugrást, teleportációt vezetünk be:
$ P'' = alpha P' + (1 - alpha) bold(1) v^T, $
ahol $bold(1)$ a csupa 1 vektor, vagyis minden sorhoz ugyanazt a $v^T$-t adjuk.

#pelda(name: [nyelő a diák öt oldalas gráfjában])[
  A diák a fenti gráfból elhagyja a $v_2 -> v_5$ linket, így $v_2$ nyelő lesz, és $P$ második sora csupa 0. $P'$-ben ezt a sort az egyenletes $(1/5, 1/5, 1/5, 1/5, 1/5)$ váltja fel, $P'' = alpha P' + (1 - alpha) 1/5 bold(1) bold(1)^T$ pedig minden elemhez $(1 - alpha)/5$-öt ad. $alpha = 1$-re a $pi = pi P'$ rendszer megoldása $pi = (1/6, 5/12, 5/24, 1/8, 1/12) approx (0.167, 0.417, 0.208, 0.125, 0.083)$, $alpha = 0.85$-re hatványmódszerrel $pi approx (0.175, 0.385, 0.208, 0.136, 0.096)$. A teleportáció az eloszlást az egyenletes felé húzza: a legnagyobb érték csökken, a legkisebbek nőnek.
]

#definicio(name: [PageRank])[
  Egy csúcs _PageRankje_ a $P''$ által meghatározott PageRank-bolyongás stacionárius eloszlásának megfelelő eleme, vagyis a bolyongás hosszú távú látogatási gyakorisága a csúcson.
]
$0 < alpha < 1$ esetén $P''$ minden eleme pozitív, így a lánc irreducibilis és aperiodikus, a PageRank létezik és egyértelmű, és a hatványmódszer konvergál. Mivel $|lambda_2(P'')| <= alpha$, a konvergencia legalább $alpha^t$ ütemű.

*A teleportáció hatásai.* Garantálja az irreducibilitást, a random surfer szemléletből motivált, rugalmasságot ad a személyre szabáshoz és a spam elleni védelemhez, és $P''$ második sajátértékén keresztül szabályozza a konvergencia sebességét.

*A csillapítási tényező.* A Google állítólag, legalábbis kezdetben, $alpha = 0.85$-öt használt. Az $alpha = 0$ szélső esetben minden oldal egyformán valószínű, az eredmény nem függ a gráf topológiájától, mintha minden oldal egyformán fontos lenne, az egyszerű keresőkhöz hasonlóan. $alpha -> 1$ esetén a gráf szerkezete dominál, de a konvergencia lassú, és a nyelő-csapdák ereje nő.

*Manipulálhatóság.* Egy manipulátor $k$ saját csúcsból álló láncot épít, amelyre egy $delta$ PageRankű csúcsról mutat link. Teleportáció nélkül a bolyongás $delta$-val arányos, a csúcsok számával exponenciálisan, $tilde delta 2^k$ szerint növekvő ideig ragadhat a manipulátor részgráfjában. Teleportációval minden lépésben $1 - alpha$ eséllyel kiugrik, így egy ilyen csapdában töltött várható idő korlátos; a teleportáció tehát mérsékli a manipuláció hatását.

*Személyre szabott PageRank.* Teleportáláskor nem egyenletesen választunk oldalt, hanem a felhasználó kedvencei és könyvjelzői közül, az $(r_1, dots, r_n)$ _személyre szabási vektor_ szerint ($v = r$). A kapott eloszlás a felhasználó érdeklődési köréhez közeli oldalakat emeli ki. Spam ellen is használható, ha a teleportáció megbízható oldalakra mutat.

== Kidolgozott feladatok

#feladat[
  Két csúcs: $1 -> 2$, és a 2-es csúcson hurokél van. Számold ki a PageRanket a stacionárius eloszlásból $alpha = 1$ és $alpha = 0.8$ esetén!
]
#megoldas[
  $P = mat(0, 1; 0, 1)$; nyelő nincs, mert a 2-esből a hurok vezet ki.
  $alpha = 1$ esetén $pi = pi P$ szerint $pi_1 = 0$, mert az 1-esre semmi nem mutat, és $pi_2 = 1$. A lánc nem irreducibilis, mert a 2-esből az 1-es nem érhető el, és az összes valószínűség a 2-esben ragad.
  $alpha = 0.8$ esetén $P'' = 0.8 P + 0.2 dot mat(1/2, 1/2; 1/2, 1/2) = mat(0.1, 0.9; 0.1, 0.9)$. Az 1-esbe csak teleportációval lehet jutni, bárhonnan $0.2 dot 1/2 = 0.1$ eséllyel, így $pi_1 = 0.1$ és $pi_2 = 0.9$.
]

#feladat[
  Irányított háromszög: $1 -> 2 -> 3 -> 1$. Számold ki a PageRank első néhány iterációját $q^0 = (1, 0, 0)$-ból $alpha = 1$ és $alpha = 0.7$ esetén! Mi a fő különbség? Mi a gond, ha a teleportáció valószínűsége 0?
]
#megoldas[
  $P$ a ciklikus eltolás: $q^(t+1) = (q_3^t, q_1^t, q_2^t)$.
  $alpha = 1$ esetén $q^1 = (0,1,0)$, $q^2 = (0,0,1)$, $q^3 = (1,0,0)$, és így tovább: az iteráció periodikus, nem konvergál. A stacionárius eloszlás szimmetria miatt létezik és egyértelmű, $pi = (1/3, 1/3, 1/3)$, de a lánc periodikus, mert minden kör hossza 3, ezért a hatványmódszer nem jut el hozzá.
  $alpha = 0.7$ esetén $q^(t+1) = 0.7 dot "eltolás"(q^t) + 0.1 dot bold(1)$, így
  $q^1 = 0.7 (0, 1, 0) + 0.1 = (0.1, 0.8, 0.1)$,
  $q^2 = 0.7 (0.1, 0.1, 0.8) + 0.1 = (0.17, 0.17, 0.66)$,
  $q^3 = 0.7 (0.66, 0.17, 0.17) + 0.1 = (0.562, 0.219, 0.219)$, és így tovább.
  Az eltérés az egyenletestől lépésenként 0.7-szeresére csökken, és $q^t -> (1/3, 1/3, 1/3)$; a teleportáció tehát megszünteti a periodicitást. Teleportáció nélkül a hatványmódszer periodikus gráfon nem konvergál, nem erősen összefüggő gráfon pedig a valószínűség zsákutcákban ragad.
]

#feladat[
  Mi a valószínűsége, hogy a PageRank-bolyongás két teleportálás között pontosan $l$ lépést tesz éleken (linkekre kattintva)? (Nyelők nélkül.)
]
#megoldas[
  Minden lépés egymástól függetlenül $alpha$ valószínűséggel linkkövetés, $1 - alpha$ valószínűséggel teleportáció. Pontosan $l$ linkkövetés, majd egy teleportáció valószínűsége
  $ PP(L = l) = alpha^l (1 - alpha), quad l = 0, 1, 2, dots $
  Ez geometriai eloszlás, amelynek várható értéke $alpha/(1 - alpha)$; $alpha = 0.85$ mellett két ugrás között átlagosan kb. 5.7 kattintás történik.
]

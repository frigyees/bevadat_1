#import "../macros.typ": *

= Logisztikus regresszió és SVM

#vazlat[
  Logisztikus regresszió: (1) osztályozás regresszióval: lineáris pontszám, szigmoid, küszöb; (2) a szigmoid tulajdonságai; (3) célfüggvény: Bernoulli-modell, maximum likelihood, log-veszteség, konvexitás, regularizáció, iteratív optimalizálás; (4) lineáris döntési határ, lineáris szeparálhatóság, Boole-függvények; nemlineáris határ hatványokkal; (5) logitmodell, log-odds. SVM: (6) maximális margó, szupport vektorok; (7) a margó és $||bold(w)||$ kapcsolata, hard és soft margin feladat; (8) zsanérveszteség, $C$ szerepe; veszteségfüggvények összevetése; (9) magasabb dimenzióba transzformálás, példák (polinomiális, radiális, szigmoid), kernel trükk; SVR. (10) Többosztályos osztályozás: one-vs-one, one-vs-rest.
]

== Osztályozás regresszió által

Bináris célváltozóra ($y in {0,1}$) a lineáris regresszió közvetlenül nem alkalmas: a kimenete nem korlátos, nem értelmezhető valószínűségként, és a kiugró, de helyesen osztályozott pontok is elhúzzák. A logisztikus regresszió a generalizált lineáris modellek családjába tartozó bináris osztályozó, amely lineáris pontszámot képez, és abból valószínűséget becsül.
- *Lineáris pontszám.* $z = w_0 + bold(w)^T bold(x)$.
- *Valószínűség.* A szigmoid a pontszámot $p = sigma(z) in (0,1)$ valószínűségi becsléssé alakítja: $p = hat(PP)(y = 1 | bold(x))$.
- *Döntés.* A $p >= t$ küszöb bináris döntést ad; $t$ nem kötelezően 0.5, a költségektől függ (4. tétel).
- *Tanítás.* A modellt log-veszteséggel, maximum likelihood elven tanítjuk, nem a 0/1 címkékre illesztett legkisebb négyzetekkel.

*Jelölés.* Legyen $x_(i 0) = 1$ minden $i$-re, $bold(x)_i = (x_(i 0), x_(i 1), dots, x_(i m))$ és $bold(w) = (w_0, dots, w_m)$, így $w_0 + bold(w)^T bold(x)_i$ helyett $bold(w)^T bold(x)_i$-t írunk. Lineáris regresszióban a hipotézis $h_bold(w)(bold(x)) = bold(w)^T bold(x)$, logisztikusban $h_bold(w)(bold(x)) = sigma(bold(w)^T bold(x))$.

#definicio(name: [Szigmoid (standard logisztikus) függvény])[
  $sigma(z) = 1/(1 + e^(-z))$.
]
A szigmoid alábbi tulajdonságai egyszerű számolással adódnak.
- *Szimmetria.* $sigma(-z) = 1 - sigma(z)$, mert $1 - 1/(1+e^(-z)) = e^(-z)/(1 + e^(-z)) = 1/(e^z + 1)$.
- *Derivált.* $sigma'(z) = e^(-z)/(1+e^(-z))^2 = sigma(z) sigma(-z) = sigma(z)(1 - sigma(z))$.
- *Log-odds.* $log sigma(z)/(1 - sigma(z)) = log e^z = z$.
- *Konvex log-veszteség.* $-log sigma(z) = log(1 + e^(-z))$ konvex $z$-ben.

== A célfüggvény

A szigmoid kimenetére alkalmazott négyzetes veszteség a paraméterekben általában nem konvex, ezért sok lokális minimuma lehet. Helyette valószínűségi modellt írunk fel: $y | bold(x) tilde "Bernoulli"(p)$, ahol $p = h_bold(w)(bold(x))$, azaz $PP(y | bold(x)) = p^y (1-p)^(1-y)$. A független minta likelihoodja $product_i p_i^(y_i) (1 - p_i)^(1 - y_i)$, és ennek negatív logaritmusát minimalizáljuk.

#definicio(name: [Logaritmikus költség])[
  Egy rekordra
  $ "cost"(h_bold(w)(bold(x)), y) = cases(-log h_bold(w)(bold(x)) & "ha" y = 1, -log(1 - h_bold(w)(bold(x))) & "ha" y = 0) = -y log h_bold(w)(bold(x)) - (1-y) log(1 - h_bold(w)(bold(x))), $
  a teljes költség
  $ C(bold(w)) = -1/n sum_(i=1)^n [y_i log h_bold(w)(bold(x)_i) + (1 - y_i) log(1 - h_bold(w)(bold(x)_i))], $
  regularizálva pedig $C(bold(w)) + lambda ||bold(w)||^2$. Az interceptet rendszerint nem büntetjük, $lambda$-t validációval választjuk.
]
Az egyesített alak azért helyes, mert $y = 1$-nél a második, $y = 0$-nál az első tag tűnik el. A log-veszteség a magabiztos, de hibás valószínűségi előrejelzést erősen bünteti: ha $y = 1$ és $p -> 0$, a költség $-> infinity$. A lineáris logitmodell negatív log-likelihoodja konvex, ezért megbízhatóan optimalizálható.

*Gradiens.* $y = 1$-nél $-log sigma(z)$ deriváltja $z$ szerint $-sigma(-z) = sigma(z) - 1$, $y = 0$-nál $-log(1 - sigma(z)) = -log sigma(-z)$ deriváltja $sigma(z)$; mindkét eset $sigma(z) - y$. A láncszabállyal, $partial z \/ partial bold(w) = bold(x)$ felhasználásával
$ nabla C(bold(w)) = 1/n sum_(i=1)^n (h_bold(w)(bold(x)_i) - y_i) bold(x)_i. $
Ez formailag ugyanaz, mint a lineáris regresszió gradiense: a jóslat és a cél különbsége szorozva a bemenettel. Zárt alakú megoldás általában nincs, ezért iteratív módszereket használunk: Newton–Raphson-módszert (IRLS), gradiensmódszert, sztochasztikus vagy mini-batch gradienst.

== Döntési határ, lineáris szeparálhatóság

Mivel $sigma$ szigorúan monoton, $sigma(bold(w)^T bold(x)) >= 0.5 <=> bold(w)^T bold(x) >= 0$. A döntési határ tehát a $bold(w)^T bold(x) = 0$ hipersík, és a logisztikus regresszió lineáris osztályozó.

#definicio(name: [Lineáris szeparálhatóság])[
  Az adat _lineárisan szeparálható_, ha létezik olyan $w_0 + w_1 x_1 + dots + w_p x_p = 0$ hipersík, amelynek egyik oldalán ($bold(w)^T bold(x) > 0$) csak pozitív, a másik oldalán ($bold(w)^T bold(x) < 0$) csak negatív rekordok vannak. Két dimenzióban ez egyenes, háromban sík.
]
A konstans tag nélküli $bold(w)$ vektor merőleges a szeparáló hipersíkra, és az elválasztás irányát adja; $bold(w)^T bold(x)$ az előjeles távolsággal arányos.

*Boole-függvények.* Sok Boole-függvény lineárisan szeparálható, de nem mind. Az ÉS-t az $x_1 + x_2 - 1.5 > 0$, a VAGY-ot az $x_1 + x_2 - 0.5 > 0$ feltétel szeparálja. A XOR nem szeparálható. Ha $w_1 x_1 + w_2 x_2 + b$ szeparálná, akkor $(0,0)$-ra $b < 0$, $(1,1)$-re $w_1 + w_2 + b < 0$, $(1,0)$-ra $w_1 + b > 0$ és $(0,1)$-re $w_2 + b > 0$ teljesülne. Az utóbbi kettőt összeadva $w_1 + w_2 + 2b > 0$, az előbbi kettőt összeadva $w_1 + w_2 + 2b < 0$ adódik, ami ellentmondás.

*Nemlineáris határ.* Ha a változók magasabb hatványait is bevesszük ($x_1^2, x_2^2, x_1 x_2$), a határ az eredeti térben kör, ellipszis vagy más görbe lehet, miközben a modell a kibővített attribútumokban továbbra is lineáris.

#definicio(name: [Logitmodell])[
  A szigmoid inverze a _logitfüggvény_: $"logit"(p) = ln p/(1-p)$. Mivel $p = sigma(bold(w)^T bold(x))$,
  $ ln p/(1 - p) = bold(w)^T bold(x) = w_0 + w_1 x_1 + dots + w_p x_p. $
]
A logisztikus regresszió tehát a _log-esélyt_ (log-odds) modellezi lineárisan, ezért logitmodellnek is nevezik. Ha $x_j$-t a többi változó rögzítése mellett egységnyivel növeljük, az esély ($p/(1-p)$) $e^(w_j)$-szeresére változik.

== Szupport vektor gépek (SVM)

Az SVM alapesetben lineáris, kétosztályos szeparálásra képes, de kiterjeszthető többosztályos osztályozásra, nemlineáris szeparálásra és regresszióra. Lineárisan szeparálható adatra végtelen sok szeparáló hipersík van, és az SVM közülük egy kitüntetettet választ.

#definicio(name: [Margó, szupport vektorok])[
  A _margó_ a szeparáló hipersíkkal párhuzamos két hipersík által határolt legszélesebb sáv, amely nem tartalmaz tanítópontot. Az SVM a _maximális margójú_ szeparáló hipersíkot keresi. A _szupport vektorok_ a margó szélén lévő tanítópontok; soft marginnál a margón belül vagy a rossz oldalon lévők is azok.
]
A széles margó azt jelenti, hogy a határ a lehető legtávolabb halad mindkét osztálytól, így a pontok kis elmozdulására, vagyis a zajra robusztusabb, és jobban általánosít. A megoldást csak a szupport vektorok határozzák meg; a többi pont kis elmozdítása vagy elhagyása nem változtatja meg a hipersíkot (#fref(<fig-svm>) ábra).

#abra(diagram("t07-svm-margin"))[Maximális margójú szeparáló egyenes. A szaggatott margóegyenesek $bold(w)^T bold(x) + b = plus.minus 1$, a bekarikázott pontok a szupport vektorok.] <fig-svm>

#feladat[
  Az egyenes: $2 + x + y = 0$. A pontok: $(-3,0)$, $(0,-3)$, $(-1,0)$, $(0,-1)$, $(0,0)$. Számítsd ki a $2 + x + y$ előjeles értékeket és az egyenestől vett euklideszi távolságot! Mely pontok vannak legközelebb? Miért nem nevezhetjük ezeket automatikusan szupport vektoroknak?
]
#megoldas[
  Egy pont távolsága a $w_0 + bold(w)^T bold(x) = 0$ egyenestől $abs(w_0 + bold(w)^T bold(x))\/norm(bold(w))$. Itt $bold(w) = (1,1)$, $||bold(w)|| = sqrt(2)$, és $s = 2 + x + y$.
  #align(center, table(
    columns: 4,
    [*Pont*], [$s$], [*oldal*], [*távolság*],
    [$(-3, 0)$], [$-1$], [negatív], [$1/sqrt(2)$],
    [$(0, -3)$], [$-1$], [negatív], [$1/sqrt(2)$],
    [$(-1, 0)$], [$1$], [pozitív], [$1/sqrt(2)$],
    [$(0, -1)$], [$1$], [pozitív], [$1/sqrt(2)$],
    [$(0, 0)$], [$2$], [pozitív], [$sqrt(2)$],
  ))
  Az első négy pont van legközelebb, $1/sqrt(2) approx 0.707$ távolságra. A szupport vektor azonban az illesztett SVM fogalma: csak az osztálycímkék ismeretében, a maximális margójú hipersíkhoz viszonyítva dönthető el. Egy tetszőleges egyeneshez legközelebbi pontok nem feltétlenül szupport vektorok, hiszen az egyenes lehet, hogy nem is szeparál, vagy nem maximális margójú.
]

=== A margó és a minimalizálási feladat

Használjuk az $y_i in {-1, +1}$ címkézést és a $z_i = bold(w)^T bold(x)_i + b$ pontszámot; a hipersík $bold(w)^T bold(x) + b = 0$. A $(bold(w), b)$ pár csak skálázás erejéig meghatározott, ezért úgy normalizálunk, hogy a legközelebbi pontokra $y_i (bold(w)^T bold(x)_i + b) = 1$ legyen. Ekkor a margósíkok $bold(w)^T bold(x) + b = plus.minus 1$, távolságuk a hipersíktól $1\/norm(bold(w))$, a margó szélessége $2\/norm(bold(w))$. A margó maximalizálása tehát $||bold(w)||$ minimalizálásával egyenértékű.

#definicio(name: [Hard margin SVM])[
  Lineárisan szeparálható adatra
  $ min_(bold(w), b) 1/2 ||bold(w)||^2 quad "feltéve, hogy" quad y_i (bold(w)^T bold(x)_i + b) >= 1 quad "minden" i"-re". $
]
A feltétel szerint minden pont a helyes oldalon és a margón kívül van. A feladat konvex kvadratikus program, egyértelmű optimummal.

*Soft margin.* Nem szeparálható vagy zajos adatnál a feltétel nem teljesíthető. Ekkor _slack változókat_ engedünk meg, $y_i (bold(w)^T bold(x)_i + b) >= 1 - xi_i$ és $xi_i >= 0$ mellett, és a sértések összegét büntetjük. A legkisebb megengedett $xi_i$ éppen $max(0, 1 - y_i z_i)$, így a feladat feltétel nélküli alakba írható.

#definicio(name: [Soft margin SVM, zsanérveszteség])[
  A _zsanérveszteség_ (hinge loss) $ell_i = max(0, 1 - y_i z_i)$. A soft margin SVM célfüggvénye
  $ min_(bold(w), b) 1/2 ||bold(w)||^2 + C sum_i max(0, 1 - y_i (bold(w)^T bold(x)_i + b)). $
]
A zsanérveszteség 0, ha a pont a helyes oldalon, a margón kívül van ($y_i z_i >= 1$). A margón belül már pozitív, a rossz oldalon 1-nél nagyobb, és lineárisan nő. A logisztikus költség ennek simított változata, amelyben a jól osztályozott pontok is kapnak kis, de pozitív költséget. Az $||bold(w)||^2$ tag a széles margót részesíti előnyben, az összeg a sértéseket bünteti.

*$C$ szerepe.* $C$ a margósértések és a modell egyszerűsége közti kompromisszumot szabályozza, és a regularizációs $lambda$ fordítottjaként viselkedik.
- *Nagy $C$.* A sértések erős büntetése keskenyebb margót, kevesebb tanítóhibát és nagyobb varianciát ad, ami túltanuláshoz vezethet. Elég nagy $C$ csak szeparálható esetben közelíti a hard margin megoldást.
- *Kis $C$.* Erősebb regularizációt, szélesebb margót, több megengedett sértést és nagyobb torzítást ad.
- *Választás.* Az optimális $C$ adatfüggő, ezért validációval választjuk.

A zsanérveszteség nem valószínűségi veszteség: az SVM alapkimenete döntési pontszám, nem valószínűség. Nem szeparálható adatra az SVM olyan hipersíkot talál, amelynek összesített hibája kicsi, és a jó oldalra került pontoktól lehetőleg távol halad.

=== Veszteségfüggvények bináris osztályozásra

#table(
  columns: (auto, 1fr),
  [*Veszteség*], [*Tulajdonságok*],
  [0–1 hiba], [Ez érdekel igazán, de nehéz rá optimalizálni, mert nem folytonos, és a gradiense szinte mindenhol 0.],
  [log-veszteség (logisztikus regresszió)], [Konvex, könnyen optimalizálható, a kimenet címkevalószínűségként értelmezhető, és nagy adaton is jól skálázódik.],
  [zsanérveszteség (SVM)], [Konvex, nem becsül valószínűséget, maximális margójú döntési határt ad, és jól skálázódik.],
)

A három veszteség alakját az $y z$ előjeles margó függvényében is érdemes összevetni (#fref(<fig-losses>) ábra).

#abra(plot("t07-losses"))[A 0–1 hiba, a log-veszteség és a zsanérveszteség az $y z$ margó függvényében ($y in {-1, +1}$). A log-veszteséget 2-es alapú logaritmussal rajzoltuk, hogy 0-ban 1 legyen.] <fig-losses>

== Magasabb dimenzióba transzformálás

Ha az adat nem lineárisan szeparálható, egy $Phi$ leképezéssel (feature map) olyan térbe visszük, ahol már az. Egydimenziós példaként legyenek a pozitív pontok a $[-1, 1]$ intervallumban, a negatívak azon kívül; ezt egyetlen küszöb nem választja szét. A $z_i = (x_i, x_i^2)$ transzformáció után a $z_2 = 1$ egyenes szeparál. A modell a feature térben lineáris, az eredeti térben a határ nemlineáris.

*Transzformációk.* A gyakori választások a következők.
- *Polinomiális.* A komponensek monomjai egy választott fokig: $x$, $x^2$, $x_1 x_2$.
- *Radiális.* $phi_j (bold(x)) = exp(-||bold(x) - bold(c)_j||^2 \/ (2 sigma^2))$. Ez csak a $bold(c)_j$ középponttól vett távolságtól függ, $sigma$ a hatás szélességét szabályozza.
- *Szigmoid.* $phi_j (bold(x)) = sigma(bold(a)_j^T bold(x) + b_j)$ sima küszöbszerű transzformáció. Több ilyen együtt rugalmas határt ad; ez lesz a neurális háló rejtett rétege (8. tétel).

#feladat[
  Adatok (az első két koordináta bináris attribútum, a harmadik a címke): $(1, 1, -)$, $(1, -1, +)$, $(-1, 1, +)$, $(-1, -1, -)$. Melyik Boole-függvény ez? Lineárisan szeparálható-e? Ha nem, alkalmazd a $Phi(bold(x)) = (x_1, x_2, x_1 x_2)$ transzformációt, és add meg a legnagyobb margójú szeparáló síkot!
]
#megoldas[
  A címke pontosan akkor pozitív, ha $x_1$ és $x_2$ előjele eltér, tehát ez a XOR $plus.minus 1$ kódolással. Az eredeti síkban nem szeparálható, mert a pozitív és a negatív pontok egy négyzet két átlóján ülnek; a fenti, ellentmondásra vezető bizonyítás ide is átvihető.
  A transzformáció után a harmadik koordináta $z_3 = x_1 x_2$, amely a két pozitív pontra $-1$, a két negatívra $+1$. A $z_3 = 0$ sík tehát szeparál, $bold(w) = (0, 0, -1)$ és $b = 0$ választással; a pozitív oldal $z_3 < 0$. Ellenőrzésként $y_i (bold(w)^T bold(z)_i + b) = y_i (-z_(i 3)) = 1$ mind a négy pontra, így mind a négy pont a $z_3 = plus.minus 1$ margósíkokon fekszik, és mind szupport vektor. A félmargó $1\/norm(bold(w)) = 1$, a teljes margószélesség 2.
  Ennél szélesebb margó nem lehet, mert a margó legfeljebb akkora, mint a két osztály konvex burkának távolsága. A pozitív burok a $(t, -t, -1)$, a negatív az $(s, s, 1)$ szakasz ($s, t in [-1,1]$), távolságnégyzetük $(t-s)^2 + (t+s)^2 + 4 = 2t^2 + 2s^2 + 4 >= 4$. A burkok távolsága tehát 2, és ezt a fenti sík el is éri.
]

*Kernel trükk.* Az SVM optimalizálása (a duális feladatban) és a predikció csak skaláris szorzatokat igényel. Ezért elég ismerni a _kernelt_, amely közvetlenül a feature térbeli skaláris szorzatot számolja, explicit $Phi$ nélkül:
$ K(bold(x), bold(y)) = chevron.l Phi(bold(x)), Phi(bold(y)) chevron.r. $
Például $K(bold(x), bold(y)) = (bold(x)^T bold(y))^2$ két dimenzióban $Phi(bold(x)) = (x_1^2, sqrt(2) x_1 x_2, x_2^2)$-nek felel meg, mert $(x_1 y_1 + x_2 y_2)^2 = x_1^2 y_1^2 + 2 x_1 x_2 y_1 y_2 + x_2^2 y_2^2$. A radiális (RBF) kernel feature tere végtelen dimenziós, a kernel mégis olcsón számolható. A feature térbeli távolság is kifejezhető a kernellel: $||Phi(bold(x)) - Phi(bold(y))||^2 = K(bold(x),bold(x)) - 2K(bold(x),bold(y)) + K(bold(y),bold(y))$.

*Szupport vektor regresszió (SVR).* A regressziós függvény köré egy előre választott $epsilon$ szélességű toleranciasávot teszünk. A sávon belüli eltérés nem büntetett ($epsilon$-insensitive loss), csak a sávon kívüli. Lapos, kis $||bold(w)||$-jű függvényt keresünk; a szupport vektorok a sáv szélén vagy azon kívül lévő pontok, és $C$ a sávon kívüli hibák büntetését szabályozza. Kernellel nemlineáris regresszió is megoldható.

== Többosztályos osztályozás

A logisztikus regresszió és az SVM bináris, ezért a $c$ osztályos feladatot bináris feladatokra vezetjük vissza.
- *One-versus-one.* Minden osztálypárra külön osztályozót tanítunk, összesen $binom(c, 2) = c(c-1)/2$ darabot. Ez számításigényes, és a páronkénti döntések inkonzisztensek lehetnek (A > B, B > C, C > A), ezért a végső osztályt meghatározó egyesítés, például a szavazás, nem triviális. Jó egyesítéssel a végső döntés akkor is helyes lehet, ha néhány páronkénti osztályozó téved.
- *One-versus-rest.* Osztályonként egy „osztály a többi ellen” modellt tanítunk, összesen $c$ darabot, és új rekordnál a legnagyobb pontszámú osztályt választjuk. A külön becsült valószínűségek összege nem feltétlenül 1.
- *Softmax.* Logisztikus regressziónál alternatíva a közvetlen multinomiális modell: $p_k = e^(z_k) \/ sum_j e^(z_j)$ (8. tétel).

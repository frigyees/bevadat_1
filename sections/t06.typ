#import "../macros.typ": *

= Lineáris regresszió

#vazlat[
  (1) A regresszió feladata, $Y = f(X) + epsilon$; paraméteres és nemparaméteres regresszió; kNN és döntési fa regresszióra. (2) Mi a legjobb tipp: átlag, medián, módusz és a hozzájuk tartozó hibafüggvények. (3) MSE; a torzítás és a variancia definíciója; az MSE felbontása bizonyítással; torzítás–variancia kompromisszum. (4) Az optimális megoldás: a feltételes várható érték. (5) Lineáris regresszió, legkisebb négyzetek, zárt alak. (6) Gradiensmódszer, sztochasztikus gradiens, tanulóráta. (7) Regularizáció (ridge, lasso, elastic net). (8) Négyzetes és abszolút hiba; RSS, RMSE; reziduumok; szórásfelbontás és $R^2$. (9) Polinomiális regresszió, az együtthatók jelentése, interakció; változókiválasztás, tesztek.
]

== A regresszió feladata

A regresszió célja egy folytonos célváltozó felügyelt becslése a többi változóból, például lakásár, mozibevétel vagy diplomaátlag előrejelzése. Az alapfeltevés (1. tétel) $Y = f(X) + epsilon$, ahol $epsilon$ független $X$-től és $EE epsilon = 0$; a cél egy $hat(f)$ becslés, amellyel $hat(Y) = hat(f)(X)$. A fő nehézség a megfelelő változók és a megfelelő modellalak megválasztása.

*Paraméteres és nemparaméteres regresszió.* Paraméteres modellnél előre rögzített függvényosztályban (lineárisban, polinomiálisban) véges sok paramétert optimalizálunk, nemparaméteres modellnél nem rögzítünk alakot. Az utóbbi rugalmasabb, de több adatot igényel, és általában lassabb. Az eddigi módszerek közül kettő nemparaméteres regresszorként is használható.
- *kNN-regresszió.* A jóslat a $k$ szomszéd célértékeinek átlaga vagy súlyozott átlaga ($w_i = 1/d_i^2$).
- *Regressziós fa.* A levél jóslata a benne lévő célértékek átlaga, ami négyzetes veszteségnél az optimális konstans (lásd lent). A vágási kritérium a gyerekcsúcsok elemszámmal súlyozott négyzetes hibájának (varianciájának) csökkentése. A jóslat lépcsős függvény.

#abra(placement: none, diagram("t06-regression-points"))[A feladat pontjai a célértékükkel.] <fig-reg-points>

#feladat[
  Regressziós fával, legfeljebb 3 levéllel vázold, hol húzódhatnak a döntési határok a pontokon (#fref(<fig-reg-points>) ábra)! Mi alapján dönt a fa?
]
#megoldas[
  Két vágás kell. A fa minden vágásnál azt választja, amelyik a gyerekek négyzetes hibaösszegét a legjobban csökkenti, vagyis a hasonló célértékű pontokat egy levélbe gyűjti. Az első vágás egy függőleges egyenes a négy jobb oldali pont előtt, mert a jobb oldali csoport ($approx 0.3$–$0.4$) és a bal oldali kis értékek ($approx 0.1$) szétválasztása csökkenti leginkább a hibát. A második vágás a bal részt vízszintesen vágja ketté a felső 0.4-es pont alatt, mert ez a bal oldal legnagyobb eltérése. A levelek jóslata az átlag: bal felül 0.4, bal alul $approx 0.11$, jobb oldalon $approx 0.3375$.
]

=== Kitérő: mi a legjobb tipp?

Legyen adott a következő minta: 1.3, 1.8, 2, 2, 2, 2.5, 4.4, 4.6, 5, 5.6, 5.6, 5.9, 6.3, 6.7, 7.1, 8.5, 8.9, 9.3, 9.3, 9.6, 9.8. Ha egyetlen számmal kell tippelni, a legjobb tipp attól függ, milyen hibát mérünk.

#allitas[
  (a) $sum_i (x_i - s)^2$-et az átlag minimalizálja. (b) $sum_i |x_i - s|$-et a medián minimalizálja. (c) $sum_i chi(x_i != s)$-t (az eltalálatlan esetek számát) a módusz minimalizálja.
]
#biz[
  (a) $g(s) = sum_i (x_i - s)^2$ konvex parabola, és $g'(s) = -2 sum_i (x_i - s) = 0$ pontosan akkor, ha $s = 1/n sum_i x_i = overline(x)$.
  (b) $h(s) = sum_i |x_i - s|$ konvex és szakaszonként lineáris. Két mintapont között a meredeksége $(\#{x_i < s}) - (\#{x_i > s})$, mert egy egységnyit jobbra lépve minden balra lévő ponttól 1-gyel távolodunk, minden jobbra lévőhöz 1-gyel közeledünk. A függvény tehát addig csökken, amíg jobbra több pont van, mint balra, utána nő. A minimum ott van, ahol a két oldalon egyforma sok pont van, vagyis a mediánnál.
  (c) Az eltalált esetek száma $s$ előfordulásainak száma, ami a módusznál maximális.
]
A fenti mintában a medián (a 11. elem) 5.6, a módusz 2, az átlag $118.2/21 approx 5.63$. A dián szereplő 5.44 számolási hiba, az összeg 118.2.

== Átlagos négyzetes hiba, torzítás és variancia

Regressziónál legtöbbször a négyzetes hibát minimalizáljuk; ez a legkisebb négyzetek módszere (OLS). Az _átlagos négyzetes hiba_ $"MSE"(hat(f)) = EE[(y - hat(f)(x))^2]$, a tanítóhalmazon mért változata $"MSE"_"train" = 1/n sum_(i=1)^n (y_i - hat(f)(x_i))^2$, és hasonlóan definiálható a teszthalmazon mért változat.

A torzítás és a variancia megértéséhez képzeljük el, hogy a teljes modellépítést, vagyis egy új tanítóminta húzását és a tanítást, sokszor megismételjük. Egy rögzített $x$ pontban a kapott $hat(f)(x)$ jóslatok ekkor valószínűségi változók, amelyek véletlensége a tanítóminta véletlenségéből ered.

#definicio(name: [Torzítás és variancia])[
  Rögzített $x$-re, a tanítóminta szerinti várható értékkel:
  $ "Bias"(hat(f)(x)) = f(x) - EE hat(f)(x), quad "Var"(hat(f)(x)) = EE[(hat(f)(x) - EE hat(f)(x))^2] = EE[hat(f)(x)^2] - (EE hat(f)(x))^2. $
]
A _torzítás_ a modell átlagos jóslatának eltérése a valódi értéktől; azt méri, mennyire képes a modellosztály egyáltalán leírni $f$-et. A _variancia_ azt méri, mennyire ingadozik a jóslat a tanítóminta változásával.

#tetel(name: [Az MSE felbontása])[
  Legyen $y = f(x) + epsilon$ egy új megfigyelés rögzített $x$-ben, ahol $EE epsilon = 0$, és $epsilon$ független a tanítómintától (így $hat(f)(x)$-től). Ekkor
  $ "MSE"(hat(f)(x)) = EE[(y - hat(f)(x))^2] = "Var"(hat(f)(x)) + "Bias"^2(hat(f)(x)) + "Var"(epsilon), $
  ahol a várható értéket $epsilon$ és a tanítóminta szerint vesszük.
] <thm-biasvar>
#biz[
  Röviden jelölje $hat(f) = hat(f)(x)$. A négyzetet kifejtve és a várható érték linearitását használva
  $ EE[(y - hat(f))^2] = EE[y^2] + EE[hat(f)^2] - 2 EE[y hat(f)]. $
  A három tagot külön alakítjuk.

  *Első tag.* $EE y = EE[f(x) + epsilon] = f(x)$, mert $f(x)$ konstans és $EE epsilon = 0$. Továbbá $"Var"(y) = EE[(y - EE y)^2] = EE[epsilon^2] = "Var"(epsilon)$. Így $EE[y^2] = "Var"(y) + (EE y)^2 = "Var"(epsilon) + f(x)^2$.

  *Második tag.* A variancia definíciójából $EE[hat(f)^2] = "Var"(hat(f)) + (EE hat(f))^2$.

  *Harmadik tag.* $y$ és $hat(f)$ független, mert az új megfigyelés zaja nem függ a tanítómintától. Ezért $EE[y hat(f)] = EE y dot EE hat(f) = f(x) EE hat(f)$.

  A tagokat összerakva
  $ EE[(y - hat(f))^2] &= "Var"(epsilon) + f(x)^2 + "Var"(hat(f)) + (EE hat(f))^2 - 2 f(x) EE hat(f) \
  &= "Var"(epsilon) + "Var"(hat(f)) + (f(x) - EE hat(f))^2 = "Var"(hat(f)) + "Bias"^2(hat(f)) + "Var"(epsilon). $
]
$"Var"(epsilon)$ a _redukálhatatlan hiba_, amelyet semmilyen modell nem tud csökkenteni. A másik két tag a modellen múlik, és tipikusan ellentétes irányba mozog.

*Torzítás–variancia kompromisszum* (bias–variance tradeoff). A modell bonyolultságának növelésével a torzítás csökken, mert a rugalmas modell közelebb jut $f$-hez, a variancia viszont nő, mert a modell a tanítóminta zajára is ráilleszkedik. A teljes hiba ezért U alakú (#fref(<fig-bias-variance>) ábra), és a minimuma közepes bonyolultságnál van. kNN-nél kis $k$ mellett kicsi a torzítás és nagy a variancia; a mély döntési fa varianciája nagy; a lineáris modell nemlineáris $f$-re nagy torzítású. Ez az alul- és a túltanulás (4. tétel) mennyiségi magyarázata.

#abra(plot("t06-bias-variance"))[Az MSE felbontása a modellbonyolultság függvényében, vázlatosan. A torzítás négyzete csökken, a variancia nő, a redukálhatatlan hiba állandó.] <fig-bias-variance>

== Az optimális megoldás

#allitas[
  Négyzetes veszteségnél az elméleti optimum a feltételes várható érték: $f^*(x) = EE[Y | X = x]$.
]
#biz[
  Rögzített $x$ mellett $EE[(Y - c)^2 | X = x]$-et kell $c$-ben minimalizálni. Ez a „legjobb tipp” (a) pontja az $Y | X = x$ feltételes eloszlásra, amelynek átlaga $EE[Y|X=x]$.
]
Az optimumhoz ismerni kellene az $(X, Y)$ együttes eloszlást. Ha $(X, Y)$ együttesen többváltozós normális, a feltételes várható érték lineáris; ez azonban erős feltevés, és a centrális határeloszlás-tétel önmagában nem garantál többváltozós normalitást. A lineáris modell ettől függetlenül jól értelmezhető és erős viszonyítási alap (baseline); megfelelőségét validációval és reziduumelemzéssel ellenőrizzük.

== Lineáris regresszió

#definicio(name: [Lineáris regresszió, legkisebb négyzetek])[
  A modell $hat(y)_i = w_0 + bold(w)^T bold(x)_i$. A paramétereket a
  $ min_(w_0, bold(w)) 1/n sum_(i=1)^n (y_i - (w_0 + bold(w)^T bold(x)_i))^2 $
  feladat megoldásával kapjuk.
]
Két dimenzióban a modell egyenes, magasabb dimenzióban hipersík. Ha $n > p + 1$, a rendszer túlhatározott: nincs olyan hipersík, amelyre minden pont illeszkedik, ezért a négyzetes értelemben legkisebb eltérésűt keressük.

*Zárt alak.* Írjuk a konstans tagot a vektorba ($x_(i 0) = 1$), és legyen $X in RR^(n times (p+1))$ az adatmátrix. A célfüggvény $||bold(y) - X bold(w)||^2$, a gradiense $-2 X^T (bold(y) - X bold(w))$. Ezt nullává téve a _normálegyenleteket_ kapjuk, $X^T X bold(w) = X^T bold(y)$, amelyek teljes oszloprang esetén $bold(w) = (X^T X)^(-1) X^T bold(y)$-t adják. A feladat konvex, így ez globális minimum. A gyakorlatban nem számolunk explicit mátrixinverzt, mert numerikusan instabil és drága; QR- és SVD-alapú megoldókat használunk, nagy vagy folyamatosan érkező adaton pedig gradiens- és sztochasztikus gradiensmódszert.

=== Gradiensmódszer

Egy $L$ függvény minimumhelyét úgy keressük, hogy mindig kis lépést teszünk a legnagyobb csökkenés irányába, amely $-nabla L$:
$ bold(w) <- bold(w) - eta nabla L(bold(w)). $
Megfelelő regularitási feltételek és lépésköz mellett a módszer lokális minimumhoz konvergál, ami nem feltétlenül globális; a beragadás ellen több kezdőpontról indíthatunk. A lineáris regresszió négyzetes célfüggvénye konvex, így megfelelő lépésközzel a globális minimumhoz tartunk.

*Sztochasztikus gradiensmódszer (SGD).* A teljes adathalmaz hibájának gradiense helyett mindig egyetlen rekordét számoljuk. Egy $(bold(x), y)$ rekordra legyen $"Err" = w_0 + bold(w)^T bold(x) - y$; ekkor
$ (partial "Err"^2)/(partial w_0) = 2 "Err", quad (partial "Err"^2)/(partial w_i) = 2 "Err" dot x_i, $
és a frissítés, a 2-es szorzót a rátába olvasztva,
$ w_0 <- w_0 - "lrate" dot "Err", quad w_i <- w_i - "lrate" dot "Err" dot x_i. $
Véletlen kezdőértékből indulunk, a tanítóadatokat véletlen sorrendben járjuk be, és rekordonként kiszámoljuk a hibát, a gradienst és a frissítést; ezt elég sok körön át ismételjük. A lépések olcsók, ezért a módszer nagy adaton és adatfolyamon is használható. Az egyes lépések viszont zajosak, és egy lépés nem feltétlenül csökkenti a teljes hibát. Köztes megoldás a mini-batch, amely kis rekordcsoportokkal dolgozik.

*Tanulóráta* ($eta$ vagy $alpha$; a $lambda$ jelet a regularizációra tartjuk fenn). Túl nagy érték oszcillációt vagy divergenciát, túl kicsi lassú konvergenciát okoz. A ráta iterációnként csökkenthető vagy adaptívan választható.

*Kézi számolás.* Egy gradienslépést a következő lépésekben végzünk el.
+ Felírjuk a hibát a paraméterek függvényeként a számokat behelyettesítve: $"err" = w_0 + w_1 x_1 + w_2 x_2 - y$.
+ A láncszabály szerint $partial "err"^2 \/ partial w_j = 2 "err" dot partial "err" \/ partial w_j$, ahol $partial "err" \/ partial w_j = x_j$ és $x_0 = 1$.
+ Átlagolt célfüggvénynél ($1/n sum$) a rekordonkénti gradiensek átlagát vesszük.
+ Minden paraméter új értéke a régi érték mínusz a ráta és a gradiens szorzata, ahol a gradienst minden paraméternél a _régi_ értékekkel számoljuk.

#feladat[
  $e = w_0 + w_1 x_1 + w_2 x_2$ regressziós egyenlet; egy megfigyelésre $x_1 = 2$, $x_2 = -1$, a célérték 3. Fejezd ki a négyzetes hibát $w_0, w_1, w_2$ függvényeként, és add meg a parciális deriváltjait!
]
#megoldas[
  $"err" = w_0 + 2 w_1 - w_2 - 3$, a négyzetes hiba $"err"^2 = (w_0 + 2 w_1 - w_2 - 3)^2$. A láncszabállyal a külső derivált $2 "err"$, a belső az adott változó együtthatója:
  $ (partial "err"^2)/(partial w_0) = 2(w_0 + 2w_1 - w_2 - 3), quad (partial "err"^2)/(partial w_1) = 4(w_0 + 2w_1 - w_2 - 3), quad (partial "err"^2)/(partial w_2) = -2(w_0 + 2w_1 - w_2 - 3). $
  A dián a $w_0$ és a $w_2$ szerinti derivált előjele felcserélődött; a fenti a helyes.
]

#feladat[
  Három címkézett rekord a síkon (a harmadik koordináta a címke): $(0,0,-2)$, $(0,1,1)$, $(1,0,2)$. Határozd meg az $y = w_1 x_1 + w_2 x_2 + w_0$ együtthatóit a négyzetes eltérés minimalizálásával a) analitikusan, b) gradiensmódszerrel, c) sztochasztikus gradiensmódszerrel, $w_0 = w_1 = w_2 = 1$ kezdőpontból, $0.25$ tanulórátával!
]
#megoldas[
  a) Három pont és három paraméter esetén pontos illesztés is lehetséges, ezért egyenletrendszert oldunk meg. A $(0,0)$ pontból $w_0 = -2$, a $(0,1)$ pontból $w_0 + w_2 = 1$, tehát $w_2 = 3$, az $(1,0)$ pontból $w_0 + w_1 = 2$, tehát $w_1 = 4$. A modell $hat(y) = -2 + 4 x_1 + 3 x_2$, a tanítóhiba 0, így ez globális minimum.

  b) $L(bold(w)) = 1/3 sum_i r_i^2$, ahol $r_i = w_0 + w_1 x_(i 1) + w_2 x_(i 2) - y_i$, és $nabla L = 2/3 sum_i r_i (1, x_(i 1), x_(i 2))$. A kezdőpontban a reziduumok $r = (1 - (-2), 1 + 1 - 1, 1 + 1 - 2) = (3, 1, 0)$, így
  $ nabla L = 2/3 [3 (1,0,0) + 1 (1,0,1) + 0 (1,1,0)] = (8/3, 0, 2/3), $
  és az új pont $(1,1,1) - 0.25 (8/3, 0, 2/3) = (1/3, 1, 5/6)$. Folytatva 10 lépés után $approx (-0.684, 2.122, 1.284)$, 100 lépés után $approx (-1.979, 3.971, 2.971)$, 300 lépés után $(-2.000, 4.000, 3.000)$ adódik, az MSE ekkor $approx 2.3 dot 10^(-12)$.

  c) Egy rekordra $nabla (r^2) = 2 r (1, x_1, x_2)$, így a lépés $bold(w) <- bold(w) - 0.5 r (1, x_1, x_2)$. Az első kör a megadott sorrendben:
  - $(0,0,-2)$: $r = 1 + 2 = 3$, és csak $w_0$ változik: $w_0 = 1 - 1.5 = -0.5$, így $bold(w) = (-0.5, 1, 1)$.
  - $(0,1,1)$: $r = -0.5 + 1 - 1 = -0.5$, és $w_0$ és $w_2$ $0.25$-tel nő: $bold(w) = (-0.25, 1, 1.25)$.
  - $(1,0,2)$: $r = -0.25 + 1 - 2 = -1.25$, és $w_0$ és $w_1$ $0.625$-tel nő: $bold(w) = (0.375, 1.625, 1.25)$.
  További körökkel szintén $(-2, 4, 3)$-hoz tartunk. Az adott lépésben a 0 értékű bemenethez tartozó súly nem változik.
]

== Regularizáció

#definicio(name: [Büntetett legkisebb négyzetek])[
  $ min_(w_0, bold(w)) 1/n sum_i (y_i - w_0 - bold(w)^T bold(x)_i)^2 + lambda dot "penalty"(bold(w)), quad lambda >= 0. $
  A _ridge_ (L2) büntetés $||bold(w)||_2^2$, amely zsugorítja az együtthatókat. A _lasso_ (L1) büntetés $||bold(w)||_1$, amely egyes együtthatókat pontosan nullára vihet, vagyis változót választ ki. Az _elastic net_ az L1 és az L2 büntetés kombinációja.
]
$lambda$ a büntetés erőssége, amelyet validációval választunk. $lambda = 0$ a sima OLS, nagy $lambda$ erős egyszerűsítést jelent, nagyobb torzítással és kisebb varianciával. Az interceptet ($w_0$) rendszerint nem büntetjük. A változók skálázása fontos, mert a büntetés minden együtthatót azonos mércével mér.

== Hibafüggvények, reziduumok, $R^2$

*Négyzetes és abszolút hiba.* A négyzetes veszteség erősebben bünteti a nagy reziduumokat, ezért érzékeny a kiugró értékekre; az abszolút veszteség robusztusabb. Kiugró értékek nélkül a kettő gyakran hasonló trendet ad. A veszteség azt is meghatározza, melyik középérték optimális: négyzetes veszteségnél az átlag, abszolútnál a medián.

*Négyzetes hibafüggvények.* $"RSS" = "SSE" = sum_i (y_i - hat(y)_i)^2$, $"MSE" = "RSS"/n$, $"RMSE" = sqrt("RSS"/n)$. Ezek egymás monoton függvényei, ezért bármelyiket minimalizálva ugyanazt a modellt kapjuk. Az RMSE a célváltozó mértékegységében van.

*Reziduumok.* Az $i$-edik reziduum $e_i = y_i - hat(y)_i$. OLS-ben, konstans tag mellett a tanítóreziduumok átlaga 0, mert a $w_0$ szerinti normálegyenlet éppen $sum_i e_i = 0$; új adatra ez nem igaz. A reziduumábrán (a reziduumot a jóslat vagy egy változó függvényében ábrázolva) görbületet, tölcséralakot, kiugró pontokat és függést keresünk. A görbület hiányzó nemlinearitásra, a tölcséralak nem állandó szórásra utal.

#definicio(name: [Szórásfelbontás, $R^2$])[
  $"TSS" = sum_i (y_i - overline(y))^2$ a teljes, $"RSS" = sum_i (y_i - hat(y)_i)^2$ a reziduális, $"ESS" = sum_i (hat(y)_i - overline(y))^2$ a modell által magyarázott négyzetösszeg. Konstans tag mellett, tanítóadaton $"TSS" = "ESS" + "RSS"$, és
  $ R^2 = 1 - "RSS"/"TSS". $
]
A felbontás oka, hogy $y_i - overline(y) = (hat(y)_i - overline(y)) + e_i$, és a $sum_i (hat(y)_i - overline(y)) e_i$ kereszttag 0, mert az OLS reziduumvektora merőleges a konstans vektorra és az illesztett értékekre. $R^2$ a magyarázott hányad; tanítóadaton $[0,1]$-beli, és a nagyobb érték jobb. Tesztadaton negatív is lehet, ha a modell rosszabb az átlaggal való becslésnél. Értékeléskor $R^2$ mellett RMSE-t vagy MAE-t és reziduumábrát is nézünk.

== Polinomiális regresszió, együtthatók, interakció

*Polinomiális regresszió.* A magyarázó változók hatványait, sőt más függvényeit ($log$, $exp$) is bevesszük. A modell _a paraméterekben_ lineáris marad, ezért ugyanazzal a módszerrel illeszthető. Magas fokszám túltanuláshoz vezet: a polinom áthalad a tanítópontokon, és közöttük vadul oszcillál.

*Az együtthatók jelentése.* $EE[Y | X = x] = w_0 + w_1 x_1 + w_2 x_2$ esetén, $x_2$-t rögzítve, $x_1$ egységnyi növekedése a modell szerinti feltételes átlagot $w_1$-gyel változtatja. Ez feltételes asszociáció; oksági hatásként csak további feltevésekkel értelmezhető. Polinomiális tagnál, $EE[Y|X=x] = w_0 + w_1 x_1 + w_2 x_1^2$ esetén, a meredekség $partial EE[Y|X] \/ partial x_1 = w_1 + 2 w_2 x_1$, tehát $x_1$ értékétől függ.

*Interakció.* Az $y_i = w_0 + w_1 x_(1 i) + w_2 d_i x_(1 i) + u_i$ modellben $d_i$ bináris (dummy) változó. Ekkor $partial y_i \/ partial x_(1 i) = w_1 + w_2 d_i$, vagyis a meredekség a csoporttól függ; például a fizetés tapasztalat szerinti meredeksége nemenként eltérhet.

== Változókiválasztás és statisztikai tesztek

Csak azokat az attribútumokat érdemes bevenni, amelyek valóban további magyarázóerővel bírnak.
- *Előrehaladó kiválasztás.* A nullmodellből indulunk, és mindig azt a változót vesszük be, amelyik legjobban csökkenti a négyzetes hibát.
- *Hátratartó kiválasztás.* A teljes modellből indulunk, és egyesével elhagyjuk azt a változót, amelynek elhagyásával a magyarázóerő a legkevésbé csökken, amíg a csökkenés nem szignifikáns.
- *Kevert kiválasztás.* Előrehaladóan veszünk be változókat, de minden lépésben ellenőrizzük, hogy valamelyik korábbi változó elhagyása szignifikánsan csökkenti-e a magyarázóerőt.

*Statisztikai tesztek.* A t-próba egy együttható nullától való eltérését vizsgálja a lineáris modell feltevései mellett. Az F-próba beágyazott modelleket vagy több együtthatót hasonlít össze egyszerre. Érvényességükhöz helyes modellalak, valamint függetlenségi és varianciafeltevések kellenek. A p-érték nem hatásméret, nem oksági bizonyíték és nem predikciós mutató; predikciós célnál a teszteket validációs és tesztmutatókkal együtt értelmezzük.

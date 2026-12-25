#import "../macros.typ": *

= Együttes módszerek osztályozásra

#vazlat[
  (1) A tömegek bölcsessége; ensemble: több alapmodell kombinálása szavazással, átlagolással vagy tanult metamodellel. (2) Miért működik: független hibák és a binomiális számítás; a hibák hasonlósága korlátozza a nyereséget; statisztikai, számítási, reprezentációs ok. (3) Bagging: bootstrap, a bekerülés valószínűsége ($1 - 1/e$), összesítés, OOB-becslés. (4) Véletlen altér, véletlen erdő, hangolás, változófontosság. (5) A boosting és a bagging különbsége; AdaBoost (algoritmus, képletek, kidolgozott példa, a súlyfrissítés egyszerűsítése). (6) Gradient boosting: reziduumokra tanuló fák, tanulási ráta, negatív gradiens. (7) Metamodell: blending, stacking (OOF). (8) Félig felügyelt tanulás, öntanítás. (9) Kiegyensúlyozatlan osztályok, alul- és túlmintavételezés, SMOTE, helyes kiértékelés.
]

== A tömegek bölcsessége

Galton 1906-ban egy vásári versenyen azt találta, hogy 787 értékelhető becslés átlaga $approx 1197$ font volt, a valódi tömeg pedig 1197 font; a tippek középső fele 1162 és 1236 font közé esett. Az eltérő becslések hibái részben kiegyenlítik egymást. Ehhez sokféle nézőpont, viszonylagos függetlenség, decentralizált információ és megfelelő összesítés kell. A gépi tanulásban ennek megfelelője a modellek _hasznos különbözősége_.

#definicio(name: [Ensemble módszer])[
  Több alapmodell előrejelzését kombináljuk. Osztályozásnál szavazhatunk a címkékre, vagy átlagolhatjuk az osztályvalószínűségeket; regressziónál átlagolunk. A kombinálás szabályát külön modell, _metamodell_ is megtanulhatja.
]

=== Mikor hibázik a többség?

#pelda(name: [Három független modell])[
  Bináris osztályozásnál egy objektumon mindhárom modell $0.4$ valószínűséggel hibázik, egymástól függetlenül. A többség akkor hibás, ha legalább ketten hibáznak. A hibázók száma binomiális eloszlású:
  $ PP(K = 2) = binom(3,2) 0.4^2 dot 0.6 = 0.288, quad PP(K = 3) = 0.4^3 = 0.064. $
  A 3-as szorzó azt fejezi ki, hogy háromféleképpen választható ki a helyesen döntő modell. Az együttes hibája $0.352$, pontossága $64.8% > 60%$.
]

Általában $n$ (páratlan) modellnél $K tilde "Bin"(n, 0.4)$, és a többség akkor hibás, ha $K > n/2$. 101 modellnél
$ PP(K >= 51) = sum_(k=51)^101 binom(101, k) 0.4^k 0.6^(101-k) approx 0.0209, $
vagyis a pontosság $approx 97.9%$. A nagy számok törvénye szerint $K/n -> 0.4 < 1/2$, így $n -> infinity$ esetén az együttes hibája 0-hoz tart, ha a hibák függetlenek, és minden modell jobb a véletlennél. Ha a modellek 0.5-nél rosszabbak, a szavazás éppen rontja az eredményt.

*A hibák hasonlósága.* Ugyanannak a modellnek a másolatai ugyanazokat a hibákat követik el, ezért a többségi döntés nem javít: 100 egyforma fa ugyanaz, mint 1. A hibák eltérő tanítóminták mellett is összefügghetnek, és ez korlátozza a nyereséget.

#pelda(name: [Ugyanannyi hiba, más többségi döntés])[
  Tíz objektumon három modell mindegyike 4-et ront el, tehát mindegyik 60%-os. Ha mindhárom az 1–4. objektumot rontja el, a többség is ezeket, és a pontosság 60%. Ha $M_1$ az 1–4., $M_2$ a 4–7., $M_3$ a 7–10. objektumot rontja el, a többség csak ott téved, ahol legalább ketten, vagyis a 4. és a 7. objektumon, így a pontosság 80%. Itt nem feltételeztünk függetlenséget, csak egy konkrét elrendezést.
]

*A kombinálás okai.* Három ok miatt segíthet a kombinálás.
- *Statisztikai ok.* Két fa ugyanannyi tanítópontot eltalálhat, mégis eltérhet új adaton. Az összesítés csökkenti, mennyire függünk egy fa kiválasztásától; ez varianciacsökkentés.
- *Számítási ok.* Egy neurális háló más kezdősúlyokkal más lokális optimumhoz jut, és a kombináció mérsékli ennek hatását.
- *Reprezentációs ok.* Egy egyszerű szabály kevésféle határt ír le, több egyszerű szabály kombinációja összetettebbet, például döntési tönkök súlyozott összege.

== Bagging

#definicio(name: [Bagging (bootstrap aggregating)])[
  + Az $n$ rekordos tanítóhalmazból visszatevéssel $n$-szer húzva _bootstrap mintát_ készítünk, és ezt $B$-szer ismételjük.
  + Minden mintán ugyanazzal az eljárással, például döntési fával, külön modellt tanítunk. Ezek egymástól függetlenül, párhuzamosan taníthatók.
  + Új rekordnál összesítünk: osztályozásnál szavazással vagy valószínűségátlaggal, regressziónál átlaggal.
]
Egy bootstrap mintában egy rekord többször is szerepelhet, mások kimaradnak. Például 10 rekordból a $(7, 8, 10, 8, 2, 5, 10, 10, 5, 9)$ minta 6 különböző rekordot tartalmaz (2, 5, 7, 8, 9, 10); a 10-es háromszor szerepel, az 1, 3, 4 és 6 kimaradt.

#allitas[
  $n$ rekordból $n$ független, visszatevéses húzással egy adott rekord bekerülésének valószínűsége $1 - (1 - 1/n)^n -> 1 - e^(-1) approx 63.2%$.
]
#biz[
  Egy húzásnál a rekord $1 - 1/n$ valószínűséggel marad ki. A húzások függetlenek, így mind az $n$ húzásból $(1 - 1/n)^n$ valószínűséggel marad ki, és a bekerülés ennek komplementere. Ismert határérték, hogy $(1 - 1/n)^n -> e^(-1)$. $n = 10$-re a bekerülés valószínűsége $1 - 0.9^10 approx 65.13%$.
]
Egy bootstrap minta tehát a rekordok kb. 63%-át tartalmazza, a kimaradó kb. 37% ingyenes validációs adat.

*Szavazás vagy átlag.* Három modell egy új $x^*$-ra $P(y = +1 | x^*)$-t $0.90$-nek, $0.40$-nek és $0.40$-nek becsli. 0.5-ös küszöbbel a címkék $+1, -1, -1$, a többségi szavazás tehát $-1$. A valószínűségátlag $(0.9 + 0.4 + 0.4)/3 = 17/30 approx 0.567 > 0.5$, ez $+1$-et ad. A két összesítés tehát eltérhet, mert az átlag a magabiztosságot is figyelembe veszi.

#definicio(name: [Out-of-bag (OOB) becslés])[
  Egy rekord egy modellhez képest _out-of-bag_, ha kimaradt annak tanítómintájából. A rekord OOB-becslése a rá nézve OOB modellek becsléseinek összesítése. Az OOB-becslések és a valódi címkék összevetéséből OOB-mutatót (hibát) számolunk, külön validációs halmaz nélkül.
]
Ha például a 6. rekordot $M_1$ és $M_2$ nem látta ($0.80$, $0.60$), $M_3$ viszont látta ($0.90$), az OOB-becslés $(0.80 + 0.60)/2 = 0.70$, a $0.90$-et kihagyjuk. Egy olyan rekordhoz, amelyet minden modell látott, még nincs OOB-becslés; sok modellnél ez ritka, valószínűsége $0.632^B$.

A bagging az _instabil_, nagy varianciájú modelleknél segít. A tanítóminta kis változása jelentősen módosítja például egy mély döntési fát, és az összesítés ezt az ingadozást csökkenti. Stabil modellen, például lineáris regresszión vagy nagy $k$-jú kNN-en keveset ér.

== Véletlen altér és véletlen erdő

*Véletlen altér* (random subspace). Az alapmodellek eltérő, véletlenül választott, esetleg átfedő attribútum-részhalmazokat használnak, a sorok azonosak maradhatnak. Egy alapmodell a teljes tanítás alatt ugyanazt a részhalmazt használja.

#definicio(name: [Véletlen erdő (random forest)])[
  Sok döntési fát tanítunk külön bootstrap mintákon, és _minden csomópontban_ véletlenül kisorsolunk $m$ attribútumjelöltet a $p$-ből; a vágást csak ezek közül választjuk. Az összesítés osztályozásnál szavazás vagy valószínűségátlag, regressziónál átlag. A fák párhuzamosan taníthatók.
]
Ha mindig ugyanaz az erős attribútum döntene a gyökérben, sok fa hasonló lenne, és a hibáik összefüggnének. A jelöltek sorsolása csökkenti a fák hibáinak hasonlóságát (dekorrelál), így az átlagolás többet ér. Osztályozásnál gyakori kiindulás $m approx sqrt(p)$, de ez hangolandó heurisztika.

*Hangolás.* A fák számának növelése stabilabb összesítést ad több számítás árán; a többletnyereség egyre kisebb, de túl sok fa nem ront. Az attribútumjelöltek száma a fák erőssége és hasonlósága közti kompromisszumot szabályozza: nagy $m$ erős, de hasonló fákat ad. A minimális levélméret és a maximális mélység a fák összetettségét szabályozza. Ezeket validáción vagy OOB-becsléssel választjuk.

*Változófontosság.* Kétféleképpen mérhető.
- *Impuritáscsökkenés.* A vágások mintaszámmal súlyozott inhomogenitás-csökkenését attribútumonként összesítjük. Ez előnyben részesítheti a sok értékű attribútumokat.
- *Permutációs fontosság.* Validációs adaton mérjük, mennyit romlik a teljesítmény, ha egy attribútum értékeit véletlenül összekeverjük.
Összefüggő változók egymás szerepét helyettesíthetik, ilyenkor a fontosság megoszlik köztük. A fontosság a modell előrejelzéséhez kapcsolódik, okozati hatást nem bizonyít. Egy teljes erdő nehezebben áttekinthető, mint egy kis fa.

== Boosting

#table(
  columns: 3,
  [], [*Bagging*], [*Boosting*],
  [új alapmodell tanítása], [új bootstrap mintán], [az addigi hibák alapján],
  [függ az előző modelltől?], [nem], [igen],
  [a körök párhuzamosíthatók?], [igen], [nem, egymásra épülnek],
  [mit csökkent elsősorban?], [varianciát], [torzítást (gyenge tanulókból erőset)],
)
A hiba szerepe algoritmusonként eltér: AdaBoostnál a pontok _súlyai_ változnak, gradient boostingnál az új modell által megtanulandó _célértékek_.

=== AdaBoost

Az alapmodell tipikusan _döntési tönk_, vagyis egyetlen feltételt vizsgáló, kétlevelű fa, például $x < 3.5 -> +1$, különben $-1$. A címkék $plus.minus 1$.

#definicio(name: [AdaBoost (klasszikus bináris)])[
  A kezdősúlyok $D_1(i) = 1/n$. Minden $t = 1, dots, T$ körben a következőket tesszük.
  + Tanítunk egy $h_t$ osztályozót a $D_t$ súlyokkal, a súlyozott hibát minimalizálva.
  + Kiszámoljuk a súlyozott hibát: $epsilon_t = sum_(i: h_t (x_i) != y_i) D_t (i)$.
  + Kiszámoljuk a modellsúlyt: $alpha_t = 1/2 ln((1 - epsilon_t)\/epsilon_t)$.
  + Frissítjük a pontsúlyokat: $D_(t+1)(i) = D_t (i) exp(-alpha_t y_i h_t (x_i)) \/ Z_t$, ahol $Z_t$ a szorzás utáni súlyok összege (normalizálás).
  A végső döntés $F(x) = sum_(t=1)^T alpha_t h_t (x)$ és $H(x) = "sign" F(x)$.
]
$D_t (i)$ a tanítópont fontossága, $alpha_t$ a modell szavazatának erőssége. $0 < epsilon_t < 1/2$ esetén $alpha_t > 0$, és kisebb hibához nagyobb súly tartozik: $epsilon_t -> 0$ esetén $alpha_t -> infinity$, a véletlen szintű $epsilon_t = 1/2$ esetén $alpha_t = 0$. Helyes válasznál $y_i h_t (x_i) = +1$, a szorzó $e^(-alpha_t) < 1$, tehát a súly csökken; téves válasznál a szorzó $e^(alpha_t) > 1$, tehát a súly nő. Így a következő modell a nehéz pontokra koncentrál.

#allitas(name: [a frissítés egyszerű alakja])[
  $0 < epsilon_t < 1/2$ és $sum_i D_t (i) = 1$ mellett
  $ D_(t+1)(i) = cases(D_t (i) \/ (2 epsilon_t) & "ha" h_t "téved" i"-n", D_t (i) \/ (2(1 - epsilon_t)) & "ha helyes"), $
  és a $h_t$ által elrontott pontok új összsúlya pontosan $1/2$.
]
#biz[
  $e^(alpha_t) = sqrt((1 - epsilon_t)/epsilon_t)$ és $e^(-alpha_t) = sqrt(epsilon_t \/ (1 - epsilon_t))$. A szorzás utáni összeg
  $ Z_t = epsilon_t e^(alpha_t) + (1 - epsilon_t) e^(-alpha_t) = sqrt(epsilon_t (1 - epsilon_t)) + sqrt(epsilon_t (1 - epsilon_t)) = 2 sqrt(epsilon_t (1 - epsilon_t)). $
  Téves pontnál $e^(alpha_t) \/ Z_t = sqrt((1-epsilon_t)\/epsilon_t) \/ (2 sqrt(epsilon_t (1-epsilon_t))) = 1 \/ (2 epsilon_t)$, helyesnél hasonlóan $1 \/ (2(1-epsilon_t))$. A téves pontok összsúlya így $epsilon_t \/ (2 epsilon_t) = 1/2$.
]
Ebből következik, hogy az előző modell az új súlyokkal pontosan véletlen szintű ($epsilon = 1/2$), így a következő körben nem választható újra. A következő modellnek tehát valami újat kell tudnia.

#pelda(name: [AdaBoost három körben])[
  Tíz pont van a számegyenesen, $x_i = i$, a címkék $y = (+,+,+,-,-,-,-,-,+,+)$. Három adott tönköt használunk: $h_1$: $x < 3.5 -> +1$, különben $-1$, amely a 9. és a 10. pontot rontja el; $h_2$: $x < 8.5 -> -1$, különben $+1$, amely az 1–3. pontot rontja el; $h_3 equiv +1$, amely a 4–8. pontot rontja el.

  *1. kör.* $D_1 = 1/10$ mindenhol. $epsilon_1 = D_1(9) + D_1(10) = 0.2$, $alpha_1 = 1/2 ln 4 approx 0.69315$. A szorzó helyes pontnál $e^(-alpha_1) = 1/2$, tévesnél $e^(alpha_1) = 2$. Szorzás után az 1–8. pontok súlya $1/20$, a 9–10. pontoké $1/5$, és $Z_1 = 8/20 + 2/5 = 0.8$. Normalizálva $D_2 = 1/16$ az 1–8. és $1/4$ a 9–10. pontokon, vagyis a két téves pont együtt a súly felét kapja. Az egyszerű alakkal ugyanez: $D_1/(2 dot 0.2) = 1/4$ és $D_1/(2 dot 0.8) = 1/16$.

  *2. kör.* $h_2$ az 1–3. pontot rontja el: $epsilon_2 = 3/16 = 0.1875$, $alpha_2 = 1/2 ln(13\/3) approx 0.73317$. Az új súlyok az egyszerű alakkal: a téves pontokon $(1\/16) \/ (2 dot 3\/16) = 1\/6$, a helyes 4–8. pontokon $(1\/16) \/ (2 dot 13\/16) = 1\/26$, a helyes 9–10. pontokon $(1\/4) \/ (13\/8) = 2\/13$. Ellenőrzésként $3/6 + 5/26 + 4/13 = 1$, és $Z_2 = sqrt(39)/8 approx 0.7806$.

  *3. kör.* $h_3 equiv +1$ a 4–8. pontot rontja el: $epsilon_3 = 5/26 approx 0.1923 < 1/2$, pedig öt pontot ront el, mert ezek aktuális súlya kicsi. $alpha_3 = 1/2 ln 21/5 approx 0.71754$.

  *Végső döntés.* Egy csoporton belül minden pont ugyanazt a választ kapja, így csoportonként számolunk:
  #align(center, table(
    columns: 4,
    [*Pontok*], [*$y$*], [*$h_1, h_2, h_3$*], [*$F$*],
    [1–3.], [$+1$], [$+, -, +$], [$0.69315 - 0.73317 + 0.71754 approx +0.6775$],
    [4–8.], [$-1$], [$-, -, +$], [$-0.69315 - 0.73317 + 0.71754 approx -0.7088$],
    [9–10.], [$+1$], [$-, +, +$], [$-0.69315 + 0.73317 + 0.71754 approx +0.7576$],
  ))
  Mind a tíz pontot helyesen osztályozzuk, pedig a három tönk egyenként legfeljebb 80%-os, és $h_3$ önmagában konstans. Minden csoportban pontosan egy modell hibázik, és a két helyes modell összsúlya nagyobb. A teszthibát külön adaton mérjük.
  A három kör súlyaival a jelöltek súlyozott hibái $D_1$-nél $(0.2, 0.3, 0.5)$, $D_2$-nél $(0.5, 0.1875, 0.3125)$, $D_3$-nál $(0.3077, 0.5, 0.1923)$. Minden körben éppen a kiválasztott jelölt a legjobb, és az előző modell hibája az új súlyokkal $1/2$.
]

*Kézi számolás.* A pontokat aszerint csoportosítjuk, hogy mely modellek rontják el őket, így csoportonként egy súlyt kell követni. Minden körben a következő lépéseket végezzük.
+ $epsilon$ a téves pontok súlyösszege.
+ $alpha = 1/2 ln((1-epsilon)/epsilon)$.
+ Az új súly téves pontnál $D/(2 epsilon)$, helyes pontnál $D/(2(1 - epsilon))$. Ellenőrzésként a súlyok összege 1, a téves pontok összsúlya $1/2$.
+ A végén $F = sum alpha_t h_t$ előjele dönt.

=== Gradient boosting

A módszert regresszión szemléltetjük. A kiinduló modell konstans, négyzetes hibánál a célértékek átlaga. Ezután körönként egy kis fát tanítunk a _reziduumokra_ (a valódi érték és az eddigi becslés különbségére), és a fa becslésének $eta$-szorosát hozzáadjuk:
$ F_m (x) = F_(m-1)(x) + eta h_m (x). $

#pelda(name: [Két kör regressziós fával])[
  Legyen $x = 1, 2, 3, 4$, $y = (0, 2, 4, 10)$ és $eta = 0.5$. A fák egy vágásosak, két levéllel, és a levél értéke a benne lévő reziduumok átlaga.

  $F_0 = (0 + 2 + 4 + 10)/4 = 4$, a négyzetes hibák $(16, 4, 0, 36)$, tehát $"MSE"_0 = 14$.

  *1. fa.* A reziduumok $y - F_0 = (-4, -2, 0, 6)$. A vágási helyek SSE-je (a reziduumok és a levélátlag eltérésének négyzetösszege) 1.5-nél (bal $-4$, jobb $4/3$) $104/3 approx 34.67$, 2.5-nél (bal $-3$, jobb $3$) $20$, 3.5-nél (bal $-2$, jobb $6$) $(-4+2)^2 + 0 + (0+2)^2 + 0 = 8$. A legjobb a 3.5, így $h_1 = (-2, -2, -2, 6)$. Ekkor $F_1 = 4 + 0.5 h_1 = (3, 3, 3, 7)$, az új reziduumok $(-3, -1, 1, 3)$, és $"MSE"_1 = (9 + 1 + 1 + 9)/4 = 5$.

  *2. fa.* A reziduumok $(-3, -1, 1, 3)$. Az SSE 1.5-nél 8, 2.5-nél (bal $-2$, jobb $2$) 4, 3.5-nél 8. A legjobb a 2.5, így $h_2 = (-2, -2, 2, 2)$. Ekkor $F_2 = F_1 + 0.5 h_2 = (2, 2, 4, 8)$, a reziduumok $(-2, 0, 0, 2)$, és $"MSE"_2 = 2$.

  A tanító-MSE tehát $14 -> 5 -> 2$. A második fa más vágást választott, mert más reziduumokat kapott.
]

*Tanulási ráta.* Az első körben $eta = 0.25, 0.5, 1$ mellett a tanító-MSE $8.75, 5, 2$. Kisebb $eta$ mellett több fa kell ugyanakkora tanítóhibához, de a lassabb, óvatosabb lépések (shrinkage) jellemzően jobban általánosítanak. Az $eta$-t és a körök számát együtt, validáción választjuk, mert mindkettő befolyásolja a túltanulást.

#definicio(name: [Negatív gradiens])[
  Tetszőleges differenciálható $ell(y, z)$ veszteségnél az $m$-edik fa célértéke az $i$-edik ponton
  $ r_(i m) = - lr((partial ell(y_i, z))/(partial z) |)_(z = F_(m-1)(x_i)). $
  Fél négyzetes veszteségnél, $ell = 1/2 (y - z)^2$ esetén ez éppen a reziduum: $r_(i m) = y_i - F_(m-1)(x_i)$.
]
A gradient boosting tehát _függvénytérbeli gradiensmódszer_: minden kör egy lépés a veszteség csökkenésének irányába, és a lépést egy fa közelíti. Más veszteséggel, például log-veszteséggel vagy abszolút hibával, osztályozásra és robusztus regresszióra is használható.

== Metamodell: blending és stacking

#definicio(name: [Metamodell])[
  A _metamodell_ bemenetei az alapmodellek előrejelzései, célértéke ugyanaz a valódi címke, amelyet eredetileg jósolni akartunk. A kombinálás szabályát tehát tanuljuk.
]
A metamodell tanítóadatán az alapmodellek becsléseinek _mintán kívülieknek_ kell lenniük. Különben a metamodell a túltanult alapmodellt jutalmazná, hiszen a tanítóhalmazon minden alapmodell „tökéletes”.
- *Blending.* Az alapmodelleket az $S_1$ részen illesztjük, és a külön $S_2$ részen számoljuk ki a becsléseiket; a metamodell $S_2$ becsléseiből és címkéiből tanul.
- *Stacking.* $K$ foldra osztunk, és minden foldra a többi foldon tanított alapmodellek adnak becslést (_out-of-fold_, OOF). Így minden tanítórekordhoz van mintán kívüli becsléssor. Új adathoz az alapmodelleket a teljes tanítóhalmazon újratanítjuk, és a már illesztett metamodell kombinálja a válaszaikat.

#table(
  columns: 3,
  [*Módszer*], [*Eltérő tanulási helyzet*], [*Kapcsolat a modellek között*],
  [Bagging], [bootstrap minták], [külön tanítás, szavazás/átlag],
  [Random forest], [bootstrap + attribútumjelöltek], [külön tanított fák],
  [AdaBoost], [változó pontsúlyok], [egymásra épülő körök, súlyozott szavazás],
  [Gradient boosting], [negatív veszteséggradiens], [egymásra épülő korrekciók összege],
  [Stacking], [alapmodellek OOF-becslései], [tanult metamodell],
)
A bagging, a random forest és a stacking alapmodelljei párhuzamosan taníthatók, az AdaBoost és a gradient boosting körei egymásra épülnek.

== Félig felügyelt tanulás

Kevés címkézett és sok címkézetlen példából tanulunk, mert a címkézés drága. Az _öntanítás_ (self-training) során a címkézett példákon tanítunk, a modell megbízhatónak ítélt, magabiztos becsléseit _pszeudocímkeként_ hozzáadjuk, újratanítunk, és újra becslünk. A veszély az, hogy a hibás, de magabiztos korai becslések önmagukat erősítik, és a hiba továbbterjed.

== Kiegyensúlyozatlan osztályok

Ha 1000 ügyfélből 50 távozik, a „mindenki marad” modell pontossága 95%, a recallja viszont 0% (4. tétel). A következő lehetőségek közül választhatunk.
- *Alulmintavételezés.* A gyakori osztály példáinak egy részét elhagyjuk, ami információvesztéssel jár.
- *Túlmintavételezés.* A ritka osztály példáit ismételjük, ami túltanuláshoz vezethet, vagy szintetikus példákat készítünk (SMOTE).
- *Osztálysúlyozás és küszöb.* A költségben súlyozzuk az osztályokat, vagy áthelyezzük a döntési küszöböt.
Az 50–50%-os tanítóarány önmagában nem cél.

#definicio(name: [SMOTE])[
  Synthetic Minority Over-sampling Technique. A ritka osztály egy $A$ pontjából indulunk, és az $A$-hoz legközelebbi néhány azonos osztályú pont közül sorsolunk egy $B$ szomszédot. Az új pont $A + lambda(B - A)$, ahol $lambda tilde U[0,1]$, és címkéje a ritka osztály.
]
Például $A = (2, 4)$, $B = (6, 2)$ és $lambda = 0.25$ esetén $B - A = (4, -2)$, ennek negyede $(1, -0.5)$, így az új pont $(3, 3.5)$. A SMOTE-ot csak olyan numerikus jellemzőkön használjuk, amelyeken a távolság és a köztes értékek értelmesek; kategorikus változón a köztes érték értelmetlen.

*Mintavételezés és kiértékelés.* A helyes sorrend a következő.
- Először szétválasztjuk a tanító-, a validációs és a tesztadatot, és a mintavételezést kizárólag az aktuális tanítóhalmazon végezzük; keresztvalidációban foldon belül.
- A validációs és a teszthalmazon megtartjuk az eredeti pontokat és az alkalmazásra jellemző osztályeloszlást, mert a teljesítményt a valós eloszláson akarjuk mérni.
- Ha a szétválasztás _előtt_ alkalmazunk SMOTE-ot, egy későbbi tesztpont helye és címkéje is alakíthat egy szintetikus tanítópontot, így a tanítás információt kap a teszthalmazból (adatszivárgás).
- A küszöböt validáción választjuk, a végső teljesítményt a teszthalmazon mérjük.

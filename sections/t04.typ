#import "../macros.typ": *

= Túltanulás, modellek kiértékelése

#vazlat[
  (1) Általánosító képesség; tanító-, validációs és teszthalmaz és problémáik; $K$-szoros keresztvalidáció és $K$ választása. (2) Alul- és túltanulás (formális definíció), okai, Occam borotvája. (3) Döntési fa: leállási feltételek, általánosítási hiba (optimista, pesszimista), elő- és utólagos metszés, példa. (4) A hiba költsége, költségmátrix, optimális bayesi döntés. (5) Tévesztési mátrix, accuracy, precision, recall, F-mérték, kiegyensúlyozatlan esetek. (6) Pontérték, küszöb, a ROC-görbe szerkesztése, az AUC és valószínűségi jelentése. (7) Az adatszivárgás típusai.
]

== Általánosítás és adatfelosztás

A cél olyan modell, amely nemcsak a rendelkezésre álló adatokon, hanem _általában_ jól jelez előre. Ezt a tanítóhibával nem mérhetjük, mert egy kellően bonyolult modell (mély fa, 1NN) a tanítóhalmazt hibátlanul megjegyzi. Felügyelt feladatnál több jelölt algoritmusunk és hiperparaméter-beállításunk van, és azt kell eldöntenünk, melyik a legjobb.

*Tanító- és teszthalmaz.* Az első megközelítésben a tanítóhalmazon illesztjük a modelleket, a tanítás során nem látott teszthalmazon összehasonlítjuk őket, és a legjobbat választjuk. A probléma az, hogy ha a teszthalmaz alapján _választunk_, a győztes teszteredménye túlbecsüli a valódi teljesítményt, mert sok modell közül egy szerencsés is lehet a legjobb. A választott modell valódi teljesítményéről így nincs független becslésünk.

*Tanító-, validációs és teszthalmaz.* A második megközelítésben a tanítóhalmazon tanítunk, a validációs halmazon választunk modellt és hiperparamétert, a kiválasztott modellt pedig egyszer visszamérjük a teszthalmazon. A teszteredmény alapján az eljárást már nem hangoljuk tovább. Ennek az a hátránya, hogy az adatok egy részét elpazaroljuk, mert sem a validációs, sem a tesztadat nem kerül a tanításba.

#definicio(name: [$K$-szoros keresztvalidáció])[
  A tanítóadatokat $K$ egyenlő részre (fold) osztjuk. Minden $k = 1, dots, K$-ra a modellt a többi $K - 1$ részen tanítjuk, és a $k$-adikon kiértékeljük. A modellt (hiperparamétert) a $K$ kiértékelés átlagos teljesítménye alapján választjuk; a választott modellt külön teszthalmazon még visszamérhetjük.
]
Minden adatpont pontosan egyszer szerepel a kiértékelésben, így az adat nem vész kárba. A tanítóalgoritmust $K$-szor kell futtatni, ami párhuzamosítható.

*A $K$ megválasztása.* Kis $K$ mellett a tanítórész jóval kisebb a teljes adatnál, ezért a becslés pesszimista, vagyis _torzított_. Nagy $K$ mellett egy-egy kiértékelő rész kevés pontból áll, ezért a becslés zajos (_nagy szórású_), és a futásidő is nő. $K = N$ esetén „egy kimarad” keresztvalidációról (leave-one-out) beszélünk. A gyakorlatban $K = 5$ vagy $10$.

A felosztásnak illeszkednie kell a feladathoz. Időbeli adatot időrendben osztunk fel, és ugyanannak az ügyfélnek vagy betegnek a rekordjai ugyanabba a részbe kerülnek (lásd az adatszivárgást).

== Alul- és túltanulás

#definicio(name: [Alul- és túltanulás])[
  Az $M$ modell _alultanul_, ha létezik $M'$, amelyre
  $ "error"_"tanító"(M) > "error"_"tanító"(M') quad "és" quad "error"_"teszt"(M) > "error"_"teszt"(M'). $
  Az $M$ modell _túltanul_, ha létezik $M'$, amelyre
  $ "error"_"tanító"(M) < "error"_"tanító"(M') quad "és" quad "error"_"teszt"(M) > "error"_"teszt"(M'). $
]
Alultanuláskor (underfitting) a modell nem elég árnyalt, ezért a hiba a tanító- és a tesztadaton is nagy; bonyolultabb modell segíthet, amihez több adat is kellhet. Túltanuláskor (overfitting) a modell túlságosan a tanítóadatra illeszkedik, és a zajt is megtanulja; a tanítóhiba kicsi, a teszthiba nagy, és a bonyolultság csökkentése segít.

A bonyolultság növelésével a tanítóhiba jellemzően monoton csökken, a teszthiba pedig előbb csökken (alultanult szakasz), majd nő (túltanult szakasz). A jó modell a teszthiba minimumának környékén van; ez a torzítás–variancia kompromisszum (6. tétel).

*A túltanulás okai.* Közvetett ok a túl erős modell, amely teljesen ráilleszthető a tanítóhalmazra. A közvetlen okok a következők.
- *Zajos adat.* Egy hibás címkéjű tanítópont eltorzítja a döntési határt.
- *Nem reprezentatív adat.* Ha a tér egy részéből nincs tanítópont, ott a modell irreleváns pontok alapján dönt.
- *Túl sok modell közüli választás.* A legjobb modell azon az adaton nagyon jó, amelyen értékeltük, máshol viszont nem garantáltan; ezért kell külön teszthalmaz.

*Occam borotvája.* Ha két magyarázat egyformán jól írja le a jelenséget, az egyszerűbbet érdemes választani. A gépi tanulásban ez azt jelenti, hogy a modellépítés büntesse a fölösleges bonyolultságot, például regularizációval vagy metszéssel.

== Döntési fa túltanulásának elkerülése

A fák között utólag, validációval is választhatnánk, de a lehetséges fák száma óriási. Ezért már a tanulás során védekezünk: finomhangoljuk a leállási feltételeket (homogenitási küszöb, levélszám, mélység), és figyelembe vesszük az általánosítási hibát.

*Általánosítási hiba* (generalization error). A fa várható hibája új adaton. Kétféleképpen becsülhetjük.
- Az _optimista becslés_ feltételezi, hogy a tanítóhalmaz tökéletesen reprezentál, így az új adaton is a tanítóhiba lesz a hiba. Mély fával ez 0 közelébe vihető, ezért ez a becslés mindig a legnagyobb fát választaná.
- A _pesszimista becslés_ feltételezi, hogy új adaton rosszabb lesz a hiba, és a romlás a bonyolultsággal nő. A tanítóhibához bonyolultsági büntetést ad, döntési fánál levelenként 0.5-öt:
$ e_"pessz" = (e_"tanító" + 0.5 dot l)/n, $
ahol $e_"tanító"$ a rosszul osztályozott tanítórekordok száma, $l$ a levelek száma, $n$ az összes rekord száma. A büntető tag tehát $l/(2n)$.

#definicio(name: [Metszés])[
  _Előzetes metszésnél_ (pre-pruning) a fa építése közben minden tervezett vágásnál megnézzük, nő-e az általánosítási hiba, és ha nő, nem vágunk. _Utólagos metszésnél_ (post-pruning) a teljes fát felépítjük, majd alulról felfelé haladva egy részfát levélre cserélünk, ha a visszavágott fa (pesszimista általánosítási vagy validációs) hibája kisebb.
]
Az előzetes metszés gyorsabb, de rövidlátó: egy kis nyereségű vágás után következhetne nagy nyereségű, ahogy a XOR példája mutatja. Az utólagos metszés a teljes fát látja, ezért jellemzően jobb eredményt ad.

#pelda(name: [Utólagos metszés pesszimista hibával])[
  Egy csúcsban 20 „Yes” és 10 „No” rekord van. Levélként, Yes többségi címkével, 10 hibát vét, így a pesszimista hibája $(10 + 0.5)/30 = 10.5/30$. A csúcs az $A$ attribútum szerint négy gyerekre vág: $(8, 4)$, $(3, 4)$, $(4, 1)$, $(5, 1)$ (Yes, No). Gyerekenként a kisebbség adja a hibát, összesen $4 + 3 + 1 + 1 = 9$, tehát a tanítóhiba 9/30-ra csökken. A pesszimista hiba viszont $(9 + 4 dot 0.5)/30 = 11/30 > 10.5/30$, ezért visszametszünk: a négy levél egy hibával kevesebbet vét, de három levéllel bonyolultabb, és ez nem éri meg.
]

== A hiba költsége

Eddig minden hibát egyformán számoltunk, a valóságban azonban a hibák következményei eltérnek. Legyen $L(t, y)$ annak a költsége, hogy $y$-t jósolunk, miközben a valóság $t$. Bináris esetben szokásosan $L(0,0) = L(1,1) = 0$, $L(0,1) = lambda_01 > 0$ a _fals pozitív_ (téves riasztás, elsőfajú hiba) és $L(1,0) = lambda_10 > 0$ a _fals negatív_ (elmaradt észlelés, másodfajú hiba) költsége.

- *Spamszűrés.* Fals pozitív, ha valódi levél kerül a spam mappába, ami súlyos. Fals negatív, ha spam jut a postafiókba, ami kellemetlen, de kevésbé súlyos. Ezért $lambda_01 > lambda_10$.
- *Biometrikus azonosítás* (pozitív = támadó). Fals negatív, ha a támadó hozzáfér a telefonhoz, ami súlyos. Fals pozitív, ha a jogos felhasználónak újra kell próbálkoznia. Itt $lambda_10 > lambda_01$.

#tetel(name: [Optimális bayesi döntés])[
  Az $x$ attribútumvektor ismeretében a várható költséget minimalizáló döntés
  $ y(x) = arg min_y EE[L(t, y) | X = x] = arg min_y sum_(t=0)^1 L(t, y) p(t|x). $
  Bináris esetben $y = 1$-et választunk, ha $lambda_01 p(t=0|x) <= lambda_10 p(t=1|x)$.
]
#biz[
  $y = 1$ esetén a várható költség $L(0,1) p(t=0|x) + L(1,1) p(t=1|x) = lambda_01 p(t=0|x)$, $y = 0$ esetén $L(0,0) p(t=0|x) + L(1,0) p(t=1|x) = lambda_10 p(t=1|x)$. Az 1-es döntés akkor legalább olyan jó, ha az első legfeljebb akkora, mint a második.
]
Átrendezve $p(t=1|x) >= lambda_01/(lambda_01 + lambda_10)$, vagyis a döntési küszöb a költségek arányától függ. Ha $lambda_01 = lambda_10$, a küszöb 0.5, és visszakapjuk a Bayes-osztályozót (3. tétel).

#pelda(name: [Költség és pontosság eltérhet])[
  A költségmátrix (sor: valódi, oszlop: jósolt) $C(+,+) = -1$, $C(+,-) = 100$, $C(-,+) = 1$, $C(-,-) = 0$. Két modell tévesztési mátrixa:
  $M_1$: $"TP" = 150$, $"FN" = 40$, $"FP" = 60$, $"TN" = 250$. A pontosság $400/500 = 80%$, a költség $150 dot (-1) + 40 dot 100 + 60 dot 1 = 3910$.
  $M_2$: $"TP" = 250$, $"FN" = 45$, $"FP" = 5$, $"TN" = 200$. A pontosság $450/500 = 90%$, a költség $-250 + 4500 + 5 = 4255$.
  $M_2$ pontosabb, mégis drágább, mert több nagyon drága fals negatívot vét. Hogy melyik modell a jobb, az a mértéktől függ.
]

== Tévesztési mátrix és teljesítménymutatók

#align(center, table(
  columns: 3,
  [], [*Jósolt pozitív*], [*Jósolt negatív*],
  [*Valódi pozitív*], [TP (true positive)], [FN (false negative)],
  [*Valódi negatív*], [FP (false positive)], [TN (true negative)],
))

#definicio(name: [Teljesítménymutatók])[
  $ "Accuracy" = ("TP" + "TN")/("TP" + "TN" + "FP" + "FN"), quad "Error rate" = 1 - "Accuracy", $
  $ "Precision" = P = "TP"/("TP" + "FP"), quad "Recall" = R = "TPR" = "TP"/("TP" + "FN"), $
  $ F = (2 P R)/(P + R) = (2 "TP")/(2 "TP" + "FP" + "FN"), quad "FPR" = "FP"/("FP" + "TN"), quad "TNR" = "TN"/("TN" + "FP") = 1 - "FPR". $
]
A _precision_ azt méri, hogy a pozitívnak mondott rekordok mekkora része valóban pozitív. A _recall_ (szenzitivitás, TPR) azt, hogy a valódi pozitívak mekkora részét találjuk meg. Az _F-mérték_ a kettő harmonikus közepe, ezért csak akkor nagy, ha mindkettő nagy. További mutatók a specificitás (TNR) és az FPR (fall-out); a bővebb táblázat még az NPV-t, az FDR-t, a FOR-t, az LR±-t és a DOR-t is tartalmazza.

*Kiegyensúlyozatlan osztályok.* Ilyenkor az accuracy félrevezető. Ha 1000 ügyfélből 50 távozik, a „mindenki marad” modell pontossága 95%, a recallja viszont 0. Ilyen esetben precisiont, recallt, F-mértéket és AUC-t nézünk, vagy súlyozott accuracyt számolunk.

#feladat[
  Az előző tétel $A, B, C$ feladatához: a) b) építsd fel a kétmélységű fát félreosztályozási hibával (lásd 3. tétel); c) számold ki az accuracyt, hibarátát, precisiont, recallt és F-mértéket; d) hogyan alakulna a fa, ha rögzítenénk, hogy először $C$ szerint vágunk?
]
#megoldas[
  a–b) A mohó fa $A = T -> +$; $A = F, B = T -> +$; $A = F, B = F -> -$. A nyereségeket a 3. tétel számolja ki.

  c) Levelenként összeszámoljuk, mit jósolunk és mi a valóság. Az $A = T$ levélben 25 valódi pozitív van, és pozitívat jósolunk (TP 25). Az $A = F, B = T$ levélben 25 pozitív (TP) és 20 negatív van, és pozitívat jósolunk (FP 20). Az $A = F, B = F$ levélben 30 negatív van, és negatívat jósolunk (TN 30). Így $"TP" = 50$, $"FP" = 20$, $"FN" = 0$, $"TN" = 30$, és
  $ "Accuracy" = 80/100 = 0.8, quad "Error" = 0.2, quad P = 50/70 approx 0.714, quad R = 50/50 = 1, quad F = 100/120 approx 0.833. $

  d) A $C$ szerinti gyökérvágás nyeresége 0, és mindkét gyerekben $(25+, 25-)$ van. A $C = T$ ágon $A$ szerint vágva $(25+, 0-)$ és $(0+, 25-)$, a $C = F$ ágon $B$ szerint vágva szintén $(25+, 0-)$ és $(0+, 25-)$ adódik. A levelek tiszták, a tanítóhiba 0, és minden mutató 1. Ez a mohó, egy lépésre előrenéző faépítés korlátja: egy önmagában haszontalan vágás után következhet a legjobb.
]

== Pontérték, küszöb, ROC-görbe

A legtöbb osztályozó a címke mellett _pontértéket_ (score) is ad, amely a pozitív osztály valószínűségét fejezi ki. kNN-nél ez a $k$ szomszéd közötti 1-es címkéjűek aránya (súlyozott kNN-nél súlyozottan), döntési fánál a rekord levelében lévő tanítópontok közötti 1-esek aránya. Általában 0.5 fölött mondunk 1-est, de a küszöb máshová is tehető. Alacsony küszöb mellett sok a fals pozitív, magas küszöb mellett sok a fals negatív. A küszöb helye attól függ, mennyire vagyunk érzékenyek a fals pozitív tévesztésekre. A diák hasonlata szerint ez a hiszékenység és a hitetlenség közti választás: aki mindent elhisz, azt könnyű rászedni, aki semmit, az nem tanul semmi újat.

#definicio(name: [ROC-görbe])[
  Receiver Operating Characteristic (jelfeldolgozás, 1950-es évek). A tesztadatokat pontérték szerint rendezzük, és egy $t$ küszöbtől felfelé az 1-es, alatta a 0-s osztályba sorolunk. Minden lehetséges küszöbre kiszámoljuk
  $ "TPR" = "TP"/("TP" + "FN"), quad "FPR" = "FP"/("TN" + "FP"), $
  és a ROC-görbe a TPR-t ábrázolja az FPR függvényében. Ha minden rekord pozitív vagy minden rekord negatív, a görbe nem értelmes.
]
*Nevezetes pontok és értelmezés.* A $(0,0)$ pontban mindent negatívnak, az $(1,1)$ pontban mindent pozitívnak mondunk, a $(0,1)$ pont a tökéletes osztályozó. Az $y = x$ átló a véletlen osztályozásnak felel meg. Az átló alatt futó görbe a véletlennél is rosszabb; ilyenkor a jóslatokat meg kell fordítani. Ha két modell ROC-görbéje metszi egymást, egyik sem konzisztensen jobb: $M_1$ kis FPR-nél, $M_2$ nagynál nyer, és az alkalmazás dönti el, melyik tartomány számít. Egydimenziós adatnál, „$x > t$ esetén pozitív” szabállyal a görbét a két osztályfeltételes eloszlás átfedése határozza meg.

*Kézi szerkesztés.* A ROC-görbét a következő lépésekben rajzoljuk meg.
+ A tesztrekordokat pontérték szerint _csökkenően_ rendezzük. Legyen $P$ a pozitívak, $N$ a negatívak száma.
+ A $(0,0)$ pontból indulunk; ekkor a küszöb minden pontérték fölött van.
+ A küszöböt lefelé léptetve sorban „bekapcsoljuk” a rekordokat: pozitív rekordnál $1\/P$-t lépünk felfelé, negatívnál $1\/N$-et jobbra.
+ Az azonos pontértékű rekordok egyszerre kapcsolnak be. Ha egy ilyen csoportban $a$ pozitív és $b$ negatív van, egyetlen _átlós_ szakaszt húzunk: $a\/P$-t felfelé és $b\/N$-et jobbra.
+ A görbe az $(1,1)$ pontban ér véget.

#definicio(name: [AUC])[
  Az Area Under the ROC Curve a ROC-görbe alatti terület; tökéletes osztályozóra 1, véletlenre 0.5. Egyenlő annak valószínűségével, hogy egy véletlen pozitív tesztrekord nagyobb pontértéket kap, mint egy véletlen negatív, ha a holtversenyt fél találatnak számoljuk.
]
Ezért az AUC a pontértékek párosításával is kiszámolható:
$ "AUC" = (n_> + 1/2 n_=)/(P N), $
ahol $n_>$ azon (pozitív, negatív) párok száma, amelyekben a pozitív kapta a nagyobb pontértéket, $n_=$ pedig a holtversenyes párok száma. Az AUC nem függ a döntési küszöbtől, ezért stabilabb mutató, de csak bináris osztályozásra értelmezett; többosztályos általánosítások léteznek, általánosan bevett azonban nincs. Keresztvalidációnál foldonként kapunk ROC-görbét és AUC-t, ezekből átlagot és szórást számolunk.

#feladat[
  Rajzold fel az osztályozó ROC-görbéjét és számold ki az AUC-t! A címkék a pontérték szerint balról jobbra _növekvő_ sorrendben: $+ + - + - - + + - +$. Mit javasolnál?
]
#megoldas[
  $P = 6$, $N = 4$. A küszöböt balról jobbra toljuk, és a küszöbtől jobbra lévő rekordok a jósolt pozitívak. Kezdetben minden rekord pozitív, $"TP" = 6$, $"FP" = 4$, és minden lépésben a küszöbön átlépő rekord kikerül a jósolt pozitívak közül. Az $i$-edik oszlop azt az állapotot mutatja, amikor az első $i$ rekordot már negatívnak mondjuk.
  #align(center, table(
    columns: 12,
    [címke], [], [+], [+], [−], [+], [−], [−], [+], [+], [−], [+],
    [TP], [6], [5], [4], [4], [3], [3], [3], [2], [1], [1], [0],
    [FP], [4], [4], [4], [3], [3], [2], [1], [1], [1], [0], [0],
    [TPR], [1], [5/6], [2/3], [2/3], [1/2], [1/2], [1/2], [1/3], [1/6], [1/6], [0],
    [FPR], [1], [1], [1], [3/4], [3/4], [1/2], [1/4], [1/4], [1/4], [0], [0],
  ))
  A görbe pontjai (#fref(<fig-roc>) ábra): $(0,0) -> (0, 1/6) -> (1/4, 1/6) -> (1/4, 1/2) -> (1/2, 1/2) -> (3/4, 1/2) -> (3/4, 2/3) -> (1, 2/3) -> (1, 1)$.
  Az AUC a vízszintes szakaszok alatti téglalapok összege: $1/4 dot 1/6 + 1/4 dot 1/2 + 1/4 dot 1/2 + 1/4 dot 2/3 = 11/24 approx 0.458$.
  Párosítással ellenőrizve: a pozitívak pozíciói 1, 2, 4, 7, 8, 10, a negatívaké 3, 5, 6, 9. Minden pozitívra megszámoljuk a nála kisebb pozíciójú negatívakat, $0 + 0 + 1 + 3 + 3 + 4 = 11$, és $11/(6 dot 4) = 11/24$.
  Az AUC 0.5 alatt van, a görbe nagyrészt az átló alatt fut, tehát a modell a véletlennél rosszabb. A pontértékek megfordításával $1 - 11/24 = 13/24 approx 0.54$ jönne ki, ami alig jobb a véletlennél, így a modellt érdemben javítani kell más attribútumokkal vagy más modellel.
]

#abra(plot("t04-roc"))[A fenti feladat ROC-görbéje. A satírozott terület az AUC, a szaggatott átló a véletlen osztályozó.] <fig-roc>

#feladat[
  A tanítóadatokon épített fa: $"color" = R -> +$; $"color" = B$ esetén $"shape" = C -> +$, $"shape" in {S, E, T} -> -$. Tanítóadat (shape, color, size, class): T1 (S, R, L, +), T2 (C, R, H, +), T3 (C, B, H, +), T4 (T, R, L, +), T5 (S, B, M, −), T6 (E, B, L, −), T7 (C, R, M, −). Teszt: Test1 (C, R, H, +), Test2 (C, B, L, −), Test3 (E, B, H, −). a) Add meg a levelek pontértékét! b) Rendezd a tesztadatokat! c) Rajzold meg a ROC-görbét, számold ki az AUC-t! d) Mi változik Test4 (C, R, L, +) és Test5 (E, R, H, −) hozzáadásával?
]
#megoldas[
  a) Egy levél pontértéke a hozzá tartozó tanítópontok közötti pozitívarány. A $"color" = R$ levélbe T1, T2, T4 és T7 tartozik, ebből 3 pozitív, így a pontérték $3/4$. A $B, C$ levélbe csak T3 tartozik, pontértéke 1. A $B, {S,E,T}$ levélbe T5 és T6 tartozik, pontértéke 0.

  b) Test1 az $R$ levélbe kerül (0.75), Test2 a $B, C$ levélbe (1), Test3 a $B, E$ levélbe (0). Csökkenő sorrendben: Test2 (−, 1), Test1 (+, 0.75), Test3 (−, 0).

  c) $P = 1$, $N = 2$. A görbe $(0,0)$-ból indul; Test2 negatív, ezért $(1/2, 0)$-ba lépünk; Test1 pozitív, ezért $(1/2, 1)$-be; Test3 negatív, ezért $(1, 1)$-be. Az AUC $1/2$, mert az egyetlen pozitív a két negatív közül egyet előz meg.

  d) Test4 és Test5 is az $R$ levélbe kerül (0.75). Most $P = 2$, $N = 3$, és a 0.75-ös csoportban holtverseny van: Test1 (+), Test4 (+), Test5 (−). A görbe $(0,0)$-ból Test2 miatt $(1/3, 0)$-ba lép, majd a 0.75-ös csoport (2 pozitív és 1 negatív) egyetlen átlós szakasszal $(2/3, 1)$-be, végül Test3 miatt $(1,1)$-be. Az AUC az átlós szakasz alatti trapéz, $1/3 dot (0 + 1)/2 = 1/6$, plusz $1/3 dot 1 = 1/3$, összesen $1/2$. Párosítással: mindkét pozitív kikap Test2-től, döntetlent játszik Test5-tel (1/2), és nyer Test3 ellen, így $2 dot 1.5 / 6 = 1/2$.
]

== Adatszivárgás

#definicio(name: [Adatszivárgás (data leakage)])[
  Olyan információ felhasználása a tanítás vagy a kiértékelés során, amely a valóságban a predikció pillanatában nem áll rendelkezésre. Következménye, hogy túlbecsüljük a modell éles teljesítményét.
]
Az adatszivárgásnak a következő típusai vannak.
- *Attribútum-szivárgás* (feature leakage). Olyan oszlopot használunk, amely a predikció idején még nem ismert, például churn-előrejelzésnél a felmondás dátumát.
- *Előfeldolgozási szivárgás.* Adatból tanult transzformációt (skálázást, imputálást, jellemzőválasztást, SMOTE-ot) a tanító–teszt felbontás _előtt_, a teljes adaton végzünk el. A helyes sorrend az, hogy előbb felosztunk, és csak utána illesztünk, kizárólag a tanítórészen.
- *Duplikátumok.* Ugyanaz a rekord a tanító- és a teszthalmazban is szerepel.
- *Csoportszivárgás* (group leakage). Ha például személyenként 3 röntgenfelvétel van, és egy beteg képei a tanító- és a teszthalmazba is kerülnek, a modell a beteget ismeri fel, nem a betegséget. Egy csoport minden rekordjának ugyanarra az oldalra kell kerülnie.
- *Időszivárgás.* Ha az adatnak van idődimenziója, idő szerint (is) kell felosztani, hogy a jövő ne tanítsa a múltat.

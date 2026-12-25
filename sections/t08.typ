#import "../macros.typ": *

= Neurális hálók

#vazlat[
  (1) Gépi tanulás neurális hálóval: hipotézis, költség, optimalizálás; attribútumok származtatása mint motiváció. (2) Biológiai motiváció; perceptron és mesterséges neuron; aktivációs függvények. (3) Kapcsolat a lineáris és a logisztikus regresszióval. (4) Logikai függvények tanítása (többség, ÉS, VAGY), a XOR és a rejtett réteg. (5) Többrétegű háló: struktúra, előrecsatolás, univerzális közelítés, softmax, hiperparaméterek, mélytanulás. (6) Tanítás: gradiensmódszer, forward propagation, backpropagation a láncszabállyal, általános képletek, kidolgozott példa. (7) Előnyök, hátrányok; túltanulás elleni védekezés (L2, early stopping, dropout). (8) Típusok: CNN (konvolúció), RNN/LSTM, autoencoder, további architektúrák röviden.
]

== Gépi tanulás neurális hálóval

A _mesterséges neurális háló_ (ANN) egymásra épülő egyszerű műveletekből álló paraméterezett függvény. Regresszióra és osztályozásra is használható, és megfelelő feltételek mellett sokféle függvény közelítésére alkalmas. A szokásos három összetevő a következő.
- *Hipotézis.* Affin transzformációk és nemlineáris aktivációk kompozíciója.
- *Költségfüggvény.* Regressziónál például négyzetes hiba, osztályozásnál keresztentrópia (log-veszteség).
- *Optimalizálás.* Gradiensmódszer. A többrétegű háló célfüggvénye általában nem konvex, így csak lokális minimumot garantálhatunk.

*Attribútumok származtatása.* Eddig mi állítottuk elő az attribútumokat (hatványokat, szorzatokat, logaritmusokat), és a modell ezekhez tanult súlyokat: $h(bold(x)) = bold(theta)^T phi(bold(x))$. A neurális hálóban a $phi$ leképezés paramétereit is tanuljuk, a rejtett rétegek kimenetei tehát új, _tanult attribútumok_.

*Biológiai motiváció.* Az idegsejt sok bemenő jelet (dendritek) egy feldolgozó egységben (sejttest) összegez, és kimenetet továbbít (axon). A mesterséges neuron a jelek súlyozott összegéből számol, és a tanulás során a kapcsolatok súlyai változnak. Ez csak laza analógia.

== Perceptron és mesterséges neuron

#definicio(name: [Mesterséges neuron])[
  Legyen $bold(x) in RR^m$ a bemenet, $bold(w)$ a súlyvektor és $b$ a konstans tag (bias), amelyek tanulható paraméterek, $g$ pedig az aktivációs függvény. A neuron kimenete
  $ z = bold(w)^T bold(x) + b, quad hat(y) = g(z). $
  A klasszikus _perceptron_ küszöbfüggvényt használ: $hat(y) = bb(1){z > 0}$.
]

*Aktivációs függvények.* Gyakori választás a küszöb ($bb(1){z>0}$), a szigmoid ($sigma(z) = 1/(1+e^(-z))$, értékkészlete $(0,1)$), a hiperbolikus tangens ($tanh z$, értékkészlete $(-1,1)$) és a ReLU ($max(0, z)$, deriváltja $z > 0$-ra 1, $z < 0$-ra 0).

#table(
  columns: 3,
  [*Aktiváció*], [*Tanítás alapja*], [*Kapott modell*],
  [identitás], [négyzetes hiba], [lineáris regresszió],
  [szigmoid], [bináris keresztentrópia], [logisztikus regresszió],
  [küszöb], [perceptron tanítási szabály], [klasszikus perceptron],
)
Egyetlen neuron tehát a már ismert lineáris modelleket adja vissza. Monoton aktivációval, rögzített küszöbnél a döntési határ lineáris ($bold(w)^T bold(x) + b = "konst."$), így egy neuron csak lineárisan szeparálható feladatot old meg.

*A klasszikus perceptron tanítási szabálya.* Minden rekordra $bold(w) <- bold(w) + eta (y - hat(y)) bold(x)$ és $b <- b + eta (y - hat(y))$. Ez nem gradienslépés, mert a küszöbfüggvény deriváltja 0. Jó osztályozásnál nincs változás; ha 1-et kellett volna mondani, a súlyok $bold(x)$ felé mozdulnak. Lineárisan szeparálható adaton az eljárás véges sok lépésben megáll.

== Logikai függvények

#pelda(name: [Többségi függvény három bemenetre])[
  $y = 1$, ha a három bemenetből legalább kettő 1. Mivel $y$ csak az egyesek számától függ, egyenlő súlyok elegendők: $w_1 = w_2 = w_3 = 0.3$ és $b = -0.4$, azaz $y = bb(1){0.3 x_1 + 0.3 x_2 + 0.3 x_3 - 0.4 > 0}$. Az egyesek száma szerint $z = -0.4, -0.1, 0.2, 0.5$, tehát a küszöb az 1 és a 2 egyes között van. Például $(1,0,1)$-re $z = 0.2 > 0$, így $y = 1$. Geometriailag a $z = 0$ sík merőleges a $bold(w) = (0.3, 0.3, 0.3)$ irányra. A kocka csúcsai erre az irányra vetítve az egyesek száma szerinti rétegekbe esnek, és a sík a 2 és az 1 egyest tartalmazó réteg között vág.
]

#feladat[
  Írj fel egy-egy perceptront két bináris bemenetre az ÉS és a VAGY függvényhez! Hol húzódhat az elválasztó egyenes?
]
#megoldas[
  Mindkét függvény szimmetrikus a bemenetekben, ezért $w_1 = w_2 = 1$ megfelel, és csak a küszöb a kérdés. Az összeg $x_1 + x_2 in {0, 1, 2}$. Az ÉS csak 2-nél 1, ezért a küszöb 1 és 2 közé kerül: $b = -1.5$, $hat(y) = bb(1){x_1 + x_2 - 1.5 > 0}$. A VAGY 1-nél és 2-nél 1, ezért a küszöb 0 és 1 közé kerül: $b = -0.5$. Az elválasztó egyenes $x_1 + x_2 = 1.5$, illetve $x_1 + x_2 = 0.5$; mindkettő a négyzet egy-egy sarkát vágja le.
]

*A XOR és a rejtett réteg.* A XOR nem lineárisan szeparálható (7. tétel), ezért monoton aktivációval egy neuron nem elég. Két származtatott attribútum viszont elegendő: $h_1 = x_1 or x_2$, $h_2 = x_1 and x_2$, és $y = h_1 and not h_2$, perceptronnal $hat(y) = bb(1){h_1 - h_2 - 0.5 > 0}$. A $(h_1, h_2)$ térben a négy bemenet képe $(0,0)$, $(1,0)$, $(1,0)$, $(1,1)$. A $(0,1)$ és az $(1,0)$ bemenet közös képre esik, és a pozitív pont már egy egyenessel leválasztható. A rejtett réteg tehát olyan reprezentációba viszi az adatot, amelyben a feladat lineárisan megoldható.

#feladat[
  Készíts perceptront monoton aktivációval, vagy indokold, miért nem lehetséges (ekkor használj rejtett réteget)! a) $A and B and C$; b) $(A xor B) and (A or B)$.
]
#megoldas[
  a) A függvény lineárisan szeparálható, mert csak az $(1,1,1)$ csúcs pozitív: $hat(y) = bb(1){A + B + C - 2.5 > 0}$. Az összeg csak 3-nál lépi át a 2.5-et.
  b) Előbb egyszerűsítünk. Ha $A xor B = 1$, pontosan egy bemenet 1, és ekkor $A or B = 1$ is teljesül, így a kifejezés $= A xor B$. Ez nem lineárisan szeparálható, tehát egy neuron nem elég. Rejtett réteggel $h_1 = bb(1){A + B - 0.5 > 0}$ (VAGY), $h_2 = bb(1){A + B - 1.5 > 0}$ (ÉS), a kimenet pedig $bb(1){h_1 - h_2 - 0.5 > 0}$.
]

== Többrétegű neurális háló

#definicio(name: [Többrétegű, előrecsatolt háló (MLP)])[
  A _bemeneti réteg_ az attribútumokat tartalmazza, a _rejtett rétegek_ új attribútumokat származtatnak, a _kimeneti réteg_ a feladatnak megfelelő becslést adja. Az $l$-edik réteg az előző réteg kimenetéből számol:
  $ bold(h)^((l)) = g(W^((l)) bold(h)^((l-1)) + bold(b)^((l))), quad bold(h)^((0)) = bold(x). $
  _Teljesen összekapcsolt_ (fully connected) hálóban a szomszédos rétegek minden neuronpárja között van él. A szerkezetet az architektúra, a súlyokat és a konstans tagokat a tanítás határozza meg.
]
*Forward propagation.* Ismert súlyok mellett a bemenet balról jobbra halad a hálón. Legyen például $bold(x) = (1, 2)$, $W_1 = mat(1, 0.5; -1, 1; 0.5, -1)$ és $bold(b)_1 = (0, 0, 0.5)$. Ekkor $bold(z) = W_1 bold(x) + bold(b)_1 = (2, 1, -1)$, ReLU után $bold(h) = (2, 1, 0)$. A kimeneti réteg $bold(w)_2 = (1, -1, 0.5)$ súlyokkal és $b_2 = 0.5$ konstans taggal $hat(y) = 2 - 1 + 0 + 0.5 = 1.5$-öt ad.

*A nemlinearitás szükséges.* Aktivációk nélkül a rétegek egyetlen affin leképezéssé vonhatók össze, $W_2 (W_1 bold(x) + bold(b)_1) + bold(b)_2 = (W_2 W_1) bold(x) + (W_2 bold(b)_1 + bold(b)_2)$, így a mélység semmit nem adna.

#tetel(name: [Univerzális függvényközelítés, informálisan])[
  Megfelelő nemlineáris aktivációval egy kellően széles rejtett réteg és lineáris kimenet egy kompakt tartományon folytonos függvényt tetszőleges pontossággal közelít.
]
Ez létezési állítás: nem mondja meg, hogyan találjuk meg a súlyokat, sem azt, hogyan általánosít a tanult modell. Párhuzama a folytonos függvények polinomiális közelítése zárt intervallumon (Weierstrass-tétel). Például $f(x) = x^2$-et a $[-1, 1]$ intervallumon ReLU-neuronok szakaszonként lineáris függvénnyel közelítik. Két neuronnal $|x| = "ReLU"(x) + "ReLU"(-x)$ adódik, amelynek legnagyobb eltérése $max(|x| - x^2) = 1/4$, az $x = 1/2$ pontban. Nyolc neuronnal, 0.25-ös lépésközű töréspontokkal az eltérés $1/64 = 0.015625$.

*Többosztályos kimenet, softmax.* $c$ egymást kizáró osztályhoz $c$ nyers kimenet (logit) $z_k$ tartozik, és
$ p_k = e^(z_k)/(sum_(j=1)^c e^(z_j)). $
Minden érték pozitív, és összegük 1. Például $z = (2, 1, 0)$ esetén $e^z = (7.389, 2.718, 1)$, az összeg $11.107$, így $p = (66.5%, 24.5%, 9.0%)$, és a becsült címke az első osztály. Két osztályra a softmax a szigmoidot adja vissza.

*Struktúra.* A bemenet és a kimenet méretét a feladat és a reprezentáció határozza meg, a rejtett rétegek száma és a rétegenkénti neuronszám viszont _hiperparaméter_. A kapacitást, az adatmennyiséget és a regularizációt együtt vizsgáljuk, és a struktúrát validáción választjuk, nem a teszthalmazon. Nincs minden feladatra érvényes „egy rejtett réteg elég” ökölszabály.

*Paraméterszám.* Egy $n_"be" -> n_"ki"$ teljesen összekapcsolt réteg $n_"be" n_"ki"$ súlyt és $n_"ki"$ konstans tagot tanul. Négy bemenet és két kimenet esetén egy 6 neuronos rejtett réteggel $4 dot 6 + 6 + 6 dot 2 + 2 = 44$, három 3 neuronos rejtett réteggel $(4 dot 3 + 3) + (3 dot 3 + 3) + (3 dot 3 + 3) + (3 dot 2 + 2) = 47$ paraméter adódik.

*Mélytanulás.* Így nevezzük a több rejtett rétegű hálóval végzett gépi tanulást. A több réteg önmagában nem garantál jobb eredményt; előnye, hogy hierarchikus, egyszerűből összetettbe építkező attribútumokat tanulhat.

== A háló tanítása

*Gradiensmódszer.* $bold(theta) <- bold(theta) - eta nabla_bold(theta) L$, ahol a gradiens a költség paraméterek szerinti parciális deriváltjaiból áll. Egyváltozós példaként $L(theta) = (theta - 1)^2$ deriváltja $theta = 3$-ban $L'(theta) = 4$, így $eta = 0.25$ mellett $theta_"új" = 3 - 0.25 dot 4 = 2$.

*Backpropagation.* A költség deriváltját minden súly szerint hatékonyan kell kiszámolni. Erre a láncszabály szisztematikus alkalmazása szolgál a kimenettől visszafelé, amelyet a _hiba visszaterjesztésének_ (backpropagation) nevezünk. Két menetből áll.
+ A forward menetben kiszámoljuk és eltároljuk minden neuron $z$ (aktiváció előtti) és $h = g(z)$ (kimeneti) értékét.
+ A backward menetben a kimenettől visszafelé haladva minden neuronra kiszámoljuk $partial F \/ partial z$-t, amelyből a súlyok szerinti deriváltak közvetlenül adódnak.

*Kézi számolás.* A backpropagationt kézzel a következő lépésekben végezzük.
+ Elvégezzük a forward menetet, és minden $z$ és $h$ értéket felírunk.
+ A kimenetnél négyzetes hiba esetén $partial F \/ partial hat(y) = 2 (hat(y) - y)$.
+ Egy súly deriváltja a súly _utáni_ csúcs deriváltjának és a súly _bemenetének_ szorzata.
+ Egy rejtett kimenet deriváltját úgy kapjuk, hogy az összes kimenő élen összegezzük a következő csúcs deriváltjának és az él súlyának szorzatát. Egy úton tehát szorzunk, elágazásnál a hatások összeadódnak.
+ Az aktiváción áthaladva $g'(z)$-vel szorzunk; ReLU-nál ez 1, ha $z > 0$, különben 0.
+ Minden paramétert a lépés _előtti_ értékekkel számolt gradienssel frissítünk.

#abra(diagram("t08-nn-chain"))[A kidolgozott példa hálója. Az éleken a súlyok, a csúcsok fölött az előremenő menet kimenetei; a rejtett csúcsok ReLU-k, a kimenet lineáris.] <fig-nn-chain>

#pelda(name: [Forward és backward két rejtett rétegen])[
  A háló egy lánc (#fref(<fig-nn-chain>) ábra). Az $x = 1$ bemenet $w = 1$ súllyal a $h$ ReLU-neuronba jut, onnan $u_1 = 2$ és $u_2 = 1$ súllyal két ReLU-neuronba ($a_1, a_2$), végül a lineáris kimenet $hat(y) = v_1 a_1 + v_2 a_2$, ahol $v_1 = v_2 = 1$. A konstans tagok 0, a cél $y = 2$, a költség $F = (hat(y) - y)^2$.

  *Forward.* $h = g(w x) = g(1) = 1$; $z_1 = u_1 h = 2$, $a_1 = 2$; $z_2 = u_2 h = 1$, $a_2 = 1$; $hat(y) = 3$, és $F = (3 - 2)^2 = 1$.

  *Backward.* A kimenetnél $partial F \/ partial hat(y) = 2 (hat(y) - y) = 2$. A kimeneti súlyokra $partial F \/ partial v_1 = 2 dot a_1 = 4$ és $partial F \/ partial v_2 = 2 dot a_2 = 2$. A $h$ két úton hat a költségre:
  $ D_1 = (partial F)/(partial hat(y)) dot (partial hat(y))/(partial a_1) dot (partial a_1)/(partial h) = 2 dot 1 dot (g'(z_1) u_1) = 2 dot 1 dot 2 = 4, quad D_2 = 2 dot 1 dot (1 dot 1) = 2, $
  és az ágak összeadódnak: $partial F \/ partial h = D_1 + D_2 = 6$. Az első súlynál $z = w x$ és $g'(z) = 1$, így $partial F \/ partial w = 6 dot 1 dot x = 6$. Hasonlóan $partial F \/ partial u_1 = 2 dot v_1 dot g'(z_1) dot h = 2$ és $partial F \/ partial u_2 = 2$.

  *Frissítés.* Csak $w$-t frissítjük, $eta = 0.05$ rátával: $w_"új" = 1 - 0.05 dot 6 = 0.7$. Az új forward menetben $h = 0.7$, $a_1 = 1.4$, $a_2 = 0.7$, $hat(y) = 2.1$ és $F = 0.01$. A hiba tehát 1-ről 0.01-re csökkent.
]

#definicio(name: [Backpropagation általánosan])[
  Jelölje $x_j^k$ a $k$-adik réteg $j$-edik neuronjának kimenetét, $z_j^k$ az aktiváció előtti súlyozott összegét, $w_(i j)^k$ pedig a $k$-adik réteg $j$-edik neuronjából a $(k+1)$-edik réteg $i$-edik neuronjába vezető súlyt. Legyen $delta_j^k = partial F \/ partial z_j^k$. Ekkor
  $ delta_j^k = g'(z_j^k) sum_i w_(i j)^k delta_i^(k+1), quad (partial F)/(partial w_(i j)^k) = delta_i^(k+1) x_j^k, quad (partial F)/(partial b_i^k) = delta_i^(k+1). $
]
Az első képlet oka, hogy $z_j^k$ az $x_j^k = g(z_j^k)$ kimeneten át minden következő neuron $z_i^(k+1) = sum_j w_(i j)^k x_j^k + b_i^k$ összegébe bekerül. A láncszabály szerint az ágak hozzájárulásait összeadjuk, majd $g'$-vel szorzunk. A második képlet a $partial z_i^(k+1) \/ partial w_(i j)^k = x_j^k$ összefüggésből adódik. A számítás egy forward és egy backward menet, költsége nagyjából a paraméterek számával arányos, nem annak négyzetével.

#feladat[
  Két összekapcsolt lineáris neuron: $h = a x + b$, $hat(y) = c h + d$. Írd fel $hat(y)$-t $x$ függvényeként! $F = (hat(y) - y)^2$ mellett számold ki a gradienst $a, b, c, d$ szerint, és írd fel egy gradienslépést egyetlen rekordra!
]
#megoldas[
  $hat(y) = c(a x + b) + d = (a c) x + (c b + d)$, tehát két lineáris neuron együtt is csak lineáris függvény. Legyen $e = c h + d - y$, így $partial F \/ partial hat(y) = 2e$. A kimeneti paraméterekre $partial F \/ partial c = 2 e h$ és $partial F \/ partial d = 2 e$. A rejtett neuronon át $partial F \/ partial h = 2 e c$, és mivel $partial h \/ partial a = x$ és $partial h \/ partial b = 1$,
  $ (partial F)/(partial a) = 2 e c x, quad (partial F)/(partial b) = 2 e c, quad (partial F)/(partial c) = 2 e h, quad (partial F)/(partial d) = 2 e. $
  A gradienslépés $a <- a - eta 2 e c x$, $b <- b - eta 2 e c$, $c <- c - eta 2 e h$, $d <- d - eta 2 e$, mindegyik a régi értékekkel számolva.
  Számpéldaként legyen $x = 1$, $y = 0$, $(a,b,c,d) = (1, 0, 1, 0)$ és $eta = 0.1$. Ekkor $h = 1$, $hat(y) = 1$, $e = 1$, a négy derivált mind 2, így az új paraméterek $(0.8, -0.2, 0.8, -0.2)$. Ellenőrzésként $h = 0.6$, $hat(y) = 0.8 dot 0.6 - 0.2 = 0.28$, a négyzetes hiba tehát $1 -> 0.0784$.
]

== Előnyök, hátrányok, túltanulás

*Előnyök.* A háló automatikusan származtat attribútumokat, rugalmas modelleket ad képi, hang- és nyelvi feladatokra, a számítás jól párhuzamosítható (GPU), és előtanított hálók is felhasználhatók.

*Hátrányok.* Előtanítás nélkül adat- és számításigényes, érzékeny a tanítás és az architektúra beállításaira, a döntései nehezen értelmezhetők, és az optimalizálás nem konvex. Táblázatos adaton, ember által értelmezhető attribútumokkal érdemes egyszerűbb modellekkel (lineáris modellekkel, fa alapú módszerekkel, 9. tétel) is összevetni, azonos felosztással és mértékkel.

*Túltanulás elleni védekezés.* A fő eszközök a következők.
- *L2-regularizáció.* A költséghez büntetést adunk: $L + lambda sum w^2$ (weight decay).
- *Early stopping.* Epochonként figyeljük a validációs költséget; ha egy ideig nem javul, leállunk, és a legjobb korábbi modellt választjuk. Ilyenkor a tanítóköltség tovább csökkenne, a validációs viszont már nő.
- *Dropout.* Tanításkor minden lépésben véletlenszerűen, például $p = 0.5$ valószínűséggel nullázzuk egyes neuronok kimenetét, így a háló nem támaszkodhat egyetlen neuronra. Ha a kimenet $(0.4, 1.2, 0.8)$ és a maszk $(1, 0, 1)$, a megtartott értékeket $1/(1-p) = 2$-vel szorozzuk, és $(0.8, 0, 1.6)$-ot kapunk; így az aktiváció várható értéke változatlan. Predikciókor nincs dropout, a kimenet $(0.4, 1.2, 0.8)$.
- *Validáció.* A háló méretét és a tanítás beállításait validációval választjuk.

*A háló mint attribútumszármaztató.* Egy köztes, gyakran az utolsó rejtett réteg kimenete származtatott attribútumvektor, amelyen új osztályozó vagy regressziós modell tanítható. Előtanított, rögzített hálónál csak az új végső modellt tanítjuk, _finomhangolásnál_ a háló korábbi paramétereit is módosítjuk.

== Hálózattípusok

*MLP.* Teljesen kapcsolt rétegekből áll, nincs beépített képi vagy időbeli szomszédsága, és önálló modellként és más hálók építőelemeként is használjuk.

#definicio(name: [Konvolúciós réteg])[
  Egy kis méretű _szűrő_ (kernel) súlyait a bemenet minden pozíciójára alkalmazzuk: a kimenet egy eleme a szűrő és az alatta lévő bemeneti részlet elemenkénti szorzatainak összege. A súlyok minden pozícióban _közösek_.
]
Teljesen kapcsolt rétegben 4 bemenet és 3 kimenet között 12 külön súly van, konvolúciós rétegben ugyanehhez például 2 közös súly elég. A szűrő helyi mintát (élt, textúrát) keres, a későbbi rétegek ezekből építkeznek. A konvolúció követi az eltolást, vagyis ugyanaz a minta máshol ugyanazt a választ adja, eltolva; a teljes háló azonban nem automatikusan eltolásinvariáns.

#feladat[
  Bemenet $mat(1, 0, 2; 2, 1, 0; 0, 1, 3)$, szűrő $mat(1, 0; 0, -1)$, lépésköz 1, nincs padding, bias, aktiváció. Számold ki a kimenetet!
]
#megoldas[
  A $2 times 2$-es szűrő a $3 times 3$-as bemeneten $2 times 2$ pozícióban fér el. Minden pozícióban a bal felső elem 1-szeresét és a jobb alsó elem $-1$-szeresét adjuk össze, mert a másik két súly 0.
  A bal felső pozícióban $1 - 1 = 0$, a jobb felsőben (részlet $mat(0,2;1,0)$) $0 - 0 = 0$, a bal alsóban ($mat(2,1;0,1)$) $2 - 1 = 1$, a jobb alsóban ($mat(1,0;1,3)$) $1 - 3 = -2$. A kimenet $mat(0, 0; 1, -2)$, tehát a szűrő az átlós irányú változást méri.
]

*CNN-architektúrák.* A _ResNet_ blokkja az eltérést tanulja, kimenete $bold(x) + F(bold(x))$; a rövid (skip) út segíti az információ és a gradiens továbbítását nagyon mély hálóban. A _U-Net_ encodere a tágabb környezetet, decodere a részletes térbeli kimenetet állítja elő, átugró kapcsolatokkal; minden pixel külön címkét kap, ezért szegmentálásra használjuk.

*Visszacsatolt háló (RNN).* Sorozatokra használjuk, és az állapot az időlépések között öröklődik: $bold(h)_t = g(W bold(x)_t + U bold(h)_(t-1) + bold(b))$, minden lépésben ugyanazokkal a súlyokkal. Hosszú sorozatnál a gradiens elhalhat vagy felrobbanhat. Az _LSTM_ kapukkal szabályozza, mit őrizzen meg: $bold(c)_t = bold(f)_t dot.o bold(c)_(t-1) + bold(i)_t dot.o tilde(bold(c))_t$, ahol $bold(f)_t$ a felejtő, $bold(i)_t$ a bemeneti kapu, $dot.o$ az elemenkénti szorzás.

*További típusok.* Ezeket csak röviden említjük.
- *Autoencoder.* Az encoder kódot készít, a decoder abból rekonstruál; attribútumszármaztatásra, zajszűrésre és anomáliadetektálásra használjuk (12. és 15. tétel).
- *VAE.* Látens eloszlásból vesz mintát, generálásra használjuk.
- *GAN.* Egy generátor és egy diszkriminátor versengéséből tanul.
- *Diffúziós modellek.* Zajból generálnak sok kis lépésben, tanult zajbecsléssel.
- *Transformer.* Attention-alapú (self-attention, Q, K, V), a nagy nyelvi modellek alapja.
- *GNN.* A csúcs a szomszédai üzeneteiből frissíti a reprezentációját; molekulákra és hálózatokra használjuk.

*Mikor érdemes mélytanulást választani?* A döntéshez azt kell mérlegelni, mi a feladat és az adat, van-e egyszerűbb, jól működő viszonyítási modell, segít-e a bemenethez illő architektúra vagy előtanított reprezentáció (képnél, hangnál, szövegnél, ahol a kézi attribútumok nehezek), és megéri-e a javulás az adat-, számítási és ellenőrzési többletet. Gyakori keretrendszerek a PyTorch, a TensorFlow és a Keras, amelyek automatikus differenciálást és tanítható modulokat adnak.

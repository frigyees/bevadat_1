#import "../macros.typ": *

= Naiv Bayes és Bayes-hálók

#vazlat[
  (1) A Bayes-osztályozó elve: MAP-döntés, Bayes-tétel, a nevező elhagyása; a MAP és az ML kapcsolata. (2) Valószínűségek becslése: a priori valószínűség, a teljes együttes eloszlás becslésének költsége. (3) A naiv Bayes-feltevés (feltételes függetlenség) és a paraméterszám; közös ok és közös hatás. (4) Kategorikus és folytonos attribútumok: gyakorisági becslés, normális közelítés. (5) Predikció, kidolgozott példák. (6) A nulla valószínűség problémája: Laplace- és m-becslés. (7) Értékelés. (8) Bayes-hálók: láncszabály, DAG, faktorizáció, paraméterszám; riasztóhálózat, „explaining away”; a három alapszerkezet feltételes függetlensége; a naiv Bayes mint Bayes-háló.
]

== A Bayes-osztályozó elve

Az attribútumokat és az osztálycímkét valószínűségi változónak tekintjük: $C$ az osztályváltozó, $A_1, dots, A_d$ az attribútumok (korábban $Y$ és $X_i$). Először diszkrét, kategorikus attribútumokkal dolgozunk. 0–1 veszteség mellett a hibaráta akkor minimális, ha a megfigyelt $bold(a)$ attribútumvektorhoz a legvalószínűbb osztályt választjuk (3. tétel):
$ c^* = arg max_c PP(C = c | bold(A) = bold(a)). $
Ez a _maximum a posteriori_ (MAP) döntés. Ezt a feltételes valószínűséget közvetlenül nem becsülhetjük, mert egy konkrét $bold(a)$ vektor a tanítóadatban jellemzően egyszer sem fordul elő.

*Ismétlés.* $PP(A|B) = PP(A inter B)/PP(B)$, ha $PP(B) > 0$. A teljes valószínűség tétele szerint, ha ${B_i}$ teljes eseményrendszer, $PP(A) = sum_i PP(A|B_i) PP(B_i)$. A Bayes-tétel:
$ PP(B|A) = (PP(A|B) PP(B))/PP(A) = (PP(A|B) PP(B))/(PP(A|B)PP(B) + PP(A|B^c)PP(B^c)). $

A Bayes-tételt alkalmazva
$ c^* = arg max_c (PP(bold(A) = bold(a) | C = c) PP(C = c))/PP(bold(A) = bold(a)) = arg max_c PP(bold(A) = bold(a) | C = c) PP(C = c). $
A nevező rögzített megfigyelés mellett minden osztályra ugyanaz, ezért az argmaxból elhagyható. $PP(C=c)$ az _a priori_ valószínűség, $PP(bold(a)|c)$ a _likelihood_, $PP(c|bold(a))$ az _a posteriori_ valószínűség. A MAP-döntés a priorral súlyozott likelihoodot maximalizálja. Ha minden osztály a priori valószínűsége azonos, ez a _maximum likelihood_ (ML) döntéssel egyezik meg, amely csak a likelihoodot maximalizálja: $c^* = arg max_c PP(bold(A) = bold(a) | C = c)$.

== Valószínűségek becslése

*A priori osztályvalószínűség.* $hat(PP)(C = c_j) = n_j / n$, ahol $n_j$ a $c_j$ címkéjű rekordok száma, $n$ a tanítóhalmaz mérete.

*Az együttes feltételes eloszlás becslése drága.* $d$ bináris attribútum és $K$ osztály esetén minden osztályban $2^d$ lehetséges attribútumvektor van. Ezek valószínűsége $2^d - 1$ szabad paramétert jelent (összegük 1), összesen tehát $K(2^d - 1)$ paramétert. Ennyi paraméter megbízható becsléséhez rengeteg adat kellene.

#definicio(name: [Naiv Bayes-feltevés])[
  Adott osztály mellett az attribútumok együttesen feltételesen függetlenek:
  $ PP(A_1 = a_1, dots, A_d = a_d | C = c) = product_(i=1)^d PP(A_i = a_i | C = c). $
]
Így bináris esetben osztályonként és attribútumonként egyetlen paraméter elég, a priori értékeken felül összesen $K d$. A paraméterszám tehát exponenciális helyett lineáris.

*Feltételes és feltétel nélküli függetlenség.* A kettő nem azonos, és egyik sem következik a másikból.
- *Közös ok.* Az életkor ($C$) magyarázhatja az olvasási képesség ($E_1$) és a testmagasság ($E_2$) kapcsolatát. Marginálisan $E_1$ és $E_2$ összefügg, de az életkor ismeretében már függetlennek modellezhetjük őket. Ez modellfeltevés, nem automatikus tény.
- *Közös hatás.* A meccs ($C_1$) és az eső ($C_2$) független, de mindkettő hat a forgalomra ($E$). A forgalom ismerete függést hoz létre: ha dugó van, és nincs meccs, valószínűbb az eső.

=== Kategorikus és folytonos attribútumok

*Kategorikus attribútum.* $hat(PP)(A_i = v | C = c_j) = n_(i j)(v)/n_j$, ahol $n_(i j)(v)$ azoknak a $c_j$ címkéjű rekordoknak a száma, amelyek $i$-edik attribútuma $v$.

*Folytonos attribútum.* Két lehetőségünk van. Diszkretizálhatjuk (2. tétel), aminek különleges esete egy küszöbnél binárissá alakítás. Vagy eloszlással modellezzük az osztályon belüli értékeket, jellemzően normális eloszlással:
$ f_i (a_i | C = c_j) = 1/(sqrt(2 pi) sigma_(i j)) exp(-(a_i - mu_(i j))^2/(2 sigma_(i j)^2)), $
ahol $mu_(i j)$ és $sigma_(i j)$ az $i$-edik attribútum $c_j$ osztályon belüli átlaga és korrigált szórása, a tanítóadatból becsülve. Minden (attribútum, osztály) párhoz külön paraméterpár tartozik. Itt _sűrűségértéket_ használunk, nem pontvalószínűséget, hiszen folytonos változónál egyetlen pont valószínűsége 0. A sűrűség szabályosan behelyettesíthető a Bayes-képletbe, mert a közös $d a$ szorzó minden osztálynál ugyanaz, így az argmaxot nem befolyásolja. A sűrűség 1-nél nagyobb is lehet.

=== Predikció

#definicio(name: [Naiv Bayes-osztályozó])[
  Az új $bold(a) = (a_1, dots, a_d)$ rekordhoz minden $c_j$ osztályra pontértéket számolunk:
  $ q_j (bold(a)) = hat(PP)(C = c_j) product_(i=1)^d hat(PP)(A_i = a_i | C = c_j), $
  és a legnagyobb pontértékű osztályt választjuk: $c^* = arg max_j q_j (bold(a))$. Folytonos attribútumnál a szorzatban feltételes sűrűség áll.
]
A pontérték a poszteriorral arányos, de nincs normalizálva: $hat(PP)(c_j | bold(a)) = q_j / sum_k q_k$.

*Kézi számolás.* A naiv Bayes-predikciót a következő lépésekben végezzük.
+ Osztályonként megszámoljuk a rekordokat; az a priori valószínűség $n_j/n$.
+ Az új rekord minden attribútumértékére és minden osztályra kiszámoljuk a feltételes gyakoriságot. Csak az adott osztály soraiban számolunk, tehát a nevező $n_j$. Folytonos attribútumnál az osztályon belüli átlagot, korrigált szórásnégyzetet és sűrűséget számolunk.
+ Osztályonként összeszorozzuk a tényezőket a priorral.
+ A nagyobb pontértékű osztály nyer.
+ Ha valamelyik tényező 0, megvizsgáljuk, kell-e simítás (Laplace).

#pelda(name: [Adóelkerülés, vegyes attribútumok])[
  Tíz rekord (Refund, Marital Status, Income, Evade):
  #align(center, table(
    columns: 5,
    [*ID*], [*Refund*], [*Marital*], [*Income*], [*Evade*],
    [1], [Yes], [Single], [125K], [No],
    [2], [No], [Married], [100K], [No],
    [3], [No], [Single], [70K], [No],
    [4], [Yes], [Married], [120K], [No],
    [5], [No], [Divorced], [95K], [Yes],
    [6], [No], [Married], [60K], [No],
    [7], [Yes], [Divorced], [220K], [No],
    [8], [No], [Single], [85K], [Yes],
    [9], [No], [Married], [75K], [No],
    [10], [No], [Single], [90K], [Yes],
  ))
  A priorok $hat(PP)("No") = 7/10$ és $hat(PP)("Yes") = 3/10$. A feltételes gyakoriságok: $hat(PP)("Refund = No" | "No") = 4/7$, $hat(PP)("Refund = No" | "Yes") = 1$; $hat(PP)("Married" | "No") = 4/7$, $hat(PP)("Married" | "Yes") = 0$; $hat(PP)("Single" | "No") = 2/7$, $hat(PP)("Single"|"Yes") = 2/3$; $hat(PP)("Divorced"|"No") = 1/7$, $hat(PP)("Divorced"|"Yes") = 1/3$.
  Az Income-ot normális eloszlással közelítjük. A No osztályban az értékek 125, 100, 70, 120, 60, 220, 75, átlaguk $overline(x) = 110$, korrigált szórásnégyzetük $s^2 = 2975$. A Yes osztályban az értékek 95, 85, 90, átlaguk 90, $s^2 = 25$. Például
  $ f(120 | "No") = 1/sqrt(2 pi dot 2975) exp(-(120 - 110)^2/(2 dot 2975)) approx 0.0071923. $
  Az új rekord $X = ("Refund = No", "Married", "Income = 120K")$, és
  $ q_"No" = 7/10 dot 4/7 dot 4/7 dot f(120|"No") approx 0.001644, quad q_"Yes" = 3/10 dot 1 dot 0 dot f(120|"Yes") = 0. $
  A predikció No. A Yes pontértéke azért 0, mert a Yes osztályban nem fordult elő házas ember; ezt a problémát a Laplace-becslés kezeli.
]

#pelda(name: [Emlősök osztályozása])[
  Húsz állat négy attribútummal (Give birth, Can fly, Live in water, Have legs): 7 emlős (M) és 13 nem emlős (N). Az új rekord $bold(a) = ("yes", "no", "yes", "no")$. Leszámolva
  $ hat(PP)(bold(a)|M) = 6/7 dot 6/7 dot 2/7 dot 2/7 approx 0.0600, quad hat(PP)(bold(a)|N) = 1/13 dot 10/13 dot 3/13 dot 4/13 approx 0.0042, $
  $ q_M = 0.0600 dot 7/20 approx 0.0210, quad q_N = 0.0042 dot 13/20 approx 0.0027. $
  A predikció: emlős.
]

== Nulla valószínűségek: Laplace- és m-becslés

Ha egy kategória egy osztályban nem fordult elő, a gyakorisági becslés 0, és ez az egyetlen tényező lenullázza az osztály teljes pontértékét, bármilyen erős is a többi bizonyíték. Ez a kis minta mellékterméke, nem valódi lehetetlenség, ezért simítással kerüljük el.

#definicio(name: [Simított becslések])[
  $ "gyakorisági:" n_(i j)(v)/n_j, quad "Laplace:" (n_(i j)(v) + 1)/(n_j + r_i), quad "m-becslés:" (n_(i j)(v) + m p_i (v))/(n_j + m), $
  ahol $r_i$ az $i$-edik attribútum lehetséges értékeinek száma, $p_i (v)$ előzetes kategóriaeloszlás, $m >= 0$ a simítás erőssége.
]
A Laplace-becslés úgy viselkedik, mintha minden értéket osztályonként egyszer már előre láttunk volna; az $r_i$ értékre összegezve a becslések összege 1. Az m-becslés ennek általánosítása: $m$ virtuális mintát osztunk szét a $p_i$ prior szerint. $p_i (v) = 1/r_i$ és $m = r_i$ esetén a Laplace-becslést, $m = 0$ esetén a gyakorisági becslést kapjuk. Nagy $n_j$ mellett a simítás hatása elhanyagolható.

#pelda(name: [Emlősök whale és dolphin nélkül])[
  Ha a whale és a dolphin hiányzik, 5 emlős és 13 nem emlős marad. Gyakorisági becsléssel $hat(PP)(bold(a)|M) = 4/5 dot 4/5 dot 0/5 dot 0/5 = 0$, ezért $q_M = 0$ és $q_N approx 0.003034$; a predikció: nem emlős.
  Laplace-becslésnél a Live in water háromértékű (yes, no, sometimes), a többi attribútum bináris. Ekkor $hat(PP)(bold(a)|M) = 5/7 dot 5/7 dot 1/8 dot 1/7 approx 0.009111$ és $hat(PP)(bold(a)|N) = 2/15 dot 11/15 dot 4/16 dot 5/15 approx 0.008148$, így $q_M approx 0.002531$ és $q_N approx 0.005885$. A predikció most is nem emlős, de az emlős osztály már nincs eleve kizárva.
]

#feladat[
  Osztályozd naiv Bayes-módszerrel a (Marital Status = Single, Income = 90K) rekordot az alábbi tanítóadatok alapján! A jövedelmet 20K hosszú intervallumokra bontjuk: $[60,80), [80,100), dots, [220,240)$, így 9 kategóriát vehet fel. a) Gyakorisági becsléssel; b) Laplace-becsléssel.
  #align(center, table(
    columns: 3,
    [*Marital*], [*Income*], [*Default*],
    [Single], [125K], [No], [Married], [95K], [No], [Single], [70K], [No], [Married], [120K], [No], [Divorced], [75K], [Yes],
    [Married], [60K], [No], [Divorced], [220K], [No], [Single], [85K], [Yes], [Married], [75K], [No], [Single], [90K], [Yes],
  ))
]
#megoldas[
  Előbb diszkretizálunk; a 90K az $[80, 100)$ intervallumba esik. A tanítórekordok közül 125 és 120 az $[120,140)$, 95, 85 és 90 az $[80,100)$, 70, 75, 60 és 75 a $[60,80)$, 220 a $[220,240)$ intervallumba kerül.
  A No osztályban 7 rekord van, ebből 2 Single (125K, 70K) és 1 esik az $[80,100)$ intervallumba (95K). A Yes osztályban 3 rekord van, ebből 2 Single (85K, 90K), és ugyanez a kettő esik az $[80,100)$ intervallumba.

  a) Gyakorisági becsléssel
  $ q_"No" = 7/10 dot 2/7 dot 1/7 = 2/70 approx 0.0286, quad q_"Yes" = 3/10 dot 2/3 dot 2/3 = 4/30 approx 0.1333. $
  A predikció Yes, a normalizált poszterior $0.1333/(0.1333 + 0.0286) approx 0.82$.

  b) Laplace-becslésnél a családi állapot $r = 3$, a jövedelem $r = 9$ értékű:
  $ q_"No" = 7/10 dot (2+1)/(7+3) dot (1+1)/(7+9) = 0.7 dot 0.3 dot 0.125 = 0.02625, $
  $ q_"Yes" = 3/10 dot (2+1)/(3+3) dot (2+1)/(3+9) = 0.3 dot 0.5 dot 0.25 = 0.0375. $
  A predikció most is Yes, de a különbség kisebb. A simítás a kis elemszámú Yes osztály becsléseit erősebben húzza az egyenletes eloszlás felé: a 9 értékű jövedelemnél $2/3$-ból $1/4$ lesz.
]

== A naiv Bayes értékelése

- *Irreleváns attribútumok.* Az osztályok között azonos feltételes eloszlású attribútum minden pontértéket ugyanazzal a tényezővel szoroz, így elvben nem befolyásolja a döntést. Véges mintában a zajos változók mégis ronthatnak.
- *Hiányzó attribútum.* A predikcióból egyszerűen kihagyhatjuk a megfelelő tényezőt; ez marginalizálásnak felel meg.
- *Sérülő feltevés.* A feltételes függetlenség a valóságban gyakran nem teljesül, az osztályozó mégis sokszor jól működik, mert a döntéshez csak a pontértékek _sorrendje_ kell, nem a pontos valószínűség. A becsült valószínűségek viszont gyakran túl magabiztosak, mert a korrelált attribútumok bizonyítéka többszörösen számít.
- *Hatékonyság.* A módszer gyors, kevés adatból is becsülhető, és jól skálázódik. A függések modellezésével a Bayes-hálók felé léphetünk tovább.

#abra(placement: none, diagram("t05-noise-attributes"))[A feladat adattáblája vázlatosan: a sorok a rekordok, egy vonás egy 1-es érték. A megkülönböztető attribútumok osztályonként más oszlopokban 1-esek, a zajosak mindkét osztályban véletlenszerűen.] <fig-noise>

#feladat[
  1000 A és 1000 B osztályú rekord. Néhány bináris attribútum ($X_1, X_2, dots$) megkülönböztető erejű (A-nál jellemzően 1, B-nél 0), sok további bináris attribútum zajos, véletlenszerűen vesz fel 1-et (#fref(<fig-noise>) ábra). a) Hogyan tanul a döntési fa, mikor teljesíthet jól? b) Mely sorok vannak közel az első sorhoz, hogyan teljesít a kNN? c) Hogyan alakulnak a feltételes valószínűségek, jól osztályoz-e a naiv Bayes?
]
#megoldas[
  a) A fa a nyereség alapján a megkülönböztető attribútumokat választja, mert a zajos attribútumok nyeresége közel 0. Ha a megkülönböztető attribútumok együtt elválasztják az osztályokat, kis fával is jól teljesít. Gond akkor van, ha egyenként egyik sem elég erős, vagy ha a fát mélyre építjük, és a zajos attribútumokra is vág (túltanulás).
  b) A Hamming- vagy euklideszi távolságot a sok zajos attribútum uralja. Az első sorhoz azok a sorok vannak közel, amelyek a zajos oszlopokban véletlenül hasonlók, osztálytól függetlenül. A kNN ezért rosszul teljesít, hacsak nem végzünk változókiválasztást vagy súlyozást.
  c) A zajos attribútumokra $PP(X_i = 1 | A) approx PP(X_i = 1 | B)$, így ezek tényezői a két osztálynál közel azonosak, és a döntést alig befolyásolják. A megkülönböztető attribútumoknál a feltételes valószínűségek nagyon eltérnek. A naiv Bayes ezért jól osztályoz, mert a zajos attribútumok gyakorlatilag kiesnek.
]

#abra(placement: none, diagram("t05-ellipse-ring"))[A feladat osztályai és a megadott diszkretizálás: mindkét attribútum öt intervallumra oszlik, a határok az ellipszisek érintői.] <fig-ellipse>

#feladat[
  Két attribútum ($X$, $Y$), két közel azonos elemszámú osztály, mindkettő egyenletes a saját korlátos régióján: egy ellipszis alakú B tartomány, körülötte gyűrű alakú A tartomány, azon kívül megint B (#fref(<fig-ellipse>) ábra). Hogyan működik a döntési fa, a kNN és a naiv Bayes (a megadott rácsos diszkretizálással)?
]
#megoldas[
  a) A fa tengelyekkel párhuzamos vágásokkal téglalapok lépcsőjével közelíti a gyűrűt és a belső ellipszist. Elég mély fával jól teljesít, a határ mentén lépcsős hibákkal.
  b) A kNN lokális, ezért jól követi a görbe határt, ha a tanítópontok elég sűrűek, és $k$ kicsi a régiók szélességéhez képest. Teljesítménye az adatsűrűségtől, $k$-tól és a skálázástól függ.
  c) A naiv Bayes osztályonként külön-külön az $X$ és az $Y$ peremeloszlásával dolgozik. A gyűrű és a belső tartomány vetületei ugyanabba a középső sávba esnek, így középen $PP(X | A)$ és $PP(X | B)$, illetve $PP(Y|A)$ és $PP(Y|B)$ hasonló. A szorzat nem tudja kifejezni, hogy ha $X$ középen van, akkor $Y$-nak is középen kell lennie. A naiv Bayes ezért rosszul teljesít, mert a feltételes függetlenség itt durván sérül.
]

== Bayes-hálók

A láncszabály szerint bármely együttes eloszlás felbontható:
$ p(bold(x)) = p(x_1) p(x_2 | x_1) p(x_3 | x_1, x_2) dots.c p(x_N | x_1, dots, x_(N-1)). $
Ez önmagában nem takarít meg semmit, mert az utolsó tényező még mindig minden változótól függ.

#definicio(name: [Bayes-háló])[
  Irányított körmentes gráf (DAG), amelynek csúcsai a valószínűségi változók, és minden csúcshoz egy feltételes valószínűségi tábla tartozik a szülei függvényében. A gráf feltételes függetlenségi feltevéseket rögzít. Ha az eloszlás illeszkedik a gráfhoz,
  $ p(bold(x)) = product_(s=1)^N p(x_s | x_(Gamma(s))), $
  ahol $Gamma(s)$ az $s$ csúcs szüleinek (esetleg üres) halmaza.
]
A láncszabályból tehát a feltételezett függetlenségek alapján hagyunk el feltételeket. Öt változóra, az $1 -> 2$, $1 -> 3$, $2 -> 4$, $3 -> 4$, $3 -> 5$ élekkel, $p(bold(x)) = p(x_1) p(x_2|x_1) p(x_3|x_1) p(x_4|x_2, x_3) p(x_5|x_3)$. A Bayes-hálók az irányított grafikus modellek fontos esetei.

*Paraméterszám.* Bináris változóknál egy csúcs táblája $2^(|Gamma(s)|)$ paraméterből áll, szülőkonfigurációnként egy valószínűségből. A teljes, korlátozatlan együttes eloszláshoz $2^N - 1$ paraméter kellene.

#pelda(name: [Riasztóhálózat])[
  Szól a riasztó ($A$). Betörés ($B$) vagy földrengés ($E$) okozta? A rádióban földrengéshírt keresünk ($R$). A láncszabály szerint
  $ p(A, R, E, B) = p(A|R,E,B) p(R|E,B) p(E|B) p(B). $
  A hálózat ($B -> A$, $E -> A$, $E -> R$) feltevései szerint $A$ csak $B$-től és $E$-től, $R$ csak $E$-től függ, $B$ és $E$ pedig független:
  $ p(A, R, E, B) = p(A|E,B) p(R|E) p(B) p(E). $
  Négy bináris változóhoz így $4 + 2 + 1 + 1 = 8$ helyi paraméter kell a korlátozatlan esetben szükséges 15 helyett. A számértékek: $p(B=1) = 0.01$, $p(E=1) = 10^(-6)$, $p(A=1|B,E) = 0.9999, 0.99, 0.99, 0.0001$ az $(1,1), (1,0), (0,1), (0,0)$ esetekben, és a rádió hibátlan, $R = E$.

  A betörés valószínűségét, ha szól a riasztó, a nem megfigyelt változókra összegezve kapjuk:
  $ p(B=1|A=1) = (sum_(E,R) p(A=1|B=1,E) p(B=1) p(E) p(R|E))/(sum_(B,E,R) p(A=1|B,E) p(B) p(E) p(R|E)) approx 0.990002. $
  Ha a rádió is földrengést jelez, $p(B=1 | A=1, R=1) approx 0.010099$, ami gyakorlatilag visszaesik a priorra. A földrengés „kimagyarázza” a riasztást (explaining away): a közös hatás ($A$) ismeretében a két ok függővé vált.
]

=== Feltételes függetlenség a három alapszerkezetben

Három csúcsot két éllel négyféleképpen köthetünk össze:
#table(
  columns: (auto, auto, 1fr),
  [*Szerkezet*], [*Faktorizáció*], [*Következmény*],
  [(a) közös ok: $A <- C -> B$], [$p(C) p(A|C) p(B|C)$], [$p(A,B|C) = p(A|C)p(B|C)$: feltételesen független],
  [(b) lánc: $A -> C -> B$], [$p(A) p(C|A) p(B|C)$], [$p(A,B|C) = (p(A)p(C|A))/p(C) p(B|C) = p(A|C) p(B|C)$],
  [(c) lánc: $A <- C <- B$], [$p(B) p(C|B) p(A|C)$], [ugyanígy feltételesen független],
  [(d) közös hatás: $A -> C <- B$], [$p(A) p(B) p(C|A,B)$], [$A$ és $B$ marginálisan független, $C$-re feltételezve általában függő],
)
A (b) esetben a Bayes-tétel szerint $p(A) p(C|A) = p(A|C) p(C)$, és $p(C)$ kiesik. A (d) esetben $C$ szerint összegezve $p(A,B) = p(A) p(B)$, de $C$ rögzítésekor a $p(C|A,B)$ tényező összeköti $A$-t és $B$-t.

*A naiv Bayes mint Bayes-háló.* Az osztályváltozó az összes attribútum közös szülője, az attribútumok között nincs él; ez a közös ok szerkezete. A körmentesség megőrzésével további függések is felvehetők, ekkor viszont több paramétert kell becsülni. A háló szerkezete megfelelő eljárással a tanítóadatokból is tanulható.

#abra(diagram("t05-alarm"))[A betöréses feladat Bayes-hálója. $A$ a $B$ és az $E$ közös hatása, a $J$ és az $M$ közös oka.] <fig-alarm>

#feladat[
  Bináris változók: $B$ betörés, $E$ földrengés, $A$ riasztó, $J$ John hív, $M$ Mary hív; élek $B -> A$, $E -> A$, $A -> J$, $A -> M$. $P(B=1) = 0.001$, $P(E=1) = 0.002$; $P(A=1|B,E) = 0.95, 0.94, 0.29, 0.001$ a $(1,1), (1,0), (0,1), (0,0)$ esetekben; $P(J=1|A) = 0.90$ ($A=1$), $0.05$ ($A=0$); $P(M=1|A) = 0.70$ ($A=1$), $0.01$ ($A=0$). a) Hány paraméter írja le így az együttes eloszlást, és hány kellene a struktúra nélkül? b) $B$ és $E$ független? Feltételesen független $A$ ismeretében? c) $J$ és $M$ független? Feltételesen független $A$ ismeretében? d) Vázold $P(B=t | M=t, J=f)$ kiszámítását!
]
#megoldas[
  a) Csúcsonként $2^("szülők száma")$ paraméter kell: $B$-hez 1, $E$-hez 1, $A$-hoz 4, $J$-hez 2, $M$-hez 2, összesen 10 (#fref(<fig-alarm>) ábra). Struktúra nélkül $2^5 - 1 = 31$ kellene.
  b) $B$ és $E$ marginálisan független, mert nincs közös ősük (közös hatás szerkezet). $A$ ismeretében nem függetlenek; ez az explaining away jelensége.
  c) $J$ és $M$ marginálisan nem független, mert közös okuk az $A$: ha John hív, valószínűbb, hogy szól a riasztó, így Mary is valószínűbben hív. $A$ ismeretében feltételesen függetlenek (közös ok szerkezet).
  d) A nem megfigyelt $E$-re és $A$-ra összegzünk a faktorizáció szerint:
  $ P(B=t|M=t,J=f) = (sum_(E,A) P(B=t) P(E) P(A|B=t,E) P(J=f|A) P(M=t|A))/(sum_(B,E,A) P(B) P(E) P(A|B,E) P(J=f|A) P(M=t|A)). $
  A számláló 4, a nevező 8 tagú összeg. Kiszámolva a számláló $approx 6.64 dot 10^(-5)$, a nevező $approx 0.00965$, a hányados $approx 0.0069$. A prior 0.001 volt. Mary hívása egymagában kb. 0.056-ra emelné a betörés valószínűségét, John hallgatása azonban ezt erősen visszafogja, mert ha szólna a riasztó, John 90%-os valószínűséggel hívna. Végül a valószínűség csak kb. hétszerese a priornak.
]

#import "../macros.typ": *

= Ajánlórendszerek

#vazlat[
  (1) A feladat: felhasználók, tételek, pontszám, rövid rendezett lista; információforrások; explicit és implicit visszajelzés; az értékelési mátrix és a hiányzó cellák. (2) Tartalomalapú ajánlás: profil, koszinusz-hasonlóság, korlátok. (3) Kollaboratív szűrés: felhasználóalapú és termékalapú; matematikai megfogalmazás; szomszédsági módszer kidolgozott példán, súlyozás, az értékelési skála korrekciója. (4) Rejtett faktorok modellje, mátrixfaktorizáció (méretek, célfüggvény $Omega$-n), az SGD-lépés levezetése és számpéldái, tanulási ráta, regularizáció, inicializálás, eltolások. (5) Paraméterek megválasztása: $K$, $eta$, $lambda$, epochok validációval; kiértékelés (RMSE, Precision\@k, Recall\@k, NDCG). (6) Hidegindítás, hibrid rendszerek; Netflix Prize.
]

== A feladat

A választék (filmek, zenék, hírek, termékek) nagyobb, mint amit a felhasználó végig tud nézni. Az ajánlórendszer a felhasználóhoz és a helyzethez illő tételeket keresi, és sorrendbe állítja őket. A _felhasználó_ (user) az, akinek ajánlunk, a _tétel_ (item) az, amit ajánlunk. A modell a felhasználó–tétel párokra _pontszámot_ ad, amely lehet becsült értékelés, érdeklődési valószínűség vagy rangsorolási pontszám; a felhasználó végül rövid, rendezett listát lát.

*Információforrások.* Felhasználhatunk felhasználói jellemzőket (nyelv, érdeklődési kör), tételjellemzőket (műfaj, szerző, leírás), interakciókat (értékelés, kattintás, vásárlás) és kontextust (időpont, eszköz, munkamenet).

*Explicit és implicit visszajelzés.* _Explicit_ visszajelzésnél a felhasználó közvetlenül értékel, például 5 csillaggal; a skála egyéni, valaki mindig szigorú. _Implicit_ visszajelzésnél a viselkedésből következtetünk: megnézte, elindította, félbehagyta, 20 percig nézte. Az eseménynek azonban más oka is lehet.

#definicio(name: [Értékelési mátrix])[
  Az _értékelési mátrix_ $X in RR^(m times n)$; sorai a felhasználók, oszlopai a tételek, $x_(i j)$ az $i$-edik felhasználó értékelése a $j$-edik tételre. A mátrix nagyon hiányos, $Omega$ jelöli a megfigyelt $(i,j)$ párok halmazát. A feladat a hiányzó cellák becslése.
]
A hiányzó értékelés nem 0 pont vagy elutasítás, hanem egyszerűen nem ismert. Az ismert értékelések felügyeleti jelet, vagyis célértékeket adnak, és a felhasználók és tételek közös szerkezetét ezekből tanuljuk.

#table(
  columns: 3,
  [*Megközelítés*], [*Milyen mintázatot használ?*], [*Példa*],
  [tartalomalapú], [a kedvelt tételek jellemzőit], [hasonló műfajú film],
  [kollaboratív], [sok felhasználó interakcióit], [hasonló ízlésűek kedvelt filmje],
  [hibrid], [mindkettőt], [értékelések és filmleírás együtt],
)

== Tartalomalapú ajánlás

A felhasználó _tartalmi profilját_ a kedvelt tételek jellemzőiből építjük, és a profilhoz hasonló jellemzőjű új tételt ajánlunk; a hasonlóságot a tételek tulajdonságaiból számoljuk.

#pelda(name: [Emese és a filmek])[
  A jellemzők (kaland, romantika) szerint $C_1 = (1, 0)$ és $C_2 = (1, 1)$, amelyeket Emese kedvelt, valamint $C_3 = (1, 0)$ és $C_4 = (0, 1)$, amelyeket még nem látott. Egyszerű profil a kedvelt filmek jellemzőinek átlaga, $p = (1, 0.5)$. A koszinusz-hasonlóság
  $ cos(p, C_3) = 1/(sqrt(1^2 + 0.5^2) dot 1) approx 0.894, quad cos(p, C_4) = 0.5/sqrt(1.25) approx 0.447, $
  így $C_3$ kerül előrébb.
]
*Előnyök és korlátok.* Új tétel is ajánlható, ha ismerjük a jellemzőit; nem kell, hogy bárki értékelje. A jellemzőkben nem szereplő minőséget vagy hangulatot viszont a módszer nem veszi figyelembe, a korábbi kedvencekhez nagyon hasonló találatok között kevés az újdonság (szűk buborék), és új felhasználónál a profil felépítése maga is feladat.

== Kollaboratív szűrés

Ha Anna és Béla több közös filmet hasonlóan értékelt, és Béla kedvelt egy filmet, amelyet Anna még nem látott, az Annának is tetszhet. Az alapváltozat csak az interakciós mintázatot használja, műfaj, szereplők és leírás nem kell hozzá. Két család létezik. A _szomszédsági módszerek_ egy jóslathoz hasonló felhasználók vagy tételek értékeléseit gyűjtik össze. A _rejtett faktormodellek_ minden felhasználóhoz és tételhez rövid tanult vektort rendelnek, és a jóslat ezek kölcsönhatása.

=== Matematikai megfogalmazás, szomszédsági módszerek

#definicio(name: [Felhasználóalapú becslés])[
  Az $i$ felhasználó $j$ tételre adott értékelésének becsléséhez kiválasztjuk az $i$-hez legjobban hasonlító felhasználók közül azokat, akik $j$-t értékelték ($N_j (i)$), és súlyozott átlagot számolunk:
  $ hat(x)_(i j) = (sum_(v in N_j (i)) w_(i v) x_(v j))/(sum_(v in N_j (i)) w_(i v)). $
  A hasonlóságot vagy távolságot a _közösen értékelt_ tételeken számoljuk.
]
A nevező a felhasznált súlyok összege, nem a szomszédok száma, így a becslés a skálán marad. A súlyozatlan változat egyszerű átlag.

#pelda(name: [Anna és $F_4$])[
  #align(center, table(
    columns: 5,
    [], [$F_1$], [$F_2$], [$F_3$], [$F_4$],
    [Anna], [5], [4], [1], [?],
    [Béla], [5], [5], [1], [5],
    [Csilla], [4], [4], [2], [4],
    [Dénes], [1], [2], [5], [1],
  ))
  A hasonlósághoz csak $F_1, F_2, F_3$ használható, mert Anna $F_4$-értéke ismeretlen. Az euklideszi távolság Annától Béláig $sqrt(0 + 1 + 0) = 1$, Csilláig $sqrt(1 + 0 + 1) = sqrt(2)$, Dénesig $sqrt(16 + 4 + 16) = 6$. A két szomszéd Béla és Csilla, akik $F_4$-re 5-öt, illetve 4-et adtak.
  Súlyozatlanul a becslés $(5 + 4)/2 = 4.5$. Ha a súly a távolság reciproka, vagyis Béláé 1, Csilláé $1/sqrt(2) approx 0.707$,
  $ hat(x)_(A, 4) = (1 dot 5 + (1/sqrt(2)) dot 4)/(1 + 1/sqrt(2)) approx 4.586. $
  A közelebbi Béla nagyobb súlyt kap, ezért a becslés 4.5 fölé kerül.
]

*Az értékelési szokás.* Zoli $(5, 4, 3)$, Réka $(3, 2, 1)$ értékelést adott: Zoli mindenre két ponttal többet ad, a relatív preferenciájuk viszont azonos, mert a saját átlagtól vett eltérés mindkettőnél $(+1, 0, -1)$. Az euklideszi távolság ezt nem látja, a _saját átlagtól vett eltérések_ vagy a _Pearson-korreláció_ viszont felismeri. Ilyenkor az eltéréseket átlagoljuk, és a célfelhasználó átlagához adjuk:
$ hat(x)_(i j) = overline(x)_i + (sum_v w_(i v) (x_(v j) - overline(x)_v))/(sum_v |w_(i v)|). $

#definicio(name: [Termékalapú (item-based) becslés])[
  Itt a tételeket hasonlítjuk össze: két tétel hasonló, ha ugyanazok a felhasználók hasonlóan értékelték őket, vagyis a hasonlóságot sok felhasználó értékelési oszlopaiból számoljuk. Az $i$ felhasználó $j$ tételre adott becslése az $i$ által már értékelt, $j$-hez hasonló tételek értékeléseinek súlyozott átlaga:
  $ hat(x)_(i j) = (sum_(l in N(j)) s_(j l) x_(i l))/(sum_(l in N(j)) s_(j l)). $
]
#pelda(name: [Dóra])[
  Dóra a $G_1$ filmet 5-re, a $G_2$-t 2-re értékelte, és ezek hasonlósága az új filmhez $0.8$, illetve $0.4$. A becslés $hat(x) = (0.8 dot 5 + 0.4 dot 2)/(0.8 + 0.4) = 4.8/1.2 = 4$.
]
A tételhasonlóság általában stabilabb, mint a felhasználóké, mert egy filmet sokan értékelnek, és előre kiszámolható. A tartalomalapú módszerben a hasonlóság oka a hasonló jellemző, itt a hasonló felhasználói reakció; új, még nem értékelt tételnél itt nincs adat.

*Kézi számolás.* A szomszédsági becslést a következő lépésekben végezzük.
+ Hasonlóságot vagy távolságot csak a közösen értékelt, a célcellát nem tartalmazó oszlopokon számolunk.
+ A $k$ legközelebbi szomszédot _azok közül_ választjuk, akik a céltételt értékelték.
+ Súlyozatlan vagy súlyozott átlagot számolunk; a nevező a súlyok összege.
+ Ha a skálák eltérnek, átlagtól vett eltérésekkel számolunk, és a végén hozzáadjuk a célfelhasználó átlagát.

== Rejtett faktorok modellje és mátrixfaktorizáció

#definicio(name: [Rejtett faktormodell])[
  Minden $i$ felhasználóhoz $u_i in RR^K$, minden $j$ tételhez $v_j in RR^K$ vektort tanulunk, amelyek koordinátái közös, tanult faktorok, és
  $ hat(x)_(i j) = u_i^T v_j. $
  Mátrixosan $U in RR^(m times K)$ sorai a felhasználók, $V in RR^(K times n)$ oszlopai a tételek, és $hat(X) = U V in RR^(m times n)$; a belső $K$ méret egyezik.
]
A nagy, hiányos mátrixot két kicsi mátrix szorzatával közelítjük (#fref(<fig-mf>) ábra), így $m n$ cella helyett $(m + n)K$ paraméter kell. A felhasználók és a tételek ugyanabban a faktortérben vannak; a faktorok jelentése, például „akció–romantika”, utólagos értelmezés.

#abra(diagram("t13-factorization"))[Mátrixfaktorizáció. A hiányos $X$ mátrixot (szürkék a megfigyelt cellák) $U V$ közelíti; az $(i, j)$ cella becslése $U$ $i$-edik sorának és $V$ $j$-edik oszlopának skaláris szorzata.] <fig-mf>

#pelda[
  Két faktorral legyen Anna vektora $u = (2, 1)$, Film A-é $v_A = (2, 1)$, Film B-é $v_B = (0, 2)$. Ekkor $hat(x)_A = 2 dot 2 + 1 dot 1 = 5$ és $hat(x)_B = 0 + 2 = 2$. A modell Film A-t értékeli magasabbra, mert Anna első koordinátája nagy, és Film A az első faktorban erős.
]

#definicio(name: [Célfüggvény])[
  Csak a megfigyelt párokon tanulunk:
  $ L(U, V) = 1/2 sum_((i,j) in Omega) (u_i^T v_j - x_(i j))^2, quad e_(i j) = hat(x)_(i j) - x_(i j), quad ell_(i j) = 1/2 e_(i j)^2. $
]
Az ismeretlen cellára tudunk jósolni, de tanításkor nincs célérték, amelyhez hasonlíthatnánk, ezért nem kerül a hibába. A hiba előjele itt becslés mínusz valós érték.

*SGD-lépés.* Kiválasztunk egy megfigyelt $(i,j)$ párt, kiszámoljuk a becslést és az $e$ hibát, és csak a párhoz tartozó $u = u_i$ és $v = v_j$ vektort frissítjük. A láncszabály szerint $partial ell \/ partial hat(x) = e$, továbbá $partial (u^T v)\/partial u_f = v_f$ és $partial (u^T v)\/partial v_f = u_f$, ezért
$ (partial ell)/(partial u) = e v, quad (partial ell)/(partial v) = e u, quad u^"új" = u - eta e v, quad v^"új" = v - eta e u, $
és mindkét frissítést a régi vektorokkal számoljuk. A gradiensben azért a _másik_ vektor szerepel, mert $u$ első koordinátáját $v$ első koordinátája szorozza a jóslatban, így $u$ változásának hatása a hozzá tartozó $v$-koordinátától függ.

#feladat[
  Egy megfigyelt cella célértéke 4; az aktuális faktorok $u = (3, 2)$, $v = (1, 3)$; $eta = 0.02$, regularizáció nincs. Végezz egy SGD-lépést, és vizsgáld meg az $eta = 0.1$ és $0.2$ esetet is!
]
#megoldas[
  $hat(x) = 3 dot 1 + 2 dot 3 = 9$, $e = 9 - 4 = 5$ és $ell = 12.5$. A becslés túl nagy, ezért a vektorokat úgy kell mozdítani, hogy a skaláris szorzat csökkenjen. A gradiensek $nabla_u ell = 5 (1, 3) = (5, 15)$ és $nabla_v ell = 5 (3, 2) = (15, 10)$. A második $u$-koordináta háromszor akkora hatással van a jóslatra, mint az első, mert $v_2 = 3$, ezért jobban változik:
  $ u^"új" = (3, 2) - 0.02 (5, 15) = (2.9, 1.7), quad v^"új" = (1, 3) - 0.02 (15, 10) = (0.7, 2.8). $
  Az új becslés $2.9 dot 0.7 + 1.7 dot 2.8 = 6.79$, a veszteség $1/2 dot 2.79^2 approx 3.89$, tehát a becslés közelebb került 4-hez.
  #align(center, table(
    columns: 4,
    [$eta$], [*új becslés*], [*új veszteség*], [],
    [0.02], [6.79], [3.89205], [közelebb került 4-hez],
    [0.10], [$-0.25$], [9.03125], [túllőtt, de a hiba csökkent],
    [0.20], [$-5$], [40.5], [a veszteség is nőtt],
  ))
  $eta = 0.1$-nél $u = (2.5, 0.5)$ és $v = (-0.5, 2)$. A nagyobb lépés tehát nem feltétlenül gyorsabb javulás, mert a gradiens csak helyi irányt ad. Ugyanez a felhasználóvektor más filmek becsléseiben is szerepel, ezért egy pár javítása más becsléseket is módosít, és egy SGD-lépés nem feltétlenül csökkenti a teljes tanítóhibát.
]

Ha nincs becslési hiba, például $u = v = (2, 1)$ és a célérték 5, akkor $e = 0$, és regularizáció nélkül az adott párból nem jön frissítés.

#definicio(name: [Regularizált célfüggvény és frissítés])[
  Kevés megfigyelésből sok paramétert becslünk, ezért a nagy faktorértékeket büntetjük, megfigyelt páronként számolva:
  $ ell_(i j) = 1/2 e_(i j)^2 + lambda/2 (||u_i||^2 + ||v_j||^2), quad u^"új" = u - eta (e v + lambda u), quad v^"új" = v - eta (e u + lambda v). $
]
A $lambda u$ tag a négyzetes norma deriváltja: az adatból jövő korrekció mellett a régi vektor $eta lambda$ arányban zsugorodik a nulla felé. $lambda >= 0$ a büntetés erőssége.

#feladat[
  Filmértékelési mátrix (A felhasználó a TW filmre 5-öt adott). Két faktor, $u_A = (1, 1)$, $v_"TW" = (1, 1)$, célérték 5, $eta = 0.1$. Végezz egy gradienslépést $lambda = 0$ és $lambda = 0.1$ mellett!
]
#megoldas[
  A becslés 2, tehát a modell alulbecsül, a skaláris szorzatnak nőnie kell, és a koordináták nőnek, mert a negatív gradiens levonása itt növelés.
  $hat(x) = 2$, $e = 2 - 5 = -3$ és $ell = 1/2 dot 9 = 4.5$.
  $lambda = 0$ mellett $u^"új" = v^"új" = (1, 1) - 0.1 dot (-3)(1, 1) = (1.3, 1.3)$, az új becslés $2 dot 1.3^2 = 3.38$, a veszteség $1/2 dot 1.62^2 = 1.3122$.
  $lambda = 0.1$ mellett $u^"új" = (1, 1) - 0.1 [-3 (1, 1) + 0.1 (1, 1)] = (1.29, 1.29)$, vagyis koordinátánként 0.3 növelés és 0.01 zsugorítás; az új becslés $2 dot 1.29^2 = 3.3282$. A faktorok kevésbé nőnek, mert a regularizált cél a hibát és a faktorméretet együtt kezeli.
]

*Tanítás sok megfigyelésből.* A faktorokat kis, egymástól eltérő véletlen értékekkel inicializáljuk, és a megfigyelt párokat összekevert sorrendben dolgozzuk fel; egy teljes bejárás egy epoch. Epochonként ellenőrizzük a validációs hibát, ami alapján leállunk és beállításokat választunk. Nullával azért nem inicializálunk, mert $u = v = 0$ esetén $e v = e u = 0$, és az SGD el sem indul. Ha minden koordináta egyforma, a koordináták egyformák maradhatnak, és nem tanulnak eltérő szerepet; a véletlen kezdés ezt a szimmetriát töri meg. Kézi feladatban kényelmes a csupa 1-es kezdés.

*Eltolások (bias).* Egy felhasználó általában szigorú lehet, egy film általában népszerű. Ezeket külön eltolással írjuk le, és a faktorok a maradék személyes illeszkedést magyarázzák:
$ hat(x)_(i j) = mu + b_i + c_j + u_i^T v_j, $
ahol $mu$ a globális átlag, $b_i$ a felhasználói, $c_j$ a filmhez tartozó eltérés.

== Paraméterek megválasztása és kiértékelés

#table(
  columns: 3,
  [*Adatrész*], [*Mire használjuk?*], [*Mit nem döntünk el belőle?*],
  [tanító], [a faktorok és más paraméterek illesztése], [a végső teljesítményt],
  [validáció], [$K$, $eta$, $lambda$, epochszám (leállítás) választása], [elfogulatlan végső eredményt],
  [teszt], [a kiválasztott eljárás végső értékelése], [újabb beállításokat],
)
*Hiperparaméterek.* Nagyobb $K$ faktorszám kifejezőbb modellt ad, de több paraméterrel és túltanulási kockázattal. Túl nagy $eta$ oszcillációt, túl kicsi lassú tanulást okoz. Kis $lambda$ mellett a modell túltanul, nagy $lambda$ mellett alultanul, mert minden faktor nullához húzódik. Jövőbeli viselkedés előrejelzésénél a felosztás kövesse az időrendet.

*Értékelésbecslés, RMSE.* Ha a valós értékek $(5, 3, 1)$, a becslések $(4, 3, 2)$, akkor $"RMSE" = sqrt((1 + 0 + 1)/3) = sqrt(2/3) approx 0.816$.

*Ajánlási lista értékelése.* Legyen a tesztben Anna számára releváns a ${B, D, E}$ halmaz, a rendszer top 3 listája pedig $[B, A, D]$. A Precision\@3 azt méri, hogy az ajánlottak mekkora része releváns, a Recall\@3 azt, hogy a relevánsak mekkora részét találtuk meg:
$ "Precision@3" = 2/3, quad "Recall@3" = 2/3. $
Az _NDCG_ a sorrendet is figyelembe veszi; bináris relevanciánál az $r$-edik hely súlya $1 \/ log_2(r+1)$. Itt $"DCG@3" = 1 + 0/(log_2 3) + 1/(log_2 4) = 1.5$, az ideális, három releváns tételből álló listára $"IDCG" = 1 + 1/(log_2 3) + 1/(log_2 4) approx 2.131$, így $"NDCG@3" = 1.5/2.131 approx 0.704$.

*A jó offline eredmény jelentése.* Az eredmény függ attól, milyen felhasználókat, időszakot és jelölteket tartalmaz a teszt. A meg nem figyelt tétel valódi relevanciáját gyakran nem ismerjük. A napló azt tükrözi, mit mutatott korábban a rendszer, tehát az ajánlás visszahat az adatokra: a népszerű tételek több megfigyelést kapnak. Élesben a késleltetés, a változatosság és az elégedettség is számít.

== Hidegindítás, hibrid rendszerek, kitekintés

#table(
  columns: 3,
  [*Helyzet*], [*Mi hiányzik?*], [*Induló megoldás*],
  [új felhasználó], [saját interakciós múlt], [preferenciakérdések, általános népszerűség],
  [új film], [értékelési mintázat], [tartalmi jellemzők használata],
  [ritka aktivitás], [megbízható személyes jel], [erősebb közös vagy globális becslés],
)
*Hibrid rendszer.* A kollaboratív jel megmutatja, kik mit kedveltek, a tartalmi jellemzők pedig az új vagy ritkán értékelt tételekről is adnak információt. Kombinálhatjuk külön modellek pontszámait, vagy egyetlen modellbe vihetjük a többféle jelet; a kombináció súlyát validációval választjuk.

*Nagy választék.* Ilyenkor kétlépcsős rendszert használunk: a _jelöltkeresés_ például 1 millió tételből gyorsan 500-at választ, a _rangsorolás_ ebből részletesebben 20-at. A _két torony_ architektúrában egy háló a felhasználóból és a helyzetből, egy másik a tételből készít azonos hosszú vektort, és a skaláris szorzat az illeszkedés; ez a faktorizáció általánosítása, amelyben a jellemzőket vektorrá alakító függvény is tanul. A _szekvenciamodellek_ az események sorrendjét is információnak tekintik: a „telefon $->$ telefontok” és a „telefontok $->$ telefon” sorozat ugyanazt a két tételt tartalmazza, de más aktuális érdeklődést jelez.

*Netflix Prize* (2006–2009). Az adat kb. 100 millió értékelés volt 480 ezer felhasználótól 18 ezer filmre, 1–5 csillagos skálán, és a mátrix túlnyomó része hiányzott. A cél a Netflix kiinduló rendszerének RMSE-jéhez (0.9525) képest 10%-os javulás volt, vagyis kb. 0.8572. A győztes BellKor's Pragmatic Chaos végső teszt-RMSE-je 0.8567 (10.06%); a The Ensemble ugyanennyit ért el, és a korábbi beadás döntött. Az erős megoldások sok modell, például mátrixfaktorizáció-változatok kombinációi voltak, amelyek hibái részben eltértek (9. tétel). A Netflix a mátrixfaktorizációt beépítette, a teljes fődíjas kombinációt viszont nem, mert a további pontosság nem érte meg a mérnöki költséget.

*Adattudományi versenyek.* Egy verseny feladatot, adatot, értékelési protokollt és összehasonlítható eredményt ad; ilyenek a Kaggle-versenyek és az ACM SIGKDD által 1997 óta szervezett KDD Cup. A nyilvános ranglista (leaderboard) csak további visszajelzés. A modellválasztáshoz saját validációs felosztást használunk, mert sok újrapróbálás a ranglista részhalmazához is hozzáigazíthatja a döntéseinket. A reprodukálható megoldás az adatfeldolgozást, a beállításokat és a beadás előállítását is tartalmazza.

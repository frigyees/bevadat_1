#import "../macros.typ": *

= Anomáliák (outlierek) detektálása

#vazlat[
  (1) A feladat; anomália, outlier, adatminőség; az outlierek okai; a megtalált pont kezelése; célok és alkalmazások. (2) Anomáliatípusok: pont-, kontextuális, kollektív. (3) A detektálás aspektusai: címkék (felügyelt, normális adattal tanított, felügyelet nélküli), pontérték és küszöb. (4) Módszerek: felügyelt; statisztikai (z-pontérték, Mahalanobis, robusztus MAD); klaszterezéssel; legközelebbi szomszéd alapon; sűrűség alapon, LOF teljes példával; izoláló fa és erdő; konvex burok és konvexrétegek, féltérmélység; dimenziócsökkentés után (PCA); autoencoderrel. (5) Környezeti és kollektív anomáliák keresése, online módszerek. (6) Kiértékelés ritka eseményeknél.
]

== A feladat

Olyan megfigyeléseket keresünk, amelyek eltérnek a választott _normális viselkedéstől_. A normális tartományt adatokból és szakmai ismeretből határozzuk meg, az eredmény pedig figyelmeztetés, rangsor vagy további vizsgálatra kijelölt eset. A szokatlanság jelentése a feladattól és a referenciaadatoktól függ. Az _outlier_ és az _anomália_ szót gyakran szinonimaként használjuk.

*Az outlierek okai.* Lehet adatbeviteli hiba (25 helyett 250), mérési hiba (beragadt szenzor), feldolgozási hiba (°C és °F összekeverése), eltérő forrás (két üzemmód összekeverése) vagy ritka valós esemény (meghibásodás, csalás). A pont helyéből önmagában nem állapítható meg, hogy hibás-e az adat; az eltérés oka külön kérdés.

*A megtalált pont kezelése.* A kezelés a céltól függ. Adattisztításnál a pont lehetséges hiba, amelyet ellenőrzünk, javítunk vagy indokolt esetben kizárunk. Feltáró elemzésnél új információ, például külön csoport vagy magyarázó tényező. Ritka esemény keresésénél maga a vizsgálat célpontja, amelyet rangsorolunk, ellenőrzünk, és amelyre beavatkozunk. Az automatikus törlés valódi, fontos eseményeket is eltüntethet.

*Alkalmazások.* Bankkártyás csalásnál a tranzakció összege, helye és előzményei alapján keresünk szokatlan tranzakciót. Rendszerüzemeltetésben a CPU, a memória és a válaszidő eltérése meghibásodást vagy támadást jelezhet. Gyártásban a rezgés, a hőmérséklet és a termékkép kopásra vagy felületi hibára utalhat. Orvosi képalkotásban további vizsgálatot igénylő területet keresünk, de az időjárásban és a sportban is vannak alkalmazások. Képeken a vizsgálat egysége lehet a teljes kép, egy részlet vagy egy pixel környezete, és a világítás vagy a nézőpont változása is eltérést okozhat.

== Anomáliatípusok

- *Pontanomália.* Egyetlen megfigyelés szokatlan a többihez képest. Az eltérés több változó _együttes_ értékében is lehet: a hőmérséklet és a terhelés külön-külön szokásos, a párosuk viszont ritka.
- *Kontextuális anomália.* A megfigyelést helyhez, időhöz vagy működési állapothoz viszonyítjuk: $-5$ °C télen szokásos, nyári mérésben gyanús. A kontextust a modellbe vagy a referenciaadatok kiválasztásába építjük.
- *Kollektív anomália.* Több megfigyelés _együtt_ alkot szokatlan mintázatot. Az egyes értékek gyakoriak lehetnek, de a sorrend vagy a hosszú ismétlődés rendellenes. Ilyenkor az időbeli, térbeli vagy hálózati kapcsolatot is felhasználjuk.

== A detektálás aspektusai

#table(
  columns: 3,
  [*Helyzet*], [*Tanítóadat*], [*Alapgondolat*],
  [felügyelt], [normális és anomáliás címkék], [a két csoport megkülönböztetése],
  [normális adattal tanított], [megbízható normális referenciaminta], [eltérés az ismert működéstől],
  [felügyelet nélküli], [címkézetlen, esetleg szennyezett adat], [szokatlan helyzet vagy ritka mintázat],
)
A címkézetlen adaton működő módszer is feltevéseket tesz az adatok szerkezetéről.

*Pontérték és küszöb.* Legyen $s(x)$ egy pontérték, amelynek nagyobb értéke erősebb eltérést jelent; ez _rangsort_ ad. Címkéhez $tau$ küszöböt választunk: $hat(y) = bb(1){s(x) > tau}$, ahol $y = 1$ az anomália. A pontérték általában nem valószínűség. Ha például a pontértékek $A: 4.2$, $B: 3.1$, $C: 2.7$, $D: 1.8$, $E: 1.2$, akkor $tau = 2$-nél A, B és C, $tau = 3$-nál csak A és B kap jelzést; a küszöb emelése tehát csökkenti az ellenőrzendő rekordok számát.

== Felügyelt anomáliakeresés

Címkézett adatokból bináris osztályozót tanítunk a 9. tétel módszereivel. A ritka pozitív osztály miatt súlyozás vagy mintavételezés segíthet, de csak a tanítóadaton. Új, korábban nem látott hibatípust nehéz felismerni, mert a modell csak a látott anomáliákat tanulja. A pontosság önmagában kevés: 10 000 rekordból 100 anomália mellett a „minden normális” módszer 99%-os, és egy anomáliát sem talál.

== Statisztikai anomáliakeresés

A referenciaadatokra valószínűségi modellt illesztünk, és a modell szerint szokatlan, kis sűrűségű helyen fekvő pontok magas pontértéket kapnak. A modell feltevéseit és az illesztésre használt adatok tisztaságát ellenőrizni kell.

*z-pontérték.* $z(x) = (x - mu)/sigma$ mértékegység nélküli, előjeles eltérés az átlagtól; kétoldali eltéréshez $|z|$-t használunk. Normális referenciánál, $mu = 10$ és $sigma = 2$ mellett $z(14) = 2$ és $z(18) = 4$, így a $|z| > 3$ szabály 18-ra jelez, 14-re nem. Standard normális eloszlásban a farokvalószínűség $PP(|Z| > 3) approx 0.0027$. Folytonos eloszlásnál $PP(X = x) = 0$ minden $x$-re, ezért a sűrűséget vagy a farokvalószínűséget használjuk; a sűrűség értéke a mértékegységtől függ.

*Két változó együtt.* $A = (3,3)$ és $B = (3,-3)$ euklideszi értelemben egyformán messze van az origótól. Ha azonban a változók erősen pozitívan együttmozognak, $B$ a szokásos együttmozgással ellentétes irányban tér el. Ezt a Mahalanobis-távolság (2. tétel) kezeli:
$ d_M^2 (x) = (x - mu)^T Sigma^(-1) (x - mu). $

#feladat[
  $mu = (0, 0)$, $Sigma = mat(4, 3; 3, 4)$. Számold ki $A = (3, 3)$ és $B = (3, -3)$ Mahalanobis-négyzettávolságát!
]
#megoldas[
  $det Sigma = 16 - 9 = 7$ és $Sigma^(-1) = 1/7 mat(4, -3; -3, 4)$, így egy $(a, b)$ vektorra $d_M^2 = (4a^2 - 6 a b + 4 b^2)/7$.
  $A$-ra $(4 dot 9 - 6 dot 9 + 4 dot 9)/7 = 18/7 approx 2.57$, $B$-re $(36 + 54 + 36)/7 = 18$. Euklideszi négyzettávolságuk egyaránt 18 (#fref(<fig-mahalanobis>) ábra), de $B$ Mahalanobis-négyzettávolsága hétszeres, a távolsága tehát $sqrt(7)$-szeres, mert az együttmozgással szemben tér el.
]

#abra(plot("t15-mahalanobis"))[A feladat kovarianciájának Mahalanobis-szintvonalai és az $A$-n és $B$-n átmenő euklideszi kör. Euklideszi értelemben a két pont egyforma messze van, Mahalanobis szerint $B$ sokkal távolabb.] <fig-mahalanobis>

*A kiugró pont eltorzítja a referenciát.* A 0, 0, 1, 1, 2, 20 adatok átlaga 4, szórása $1/n$ nevezővel $sqrt(310/6) approx 7.188$, így a 20 $z$-értéke csak $16/7.188 approx 2.226$. A kiugró érték egyszerre növeli az átlagot és a szórást, ezzel elfedi saját magát (masking).

#definicio(name: [Robusztus pontérték])[
  Legyen $tilde(x)$ a medián és $"MAD" = "median"_i |x_i - tilde(x)|$ a mediántól vett abszolút eltérések mediánja. A robusztus pontérték
  $ M(x) = 0.6745 (x - tilde(x))/"MAD". $
]
A 0.6745-ös szorzó miatt normális eloszlásnál $M$ a $z$-vel összemérhető, mert $"MAD" approx 0.6745 sigma$. A példában $tilde(x) = 1$, az eltérések $1, 1, 0, 0, 1, 19$, így $"MAD" = 1$ és $M(20) = 0.6745 dot 19 = 12.8155$, ami egyértelmű kiugró. $"MAD" = 0$ esetén a képlet közvetlenül nem használható.

== Klaszterezésen alapuló megközelítés

A normális adat több csoportból is állhat. Gyanús a saját klaszterétől, illetve annak centroidjától távoli pont, vagy egy nagyon kis, elkülönülő csoport; a kis klaszter azonban lehet ritka, de szabályos működési állapot is. A DBSCAN zajpontjai (11. tétel) közvetlenül anomáliajelöltek.

== Legközelebbi szomszéd alapú megközelítés

A pontérték a $k$-adik legközelebbi _másik_ megfigyelés távolsága, $d_k (x)$; a pontot önmagát nem számítjuk. A nagy érték azt jelzi, hogy a pont körül kevés közeli adat van.

#pelda[
  Legyen $A = 0$, $B = 1$, $C = 2$, $D = 8$ és $k = 2$. A távolságok növekvő sorrendben: $A$-ra 1, 2, 8, így $d_2 = 2$; $B$-re 1, 1, 7, így 1; $C$-re 1, 2, 6, így 2; $D$-re 6, 7, 8, így 7. $D$ második legközelebbi szomszédja $B$, és pontértéke 7.
]
*Eltérő sűrűségű normális csoportok.* Egy ritkább normális csoport pontjainak szomszédtávolságai nagyobbak, ezért egy globális küszöb a teljes ritkább csoportot gyanúsnak mondhatja. Közben egy sűrű csoport mellett ülő pont, amely annak a környezetéhez képest ritka, átcsúszik. A megoldás az, hogy a pont környezetét a _szomszédainak_ környezetéhez viszonyítjuk.

== Sűrűség alapú megközelítés: LOF

A Local Outlier Factor a pont helyi sűrűségét a szomszédai helyi sűrűségéhez hasonlítja.

#definicio(name: [LOF])[
  $N_k (p)$ azoknak a $p$-től különböző pontoknak a halmaza, amelyek legfeljebb $d_k (p)$ távolságra vannak $p$-től. Holtversenynél a határon állókat is megtartjuk, így $|N_k (p)|$ nagyobb is lehet $k$-nál.
  $ "reach"_k (p, q) = max{d_k (q), d(p, q)}, $
  $ "lrd"_k (p) = (1/(|N_k (p)|) sum_(q in N_k (p)) "reach"_k (p, q))^(-1), $
  $ "LOF"_k (p) = 1/(|N_k (p)|) sum_(q in N_k (p)) ("lrd"_k (q))/("lrd"_k (p)). $
]
Az _elérési távolság_ a $p$ és $q$ közti távolságot $q$ környezetének léptékéig, $d_k (q)$-ig növeli, ha $p$ nagyon közel van $q$-hoz; ez a simítás mérsékli a nagyon közeli pontpárok túlzott hatását. Az elérési távolság nem szimmetrikus. A _lokális elérési sűrűség_ (lrd) az átlagos elérési távolság reciproka, tehát kisebb átlagos távolság nagyobb sűrűséget jelent. A _LOF_ a szomszédok átlagos sűrűsége osztva a pont saját sűrűségével. Ha $"LOF" approx 1$, a pont és a szomszédai hasonló sűrűségű környezetben vannak; ha $"LOF" >> 1$, a pont környezete ritkább a szomszédaiénál.

#feladat[
  $A = 0$, $B = 1$, $C = 2$, $D = 8$, $k = 2$, abszolút különbség távolsággal. Számold ki mind a négy pont LOF-értékét!
]
#megoldas[
  *1. Szomszédságok.* Az előző példából $N_2(A) = {B, C}$, $d_2(A) = 2$; $N_2(B) = {A, C}$, $d_2(B) = 1$; $N_2(C) = {B, A}$, $d_2(C) = 2$; $N_2(D) = {C, B}$, $d_2(D) = 7$.

  *2. Elérési távolságok.* $"reach"_2(p,q) = max{d_2(q), d(p,q)}$, ahol a _szomszéd_ $d_2$-jét kell venni:
  #align(center, table(
    columns: 5,
    [$p$], [$q$], [$d(p,q)$], [$d_2(q)$], [reach],
    [A], [B], [1], [1], [1],
    [A], [C], [2], [2], [2],
    [B], [A], [1], [2], [2],
    [B], [C], [1], [2], [2],
    [C], [B], [1], [1], [1],
    [C], [A], [2], [2], [2],
    [D], [C], [6], [2], [6],
    [D], [B], [7], [1], [7],
  ))

  *3. Lokális elérési sűrűség.* A-ra az átlag $3/2$, így $"lrd" = 2/3$; B-re az átlag 2, így $1/2$; C-re $2/3$; D-re az átlag $13/2$, így $"lrd" = 2/13$.

  *4. LOF.* A szomszédai B és C, átlagos lrd-jük $(1\/2 + 2\/3) \/ 2 = 7\/12$, így $"LOF" = (7\/12) \/ (2\/3) = 7\/8 = 0.875$. B szomszédai A és C, átlagos lrd-jük $(2\/3 + 2\/3) \/ 2 = 2\/3$, így $"LOF" = (2\/3) \/ (1\/2) = 4\/3 approx 1.333$. C szomszédai B és A, átlagos lrd-jük $7/12$, így $"LOF" = 7/8$. D szomszédai C és B, átlagos lrd-jük $7/12$, így $"LOF" = (7\/12) \/ (2\/13) = 91\/24 approx 3.792$.
  D helyi sűrűsége tehát kb. 3.79-szer kisebb a szomszédaiénál, és egy szemléltető $"LOF" > 2$ szabály csak D-re jelez.
]

*Paraméterek.* Kis $k$ a nagyon helyi eltérésekre érzékeny, és zajos pontértékeket ad; nagy $k$ több csoportot vonhat egy környezetbe, és elmossa a helyi különbségeket. A skálázás és a távolság ugyanúgy számít, mint a kNN-nél. Új pontoknál rögzíteni kell, melyik adathalmaz a referencia.

== Izoláló fa és erdő

Az alapötlet az, hogy az anomáliák kevesen vannak és messze vannak, ezért könnyű őket elkülöníteni. Az _izoláló fa_ minden csúcsban véletlen attribútumot választ, és a csúcs adatainak minimuma és maximuma között véletlen vágási helyet; addig vág, amíg minden pont külön levélbe kerül, vagy el nem éri a mélységhatárt. Az elkülönülő pontokhoz rövid út vezet a gyökértől, a sűrű régió belsejében lévőkhöz hosszú.

#pelda(name: [kézzel])[
  Legyenek az adatok 0, 1, 2, 3, 10. Egy lehetséges fa első vágása $x < 6$, amely a 0, 1, 2, 3 pontokat balra, a 10-et jobbra küldi. A bal ágon $x < 1.5$ következik (0, 1 | 2, 3), majd $x < 0.5$ és $x < 2.5$. A 10-et egy vágás izolálja ($h = 1$), a többi pontot három ($h = 3$). Három véletlen fa úthosszait átlagolva a 0-ra $7/3$, az 1-re $8/3$, a 2-re és a 3-ra $10/3$, a 10-re $4/3$ adódik. Az erdő, vagyis több fa átlaga, mérsékli egyetlen fa véletlenségét.
]

#definicio(name: [Izoláló erdő pontértéke])[
  $ s(x) = 2^(-overline(h)(x) \/ c(psi)), quad c(psi) = 2 H_(psi - 1) - (2(psi - 1))/psi, $
  ahol $overline(h)(x)$ az átlagos úthossz, $psi$ a fa építéséhez vett minta mérete, $H_m = 1 + 1/2 + dots + 1/m$.
]
$c(psi)$ egy $psi$ pontú véletlen fában a sikertelen keresés átlagos úthossza, és a különböző mintaméretek közti normalizálást szolgálja. Rövidebb út nagyobb pontértéket ad: $s -> 1$ erős anomáliát, $s approx 0.5$ vagy kisebb érték normális pontot jelez. A példában $c(5) = 2(1 + 1/2 + 1/3 + 1/4) - 8/5 = 77/30 approx 2.567$, így $s(10) = 2^(-(4\/3) \/ (77\/30)) approx 0.698$ és $s(2) = 2^(-(10\/3) \/ (77\/30)) approx 0.406$.

*Gyakorlati részletek.* A fákat az adatok kis véletlen részmintáin építjük, ami gyors, és a masking hatását is gyengíti. A növekedés mélységhatárnál leállhat; több rekordot tartalmazó levélnél a maradék várható úthosszával, $c(\#"levél")$-lel korrigálunk. Nem minden anomáliatípus különíthető el könnyen tengelyirányú vágásokkal.

== Konvex burok, konvexrétegek, féltérmélység

A _konvex burok_ az összes pontot tartalmazó legkisebb konvex halmaz, és a peremén lévő pontok a geometriai szélsőségek. Peremhelyzetből még nem következik, hogy a megfigyelés hibás. A _konvexrétegek_ módszerénél (convex hull peeling) az első burok peremén lévő pontok alkotják az 1. réteget; ezeket elhagyva új burkot építünk, amelynek pontjai a 2. réteget adják, és így tovább. A beljebb fekvő pontok nagyobb rétegszámot, vagyis nagyobb _konvexréteg-mélységet_ kapnak, és a kis mélység anomáliajelöltet jelez.

#definicio(name: [Féltérmélység (Tukey-mélység)])[
  #kieg[A tételsor kulcsszava, a diasor nem részletezi.] Az $x$ pont _féltérmélysége_ az adathalmazban a legkisebb pontszám, amelyet egy $x$-et tartalmazó zárt féltér tartalmazhat:
  $ "depth"(x) = min_(H "zárt féltér", x in H) |{i : x_i in H}|. $
]
Szemléletesen a féltérmélység azt adja meg, hány pontot kell legalább levágni egy egyenessel (hipersíkkal), hogy $x$ a levágott oldalra kerüljön. Egy dimenzióban $"depth"(x) = min(\#{x_i <= x}, \#{x_i >= x})$; a 0, 1, 2, 3, 10 adatokon a 10 mélysége 1, a 2-é 3, vagyis a medián a legmélyebb. A konvex burkon kívüli pont mélysége 0, a burok csúcsaié kicsi, és a kis mélység perifériás pontot, anomáliajelöltet jelez. A mélység a medián többdimenziós általánosítása, a legmélyebb pont a Tukey-medián. Robusztus, de nagy dimenzióban a konvex burokhoz hasonlóan számításigényes.

== Detektálás dimenziócsökkentés után

A normális referenciaadatra illesztett PCA (12. tétel, $z = U_k^T (x - mu)$, $hat(x) = mu + U_k z$) kétféle eltérést tesz láthatóvá. A _megtartott_ komponensekben a szokásostól távoli helyzetet mutatja a $z$ nagysága, az _eldobott_ irányokban pedig a $||x - hat(x)||^2$ _rekonstrukciós hiba_.

#pelda[
  A korábbi négy pont PCA-modelljében $mu = (4, 3)$ és $u_1 = (1,1) \/ sqrt(2)$; a tanítópontok score-ja $plus.minus 3/sqrt(2) approx plus.minus 2.12$, rekonstrukciós hibája egyenként 0.5.
  $P = (8, 7)$-re $x_P - mu = (4,4)$, $z_P = 4 sqrt(2) approx 5.66$ és $hat(x)_P = (8, 7)$, tehát a hiba 0. A pont a főirány mentén fekszik, de a komponense messze kívül esik a szokásos tartományon.
  $Q = (5, 2)$-re $x_Q - mu = (1, -1)$, $z_Q = 0$, tehát a pont pontosan középre vetül, és $hat(x)_Q = (4, 3)$. A hiba $1 + 1 = 2$, négyszer nagyobb, mint bármely tanítóponté, mert $Q$ az eldobott irányban tér el.
]

*Autoencoderrel.* A normális példákon tanított modell számára szokatlan minta nagyobb rekonstrukciós hibát okoz, és a hiba méretét elkülönített referenciaadatokhoz viszonyítjuk. Ha például $A = (1, 2, 1, 2)$ rekonstrukciója $(1.1, 1.9, 1, 2)$, akkor $"MSE" = (0.01 + 0.01)/4 = 0.005$; ha $B = (1, 3, 1, 3)$ rekonstrukciója $(1, 2, 1, 2)$, akkor $"MSE" = (1 + 1)/4 = 0.5$, tehát B gyanús.

== Környezeti és kollektív anomáliák, online módszerek

*Kontextus.* A mérést a kontextushoz illő referenciához viszonyítjuk. Ha alacsony terhelésnél a szokásos hőmérséklet $40 plus.minus 3$ °C, magasnál $60 plus.minus 3$ °C, akkor az 55 °C az előbbihez képest $+15$ °C-os, erős anomália, az utóbbihoz képest csak $-5$ °C eltérés. A kontextust magyarázó változóként vagy külön referenciacsoportok kialakítására használjuk.

*Kollektív eltérés.* Az értékek helyett a sorrendet vagy a mintázatot mérjük, egy több pontból képzett jellemzővel. Ha a jellemző működés $0, 1, 0, 1, dots$, a vizsgált szakasz pedig $1, 1, 1, 1, 1, 1$, a változatlan értékek sorozathossza jelez. Szabályos periodikus jelben egy kimaradt ciklust a periódus és a ciklusenergia mutat. Ha a szokásos hálózati kapcsolatok helyett sok új kapcsolat jön létre rövid idő alatt, egy időablakban képzett gráfjellemző jelez. Közben minden egyedi érték lehet gyakori.

*Adatfolyam (online) módszerek.* A korábbi időszakból referenciaállapotot tanulunk, és az új adatokat folyamatosan ehhez viszonyítjuk. A szezonalitás és a tartós működésváltás megváltoztatja a normális tartományt, ezért a referenciát frissítjük, például csúszó ablakkal. A megerősítetlen rendellenességeket azonban óvatosan vesszük be, különben a modell megszokja az anomáliát. Az értékelést időrendben végezzük, hogy jövőbeli információ ne kerüljön a múlt modelljébe.

== Kiértékelés

#table(
  columns: 3,
  [*Adatrész*], [*Mire használjuk?*], [*Mit rögzítünk?*],
  [tanító / referencia], [előfeldolgozás és modell illesztése], [skálák, komponensek, paraméterek],
  [validációs], [küszöb és módszer kiválasztása], [hibaköltség, jelzési kvóta, célmérőszám],
  [teszt], [az elkészült eljárás értékelése], [változatlan modell és küszöb],
)
Idősorban a későbbi szakaszokat tartjuk fenn validációra és tesztre.

#feladat[
  10 000 ellenőrzött rekord: 100 anomália, 9900 normális. A detektor TPR-je 90%, FPR-je 1%. Töltsd ki a tévesztési mátrixot, számold ki a precisiont, a recallt és az accuracyt!
]
#megoldas[
  $"TP" = 0.9 dot 100 = 90$, $"FN" = 10$, $"FP" = 0.01 dot 9900 = 99$ és $"TN" = 9801$. A jelzések száma összesen $90 + 99 = 189$.
  $ "precision" = 90/189 approx 47.6%, quad "recall" = 90/100 = 90%, quad "accuracy" = (90 + 9801)/10000 = 98.91%. $
  A jelzések kevesebb mint fele valódi: a ritka esemény miatt az 1%-os FPR is több téves riasztást ad, mint ahány valódi anomália van. A mindig normálist mondó alapmodell accuracyje 99%, ami magasabb, mégis minden anomáliát elvét, tehát az accuracy itt használhatatlan.
  Magasabb küszöbbel például $"TP" = 70$ és $"FP" = 10$ adódhat, ami 70%-os recallt és 87.5%-os precisiont jelent. Ez kevesebb ellenőrzéssel, de több kihagyott anomáliával jár; a választás a hibák költségétől és az ellenőrzési kapacitástól függ.
]

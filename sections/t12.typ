#import "../macros.typ": *

= Dimenziócsökkentés

#vazlat[
  (1) A dimenzió és a valódi szabadságfok; a sok dimenzió előnye és hátránya. (2) A dimenzió átka: ritkuló adat, a környezetek „nem lokálissá” válnak, a távolságok kontrasztja csökken; nagy dimenziós paradoxonok (gömb a kockában, narancshéj). (3) Módszerek: jellemzőkiválasztás és jellemzőtranszformáció. (4) Kiválasztás: szűrő, burkoló (előre, hátra), beágyazott; a kiválasztás a tanulás része. (5) PCA: cél (variancia), jelölések, egy koordináta és rekonstrukció, a főirány mint sajátvektor (levezetés), több komponens, a két cél ekvivalenciája, megmagyarázott variancia, komponensszám, skálázás, SVD, kidolgozott példa, új pont, korlátok. (6) Az ICA alapötlete (koktélparti, korrelálatlan és független). (7) Autoencoder, kapcsolata a PCA-val. (8) Kitekintés: LDA, t-SNE, UMAP.
]

== Dimenzió, előnyök és hátrányok

A _dimenzió_ az attribútumok száma: egy rekord $p$ attribútuma egy pontot ad a $p$ dimenziós jellemzőtérben. Több attribútum több információt hordozhat, de ismétlést és zajt is tartalmazhat: ugyanaz a hőmérséklet °C-ban és °F-ban két oszlop, de egyetlen szabadságfok. A tárolt oszlopok száma és az adat valódi szabadságfoka eltérhet. Például 100 érzékelő adatait néhány közös működési állapot alakíthatja, és a pontok egy kis dimenziós altér közelébe kerülnek.

*A dimenziócsökkentés céljai.* Kisebb a tárolási, mérési és számítási költség; két-három dimenzióban az adat ábrázolható; a redundáns és zajos irányok elhagyása javíthatja az általánosítást. A haszon adat- és modellfüggő, ezért a prediktív eredményt a redukció előtt és után is mérjük. Előbb tisztázzuk, mit akarunk megőrizni: varianciát (rekonstrukciót), prediktív információt, független forrásokat vagy szomszédságokat.

== A dimenzió átka

*Ritkuló adat.* Minden tengelyt 10 részre bontunk, és a rács celláiba 1000 pontot helyezünk. $d = 1$-ben 10 cella van, cellánként átlagosan 100 pont; $d = 2$-ben 10, $d = 3$-ban 1 pont jut egy cellára; $d = 6$-ban $10^6$ cella van, cellánként 0.001 pont. Azonos felbontáshoz a szükséges mintaszám exponenciálisan nő a dimenzióval.

*A szomszédság nem lokális.* Egyenletes eloszlásnál az egységkockában egy $r$ oldalú részkocka térfogata, és így egy pont beleesésének valószínűsége is, $r^d$. $r = 0.1$-re ez $d = 1, 2, 3$-ban $10%, 1%, 0.1%$. Megfordítva, a pontok 10%-át tartalmazó részkocka oldala $r = 0.1^(1\/d)$, ami $d = 1$-ben 0.1, $d = 2$-ben 0.316, $d = 10$-ben 0.794, $d = 100$-ban 0.977. Sok dimenzióban a 10%-os környezet majdnem a teljes oldalhosszat lefedi, tehát alig lokális, ami a kNN-szerű módszereket rontja.

*A távolságok kontrasztja.* Független, egyenletes $X, Y$ pontokra egy koordinátában $EE[(X_j - Y_j)^2] = 1/6$, és a $d$ koordináta hozzájárulása összeadódik: $EE||X - Y||^2 = d/6$. Az átlagos négyzetes távolság nő, a relatív szóródás viszont csökken, mert a szórás $sqrt(d)$-vel, az átlag $d$-vel arányos. Így a $("legtávolabbi" - "legközelebbi")/"legközelebbi"$ relatív kontraszt csökken: a legközelebbi és a legtávolabbi szomszéd alig különbözik, és a szomszédsági rangsor érzékeny a zajra és az irreleváns attribútumokra.

*Gömb a kockában.* Az $r$ sugarú gömb köré írt kocka oldala $2r$, így
$ V_"gömb"/V_"kocka" = (pi^(d\/2) r^d \/ Gamma(1 + d/2))/((2r)^d) = pi^(d\/2)/(2^d Gamma(1 + d/2)) -> 0, $
ahol $Gamma(m+1) = m!$. Az arány $d = 2$-ben 78.5%, $d = 3$-ban 52.4%, $d = 10$-ben 0.249%. A kocka térfogata tehát a sarkokba koncentrálódik.

*A nagy dimenziós narancs.* Egy gömb külső héját úgy vágjuk le, hogy a sugár 10%-kal csökken. A belső rész térfogataránya $0.9^d$, a héjé $1 - 0.9^d$, ami $d = 2$-ben 19%, $d = 10$-ben 65.1%, $d = 50$-ben 99.485%, $d = 100$-ban 99.997%. Egyenletes gömbbeli mintában ugyanekkora valószínűséggel kerül egy pont a héjba, tehát nagy dimenzióban szinte minden pont a felszín közelében van.

== Jellemzőkiválasztás és jellemzőtranszformáció

#table(
  columns: 3,
  [], [*Jellemzőkiválasztás*], [*Jellemzőtranszformáció*],
  [mi marad?], [az eredeti oszlopok egy része], [új, származtatott koordináták],
  [példa], [10 mérésből 4 kiválasztása], [10 mérésből 2 főkomponens],
  [értelmezhetőség], [megmaradnak az eredeti egységek], [az új koordinátát értelmezni kell],
  [költség], [kevesebb mérés is elég lehet], [az eredeti mérések többnyire kellenek],
)

*Egyszerűen felismerhető fölösleges oszlopok.* Az állandó oszlop nem különíti el a rekordokat; a redundáns oszlop, például az ár mellett a rögzített kulcsú áfa, nem ad új információt; az azonosító gyakran csak a rekord neve. $p$ attribútumnak $2^p$ részhalmaza van, a teljes keresés nagy $p$-re túl drága, ezért heurisztikák kellenek.

=== Szűrő, burkoló és beágyazott módszerek

#definicio(name: [A kiválasztás három családja])[
  A _szűrő_ (filter) módszer a változókat a későbbi modelltől független szabállyal értékeli: hiányzási arány, nagyon kis variancia, erős korreláció más változóval, címkézett feladatban a célváltozóval való kapcsolat alapján. A _burkoló_ (wrapper) módszer a jelölt attribútumhalmazokat egy kiválasztott modell validációs teljesítménye alapján hasonlítja össze. A _beágyazott_ (embedded) módszerben maga a tanulóalgoritmus választ változókat tanulás közben.
]
- *Szűrő.* Gyors, de elvétheti az egyenként gyenge, együtt viszont hasznos változókat; a XOR-nál például egyenként egyik bemenet sem informatív.
- *Burkoló.* Az _előrehaladó kiválasztás_ üres halmazból indul, és egyesével hozzáadja azt a jelöltet, amely a legjobban javít; a _hátrafelé haladó_ minden változóból indul, és egyesével elhagy. A javulást validáción mérjük, mert egy új változó a tanítóhibát akkor is csökkenti, ha csak zajt illeszt. A módszer drágább, de a modellhez igazodik.
- *Beágyazott.* Az L1-regularizációnál az együtthatók pontosan nullává válhatnak, és ezt a skálázás befolyásolja; az L2 zsugorít, de általában nem nulláz. A döntési fa a vágásokhoz választ, és a fel nem használt oszlopok elhagyhatók. A véletlen erdő változófontosságot ad, amelyből külön szelekció is kellhet.

#pelda(name: [előrehaladó kiválasztás, első lépés])[
  Szintetikus regressziós feladaton, 60 rekordon, 5-fold keresztvalidációval az átlagos validációs MSE csak átlagbecsléssel 4.066, $x_1$-gyel 0.166, $x_2$-vel 4.128, $x_3$-mal 3.921. Az első lépésben $x_1$ kerül be; az $x_2$ még rontott is az átlagbecsléshez képest. A következő lépésben az $x_1$ mellé felvehető változókat vizsgáljuk.
]

*A kiválasztás is a tanulás része.* Először elkülönítjük a tanító-, a validációs és a tesztadatot. A változólistát, az átlagokat és a transzformáció paramétereit csak a tanítóadatból tanuljuk; keresztvalidációban minden fold saját tanítórészén újra elvégezzük ezeket, és az értékelő adaton a megtanult szabályt alkalmazzuk. A teljes adathalmazon előre végzett jellemzőválasztás adatszivárgás.

== Főkomponens-analízis (PCA)

Lineáris irányokat keresünk, amelyekre vetítve kevés koordinátával jól leírható az adat. Egy dimenziónál egy egyenesre vetítünk merőlegesen, és a vetített pontból visszaállítható közelítést kapunk. Jó irányban a vetített koordináták varianciája nagy, a rekonstrukciós hiba pedig kicsi; a két cél ekvivalens.

*Jelölések.* $n$ a rekordok, $p$ az attribútumok, $k <= p$ a megtartott komponensek száma. $x_i, mu in RR^p$ az adatpont és a mintaátlag, $u_j in RR^p$ egységhosszú főirány, $z_i in RR^k$ az adatpont új koordinátái, $S$ a mintakovariancia-mátrix ($n - 1$ nevezővel).

#definicio(name: [Egy koordináta és rekonstrukciója])[
  A központosított pont $tilde(x) = x - mu$, az irány $||u|| = 1$. Az új koordináta (_score_) $z = u^T tilde(x)$, vagyis az átlagtól mért előjeles távolság az új tengelyen. A _rekonstrukció_ $hat(x) = mu + z u$.
]
A modell a közös $mu$-t és $u$-t egyszer tárolja, pontonként csak a $z$ számot. A rekonstruált pont ismét $p$ dimenziós, de egy egyenesen fekszik.

*A cél: nagy variancia a vetületben.* Központosítás után a $z_i$ átlaga 0, és
$ "Var"(z) = 1/(n-1) sum_(i=1)^n (u^T tilde(x)_i)^2 = u^T (1/(n-1) sum_i tilde(x)_i tilde(x)_i^T) u = u^T S u, quad u_1 in arg max_(||u|| = 1) u^T S u. $

#tetel(name: [A főirány sajátvektor])[
  $max_(||u|| = 1) u^T S u = lambda_1$, $S$ legnagyobb sajátértéke, és a maximumot a hozzá tartozó egységhosszú sajátvektor adja. Ha $S u = lambda u$, $||u|| = 1$, akkor a score varianciája pontosan $lambda$.
]
#biz[
  $S$ szimmetrikus pozitív szemidefinit, ezért van $v_1, dots, v_p$ ortonormált sajátbázisa, $lambda_1 >= dots >= lambda_p >= 0$ sajátértékekkel. Egy egységvektort $u = sum_j c_j v_j$ alakba írva ($sum_j c_j^2 = 1$) $u^T S u = sum_j lambda_j c_j^2 <= lambda_1 sum_j c_j^2 = lambda_1$, egyenlőséggel $u = v_1$-re. Ha $S u = lambda u$, akkor $u^T S u = lambda u^T u = lambda$. Lagrange-módszerrel ugyanez: $u^T S u - lambda(u^T u - 1)$ gradiense $2 S u - 2 lambda u = 0$, tehát a stacionárius pontok éppen a sajátvektorok.
]
*További főirányok.* A második főirány az elsőre merőleges egységirányok közül a legnagyobb varianciájú, $u_2 = v_2$, és így tovább. A főkomponensek, vagyis az új koordináták mintakovarianciája nulla, mert $u_j^T S u_l = lambda_l u_j^T u_l = 0$ ($j != l$). Ettől még nem feltétlenül függetlenek.

#definicio(name: [Több főkomponens])[
  Legyen $U_k = [u_1, dots, u_k] in RR^(p times k)$ ortonormált oszlopokkal. Ekkor $z_i = U_k^T (x_i - mu) in RR^k$ és $hat(x)_i = mu + U_k z_i in RR^p$.
]

#allitas(name: [miért ugyanaz a két cél?])[
  Ortogonális vetítésnél minden pontra $||x_i - mu||^2 = ||hat(x)_i - mu||^2 + ||x_i - hat(x)_i||^2$, így
  $ "TSS" = sum_i ||hat(x)_i - mu||^2 + "SSE". $
]
#biz[
  $x_i - mu = (hat(x)_i - mu) + (x_i - hat(x)_i)$, ahol az első tag a megtartott altérben van, a második, a vetítés hibája, arra merőleges. Az állítás a Pitagorasz-tétel.
]
A teljes szóródás ($"TSS"$) rögzített, ezért a megtartott rész maximalizálása ugyanaz, mint a rekonstrukciós hiba minimalizálása.

#definicio(name: [Megmagyarázott variancia])[
  A sajátértékeket csökkenő sorrendbe rendezve
  $ R_k = (sum_(j=1)^k lambda_j)/(sum_(j=1)^p lambda_j), quad (sum_i ||x_i - hat(x)_i||^2)/(sum_i ||x_i - mu||^2) = 1 - R_k. $
]
A teljes mintavariancia $"tr" S = sum_j lambda_j$, amelyből az első $k$ komponens $sum_(j <= k) lambda_j$-t őriz meg; a relatív rekonstrukciós hiba a maradék.

*A komponensszám.* Ha például a sajátértékek 6, 3 és 1 (összegük 10), $k = 1$ mellett 60%, $k = 2$ mellett 90%, $k = 3$ mellett 100% a megőrzött arány. Legalább 90%-hoz $k = 2$, legalább 95%-hoz mindhárom komponens kell. Gyakori szabály a megőrzött arány küszöbe, a sajátértékek könyöke (scree plot), predikciós feladatnál pedig a komponensszám keresztvalidációval való választása.

*Központosítás és standardizálás.* A skálázás megváltoztathatja a főirányokat: egy méterben és egy milliméterben mért változó eltérő súlyt kapna, mert a milliméteres varianciája $10^6$-szoros, és uralná az első főirányt. Standardizálás után a PCA a korrelációs mátrixon dolgozik. El kell tehát dönteni, hogy azonos súlyú változókat akarunk-e, vagy a nagyobb fizikai varianciát tartjuk fontosabbnak.

*Ranghiány.* Ha egy attribútum mások pontos lineáris kombinációja, nincs új irányú variancia, és van 0 sajátérték; az ahhoz tartozó irányban minden tanítópont score-ja 0. $n$ központosított pontnak legfeljebb $n - 1$ független változási iránya van.

*Számítás SVD-vel.* Az $X_c$ centralizált adatmátrixra $S = X_c^T X_c \/ (n - 1)$. Ha $X_c = L D V^T$ a szinguláris felbontás, akkor $S = V D^2/(n-1) V^T$, tehát $V$ oszlopai a főirányok, $lambda_j = d_j^2 \/ (n-1)$, és a nagy sajátértékekhez a nagy szinguláris értékek tartoznak. Az SVD numerikusan stabilabb, mint $S$ explicit kiszámítása.

#feladat[
  Négy pont, két azonos egységű mérés: $A = (2,2)$, $B = (3,1)$, $C = (5,5)$, $D = (6,4)$. Számold ki a főirányt, az új koordinátákat, a visszaállítást és a rekonstrukciós hibát egyetlen komponenssel!
]
#megoldas[
  *1. Központosítás.* $mu = (4, 3)$, a központosított pontok $A: (-2,-1)$, $B: (-1,-2)$, $C: (1, 2)$, $D: (2, 1)$.

  *2. Kovariancia.* $sum tilde(x)_1^2 = 4 + 1 + 1 + 4 = 10$, $sum tilde(x)_2^2 = 10$ és $sum tilde(x)_1 tilde(x)_2 = 2 + 2 + 2 + 2 = 8$. $n - 1 = 3$-mal osztva
  $ S = 1/3 mat(10, 8; 8, 10). $
  A teljes variancia $"tr" S = 20/3$.

  *3. Sajátpárok.* A szimmetrikus $mat(a, b; b, a)$ alakú mátrix sajátvektorai $(1,1)$ és $(1,-1)$, vagyis az együttmozgás és az ellentétes változás iránya, sajátértékei $a + b$ és $a - b$. Így $lambda_1 = 18/3 = 6$ és $lambda_2 = 2/3$, az egységvektorok $u_1 = (1,1) \/ sqrt(2)$ és $u_2 = (1,-1) \/ sqrt(2)$. Vetítéssel ellenőrizve $u_1$ irányban a score-ok $-3/sqrt(2), -3/sqrt(2), 3/sqrt(2), 3/sqrt(2)$, varianciájuk $(4 dot 9\/2) \/ 3 = 6$; $u_2$ irányban a score-ok $plus.minus 1/sqrt(2)$, varianciájuk $2/3$.

  *4. Új koordináták.* $z_1 = (tilde(x)_1 + tilde(x)_2)/sqrt(2)$ és $z_2 = (tilde(x)_1 - tilde(x)_2)/sqrt(2)$, így
  $A: (-3/sqrt(2), -1/sqrt(2))$, $B: (-3/sqrt(2), 1/sqrt(2))$, $C: (3/sqrt(2), -1/sqrt(2))$, $D: (3/sqrt(2), 1/sqrt(2))$. Mindkét koordinátával az eredeti pontok pontosan visszaállíthatók, mert csak forgattunk. Az információvesztés a koordináta elhagyásakor történik: $A$ és $B$ $z_1$-e azonos, csak $z_2$ különbözteti meg őket.

  *5. Visszaállítás egy számból.* $hat(x) = mu + z_1 u_1$; $A$-ra $(4,3) - 3/sqrt(2) dot 1/sqrt(2) (1,1) = (4,3) - (1.5, 1.5) = (2.5, 1.5)$. Ugyanígy $hat(B) = (2.5, 1.5)$ és $hat(C) = hat(D) = (5.5, 4.5)$. A négy különböző pontból tehát két különböző rekonstrukció lett (#fref(<fig-pca>) ábra).

  *6. Hiba.* Minden pontnál mindkét koordináta hibája $plus.minus 0.5$, a négyzetes hiba pontonként $0.5$, összesen 2. Az átlag körüli teljes négyzetösszeg 20, tehát a szóródás 10%-a veszett el. A sajátértékekből ugyanez: $1 - R_1 = 1 - 6/(20/3) = 0.1$. A hiba a merőleges vetítés hibája, nem a célváltozó irányában mért eltérés, mint a regresszióban.
]

#abra(plot("t12-pca"))[A négypontos példa. A kék egyenes az első főirány, a körök a pontok rekonstrukciói; a piros szakaszok a rekonstrukciós hibák, merőlegesek a főirányra.] <fig-pca>

*Új adatpont.* Új pont transzformálásakor a _tanult_ átlagot és főirányt használjuk. $x_"új" = (7, 5)$-re $z = u_1^T (x_"új" - mu) = (3 + 2)/sqrt(2) = 5/sqrt(2)$ és $hat(x) = (4,3) + 5/2 (1,1) = (6.5, 5.5)$.

*Tanulóalgoritmus a PCA után.* A PCA az $X$-ből tanulja az átlagot és a főirányokat, $y$ nélkül. A pontokat $z$-koordinátákra alakítjuk, és a prediktív modellt a $(z, y)$ párokon tanítjuk; új rekordnál ugyanezt a transzformációt alkalmazzuk, majd a modellt. A komponensszámot és a modell beállításait együtt, keresztvalidációval választhatjuk.

*A kis variancia is hordozhatja a címkét.* Ha a fenti négy pontból $A$ és $C$ az egyik, $B$ és $D$ a másik osztályba tartozik, a címkét éppen az eldobott $z_2$ hordozza, és csak $z_1$ megtartása összemossa az osztályokat. A 90% megmagyarázott variancia tehát nem 90% megtartott prediktív információ.

#table(
  columns: 3,
  [], [*PCA*], [*Lineáris regresszió*],
  [feladat], [az összes változó közös közelítése], [egy kijelölt célváltozó becslése],
  [hiba], [merőleges vetítési távolság], [a célváltozó irányában mért eltérés],
  [címke], [nem kell], [kell a célérték],
)

*Korlátok.* A PCA a nagy eltéréseket négyzetesen bünteti, ezért a kiugró pontok elfordíthatják a főirányokat. Lineáris alteret keres, így görbült szerkezetet kevés komponenssel nehezen ír le. Az előjelek önkényesek: $u$ és $-u$ ugyanazt a tengelyt jelöli, a score előjele megfordul, a rekonstrukció viszont változatlan, mert $(-z)(-u) = z u$. A tanult főirányok új adaton addig használhatók, amíg a mérési rendszer és az eloszlás elég hasonló.

#feladat[
  Egy központosított adathalmaz sajátértékei 8, 1, 1. Hány komponens kell legalább 90% varianciához? Mekkora a relatív rekonstrukciós hiba egy komponensnél? Egy modell egyetlen főirányt tart meg: $u = (0, 1)$, a tanítóátlag $mu = (2, 3)$, az új pont $x = (5, 7)$. Mennyi $z$ és $hat(x)$? Mi történik, ha $u$ előjelét megfordítjuk?
]
#megoldas[
  Az összvariancia 10, $R_1 = 80%$ és $R_2 = 90%$, tehát két komponens kell. Egy komponensnél a relatív hiba $1 - 8/10 = 20%$.
  $z = u^T (x - mu) = (0,1) dot (3, 4) = 4$ és $hat(x) = (2,3) + 4 (0,1) = (2, 7)$. A hiba $||(3, 0)||^2 = 9$, vagyis az elhagyott első koordináta teljes eltérése.
  $u -> -u$ esetén $z -> -4$, de $hat(x) = mu + (-4)(-u) = (2, 7)$ változatlan.
]

== Független komponens elemzés (ICA), csak az alapötlet

*Koktélparti-probléma.* Több beszélő hangja egyszerre jut el több mikrofonhoz, és minden mikrofon a források eltérő keverékét rögzíti. A modell $x(t) = A s(t)$, ahol $s$ a független forrásjelek, $A$ az ismeretlen keverési mátrix, $x$ a mért jelek. Ha $A$ ismert és invertálható, $s = A^(-1) x$; például $A = mat(2,1;1,1)$ és $x = (5,3)$ esetén $W = A^(-1) = mat(1,-1;-1,2)$, így $s = (2, 1)$. Az ICA-ban azonban $A$ és $s$ is ismeretlen, csak sok időpontban mért $x$ adott. Olyan $W$-t keresünk, amelyre $y = W x$ komponensei _statisztikailag függetlenek_. Ehhez a kimenetek együttes eloszlását kell vizsgálni, egy időpont nem elég.

*A nulla korreláció nem elég.* Legyen $(X_1, X_2)$ a $(2,0), (0,2), (0,-2), (-2,0)$ értékek egyike, mindegyik $1/4$ eséllyel. Mindkét átlag 0, és mindenhol $X_1 X_2 = 0$, így a kovariancia 0. Mégis függők: $X_2$ csak $1/2$ eséllyel 0, de ha $X_1 = 2$, akkor biztosan 0. Vizsgáljunk két jelölt szétválasztást. $W_1 = I$ mellett a függés megmarad. $W_2$ esetén $y_1 = (x_1 + x_2)/2$ és $y_2 = (x_1 - x_2)/2$, a négy kimenet $(1,1), (1,-1), (-1,1), (-1,-1)$, mindegyik $1/4$ eséllyel, így $PP(Y_1 = a, Y_2 = b) = 1/4 = 1/2 dot 1/2$, tehát a komponensek függetlenek. A PCA itt nem tud választani, mert minden egységirány varianciája 2, a kovariancia gömbszimmetrikus; az ICA az eloszlás további tulajdonságait is használja.

*Az algoritmus vázlata.* Először központosítunk, majd fehérítünk: a csatornákat korrelálatlanná és egységnyi varianciájúvá alakítjuk, de ettől még függhetnek. Ezután a szétválasztó $W$-t numerikusan keressük egy függetlenséget mérő vagy közelítő cél szerint, például a nem-normalitás maximalizálásával.

*Feltételek és bizonytalanság.* Független források, megfelelő rangú keverés és legfeljebb egy Gauss-eloszlású forrás kell. Az ICA a komponensek sorrendjét, előjelét és skáláját nem azonosítja: $(Y_2, -Y_1)$ ugyanolyan jó megoldás. Dimenziócsökkentést akkor kapunk, ha kevesebb komponenst tartunk meg.

#table(
  columns: 3,
  [], [*PCA*], [*ICA*],
  [cél], [nagy megőrzött variancia], [a komponensek függetlensége],
  [mire támaszkodik?], [a kovarianciamátrixra], [az eloszlás további tulajdonságaira is],
  [komponensek], [ortogonálisak, korrelálatlanok], [függetlenek, nem feltétlenül ortogonálisak],
)

== Autoencoder

#definicio(name: [Autoencoder])[
  Az _autoencoder_ olyan neurális háló, amelynek $g_phi$ _encodere_ az $x$ bemenetet egy szűk középső rétegben kis dimenziós $z = g_phi (x)$ kóddá alakítja, $f_theta$ _decodere_ pedig a kódból rekonstruál: $hat(x) = f_theta (g_phi (x))$. A tanítás a rekonstrukciós hibán történik, például $sum_i ||x_i - f_theta (g_phi (x_i))||^2$-en, vagyis a célérték maga a bemenet.
]
A kód a rekonstruáláshoz hasznos mintázatokat tárolja; egy kép sok pixelét például néhány $z$ koordináta írja le. A kód koordinátáinak jelentése általában nem egy-egy eredeti attribútum. A túl nagy kapacitás az adat bemagolását is lehetővé teszi, ezért a rekonstrukciót új rekordokon is mérjük.

*Kapcsolat a PCA-val.* Központosított adaton, lineáris encoderrel és decoderrel, négyzetes hibával és $k$ dimenziós kóddal az optimális rekonstrukció a PCA főalterére vetít. A súlyok ettől nem feltétlenül a PCA sajátvektorai, mert ugyanaz az altér több bázissal is leírható. Nemlineáris aktivációkkal a háló görbült szerkezetet is leképezhet (nemlineáris PCA), ennek ára azonban több tanítási döntés és nagyobb általánosítási kockázat.

== Kitekintés: LDA, t-SNE, UMAP

- *LDA* (lineáris diszkriminancia-analízis). Címkézett adaton olyan vetítési irányokat keres, amelyek az osztályok közötti eltérést növelik az osztályokon belüli szóródáshoz képest; $C$ osztálynál legfeljebb $C - 1$ irányt. A PCA eldobhatja a kis varianciájú, de osztályozásra hasznos irányt, az LDA viszont a címkékhez igazodik.
- *t-SNE.* A nagy dimenziós pontok szomszédsági hasonlóságait próbálja síkon megjeleníteni, és a lokális közelség fontosabb számára, mint a távoli csoportok pontos távolsága. A perplexity a figyelembe vett környezet méretét befolyásolja, és más beállítás más képet ad. A jól elkülönülő szigetek nem bizonyítják valódi klaszterek létezését.
- *UMAP.* Szomszédsági gráfból készít kis dimenziós beágyazást; $n\_"neighbors"$ a környezet méretét, $"min_dist"$ a pontok tömörülését szabályozza.

#table(
  columns: 3,
  [*Módszer*], [*Fő szempont*], [*Külső címke kell?*],
  [PCA], [variancia, lineáris rekonstrukció], [nem],
  [ICA], [független forráskomponensek], [nem],
  [autoencoder], [tanult (nemlineáris) rekonstrukció], [nem],
  [LDA], [osztályok szétválasztása], [igen],
  [t-SNE, UMAP], [szomszédsági szerkezet megjelenítése], [nem],
)
A módszert az választja ki, hogy melyik tulajdonságot akarjuk megőrizni.

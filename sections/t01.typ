#import "../macros.typ": *

= Adattudományi bevezető

#vazlat[
  (1) Mi az adattudomány, mely tudományterületekre épül, és hogyan viszonyul a statisztikához, az adatbányászathoz és a gépi tanuláshoz. (2) Big data és a „V”-k. (3) Rövid történet Tukeytól a nagy nyelvi modellekig. (4) Alkalmazások és alapkérdéstípusok (leírás, előrejelzés, interpretálás, döntés, oksági kérdés). (5) Adathalmaz, rekord, attribútum; az attribútumtípusok két felosztása. (6) Adathibák és kezelésük. (7) A gépi tanulás alapfeladata regresszióra és osztályozásra; felügyelt és felügyelet nélküli tanulás; paraméteres és nemparaméteres modellek. (8) A CRISP-DM fázisai. (9) A sikeres projekt feltételei a churn-esettanulmányon bemutatva.
]

== Mi az adattudomány?

Az adattudomány valós kérdéseket vizsgál adatok segítségével: _leír_, _előre jelez_, _interpretál_ és _döntést támogat_. Egységesen elfogadott definíciója nincs. Multidiszciplináris terület, amelyhez a vizsgált szakterület (domain) ismerete, matematika, statisztika, algoritmuselmélet és programozás egyaránt kell. A diák Venn-diagramja ezt három kör metszeteként ábrázolja: informatika (CS/IT), statisztika és matematika, valamint szakterületi és üzleti tudás. A cél újszerű, nem triviális és hasznos összefüggések keresése (nagy) adatokban.

A munkafolyamat láncként írható le:
$ "Kérdés" -> "Adat" -> "Elemzés" -> "Modell" -> "Értékelés" -> "Interpretálás" -> "Következtetés". $
A kérdés típusa határozza meg, milyen eszköz kell a megválaszolásához. A hallgatói lemorzsolódás példáján:

#table(
  columns: (auto, 1fr),
  [*Kérdéstípus*], [*Példa*],
  [Leírás], [Milyen a felvételi pontszámok eloszlása a lemorzsolódó és a diplomát szerző hallgatók között?],
  [Előrejelzés], [Melyik hallgató fog lemorzsolódni?],
  [Interpretálás], [Miért mondja a modell, hogy az adott hallgató le fog morzsolódni?],
  [Döntés], [Mit tegyünk a veszélyeztetett hallgatókkal?],
  [Oksági kérdés], [Csökkenti-e a lemorzsolódást a felzárkóztató kurzus?],
)

A diák példái a feladattípusokat illusztrálják: a Netflix-verseny hiányzó értékeléseket becsült (ajánlórendszer), a csalásfelismerés anomáliadetektálás, az ImageNet-képfelismerés mély tanulással végzett osztályozás, az AlphaFold fehérjeszerkezetet jelez előre, az AlphaEvolve MI-t alkalmaz a matematikában, a ChatGPT pedig szöveget prediktáló nyelvi modell.

=== Kapcsolódó fogalmak

- *Adatbányászat* (data mining). Összefüggések kinyerése nagy adatbázisokból; az adattudomány régebbi, szűkebb elnevezése.
- *Statisztika.* Az adattudomány módszertani alapja. A szemléletbeli különbség az, hogy a statisztikus jellemzően _előre megfogalmazott hipotézist_ tesztel, az adattudós pedig _hipotéziseket keres_. A statisztikus azt kérdezi, van-e szignifikáns kapcsolat egy adott DNS-részszekvencia és egy betegség között; az adattudós azt, mely részszekvenciák mely betegségek esélyét növelik. Hasonlóan: a statisztikus azt vizsgálja, szignifikáns-e a dohányzási arány különbsége a férfiak és a nők között, az adattudós azt keresi, mely csoportok jellemzően dohányoznak.
- *Gépi tanulás.* Olyan algoritmusok fejlesztése és vizsgálata, amelyek adatokból tanulnak és előrejelzést adnak. A fogalmak egymásba ágyazódnak: mesterséges intelligencia $supset$ gépi tanulás $supset$ mély tanulás (többrétegű neurális hálók) $supset$ generatív MI.
- *Rokon elnevezések.* Adatelemzés (data analytics), adatmérnökség (data engineering), tudáskinyerés (knowledge discovery), üzleti intelligencia, prediktív analitika, big data.

*Munkafolyamat és szerepek.* A munkafolyamat lépései az adatgyűjtés, az adattisztítás, a felderítő elemzés, a modellépítés és a telepítés (deployment). Ezeken a szerepek átfedéssel osztoznak. Az adatmérnök (data engineer) inkább a gyűjtésen és a tisztításon, az elemző (data analyst) a tisztításon és a felderítő elemzésen, az ML-mérnök a modellépítésen és a telepítésen dolgozik, az adattudós pedig a teljes láncon. A határok nem élesek, cégenként és projektenként változnak.

=== Mi nem (feltétlenül) adattudomány?

Az adatok puszta feldolgozása vagy leíró összegzése, például népszámlálási adatok táblázatba foglalása, önmagában még nem adattudomány.

*Korreláció és okság.* Az adatbányászat _összefüggéseket_ (korrelációt) keres, a korreláció azonban nem jelent oksági kapcsolatot. A testmagasság és a hajhossz erősen negatívan korrelál, mert mindkettő a nemtől függ. A fagylalteladás és a vízbefulladások száma pozitívan korrelál, mert mindkettő a nyárral nő. A tűzoltók száma és a kár nagysága pozitívan korrelál, mert mindkettőt a tűz nagysága határozza meg. Oksági kérdés megválaszolásához randomizált kísérlet, kontrollcsoport vagy ökonometriai módszer kell.

*Látszólagos korreláció* (spurious correlation). Ha elég sok változópárt vizsgálunk, néhány pusztán véletlenül erősen korrelál. A Nicolas Cage-filmek évenkénti száma például együtt mozgott a medencébe fulladások számával. Az ilyen összefüggések nem általánosíthatók.

*Rhine kísérlete.* Ugyanezt a többszörös tesztelési hibát mutatja J. B. Rhine 1950-es évekbeli kísérlete az érzékszerveken kívüli észlelésről (ESP): a résztvevőknek 10 lefordított kártya színét (piros vagy fekete) kellett megtippelniük. Nagyjából minden ezredik résztvevő mind a tízet eltalálta, és Rhine ezeket „látnoknak” nyilvánította. Pontosan ennyi találat várható véletlenül is, mert $2^(-10) approx 1\/1000$. Újratesztelve a „látnokok” átlagos eredményt értek el, amiből Rhine azt a következtetést vonta le, hogy a látnokká nyilvánítás elvette a képességüket. A helyes magyarázat az, hogy sok véletlenszerűen tippelő ember közül néhányan pusztán szerencséből szélsőségesen jól teljesítenek. A sok kipróbált hipotézis közül kiválasztott legjobb eredményt ezért új adaton kell ellenőrizni.

== Big data

„Big data az, amikor az adat mérete maga is a probléma része” (Loukides). Nincs rögzített mérethatár: akkor beszélünk big datáról, amikor a hagyományos adatfeldolgozó módszerek alkalmatlanná válnak. Ilyenkor elosztott rendszereket és párhuzamosítást használunk (Hadoop, MapReduce).

Doug Laney 3V-definíciója két további V-vel kiegészítve:
- *Volume* (mennyiség). Az adat mérete; a diák ábráján MB-tól GB-on és TB-on át PB-ig.
- *Velocity* (sebesség). Az adat keletkezésének és feldolgozásának üteme: kötegelt, periodikus, közel valós idejű vagy valós idejű.
- *Variety* (változatosság). Strukturált és strukturálatlan adattípusok: táblázat, adatbázis, fénykép, web, hang, közösségi média, mobil, strukturálatlan szöveg.
- *Variability* (változékonyság). Időbeli inkonzisztencia és periodikus csúcsok.
- *Veracity* (megbízhatóság). Változó adatminőség, amely rontja az eredmények megbízhatóságát.

== Rövid történet

- *1962, John Tukey.* A _The Future of Data Analysis_ című írásában korát megelőzve új, adatelemzéssel foglalkozó tudományág létrejöttét jósolta.
- *1980–90-es évek.* A tárolókapacitás gyorsan nőtt és olcsóbb lett, a Moore-törvényhez hasonló ütemben, így hatalmas adatmennyiségek halmozódtak fel („adattemetők”). Az információ kinyeréséhez új algoritmusok születtek, kezdetben elméleti háttér nélküli heurisztikák.
- *Az ezredfordulótól.* A terület egyre kutatottabb lett, és elméleti alátámasztást kapott.
- *Napjainkban.* A nagy nyelvi modellek terjedése jellemzi: generatív MI, multimodalitás, RAG (válaszadás saját dokumentumokból), MI-ügynökök, MLOps.

„We are drowning in information, but starving for knowledge” (Naisbitt, 1982). A tudomány paradigmái egymás után: empirikus, elméleti, számítógépes (szimulációs), majd adatvezérelt.

== Alkalmazások

- *Üzleti.* Távközlés (optimális árazás, elvándorlás előrejelzése), kereskedelem (up-selling, cross-selling, vásárlói kosarak), bankok (hitelbírálat, csalásdetektálás), tőzsde, közösségi média.
- *Tudományos.* Részecskefizika, gyógyszertervezés, csillagászat (képek automatikus osztályozása), orvostudomány (diagnosztika, monitorozás), agykutatás, géntérképezés.
- *Politikai.* Választási előrejelzés (Nate Silver), célzott kampányok (Cambridge Analytica).

== Adathalmazok és attribútumok

#definicio(name: [Adathalmaz])[
  Adathalmaz minden, ami információt hordoz, és amiből összefüggéseket akarunk kinyerni. Leggyakrabban táblázatként (data frame) kezeljük: a _sorok_ (rekord, objektum, adatpont, példány, megfigyelés) az egyes megfigyelések, az _oszlopok_ (attribútum, tulajdonság, feature, dimenzió) a rekordok jellemzői. Egy rekordot a sorában álló attribútumértékek írnak le. Más szerkezetű adatot (szöveget, képet, gráfot) is igyekszünk ilyen alakra hozni.
]

Felügyelt tanulásnál van egy kitüntetett attribútum, a _célváltozó_ (target, címke vagy label, osztályváltozó, kimenet). Regressziónál a többi változót _magyarázó_ (független), a célváltozót _magyarázott_ (függő) változónak is nevezzük.

=== Az attribútumok típusai

*Első felosztás: értékkészlet szerint.*
- *Folytonos.* A modellben egy valós intervallum bármely értékét felveheti (hőmérséklet, magasság, testsúly). A rögzített mérés ettől még véges pontosságú.
- *Diszkrét.* Az értékkészlet véges vagy megszámlálhatóan végtelen (darabszám, irányítószám, kategória).
- *Bináris.* Két lehetséges érték, gyakran 0/1 kódolással. A kódolástól a kategória nem válik mennyiséggé. Sok 0 esetén ritka adatmátrix keletkezik, például a dokumentum–szó mátrix.

*Második felosztás: mérési skála szerint.* Mindegyik típus örökli az előző tulajdonságait.
- *Kategorikus (nominális).* Csak az egyezés és a különbözőség értelmes (nem, családi állapot, lakhely). Gyakoriságot és móduszt számolhatunk.
- *Ordinális.* Az értékek sorba rendezhetők, de a különbségeknek nincs mennyiségi jelentése (stádium, rendfokozat, osztályzat). A medián, a percentilisek és a rangkorreláció értelmes, az átlag nem.
- *Intervallum.* A különbség is értelmes, de a nullpont önkényes (°C, °F, IQ). Az átlag, a különbség, a szórás és a korreláció értelmes, a hányados nem: 20 °C nem „kétszer olyan meleg”, mint 10 °C.
- *Arány (skála).* Abszolút nullpont is van (K, testsúly, magasság, darabszám). Minden számművelet értelmes, a hányados is.

#table(
  columns: (1fr, auto, auto, auto, auto),
  [*Mit szabad kiszámolni?*], [*Nominális*], [*Ordinális*], [*Intervallum*], [*Arány*],
  [gyakorisági eloszlás], [igen], [igen], [igen], [igen],
  [medián, percentilisek], [nem], [igen], [igen], [igen],
  [összeadás, kivonás], [nem], [nem], [igen], [igen],
  [átlag, szórás], [nem], [nem], [igen], [igen],
  [hányados, relatív szórás], [nem], [nem], [nem], [igen],
)

*A típus eldöntése.* A két felosztás független, ezért külön kérdéssel döntjük el. Az értékkészletnél azt kérdezzük, hogy elvben bármely valós értéket felvehet-e az attribútum (folytonos), vagy csak elkülönült értékeket (diszkrét, két érték esetén bináris). A skálát három egymást követő kérdés dönti el. Ha nincs értelmes sorrend, az attribútum nominális. Ha van sorrend, de a különbség nem értelmes (nem egyforma az 1→2 és a 4→5 „lépés”), ordinális. Ha a különbség értelmes, de nincs valódi, nem önkényes nulla, amelyhez képest a hányados értelmes, intervallumskálájú; ha van ilyen nulla, arányskálájú.

#feladat[
  Döntsd el a következő attribútumok típusát mindkét felosztás szerint! a) tengerszint feletti magasság; b) férőhelyek száma egy szállodában; c) katonai rangok; d) a K épület aulájának középpontjától vett távolság; e) könyvek ISBN-száma; f) szögek fokban (0 és 360 között); g) átlátszóság (átlátszó, áttetsző, átlátszatlan); h) osztályzatok (1–5); i) érmek (bronz, ezüst, arany); j) nem; k) kor években mérve; l) pH-érték.
]
#megoldas[
  #table(
    columns: (auto, auto, auto, 1fr),
    [], [*Értékkészlet*], [*Skála*], [*Indoklás*],
    [a)], [folytonos], [intervallum], [a tengerszint önkényesen választott nullpont, negatív érték is van; arányskálának is szokták venni, ha a tengerszintet természetes nullának tekintjük],
    [b)], [diszkrét], [arány], [darabszám, 0 valódi nulla],
    [c)], [diszkrét], [ordinális], [sorrend van, a „távolságok” nem összemérhetők],
    [d)], [folytonos], [arány], [távolság, 0 valódi nulla],
    [e)], [diszkrét], [nominális], [azonosító; a számjegyekkel végzett művelet értelmetlen],
    [f)], [folytonos], [arány], [a 0° valódi kezdőpont (szögnagyság), a 90° kétszer akkora, mint a 45°],
    [g)], [diszkrét], [ordinális], [három, sorba rendezhető fokozat],
    [h)], [diszkrét], [ordinális], [az 5 és 4 közti különbség nem feltétlenül azonos a 2 és 1 közöttivel],
    [i)], [diszkrét], [ordinális], [bronz < ezüst < arany],
    [j)], [bináris], [nominális], [két kategória, nincs sorrend],
    [k)], [diszkrét (eredendően folytonos, egész évre kerekítve)], [arány], [a 0 év valódi nulla],
    [l)], [folytonos], [intervallum], [logaritmikus skála, a pH 0 nem a „sav hiánya”, a hányados értelmetlen],
  )
  Az a) és f) besorolása vitatható. A vizsgán az indoklás számít, ezért mindig mondjuk meg, milyen nullpontot tekintünk valódinak.
]

== Adathibák

Az értékekben és a sorokban a következő hibák a leggyakoribbak:
- mérési hiba (beragadt szenzor, elírás);
- inkonzisztencia (m és km; nő, férfi, male, female; Budapest és Bp.);
- hiányzó adat;
- duplikátum, amely nem mindig betű szerinti egyezés (ugyanaz a személy „Petőfi út” és „Petőfi utca” címmel);
- nehezen hihető adat (mindenkinek milliós fizetése van);
- outlier (kilógó érték vagy rekord), amely nem feltétlenül hiba;
- formai hiba (nincs fejléc, hiányzik egy idézőjel).

*Kezelésük.* A hiba fajtája szabja meg, mit teszünk.
- *Mérési hiba.* Ha az oka azonosítható, javítjuk; ha nem, a bizonytalanságot is figyelembe vesszük.
- *Hiányzó érték.* Először az _okát_ vizsgáljuk: véletlenszerűen hiányzik-e, vagy a hiány maga is információ. Ezután elhagyhatjuk a rekordot, bevezethetünk külön „hiányzik” kategóriát, vagy becsülhetjük (imputálhatjuk) az értéket átlaggal, mediánnal vagy modellel. Az imputálás az eloszlást és az összefüggéseket is torzíthatja.
- *Duplikátum.* El kell dönteni, valódi ismétlődésről vagy két külön megfigyelésről van-e szó.
- *Kiugró érték.* Lehet hiba, valódi szélsőség vagy éppen a keresett anomália, ezért automatikusan törölni veszélyes.

#megjegyzes[Az imputálás és a skálázás tanulható beállításait (átlag, medián, minimum, maximum) csak a tanítóhalmazból számoljuk, különben adatszivárgás lép fel (4. tétel).]

== A gépi tanulás alapfeladatai

#definicio(name: [Felügyelt és felügyelet nélküli tanulás])[
  _Felügyelt_ tanulásnál a tanítóhalmazban ismert a címke, és a cél az attribútumokból megjósolni a címkét ott, ahol az nem ismert (regresszió, osztályozás). _Felügyelet nélküli_ tanulásnál egyik rekordnak sincs ismert címkéje; a cél hasznos címkék vagy szerkezet hozzárendelése, gyakran az adat jobb megértése vagy ábrázolása céljából (klaszterezés, dimenziócsökkentés).
]
A diák áttekintő térképén a harmadik ág a _megerősítéses tanulás_ (reinforcement learning). Ebben egy ágens a környezetével kölcsönhatva, jutalmak és büntetések alapján tanul döntési stratégiát, például játékokban vagy robotirányításban. A tárgy ezzel nem foglalkozik részletesen.

*Regresszió és osztályozás.* Regressziónál folytonos célváltozót becslünk (lakásár, mozibevétel, diplomaátlag). Osztályozásnál diszkrét, gyakran bináris célváltozót: megkeressük-e az ügyfelet reklámmal, melyik számjegy van a képen, hitelképes-e az ügyfél, spam-e a levél.

#definicio(name: [Alapfeladat regresszióra])[
  Legyen $X = (X_1, dots, X_p)$ a tulajdonságvektor, $Y$ a célváltozó. Feltesszük, hogy
  $ Y = f(X) + epsilon, $
  ahol $epsilon$ független $X$-től és $EE epsilon = 0$ (véletlen hiba). A cél egy $hat(f)$ becslés, amellyel a predikció $hat(Y) = hat(f)(X)$. _Tanuláskor_ $hat(f)$-et a címkézett tanítóadatokon becsüljük, a tanítóhalmazbeli predikciós hiba minimalizálásával. _Predikciókor_ $hat(f)$-et még nem látott adatra alkalmazzuk.
]
A gyakorlatban $hat(f)$-et gyakran fekete dobozként kezeljük: nem a pontos függvényalak érdekel, hanem az, hogy jó predikciót adjon.

#definicio(name: [Alapfeladat osztályozásra])[
  Legyen $Y in {c_1, dots, c_k}$. A valódi $p(X, Y)$ együttes eloszlás (háttéreloszlás) nem ismert. A cél olyan $f$, amelyre $PP(Y = f(X))$ maximális. Tanuláskor a $p(X,Y)$-ből vett független, azonos eloszlású tanítómintán az osztályozási hibát minimalizálva becsüljük $f$-et.
]

*Paraméteres és nemparaméteres modellek.* Paraméteres modellnél előre rögzített függvényosztályt (lineárisat, polinomiálisat) tételezünk fel, és véges sok paramétert optimalizálunk. Nemparaméteres modellnél nem rögzítünk függvényformát; szokás úgy mondani, hogy a paramétertér végtelen dimenziós. Az ilyen modell kevesebb megszorítás miatt rugalmasabb, de pontos becsléshez több adat kell hozzá, és általában lassabb. Példák: kNN, döntési fa, kernellel használt SVM.

*Általánosító képesség.* A modelltől azt várjuk, hogy ne csak a meglévő adatokon, hanem általában jól jelezzen előre. Ezért az adatot tanító-, validációs és teszthalmazra bontjuk (4. tétel). A tanítóhalmazon illesztünk, a validációs halmazon választunk modellt és hiperparamétert, a teszthalmazon pedig egyszer, a végén értékelünk. A „99%-os a modellem!” kijelentésre az első kérdés mindig az, hogy milyen adaton mérték.

== CRISP-DM

#definicio(name: [CRISP-DM])[
  A CRoss-Industry Standard Process for Data Mining az adatbányászati projektek ipari szabvány folyamatmodellje. Hat fázisa ciklikusan követi egymást, és a fázisok között oda-vissza hatás van: például az adatelőkészítés közben derülhet ki, hogy újra kell gondolni az üzleti kérdést.
]

+ *Business Understanding (üzleti megértés).* Mi a projekt célja és üzleti relevanciája? Mi a kutatási kérdés, és hogyan fordítható le az adattudomány nyelvére?
+ *Data Understanding (adatmegértés).* Milyen adatok állnak rendelkezésre, hogyan szerezhetők megfelelő adatok, és milyen a minőségük? Ide tartozik a felderítő elemzés (2. tétel).
+ *Data Preparation (adatelőkészítés).* Tisztítás, a hiányzó értékek kezelése, transzformációk, változók kiválasztása és származtatása. Az adatmegértés és az adatelőkészítés gyakran a projekt legidőigényesebb része.
+ *Modeling (modellezés).* A megfelelő modell kiválasztása és paraméterezése.
+ *Evaluation (kiértékelés).* Mennyire jó a modell, és elég jó-e az üzleti cél eléréséhez?
+ *Deployment (alkalmazás).* A modell beépítése a rendszerbe, az eredmények kommunikálása, jelentés.

== A sikeres adattudományi projekt feltételei

- *Szakértői tudás.* Pontos kérdésfeltevés és az adatok keletkezésének ismerete.
- *Elegendő, releváns adat.* Az alkalmazás szempontjából fontos esetekből is legyen elég.
- *Használható attribútumok.* Kapcsolódjanak a célhoz, és _a döntés pillanatában rendelkezésre álljanak_.
- *Ellenőrzött adatminőség.* A hibákat, a hiányokat, a duplikátumokat és az időbeli egyezéseket megvizsgáltuk.
- *Mintavétel és lefedettség.* Tudjuk, kikre és mely helyzetekre általánosítunk, és kik maradtak ki.
- *Megvalósítható alkalmazás.* A szervezet tud cselekedni az eredmény alapján.
- *Érdemi hatásmérés.* A beavatkozás eredményét kontrollcsoporttal és a költségekkel együtt értékeljük.
- *Időtáv és követés.* Tudjuk, mikor látszik a hatás, és ellenőrizzük, hogy a megoldás később is működik-e.

Sok sor és sok oszlop önmagában nem garantálja a jó megoldást.

#pelda(name: [Elvándorlás (churn) a távközlésben])[
  2017-től a hűségidő lejártakor díjmentes lett a hálózatfüggetlenítés, és egy szolgáltató az ügyfelek elvándorlásától tart. A CRISP-DM fázisai szerint:
  - *Üzleti megértés.* A piac telített és versengő, ezért a cél az ügyfelek megtartása. Az adatbányászati cél annak becslése, kik, milyen valószínűséggel és mikor hagyják el a szolgáltatót.
  - *Adatmegértés.* Rendelkezésre áll a demográfia, a csomag, az egyéb szolgáltatások, a készülék, a hívásadatok (hívó, hívott, időpont, hossz), az SMS- és az adatforgalom.
  - *Adatelőkészítés.* Kiválasztás, formázás, tisztítás (például elírások javítása).
  - *Modellezés.* Felügyelt bináris osztályozás historikus címkékkel; az osztályeloszlás valószínűleg kiegyensúlyozatlan (9. tétel).
  - *Kiértékelés.* Jól jelez-e előre _későbbi_ adatokon, mihez képest ad előnyt, és miért jelez magas kockázatot? A magyarázat még nem oksági hatás.
  - *Alkalmazás.* Kinek adjunk ajánlatot? A nagy távozási kockázat _nem azonos_ a nagy megtartási többlethatással. Négy ügyféltípust különböztetünk meg. A „nyitott kapu” nem menne el, de elfogadja az ajánlatot, így rá kidobott pénz. Az „alvó oroszlánnak” éppen az ajánlat hívja fel a figyelmét a váltásra, így az ajánlat kárt okoz. A „fagyos víz” gondolkodik a váltáson, és jó ajánlattal megtartható; ez a valódi célcsoport. A „veszett fejsze” már eldöntötte, hogy távozik, és nem tartható meg. A hatást kontrollcsoporttal mérjük.

  A sikerkritériumok ellenőrzéséhez a következőket kérdezzük. Egyeztettük-e az elvándorlás pontos definícióját? Hány távozást látunk a vizsgált időszakban? Minden bemenet ismert-e a jóslás pillanatában? Ellenőriztük-e a naplókat és a rendszerek összekapcsolását? Kik és mely időszakok hiányoznak? Torzítják-e a megfigyeléseket korábbi kampányok? Kit és milyen költséggel érhetünk el?
]

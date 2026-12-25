#import "../macros.typ": *

= Asszociációs szabályok

#vazlat[
  (1) Vásárlási tranzakciók, elem, elemhalmaz, előfordulásszám. (2) Asszociációs szabály; támogatottság, megbízhatóság, lift (és leverage, conviction); értelmezésük, $"supp" <= "conf"$, a confidence csapdája. (3) Szabálykeresés: a brute force költsége (elemhalmazok és szabályok száma), a kétlépcsős megközelítés. (4) Gyakori elemhalmazok: brute force, Apriori-elv (antimonotonitás), Apriori-algoritmus (jelöltképzés, részhalmazteszt, számlálás), kidolgozott példa, költség. (5) Maximális és zárt gyakori elemhalmazok. (6) Szabálygenerálás brute force és Apriori-elven (a confidence monotonitása a jobb oldalban). (7) A mutatók korlátai.
]

== Tranzakciók és elemhalmazok

Az _elem_ egy termék vagy rögzített esemény, például „tej” vagy „A oldal meglátogatása”. A _tranzakció_ együtt kezelt elemek halmaza, például egy pénztári kosár; egy termék egy kosárban legfeljebb egyszer számít, tehát két doboz tej ugyanaz a jelenlét. A kosár, a látogatás vagy az időablak megválasztása meghatározza, mit jelent az együttjárás. Egy kosár, amelyben tej és kenyér van, a ${"tej"}$, a ${"kenyér"}$ és a ${"tej", "kenyér"}$ halmazt is _támogatja_.

A fejezetben a következő futó példát használjuk ($N = 5$):
#align(center, table(
  columns: 2,
  [*TID*], [*Kosár*],
  [1], [kenyér, tej],
  [2], [kenyér, pelenka, sör, tojás],
  [3], [tej, pelenka, sör, kóla],
  [4], [kenyér, tej, pelenka, sör],
  [5], [kenyér, tej, pelenka, kóla],
))

#definicio(name: [Szabály és mutatói])[
  Az _asszociációs szabály_ $X => Y$ alakú, ahol $X$ és $Y$ nemüres, diszjunkt elemhalmazok, a bal és a jobb oldal. $sigma(Z)$ azon kosarak száma, amelyek $Z$ _minden_ elemét tartalmazzák, $N$ az összes kosár száma.
  $ "supp"(Z) = sigma(Z)/N, quad "supp"(X => Y) = sigma(X union Y)/N, quad "conf"(X => Y) = sigma(X union Y)/sigma(X), $
  $ "lift"(X => Y) = "conf"(X => Y)/"supp"(Y) = "supp"(X union Y)/("supp"(X) "supp"(Y)). $
]
- *Támogatottság* (support). Azt méri, hogy az összes kosár mekkora részében vannak együtt az elemek. Szabálynál a két oldal _összes_ eleme kell.
- *Megbízhatóság* (confidence). Azt méri, hogy az $X$-et tartalmazó kosarak közül hányban van $Y$ is. Ez a mintából becsült $hat(PP)(Y | X)$ feltételes valószínűség, nevezője $sigma(X)$, nem $N$, és akkor értelmezett, ha $sigma(X) > 0$.
- *Lift*. Azt méri, hogy $Y$ aránya $X$ mellett hányszorosa az összes kosárban mért aránynak.

#pelda(name: [sör és pelenka])[
  Sör a 2., 3. és 4. kosárban van ($sigma = 3$), pelenka a 2–5.-ben ($sigma = 4$), együtt a 2–4.-ben ($sigma = 3$). Így $"supp"("sör" => "pelenka") = "supp"("pelenka" => "sör") = 3/5 = 60%$. $"conf"("sör" => "pelenka") = 3/3 = 100%$, $"conf"("pelenka" => "sör") = 3/4 = 75%$, vagyis az irány megfordítása a nevezőt változtatja. $"lift" = 1/0.8 = 1.25$ mindkét irányban, mert a lift szimmetrikus.
  $"supp"({"tej", "pelenka"} => "sör") = 2/5$ (3. és 4. kosár), és $"conf" = 2/3$, mert a feltétel három kosárban igaz.
]

*Két külön küszöb.* A minsupp és a minconf küszöböt (például 40%-ot és 80%-ot) külön adjuk meg. Egy _gyakori_ elemhalmaz supportja legalább minsupp; egy megtartott szabály ezenfelül minconf-ot is teljesít. A sör $=>$ pelenka szabály (60%, 100%) megmarad, a pelenka $=>$ sör (60%, 75%) nem.

*$"supp" <= "conf"$.* A számláló közös, $sigma(X union Y)$, a nevező pedig $N$, illetve $sigma(X) <= N$. Egyenlőség akkor áll, ha $X$ minden kosárban szerepel.

#pelda(name: [magas confidence, gyenge szabály])[
  100 vásárlóból 15 tea és kávé együtt, 5 csak teát, 75 csak kávét, 5 egyiket sem vett. $"conf"("tea" => "kávé") = 15/20 = 75%$, ami magasnak tűnik, de összességében $90%$ vesz kávét, tea nélkül pedig $75/80 = 93.75%$. $"lift" = 0.75/0.9 approx 0.833 < 1$, tehát a tea mellett a kávé _ritkább_; ez negatív együttjárás. A jobb oldal alapgyakoriságát ezért mindig ismerni kell.
]

*A lift értelmezése.* Ha a lift $> 1$, $Y$ gyakoribb $X$ mellett, mint összességében; ha $< 1$, ritkább. Ha $= 1$, az együttes arány a két arány szorzata, ami az $X$ és $Y$ előfordulását jelző események _empirikus függetlensége_; véges mintából ez nem bizonyít populációs függetlenséget.

#feladat[
  Az öt kosárból tej 4-ben, kenyér 4-ben, mindkettő 3-ban szerepel. Számold ki a tej $=>$ kenyér support-, confidence- és lift-értékét! A 75%-os confidence alapján a kenyér a tej mellett gyakoribb vagy ritkább az általánosnál?
]
#megoldas[
  $"supp" = 3/5 = 60%$, $"conf" = 3/4 = 75%$ és $"lift" = 0.75/(4/5) = 0.9375 < 1$. A kenyér alaparánya 80%, a tej mellett csak 75%, tehát ritkább; a tej nélküli egyetlen kosár, a 2., kenyeret tartalmaz. A 75% önmagában tehát nem jelent pozitív kapcsolatot.
]

=== További mutatók

#definicio(name: [Leverage és conviction])[
  $ "lev"(X => Y) = "supp"(X union Y) - "supp"(X) "supp"(Y), quad "conv"(X => Y) = (1 - "supp"(Y))/(1 - "conf"(X => Y)). $
]
- *Leverage.* A függetlenség mellett várt együttes aránytól való abszolút eltérés, míg a lift a relatív szorzó. $N dot "lev"$ a várt közös kosárszámhoz képesti többlet vagy hiány. Sörre és pelenkára $0.60 - 0.60 dot 0.80 = 0.12$. A leverage szimmetrikus.
- *Conviction.* $Y$ hiányának teljes adatbázisbeli aránya osztva az $X$-es kosarakban mért hiányaránnyal; a nevező a szabály hibaaránya. A conviction irányított, függetlenségnél 1, 100%-os confidence és $"supp"(Y) < 1$ mellett $+infinity$, mert a mintában nincs ellenpélda.

Sokféle további korrelációs és információelméleti mérőszám van; az „interest” a lift másik neve. Egy szabály értékeléséhez előbb a kérdést kell tisztázni.

== Szabálykeresés: miért nem brute force?

#allitas[
  $d$ termékből $2^d - 1$ nemüres elemhalmaz és $R = 3^d - 2^(d+1) + 1$ szabály képezhető.
]
#biz[
  Egy szabályban minden termék három helyre kerülhet: a bal oldalra, a jobb oldalra vagy egyikre sem, ami $3^d$ lehetőség. Ki kell zárni azokat, ahol a bal oldal üres ($2^d$ eset, minden termék a jobb oldalra kerül vagy sehova), és azokat, ahol a jobb oldal üres ($2^d$ eset). A mindkét oldalon üres esetet kétszer vontuk le, ezért egyszer visszaadjuk: $3^d - 2 dot 2^d + 1$.
]
$d = 6$-ra 63 halmaz és 602 szabály, $d = 10$-re 1023 és 57 002, $d = 20$-ra $approx 10^6$ és $approx 3.5 dot 10^9$ adódik. Minden jelöltnél ráadásul előfordulásokat is kellene számolni.

#definicio(name: [Kétlépcsős megközelítés])[
  1. *Gyakori elemhalmazok keresése.* Megkeressük az összes $Z$-t, amelyre $"supp"(Z) >= "minsupp"$.
  2. *Szabálygenerálás.* Minden gyakori $Z$ elemeit két nemüres oldalra osztjuk ($X => Z without X$), és megtartjuk azokat, amelyekre $"conf" >= "minconf"$.
]
Egy $Z$-ből készített minden szabály supportja $"supp"(Z)$, így a support feltételt elég egyszer, az első lépésben eldönteni. A számítás nehezét az első lépés adja.

== Gyakori elemhalmazok: az Apriori-elv

*Brute force.* Minden jelölt halmazt minden kosárral összevetünk. $M$ jelölt és $N$ kosár esetén ez $N M$ tartalmazásvizsgálat, és egy vizsgálat legfeljebb $w$ elemet jár be, ahol $w$ a kosárméret; összesen $O(N M w)$ lépés, ahol $M = 2^d - 1$. Az Apriori a jelöltek számát, $M$-et csökkenti.

#allitas(name: [antimonotonitás])[
  $Z subset.eq Z'$ esetén $sigma(Z') <= sigma(Z)$.
]
#biz[
  Minden kosár, amely $Z'$ minden elemét tartalmazza, $Z$ minden elemét is tartalmazza. Egy újabb kötelező termék tehát csak kizárhat kosarakat.
]
#tetel(name: [Apriori-elv])[
  Ha egy elemhalmaz gyakori, minden részhalmaza gyakori. Ha egy elemhalmaz nem gyakori, egyik bővítése sem gyakori.
]
Így egy ritka elem vagy pár az összes bővítésével együtt kizárható; a büfés feladat hálóján ez jól látszik (#fref(<fig-lattice>) ábra). A tojás csak a 2. kosárban van ($sigma = 1 < 2$), így egyetlen tojást tartalmazó jelöltet sem kell számolni. A fordított irány _nem_ igaz: gyakori részhalmazokból nem következik a gyakoriság. ${"kenyér", "tej"}$ (3), ${"kenyér", "sör"}$ (2) és ${"tej", "sör"}$ (2) mind gyakori, ${"kenyér", "tej", "sör"}$ viszont csak 1-szer fordul elő. A részhalmazteszt után megmaradt jelöltet tehát még meg kell számolni.

#definicio(name: [Apriori-algoritmus])[
  Jelölje $C_k$ a részhalmazteszt után megmaradt, megszámolandó $k$ elemű jelölteket, $L_k$ a megszámolt, gyakori $k$ elemű halmazokat ($L_k subset.eq C_k$).
  + $C_1$ az összes elem; megszámoljuk őket, és $L_1$ a gyakoriak halmaza.
  + *Jelöltképzés (join).* $L_(k-1)$ két olyan elemét kapcsoljuk össze, amelyeknek rögzített elemsorrendben az első $k-2$ eleme egyezik, az utolsó különbözik.
  + *Előzetes metszés (prune).* Kizárjuk azt a jelöltet, amelynek valamely $(k-1)$ elemű részhalmaza nincs $L_(k-1)$-ben. A maradék $C_k$.
  + *Számlálás.* $C_k$ elemeit megszámoljuk a tranzakciókban; a küszöböt elérők alkotják $L_k$-t.
  + $k <- k + 1$; ha $C_k = emptyset$, megállunk.
]
A join minden lehetséges gyakori $k$ elemű halmazt előállít, mindegyiket pontosan egyszer, mert egy ilyen halmaznak az utolsó elem nélküli, illetve az utolsó előtti elem nélküli $k-1$ elemű részhalmaza is gyakori. Az algoritmus tehát két lépést váltogat: a számlálást és küszöbszűrést (filter), valamint a következő jelöltek képzését (construct).

#feladat[
  Keresd meg az öt kosár összes gyakori elemhalmazát, $"minsupp" = 40%$ (legalább 2 előfordulás)!
]
#megoldas[
  *$k = 1$.* A darabszámok: kenyér 4, tej 4, pelenka 4, sör 3, kóla 2, tojás 1. $L_1$ az első öt elem, a tojás kiesik.

  *$k = 2$.* Az 5 gyakori elemből $binom(5,2) = 10$ pár képezhető, metszés még nem kell. A számlálás eredménye: kenyér–tej 3, kenyér–pelenka 3, kenyér–sör 2, kenyér–kóla 1, tej–pelenka 3, tej–sör 2, tej–kóla 2, pelenka–sör 3, pelenka–kóla 2, sör–kóla 1. A kenyér–kóla és a sör–kóla kiesik, így $|L_2| = 8$.

  *$k = 3$.* A sorrend kenyér, tej, pelenka, sör, kóla, és a join a közös első elem szerint történik. A kenyér-kezdetű párokból (tej, pelenka, sör) ${"ke","te","pe"}$, ${"ke","te","sö"}$ és ${"ke","pe","sö"}$, a tej-kezdetűekből (pelenka, sör, kóla) ${"te","pe","sö"}$, ${"te","pe","kó"}$ és ${"te","sö","kó"}$, a pelenka-kezdetűekből (sör, kóla) ${"pe","sö","kó"}$ keletkezik; ez hét jelölt. A részhalmazteszt kizárja ${"te", "sö", "kó"}$-t és ${"pe", "sö", "kó"}$-t, mert a sör–kóla pár ritka, így $|C_3| = 5$.
  A számlálás: kenyér–tej–pelenka 2 (4., 5.), kenyér–tej–sör 1 (4.), kenyér–pelenka–sör 2 (2., 4.), tej–pelenka–sör 2 (3., 4.), tej–pelenka–kóla 2 (3., 5.). Így $|L_3| = 4$.

  *$k = 4$.* A joinban csak ${"te","pe","sö"}$ és ${"te","pe","kó"}$ egyezik az első két elemben, ezekből ${"te","pe","sö","kó"}$ keletkezik. Ennek ${"te","sö","kó"}$ részhalmaza nem gyakori, ezért kizárjuk. $C_4 = emptyset$, megállunk.

  Összesen $5 + 8 + 4 = 17$ gyakori halmaz van. A megszámolt jelöltek száma $6 + 10 + 5 = 21$, szemben a brute force $2^6 - 1 = 63$ halmazával.
]

*A számlálás gyorsítása.* A ritka elemet, itt a tojást, eltávolíthatjuk a kosármásolatokból. $k$ elemű jelöltnél a $k$-nál rövidebb kosár nem adhat találatot. Ha egy kosár egyetlen gyakori $k$ elemű halmazt sem tartalmaz, nagyobbat sem, így a későbbi körökből kihagyható. A support nevezője közben továbbra is az eredeti $N$. Indexek, hash-fák, vertikális reprezentáció (ECLAT) és az FP-growth a számlálást is gyorsítják.

*Kézi számolás.* Az Apriorit kézzel a következő lépésekben végezzük.
+ A küszöböt darabszámban adjuk meg: $ceil("minsupp" dot N)$.
+ Minden körben táblázatot készítünk a jelöltről, a támogató TID-kről, $sigma$-ról és arról, hogy gyakori-e. A TID-listák metszete gyorsan adja egy bővítés előfordulásait.
+ Jelöltképzésnél rögzített sorrendet és közös előtagot használunk, utána _minden_ $(k-1)$ elemű részhalmazt ellenőrzünk.
+ Megállunk, ha nincs több jelölt.

== Maximális és zárt gyakori elemhalmazok

#definicio(name: [Zárt és maximális])[
  Egy gyakori $Z$ elemhalmaz _zárt_, ha nincs nála bővebb elemhalmaz ugyanazzal a támogatottsággal, és _maximális_, ha nincs nála bővebb gyakori elemhalmaz.
]
- ${"sör"}$ (3) nem zárt, mert ${"pelenka", "sör"}$ ugyanabban a 3 kosárban szerepel; minden sörös kosárban van pelenka.
- ${"pelenka", "sör"}$ (3) zárt, mert bármely további elem elveszít egy támogató kosarat, de nem maximális, mert ${"tej", "pelenka", "sör"}$ (2) is gyakori.
- ${"tej", "pelenka", "sör"}$ maximális, mert egyik bővítése sem gyakori. A maximális tehát a gyakori halmazok között bővíthetetlent jelent, nem a legnagyobb méretűt.

Minden maximális gyakori halmaz zárt, mert ha lenne azonos supportú bővítése, az gyakori lenne; így $"maximális" subset.eq "zárt" subset.eq "gyakori"$. A példában 17 gyakori, 11 zárt és 4 maximális halmaz van. A zártak a {kenyér}, {tej}, {pelenka}, a {kenyér, tej}, {kenyér, pelenka}, {tej, pelenka}, {pelenka, sör} és a négy gyakori hármas; a maximálisak a négy hármas.

*Megőrzött információ.* A _maximális_ halmazokból visszaállítható, mely halmazok gyakoriak, hiszen ezek éppen a részhalmazaik, a pontos support azonban általában elvész. A _zárt_ halmazok a supportjaikkal mindent megőriznek: egy gyakori halmaz supportja a legkisebb őt tartalmazó zárt halmaz supportja. A sör 3-as értékét például a zárt {pelenka, sör} őrzi.

== Szabálygenerálás

*Brute force.* Minden gyakori $Z$-re minden nemüres valódi $X subset Z$-vel kiértékeljük az $X => Z without X$ szabályt. Ez $2^(|Z|) - 2$ szabály, mindegyik $"supp"(Z)$ supporttal. A confidence-hez csak a már ismert $sigma$ értékek kellenek, mert az Apriori minden gyakori halmaz $sigma$-ját megszámolta, így új adatbejárás nincs.

#allitas(name: [a confidence monotonitása])[
  Rögzített $Z$ mellett, $Y subset Y' subset.eq Z$ esetén $"conf"(Z without Y' => Y') <= "conf"(Z without Y => Y)$.
]
#biz[
  Mindkét confidence számlálója $sigma(Z)$. A nevezők $sigma(Z without Y')$ és $sigma(Z without Y)$, és mivel $Z without Y' subset Z without Y$, antimonotonitás miatt $sigma(Z without Y') >= sigma(Z without Y)$.
]
*Apriori-elv szabályokra.* Ha $X => Y$ nem éri el minconf-ot, akkor ugyanabból a $Z$-ből egyetlen olyan szabály sem éri el, amelynek jobb oldala $Y$ bővítése. Ezért a jobb oldalakat szintenként, egyelemű, kételemű stb. sorrendben növeljük, és csak olyan nagyobb jobb oldalt vizsgálunk, amelynek minden eggyel kisebb részhalmaza már megfelelt.

#feladat[
  $Z = {"tej", "pelenka", "kóla"}$ ($sigma = 2$, 3. és 5. kosár), $"minconf" = 80%$. Generáld a szabályokat!
]
#megoldas[
  $2^3 - 2 = 6$ szabály képezhető, mind 40% supporttal.
  *Egyelemű jobb oldal.* ${"pelenka","kóla"} => "tej"$: $2/2 = 100%$, megmarad; ${"tej","kóla"} => "pelenka"$: $2/2$, megmarad; ${"tej","pelenka"} => "kóla"$: $2/3 approx 66.7%$, kiesik.
  *Kételemű jobb oldal.* Csak az a jobb oldal jöhet szóba, amelynek minden egyelemű részhalmaza jobb oldalként megfelelt, vagyis ${"tej", "pelenka"}$. $"kóla" => {"tej","pelenka"}$: $2/2 = 100%$, megmarad. A „kóla” jobb oldal bukása miatt $"tej" => {"pelenka","kóla"}$ és $"pelenka" => {"tej","kóla"}$ előzetesen kizárható; valóban, mindkettő $2/4 = 50%$.
]

== Kidolgozott önálló feladat: tíz büfés vásárlás

$N = 10$, $"minsupp" = 30%$ (legalább 3 kosár) és $"minconf" = 80%$. A = kávé, B = croissant, C = víz, D = tea. A kosarak: 1–2: ABCD; 3–4: ABC; 5: AD; 6–9: C; 10: D.

#feladat[
  1. Határozd meg $L_1$-et és $L_2$-t! 2. Képezd a hármasjelölteket ($A < B < C < D$), metszés, számlálás, leállás. 3. Zárt és maximális halmazok. 4. Töltsd ki a táblázatot B$=>$A, A$=>$B, A$=>$C, C$=>$D-re (support, confidence, lift, leverage)! 5. Hasonlítsd össze őket! 6. Conviction A$=>$B és A$=>$C-re.
]
#megoldas[
  *1.* A darabszámok: A 5 (1–5), B 4 (1–4), C 8 (1–4, 6–9), D 4 (1, 2, 5, 10), tehát mind gyakori. A párok: AB 4 (1–4), AC 4 (1–4), AD 3 (1, 2, 5), BC 4 (1–4), BD 2 (1, 2), CD 2 (1, 2). Így $L_2 = {"AB", "AC", "AD", "BC"}$.

  *2.* A join az első betű szerint történik. AB és AC-ből ABC keletkezik, amelynek AB, AC és BC részhalmaza is gyakori, ezért megszámoljuk. AB és AD-ből ABD keletkezik, de BD ritka, ezért kizárjuk; AC és AD-ből ACD, de CD ritka, ezért ezt is kizárjuk. $C_3 = {"ABC"}$, $sigma = 4$ (1–4), így $L_3 = {"ABC"}$. Egyetlen hármasból nincs join, $C_4 = emptyset$. Összesen 9 gyakori halmaz van.

  *3.* A zártsághoz azt nézzük, van-e azonos supportú bővítés. A (5) bővítései AB 4, AC 4, AD 3, tehát zárt. B (4) nem zárt, mert ABC is 4. C (8) zárt. D (4) zárt, mert AD 3. AB (4) és AC (4) nem zárt, mert ABC 4. AD (3) zárt, mert nincs gyakori bővítése. BC (4) nem zárt. ABC (4) zárt. Maximális az AD és az ABC, mert nincs gyakori bővítésük. B gyakori, de nem zárt; A zárt, de nem maximális.

  *4–5.* $"supp"(A) = 0.5$, $"supp"(B) = 0.4$, $"supp"(C) = 0.8$, $"supp"(D) = 0.4$.
  #align(center, table(
    columns: 5,
    [*Szabály*], [*Support*], [*Confidence*], [*Lift*], [*Leverage*],
    [B $=>$ A], [40%], [$4/4 = 100%$], [$1/0.5 = 2$], [$0.4 - 0.2 = 0.20$],
    [A $=>$ B], [40%], [$4/5 = 80%$], [$0.8/0.4 = 2$], [$0.20$],
    [A $=>$ C], [40%], [$4/5 = 80%$], [$0.8/0.8 = 1$], [$0.4 - 0.4 = 0$],
    [C $=>$ D], [20%], [$2/8 = 25%$], [$0.25/0.4 = 0.625$], [$0.2 - 0.32 = -0.12$],
  ))
  Az első három szabály teljesíti mindkét küszöböt, C$=>$D egyiket sem. B$=>$A és A$=>$B esetén a nyíl megfordítása csak a confidence-t változtatja, a support, a lift és a leverage szimmetrikus. A$=>$B és A$=>$C confidence-e egyaránt 80%, de B alaparánya 40%, C-é 80%. Ezért csak A$=>$B jelez pozitív együttjárást (lift 2); A$=>$C-nél a víz ugyanolyan gyakori a kávé mellett, mint általában (lift 1, leverage 0). Darabszámban a kávé–croissant pár megfigyelt száma 4, függetlenségnél várt száma $10 dot 0.5 dot 0.4 = 2$, a többlet tehát $+2$; a víz–tea pár megfigyelt száma 2, várt száma $3.2$, a hiány $1.2$.

  *6.* $"conv"(A => B) = (1 - 0.4)/(1 - 0.8) = 3$: a croissant hiánya összességében 60%, a kávés kosarakban csak 20%, tehát az ellenpélda háromszor ritkább az alaparánynál. $"conv"(A => C) = 0.2/0.2 = 1$, vagyis nincs semmi többlet.
]

#abra(diagram("t14-lattice"))[A büfés feladat elemhalmaz-hálója a darabszámokkal, $"minsupp" = 3$ mellett. Egy ritka halmaz minden bővítése ritka, ezért ABD-t és ACD-t az Apriori meg sem számolja, BCD és ABCD pedig létre sem jön.] <fig-lattice>

== A mutatók korlátai

Kevés adatból egyetlen együttjárás is 100%-os confidence-t adhat. Egy közös háttértényező, például egy akció vagy egy vásárlói csoport, több termék gyakoriságát is megváltoztathatja. Sok kipróbált szabály közül a legerősebbnek látszók között véletlen mintázatok is lehetnek (többszörös tesztelés). A kiválasztott szabályokat ezért külön időszakon vagy új adaton is ellenőrizzük, és a célhoz tartozó hasznukat mérjük. Az asszociáció nem okság.

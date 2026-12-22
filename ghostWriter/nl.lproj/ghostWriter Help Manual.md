# ghostWriter-handleiding

Je kunt deze handleiding lezen in de bibliotheek of openen met de knop ghostWriter-handleiding in Help. Je kunt je bibliotheekexemplaar bewerken. Probeer hier bijvoorbeeld een Markdown-voorbeeld uit of voeg zelf een notitie toe.

Kies na het bewerken Terug. Kies Bewaar om je wijzigingen te behouden, Bewaar niet om de wijzigingen weg te gooien, of Annuleer om verder te lezen en te bewerken. Je kunt tussendoor ook Bestandsacties openen en Bewaar nu kiezen.

## Markdown en schrijven

### Aan de slag met Markdown

Met Markdown maak je een document op terwijl je in platte tekst schrijft. Typ een kop of lijst met een paar leestekens en kies Toon voorvertoning om het opgemaakte resultaat te lezen.

Druk twee keer op Return om een nieuwe alinea te beginnen. Aan de lege regel herkent Markdown waar de ene alinea eindigt en de volgende begint.

Typ voor een kop een hekje en een spatie vóór de tekst, zoals # Vergadernotities. Gebruik daarbinnen bijvoorbeeld ## Besluiten en ## Volgende stappen. Met elk extra hekje ga je één niveau dieper, tot en met Kop 6.

Zet aan weerszijden van een woord twee sterretjes voor vet of één voor cursief. Begin een opsomming met een streepje en een spatie of een genummerde lijst met 1. en een spatie.

Je kunt ook opmaak kiezen bij Voeg in. Open Bestandsacties > Markdown-naslagwerk voor voorbeelden die je in je document kunt kopiëren.

### Documenten aanmaken en openen

Kies Nieuw in de bibliotheek om in de huidige map een document aan te maken. Kies de naam van een bestaand document om het weer te openen.

Kies Nieuwe map om op de huidige locatie een map aan te maken. Je kunt meteen bepalen hoe nieuwe documenten in die map hun naam krijgen. Voer de mapnaam in en kies een optie onder "Nieuwe documenten".

Kies Gebruik de appinstelling om je keuze uit Instellingen te volgen, onder Bij het aanmaken van een document.

Met "Vraag om een naam" voer je telkens een naam in als je in deze map een document aanmaakt.

Met "Gebruik de datum van vandaag" krijgt elk nieuw document in deze map de huidige datum als naam.

Dit kun je altijd wijzigen. Open de mapacties en kies "Instellingen voor nieuwe documenten".

Open de map waarin je een bestaand bestand wilt bewaren en kies Importeer. Je kunt Markdown-, tekst-, Word- of PowerPoint-bestanden kiezen. Word- en PowerPoint-bestanden worden Markdown-documenten. Bij een bestaande naam krijgt de geïmporteerde kopie een volgnummer.

Als je één bestand importeert, opent ghostWriter het in de editor. Sluit een eventuele importmelding om te beginnen met bewerken. Importeer je meerdere bestanden, kies dan in de bibliotheek welk bestand je wilt openen.

Markdown-, tekst- en Word-bestanden mogen bij het importeren maximaal ongeveer 134 MB groot zijn. Splits grotere documenten eerst op.

Kies in Help eerst Herstel hulpbestanden en daarna Herstel om nieuwe exemplaren van de handleiding en het welkomstdocument in de huidige apptaal aan je bibliotheek toe te voegen. Bij een bestaande bestandsnaam krijgt de kopie een nummer.

### Schrijven en bewerken

Gebruik Voeg in tijdens het schrijven of selecteer bestaande woorden om ze op te maken. Wil je bijvoorbeeld de woorden "agenda van de vergadering" aan een website koppelen? Selecteer de woorden en kies Voeg in > Link. De selectie wordt ingevuld als linktekst. Voer het webadres in als doel.

Kies bij Voeg in de optie Tabel en voer het aantal kolommen en rijen in. Tel de koprij als eerste rij mee. Voor een agenda met een koprij en drie afspraken voer je dus vier rijen in.

Open Bestandsacties om te bewaren, te delen, tekst te zoeken en te vervangen of Markdown-syntaxis op te zoeken. Het toetsenbord verdwijnt als je Bestandsacties opent. Kies Annuleer om het venster te sluiten.

Krijg je een regelnummer om iets na te kijken? Open Bestandsacties en kies Ga naar regel. Voer het nummer in en kies Ga naar regel om de cursor daar te plaatsen.

### Lijsten en inspringing

Als Automatische lijsten aanstaat, ga je met Return na een opsommingsteken, nummer of taak verder met de lijst. Druk op Return bij een leeg onderdeel om de lijst te beëindigen.

Gebruik Spring in en Spring minder in boven het schermtoetsenbord om te bepalen hoe ver de huidige of geselecteerde regels inspringen. Kies in Instellingen onder Bewerken voor tabs, twee spaties of vier spaties.

### Overzicht en opgemaakte voorvertoning

Overzicht toont je koppen in documentvolgorde met hun niveau. Wil je bijvoorbeeld in je vergadernotities een besluit toevoegen? Kies Overzicht en vervolgens de kop Besluiten. De cursor gaat erheen zodat je verder kunt schrijven.

Kies Toon voorvertoning om het opgemaakte document te lezen. Je kunt door koppen navigeren, een tabel lezen of een voetnoot volgen en terugkeren naar de bijbehorende zin.

### HTML en CSS in je document

Schrijf HTML naast Markdown en kies Toon voorvertoning om het resultaat te bekijken. Je kunt koppen, alinea's, nadruk, links, afbeeldingen, lijsten, tabellen, subscript, superscript en uitklapbare onderdelen gebruiken. Zet HTML-voorbeelden tussen backticks of in een afgebakend codeblok om de code zelf weer te geven.

Schrijf CSS in een style-blok of gebruik het attribuut style op een HTML-element:

```html
<style>
h2 { color: navy; }
</style>

<h2>Mijn kop</h2>
<p style="font-style: italic;">Een opgemaakte alinea.</p>
```

Kies Basisstijl in Bestandsacties. Standaard biedt een neutraal stijlblad, ghostWriter gebruikt het documentthema van de app en Geen begint met de standaardinstellingen van de browser. Je eigen CSS volgt na het gekozen stijlblad volgens de gebruikelijke CSS-voorrangsregels. Bewaar je keuze en kies Toon voorvertoning om het resultaat te bekijken. Je keuze is ook de beginstijl voor HTML-export.

Style-blokken verschijnen niet als tekst of koppen in het document. Een Markdown-kop van niveau 1 of een HTML-h1 levert de zichtbare titel. Ontbreken beide, dan wordt de documentnaam gebruikt. Overzicht bevat ook zelfgeschreven HTML-koppen.

Gebruik <details> met een <summary> voor een uitklapbaar onderdeel. De samenvatting geeft het onderdeel een naam. De overige inhoud verschijnt als je het onderdeel in de voorvertoning uitklapt.

Scripts, gebeurtenisafhandelaars, ingesloten pagina's en formulierelementen worden in de voorvertoning niet ondersteund. Gebruik gewone HTML voor de documentstructuur en CSS voor de opmaak.

### Afbeeldingen en beschrijvingen

Kies Voeg in en vervolgens Afbeelding uit Bestanden of Afbeelding uit fotobibliotheek om een afbeelding bij te voegen. Beschrijf in het veld Alternatieve tekst wat de afbeelding overbrengt. Voegt de afbeelding geen informatie toe? Markeer deze dan als decoratief.

Bijgevoegde afbeeldingen worden bewaard in een map naast je Markdown-document. De mapnaam bestaat uit de documentnaam gevolgd door -images. Verplaats of kopieer in Bestanden ook de afbeeldingenmap om de koppelingen te behouden.

Afbeeldingen uit Word en PowerPoint gebruiken Markdown-verwijzingen. De beschrijving en verwijzing staan in de tekst en de bijbehorende bestandslocatie staat onderaan het document.

`![Een verlaten landhuis om middernacht][image-1]`

`[image-1]: Chapter-1-images/mansion.jpg`

Met Afbeelding van internet voeg je een link naar een afbeelding met een http://- of https://-adres in. Voor de voorvertoning kan de app de afbeelding van die website laden. De afbeelding blijft afhankelijk van de beschikbaarheid van de website.

Kies Voelbare afbeelding voor een SVG-, PNG- of JPG-bestand dat is gemaakt om op de tast te lezen. Voeg een beschrijving toe zodat lezers begrijpen wat de afbeelding duidelijk maakt.

Per afbeelding geldt een limiet van ongeveer 10 MB en 40 megapixels. Verklein grotere afbeeldingen voordat je ze invoegt.

### Voetnoten

Met een voetnoot voeg je een bron of opmerking toe zonder de zin te onderbreken. Zet de cursor waar je de verwijzing wilt hebben, kies Voeg in en daarna Voetnoot. Typ de voetnoot en kies Voeg in. Bij de eerste voetnoot verschijnt onderaan het document de kop Voetnoten. Je kunt de kop hernoemen en de definities van de voetnoten eronder bewerken. De cursor blijft direct na de verwijzing staan zodat je verder kunt schrijven.

Je kunt zelf een voetnoot typen. Zet bijvoorbeeld [^map] achter een routeaanwijzing. Typ op een aparte regel [^map]: Route gecontroleerd aan de hand van de stadswandelkaart. Het label koppelt de aanwijzing aan de bron. Spring bij een langere noot elke vervolgregel vier spaties of één tab in.

In de voorvertoning, HTML en EPUB brengt een verwijzing je naar de bijbehorende voetnoot in de genummerde lijst. Verwijs je twee keer naar de eerste voetnoot, dan heten de verwijzingen 1a en 1b. Kies de terugpijl met 1b om bij de tweede verwijzing verder te gaan. De link heet "Terug naar 1b". In een pdf staan de voetnoten aan het eind van elk brondocument. Word plaatst bewerkbare voetnoten op de pagina met de eerste verwijzing. In een bundel verwijzen de labels naar de voetnoten in het oorspronkelijke document.

## Bibliotheek en opslag

### Bewaren en opslag

ghostWriter bewaart je werk als je even stopt met typen en als de app naar de achtergrond gaat. Kies Bestandsacties > Bewaar nu om direct te bewaren. Bij het sluiten van de handleiding krijg je de vraag of je je wijzigingen wilt bewaren.

Open in ghostWriter Markdown Instellingen en kies Bestanden en daarna Documentopslag. Hier kun je je bibliotheek verplaatsen tussen je apparaat en iCloud Drive. Open in de app Bestanden de map ghostWriter Markdown onder "Op mijn iPhone", "Op mijn iPad" of "iCloud Drive". Kies Importeer in de bibliotheek om bestanden van een andere locatie te kopiëren.

### Documenten zoeken en ordenen

Weet je nog een zin uit een document? Typ die in het zoekveld van de bibliotheek. De zoekfunctie doorzoekt zowel bestandsnamen als de tekst van je documenten.

Kies Sorteer voor Sorteer op en Sorteervolgorde. De bibliotheek en elke map onthouden hun eigen sortering. Laatst geopend sorteert op het moment waarop documenten voor het laatst in de editor zijn geopend.

Kies Handmatig om de volgorde zelf te bepalen. Wis de zoekopdracht. Zijn er minstens twee onderdelen, kies dan Wijzig, verplaats de onderdelen met de rangschikknoppen en kies Klaar met wijzigen. Je kunt mappen en niet-vastgemaakte documenten samen rangschikken.

Met Maak vast blijven documenten bovenaan de groep documenten staan. Bij handmatige sortering kun je vastgemaakte documenten binnen hun eigen groep rangschikken.

Houd een bestand of map ingedrukt voor de beschikbare acties of gebruik de VoiceOver-acties. Je kunt onder andere hernoemen, verplaatsen en verwijderen. Bestanden kun je ook dupliceren en delen.

Met Verwijder verplaats je een onderdeel naar Verwijderd. Met Herstel zet je het terug in de oorspronkelijke map als die nog bestaat, anders in Documenten. Als je een map verwijdert of herstelt, blijft de inhoud bij elkaar. Definitief verwijderen kun je niet ongedaan maken.

### Woordentelling van bestand

Kies Woordentelling bij de bestandsacties om woorden, zinnen en tekens te tellen. Markdown-tekens, spaties en regeleinden tellen mee als tekens. Je kunt elk bestand afzonderlijk tellen, ook als het is uitgesloten van bundels.

### Mapstatistieken

Kies Totaal aantal woorden bij de mapacties om de lengte van meerdere documenten samen te controleren. De telling omvat Markdown-bestanden in submappen en volgt je bewaarde bundelkeuzes. Je ziet het aantal woorden, zinnen, tekens en getelde documenten.

Kies Annuleer om te stoppen met tellen. Onder Deeltotaal staan de bestanden die de app niet kon lezen.

### Aanraakgebaren

Zonder VoiceOver veeg je op een document naar links voor Deel en Verwijder. Veeg naar rechts voor Maak vast of Maak los. Gebruik met VoiceOver de acties van het document. Na een mislukte download verschijnt Probeer opnieuw te downloaden.

Zonder VoiceOver veeg je op een map naar links voor Verplaats en Verwijder, of naar rechts voor Hernoem. Houd een onderdeel ingedrukt voor het volledige actiemenu. Gebruik met VoiceOver de acties van de map.

## Toegankelijkheid en instellingen

### VoiceOver

Open Instellingen en kies VoiceOver-instellingen en daarna Meldingen tijdens bewerken. Beperkt meldt wijzigingen in lijsten, inspringing en invoegacties. Volledig meldt ook wanneer Markdown-onderdelen klaar zijn. Kies Uit om deze meldingen tijdens het bewerken uit te schakelen.

Kies bij Meldingen in de bestandenlijst of de bibliotheek bij elk onderdeel de aanmaakdatum, wijzigingsdatum of bundelstatus moet vermelden. Bundelstatus toont een omcirkeld vinkje of minteken en meldt Opgenomen in bundels of Uitgesloten van bundels.

Schakel Veeg tussen koppen in om in de editor tussen koppen te navigeren. Als de gebaren met drie vingers beschikbaar zijn, veeg je met drie vingers naar rechts voor de volgende kop of naar links voor de vorige. Braille-invoer via scherm gebruikt eigen gebaren.

Open de VoiceOver-acties van een bestand, map of de kop van een geopende map voor de beschikbare commando's.

### Toetscombinaties

Schakel in Instellingen onder Bewerken de optie Toetscombinaties in om de app met een extern toetsenbord te bedienen.

Gebruik in de bibliotheek Command-N voor een nieuw document, Command-Shift-I om bestanden te importeren en Command-komma om Instellingen te openen.

Gebruik in de editor Command-S voor Bewaar nu, Command-Shift-F voor Zoek en vervang, Command-R voor Toon voorvertoning, Command-Shift-O voor Overzicht, Command-Shift-I voor Voeg in, Command-Shift-J voor Ga naar regel en Command-W om de editor te sluiten.

Druk op Escape om het toetsenbord van de editor te verbergen.

### Instellingen

Kies bij de instelling "Bij het openen van de app" waar je wilt beginnen. Je kunt de bibliotheek openen, een nieuw document aanmaken of verdergaan waar je in je laatste document gebleven was. De instelling "Bij het aanmaken van een document" bepaalt hoe nieuwe documenten standaard hun naam krijgen.

Kies onder Bewerken de opties Inspringing, Automatische lijsten en Toetscombinaties. Onder Weergave kies je Thema en Lettertype van de editor.

Schakel Statusbalk in en kies Pas statusbalk aan om te bepalen welke informatie onder de editor staat. Schakel Zinnen in voor het aantal zinnen. Met Geluid bij voorvertoning hoor je een geluid als je een voorvertoning opent.

Onder Export vind je de opties Gebruik slimme interpunctie en Scheidingsteken tussen onderdelen. Kies Stel eBraille-standaardwaarden in om dezelfde metagegevens bij volgende exports te gebruiken.

## Delen en bundels

### Een document delen

Open in de editor Bestandsacties, kies Deel en kies een bestandsformaat. Kies zodra het bestand klaar is een app of Bewaar in Bestanden in het deelmenu. Je kunt ook delen via de bestandsacties in de bibliotheek.

Kies Markdown om de bron te bewerken, Platte tekst voor tekst zonder Markdown-tekens, HTML voor een webdocument, Word-document voor een Word-bestand of PDF voor vaste pagina's. EPUB is een e-boek met aanpasbare tekstindeling, PowerPoint een presentatie. Kies eBraille of Braille Ready Format voor braille.

Kies Exporteer bundel… bij de map om meerdere documenten samen te voegen in één bestand.

### Bundel exporteren

Met een bundel voeg je verschillende documenten samen in één bestand. Zo kun je voor elke vergadering een apart bestand bijhouden en alle notulen van de maand als één pdf delen. Kies Exporteer bundel… in het contextmenu of bij de VoiceOver-acties van de map. In een geopende map vind je de acties bij de kop. Geef het exportbestand een naam en kies een bestandsformaat.

Kies met de schakelaars in Bestanden en mappen wat je wilt opnemen. Vouw een map uit om afzonderlijke onderdelen te kiezen. Schakel een map uit om de hele inhoud voor deze export weg te laten. Schakel je de map weer in, dan worden je afzonderlijke keuzes hersteld.

De beginvolgorde is de opgeslagen handmatige volgorde, ongeacht de huidige sortering of vastgemaakte documenten in de bibliotheek. Kies Wijzig om bestanden en mappen te rangschikken en daarna Klaar met wijzigen om weer te selecteren. Als je een map verplaatst, verhuist de inhoud mee. De wijzigingen gelden alleen voor deze export.

Kies Sluit uit van bundels of Neem op in bundels om je voorkeur voor volgende exports te bewaren. Deze opties staan bij bestanden en mappen in de bibliotheek, bij de kop van een geopende map en in Bestandsacties in de editor. Uitgesloten onderdelen tellen ook niet mee bij het aantal woorden, zinnen en tekens van de map. Exporteer je een map rechtstreeks, dan is die map het uitgangspunt, ook als je die hebt uitgesloten van bundels in de bovenliggende map.

Elk document gebruikt de eerste Kop 1 op het hoogste niveau als titel. Inleidende tekst blijft ervoor staan. Zonder zo'n kop wordt de bestandsnaam de titel. Voetnootlabels horen bij het document waarin je ze schrijft. Zo kun je [^source] in twee bestanden voor verschillende noten gebruiken.

Word en PDF bieden de optie Begin elk document op een nieuwe pagina. Schakel die uit om de documenten te laten doorlopen. In Word staat dan een lege alinea tussen documenten, alsof je twee keer op Return hebt gedrukt.

Met Behoud kopstructuur per document behoudt elk document zijn kopniveaus. Schakel dit uit om alleen de eerste documenttitel als Kop 1 te behouden en de overige koppen één niveau te verlagen. Kop 6 blijft Kop 6. Daardoor kunnen oorspronkelijke koppen van niveau 5 en 6 op hetzelfde niveau uitkomen. Deze optie is beschikbaar voor Word, PDF, HTML, Markdown, EPUB en eBraille.

Kies de opties voor je bestandsformaat en kies daarna Exporteer en deel… Tijdens de voorbereiding zie je aan welk document de app werkt en hoeveel documenten klaar zijn. De app downloadt zo nodig bestanden uit iCloud. Daarna maakt de app het bestand aan en opent het deelmenu. Kies Annuleer om te stoppen. Als een document of gekoppeld bestand onleesbaar is, verschijnt een foutmelding.

Pak een ZIP-bestand uit voordat je het document opent. Houd de uitgepakte bestanden bij elkaar zodat gekoppelde afbeeldingen en bijlagen beschikbaar blijven. Raadpleeg de uitleg per bestandsformaat voor Word-stijlen, de opbouw van presentaties, e-boeken en braille-instellingen.

### Slimme interpunctie bij export

Schakel in Instellingen onder Export de optie Gebruik slimme interpunctie in. De app zet rechte aanhalingstekens en apostroffen om in gekrulde tekens, en drie punten in een beletselteken (…). Dit geldt voor alle exportformaten, zowel bij losse documenten als bij bundels.

Code, linkdoelen, afbeeldingspaden, bestaande gekrulde aanhalingstekens en beletseltekens blijven behouden. Streepjes en reeksen van vier of meer punten blijven ongewijzigd. Bij braille-export wordt de interpunctie vóór de vertaling omgezet.

Controleer het resultaat vóór publicatie. De omzetting gebruikt de omringende tekst om leestekens te herkennen en kan bijzondere citaten, apostroffen aan het begin van woorden, afkortingen of maataanduidingen verkeerd interpreteren. Controleer bij meertalige tekst de aanhalingstekens en spatiëring.

Bij Markdown-export kan deze optie ook de schrijfwijze en spatiëring van Markdown-syntaxis veranderen. Laat de optie uit voor een ongewijzigde kopie van de Markdown van één document.

### Tekst, pdf en e-boeken

Markdown behoudt de bewerkbare syntaxis. Een bundel voegt bronnen samen in gestandaardiseerde Markdown. Daardoor kunnen syntaxis en spatiëring veranderen. Pak een eventueel ZIP-bestand uit en houd de bestanden bij elkaar.

Platte tekst verwijdert de Markdown-syntaxis en behoudt een leesbare structuur. Koppen van niveau 1 en 2 worden onderstreept. Bij diepere koppen staat het niveau. Lijsten behouden opsommingstekens en nummers en tabellen worden uitgelijnde kolommen.

Kies in Instellingen onder Export de optie Scheidingsteken tussen onderdelen. Bij export naar platte tekst of Word vervangt het gekozen symbool de scheiding tussen Markdown-onderdelen. Kies Geen om het symbool weg te laten. In platte tekst centreert de app de tekens met spaties binnen 72 kolommen. Hoe ze eruitzien hangt af van het lettertype en de app waarin je leest.

Schakel bij HTML- of PDF-export Inhoudsopgave in voordat je Exporteer en deel… kiest. Deze optie staat standaard uit en is ook beschikbaar voor bundels. De inhoudsopgave bevat alle niet-lege koppen, ongeacht hun niveau, in de uiteindelijke volgorde. De titel aan het begin telt niet mee. Als er geen vermeldingen overblijven, vervalt de inhoudsopgave. In HTML staat na de titel een ingeklapte inhoudsopgave. Activeer de koptekst van de inhoudsopgave om de links naar de koppen te tonen of te verbergen. Een pdf bevat links met de uiteindelijke paginanummers. De rest van het document begint na de inhoudsopgave op een nieuwe pagina. Een daaropvolgende Kop 2 verschijnt in beide formaten als gewone vermelding.

HTML behoudt de documentstructuur, sluit ondersteunde bijgevoegde afbeeldingen in en behoudt hun beschrijvingen. Kies bij HTML-stijl Geen om het stijlblad van de app weg te laten, Standaard voor een eenvoudig thema of ghostWriter voor het thema van de app. De ghostWriter-stijl volgt de lichte of donkere weergave van de lezer. Bij Standaard en ghostWriter staan de stijlen in het geëxporteerde bestand, dus werken ze ook offline. De leesapp bepaalt de tekstgrootte.

Kies bij HTML-uitvoer Volledig document voor een zelfstandige webpagina. Kies Alleen inhoud als je de HTML in een bestaande pagina wilt plakken. Alleen inhoud laat de omringende HTML-structuur en het stijlblad van de app weg. Je eigen style-blokken en inlinestijlen blijven behouden. Je keuze geldt voor Kopieer HTML-broncode en Exporteer en deel… Links naar webafbeeldingen blijven naar dezelfde URL verwijzen. Links naar koppen werken met en zonder inhoudsopgave.

In een volledig HTML-document staan je eigen style-blokken in de head, na het gekozen appstijlblad. Kies Geen om alleen je eigen CSS te gebruiken. EPUB behoudt ondersteunde HTML en eigen CSS. De weergave hangt af van de leesapp. In bundels gelden je stijlen voor het hele document.

Kies Kopieer HTML-broncode om de gekozen HTML-uitvoer als platte tekst te kopiëren, inclusief tags en je instellingen voor stijl en inhoudsopgave. Plak de tekst in een code-editor of een veld voor HTML-broncode. Kies Exporteer en deel… om het HTML-bestand te bewaren of te delen. Ingesloten afbeeldingen worden meegekopieerd. Gebruik de geëxporteerde bestanden als je ook de afzonderlijke gekoppelde bijlagen nodig hebt.

PDF maakt vaste pagina's met tags voor koppen, lijsten, tabellen en afbeeldingsbeschrijvingen. De pagina's hebben het formaat US Letter met marges van één inch. Koppen blijven bij de volgende tekst en tabelrijen blijven bij elkaar.

Gebruik je VoiceOver op macOS en open je een voetnootlink of de link terug in een pdf van één pagina? Dan kan de leescursor op de oorspronkelijke link blijven staan of in de buurt van het doel terechtkomen. Je komt dus niet altijd precies bij de voetnoot of de bijbehorende verwijzing uit.

EPUB maakt een e-boek met aanpasbare tekstindeling, kopnavigatie en actieve links. Zie Braille-export voor braillepublicaties.

Bij export naar Word, PDF, PowerPoint, platte tekst en braille bepaalt de documentstructuur de indeling. Ondersteunde koppen, alinea's, nadruk, links, lijsten, tabellen en afbeeldingsbeschrijvingen blijven behouden. Uitklapbare onderdelen worden gewone secties met de samenvatting als kop en alle inhoud eronder, ook als ze in de voorvertoning zijn ingeklapt. Geneste onderdelen worden subsecties tot en met kopniveau zes. CSS-kleuren, plaatsing en andere visuele regels vervallen.

## Word en PowerPoint

### Word-documenten importeren

Kies Importeer in de bibliotheek en selecteer een .docx-bestand. Koppen, lijsten, tabellen, citaten, code, links en voetnoten worden omgezet naar Markdown. Vet, cursief, doorhalen en onderstrepen blijven behouden. Voor onderstrepen wordt de tag <u> gebruikt.

Je geïmporteerde kopie bevat de voetnootverwijzingen in de tekst en de definities onderaan. Bijgehouden wijzigingen worden weergegeven alsof ze zijn geaccepteerd.

Bijgevoegde afbeeldingen worden met hun beschrijving naast het Markdown-bestand bewaard. Na het importeren zie je welke afbeeldingen nog een beschrijving nodig hebben.

Gekoppelde afbeeldingen moeten in dezelfde map als het Word-bestand of in een submap staan. Zet ze daar vóór het importeren of sluit ze in het Word-document in.

### Word-export

Kies Bestandsacties > Deel > Word-document om het geopende document te exporteren. Kies bij een map Exporteer bundel… en vervolgens Word-document om documenten samen te voegen. Deel het bestand zodra het klaar is of kies Bewaar in Bestanden.

Je kunt verder werken met de structuur uit Markdown. Navigeer in Word via koppen tussen secties, bewerk lijstonderdelen of voeg rijen toe aan een tabel. In de eerste rij staan je kolomkoppen. Links en tekstopmaak blijven behouden. Citaten en codeblokken hebben eigen alineastijlen.

Taken beginnen met Voltooid of Niet voltooid. Markdown-voetnoten worden bewerkbare Word-voetnoten. Herhaalde verwijzingen leiden naar dezelfde noot.

Kies in Instellingen onder Export de optie Scheidingsteken tussen onderdelen. Daarmee kies je een gecentreerd symbool voor scheidingen in Markdown, bijvoorbeeld --- op een aparte regel. Kies Geen om geen symbool te gebruiken. Dezelfde keuze geldt voor platte tekst en bundels, tenzij het gekozen Word-stijlblad een eigen instelling thematicBreak bevat.

Kies Word-stijlblad bij het exporteren om een JSON-stijlblad op naam toe te passen.

### Word-stijlblad

Met een Word-stijlblad kun je dezelfde opmaak voor meerdere documenten gebruiken. Geef bijvoorbeeld al je lesmateriaal een groter lettertype en ruimere regelafstand. Kies bij exporteren naar Word onder Word-stijlblad voor Grootletterdruk, Standaard Word-opmaak of je eigen stijlblad. De app onthoudt je keuze voor de volgende Word-export.

Open de exportopties voor Word om de map Word Stylesheets aan te maken. Open in de app Bestanden de map ghostWriter Markdown, open daarin Word Stylesheets en zet daar je JSON-bestand. Geef het bestand een naam die je herkent als je het later kiest. Je kunt ook een bestaand bestand met de naam word-theme.json gebruiken.

Bij het exporteren controleert de app de bestanden en licht ongeldige of ontbrekende keuzes toe. Verhelp het gemelde probleem of kies Standaard Word-opmaak. De app leest het gekozen bestand bij elke export opnieuw zodat wijzigingen meteen gelden.

De optionele definities title en subtitle gelden alleen als het document begint met een Kop 1, direct gevolgd door een Kop 2. Er mogen lege regels tussen staan. Beide definities zijn vereist. Voldoet het paar aan die voorwaarden, dan wordt de eerste kop de titel, ook als de bestandsnaam anders is. Als er andere inhoud tussen de koppen staat of als een definitie of kop ontbreekt, krijgen beide koppen de standaardopmaak. In de documentstructuur en bij navigatie op koppen blijven het Kop 1 en Kop 2 in Word.

In een bundel kunnen de titel en ondertitel aan het begin alleen uit het eerste brondocument komen. Schakel Behoud kopstructuur per document in. Gebruik hiervoor koppen uit de brontekst.

Een stijlblad kan het algemene scheidingsteken voor Word vervangen en inspringingen, paginering, kopteksten, voetteksten en paginanummers toevoegen. Platte tekst gebruikt het algemene scheidingsteken. Lettertypen worden niet ingesloten. Word kan een ontbrekend lettertype vervangen.

#### Naslagwerk voor Word-stijlbladen

Elk stijlblad moet het veld version met het getal 1 bevatten. De optionele velden op het hoogste niveau zijn body, headings, quote, code, list, table, page, title, subtitle, thematicBreak, header, footer, differentFirstPage, paragraphAfterHeading, metadata en tableOfContents. Neem de veldnamen en hoofdletters exact over. Het object headings accepteert de sleutels 1 tot en met 6 tussen aanhalingstekens. Ze bepalen de opmaak van de Word-kopniveaus na eventuele wijzigingen in de bundel.

De objecten body, elke kop, quote, code, list en table accepteren font, size, color, bold, italic, spaceBefore, spaceAfter, lineSpacing en alignment. Geef bij font een naam zoals Georgia of Arial van 1 tot 128 tekens zonder stuurtekens op. De waarde van size is 1 tot 200 punten, afgerond op een halve punt. Geef bij color zes hexadecimale cijfers zonder # op, zoals 203864. Voor bold en italic gebruik je true of false zonder aanhalingstekens.

Met spaceBefore en spaceAfter stel je de afstand rond alinea's in van 0 tot 720 punten. Begin beide JSON-veldnamen met een kleine s. lineSpacing begint met een kleine l en is een factor van 0.5 tot 5, bijvoorbeeld 1.5 voor anderhalve regelafstand. Kies voor alignment uit left, center, right of justify tussen aanhalingstekens. Afstand en uitlijning in code gelden voor codeblokken. Inlinecode gebruikt alleen font, size, color, bold en italic.

Het object page accepteert width, height, top, right, bottom en left in punten. Eén inch is 72 punten. De breedte en hoogte liggen elk tussen 144 en 1584 punten. Elke marge ligt tussen 0 en 720 punten. Binnen de marges moet de ruimte voor de inhoud minstens 72 punten breed en 72 punten hoog zijn. Zonder pagina-instellingen gebruikt Word US Letter van 612 bij 792 punten met marges van 72 punten. Afmetingen voor alinea's en pagina's worden afgerond op het dichtstbijzijnde twintigste deel van een punt.

Alineastijlen nemen de instellingen voor de hoofdtekst over, tenzij een specifiekere stijl eigen instellingen heeft. De standaardgrootte en vetdruk van koppen en de vaste tekenbreedte van code blijven gelden totdat je ze in het betreffende object aanpast. Lijstinstellingen bepalen de opmaak van tekst en alinea's in lijsten. Nummering, beginnummers en indeling in niveaus volgen de bron. Tabelinstellingen bepalen de opmaak van tekst en alinea's in tabellen. Tabelranden en de structuur van de koprij behouden de standaardopmaak.

Houd het JSON-bestand op maximaal 64 KiB. Neem alleen de instellingen op die je wilt wijzigen. Bij onbekende velden, niet-ondersteunde versies, onjuiste waardetypen of waarden buiten het bereik stopt de Word-export met een foutmelding. Corrigeer de genoemde instelling in word-theme.json en exporteer opnieuw of kies Standaard Word-opmaak. Gebruik dubbele aanhalingstekens rond veldnamen en tekstwaarden. JSON staat geen opmerkingen of afsluitende komma's toe.

Neem tableOfContents op voor een inhoudsopgave in Word. Laat dit object anders weg. Optionele velden zijn title (1 tot 128 tekens op één regel, standaard Inhoudsopgave in de apptaal), minimumLevel (standaard 1), maximumLevel (standaard 3), pageNumbers (standaard true) en pageBreakAfter (standaard true). Kies kopniveaus van 1 tot en met 6. minimumLevel mag niet groter zijn dan maximumLevel. De inhoudsopgave volgt na de begintitel en eventuele herkende ondertitel. Beide blijven buiten de inhoudsopgave. Een gewone Kop 2 blijft erin staan als de stijlen title en subtitle niet allebei zijn gedefinieerd. Bij bundels gelden de uiteindelijke kopniveaus van de export.

De inhoudsopgave bevat links. Werk in Word na het openen of bewerken van het document de hele inhoudsopgave bij om de paginanummers te berekenen.

Met widowControl zorgt Word ervoor dat bovenaan of onderaan een pagina minstens twee regels van een alinea bij elkaar blijven. Met keepLinesTogether blijft de volledige alinea zo mogelijk op één pagina. Met keepWithNext blijft een alinea bij de volgende alinea. Stel deze opties in bij body of bij een bepaalde alineastijl. Word bepaalt de paginering aan de hand van de beschikbare lettertypen en pagina-instellingen bij het openen van het document.

paragraphAfterHeading bevat headingLevels, een niet-lege reeks verschillende getallen van 1 tot en met 6, en firstLineIndent, een getal van 0 tot 720 punten. Stel bijvoorbeeld headingLevels in op [1, 2] en firstLineIndent op 0 om de eerste alinea na Kop 1 of Kop 2 niet te laten inspringen. body.firstLineIndent bepaalt de normale inspringing. Lege alinea's tellen niet mee. Een nieuwe kop vervangt de vorige. Een lijst, tabel, citaat, codeblok, afbeelding of thematische scheiding beëindigt de regel. De regel geldt voor gewone alinea's binnen hetzelfde brondocument. De kopniveaus zijn de Word-niveaus na aanpassingen in de bundel.

Wil je tijdelijke aanduidingen in header of footer gebruiken? Geef dan template op in plaats van text en pageNumber. Een sjabloon mag maximaal 1024 tekens op één regel bevatten. De beschikbare aanduidingen zijn {{title}}, {{subtitle}}, {{author}}, {{heading1}}, {{heading2}}, {{pageNumber}} en {{date}}. Hoofdletters en kleine letters maken verschil. Onbekende aanduidingen en ontbrekende dubbele accolades geven een fout. Word neemt de waarde van text letterlijk over en vervangt daarin geen aanduidingen.

metadata accepteert de optionele tekstvelden title, subtitle en author met elk maximaal 1024 tekens op één regel. De aanduiding voor de titel gebruikt metadata.title of anders de exporttitel. Ondertitel en auteur gebruiken de bijbehorende metagegevens en blijven leeg als die ontbreken. De metagegevens staan los van de alineastijlen title en subtitle en leveren exportgegevens zonder een titelpagina in te voegen of de Markdown te wijzigen. Bij ontbrekende waarden blijft de omringende interpunctie in de sjabloon staan. De datumaanduiding geeft de exportdatum in UTC als YYYY-MM-DD.

De aanduiding pageNumber maakt een PAGE-veld in Word. heading1 en heading2 maken STYLEREF-velden op basis van de geëxporteerde stijlen Kop 1 en Kop 2. In de afdrukweergave zoekt Word eerst de eerste passende kop op de pagina, daarna op eerdere pagina's en vervolgens op latere pagina's. Als het kopniveau ontbreekt, blijft het veld leeg. Word berekent de velden bij de pagina-indeling. Andere leesapps of voorvertoningen kunnen eerder opgeslagen waarden tonen. Werk de velden in Word bij vóór het afdrukken of delen. Titels en ondertitels behouden bij aangepaste opmaak hun kopstructuur en tellen daarom mee bij deze velden.

Alineastijlen accepteren firstLineIndent van 0 tot 720 punten en true of false voor pageBreakBefore, pageBreakAfter, keepWithNext, widowControl en keepLinesTogether. Laat een eigenschap weg om de waarde over te nemen. Met pageBreakAfter komt er na de alinea een pagina-einde. Het object table accepteert geen pageBreakBefore of pageBreakAfter. Binnen tabelcellen worden geen pagina-einden ingevoegd. Met keepWithNext blijft een kop bij de volgende alinea.

De optionele objecten title en subtitle accepteren dezelfde eigenschappen als andere alineastijlen. Definieer beide om het eerste koppenpaar op te maken. Het standaardvoorbeeld en het stijlblad Grootletterdruk laten beide weg.

Stel behavior in thematicBreak in op separator, omit of pageBreak. Vul voor separator bij text 1 tot 128 tekens op één regel in. Laat text bij de andere opties weg. Zonder thematicBreak geldt de algemene instelling Scheidingsteken tussen onderdelen.

header en footer accepteren elk text, pageNumber en alignment. Vul bij text maximaal 1024 tekens letterlijke tekst op één regel in. Met pageNumber (true of false) kun je na de tekst een automatisch Word-paginanummer toevoegen. Neem eventuele spaties op in de tekst, bijvoorbeeld Pagina gevolgd door een spatie. Kies voor alignment uit left, center of right. De standaardwaarde is left.

Stel differentFirstPage in op true om de kop- en voettekst op de eerste pagina leeg te laten. Kop- en voetteksten en paginanummers gelden voor het hele geëxporteerde document, ook bij bundels. De kop- en voetteksten staan 18 punten van de paginarand. Laat hiervoor voldoende ruimte in de marges. Gebruik de aanduidingen voor koppen om hoofdstuktitels te herhalen.

Voorbeeld van het standaardstijlblad:

```json
{
  "version": 1,
  "body": { "font": "Georgia", "size": 12, "color": "202020", "spaceAfter": 8, "lineSpacing": 1.15 },
  "headings": {
    "1": { "font": "Arial", "size": 24, "color": "203864", "bold": true, "spaceBefore": 12, "spaceAfter": 8 },
    "2": { "font": "Arial", "size": 18, "color": "203864", "spaceBefore": 10, "spaceAfter": 6 },
    "3": { "size": 15 },
    "4": { "size": 13 },
    "5": { "size": 12 },
    "6": { "size": 12, "italic": true }
  },
  "quote": { "italic": true, "spaceBefore": 6, "spaceAfter": 6 },
  "code": { "font": "Courier New", "size": 10, "alignment": "left" },
  "list": { "spaceAfter": 4 },
  "table": { "font": "Arial", "size": 11 },
  "page": { "width": 612, "height": 792, "top": 72, "right": 72, "bottom": 72, "left": 72 }
}
```

### PowerPoint-import

Kies Importeer en selecteer het .pptx-bestand om bewerkbare notities van een presentatie te maken. Kies de gewenste inhoud en daarna Importeer als Markdown. Je kunt meerdere presentaties tegelijk selecteren. Elke presentatie wordt een apart document in de huidige map.

Kies of je diatekst, tabellen, afbeeldingen, sprekersnotities, opmaak en links wilt opnemen. Je kunt ook verborgen dia's, decoratieve afbeeldingen, dianummers, datums en kop- en voetteksten opnemen. Voor sprekersnotities met diatitels schakel je Sprekersnotities in en Diatekst, Tabellen en Afbeeldingen uit.

De titel van een titeldia wordt Kop 1. Andere diatitels worden Kop 2. Dia's zonder titel krijgen hun oorspronkelijke dianummer. Sprekersnotities volgen na drie sterretjes op een aparte regel.

Lijsten behouden hun niveaus. Tabellen met samengevoegde cellen worden rijen met labels. Beschikbare afbeeldingsbeschrijvingen blijven behouden. Controleer de volgorde van objecten op dia's met meerdere kolommen.

Gebruik een ontgrendeld .pptx-bestand van maximaal ongeveer 537 MB met maximaal 500 dia's en 4.096 interne onderdelen.

### PowerPoint-export

PowerPoint maakt een breedbeeldpresentatie in .pptx-formaat. Een kop van niveau 1 vóór de eerste dia geeft de presentatie een titel. Inhoud vóór de eerste kop van niveau 2 komt op de titeldia. Elke kop van niveau 2 begint een nieuwe dia met die kop als titel. Diepere koppen en alinea's worden diatekst. Begin sprekersnotities met drie sterretjes op een aparte regel. Ze lopen door tot de volgende kop van niveau 2.

PowerPoint behoudt opsommingen en genummerde lijsten, inclusief sublijsten. Taken worden lijstonderdelen die beginnen met Voltooid of Niet voltooid. Links blijven aanklikbaar, ook in tabelcellen. Citaten worden alinea's met het label Citaat. Codeblokken krijgen een vaste tekenbreedte zonder speciale opmaak voor de syntaxis.

PowerPoint-tabellen worden bewerkbare tabellen met een koprij. Kolomuitlijning, ondersteunde tekstopmaak en links blijven behouden. Tabellen gebruiken het gekozen thema. Tekst loopt binnen een cel door op een nieuwe regel als dat nodig is. Tabellen en omringende tekst blijven in dezelfde volgorde staan als in Markdown. Afbeeldingen waarnaar cellen verwijzen, komen als losse afbeeldingen op de dia. Tabellen in sprekersnotities blijven tekstrijen met labels.

PowerPoint neemt bijgevoegde afbeeldingen uit Bestanden of de fotobibliotheek op, net als PNG-, JPEG- of SVG-afbeeldingen die via een HTTPS-link zijn opgenomen. Alternatieve tekst blijft behouden. SVG-afbeeldingen worden PNG-afbeeldingen met hoge resolutie, met behoud van kleur en transparantie. De app slaat ontbrekende, ongeldige of te grote afbeeldingen over en exporteert de rest van de presentatie wel.

PowerPoint ondersteunt maximaal vier afbeeldingen per dia. Bevat een dia te veel tekst of afbeeldingen of een te brede of hoge tabel? Verdeel de inhoud met een extra kop van niveau 2.

Kies Presentatiethema en Lettertype om de presentatie vorm te geven. De app onthoudt je keuzes voor volgende exports. Het thema bepaalt de kleuren van dia-achtergronden, tekst en links. Afbeeldingen behouden hun kleuren.

## Braille-export

### Braille-export

Kies eBraille voor een braillepublicatie die zich aan de leesregel aanpast, met kopnavigatie en actieve links. Kies Braille Ready Format voor een vaste indeling. De bestandsextensies zijn respectievelijk .ebrl en .brf.

Kies voor eBraille een braillecode en voer de auteur, producent en copyrightdatum in. Geef aan of je het volledige document exporteert. Voer voor de copyrightdatum alleen het jaar, het jaar en de maand, of de volledige datum in, bijvoorbeeld 2026, 2026-04 of 2026-04-17.

Bij de aanvullende eBraille-gegevens kun je onder andere het bronwerk, de uitgever, rechten, het onderwerp, een beschrijving en het onderwijsniveau invullen.

Braille Ready Format maakt een braillebestand met een vaste indeling en de extensie .brf. Kies Brailleleesregel of Brailleafdruk. Een standaardpagina telt 40 cellen per regel en 25 regels per pagina. Kies Aangepaste braillepagina om dit te wijzigen. Opsommingen krijgen opsommingstekens in braille. Tabellen worden rijen met labels. Bij taken staat Voltooid of Niet voltooid. Bij afbeeldingen komt de beschrijving met een label te staan.

Bij een brailleafdruk zet Neem braillepaginanummers op elk paginanummer rechtsonder en houdt de laatste regel daarvoor vrij. Schakel deze optie uit om alle regels voor de inhoud te gebruiken. Stel in de software van je brailleprinter het papierformaat, de marges, de bindmarges en enkelzijdig of dubbelzijdig brailledrukwerk met verspringende punten (interpoint) in.

Bij Braille Ready Format volgt na de linktekst het adres tussen haakjes. Als de linktekst al het adres is, verschijnt het maar één keer. Bij interne links staat alleen de linktekst. In eBraille en EPUB blijven links actief.

Kies voor Unified English Braille, Amerikaans Engels braille (EBAE) of Spaans braille graad 1 of graad 2. Kies voor Duits braille graad 0 (Basisschrift), graad 1 (Vollschrift) of graad 2 (Kurzschrift). In het Duits is graad 0 ongekort, graad 1 gedeeltelijk verkort en graad 2 verkort. Voor Duitse documenten stelt de app eerst graad 1 voor. Voor Nederlandse documenten stelt de app ongekort Nederlands zespuntsbraille voor. Codeblokken behouden hun regeleinden en spaties en gebruiken ongekort braille.

De app onthoudt je braillegraad, de naam van de producent en de laatstgekozen indeling voor Braille Ready Format. Voor een bundel geldt één braillecode, ook als de documenten verschillende brontalen hebben. De paginanummers lopen door in het hele BRF-bestand.

# ghostWriter-Hilfehandbuch

Du kannst dieses Handbuch in der Bibliothek lesen oder über die Taste «ghostWriter-Hilfehandbuch» in der Hilfe öffnen. Deine Bibliothekskopie ist bearbeitbar. Probiere hier ein Markdown-Beispiel aus oder ergänze eigene Notizen.

Wenn du nach dem Bearbeiten «Zurück» wählst, behältst du deine Änderungen mit «Speichern», verwirfst sie mit «Nicht speichern» oder liest und bearbeitest mit «Abbrechen» weiter. Du kannst auch zwischendurch über «Dateiaktionen» > «Jetzt speichern» speichern.

## Markdown und Schreiben

### Erste Schritte mit Markdown

Mit Markdown formatierst du ein Dokument beim Schreiben als einfachen Text. Gib mit wenigen Zeichen eine Überschrift oder eine Liste ein und wähle dann «Rendern», um das formatierte Ergebnis zu lesen.

Drücke zweimal die Eingabetaste, um einen neuen Absatz zu beginnen. Die Leerzeile zeigt Markdown, wo ein Absatz endet und der nächste beginnt.

Setze für eine Überschrift ein Nummernzeichen und ein Leerzeichen vor den Text, etwa # Besprechungsnotizen. Innerhalb dieses Abschnitts könntest du ## Entscheidungen und ## Nächste Schritte verwenden. Jedes weitere Nummernzeichen führt eine Ebene tiefer, bis zur Überschriftenebene 6.

Setze für Fettschrift zwei Sternchen vor und hinter ein Wort, für Kursivschrift je eines. Beginne eine Liste mit einem Bindestrich und einem Leerzeichen für Aufzählungen oder mit 1. und einem Leerzeichen für nummerierte Einträge.

Du kannst Formatierungen auch über «Einfügen» auswählen. Kopierbare Beispiele findest du unter «Dateiaktionen» > «Markdown-Referenz».

### Dokumente erstellen und öffnen

Wähle in der Bibliothek «Neu», um ein Dokument im aktuellen Ordner zu erstellen. Um zu einem geschriebenen Text zurückzukehren, wähle seinen Namen in der Bibliothek.

Wähle «Neuer Ordner», um am aktuellen Ort einen Ordner zu erstellen. Dabei kannst du festlegen, wie darin erstellte Dokumente benannt werden. Gib den Ordnernamen ein und wähle eine Option unter «Neue Dokumente».

«App-Einstellung verwenden» übernimmt deine Auswahl unter «Beim Erstellen eines Dokuments» in den Einstellungen.

Bei «Namen eingeben» gibst du für jedes neue Dokument in diesem Ordner einen Namen ein.

«Heutiges Datum verwenden» benennt jedes neue Dokument in diesem Ordner mit dem aktuellen Datum.

Du kannst dies jederzeit ändern. Öffne die Ordneraktionen und wähle «Einstellungen für neue Dokumente».

Um eine vorhandene Datei zu übernehmen, öffne den gewünschten Zielordner und wähle «Importieren». Du kannst Markdown-, Text-, Word- oder PowerPoint-Dateien auswählen. Word- und PowerPoint-Dateien werden zu Markdown-Dokumenten. Ist ein Dateiname schon vergeben, erhält die importierte Kopie eine Nummer.

Wenn du eine einzelne Datei importierst, öffnet ghostWriter sie im Editor. Falls eine Meldung zum Import erscheint, bestätige sie, um mit der Bearbeitung zu beginnen. Wenn du mehrere Dateien importierst, wähle in der Bibliothek die Datei aus, die du öffnen möchtest.

Markdown-, Text- und Word-Dateien dürfen für den Import höchstens 128 MiB gross sein. Teile grössere Dokumente vor dem Import in kleinere Dateien auf.

Wähle in der Hilfe «Hilfedateien wiederherstellen» und dann «Wiederherstellen», um deiner Bibliothek neue Kopien der Hilfe- und Willkommensdateien in der aktuellen App-Sprache hinzuzufügen. Ist ein Dateiname schon vergeben, erhält die neue Kopie eine Nummer.

### Schreiben und Bearbeiten

Du kannst beim Schreiben «Einfügen» verwenden oder bereits geschriebene Wörter auswählen und formatieren. Um etwa «Tagesordnung» mit einer Website zu verlinken, wähle das Wort und dann «Einfügen» > «Link». Es wird als Linktext übernommen. Gib die Webadresse als Ziel ein.

Um Informationen in einer Tabelle anzuordnen, wähle unter «Einfügen» die Option «Tabelle» und gib die Spalten- und Zeilenanzahl ein. Zähle die Kopfzeile als erste Zeile mit. Für einen Terminplan mit Kopfzeile und drei Terminen gibst du vier Zeilen an.

Öffne «Dateiaktionen», um zu speichern, zu teilen, Text zu suchen und zu ersetzen oder Markdown-Syntax nachzuschlagen. Dabei wird die Tastatur ausgeblendet. Mit «Abbrechen» schliesst du den Dialog.

Wenn dir jemand eine Zeilennummer zum Prüfen nennt, wähle «Dateiaktionen» > «Zu Zeile springen». Gib die Nummer ein und wähle «Springen», um den Cursor in diese Zeile zu setzen.

### Listen und Einzüge

Wenn automatische Listen aktiviert sind, setzt die Eingabetaste nach einem Aufzählungspunkt, einer Nummer oder einer Aufgabe die Liste fort. Drücke die Eingabetaste auf einem leeren Listeneintrag, um die Liste zu beenden.

Verwende «Einrücken» und «Ausrücken» oberhalb der Bildschirmtastatur, um die Verschachtelungsebene der aktuellen oder ausgewählten Zeilen zu ändern. Unter «Einstellungen» > «Bearbeitung» wählst du Tabulatoren, zwei oder vier Leerzeichen.

### Gliederung und formatierte Vorschau

Die Gliederung zeigt deine Überschriften in Dokumentreihenfolge mit ihren Ebenen. Wenn du Besprechungsnotizen schreibst und eine Entscheidung ergänzen möchtest, wähle «Gliederung» und dann deine Überschrift «Entscheidungen». Der Cursor springt dorthin, damit du weiterschreiben kannst.

Wähle «Rendern», um das formatierte Dokument zu lesen. Du kannst durch Überschriften navigieren, Tabellen lesen oder einer Fussnote folgen und zum ursprünglichen Satz zurückkehren.

### HTML und CSS in deinem Dokument

Schreibe HTML zusammen mit Markdown und wähle dann «Rendern», um das Ergebnis zu prüfen. Du kannst Überschriften, Absätze, Hervorhebungen, Links, Bilder, Listen, Tabellen, tiefgestellten und hochgestellten Text sowie aufklappbare Details-Abschnitte verwenden. Setze HTML-Beispiele zwischen Gravis oder in einen Codeblock zwischen drei Gravis, damit der Code selbst angezeigt wird.

Füge einen style-Block für CSS hinzu oder verwende ein style-Attribut an einem HTML-Element:

```html
<style>
h2 { color: navy; }
</style>

<h2>Meine Überschrift</h2>
<p style="font-style: italic;">Ein gestalteter Absatz.</p>
```

Wähle unter «Dateiaktionen» den «Grundstil». «Standard» verwendet eine neutrale Gestaltung, «ghostWriter» die Dokumentgestaltung der App und «Keine» die Standardeinstellungen des Browsers. Dein eigenes CSS wird nach dem gewählten Stylesheet angewendet, wobei die üblichen CSS-Vorrangregeln gelten. Speichere die Auswahl und wähle dann «Rendern», um das Ergebnis zu prüfen. Diese Auswahl legt auch den voreingestellten Stil für den HTML-Export fest.

Style-Blöcke erscheinen weder als Dokumenttext noch als Überschriften. Eine Markdown-Überschrift der Ebene 1 oder eine h1-Überschrift in HTML liefert den sichtbaren Dokumenttitel. Wenn beides fehlt, wird der Dokumentname verwendet. Die Gliederung enthält auch deine HTML-Überschriften.

Verwende <details> mit einem <summary>-Element, um einen aufklappbaren Abschnitt zu erstellen. Das <summary>-Element enthält den Titel des Abschnitts. Der übrige Inhalt erscheint, wenn du den Abschnitt in der gerenderten Ansicht aufklappst.

Skripte, Event-Handler, eingebettete Webseiten und Formularsteuerelemente werden in gerenderten Dokumenten nicht unterstützt. Verwende gewöhnliche HTML-Elemente für die Struktur und CSS für die Gestaltung.

### Bilder und Beschreibungen

Wähle «Einfügen» und dann «Bild aus Dateien» oder «Bild aus der Fotomediathek», um ein Bild anzuhängen. Beschreibe im Alternativtext, was das Bild vermittelt, oder kennzeichne es als dekorativ, wenn es keine Informationen hinzufügt. Das Bild wird beim Dokument gespeichert und in dessen Markdown referenziert.

Wenn du ein Bild anhängst oder Bilder aus Word oder PowerPoint importierst, speichert ghostWriter sie in einem Ordner neben deiner Markdown-Datei. Die Bilder zu Garten.md liegen zum Beispiel im Ordner Garten-images. Wenn du das Dokument in der App «Dateien» verschiebst oder kopierst, verschiebe oder kopiere auch den Bilderordner und behalte seinen Namen bei.

Nach einem Import aus Word oder PowerPoint steht an der Stelle eines Bildes zum Beispiel `![Rote Rose][image-1]`. Im ersten Klammerpaar steht die Bildbeschreibung. Das zweite verweist auf eine Zeile am Ende des Dokuments, zum Beispiel `[image-1]: Garten-images/rose.jpg`. Dieser relative Pfad bedeutet, dass ghostWriter ausgehend vom Ordner mit Garten.md im Unterordner Garten-images nach rose.jpg sucht.

«Bild aus dem Web» fügt einen Link zu einem Bild mit einer http://- oder https://-Adresse ein. Beim Rendern kann diese Website kontaktiert werden. Das Bild bleibt von ihrer Verfügbarkeit abhängig.

Wähle «Taktile Grafik» für eine SVG-, PNG- oder JPG-Datei, die für die taktile Darstellung vorbereitet wurde. Füge eine Beschreibung hinzu, damit die Bedeutung der Grafik verständlich ist.

Angehängte Bilder dürfen jeweils bis zu 10 MiB gross sein und bis zu 40 Megapixel haben. Verkleinere grössere Bilder vor dem Einfügen.

### Fussnoten

Eine Fussnote bietet Platz für eine Quelle oder eine Randbemerkung, während der Satz gut lesbar bleibt. Setze den Cursor an die gewünschte Verweisstelle, wähle «Einfügen» > «Fussnote», gib den Text ein und wähle «Einfügen». Die erste Fussnote fügt am Dokumentende die Überschrift «Fussnoten» hinzu. Du kannst sie umbenennen und die Definitionen darunter bearbeiten. Der Cursor bleibt direkt hinter dem Verweis, damit du weiterschreiben kannst.

Du kannst Fussnoten auch selbst eingeben. Ergänze etwa [^map] nach einer Wegbeschreibung. Schreibe auf einer eigenen Zeile [^map]: Route anhand des städtischen Wanderplans geprüft. Der Bezeichner verbindet die Wegbeschreibung mit ihrer Quelle. Für längere Fussnoten rückst du jede Folgezeile um vier Leerzeichen oder einen Tabulator ein.

In der gerenderten Ansicht, in HTML und in EPUB führt ein Verweis zum Eintrag in der nummerierten Fussnotenliste. Wird die erste Fussnote zweimal zitiert, heissen ihre Verweise 1a und 1b. Um beim zweiten Verweis weiterzulesen, wähle den Rückpfeil mit der Beschriftung 1b. Sein Linkname lautet «Zurück zu 1b». PDF sammelt Fussnoten am Ende jedes Quelldokuments. Word setzt bearbeitbare Fussnoten auf die Seite mit dem ersten Verweis. Beim Zusammenführen mehrerer Dokumente beziehen sich die Bezeichner jeweils auf die Fussnoten ihres eigenen Dokuments.

## Bibliothek und Speicher

### Speichern und Speicherorte

ghostWriter speichert deinen Text nach einer Schreibpause und beim Wechsel in den Hintergrund. Mit «Dateiaktionen» > «Jetzt speichern» speicherst du sofort. Das Hilfehandbuch fragt beim Verlassen nach, ob du Änderungen speichern möchtest.

Unter «Einstellungen» > «Dateien» > «Dokumentspeicher» wählst du zwischen diesem Gerät und iCloud. Öffne den ghostWriter-Ordner in «Dateien», um auf deine Markdown-Dateien zuzugreifen. Mit «Importieren» kopierst du Dokumente von einem anderen Dateien-Anbieter.

### Dokumente finden und organisieren

Wenn du dich an eine Formulierung aus einem Dokument erinnerst, gib sie in die Bibliothekssuche ein. Die Suche durchsucht sowohl Dateinamen als auch Dokumentinhalte.

Mit «Sortieren» wählst du «Sortieren nach» und «Sortierreihenfolge». Die Bibliothek und jeder Ordner speichern ihre eigene Sortierung. «Zuletzt geöffnet» sortiert danach, wann Dokumente zuletzt im Editor geöffnet wurden.

Wähle die manuelle Sortierung, um Objekte selbst anzuordnen. Wenn die Suche leer ist und mindestens zwei Objekte vorhanden sind, wähle «Bearbeiten», verschiebe die Objekte mit den Sortiersteuerelementen und wähle «Bearbeitung beenden». Ordner und nicht angeheftete Dokumente können gemeinsam angeordnet werden.

«Anheften» hält Dokumente am Anfang der Dokumentgruppe. Bei manueller Sortierung kannst du angeheftete Dokumente innerhalb ihrer eigenen Gruppe anordnen.

Halte eine Datei oder einen Ordner gedrückt, um die Aktionen zu öffnen, oder verwende die VoiceOver-Aktionen. Dazu gehören Umbenennen, Verschieben und Löschen. Dateien bieten ausserdem Aktionen wie Duplizieren und Teilen.

«Löschen» verschiebt ein Objekt nach «Gelöscht». «Wiederherstellen» bringt es in seinen vorherigen Ordner zurück, sofern dieser noch existiert, andernfalls nach «Dokumente». Beim Löschen und Wiederherstellen eines Ordners bleibt sein Inhalt zusammen. Endgültig gelöschte Objekte lassen sich nicht wiederherstellen.

### Wortanzahl der Datei

Wähle in den Dateiaktionen «Wortanzahl», um Wörter, Sätze und Zeichen zu zählen. Zeichen umfassen Markdown-Zeichen, Leerzeichen und Zeilenumbrüche. Du kannst jede Datei einzeln zählen, auch wenn sie von Zusammenstellungen ausgeschlossen ist.

### Ordnerstatistik

Um den Umfang mehrerer Dokumente zu prüfen, wähle in ihren Ordneraktionen «Gesamte Wortanzahl». Die Summe umfasst Markdown-Dateien in Unterordnern und berücksichtigt deine gespeicherte Auswahl für Zusammenstellungen. Das Ergebnis zeigt Wörter, Sätze, Zeichen und die Anzahl gezählter Dokumente.

Wähle «Abbrechen», um die Zählung zu beenden. Ein «Teilergebnis» nennt alle Dateien, die die App nicht lesen konnte.

### Touch-Gesten

Wische auf einem Dokument nach links für «Teilen» und «Löschen» oder nach rechts für «Anheften» und «Loslösen». Nach einem fehlgeschlagenen Download erscheint «Download wiederholen».

Wische auf einem Ordner nach links für «Verschieben» und «Löschen» oder nach rechts für «Umbenennen». Halte ein Objekt gedrückt, um sein vollständiges Aktionsmenü zu öffnen.

## Bedienungshilfen und Einstellungen

### VoiceOver

Wähle unter «Einstellungen» > «VoiceOver-Einstellungen» die «Editor-Ausführlichkeit». «Knapp» sagt Listenänderungen, Einzüge und Einfügeaktionen an. «Ausführlich» sagt zusätzlich abgeschlossene Markdown-Strukturen an. Wähle «Aus», um diese Bearbeitungsansagen zu deaktivieren.

Mit «Ausführlichkeit der Dateiliste» wählst du «Erstellungsdaten», «Änderungsdaten» und «Zusammenstellungsstatus» für Bibliothekszeilen. Der Zusammenstellungsstatus zeigt ein eingekreistes Häkchen oder Minus und meldet «In Zusammenstellungen eingeschlossen» oder «Von Zusammenstellungen ausgeschlossen».

Aktiviere «Überschriftennavigation durch Wischen», um im Editor zwischen Überschriften zu wechseln. Wenn die Drei-Finger-Gesten verfügbar sind, wische nach rechts zur nächsten oder nach links zur vorherigen Überschrift. Die Braille-Bildschirmeingabe verwendet eigene Gesten.

Öffne die VoiceOver-Aktionen einer Datei, eines Ordners oder der Überschrift eines geöffneten Ordners, um dessen Befehle aufzurufen.

### Tastaturkurzbefehle

Aktiviere unter «Bearbeitung» in den Einstellungen die Tastaturkurzbefehle, um die Befehle der App mit einer Hardwaretastatur zu verwenden.

In der Bibliothek erstellt Befehlstaste-N ein Dokument, Befehlstaste-Umschalttaste-I importiert Dateien und Befehlstaste-Komma öffnet die Einstellungen.

Verwende im Editor Befehlstaste-S für «Jetzt speichern», Befehlstaste-Umschalttaste-F für «Suchen und Ersetzen», Befehlstaste-R zum Rendern, Befehlstaste-Umschalttaste-O für die Gliederung, Befehlstaste-Umschalttaste-I zum Einfügen, Befehlstaste-Umschalttaste-J für «Zu Zeile springen» und Befehlstaste-W zum Schliessen des Editors.

Drücke Escape, um die Editor-Tastatur auszublenden.

### Einstellungen

Wähle unter «Beim Öffnen der App», wo du beginnen möchtest. Du kannst die Bibliothek öffnen, ein neues Dokument erstellen oder im letzten Dokument weiterschreiben. «Beim Erstellen eines Dokuments» legt die voreingestellte Namensvergabe fest.

Unter «Bearbeitung» wählst du «Einzüge», «Automatische Listen» und «Tastaturkurzbefehle». Unter «Darstellung» wählst du «Erscheinungsbild» und «Editor-Schriftart».

Aktiviere «Statusleiste» und wähle mit «Statusleiste anpassen» die Informationen unter dem Editor. Aktiviere «Sätze», um die Satzanzahl anzuzeigen. Mit «Render-Ton» erklingt beim Rendern ein Ton.

Unter «Export» wählst du «Typografische Zeichensetzung verwenden» und «Abschnittstrenner». Mit «eBraille-Standardwerte festlegen» speicherst du Metadaten für neue Exporte.

## Teilen und Zusammenstellungen

### Ein Dokument teilen

Wähle im Editor «Dateiaktionen» > «Teilen» und dann ein Exportformat. Wenn die Ausgabe bereit ist, wähle im Teilen-Dialog eine App oder «In Dateien sichern». Auch die Dateiaktionen der Bibliothek bieten das Teilen an.

Wähle «Markdown», um den Quelltext weiterzubearbeiten, «Einfacher Text» für Text ohne Markdown-Zeichen, «HTML» für ein Webdokument, «Word-Dokument» für eine Word-Datei oder «PDF» für feste Seiten. EPUB ist ein E-Book mit anpassbarem Layout, PowerPoint eine Präsentation. eBraille und Braille Ready Format liefern Braille-Ausgaben.

Um mehrere Dokumente in einer Ausgabe zusammenzuführen, verwende «Zusammenstellung exportieren …» für ihren Ordner.

### Zusammenstellung exportieren

Eine Zusammenstellung vereint mehrere Dokumente in einer Datei. Du kannst zum Beispiel jede Besprechung in einer eigenen Datei festhalten und die Monatsnotizen als eine PDF-Datei teilen. Wähle «Zusammenstellung exportieren …» im Kontextmenü oder in den VoiceOver-Aktionen des Ordners. In einem geöffneten Ordner kannst du seine Überschriftsaktionen verwenden. Gib einen Namen für die Exportdatei ein und wähle ein Format.

Wähle mit den Schaltern unter «Dateien und Ordner» die Inhalte aus. Klappe einen Ordner auf, um einzelne Objekte darin auszuwählen. Schalte einen Ordner aus, um seinen gesamten Inhalt bei diesem Export wegzulassen. Beim erneuten Einschalten wird deine Einzelauswahl wiederhergestellt.

Die anfängliche Reihenfolge stammt aus der gespeicherten manuellen Sortierung, unabhängig von der aktuellen Bibliothekssortierung oder angehefteten Dokumenten. Wähle «Bearbeiten», um Dateien und Ordner umzuordnen, und dann «Bearbeitung beenden», um zur Auswahl zurückzukehren. Beim Verschieben eines Ordners wird sein Inhalt gemeinsam verschoben. Diese Änderungen gelten nur für diesen Export.

Um eine Auswahl für zukünftige Exporte zu speichern, verwende «Von Zusammenstellungen ausschliessen» oder «In Zusammenstellungen einschliessen» in den Bibliotheksaktionen einer Datei oder eines Ordners, den Überschriftsaktionen eines geöffneten Ordners oder den Dateiaktionen des Editors. Diese gespeicherten Ausschlüsse gelten auch für die Wort-, Satz- und Zeichenanzahl von Ordnern. Ein direkt exportierter Ordner bildet immer den Umfang des Exports, auch wenn er von Zusammenstellungen seines übergeordneten Ordners ausgeschlossen ist.

Jedes Dokument verwendet seine erste Überschrift der Ebene 1 auf oberster Gliederungsebene als Titel. Einleitender Text bleibt vor dieser Überschrift. Gibt es keine solche Überschrift, wird der Dateiname als Titel verwendet. Fussnotenbezeichner gehören zu dem Dokument, in dem du sie geschrieben hast. Zwei Dateien können daher [^source] für unterschiedliche Fussnoten verwenden.

Word und PDF bieten «Jedes Dokument auf einer neuen Seite beginnen». Schalte die Option aus, um die Dokumente fortlaufend anzuordnen. In Word trennt ein leerer Absatz die Dokumente, als würdest du dazwischen zweimal die Eingabetaste drücken.

«Überschriftenstruktur der einzelnen Dokumente beibehalten» erhält die Überschriftenebenen jedes Dokuments. Schalte die Option aus, um nur den Titel des ersten Dokuments auf Ebene 1 zu belassen und alle übrigen Überschriften eine Ebene tiefer einzuordnen. Ebene 6 bleibt Ebene 6, sodass ursprüngliche Überschriften der Ebenen 5 und 6 auf derselben Ebene landen können. Die Option ist für Word, PDF, HTML, Markdown, EPUB und eBraille verfügbar.

Wähle die Optionen für dein Format und dann «Exportieren und teilen …». Der Fortschritt zeigt das aktuelle Dokument und die Anzahl der vorbereiteten Dokumente einschliesslich erforderlicher iCloud-Downloads. Anschliessend erstellt die App die Ausgabe und öffnet den Teilen-Dialog. «Abbrechen» beendet den Export. Kann ein Dokument oder eine verknüpfte Datei nicht gelesen werden, meldet die App einen Fehler.

Wenn die Ausgabe als ZIP-Datei vorliegt, entpacke sie vor dem Öffnen des Dokuments und bewahre die entpackten Dateien zusammen auf, damit verknüpfte Bilder und Anhänge verfügbar bleiben. Die formatspezifischen Hilfethemen erklären Word-Stile, Präsentationsstruktur, E-Book-Ausgabe und Braille-Einstellungen.

### Typografische Zeichensetzung beim Export

Aktiviere «Einstellungen» > «Export» > «Typografische Zeichensetzung verwenden», um gerade Anführungszeichen und Apostrophe in typografische Zeichen und drei Punkte in ein Auslassungszeichen (…) umzuwandeln. Dies gilt für Einzel- und Zusammenstellungsexporte in allen Formaten.

Code, Linkziele und Bildpfade bleiben unverändert. Vorhandene typografische Anführungszeichen und Auslassungszeichen bleiben erhalten. Striche und Folgen aus vier oder mehr Punkten werden nicht umgewandelt. Bei Braille-Ausgaben wird die Zeichensetzung vor der Übersetzung umgewandelt.

Prüfe das Ergebnis vor der Veröffentlichung. Die Umwandlung deutet Satzzeichen anhand des umgebenden Texts und kann ungewöhnliche Zitate, führende Apostrophe, Abkürzungen oder Masszeichen falsch interpretieren. Prüfe bei mehrsprachigen Texten den Stil der Anführungszeichen und die Abstände.

Beim Markdown-Export kann diese Option auch die Schreibweise und Abstände der Markdown-Syntax ändern. Lass sie ausgeschaltet, wenn du eine unveränderte Kopie des Markdown-Quelltexts eines einzelnen Dokuments benötigst.

### Text-, PDF- und E-Book-Formate

Markdown erhält die bearbeitbare Markdown-Syntax. Eine Zusammenstellung vereint die Quellen in vereinheitlichtem Markdown, wodurch sich Syntax und Abstände ändern können. Werden Anhänge in einer ZIP-Datei mitgeliefert, entpacke sie und bewahre die Dateien zusammen auf.

Einfacher Text entfernt die Markdown-Syntax und erhält eine lesbare Struktur. Überschriften der Ebenen 1 und 2 werden unterstrichen, tiefere Überschriften nennen ihre Ebene. Listen behalten Aufzählungszeichen und Nummern, Tabellen werden zu ausgerichteten Spalten.

«Einstellungen» > «Export» > «Abschnittstrenner» ersetzt horizontale Linien in Markdown beim Export als einfacher Text oder Word durch die gewählte Verzierung. «Keine» lässt sie weg. Einfacher Text zentriert die Zeichen mit Leerzeichen innerhalb von 72 Spalten. Ihre Darstellung hängt von der Schriftart und der verwendeten Lese-App ab.

Aktiviere beim HTML- oder PDF-Export «Inhaltsverzeichnis», bevor du «Exportieren und teilen …» wählst. Der Schalter ist standardmässig ausgeschaltet und steht auch für Zusammenstellungen bereit. Das Verzeichnis verwendet alle nicht leeren Überschriftenebenen in ihrer endgültigen Exportreihenfolge. Der einleitende Titel wird ausgelassen. Bleiben keine Einträge übrig, entfällt das Verzeichnis. HTML setzt nach dem einleitenden Titel ein zugeklapptes Inhaltsverzeichnis ein. Aktiviere seine Titelzeile, um die verschachtelten Überschriftenlinks ein- oder auszublenden. PDF ergänzt verlinkte Einträge mit endgültigen Seitenzahlen und beginnt den übrigen Inhalt nach dem Verzeichnis auf einer neuen Seite. Eine folgende Überschrift der Ebene 2 ist in diesen Formaten ein gewöhnlicher Verzeichniseintrag.

HTML erhält die Dokumentstruktur, bettet unterstützte angehängte Bilder ein und behält Bildbeschreibungen bei. Wähle im HTML-Stilwähler «Keine», um das Stylesheet der App wegzulassen, «Standard» für eine einfache Gestaltung oder «ghostWriter» für die Gestaltung der App. Der ghostWriter-Stil folgt der hellen oder dunklen Darstellung des Lesegeräts. «Standard» und «ghostWriter» enthalten ihre Gestaltung in der Exportdatei und funktionieren offline. Die Textgrösse richtet sich nach der App, in der die Datei geöffnet wird.

Wähle unter «HTML-Ausgabe» die Option «Vollständiges Dokument» für eine eigenständige Webseite oder «Nur Inhalt» zum Einfügen in eine vorhandene Seite. «Nur Inhalt» lässt den Dokumentrahmen und das Stylesheet der App weg. Deine style-Blöcke und Inline-Stile bleiben erhalten. «HTML-Quelltext kopieren» und «Exportieren und teilen …» verwenden beide diese Auswahl. Bilder aus dem Web bleiben mit ihren ursprünglichen Adressen verknüpft. Überschriftenlinks funktionieren mit und ohne Inhaltsverzeichnis.

Vollständige HTML-Exporte platzieren deine style-Blöcke im head-Bereich nach einem gegebenenfalls gewählten App-Stylesheet. «Keine» behält dein CSS bei und lässt das Stylesheet der App weg. EPUB behält unterstütztes HTML und dein CSS ebenfalls bei. Die Darstellung hängt von der Lese-App ab. Bei Zusammenstellungen gelten deine Stile für das gesamte zusammengeführte Dokument.

Wähle «HTML-Quelltext kopieren», um die gewählte HTML-Ausgabe einschliesslich ihrer Tags als einfachen Text zu kopieren. Dabei werden der gewählte Stil und die Einstellung für das Inhaltsverzeichnis berücksichtigt. Füge den Text in einen Code-Editor oder ein Feld für HTML-Quelltext ein. Wähle «Exportieren und teilen …», um die HTML-Datei zu speichern oder zu teilen. Eingebettete Bilder werden mitkopiert, separate verlinkte Anhänge jedoch nicht. Verwende die exportierten Dateien, wenn du diese Anhänge benötigst.

PDF erstellt getaggte, feste Seiten mit Überschriften, Listen, Tabellen und Bildbeschreibungen. Die Seiten verwenden das Format US Letter mit Rändern von einem Zoll. Überschriften bleiben beim folgenden Text, und Tabellenzeilen werden nicht getrennt.

Bei einseitigen PDFs unter macOS kann VoiceOver nach dem Aktivieren eines Fussnotenlinks oder Rücklinks auf dem Ausgangslink bleiben oder in die Nähe des Ziels springen. Die Navigation zur genauen Fussnote oder Verweisstelle ist unzuverlässig.

EPUB erstellt ein E-Book mit anpassbarem Layout, Überschriftennavigation und aktiven Links. Informationen zu Braille-Publikationen findest du unter «Braille-Exporte».

Exporte als Word, PDF, PowerPoint, einfacher Text und Braille verwenden die Dokumentstruktur anstelle des CSS-Layouts. Sie erhalten unterstützte Überschriften, Absätze, Hervorhebungen, Links, Listen, Tabellen und Bildbeschreibungen. Aufklappbare Details-Abschnitte werden zu gewöhnlichen Abschnitten: Der Titel des Abschnitts wird zur Überschrift, und der gesamte Inhalt wird übernommen, auch wenn der Abschnitt in der gerenderten Ansicht zugeklappt ist. Verschachtelte Details-Abschnitte werden zu tieferen Unterabschnitten, bis zur Überschriftenebene 6. CSS-Farben, Positionierungen und andere visuelle Regeln werden nicht in diese Formate übertragen.

## Word und PowerPoint

### Word-Dokumente importieren

Wähle in der Bibliothek «Importieren» und eine .docx-Datei aus. Überschriften, Listen, Tabellen, Zitate, Code, Links und Fussnoten werden in Markdown umgewandelt. Fett, kursiv, durchgestrichen und unterstrichen werden übernommen. Unterstreichungen verwenden das <u>-Tag.

Die importierte Kopie behält Fussnotenverweise im Text und sammelt ihre Definitionen am Ende. Nachverfolgte Änderungen erscheinen so, als wären sie angenommen worden.

Angehängte Bilder werden mit ihren Beschreibungen neben der Markdown-Datei gespeichert. Fehlt eine Beschreibung, nennt das Importergebnis das Bild, damit du sie ergänzen kannst.

Verknüpfte Bilder einer Word-Datei müssen im selben Ordner wie diese Datei oder in einem ihrer Unterordner liegen. Lege die Bilder vor dem Import dort ab oder bette sie in das Word-Dokument ein.

### Word-Export

Um dein geöffnetes Dokument zu exportieren, wähle «Dateiaktionen» > «Teilen» > «Word-Dokument». Zum Zusammenführen mehrerer Dokumente wähle bei einem Ordner «Zusammenstellung exportieren …» und dann «Word-Dokument». Wenn die Datei bereit ist, teile sie oder wähle «In Dateien sichern».

Du kannst mit der in Markdown angelegten Struktur weiterarbeiten. Nutze die Überschriftennavigation von Word, um zwischen Abschnitten zu wechseln, bearbeite Listeneinträge oder füge Tabellenzeilen hinzu. Die erste Zeile enthält die Spaltenüberschriften. Links und Textformatierung bleiben erhalten. Zitate und Codeblöcke haben eigene Absatzstile.

Aufgabeneinträge beginnen mit «Erledigt» oder «Nicht erledigt». Markdown-Fussnoten werden zu bearbeitbaren Word-Fussnoten. Wiederholte Verweise zeigen auf dieselbe Fussnote.

Unter «Einstellungen» > «Export» > «Abschnittstrenner» wählst du eine zentrierte Verzierung für horizontale Linien in Markdown wie --- auf einer eigenen Zeile. «Keine» lässt den Abschnittstrenner weg. Dieselbe Auswahl gilt für einfachen Text und Zusammenstellungen, sofern das gewählte Word-Stylesheet kein thematicBreak vorgibt.

Wähle beim Export «Word-Stylesheet», um ein benanntes JSON-Stylesheet anzuwenden.

### Word-Stylesheet

Mit einem Word-Stylesheet verwendest du Formatierungen für mehrere Dokumente wieder. Zum Beispiel kannst du Handzettel mit grösserer Schrift und grösserem Zeilenabstand gestalten. Wähle beim Export eines Dokuments oder einer Zusammenstellung im Word-Stylesheet-Wähler «Grossdruck», «Standardausgabe für Word» oder dein eigenes Stylesheet. Die Auswahl gilt auch für den nächsten Word-Export.

Um ein eigenes Stylesheet hinzuzufügen, öffne zuerst die Word-Exportoptionen. Öffne in «Dateien» den Ordner «Word Stylesheets» deines aktiven ghostWriter-Speichers und lege deine JSON-Datei dort ab. Gib ihr einen Namen, den du im Wähler wiedererkennst. Du kannst auch eine vorhandene word-theme.json-Datei verwenden.

Der Export prüft die Dateien und erklärt ungültige oder nicht verfügbare Optionen. Behebe das gemeldete Problem oder wähle die Standardausgabe für Word. Eine ausgewählte Datei wird beim Export erneut gelesen, damit Änderungen beim nächsten Export wirksam werden.

Optionale Definitionen für title und subtitle formatieren nur eine einleitende Überschrift der Ebene 1, auf die unmittelbar eine Überschrift der Ebene 2 folgt. Leerzeilen sind erlaubt. Beide Definitionen müssen vorhanden sein. Erfüllt das Paar diese Bedingungen, liefert die Überschrift der Ebene 1 den Titel, auch wenn der Dateiname anders lautet. Dazwischenliegender Inhalt, eine fehlende Definition oder eine fehlende Überschrift belässt beide Überschriften in der Standardformatierung. Für Struktur und Überschriftennavigation bleiben es Word-Überschriften der Ebenen 1 und 2.

In Zusammenstellungen kann nur das erste Quelldokument das einleitende Titel-Untertitel-Paar liefern. «Überschriftenstruktur der einzelnen Dokumente beibehalten» muss aktiviert sein. Verwende dafür Überschriften aus dem Quelltext.

Ein Stylesheet kann den allgemeinen Abschnittstrenner für Word überschreiben sowie Absatzeinzüge, Seitenumbrüche, Kopf- und Fusszeilen und Seitenzahlen festlegen. Einfacher Text verwendet weiterhin den allgemeinen Abschnittstrenner. Schriftarten werden nicht eingebettet. Word ersetzt möglicherweise eine nicht verfügbare Schriftart.

#### Word-Stylesheet-Referenz

Jedes Stylesheet muss version mit der Zahl 1 enthalten. Optionale Felder auf oberster Ebene sind body, headings, quote, code, list, table, page, title, subtitle, thematicBreak, header, footer, differentFirstPage, paragraphAfterHeading, metadata und tableOfContents. Beachte die genauen Feldnamen und ihre Gross- und Kleinschreibung. Das Objekt headings akzeptiert die Schlüssel 1 bis 6 in Anführungszeichen, um die resultierenden Word-Überschriftenebenen nach eventuellen Änderungen durch die Zusammenstellung zu gestalten.

Die Objekte body, die einzelnen Überschriften, quote, code, list und table akzeptieren font, size, color, bold, italic, spaceBefore, spaceAfter, lineSpacing und alignment. font ist ein Name wie Georgia oder Arial mit 1 bis 128 Zeichen ohne Steuerzeichen. size reicht von 1 bis 200 Punkt und wird auf den nächsten halben Punkt gerundet. color besteht aus sechs Hexadezimalziffern ohne #, etwa 203864. bold und italic sind true oder false ohne Anführungszeichen.

spaceBefore und spaceAfter legen den Absatzabstand von 0 bis 720 Punkt fest. Verwende in JSON genau diese Schreibweisen mit kleinem s am Anfang. lineSpacing ist ein Faktor von 0.5 bis 5, etwa 1.5 für eineinhalbfachen Zeilenabstand. alignment ist left, center, right oder justify in Anführungszeichen. Abstände und Ausrichtung in code gelten für Codeblock-Absätze. Inline-Code verwendet nur die Einstellungen für Schriftart, Grösse, Farbe, fett und kursiv.

Das Objekt page akzeptiert width, height, top, right, bottom und left, jeweils in Punkt. Ein Zoll entspricht 72 Punkt. Breite und Höhe müssen jeweils zwischen 144 und 1584 Punkt liegen. Jeder Rand muss zwischen 0 und 720 Punkt liegen. Für den Inhalt müssen mindestens 72 Punkt in Breite und Höhe verbleiben. Ohne Seiteneinstellungen verwendet Word das Format US Letter mit 612 mal 792 Punkt und 72 Punkt breiten Rändern. Absatz- und Seitenmasse werden auf das nächste Zwanzigstel eines Punkts gerundet.

Absatzstile übernehmen die Einstellungen des Fliesstexts, sofern der jeweilige Stil keine eigene Einstellung vorgibt. Die üblichen Überschriftengrössen, fetten Überschriften und die Festbreitenschrift für Code bleiben erhalten, sofern sie nicht im jeweiligen Objekt überschrieben werden. Listeneinstellungen gestalten Listentext und Absätze. Nummerierung, Startnummern und Verschachtelung folgen weiterhin dem Quelltext. Tabelleneinstellungen gestalten Text und Absätze in Tabellen. Tabellenrahmen und die Struktur der Kopfzeile behalten die Standarddarstellung.

Die JSON-Datei darf höchstens 64 KiB gross sein. Gib nur Einstellungen an, die du ändern möchtest. Unbekannte Felder, nicht unterstützte Versionen, falsche Werttypen und Werte ausserhalb des zulässigen Bereichs verhindern den Word-Export und erzeugen eine Fehlermeldung. Korrigiere die genannte Einstellung in word-theme.json und exportiere erneut oder wähle die Standardausgabe für Word. JSON verlangt doppelte Anführungszeichen um Feldnamen und Textwerte. Kommentare und abschliessende Kommas sind nicht zulässig.

tableOfContents aktiviert ein Word-Inhaltsverzeichnis. Lass das Feld weg, wenn du keines möchtest. Optionale Felder sind title (1 bis 128 Zeichen in einer Zeile; Standard: Inhaltsverzeichnis), minimumLevel (Standard: 1), maximumLevel (Standard: 3), pageNumbers (Standard: true) und pageBreakAfter (Standard: true). Überschriftenebenen müssen zwischen 1 und 6 liegen, wobei minimumLevel nicht grösser als maximumLevel sein darf. Das Inhaltsverzeichnis folgt auf den einleitenden Titel und einen erkannten Untertitel. Beide sind von den Einträgen ausgeschlossen. Eine gewöhnliche Überschrift der Ebene 2 bleibt ein Eintrag, wenn nicht beide Stile title und subtitle definiert sind. Zusammenstellungen verwenden ihre endgültigen Überschriftenebenen.

Das Inhaltsverzeichnis enthält Links. Aktualisiere in Word nach dem Öffnen oder Bearbeiten des Dokuments das gesamte Verzeichnis, um seine Seitenzahlen zu berechnen.

widowControl weist Word an, am oberen und unteren Seitenrand mindestens zwei Absatzzeilen zusammenzuhalten. keepLinesTogether hält einen Absatz auf einer Seite, wenn er darauf passt. keepWithNext hält dagegen einen Absatz mit dem folgenden Absatz zusammen. Setze diese Werte für body oder einen bestimmten Absatzstil. Word bestimmt die Seitenaufteilung anhand der beim Öffnen verfügbaren Schriftarten und Seiteneinstellungen.

paragraphAfterHeading enthält headingLevels, eine nicht leere Liste unterschiedlicher Zahlen von 1 bis 6, und firstLineIndent, eine Zahl von 0 bis 720 Punkt. Setze beispielsweise headingLevels auf [1, 2] und firstLineIndent auf 0, um den Erstzeileneinzug im ersten Fliesstextabsatz nach einer Überschrift der Ebene 1 oder 2 zu entfernen. body.firstLineIndent liefert den normalen Einzug. Leere Absätze werden ignoriert. Eine neue Überschrift ersetzt die vorherige. Eine Liste, eine Tabelle, ein Zitat, ein Codeblock, ein Bild oder ein thematischer Umbruch beendet die Regel. Sie gilt für Fliesstextabsätze innerhalb desselben Quelldokuments. Massgeblich sind die resultierenden Word-Überschriftenebenen nach Änderungen durch die Zusammenstellung.

Für Platzhalter verwendest du in header oder footer ein template anstelle von text und pageNumber. Ein template akzeptiert bis zu 1024 Zeichen in einer Zeile und die Platzhalter {{title}}, {{subtitle}}, {{author}}, {{heading1}}, {{heading2}}, {{pageNumber}} und {{date}}. Namen unterscheiden Gross- und Kleinschreibung. Unbekannte Platzhalter und nicht geschlossene doppelte geschweifte Klammern sind Fehler. Ein vorhandenes text-Feld bleibt wörtlicher Text und löst keine Platzhalter auf.

metadata akzeptiert die optionalen Zeichenfolgen title, subtitle und author mit jeweils höchstens 1024 Zeichen in einer Zeile. Der Titelplatzhalter verwendet metadata.title oder bei fehlendem Wert den Exporttitel. subtitle und author verwenden die entsprechenden Metadatenwerte oder bei fehlenden Werten leeren Text. Metadaten liefern Exportinformationen, ohne eine Titelseite einzufügen oder Markdown zu ändern. Sie sind von den Absatzstilen title und subtitle unabhängig. Bei fehlenden Werten bleibt umgebende Zeichensetzung im Template erhalten. Der Datumsplatzhalter ist das Exportdatum in UTC im Format YYYY-MM-DD.

Der Platzhalter pageNumber erzeugt ein Word-PAGE-Feld. heading1 und heading2 erzeugen Word-STYLEREF-Felder für die exportierten Überschriftenstile der Ebenen 1 und 2. Im Word-Drucklayout wird zuerst die erste passende Überschrift auf der Seite gesucht, danach auf vorherigen und dann auf folgenden Seiten. Eine im Dokument fehlende Überschriftenebene ergibt leeren Text. Word wertet diese Felder beim Seitenlayout aus. Andere Leseprogramme oder Vorschauen zeigen möglicherweise zwischengespeicherte Werte. Aktualisiere die Felder in Word vor dem endgültigen Druck oder Teilen. Optionale Titel- und Untertitelformatierung erhält die Überschriftenstruktur und wird daher weiterhin von Überschriftenfeldern berücksichtigt.

Absatzstile akzeptieren firstLineIndent von 0 bis 720 Punkt sowie true oder false für pageBreakBefore, pageBreakAfter, keepWithNext, widowControl und keepLinesTogether. Lass eine Eigenschaft weg, um ihren Wert zu erben. pageBreakAfter fügt nach dem Absatz einen Seitenumbruch ein. Das Objekt table akzeptiert weder pageBreakBefore noch pageBreakAfter. In Tabellenzellen werden keine Seitenumbrüche eingefügt. Überschriftenstile können mit keepWithNext beim folgenden Absatz bleiben.

Die optionalen Objekte title und subtitle akzeptieren dieselben Eigenschaften wie andere Absatzstile. Definiere beide, um die Formatierung des einleitenden Paars zu aktivieren. Im Standardbeispiel und im Grossdruck-Stylesheet sind beide weggelassen.

thematicBreak akzeptiert behavior mit separator, omit oder pageBreak. Bei separator gibst du text mit 1 bis 128 Zeichen in einer Zeile an. Bei den anderen Varianten lässt du text weg. Fehlt thematicBreak, gilt der allgemeine Abschnittstrenner.

header und footer akzeptieren jeweils text, pageNumber und alignment. text ist wörtlicher Text mit höchstens 1024 Zeichen in einer Zeile. pageNumber ist true oder false und fügt hinter dem Text eine automatische Word-Seitenzahl ein. Füge gewünschte Leerzeichen in den Text ein, etwa «Seite» gefolgt von einem Leerzeichen. alignment ist left, center oder right. Der Standardwert ist left.

Setze differentFirstPage auf true, um Kopf- und Fusszeile der ersten Seite leer zu lassen. Kopfzeilen, Fusszeilen und Seitennummerierung gelten für das gesamte exportierte Dokument einschliesslich Zusammenstellungen. Ihr Abstand vom Seitenrand beträgt 18 Punkt. Lass genügend Rand für ihren Text. Verwende Überschriftenplatzhalter für laufende Kapitelüberschriften.

Beispiel für das Standard-Stylesheet:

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

### PowerPoint-Import

Um einen Foliensatz in bearbeitbare Notizen umzuwandeln, wähle «Importieren» und die .pptx-Datei. Wähle die gewünschten Inhalte und dann «Als Markdown importieren». Du kannst mehrere Präsentationen gleichzeitig auswählen. Jede wird zu einem eigenen Dokument im aktuellen Ordner.

Wähle nach Bedarf Folientext, Tabellen, Bilder, Vortragsnotizen, Formatierung und Links. Weitere Optionen sind ausgeblendete Folien, dekorative Bilder, Foliennummern, Datumsangaben sowie Kopf- und Fusszeilen. Für Vortragsnotizen mit Folientiteln wähle «Vortragsnotizen» und schalte «Folientext», «Tabellen» und «Bilder» aus.

Eine Titelfolie wird zur Überschrift der Ebene 1. Andere Folientitel werden zu Überschriften der Ebene 2. Unbenannte Folien verwenden ihre ursprüngliche Foliennummer. Vortragsnotizen folgen auf drei Sternchen in einer eigenen Zeile.

Listen behalten ihre Verschachtelung. Tabellen mit verbundenen Zellen werden zu beschrifteten Zeilen. Bilder behalten vorhandene Beschreibungen. Prüfe bei Folien mit mehreren Spalten die Objektreihenfolge.

Verwende eine nicht passwortgeschützte .pptx-Datei mit bis zu 512 MiB, 500 Folien und 4'096 internen Einträgen.

### PowerPoint-Export

PowerPoint erstellt eine .pptx-Präsentation im Breitbildformat. Eine Überschrift der Ebene 1 vor der ersten Folie liefert den Präsentationstitel. Inhalt vor der ersten Überschrift der Ebene 2 erscheint auf der Titelfolie. Jede Überschrift der Ebene 2 beginnt und benennt eine neue Folie. Tiefere Überschriften und Absätze werden zu Folientext. Drei Sternchen auf einer eigenen Zeile beginnen die Vortragsnotizen, die bis zur nächsten Überschrift der Ebene 2 reichen.

PowerPoint erhält Aufzählungen und nummerierte Listen einschliesslich Verschachtelungen. Aufgabenlisten werden zu Listeneinträgen mit «Erledigt» oder «Nicht erledigt» am Anfang. Links bleiben anklickbar, auch in Tabellenzellen. Zitate werden zu Absätzen mit der Einleitung «Zitat» und Codeblöcke zu Text in Festbreitenschrift ohne Syntaxhervorhebung.

PowerPoint-Tabellen werden zu bearbeitbaren Tabellen mit Kopfzeile. Spaltenausrichtung, unterstützte Formatierungen und Links bleiben erhalten. Tabellen verwenden das gewählte Design und Text wird innerhalb der Zellen umgebrochen. Tabellen und umgebender Text bleiben in Markdown-Reihenfolge. Bilder aus Zellen erscheinen als separate Folienbilder. Tabellen in Vortragsnotizen bleiben beschriftete Textzeilen.

PowerPoint übernimmt angehängte Bilder aus «Dateien» oder der Fotomediathek sowie PNG-, JPEG- und SVG-Bilder mit HTTPS-Adressen. Alternativtexte bleiben erhalten. SVG-Bilder werden in hochauflösende PNG-Bilder umgewandelt, wobei Farben und Transparenz erhalten bleiben. Nicht verfügbare, ungültige oder zu grosse Bilder werden übersprungen, während der Rest der Präsentation exportiert wird.

PowerPoint erlaubt bis zu vier eingefügte Bilder pro Folie. Enthält eine Folie zu viel Text, zu viele Bilder oder eine zu breite oder hohe Tabelle, teile den Inhalt mit einer weiteren Überschrift der Ebene 2 auf.

Mit «Präsentationsdesign» und «Schriftfamilie» legst du das Aussehen der Präsentation fest. Deine Auswahl wird für spätere Exporte gespeichert. Designs beeinflussen Folienhintergründe, Text und Links. Die Bildfarben bleiben unverändert.

## Braille-Exporte

### Braille-Exporte

Wähle eBraille für eine Braille-Publikation mit anpassbarem Layout, Überschriftennavigation und aktiven Links oder Braille Ready Format für Brailleschrift mit festem Seitenlayout. Die Dateiendungen sind .ebrl beziehungsweise .brf.

Wähle für eBraille eine Brailleschrift und fülle «Autor*in», «Erstellt von», «Copyright-Datum» und «Vollständiges Dokument» aus. Gib das Datum als Jahr, Jahr und Monat oder vollständiges Datum ein, etwa 2026, 2026-04 oder 2026-04-17.

Weitere Angaben für eBraille sind Originalwerk, Verlag, Rechte, Thema, Beschreibung und Bildungsstufe.

Braille Ready Format erstellt Brailleschrift mit festem Seitenlayout und der Dateiendung .brf. Wähle «Braillezeile» oder «Auf Papier prägen». «Standardseite» verwendet 40 Zeichen pro Zeile und 25 Zeilen. Mit «Eigene Brailleseite» kannst du andere Werte festlegen. Listen verwenden Braille-Aufzählungszeichen, Tabellen werden zu beschrifteten Zeilen, Aufgaben nennen ihren Status als erledigt oder nicht erledigt und Bilder erhalten gekennzeichnete Beschreibungen.

Bei geprägten Seiten setzt «Brailleseitenzahlen einschliessen» die Seitenzahl unten rechts und reserviert die letzte Zeile dafür. Schalte die Option aus, um alle gewählten Zeilen für den Dokumentinhalt zu verwenden. Papiergrösse, physische Ränder, Bindungsränder sowie einseitigen oder doppelseitigen Druck legst du in der Brailledrucksoftware fest.

Braille Ready Format schreibt den Linktext gefolgt von der Adresse in Klammern. Ist der Linktext bereits die Adresse, erscheint sie nur einmal. Bei internen Dokumentlinks wird der Linktext ohne Sprungadresse ausgegeben. In eBraille und EPUB bleiben Links aktiv.

Wähle Unified English Braille, US-englische Brailleschrift (EBAE) oder spanische Brailleschrift in Grad 1 oder 2 oder Deutsch als Basisschrift (Grad 0), Vollschrift (Grad 1) oder Kurzschrift (Grad 2). Die Basisschrift ist ungekürzt, die Vollschrift verwendet Teilkürzungen und die Kurzschrift weitere Kürzungen. Für deutsche Dokumente wird zunächst die Vollschrift vorgeschlagen. Codeblöcke behalten ihre Zeilenumbrüche und Abstände und verwenden ungekürzte Brailleschrift.

Die App merkt sich deine Brailleschrift, den Namen unter «Erstellt von» und das letzte Layout für Braille Ready Format. Eine Zusammenstellung verwendet für die gesamte Ausgabe eine gewählte Brailleschrift, auch wenn die Quelldokumente unterschiedliche Sprachen haben. Die Seitennummerierung läuft durch die gesamte BRF-Ausgabe weiter.

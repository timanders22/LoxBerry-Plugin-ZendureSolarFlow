# LoxBerry-Plugin: Zendure SolarFlow

Bindet **Zendure SolarFlow** an Loxone an — **ohne Cloud, ohne Zendure-Konto**.
Unterstützt beide lokalen Wege: die HTTP-Schnittstelle der neueren Geräte und
lokales MQTT für die ältere Reihe.

> **Version 0.9.59 — ohne Zendure-Gerät gebaut.** Aufbau, Sprachdateien,
> Endpunkt und Oberfläche sind geprüft; ob die Eigenschaftsnamen der eigenen
> Firmware passen und ob die Schreibbefehle am Gerät wirken, ist es **nicht**.
> Deshalb 0.9.14 und nicht 1.0.0.
>
> Seit 0.9.10 können Sie das **selbst nachmessen**, ohne eine Zeile Quelltext
> anzufassen. 0.9.11 brachte Energiezähler und Schutzfunktionen, 0.9.12 nahm
> dem Einrichten das Raten, 0.9.13 räumte darunter auf. Mit **0.9.14** spricht
> auch der Dienst Englisch — bis dahin waren seine Meldungen fest deutsch und
> landeten so auch in der englischen Oberfläche.
>
> Die Selbstaktualisierung zeigt auf dieses Repository und ist eingeschaltet.
> Bei gleicher Fassung wird niemandem ein Update angeboten; sobald 1.0.0
> erscheint, greift sie von selbst.

## Neu in 0.9.59

- **Berichtigt – falscher Alarm nach Update oder Neustart:** Stand der Dienst länger als zwei Minuten, meldete er beim Start sofort „Kein Gerät antwortet“ und kurz darauf die Entwarnung, vor allem bei Geräten über MQTT. Jetzt bekommt jedes Gerät nach dem Start des Dienstes erst seine Frist (das Dreifache des Abfragetakts, mindestens zwei Minuten). Ein weiterhin stummes Gerät wird danach einmal gemeldet.
- Dasselbe gilt für ein neu eingetragenes Gerät. Bisher galt es sofort als stumm, auch im Healthcheck.
- **Berichtigt – ein Gerät, das nie antwortet:** Antwortete nach einer Neuinstallation ein Gerät von Anfang an nicht, kam nie eine Meldung, auch dann nicht, wenn später alle Geräte ausfielen. Jetzt wird es nach seiner Frist einmal gemeldet.
- **Berichtigt – ein weiteres Gerät fällt aus:** Antwortet schon ein Gerät nicht und fällt ein zweites aus, wird auch das gemeldet. Bisher blieb es still, solange noch irgendein Gerät antwortete.
- Der Healthcheck und die Meldung urteilen jetzt nach derselben Regel. Bisher zeigte der Healthcheck kurz nach dem Start nur einen Hinweis, während gleichzeitig eine Fehlermeldung kam.
- Das erste Eintragen und das Austragen aller Geräte lösen keine Benachrichtigung mehr aus. „Wieder in Ordnung“ kommt nur noch, wenn vorher eine Störung gemeldet wurde.
- **Mehrere Schreiber:** Die wählbare LoxBerry-Meldung der Schreiber-Wache kommt nur noch, wenn ein weiterer Schreiber dazukommt. Bisher kam sie bei jeder Unterbrechung derselben Runde erneut. Vergessen werden die Schreiber erst, wenn einen Tag lang nur einer davon Befehle geschickt hat. Schalten Sie die Meldung ein, während schon mehrere Schreiber Befehle schicken, kommt sie jetzt auch; bisher blieb sie aus.
- **Berichtigt – Störungen an SignalBot:** War die Meldung an SignalBot eingeschaltet, kamen Störungen des Speichers und „wieder in Ordnung“ dort trotzdem nie an. Jetzt gehen sie hinaus. Ist nur die Meldung gewählt und nicht die Ansage, wird auch nichts mehr angesagt.
- **Ansagen und SignalBot:** Hat sich eine Störung schon erledigt, bevor die Meldung hinausgeht, wird sie nicht mehr gesendet. Was während einer laufenden Ansage dazukommt, geht gleich danach hinaus und bleibt nicht liegen. Tritt dieselbe Störung nach einer Entwarnung bald wieder ein und hält an, kommt die zweite Meldung, sobald die eingestellte Sperre („Dieselbe Meldung frühestens wieder nach“) vorbei ist; bisher blieb sie aus. Ist der MQTT-Broker gerade nicht erreichbar, geht die Meldung an SignalBot hinaus, sobald er wieder da ist; bisher ging sie verloren.
- **Geräte entfernt oder umsortiert:** Das Plugin erkennt ein stummes Gerät jetzt an seiner Adresse und nicht mehr an seiner Nummer in der Liste. Wird darüber ein Eintrag entfernt oder eingefügt, kommt seine Meldung nicht noch einmal. Wird das gemeldete Gerät selbst entfernt, kommt keine Entwarnung mehr. Das gilt auch für die Schreiber-Wache.
- **Haken aus, während eine Meldung auf den Broker wartet:** Wird bei SignalBot nur der Haken des Anlasses ausgeschaltet und die Ansage eingeschaltet, sagt das Plugin die Störung jetzt an. Bisher blieb es dann still.
- **Healthcheck bei voller oder gesperrter Speicherkarte:** Lassen sich Daten- oder Konfigurationsordner des Plugins nicht beschreiben, nennt der Healthcheck das jetzt als Warnung.
- **LoxBerry-Benachrichtigung geht nicht mehr verloren:** Nimmt der Webserver des LoxBerry sie gerade nicht an, etwa kurz nach einem Stromausfall, versucht es das Plugin später erneut. Sie zählt im LoxBerry jetzt als Meldung dieses Plugins; bisher zählte sie als Meldung des Systems. Danach richtet sich, ob der LoxBerry dazu eine E-Mail schickt.

## Neu in 0.9.58

- **Healthcheck in allen Plugins gleich:** Der Healthcheck läuft jetzt über ein gemeinsames Modul. Die Meldungen gibt es in Deutsch und Englisch, ein Fehler nennt den Namen des Plugins, und bricht die Selbstprüfung ab, steht das da statt eines Fragezeichens. Fehlende Haken im MQTT-Gateway V2 sind nur noch ein Hinweis, keine Warnung mehr.
- Fehlt in der `general.json` die Angabe, ob das MQTT-Gateway von selbst startet (LoxBerry 3.0), gilt es jetzt wie bei LoxBerry selbst als eingeschaltet. Bisher meldete das Plugin dort zu Unrecht, das Gateway sei aus.
- Der Healthcheck beanstandet die Weitergabe des Speicherstands an andere Plugins (`haus/speicher`) nicht mehr, wenn der Dienst angehalten ist; kurz nach dem Start ist es ein Hinweis statt einer Warnung.
- **Healthcheck:** Startet der Dienst nicht, steht das dort jetzt als Fehler; bisher hieß es, er sei angehalten.
- Während einer Aktualisierung fassen „Starten“ und „Neu starten“ den Dienst nicht an und sagen es. Die Installation startet ihn am Ende selbst, wenn er vorher lief; „Anhalten“ wirkt weiterhin und gilt auch danach.
- Wird eine abgebrochene Aktualisierung wiederholt, etwa nach einem Stromausfall, kommen Einstellungen und Daten auf den Stand davor zurück.
- Springt die Uhr des LoxBerry während einer Aktualisierung zurück, ruht der Hintergrundlauf trotzdem bis zu ihrem Ende. Bisher konnte er mitten in der Aktualisierung anlaufen.

## Neu in 0.9.57

- **Neuer Reiter „Schaubild“:** Er zeigt den Energiefluss zwischen Photovoltaik, Netz, Speicher und Haus, den Ladestand mit den Schutzgrenzen und den Verlauf von Ladestand und Leistung über 24 Stunden. Schutzgrenzen und Totband lassen sich dort einstellen, je Gerät Leistung und Ladestandsgrenzen vorgeben; das Schalten ist ab Werk aus. Ein Probelauf nennt vorher, was gesendet würde und was es aufhielte, und die Seite führt die letzten 20 Befehle auf.
- **Berichtigt – Aufträge aus der Warteschlange:** Lässt sich eine Auftragsdatei nicht aus der Warteschlange nehmen (etwa wegen falscher Dateirechte), wird der Auftrag nicht mehr ausgeführt, sondern im Protokoll gemeldet. Bisher wäre er bei jedem Durchgang erneut ausgeführt worden.
- Beim Start des Dienstes wird seine Ausgabe in `zendure_start.log` festgehalten, bei jedem Start neu. Scheitert ein Start, steht dort der Grund.
- Fehlt die PHP-Erweiterung `sockets`, bricht die Seite nicht mehr ab, sondern die betreffende Abfrage meldet einen Fehler.
- **Berichtigt – Entfernen eines anderen Plugins:** LoxBerry ruft beim Entfernen eines Plugins auch die Entfernungsskripte der Plugins auf, deren Name gleich beginnt. Dieses Plugin prüft jetzt, ob es selbst gemeint ist, und tut sonst nichts.
- Das Entfernungsskript und das Dienstskript erkennen das LoxBerry-Verzeichnis nur noch an, wenn darin `config/system/general.json` liegt.
- Ein angehängter Zeilenumbruch wird in geprüften Eingaben nicht mehr hingenommen.
- Beschriftungen sind mit ihrem Eingabefeld verbunden: Ein Klick auf den Text setzt den Cursor in das Feld, und ein Vorleseprogramm nennt es.
- Kommt ein Eingabewert als Liste statt als Text, antwortet das Plugin mit „400“ und einer Erklärung statt mit einer PHP-Meldung.
- Reiter *Test*: Ist ein Eintrag der Sprachausgabe ungültig, nennt die Prüfzeile ihn samt Grund. Bisher stand dort nur, dass die Ansage aus ist.

## Neu in 0.9.56

- **Behoben – Reihenfolge der Befehle:** Warteten mehrere Befehle gleichzeitig, arbeitete der Dienst sie in zufälliger Reihenfolge ab; aus „aus“ und dann „ein“ konnte „aus“ als letzter Befehl werden. Jetzt gilt die Reihenfolge, in der sie kamen.

## Neu in 0.9.55

- Gemeinsames Sprachmodul 1.5.1 (Beitrag von Liver64, AWM-Abfuhr PR #4): Ist das Plugin Sonos4Lox auf demselben LoxBerry installiert und sind dort Zonen eingerichtet, wird die Sonos-Zone (Sprachausgabe und weitere Ausgabeziele) aus einer Liste gewählt statt von Hand eingetippt. Ohne Sonos4Lox bleibt das Eingabefeld. Ein gespeicherter Zonenname, den Sonos4Lox nicht mehr kennt, bleibt erhalten und wählbar.
- Interne Verweise in Kommentaren vereinheitlicht; am Verhalten ändert sich nichts.
- In der Oberfläche fehlte an einzelnen Stellen das Leerzeichen zwischen zwei Angaben, weil PHP den Zeilenumbruch hinter `?>` verschluckt (etwa „Zustandaus“ statt „Zustand aus“); berichtigt.

## Neu in 0.9.53

- **Themen-Präfix auf einem gemeinsamen Bereich (Entscheidung des Hausherrn 23.11.2026 „Nur gemeinsame Bereiche“):** Ein MQTT-Präfix, das einer der gemeinsamen Bereiche unter `haus/` ist oder darin beginnt (`haus/<bereich>` bzw. `haus/<bereich>/…` für abfahrt, abfuhr, alarm, ansage, anwesenheit, energie, fahrzeug, kalender, klima, pv, raumklima, sonne, speicher, strompreis, szene, tag, tuer, usv, wetter), weisen Speichern im Reiter *MQTT* und das Zurückspielen einer Sicherung jetzt mit Namen ab: Dort liefern die Plugins einander Zustände ohne eigenes Präfix. `haus` allein und andere Präfixe unter `haus/` (etwa `haus/fenster`) bleiben erlaubt; Groß und Klein zählen wie bei MQTT. Ist ein solches Präfix schon gespeichert, ändert sich am Betrieb nichts – das Plugin sendet weiter darunter, nennt es einmal im Protokoll, und der Reiter *Test* zeigt die Zeile „Liegt das Themen-Präfix außerhalb der gemeinsamen Bereiche unter haus/?“ rot. Liste und Texte kommen aus dem gemeinsamen Modul `haus_bereiche.php`.
- **Statusmeldungen an SignalBot (Auftrag des Hausherrn 23.11.2026):** Im Reiter *Einstellungen* steht unter den Sprachansagen der neue Block „Meldungen an SignalBot“, ab Werk aus. Eingeschaltet schickt das Plugin dieselben Anlässe, die es ansagen kann – je Anlass eigener Haken, auch ohne eingerichtete Ansage – als Nachricht über MQTT an das Plugin SignalBot (Thema `haus/meldung/<ordner>`, nie retained; SignalBot ab 0.9.44 mit „Meldungen unter haus/meldung annehmen“ und diesem Ordner unter „Meldungen anderer Plugins annehmen von“). Dieselbe Meldung frühestens wieder nach der eingestellten Sperre (Vorgabe 60 Minuten), „wieder da“ nur nach einer gemeldeten Störung, höchstens 10 Nachrichten je Stunde, darüber eine Sammelzeile; die Nachtruhe stellt SignalBot. Ein Text, der wie ein Zugangsdatum aussieht, geht nicht hinaus. Der Knopf „Testmeldung senden“ prüft den Weg mit Quittung, die Zeile darunter nennt die letzte. Gemeinsames Modul `meldung.php`, Texte im Abschnitt `[SIGNALMELDUNG]`.
- Gemeinsames Sicherungsmodul auf 1.3.0 nachgezogen (Einheitlichkeit, wie in der Welle Lade-Beanstandungen); am Verhalten von „Einstellungen sichern“ und „Einstellungen zurückspielen“ ändert sich nichts.

## Neu in 0.9.52

- Gemeinsames Sprachmodul 1.5.0 (Entscheidung des Hausherrn 22.11.2026): Die Nachtruhe der Ansagen kann an Nicht-Schultagen (Samstag, Sonntag, Feiertage, Ferien) später enden. Neues Feld „Nachtruhe an Nicht-Schultagen bis“ bei „Wann gesprochen wird“, ab Werk leer: Dann gilt die Zeit, die im Plugin Ferien und Feiertage eingestellt ist (MQTT-Thema `haus/ansage/nachtruhe_frei_bis`); ohne sie endet die Nachtruhe wie an Schultagen. Ob heute ein Schultag ist, sagt `haus/kalender/heute/frei` (nur bei `haus/kalender/datum` = heute); ohne diese Aussage zählen nur Samstag und Sonntag. Dringende Ansagen übergehen die Nachtruhe wie bisher. Ohne Vorgabe und ohne eigene Zeit ändert sich nichts.
- Reiter Test: neue Zeile zum Ende der Nachtruhe an Nicht-Schultagen (Quelle der Zeit, Art des heutigen Tages).
- Die Kopfzeile zeigt jetzt die installierte Fassung, einheitlich in allen Plugins.

## Neu in 0.9.51

- **Behoben – Takt lief während des Updates:** Während einer Aktualisierung ruht jetzt der Minutentakt, bevor irgendetwas angelegt wird. Bis 0.9.50 lief er in der Lücke zwischen dem Löschen der alten Fassung und `postinstall.sh` und legte im Datenordner `../zendure.bestand`, `befehle/`, `dienst.sperre` neu an. Ist die Marke eine Stunde oder älter, liegt sie in der Zukunft oder enthält sie keine Unixzeit, gilt sie nicht, damit eine abgebrochene Aktualisierung den Takt nicht dauerhaft stilllegt. Alle Plugins dieser Reihe fragen die Marke mit demselben Block ab. Es wirkt schon beim Update auf diese Fassung, denn der Installer legt die Takte der neuen Fassung vor der Lücke an, und das `preupgrade.sh` der neuen Fassung legt die Marke an. Gemessen in einer Nachstellung des Update-Ablaufs auf dem Arbeitsrechner (WSL); am Gerät nicht gemessen.
- **Geändert – Befehlsbrücke 1.0.3:** Während einer Aktualisierung legen Wächter und Start der Befehlsbrücke nichts mehr an. Bis 1.0.2 entstanden in der Lücke `befehle/`, die Optionsdateien und die Sperrdatei, bevor die Marke den Start abwies. Gemessen in einer Nachstellung auf dem Arbeitsrechner (WSL); am Gerät nicht gemessen.
- **Gemeinsames Sprachmodul 1.4.4:** Das Modul bringt einen gemeinsamen Weg mit, die Einstellungen der Sprachausgabe in der Konfiguration zu prüfen: unbekannte Einträge verwerfen, jeden ungültigen Eintrag einzeln nennen und alles mit denselben Sätzen melden. Dieses Plugin ruft diesen Weg nicht auf; an seinem Verhalten ändert sich dadurch nichts. Gemessen auf dem Arbeitsrechner: Abschrift byte-gleich mit der Stammfassung 1.4.4, Abschnitt [ANSAGE] der Sprachdateien um die drei Sätze dieses Wegs ergänzt und gleich der Textdatei 1.4.4 (317 Schlüssel), Syntax unter PHP 7.4 und 8.4; am Gerät nicht gemessen.

## Neu in 0.9.50

- **Einstellungen sichern und zurückspielen mit dem gemeinsamen Sicherungsmodul 1.2.11 statt 1.2.9:** Neu in 1.2.10 ist, dass ein leerer Wert auch in einem Teil der Sicherung, der nur aus einem einzelnen Wert besteht (etwa einem Zugangsschlüssel in einer eigenen Datei), einen gesetzten Wert nicht mehr überschreibt; er bleibt stehen und wird in der Meldung genannt. Dieses Plugin führt keinen solchen Teil; an seinem Verhalten ändert sich dadurch nichts. Gemessen mit dem Prüfstand auf dem Arbeitsrechner unter PHP 7.4 und 8.4 (2 Vorfassungen zurückgespielt). Am Gerät nicht gemessen.
- **Sicherungsmodul 1.2.11:** Wandelt ein Plugin beim Zurückspielen eine Sicherung aus einer Textdatei um, sagt die Meldung das jetzt mit einem gemeinsamen Satz, und Mängel darin werden in allen Plugins mit denselben Bezeichnungen genannt. Dieses Plugin wandelt keine Textdateien um; an seinem Verhalten ändert sich dadurch nichts. Gemessen mit dem Prüfstand auf dem Arbeitsrechner unter PHP 7.4 und 8.4. Am Gerät nicht gemessen.

## Neu in 0.9.49

- **Einstellungen sichern und zurückspielen mit dem gemeinsamen Sicherungsmodul 1.2.9 statt 1.2.5:** Die übrigen Neuerungen der Modulfassungen bis 1.2.9 betreffen Fähigkeiten, die dieses Plugin nicht nutzt; an ihm ändert sich dadurch nichts.
- **Knopf „Dokumentation“:** `plugin.cfg` nennt jetzt `WEBSITE=` mit diesem Repository; LoxBerry übernimmt die Adresse bei der Installation und zeigt sie in der Plugin-Verwaltung als Knopf.
- Sicherungen der früheren Fassungen werden weiter angenommen wie bisher; gemessen mit dem Prüfstand auf dem Arbeitsrechner unter PHP 7.4 und 8.4, der über einen Webserver die echten Knöpfe drückt und 3 Vorfassungen zurückspielt. Am Gerät nicht gemessen.

## Neu in 0.9.48

- **„Einstellungen sichern“ und „Zurückspielen“ laufen über das gemeinsame Sicherungsmodul** (Fassung 1.2.5). Was sich für Sie ändert:
  - **Haken vor dem Zurückspielen:** Der Knopf *Zurückspielen* wirkt nur, wenn der Haken „Ja, die geltenden Einstellungen durch die Sicherung ersetzen“ gesetzt ist. Ohne Haken wird die Datei nicht gelesen und nichts geändert; die Meldung sagt es.
  - **Neue Form der Datei:** Der Kopf trägt `_plugin` = `LoxBerry-Plugin-ZendureSolarFlow` (bisher „Zendure SolarFlow“), `_fassung`, `_stand` und `_hinweis`; die Einstellungen stehen oben in der Datei statt unter `konfiguration`. Inhalt wie bisher: alle Einstellungen samt Aktionstoken und Zugang zum Broker (Benutzer und Passwort), ohne Sprechtoken. Die Datei bitte wie ein Passwort behandeln.
  - **Ältere Sicherungen bleiben zurückspielbar:** Eine Sicherung aus 0.9.15 bis 0.9.47 (Kennzeichen „Zendure SolarFlow“, Einstellungen unter `konfiguration`) wird angenommen. Gemessen an allen 30 Fassungen 0.9.15 bis 0.9.47, die dem Autor vorliegen, je unter PHP 7.4 und 8.4. Umgekehrt nimmt 0.9.47 eine Sicherung aus 0.9.48 an (gemessen).
  - **Unbekannte Einstellung in der Datei:** wird verworfen und mit Namen genannt; der Rest wird zurückgespielt. Bisher wies sie die ganze Datei ab. Dasselbe gilt für ein unbekanntes Feld in einer Gerätezeile.
  - **Unbekannte Einstellung in der geltenden Konfiguration** (etwa von Hand eingetragen): fällt beim Zurückspielen weg und wird mit Namen genannt, nie mit Wert. Bisher blieb sie still stehen.
  - **Leerer Wert in der Datei:** überschreibt keine bestehende Einstellung; sie bleibt und wird genannt. Bisher galt das nur für das Aktionstoken.
  - **Fehlende Einstellung:** Fehlen dürfen nur die zwölf Einstellungen, die eine frühere Fassung noch nicht kannte (Schreiber-Wache seit 0.9.32; `haus_speicher_ein`, `befehle_mqtt_ein`, `endpunkt_ein` seit 0.9.38; Sprachansagen seit 0.9.40; `grenzen_smartmode_ein` seit 0.9.47). Sie behalten den geltenden Wert, und die Meldung nennt sie. Fehlt eine der übrigen 30 Einstellungen, die jede Fassung geschrieben hat, wird die Datei abgewiesen und nichts geändert. Bisher waren nur `geraete` und `aktionstoken` Pflicht, und jede andere fehlende Einstellung behielt still den geltenden Wert.
  - **Wie bisher:** Jeder Wert wird mit denselben Regeln wie im Formular geprüft, dazu die Kreuzprüfungen (Ladegrenze unter Entladegrenze, *Fremde Schreiber abweisen* nur mit erlaubten Schreibern). Ist ein Wert unzulässig, ändert sich nichts, und die Meldung nennt alle beanstandeten Einstellungen. *Schreibende Befehle zulassen* und *Befehle über MQTT annehmen* schaltet eine Sicherung nicht ein. Danach folgen wie bisher die Themen `haus/speicher`, die Befehlsbrücke und der Dienst; die Meldung sagt, ob er neu gestartet wurde, nicht neu startete oder nicht läuft.
- **„Fehlende Einstellungen ergänzen“ nennt unbekannte Einstellungen:** Der Knopf ergänzt wie bisher nur, was fehlt, und lässt unbekannte Einstellungen stehen; seine Meldung nennt sie jetzt mit Namen, nie mit Werten. Der Reiter *Test* misst das in einer neuen Zeile an einer Probedatei im temporären Ordner; die echte Konfiguration bleibt dabei unberührt.
- **Merker `_haus_frueher` steht in den Vorgaben:** Der Merker „war Anbieter von `haus/speicher`“ steht in der Konfiguration, damit er ein Update übersteht. Bisher nannte ihn der Reiter *Test* als unbekannte Einstellung, sobald er gesetzt war. Jetzt hat er den Vorgabewert 0; das bedeutet dasselbe wie bisher sein Fehlen. Der Dienst schreibt ihn bei seinem nächsten Start in die Datei, ebenso das Speichern der Einstellungen und der Knopf *Fehlende Einstellungen ergänzen*; bis dahin nennt der Reiter *Test* ihn als fehlend. In einer Sicherung steht er nicht, beim Zurückspielen behält er seinen geltenden Wert.
- Nicht am Gerät gemessen.

## Neu in 0.9.47

- **Neuer Befehl `leistung` – laden und entladen in einer Zahl (Issue #1):** `?token=T&aktion=leistung&watt=W[&geraet=N]` über den HTTP-Endpunkt, `<präfix>/befehl/leistung` (Gerät 2 bis 9: `<präfix>/befehl/<nr>/leistung`) über die Befehlsbrücke. `W` ist eine ganze Zahl von −99999 bis 99999. Das Vorzeichen folgt der Hausvorgabe *positiv = laden*, derselben Richtung wie `BATP`: ein positiver Wert lädt mit `W` Watt aus dem Netz (wie `laden`), ein negativer gibt `|W|` Watt ins Haus ab (wie `entladen`), 0 hält an (wie `entladen` mit 0 W).
  - Danach geht der Befehl genau den Weg von `laden` und `entladen`: Grenzen des Geräts, Rasterung auf die Schrittweite, Schutzschwellen, Schreibbremse, Gleichwert-Unterdrückung, Schreiber-Wache, Rückfall und Verfall. Die Antwort nennt `AKTION=leistung`. Wie `laden` und `entladen` wirkt er nur mit *Schreibende Befehle zulassen*, über MQTT zusätzlich nur mit *Befehle über MQTT annehmen*. Ein Wert außerhalb des Musters wird mit HTTP 400 `GRUND=PARAMETER` abgewiesen; `laden&watt=-5` bleibt wie bisher abgewiesen.
  - Neu im Reiter *Einbindung in Loxone* (Adresse, Erklärung und drei fertige Beispiele) und in der Vorlage der Steuerbefehle (`ZENDURE_<n>_CMD_LEISTUNG`); die MQTT-Vorlage der Befehlsbrücke führt ihn von selbst. Bestehende Befehle, Adressen und Vorlagenbefehle bleiben unverändert; eine schon importierte Vorlage arbeitet ohne neuen Import weiter.
- **Beim SolarFlow 800 und 2400 ist die Leistung kein eigener Wert:** Die lokale Schnittstelle kennt dafür nur `acMode`, `inputLimit` und `outputLimit` (zenSDK, Eigenschaftsliste; offizielle Home-Assistant-Integration, `ZendureZenSdk.charge()`/`discharge()`). `laden`, `entladen` und `leistung` setzen deshalb beide Grenzen selbst, bei einer Leistung ungleich 0 mit `smartMode` 1, also ohne Schreiben in den Flash-Speicher. Ein vorher mit `grenzeaus` oder `grenzeein` gesetzter Wert bleibt dabei nicht stehen. Das stand bisher nur im Quelltext und steht jetzt im Reiter *Einbindung in Loxone* und in der Hilfe. An der Nutzlast dieser Befehle ändert sich nichts.
- **Neuer Haken „Grenzwerte ohne Flash schreiben (smartMode)“** (Reiter *Einstellungen*, Schlüssel `grenzen_smartmode_ein`, ab Werk und beim Update aus): Eingeschaltet gehen `grenzeaus` und `grenzeein` beim Befehlssatz `zensdk` mit `smartMode` hinaus, nach derselben Regel wie `laden` und `entladen` (1 bei einem Wert ungleich 0, 0 bei 0). Nachteil: Ein mit `smartMode` 1 geschriebener Wert übersteht keinen Neustart des Geräts; laut Zendure-Dokumentation gelten danach wieder die zuletzt im Flash gespeicherten Werte. Ausgeschaltet ist die Nutzlast dieselbe wie bis 0.9.46; bei den anderen Befehlssätzen hat der Haken keine Wirkung. Der Schlüssel ist Teil von *Einstellungen sichern*; eine Sicherung einer früheren Fassung ohne ihn lässt den geltenden Wert stehen. Der Reiter *Test* zeigt in einer Zeile, wie er steht.
- **Der Datenordner übersteht ein Update:** Bei jedem Update löscht LoxBerry den Datenordner des Plugins (`data/plugins/zendure/`, darin unter anderem die Warteschlange und die Antworten des Dienstes, die Merker der Gleichwert-Unterdrückung und des Sofortabrufs und unter `befehle/` der Zustand der Befehlsbrücke).
  - `preupgrade.sh` sichert jetzt über den gemeinsamen Baustein `upgrade_daten.sh` (Fassung 1.1.0; ohne die wahlweisen Angaben `UPGD_OHNE` und `upgd_bei_fehler`, die diese Linie nicht setzt, verhält er sich wie 1.0.0) den ganzen Datenordner mit Unterordnern, Rechten und Zeitstempeln neben den Ordner (`data/plugins/zendure.upgrade_daten/`, Ordner 0700), ohne Sperr- und PID-Dateien und Sockets, und zählt die Kopie Datei für Datei gegen. Die bisherige Einzelsicherung der Laufzeitdateien (`zendure.upgrade_sicherung`) und die Sicherung der Konfiguration bleiben daneben unverändert.
  - `postinstall.sh` spielt als Erstes jede Datei zurück, die nach dem Update fehlt; bei einer Neuinstallation geschieht dort nichts. Was die neue Fassung schon angelegt hat, wird nicht überschrieben; was davon nicht aus dem Archiv stammt, nennt das Installationsprotokoll mit Namen. Danach wird die Sicherung entfernt.
  - Eine Sicherung, die älter als eine Stunde ist, wird nicht eingespielt und bleibt liegen; das Protokoll sagt es. Die Deinstallation räumt eine liegengebliebene Sicherung mit ab.
- **Verhalten geändert – lieber kein Update als ein leerer Datenordner:** Lässt sich der Datenordner nicht vollständig sichern (zu wenig Platz, fehlende Rechte, eine unlesbare Datei), meldet `preupgrade.sh` das mit `<FAIL>` und bricht die Aktualisierung ab; die bisherige Fassung bleibt mit ihrem Datenordner installiert.
- Nicht am Gerät gemessen: Die Befehlsformen stammen wie bisher aus der offiziellen Home-Assistant-Integration von Zendure und der zenSDK-Dokumentation.

## Neu in 0.9.46

- Zwei Meldungen des Satz-Assistenten standen in der deutschen Sprachdatei mit Umschrift („laeuft“ statt „läuft“): die Meldung, dass ein Befehlssatz über MQTT läuft, das Gerät aber als HTTP-Gerät eingetragen ist, und die Meldung, dass schon ein Satz-Assistent läuft. Beide sind berichtigt; an Werten, Themen und Befehlen ändert sich nichts.

## Neu in 0.9.45

- Gemeinsames Sprachmodul 1.4.3: Als LoxBerry-Wurzel aus `LBHOMEDIR` gilt für die Sprachausgabe nur noch ein Ordner mit `config/plugins`, `data/plugins` und `config/system/general.json`; bis 1.4.2 genügte `config/system`, und ein Prüfstand oder Rest mit diesem Ordner wurde wie ein LoxBerry gelesen. Auf einem LoxBerry ändert sich nichts.

## Neu in 0.9.44

- Gemeinsames Sprachmodul 1.4.2: Wird eine Ansage bewusst nicht gesprochen (gerade eben schon gesagt, gesperrt oder Ruhezeit), steht das im Protokoll jetzt so – und nicht mehr als Fehler.

## Neu in 0.9.43

- **Update:** Scheitert die Sicherung oder die Marke, bricht das Update ab und die bisherige Fassung bleibt.
- **Sprechtoken:** Ein von Hand eingetragenes Alexa- oder Google-Token wird nicht mehr vom Token des Nachbar-Plugins überschrieben.
- **Formular:** Ein beanstandeter Tafel- oder HomePod-Name bleibt zur Korrektur im Feld stehen.

## Neu in 0.9.42

- Vor einem Download wird jeder offene Ausgabepuffer geleert: PHP-Warnungen oder Reste landen nicht mehr in der heruntergeladenen Datei.

## Neu in 0.9.41

* **Ansagen auch auf den offenen Dashboard-Tafeln, ab Werk an.** Mit Dashboard ab 0.9.40 und einer offenen Tafel kommt jede Ansage dieses Plugins auch dort an: Gong, Sprache und der Text groß. Ohne Dashboard oder ohne offene Tafel wird das Ziel ohne Fehler übergangen. Ausschalten: Reiter *Einstellungen*, Haken „Auch auf offenen Dashboard-Tafeln ansagen“; ein gespeichertes Aus bleibt. Es gelten dieselben Regeln wie für die Lautsprecher.
* **Gemeinsame Sprachausgabe 1.4.0.** Einstellungen und ein gespeichertes Aus bleiben, wie sie sind; am Gerät ist nichts einzurichten.

## Neu in 0.9.40

**Ab dieser Fassung sind die Sprachansagen ab Werk an, auch nach einem Update, wenn Sie die Ausgabeart nie gespeichert haben.** Eine gespeicherte Einstellung bleibt, wie sie ist, auch „aus“. **Ausschalten:** Reiter *Einstellungen*, Abschnitt *Sprachansagen*, Ausgabeart **„aus“** wählen und speichern; das bleibt auch nach jedem weiteren Update aus.

* **Was angesagt wird:** der Speicher antwortet nicht, der Dienst läuft nicht, MQTT-Gateway aus, und wieder in Ordnung (nur nach einer angesagten Störung); nachts schweigt alles davon.
* **Wohin:** ab Werk zugleich Loxone Music Server (braucht seine Adresse), Google-Lautsprecher über Chromecast4lox (braucht dort ein Standardgerät oder hier den Namen) und Amazon Echo über Alexa-NG. Ein Ziel, das nicht bereitsteht, wird ohne Fehler übergangen; der Abschnitt *Sprachansagen* sagt, was ihm fehlt. Das Sprechtoken der beiden Plugins müssen Sie nicht abschreiben: Es wird übernommen, in der Konfiguration gespeichert und nachgezogen; ein von Hand eingetragenes bleibt.
* **Wann nicht:** Nachtruhe 22 bis 7 Uhr (einstellbar, wird nicht nachgeholt; dieses Plugin hat nichts Dringendes), dieselbe Ansage höchstens einmal in 30 Minuten (einstellbar) und solange Loxone das retained MQTT-Thema `haus/ansage/ruhe` auf 1 setzt. Die Testansage spricht immer. Ausgabeart, Ziele und Regeln reisen in der Sicherung mit, das Sprechtoken nie.
* **Der Minutenlauf wartet nicht auf Lautsprecher:** Gesprochen wird in einem eigenen Vorgang.
* **Berichtigt:** Die Zeilen der Befehlsbrücke im Protokoll tragen das Wort „Befehlsbruecke“ nur noch einmal. Der Leser der Haus-Themen hat jetzt auch beim Lesen eines Pakets eine feste Frist.


## Neu in 0.9.39

Bilder der Einbindung erneuert: Die Seitenbilder zeigen jetzt die Musterprojekt-Seiten in der Hausform (MQTT-Gateway V2 und Befehlsbrücke statt der früheren HTTP-Vorlagen). Sonst keine Änderung gegen 0.9.38.

## Neu in 0.9.38 (Gruppe 43, Hausform)

* **MQTT-Gateway V2:** Reiter *MQTT* zeigt die anzuhakenden Datenpunkte mit ihrem Namen in Loxone und *Noncached*
  (`ok`, `status/zaehler`, `status/befehle`); der Reiter *Test* prüft, ob alles angehakt ist. Die Werte der einzelnen
  Akkupacks tragen die Seriennummer im Namen und stehen absichtlich nicht in der Liste.
* **Befehle über MQTT** (gemeinsame Befehlsbrücke 1.0.2, `bin/befehlsbruecke.php`, Zuordnung
  `bin/befehle_zuordnung.php`): `laden`, `entladen`, `aus`, `socmin`, `socmax`, `grenzeaus`, `grenzeein`, `abruf` unter
  `<praefix>/befehl/…` (Gerät 2–9 unter `…/befehl/<nr>/…`), Quittung unter `…/quittung`. Haken *Befehle über MQTT
  annehmen* ab Werk und beim Update aus; eingreifende Befehle zusätzlich nur mit *Schreibende Befehle zulassen*.
  HTTP und MQTT laufen durch dieselbe Annahmefunktion (`zd_befehl_annehmen()`), die HTTP-Antworten sind unverändert.
* **Speicherstand an andere Plugins** (`haus/speicher/soc|kwh|leistung|richtung`, neu `haus/speicher/anbieter` =
  `zendure`, `zaehler` je Minute; ab Werk aus): nur ein Speicher-Plugin im Haus ist Anbieter. Diese Installation
  beginnt von selbst nur, wenn niemand Anspruch erhebt; sonst Knopf *Diese Installation soll Anbieter sein*. Nie
  automatisches Umschalten; abgeräumt wird nur als Anbieter.
* **Lesender HTTP-Endpunkt** abschaltbar (Reiter *MQTT*): Neuinstallation aus, Update an. Schaltende Aktionen bleiben
  mit Token.
* **Healthcheck** nach Hausform (ohne Gerät „nicht eingerichtet“), **Update-Rettung** der Merker (Sollwert,
  Satz-Assistent, Lebenszeichen, Schreiber-Wache, Meldebremsen, Anbieterrolle).
* **−1-Regel:** ein Messwert ohne Aussage kommt über MQTT als −1 an, die Temperatur als −999 (bisher ging er gar
  nicht hinaus, und in Loxone stand der letzte Wert). Zustände ohne Aussage weiter als `-`; die Batterieleistung
  `batp` und die Leistung eines Akkupacks (auch negativ möglich) weiter gar nicht. HTTP unverändert.
* Behoben: Der Dienst nahm jede `*.json` im Ordner der Warteschlange als Auftrag – die Dateien der Befehlsbrücke
  wären gelesen und gelöscht worden.

## Neu in 0.9.37

Hinweis zur Analogwertvalidierung berichtigt.

## Neu in 0.9.36

Einbindung in Loxone: Eingang En der Analogwertvalidierung nicht negieren (Hinweis und Bild); ohne diese
Korrektur löste die Ausfallmeldung nie aus. Wer die Seite schon gebaut hat: Haken bei ‚En‘ entfernen.

## Neu in 0.9.35

Vollausstattung aus dem [LoxBerry-Plugins Musterprojekt](https://github.com/timanders22/LoxBerry-Plugins-Musterprojekt): Der Reiter „Einbindung in
Loxone“ zeigt zwei Baustein-Listen – Werte, Meldungen und Bilanz sowie die Lade-/Entladeregelung mit
Einstellungen –, je mit Bild und Schritt-für-Schritt-Anleitung.

## Neu in 0.9.34

Baustein-Liste in der Schreibweise des Leitungswerkzeugs.

* **Baustein-Liste (Reiter Einbindung in Loxone):** Die Spalte „Eingänge verbinden mit“ nennt die
  Quellen in fester Form: `Ausgang von #7` statt „I ← #7“, `I1 = #9, I2 = #10` statt „I1 ← #9, I2 ← #10“,
  am Statusbaustein `V1 = #1, V2 = #3`, am Analogspeicher `Input = #22, Trigger = #24`.
  Gleiche Bausteine, gleiche Verbindungen. Die Netzleistung Ihres Zählers (#18, #19) schließen Sie
  weiter selbst an.
* Gerendert unter PHP 7.4, 8.4 und 8.5, nicht am Gerät angesehen.

## Neu in 0.9.33

Kopf wie alle Hausplugins: Statusübersicht über den Reitern, Zusammenfassung oben im ersten Reiter.

* **Zusammenfassung** des Plugins in einem grünen Kasten oben im Reiter Einstellungen: was es tut,
  woher die Werte kommen (HTTP oder MQTT der Geräte) und wohin sie gehen (Miniserver).
* Die **Statusübersicht** über den Reitern gab es schon (Kacheln Dienst, letzter Abruf, Geräte, MQTT); sie bleibt, wie sie war.
* Nur Oberfläche; gerendert unter PHP 7.4, 8.4 und 8.5, nicht am Gerät angesehen.

## Version 0.9.32

Schreiber-Wache (Energie-1, Entscheidung 25).
Gemessen mit Attrappen unter PHP 7.4 und 8.5 sowie in WSL; nicht am Gerät, nicht an einer echten Anlage.

* **Kennung des Schreibers:** Schaltende Befehle nehmen ein optionales `&von=<kennung>` an, die Vorlage sendet `von=loxone`. Eine ungültige Kennung wird mit 400 `GRUND=VON` abgewiesen, ohne Schreibvorgang.
* **Schreiber-Wache, ab Werk an:** Schreiben innerhalb von 15 Minuten mehrere Schreiber an dasselbe Gerät, meldet das Plugin es im Protokoll, im Reiter Test (24 h) und in der Antwort mit `;SCHREIBER=n`. Eine LoxBerry-Meldung dazu ist wählbar und ab Werk aus.
* **„Fremde Schreiber abweisen“, ab Werk aus:** Eingeschaltet antwortet ein nicht erlaubter Schreiber mit 409 `GRUND=FREMDSCHREIBER`, nichts wird eingereiht. `aus` gilt dabei als Sollwert („Leerlauf halten“). Der Trockenlauf prüft die Sperre mit.
* **Merker nicht nutzbar:** Der Befehl geht trotzdem, die Antwort trägt `;WACHE=MERKER`. Es gibt kein neues MQTT-Thema.

**In Loxone:** nichts zu tun. Wer die Vorlage neu einliest, bekommt `von=loxone` an den Befehlen.

## Version 0.9.31

Nachzug aus der Verbesserungsliste (`Pruefung-Durchgang-2026-09-29/VERBESSERUNGEN_OFFEN.md`, Entscheidung 19).
Gemessen an einer Geräte-Attrappe unter PHP 7.4, 8.3 und 8.5; nicht am Speicher.

* **Schaltender Aufruf an eine nicht eingerichtete Gerätenummer:** HTTP 404
  `SET;OK=0;GRUND=GERAET_UNBEKANNT` statt bisher 200 mit einer Statuszeile; es
  wird nichts eingereiht. Ein eingerichtetes Gerät lässt sich auch dann schalten,
  wenn es im letzten Abbild fehlt.
* `geraet=01` (führende Null) wird mit 400 `GRUND=PARAMETER` abgewiesen statt
  still als „unbekannt“ beantwortet.
* Lesende Aufrufe sind unverändert.

## Version 0.9.30

Verbesserungen aus dem Durchgang (Verbesserungsliste
`Pruefung-Durchgang-2026-09-29/VERBESSERUNGEN_OFFEN.md`, Entscheidungen 16 und 19).
Gemessen an einer Geräte-Attrappe unter PHP 7.4, 8.3 und 8.5; nicht am Speicher.

* **Neuinstallation:** Zweitschriften und Bestand werden schon vor dem Kopieren der
  Cron-Datei beiseitegelegt (`preinstall.sh`). Bisher galt das alte Token nach
  einer Neuinstallation weiter, und der Wächter konnte einen alten Dienst starten.
* **Befehlsbremse:** Derselbe Sollwert (laden, entladen, aus, socmin, socmax,
  grenzeaus, grenzeein) innerhalb von 60 s wird nicht erneut gesendet:
  `UNVERAENDERT=1`, HTTP 200. Bisher kam die Wiederholung innerhalb der
  Schreibbremse als HTTP 500 zurück, und `aus` sowie die Grenzen gingen jedes Mal
  ans Gerät. Die Schreibbremse bleibt.
* **Nach einer Beanstandung wird nichts gespeichert:** Anführungs- und
  Steuerzeichen, unbekannte Auswahlen und ein Passwortfeld als Liste werden
  beanstandet statt still geändert. Es gibt kein „Gespeichert – bis auf …“ mehr.
* Kommentare der Loxone-Vorlagen haben höchstens 40 Zeichen; wer sie nutzt,
  importiert die Vorlagen neu.

## Version 0.9.29

Verbesserungen aus dem Durchgang vom 30.09.2026 (Verbesserungsliste
`Pruefung-Durchgang-2026-09-29/VERBESSERUNGEN_OFFEN.md`). Gemessen unter PHP
7.4 und 8.5; nicht am Gerät.

* Der rote Satz „Abo von Hand unter Subscriptions“ erscheint nur noch, wenn
  `mqtt_subscriptions.cfg` fehlt oder ein altes Präfix trägt; sonst steht grün
  „Das Gateway abonniert die Themengruppe selbst“.
* **Bei einer Beanstandung wird nichts gespeichert** – auch nicht die übrigen
  Felder; unter MQTT wird dann auch nichts geleert und keine Abodatei geschrieben.
  Die eingetippten Werte kommen markiert zurück, das Broker-Passwort nie.
* „Konfiguration sichern“ warnt gelb, wenn das Zurückspielen die Sicherung
  abweisen würde (`_warnung`, nur Namen).

## Version 0.9.28 — ein toter Dienst sieht nicht mehr gesund aus

Die Durchsicht vom 29.09.2026 hatte vier Prüfer (Code, Oberfläche, Installer, MQTT). Jeder Punkt ist gemessen. Zu jedem
gibt es eine Gegenprobe, die an 0.9.27 rot und an 0.9.28 grün ist. Gemessen wurde in WSL, mit Attrappen für das
Zendure-Gerät und den Broker. Im Haus gibt es kein Zendure-Gerät.

**Ausfall wird erkannt.**
- Der Endpunkt meldet `OK=0`, sobald sein Abbild älter ist als der dreifache Takt. Bisher lieferte ein Dienst, der
  seit einem Tag stand, `OK=1` und `ALTER=0`.
- Der Reiter Test zeigt dann ein Kreuz statt eines Hakens.
- Über MQTT gehen jetzt `status/ts` und `status/zaehler` als Lebenszeichen hinaus. Das geschieht bei jedem Durchgang,
  höchstens alle 30 s, und nie zurückbehalten. Bisher gab es über MQTT kein Lebenszeichen, und Loxone behielt `ok=1`.

**Zurückbehaltene Themen nach Hausstandard.**
- `energie/heute`, `monat` und `jahr` gehen flüchtig hinaus. Ihre alten zurückbehaltenen Werte räumt der Dienst ab.
- Ein Zustand ohne Aussage geht als `-` hinaus, statt mit dem alten Wert stehen zu bleiben. Beispiele: `soll` und
  `sollok` nach dem Rückfall, `summe/*`, wenn ein Gerät schweigt.
- Ein ausgetragenes Gerät oder ein getauschter Akkupack hinterlässt keine Themen mehr.
- Ein Themenwechsel, das Ausschalten von MQTT und die Deinstallation leeren die Themen unter dem bisherigen Präfix.
  Danach fragen sie den Broker nach.
- Messwerte eines gestörten Geräts gehen nicht mehr hinaus. Zwischen den Datagrammen liegen 5 ms.
- Die Auffrischung ist auf höchstens 3600 s begrenzt.
- `mqtt_subscriptions.cfg` wird geschrieben. Das Abo `<präfix>/#` muss niemand mehr von Hand eintragen.

**Steuerung.**
- Weist das Gerät den Rückfall ab, versucht der Dienst es erneut. Bisher gab er die Regie still ab, und der Speicher
  entlud weiter.
- `aktion=abruf` hat eine Bremse. Ein zu früher Aufruf bekommt `GRUND=ZU_FRUEH` und das vorhandene Abbild.
- Ein Trockenlauf mit angehängtem Zeilenumbruch schaltete bisher wirklich. Das tut er nicht mehr.
- Abweisungen am Endpunkt stehen jetzt mit der Adresse des Anrufers im Protokoll.
- Ein gespeichertes Token, das nicht vom Plugin erzeugt ist, ergibt 403 `TOKEN_UNGUELTIG`.
- Ein zweiter, von Hand gestarteter Dienst endet sofort.
- Die Meldung „angehalten“ kommt nur noch, wenn der Prozess wirklich fort ist.

**Einstellungen und Sicherung.**
- Bei voller Speicherkarte gingen Konfiguration, Zweitschrift und Token verloren. Jetzt gilt erst als geschrieben, was
  ganz geschrieben und zurückgelesen ist.
- Das Zurückspielen prüft jeden Wert wie das Formular. Bisher wurde ein Token als Liste zu `Array`, mit dem der
  Endpunkt schaltete. `steuerung_ein` wurde bisher still eingeschaltet, und das Broker-Passwort ging verloren.
- Es wird nur eine wirklich hochgeladene Datei gelesen.
- Nach jedem Absenden leitet die Seite um. F5 legt keinen zweiten Stellbefehl mehr ab.
- Nach „Neues Token“ und nach einer Neuinstallation wird der erste Klick angenommen.
- Eingaben werden beanstandet statt still zurechtgebogen. Das Broker-Passwort lässt sich löschen.
- Die englische Oberfläche zeigt keine deutschen Meldungen mehr. Die Seite wartet nicht mehr bei jedem Aufbau auf
  den eigenen Endpunkt.

**Installation.**
- Eine Neuinstallation spielt keine Einstellungen, keinen Verlauf und keinen Dienstmerker einer früheren Installation
  mehr ein. Bisher lief danach sogar der Dienst ungefragt mit dem alten Gerät an. Diese Reste werden als `.alt`
  beiseitegelegt und einmal genannt.
- Die Deinstallation beendet nur noch den eigenen Dienst und sammelt seinen MQTT-Horcher ein. Bisher traf sie jeden
  Prozess, der den Dienstpfad als Argument trug.
- Konfiguration und Zweitschriften stehen immer auf 0600.
- Eine abgeschnittene Konfiguration bleibt als `.kaputt.<Zeit>` liegen.

## Version 0.9.27 — „nicht zu fragen“ heißt nicht „leer“

Die Rückfrage beim Broker, ob ein früher zurückbehaltener Dienstwert (`ok`,
`geraetN/online`) noch dasteht, liest jetzt die Antwort auf das Abonnement (SUBACK).
Lehnt der Broker das Lesen ab (Rückgabe 0x80, etwa durch eine Zugriffsregel) oder
antwortet er nicht zu jedem Thema, gilt er als „nicht zu fragen“: kein Merker „vom
Broker bestätigt“, der Altwert wird weiter unmittelbar vor dem gültigen Wert
gelöscht, das Protokoll sagt es, und die Deinstallation meldet nicht mehr „der
Broker bestaetigt“, sondern dass sie nicht nachlesen konnte. Bis 0.9.26 galt eine
Ablehnung als „nichts belegt“ (gemessen in WSL, `Pruefung-ZendureSolarFlow-0.9.27`,
Fälle S3, S4, S7, S9, S11).

## Version 0.9.26 — Dienstaussagen nicht mehr zurückbehalten, Archiv hält nichts an, ohne Dienst wird nichts eingereiht

Nachgestellt und gemessen am 24.09.2026 in WSL Ubuntu; der Prüfstand liegt
unter `Pruefung-ZendureSolarFlow-0.9.26/`: 46 Fälle, vorher 27 rot, nachher
0; jede Korrektur einzeln zurückgebaut macht ihre Fälle wieder rot. Gateway
und Broker sind dort eine Attrappe. **Am Gerät ist nichts nachgemessen.**

- **`ok` und `geraetN/online` gehen nicht mehr zurückbehalten hinaus.** Beide
  sind Aussagen des Dienstes über sich selbst: `ok` rechnet er aus seiner
  eigenen Empfangsmarke, `online` aus dem Alter seiner eigenen letzten Daten —
  das Gerät meldet keines von beiden. Von 0.9.19 bis 0.9.25 blieb deshalb nach
  dem Tod des Dienstes eine 1 im Broker stehen, und nach einem Neustart von
  Broker oder Gateway las Loxone „in Ordnung“ von einem Dienst, der nicht mehr
  lief. Der Preis: nach einem Neustart fehlen die beiden Werte bis zum
  nächsten Senden. Den alten, zurückbehaltenen Wert räumt der Dienst ab: vor
  dem gültigen Wert geht eine leere `retain`-Nutzlast an den UDP-Eingang des
  Gateways. Ob der Altwert fort ist, fragt er beim Broker nach, angemeldet mit
  `Brokeruser`/`Brokerpass` aus der `general.json`. Erst wenn der Broker es
  bestätigt, setzt er den Merker `data/plugins/<ordner>/.mqtt_dienstaussage_geraeumt`.
  Solange der Broker nicht zu fragen ist, wird bei jedem Senden abgeräumt.
- **Die Deinstallation leert die zurückbehaltenen Themen dieses Plugins.**
  Bis 0.9.25 blieben Ladezustände, Sollwerte und Zählerstände nach dem
  Entfernen für immer im Broker. Jetzt geht je Thema die leere Nutzlast an
  das Gateway, danach wird beim Broker nachgelesen. Was dort noch steht, geht
  noch einmal hinaus, höchstens dreimal. Die Ausgabe nennt, was stehen blieb.
  Ist der Broker nicht zu fragen, sagt sie „nicht nachgelesen“. **Grenze:**
  der UDP-Eingang des Gateways verwirft unter Last Datagramme. Themen unter
  einem früher eingestellten Präfix räumt die Deinstallation nicht ab, ebenso
  wenig die Themen eines Geräts, das längst entfernt ist.
- **`bin/dienst.sh stop` aus einem ausgepackten Archiv hält nichts mehr an.**
  `start`, `restart` und der Wächter verweigerten das schon seit 0.9.24. Mit
  gesetztem `$LBHOMEDIR`/`$LBPPLUGINDIR` hielt `stop` bis 0.9.25 den Dienst
  der Anlage an, löschte deren `soll_laufen` und beendete deren Horcher.
  Jetzt: Meldung, Rückgabe 1, nichts angehalten.
- **Ohne laufenden Dienst wird kein Auftrag mehr eingereiht.** Die
  Gerätesuche und die Knöpfe im Reiter Test reihten bis 0.9.25 auch ohne
  Dienst ein. Die Seite wartete dann bis zu zehn Sekunden und meldete
  „Die Suche läuft“. Der Auftrag lief erst beim nächsten Dienststart an,
  ungefragt und womöglich Stunden später. Jetzt kommt sofort die Meldung,
  dass der Dienst nicht läuft, so wie am Loxone-Endpunkt schon bisher.
  Außerdem verwirft der Dienst beim Start jeden Auftrag, der älter als 60 s
  ist, und schreibt das ins Protokoll.
- **Ohne LoxBerry-Wurzel werden nur die eigenen Dateien gelesen.** Aus einem
  ausgepackten Archiv heraus fragte die Bibliothek Pfade ab der
  Laufwerkswurzel ab. Das betraf die Sprachdateien unter
  `/templates/plugins/html/lang` und `/libs/phplib/loxberry_log.php`. Die
  Oberfläche, der Dienst und `bin/healthcheck` suchten ihre Bibliothek zuerst
  außerhalb des Archivs, bis hinauf nach `/`. Lag dort eine Datei, wurde sie
  gelesen oder ausgeführt. Jetzt entscheidet der eigene Ablageort: unter
  `…/plugins/<ordner>` gilt die Installation, sonst das Archiv selbst.

## Version 0.9.25 — ohne LoxBerry-Wurzel kein Rückfall mehr, auch nicht in Oberfläche und Hakenskripten

Nachgestellt und gemessen am 19.09.2026 in WSL Ubuntu; der Prüfstand liegt
unter `Pruefung-ZendureSolarFlow-0.9.25/`: 54 Fälle, vorher 28 rot, nachher
0; jede der 14 Korrekturen einzeln zurückgebaut macht genau ihre Fälle
wieder rot. Die 38 Fälle aus 0.9.24 bleiben grün. **Am Gerät ist nichts
nachgemessen.** Geändert sind `webfrontend/html/zd_lib.php`,
`uninstall/uninstall`, `postinstall.sh` und `preupgrade.sh`. Auf einer
regulären Installation übergibt LoxBerry die Wurzel als fünftes Argument
und setzt `$LBHOMEDIR` — dort ändert sich nichts.

- **Die Oberfläche fällt ohne Wurzel nicht mehr auf den festen
  Standardort zurück.** `zd_paths()` und die Sprachdateien (`zd_t()`) nahmen
  bis 0.9.24, wenn weder `$LBHOMEDIR` noch die Suche etwas fanden, den festen
  Standardort eines LoxBerry. Gemessen aus einem ausgepackten Archiv, unter
  dem Standardort ein fremder Baum: die Bibliothek las dessen Konfiguration,
  schrieb dort aus dessen Zweitschrift eine `zendure.json`, lud dessen
  Sprachdatei und hielt dessen Upgrade-Marke für die eigene. Jetzt gibt es
  ohne Wurzel keine — die Bibliothek arbeitet dann im eigenen Ordner, wie
  im ausgepackten Archiv vorgesehen.
- **Ein `$LBHOMEDIR` ohne `config/plugins` gilt nicht als Wurzel.** Bis
  0.9.24 genügte ein beliebiges vorhandenes Verzeichnis, und ein nicht
  vorhandenes blieb stehen, wenn die Suche nichts fand. Gemessen: mit
  `$LBHOMEDIR` auf einem beliebigen Verzeichnis kamen Sprachdatei und
  Oberflächensprache aus diesem Verzeichnis, auch aus der Anlage heraus.
  Jetzt sucht die Bibliothek dann aufwärts und findet die eigene Anlage.
- **`uninstall` löscht ohne Wurzel nichts mehr.** Ohne fünftes Argument und
  ohne brauchbares `$LBHOMEDIR` rechnete es drei Ebenen über dem eigenen
  Ablageort. Gemessen in einem fremden Baum ohne `general.json`: beide
  Sicherungen mit dem Aktionstoken, der Bestandsordner und die
  Upgrade-Marke dieses Baums wurden gelöscht, und das Skript meldete Erfolg.
  Jetzt gilt wie in `bin/dienst.sh`: fünftes Argument, dann `$LBHOMEDIR` mit
  `config/plugins` und `data/plugins`, dann die Suche aufwärts nach einem
  Verzeichnis, das zusätzlich `config/system/general.json` trägt. Findet
  keine Stufe etwas: `<WARNING>`, nichts beendet, nichts entfernt,
  Rückgabe 1.
- **`postinstall.sh` und `preupgrade.sh` folgen derselben Regel.**
  `postinstall.sh` rechnete ohne fünftes Argument zwei Ebenen über dem
  Tempordner — der Installer legt ihn unter `data/system/tmp/uploads/`
  an, zwei Ebenen darüber ist `data/system/tmp`, keine Wurzel; die
  Konfiguration der Anlage wurde dann nicht zurückgespielt, und in einem
  fremden Baum legte das Skript Ordner und eine `zendure.json` an.
  `preupgrade.sh` arbeitete ohne fünftes Argument mit leerer Wurzel, also
  mit Pfaden, die bei `/data/` beginnen. Jetzt findet beides die Anlage auch
  aus dem Tempordner heraus; ohne Wurzel legt keines etwas an
  (`<FAIL>` bzw. `<WARNING>`, Rückgabe 1). Der zweite Wurzelweg der
  Zweitschrift `backup.zendure.json` nimmt dieselbe Wurzel.

## Version 0.9.24 — `bin/dienst.sh` liest die LoxBerry-Wurzel, statt sie zu raten

Alles in diesem Abschnitt ist nachgestellt und gemessen (18.09.2026, WSL
Ubuntu). Der Prüfstand liegt unter `Pruefung-ZendureSolarFlow-0.9.24/`:
38 Fälle, vorher 15 rot, nachher 0; jede der 21 Korrekturen einzeln
zurückgebaut macht genau ihre Fälle wieder rot. **Am Gerät ist nichts
nachgemessen.** Geändert sind nur `bin/dienst.sh` und
`webfrontend/html/zd_lib.php`.

- **Ein gesetztes `$LBHOMEDIR` gilt wieder.** Bis 0.9.23 rechnete
  `bin/dienst.sh` die Wurzel immer als „drei Ebenen über dem eigenen
  Ablageort“ und überschrieb damit, was LoxBerry vorgibt; der Ordnername war
  stets der Name des Ordners, in dem das Skript lag. Jetzt gilt der Reihe
  nach: `$LBHOMEDIR`, wenn dort `config/plugins` und `data/plugins` liegen;
  sonst die Suche aufwärts nach einem Verzeichnis, das zusätzlich
  `config/system/general.json` trägt. Der Ordnername kommt aus
  `$LBPPLUGINDIR`, sonst wie bisher aus dem Ablageort. Auf einer regulären
  Installation ergibt das dieselben Pfade wie vorher — mit und ohne
  `$LBHOMEDIR`, auch über einen Verweis auf die Wurzel.
- **Ohne LoxBerry-Wurzel tut `bin/dienst.sh` nichts mehr.** Findet es weder
  über `$LBHOMEDIR` noch über die Suche eine Wurzel, meldet es einen Fehler
  und endet, bevor es etwas anlegt, startet oder anhält — Rückgabe 1, bei
  `status` 4 („Zustand unbekannt“, zu unterscheiden von 1 = gestoppt). Die
  alte Rechnung „drei Ebenen über dem Ablageort“ gibt es nicht mehr als
  Rückfall. Gemessen in einem fremden Baum mit `bin/plugins/zendure`,
  `config/plugins` und `data/plugins`, aber ohne `general.json` und ohne
  `$LBHOMEDIR`: mit dem Rückfall hielt das Skript diesen Baum für die
  Wurzel, `start` legte dort neun Einträge an und startete den Dienst, `stop`
  löschte dessen `soll_laufen`, und der Cron-Wächter startete den Dienst
  dort ebenfalls. Jetzt: kein Prozess, nichts angelegt, nichts
  gelöscht; der Wächter schreibt ohne Wurzel in keine Datei. Ein LoxBerry
  hat immer `config/system/general.json`; dort ändert sich nichts.
- **Die Oberfläche erkennt einen fremden Baum ebenfalls nicht mehr als
  Wurzel.** `lb_wurzel_ermitteln()` in `webfrontend/html/zd_lib.php` nahm
  das erste Verzeichnis mit `config/plugins` und `webfrontend`; jetzt muss
  es auch `config/system/general.json` tragen. Gemessen: im fremden Baum
  lieferte `zd_paths()` diesen Baum als Wurzel, jetzt keine. Danach greift
  wie bisher der feste Standardort eines LoxBerry und, wo es den nicht
  gibt, der Betrieb im ausgepackten Archiv — beides unverändert.
- **Aufrufe legen keine Ordner mehr an, die niemand wollte.** Bis 0.9.23
  stand ein `mkdir -p` für Daten-, Protokoll- und Bestandsordner auf
  oberster Ebene, lief also bei **jedem** Aufruf, auch bei `status`. Gemessen:
  ein `status` aus einem ausgepackten Archiv unterhalb einer LoxBerry-Wurzel
  legte in der **laufenden Anlage** `data/plugins/bin`,
  `data/plugins/bin.bestand` und `log/plugins/bin` an; ein `status` in der
  Upgrade-Lücke legte den eben abgeräumten Datenordner wieder an. Angelegt
  wird jetzt nur noch beim Start — und erst **nach** der Prüfung der
  Upgrade-Marke —, vom Wächter vor seiner Protokollzeile (der Protokollordner
  liegt auf der RAM-Platte und kann fehlen) und für die Sperrdatei bei
  `start`, `restart` und `waechter`. `status` auf einer frischen Anlage sagt
  „gestoppt“ ohne `<WARNING>`.
- **Aus einem Archiv heraus wird nichts gestartet.** Liegt `dienst.sh` nicht
  im `bin`-Ordner der ermittelten Installation, verweigern `start`,
  `restart` und der Wächter mit einer Fehlermeldung; `restart` hält dann auch
  den Dienst der Anlage nicht an, und der Wächter schreibt keine Zeile in
  deren Protokoll. Der Umzug eines Sollmerkers aus Fassungen vor 0.9.9
  geschieht ebenfalls nur aus der Installation. `status` darf von überall
  fragen und sieht bei gesetzter Umgebung den Dienst der Anlage.
- **Die Upgrade-Marke verträgt einen kleinen Uhrsprung.** Eine Marke, deren
  Zeitpunkt bis zu 300 Sekunden in der Zukunft liegt, gilt jetzt — in
  `bin/dienst.sh` wie in der Anzeige des Reiters Test (`zd_marke()`). Die
  Uhr kann nach dem Setzen der Marke ein Stück zurückspringen (in WSL bis
  0,64 s gemessen); bis 0.9.23 galt eine eben geschriebene Marke dann nicht,
  und der Minutentakt hätte den Dienst mitten in der Aktualisierung
  gestartet. Weiter in der Zukunft, älter als eine Stunde oder ohne
  Zeitpunkt gilt sie wie bisher nicht; liefert `date` in `bin/dienst.sh`
  keine Zahl, gilt sie. Der Markeninhalt wird weiterhin vor jeder Rechnung
  als Zahl geprüft.

## Version 0.9.23 — der Dienst startet nicht mitten in einer Aktualisierung

Alles in diesem Abschnitt ist nachgestellt und gemessen (18.09.2026, WSL
Ubuntu, PHP 8.3.6; Syntax zusätzlich gegen 7.4.33 und 8.4.24). Die Prüfstände
liegen unter `Pruefung-ZendureSolarFlow-0.9.23/`. **Am Gerät ist nichts
nachgemessen.**

- **Eine Upgrade-Marke hält den Minutentakt während der Aktualisierung an.**
  Zwischen der Neuanlage der Cron-Datei und `postinstall.sh` vergeht auf
  einem LoxBerry knapp eine Minute. Der Sollmerker dieses Plugins liegt seit
  0.9.9 **neben** dem Datenordner und übersteht deshalb das Abräumen — der
  minütliche Wächter startete den Dienst also tatsächlich mitten im Update,
  mit der mitgelieferten leeren Konfiguration. Gemessen: ein Dienst, wo
  keiner sein sollte. Verloren ging dabei nichts, weil die Selbstheilung aus
  0.9.22 Aktionstoken und Geräteliste aus der Zweitschrift zurückholt; ein
  Dienst, der während des Auspackens und während der Paketinstallation
  anläuft, ist trotzdem kein Zustand, den jemand gewollt hat.
  `preupgrade.sh` legt jetzt als Erstes `data/plugins/<ordner>.upgrade_laeuft`
  mit der Unixzeit an; `bin/dienst.sh` startet nicht, solange sie liegt und
  jünger als eine Stunde ist; `postinstall.sh` räumt sie über einen
  `trap … EXIT` wieder weg — auch wenn die Installation vorzeitig abbricht —,
  und `uninstall` entfernt sie ebenfalls.
- **Die Marke fällt geschlossen aus, aber sie sperrt nicht für immer.** Ohne
  lesbare Uhr gilt sie (ein Schutz, der bei fehlender Messung durchlässt, ist
  keiner). Ist sie älter als 3600 Sekunden, trägt sie keinen Zeitpunkt oder
  kommt sie aus der Zukunft, gilt sie **nicht** — eine abgebrochene
  Installation darf den Dienst nicht dauerhaft stilllegen. Der Reiter Test
  zeigt an, ob eine Marke liegt und wie alt sie ist; eine liegengebliebene
  meldet er als Befund.
- **Die Oberfläche wird während einer Aktualisierung nicht gesperrt.** Das ist
  eine Messung, keine Regel: ein Seitenaufbau mitten in der Lücke hat weder
  das Aktionstoken noch die Geräteliste verloren. Eine Sperre ohne gemessenen
  Schaden nähme dem Anwender nur die Seite.
- **`zd_dienst_pid()` erkennt den eigenen Dienst jetzt argumentweise.** Bis
  0.9.22 entschied ein `strpos()` über die **ganze** Befehlszeile. Damit galt
  auch ein Editor mit geöffneter `zendure_dienst.php` als laufender Dienst —
  und vor allem der Dienst einer **zweiten Installation** (`zendure_01`),
  dessen Pfad dieselbe Zeichenkette enthält. Prozessnummern werden
  wiederverwendet, und die Nummer in der PID-Datei kann aus einem
  abgestürzten Lauf stammen. Daran hängt nicht nur eine Anzeige: der
  unangemeldete Loxone-Endpunkt reiht einen Schaltbefehl nur ein, wenn ein
  Dienst läuft — sonst antwortet er mit HTTP 503 und
  `GRUND=DIENST_LAEUFT_NICHT`. Gemessen: mit einem Köder in der PID-Datei
  nahm er den Befehl an und ließ den Miniserver auf eine Antwort warten, die
  niemand gab; der Healthcheck meldete „in Ordnung“ für einen Dienst, der
  nicht lief. Geprüft wird jetzt wie in `bin/dienst.sh` und `preupgrade.sh`:
  `argv[0]` ist ein PHP, `argv[1]` ist zeichengenau das eigene Dienstskript
  (bei relativem Start über `/proc/<pid>/cwd` aufgelöst), und ein drittes
  Argument gibt es nicht — ein `--selbsttest` ist kein Dienst.

## Version 0.9.22 — das Aktionstoken übersteht eine halb geschriebene Datei

Alles in diesem Abschnitt ist nachgestellt und gemessen (18.09.2026, WSL,
PHP 8.3.6 und Windows-PHP 7.4.33); die Prüfstände liegen unter
`Pruefung-ZendureSolarFlow-0.9.22/`.

- **Die Selbstheilung entscheidet nach Inhalt, nicht nach Form.** Bis 0.9.22
  sprang sie nur an, wenn `zendure.json` fehlte, leer war oder genau `{}`
  enthielt. Eine **halb geschriebene** Datei — nach einem Stromausfall, bei
  vollem Dateisystem oder nach einer Handbearbeitung — ist nichts davon: sie
  ist vorhanden, nicht leer, aber für den JSON-Leser unbrauchbar. Das Plugin
  las daraufhin die blanken Vorgaben, **würfelte ein neues Aktionstoken** und
  schrieb es samt Zweitschrift. Damit war das alte Token in beiden Dateien
  fort, und **jeder virtuelle Eingang im Miniserver bekam HTTP 403**.
  Jetzt gilt eine Konfiguration nur dann als brauchbar, wenn sie sich als
  JSON-Objekt lesen lässt **und** ein Aktionstoken führt.

- **Geheilt wird nur aus einer Zweitschrift, die selbst ein Token trägt**, und
  die Zweitschrift wird nie mehr mit einem Stand überschrieben, der keines
  hat. Das Speichern selbst wird dabei nicht verhindert — nur der einzige
  Rückweg bleibt stehen, und das Protokoll sagt es.

- **Der verdrängte Stand geht nicht verloren.** Was vorher in der Datei
  stand, liegt danach als `zendure.json.kaputt` daneben, mit Rechten 0600 —
  es kann das Broker-Passwort darin stehen. Auch dann, wenn es gar keine
  Zweitschrift gibt: die abgeschnittene Datei ist sonst das Einzige, woraus
  sich ein altes Token noch von Hand herauslesen ließe.

- **Der Dienststart kann das Token nicht mehr verlieren.** Beim Start
  vervollständigt der Dienst die Konfiguration um fehlende Schlüssel. Diese
  Funktion las die Datei bisher an der Selbstheilung **vorbei**: bei einer
  halb geschriebenen Datei galten alle 30 Schlüssel als fehlend, und sie
  schrieb die reinen Vorgabewerte darüber. Jetzt heilt sie zuerst, und ohne
  lesbares Token schreibt sie gar nichts. Nebenbei behoben: die Datei stand
  nach diesem Weg auf 0644 statt 0600, obwohl das Broker-Passwort darin
  steht.

- **Der unangemeldete Endpunkt legt nichts mehr an.** `index.php` im
  offenen Bereich stellte bisher eine leere Konfiguration aus der
  Zweitschrift wieder her — noch bevor das Token geprüft war. Wer sich nicht
  ausweisen kann, bewegt jetzt nichts mehr am Dateisystem; geheilt wird in
  der angemeldeten Oberfläche und beim Dienststart.

- **`preupgrade.sh` sichert die Einstellungen nur noch, wenn ein Token darin
  steht.** Bisher kopierte es die Konfiguration bedingungslos über die
  Zweitschrift; eine halb geschriebene Datei hätte beim nächsten Update den
  letzten Rückweg überschrieben.

### Wer beim Anhalten ein Signal bekommt

- **Kein `kill` mehr auf eine ungeprüfte Nummer.** `preupgrade.sh` beendete
  die Nummer aus `dienst.pid` ohne jede Prüfung — auch `kill -9`.
  Prozessnummern werden wiederverwendet; nachgestellt starb ein völlig
  fremder Prozess. Geprüft wird jetzt argumentweise über `/proc`: das erste
  Argument muss ein PHP sein, das zweite genau das eigene Dienstskript, und
  der Prozess muss dem Dienstbenutzer gehören. Vor dem `kill -9` wird erneut
  nachgesehen.

- **Ein Dienst ohne PID-Datei wird jetzt gefunden.** Lief der Abrufdienst an
  der PID-Datei vorbei, überlebte er bisher das Upgrade — mit offener
  Warteschlange und offenem MQTT-Horcher. `preupgrade.sh` sucht ihn jetzt
  mit derselben strengen Prüfung.

- **Herrenlose MQTT-Horcher werden argumentweise eingesammelt, nicht mit
  `pkill -f`.** `pkill -f` durchsucht die ganze Befehlszeile als
  Teilzeichenkette und traf damit jeden fremden Prozess, der die Zeichenkette
  irgendwo führte. Schwerer wog das zu lose Muster in `bin/dienst.sh`: ein
  „Dienst anhalten" in der Installation `zendure` erschlug den Horcher der
  **zweiten Installation** `zendure_01` gleich mit — die las danach bis zu
  ihrem nächsten Dienstneustart kein MQTT mehr. Verglichen wird jetzt das
  erste Argument (`mosquitto_sub`) gegen ein **ganzes** Argument
  `loxberry-<ordner>-<nummer>`, dazu der Benutzer.

**Nicht gemessen:** nichts davon ist auf echter Hardware nachgestellt; alle
Messungen stammen aus einem nachgebauten Baum unter WSL.

## Version 0.9.21 — die MQTT-Kachel zeigt das Plugin

- **PHP-Fehler des laufenden Dienstes gehen ins Protokoll.** Bisher schrieb der
  Dienst Warnungen und Absturzgründe auf seine Fehlerausgabe. Die zeigt auf eine
  Datei, die die Protokollwartung von LoxBerry löschen kann — danach gingen die
  Meldungen ungelesen verloren (am Gerät gemessen an BatterieBMS, 17.09.2026).
  Jetzt stehen sie im Protokoll des Plugins.

Die vierte Kachel im Kopf der Seite heißt „MQTT". Bis 0.9.20 zeigte sie den
Autostart des MQTT-Gateways — nicht, ob dieses Plugin etwas an den Broker
sendet. Neben der Prüfzeile im Reiter Test („Ist die MQTT-Veröffentlichung
dieses Plugins eingeschaltet? Nein") las sich „MQTT ein" wie ein Widerspruch.

Jetzt zeigt der große Wert, ob **dieses Plugin** veröffentlicht, wie die drei
Kacheln davor ebenfalls den Zustand des Plugins zeigen. Darunter steht der
Autostart des Gateways, ausdrücklich so benannt — oder „nicht feststellbar",
wenn der LoxBerry dazu nichts hinterlegt hat.

## Version 0.9.20 — drei Befunde vom LoxBerry

Diese Fassung ist am installierten 0.9.19 auf einem LoxBerry 4.0.0.15
nachgemessen worden, ohne Zendure-Gerät. Drei Dinge stimmten nicht.

**Der Healthcheck meldete einen laufenden Dienst, den es nicht gab.** Solange
kein Gerät eingetragen ist, stand in der Systemübersicht des LoxBerry „Der
Dienst läuft, damit die Gerätesuche im Reiter Test benutzbar ist" — auch
unmittelbar nach der Installation, wenn der Dienst noch nie gestartet war.
Jetzt wird nachgesehen, ob er läuft, und der Text sagt, was ist.

**Eine leere Datei `zendure.backup.json` lag im Konfigordner.** Das Archiv
brachte sie seit 0.9.15 mit; benutzt wurde sie nie. Die Sicherung der
Einstellungen liegt daneben, unter `config/plugins/zendure.backup.json`. Die
Datei ist aus dem Archiv entfernt, und das Update räumt sie auf bestehenden
Anlagen ab — aber nur, wenn sie leer ist.

**Der Sicherungsknopf heißt jetzt „Einstellungen sichern"**, die Überschrift
„Einstellungen sichern und zurückspielen", wie in den übrigen Plugins dieser
Reihe. Was der Knopf tut, ist unverändert.

## Version 0.9.19 — Retain je Thema

Ein Broker kann den letzten Wert eines Themas festhalten (*retained*). Loxone
hat ihn dann nach einem Neustart des Miniservers oder des Brokers sofort wieder.
Bis 0.9.18 ging **jedes** Thema flüchtig hinaus; nach einem Neustart standen
alle virtuellen Eingänge leer, bis der Dienst das nächste Mal etwas Neues sah.

Die Entscheidung fällt **je Thema**, nicht je Absendung — sonst wäre entweder
der Ladezustand flüchtig oder die Momentanleistung dauerhaft:

| | Themen | warum |
|---|---|---|
| **zurückbehalten** | `ok`, `geraete`, `soc`, `soc_min`, `soc_max`, `grenze_ein`, `grenze_aus`, `acmodus`, `online`, `soll`, `sollok`, `packs`, alle Energiezähler (Tag, Monat, Jahr, gesamt, Wirkungsgrad, Zyklen), `pack/<SN>/soc`, `summe/soc`, `summe/kapaz`, `summe/restkwh` | Zustände und Zählerstände. Ein Zählerstand ist der Stand, nicht die Messung. |
| **flüchtig** | `pv`, `haus`, `netz`, `batp`, `laden`, `entladen`, `temp`, `dvolt`, `pack/<SN>/volt`, `/dvolt`, `/temp`, `/watt`, `ms`, `summe/pv`, `summe/haus`, `summe/netz`, `summe/batp`, `summe/alter` | Messwerte mit Zeitbezug. Nach einem Ausfall stünde sonst ein alter Wert da und sähe aus wie eine frische Messung. |

Der **Ladezustand** steht bewusst bei den Zuständen: er fällt nicht ins
Bodenlose, wenn der Dienst hängt. Die Leistung daneben darf genau das nicht.
Dieselbe Trennlinie zieht das Marstek-Venus-Plugin, dort an einem echten
Speicher gemessen.

Die Spalte *Zurückbehalten* im Reiter *MQTT* fragt dieselbe Funktion, die auch
sendet. Ein Thema mit **leerem** Wert geht gar nicht hinaus: eine leere
Nutzlast *löscht* ein zurückbehaltenes Thema im Broker.

Beim Update räumt der Installer den Merker des Doppelt-senden-Filters
(`mqtt_letzte.json`) ab — sonst würde alles, was sich seither nicht geändert
hat, nicht gesendet und stünde damit auch nicht zurückbehalten im Broker.
Nachsehen: `mosquitto_sub -t '<präfix>/#' --retained-only`.

## Version 0.9.17 — der Reiter Test trennt Gateway und Plugin

- **Der Reiter Test sagt jetzt, ob die MQTT-Veröffentlichung dieses Plugins
  eingeschaltet ist.** Bis 0.9.16 stand dort nur der Zustand des MQTT-Gateways
  von LoxBerry — das ist eine Aussage über den LoxBerry, nicht über dieses
  Plugin. Wer die Veröffentlichung ausgeschaltet hatte, sah trotzdem einen
  grünen Haken und konnte am Reiter nicht erkennen, dass nichts an den Broker
  geht. Die neue Zeile steht vor der Gateway-Zeile und ist **grau**, wenn
  ausgeschaltet — das ist eine Entscheidung, kein Fehler. Anlass: derselbe
  Befund an BatterieBMS 0.9.17, dort am Gerät gemessen (`Regeln/04`).

## Version 0.9.14 — der Dienst spricht jetzt beide Sprachen

Die Oberfläche war zweisprachig, der Dienst nicht. Seine Meldungen standen
fest deutsch im Quelltext und landeten von dort in der **englischen**
Oberfläche und in `MELDUNG=` am Endpunkt. **79 Textstellen** sind jetzt in den
Sprachdateien.

### Zuerst musste der Dienst die Sprache überhaupt finden

Ohne diesen Schritt wäre der Rest wirkungslos gewesen. `zd_sprache()` kannte
zwei Quellen: die Klasse `LBSystem` und die Umgebungsvariable `LBLANG`. Im
Dienstprozess gibt es beides nicht — er läuft ohne Weboberfläche, und `LBLANG`
setzt niemand. Er wäre also **immer** auf Deutsch gefallen, auch auf einem
englischen LoxBerry.

Dritte Quelle ist jetzt `Base.Lang` aus `config/system/general.json` — der
Wert, den der LoxBerry selbst führt. `LBLANG` behält den Vorrang: wer sie
setzt, meint es so.

### Was übersetzt wurde — und was nicht

| | |
|---|---|
| **Meldungen an den Bediener** | übersetzt. Sie erscheinen im Fehlerkasten der Oberfläche und in `MELDUNG=` am Endpunkt. |
| **Der Selbsttest** `--selbsttest` | übersetzt. Er antwortet einem Menschen im Terminal. Die Marken `[OK]`, `[FEHL]` und `[INFO]` bleiben unverändert — sie sind Struktur, keine Sprache, und wer die Ausgabe mit `grep` durchsucht, sucht danach. |
| **Das Protokoll** (`zendure.log`) | **bleibt einsprachig.** |

Die letzte Zeile ist eine Entscheidung, kein Vergessen. Ein Protokoll ist ein
technisches Nachschlagewerk: wer eine Zeile im Forum zitiert oder in einer
Datei von letzter Woche sucht, will sie wiederfinden. Und eine Datei, deren
Sprache sich mit einer Oberflächen-Einstellung ändert, ist über die Zeit
unbrauchbar — nach einem Sprachwechsel stünden zwei Sprachen untereinander in
derselben Datei. Es gibt eine Prüfzeile, die genau das festhält: sie wird rot,
wenn das Protokoll sprachabhängig wird.

### Ein unbekannter Schalter startet nicht mehr den Dienst

Beim Bau dieser Fassung ist mir das selbst passiert: eine Prüfung rief
`--selftest` statt `--selbsttest`. Das Argument fiel stillschweigend durch,
und statt einer Auskunft startete eine **Dienstschleife**. Wer ein Werkzeug
von Hand aufruft, soll bei einem Tippfehler eine Antwort sehen, keinen
Prozess. Unbekannte `--`-Schalter werden jetzt mit Rückgabewert 2 abgewiesen.

## Version 0.9.13 — eine Quelle statt neun Kopien

Vier Ergänzungen. Drei davon räumen auf, eine behebt einen Fehler — und der
war nur zu sehen, wenn man zwei Stellen nebeneinanderlegte. Zu jeder gibt es
eine Prüfzeile, die an 0.9.12 **rot** und an 0.9.13 **grün** ist.

### Die Befehlserkennung in der Oberfläche war falsch

Seit 0.9.11 setzt die Loxone-Vorlage das führende Semikolon:

```
\i;LADEN=\i\v
```

Ohne dieses Semikolon findet `\iLADEN=\i\v` in der Antwort

```
ZENDURE;OK=1;ENTLADEN=250;LADEN=0
```

die Stelle in **`ENTLADEN=`**, nicht in `LADEN=` — Loxone liest dann 250 statt
0. In der Vorlage war das behoben. In der Tabelle des Reiters *Einbindung in
Loxone* stand aber weiter das alte Muster, und in den Sprachdateien lagen
**acht** fertig ausgeschriebene Befehlserkennungen ohne Semikolon. Wer die
Tabelle abtippte, statt die Vorlage zu importieren, bekam genau den Fehler
zurück, der behoben worden war.

Alle Muster kommen jetzt aus `zd_check()` — derselben Funktion, aus der auch
die Vorlage baut. Was in der Oberfläche steht, ist damit das, was Loxone
bekommt.

### Und die Endpunktadresse stand neunmal da

Dieselbe Zeichenkette wurde an neun Stellen von Hand zusammengesetzt: zweimal
in den Vorlagen, siebenmal in der Oberfläche. Der Wirtsname dazu fünfmal.
Solange alle neun gleich lauten, fällt das nicht auf — sie müssten es aber
auch nach der nächsten Änderung noch, und dafür gibt es keinen Grund außer
Sorgfalt.

Beides kommt jetzt aus `zd_endpunkt_pfad()` und `zd_host()`. Der Filter im
Wirtsnamen ist dabei kein Schmuck: `HTTP_HOST` kommt aus der Anfrage, also
vom Aufrufer, und landet in einer XML-Datei, die jemand nach Loxone
importiert.

### Was in der Konfigurationsdatei fehlt, wird gesagt

`zd_config()` ergänzt Fehlendes bei jedem Lesen — im **Arbeitsspeicher**. Auf
der Platte bleibt die Datei unvollständig, und das fällt erst auf, wenn
jemand sie sichert, vergleicht oder von Hand liest.

Aufgefallen ist es an einem konkreten Fall: `temp_umrechnung` stand gar nicht
in den Vorgaben, wurde aber vom Formular geschrieben und an **fünf** Stellen
mit je eigenem Rückfall auf `'roh'` gelesen. Fünf Rückfälle sind fünf
Gelegenheiten auseinanderzulaufen.

Der Reiter *Test* sagt jetzt, was fehlt — und was **fremd** ist: Schlüssel in
der Datei, die es in den Vorgaben nicht gibt. Die sind wirkungslos, und genau
das überrascht: man hat etwas eingestellt, es steht in der Datei, und es tut
nichts. Ein Knopf ergänzt das Fehlende. Fremdes bleibt stehen — es zu löschen
wäre anmaßend, niemand weiß, ob dort der Rest einer älteren Fassung steht
oder etwas, das der nächsten gehört.

### Trägt die Reiterleiste ohne JavaScript?

Der Fall ist einmal eingetreten: bis 0.9.0 setzte erst das Skript die Klasse
`sm-active`, und weil `.sm-seite` auf `display:none` steht, war die Seite ohne
JavaScript vollständig leer. Der Reiter *Test* beantwortet die Frage jetzt
selbst — fünf Reiter, fünf Bereiche, und jeder bekommt die Auswahl vom Server.

Das ist genau die Prüfung, die das Hausstandard-Werkzeug für dieses Plugin
**nicht** leisten kann: es meldet in der Spalte `tab` einen Strich, weil die
Klasse hier zusammengesetzt entsteht. Ein Strich sammelt sich beim
Überfliegen wie ein Haken ein.

### Der Satz über das MQTT-Gateway stimmte nur zur Hälfte

Zweimal stand in der Oberfläche unbedingt: *„Ohne diesen Eintrag kommt am
Miniserver nichts an."* Das gilt für das MQTT-Gateway **V1**, wo jedes Thema
von Hand auf der Abo-Seite eingetragen werden muss. Unter **V2** schaltet der
LoxBerry-Kern genau diese Seite ab — der Satz schickte dann jeden
V2-Anwender zu einem Feld, das es nicht mehr gibt.

Das Plugin liest die Gateway-Fassung jetzt aus **`Mqtt.Gatewayversion` in
`config/system/general.json`** — dem Wert, den der LoxBerry selbst führt (ab
Werk 1) — und nennt sie. Drei Ausgänge, nicht zwei: fehlt der Schlüssel, wird
nichts behauptet, dann stehen beide Fälle da.

Der erste Anlauf leitete die Nummer aus der **Version des Plugins**
`mqttgateway` ab. Das war eine Ableitung, wo eine Messung danebenliegt: sie
wäre schon dann falsch, wenn jemand eine V2-fähige Fassung installiert und in
`general.json` weiter V1 führt. Das Plugin **MGiSmart** liest seit 1.1.0 an
der richtigen Stelle; die Prüfzeile stellt jetzt ausdrücklich sicher, dass die
Plugin-Datenbank hier nichts mehr entscheidet.

## Version 0.9.12 — Einrichten ohne Raten

Sieben Ergänzungen, und keine davon erfindet eine neue Regelung. Sie
beantworten Fragen, die bisher jeder selbst beantworten musste: *Ist das
überhaupt richtig eingerichtet? Welche IP hat mein Gerät? Was trage ich in
Loxone ein? Überlebt meine Einrichtung einen Fehlgriff?* Zu jeder gibt es
eine Prüfzeile, die an 0.9.11 **rot** und an 0.9.12 **grün** ist.

### Gerätesuche — statt die IP im Router zu suchen

Der Reiter *Geräte* hat einen Knopf **Suchen**. Er klopft das eigene Netz ab
— parallel, mit kurzer Wartezeit — und listet, was auf `/properties/report`
wie ein Zendure-Gerät antwortet. Das eigene Netz wird dabei aus den
Schnittstellen des LoxBerry gelesen, nicht geraten.

Zwei Dinge macht die Suche bewusst:

* **Sie unterscheidet.** Ein beliebiger Webserver auf Port 80 ist kein
  Zendure-Gerät. Geprüft wird die *Antwortform* — ein JSON-Objekt mit
  `properties` —, nicht nur, dass der Port offen ist. Wer das nicht tut,
  bietet dem Bediener seinen Drucker als Batteriespeicher an.
* **Sie sucht auch MQTT.** Steht ein Broker bereit, hört die Suche kurz auf
  `#` mit und meldet die Paare aus Produktschlüssel und Geräte-ID, die sich
  dort melden — genau die zwei Angaben, die man für die ältere Reihe braucht
  und sonst nirgends findet.

Gefundenes wird **angeboten, nicht eingetragen**. Der Bediener bestätigt.

### Selbsttest — der Endpunkt prüft sich selbst

Bis 0.9.11 bot der Reiter *Test* drei Links an, die jemand anklicken sollte.
Ein Link ist keine Messung. Er sagt nichts darüber, ob der Webserver den
unangemeldeten Bereich ausliefert, ob PHP dort durchläuft und ob das Token
stimmt — und das sind die drei Stellen, an denen eine Einrichtung hängt.

Neu ist `?selftest=1&token=T`. Er antwortet mit einer einzigen Zeile
(`SELFTEST;OK=1;TOKEN=OK`) und **löst nichts aus**: kein Abruf, kein
Schaltbefehl, keine Warteschlange. Der Reiter *Test* ruft ihn über
`127.0.0.1` selbst auf und zeigt das Ergebnis.

Drei Ausgänge, nicht zwei. **„Nicht feststellbar"** ist ein eigener Befund:
ein LoxBerry, der sich selbst über `127.0.0.1` nicht erreicht — anderer
Port, eine Anmeldeabfrage vor dem unangemeldeten Bereich — ist deshalb nicht
kaputt; man weiß es nur nicht. Ein Haken wäre dort gelogen, ein Kreuz auch.

### Fertige Loxone-Vorlagen — auch für die Steuerbefehle

0.9.11 lieferte die Statusvorlage. Jetzt liegen alle drei Arten bereit, je
Gerät, dazu die Summe:

| Vorlage | Art | Inhalt |
|---|---|---|
| Status | Virtueller HTTP-Eingang | alle Messwerte samt `ALTER` und `OK` |
| Energie | Virtueller HTTP-Eingang | die Zählerstände für den Energiefluss-Monitor |
| Summe | Virtueller HTTP-Eingang | die gewichtete Summe über alle Geräte |
| **Befehle** | **Virtueller Ausgang** | **acht Befehle: entladen, laden, aus, socmin, socmax, abruf …** |

Der virtuelle Ausgang war die Lücke: die Messwerte kamen fertig, die
Schaltbefehle musste man von Hand nachbauen — mit genau der Adresse, dem
Token und dem Befehlsnamen, bei denen ein Tippfehler stumm bleibt.

Ein Knopf **alle Vorlagen als ZIP** packt den ganzen Satz. Die Dateien tragen
CRLF und `minVersion`, wie Loxone es erwartet.

### Verlauf — drei Tage, zwei Kurven, und CSV

Der Verlauf zeigte den heutigen Tag. Jetzt sind die letzten Tage über
Tagesknopfe erreichbar, die Kurve trägt eine **zweite Linie** (Ladezustand
und Leistung übereinander, nicht nacheinander), und ein Knopf gibt den Tag
als **CSV** heraus — für eine Tabelle, in der man selbst rechnen will.

### Einstellungen sichern und zurückspielen

Wer die Feldzuordnung von Hand nachgezogen hat, hat Arbeit investiert, die
nirgends sonst steht. Der Reiter *Einstellungen* sichert die vollständige
Konfiguration in eine Datei und spielt sie zurück.

Zwei Vorsichten sind eingebaut: die Sicherung trägt das Aktionstoken mit
(sonst müsste man nach dem Zurückspielen in Loxone alles neu eintragen), und
das Einlesen **weist Fremdes ab** — eine Datei, die nicht von diesem Plugin
stammt, wird nicht „so gut es geht" übernommen.

### Healthcheck und Meldungen

LoxBerry fragt den Zustand des Plugins täglich, nach einem Neustart und auf
Knopfdruck ab (*Healthcheck*). Ein Fehler ist es, wenn der Dienst steht, die
Einstellungen beschädigt sind oder kein Gerät mehr antwortet; antwortet eines
von mehreren nicht, ist es eine Warnung. Als stumm gilt ein Gerät nach dem
Dreifachen des Abfragetakts, frühestens nach zwei Minuten. Nach dem Start des
Dienstes und nach dem Eintragen eines Geräts beginnt diese Frist neu; bis dahin
ist es nur ein Hinweis.

Unabhängig davon meldet der Dienst selbst, wenn etwas kippt (`zd_befund()`),
nach derselben Regel wie der Healthcheck. Diese Meldung geht nur beim **Wechsel** hinaus und wenn ein weiteres Gerät
nicht mehr antwortet, nicht bei jedem Durchgang —
eine Benachrichtigung, die jede Minute dasselbe sagt, wird abgeschaltet und
meldet danach auch das Wichtige nicht mehr.

### Verfall in der Warteschlange — ein alter Befehl ist ein falscher

Ein Befehl liegt im Dateisystem, nicht in der Anfrage. Das ist die Stärke
dieser Bauart: der Dienst arbeitet ihn auch dann noch ab, wenn der Webserver
die Anfrage längst abgebrochen hat. Es ist zugleich ihre Gefahr — steht der
Dienst mehrere Stunden (abgestürzt, angehalten, LoxBerry neu gestartet), wird
beim nächsten Start ausgeführt, was inzwischen falsch ist. Ein
`laden 3000 W` von gestern Abend heute früh auszuführen ist keine verspätete
Regelung, sondern eine falsche.

Ein Stellbefehl verfällt deshalb nach **300 Sekunden** (einstellbar, 0 schaltet
ab). Zwei Dinge daran sind Absicht:

* **Nur Stellbefehle.** `aus`, die Ladezustands- und Leistungsgrenzen und der
  Abruf verfallen nie. Eine Grenze ist eine Einstellung und auch morgen noch
  richtig — und ein zurückgehaltenes `aus` wäre das genaue Gegenteil dessen,
  was der Verfall bezweckt.
* **Der Verwurf wird beantwortet**, nicht verschwiegen: `SET;OK=0` mit dem
  Grund und der tatsächlichen Liegezeit. Sonst könnte der Aufrufer nicht
  unterscheiden, ob sein Befehl abgelehnt wurde oder nie ankam.

Die Unterscheidung „Stellbefehl oder Einstellung" steht seit dieser Fassung an
**einer** Stelle (`zd_ist_stellbefehl()`) und wird von Rückfall,
Schutzschwellen und Verfall gemeinsam benutzt. Vorher gab es sie zweimal.

### Herzschlag — weil `ALTER` einen Zeitsprung nicht übersteht

`ALTER` beantwortet „lebt der Dienst noch?" — solange die Uhr stimmt. Ein
Raspberry Pi hat keine Echtzeituhr: nach dem Booten steht er in der
Vergangenheit, und sobald NTP greift, springt die Zeit. Springt sie nach
vorn, wird `ALTER` negativ und meldet „gerade eben gemessen", obwohl seit
dem letzten Durchgang nichts geschehen ist.

Deshalb trägt die Statuszeile jetzt zusätzlich **`ZAEHLER`**: er zählt
Durchgänge, nicht Sekunden, läuft bei 999 um und ist von der Uhr
unabhängig. `-1` heißt „noch nie gelaufen" — eine 0 wäre davon nicht zu
unterscheiden. In Loxone genügt ein Baustein, der auf *unverändert seit N
Minuten* schaut.

## Version 0.9.11 — Energie, Summe und drei Schutzfunktionen

Auch hier gilt: zu jeder Funktion gibt es eine Prüfzeile, die an 0.9.10
**rot** und an 0.9.11 **grün** ist.

### Energiezähler — weil das Gerät keine liefert

Ein Zendure-Gerät meldet Augenblicksleistungen, keine Zählerstände. Loxone
will für den Energiefluss-Monitor aber Kilowattstunden. Der Dienst
**integriert die Leistung deshalb selbst** — protokollunabhängig, also auch
dann, wenn eine Firmware gar keine Zähler hat, und ohne dass es an
Eigenschaftsnamen hängt, die ohnehin nicht belegt sind.

Daraus entstehen Tages-, Monats- und Jahreswerte, fortlaufende Zählerstände,
Vollzyklen und Wirkungsgrad — abrufbar über `aktion=energie`, sichtbar in der
Oberfläche und über MQTT.

**Das ist keine geeichte Messung, und das Plugin sagt es.** Integriert wird
über den Abfragetakt; was zwischen zwei Abrufen geschieht, sieht niemand. Der
Takt steht deshalb als `TAKT` in jeder Antwort. Drei Schranken sorgen dafür,
dass aus einer Störung keine Energie wird:

| Fall | Verhalten |
|---|---|
| Gerät antwortet nicht (`ok=0`) | es wird nichts angerechnet — durch eine Störung hindurchzuintegrieren erfände Energie |
| Feld nicht gemeldet (`null`) | kein Wert ist keine Null |
| Lücke nach einem Neustart | höchstens drei Takte werden angerechnet; ohne Deckel ergäben 300 W und zwei Tage 14 kWh, die es nie gab |

Ein Tag ohne Messung bekommt **keine** Nullzeile — sonst stünde in der Bilanz
ein Tag mit 0 kWh, an dem in Wahrheit niemand gemessen hat.

### Anschluss an den Energiefluss-Monitor

Loxones eigenes Beispiel `Energy-Flow-Monitor-and-Energy-Manager.loxone`
hängt einen Speicher an einen **Zähler-Baustein mit absolutem
Speicherstand** — `Type="MeterAbsSt"`, mit `MaxLvl="100"` und den Einheiten
`<v.3>kW` und `<v.1>kWh`.

Er nimmt zwei Eingänge: Leistung und Speicherstand in Prozent. Beides liefert
das Plugin (`BATP`, `SOC`) — nur kannte die Baustein-Liste den Zähler bis
0.9.10 nicht. Der Reiter *Einbindung in Loxone* hat jetzt einen eigenen
Abschnitt dafür, samt Hinweis auf die Einheit: das Plugin liefert **Watt**,
der Baustein zeigt Kilowatt.

### Summe über alle Geräte

`aktion=summe` — der Ladezustand **nach Kapazität gewichtet**. Ein
ungewichteter Mittelwert wäre bei einem kleinen Speicher neben einem großen
schlicht falsch: 80 % von 2 kWh und 20 % von 8 kWh sind nicht 50 %, sondern
32 %. Dafür trägt die Gerätetabelle eine neue Spalte *Kapazität*.

**Fail closed:** fehlt eine Kapazität oder antwortet ein Gerät nicht, kommt
für `SOC` und `RESTKWH` ein Strich statt einer Teilsumme. Eine Teilsumme, die
wie eine Gesamtsumme aussieht, ist die gefährlichere Auskunft — nach ihr
würde geregelt. `NOK` sagt, wie viele fehlen. Die Leistungen dagegen werden
weiter addiert; für eine Momentanleistung ist eine Teilsumme brauchbar, für
einen Ladezustand nicht.

### Wiederholungssperre — der wirtschaftlichste Punkt

Bis 0.9.10 wurde **jeder** Sollwert geschrieben, auch der unveränderte. Beim
empfohlenen Sendetakt von 60 s sind das 1440 Flash-Schreibvorgänge am Tag für
einen Wert, der sich nicht geändert hat — bei einem Plugin, dessen
Schreibbremse ausdrücklich mit der Schreibfestigkeit des Flash begründet ist.
Die Bremse begrenzt den *Abstand*, nicht die *Wiederholung*.

Ab Werk wird nur der **gleiche** Wert übergangen (Totband 0); ein größeres
Totband ist eine bewusste Entscheidung. Drei Dinge verhindern, dass daraus
eine Falle wird:

* Nach der Auffrischzeit (Vorgabe 600 s) geht auch der unveränderte Wert
  wieder hinaus — für den Fall, dass das Gerät ihn vergessen hat.
* Sagt die Quittung, dass das Gerät den Wert **nicht** übernommen hat, wird
  erneut gesendet.
* Ein übergangener Befehl wird als **Erfolg mit Begründung** gemeldet, nicht
  verschwiegen: der gewünschte Zustand steht ja am Gerät.

### Rückfall, wenn Loxone schweigt

Das README sagte bisher „Kein Watchdog" und schob die Aufgabe an Loxone: vor
dem geplanten Herunterfahren einmal `aktion=aus` senden. Das deckt einen
geplanten Neustart ab — keinen Ausfall des Miniservers, kein durchtrenntes
Netzwerkkabel, keinen gelöschten Baustein.

Der Dienst kann es selbst: kommt X Minuten kein neuer Lade- oder
Entladewert, gibt er die Regie zurück. **Ab Werk aus** — das greift in eine
laufende Anlage ein. Die Restzeit steht als `RESTZEIT` in der Statuszeile.

Er greift **genau einmal**. Ohne das schickte der Dienst im Takt weiter `aus`
hinterher und füllte den Flash mit genau der Sorte Wiederholung, die die
Sperre daneben verhindert. Und er nimmt nur Stellbefehle zurück — eine
Ladezustandsgrenze ist eine Einstellung und bleibt stehen.

### Schutzschwellen — und warum sie nicht blind sperren

Sollwerte abweisen, die dem Speicher nicht guttun: nicht weiter entladen
unter X %, nicht weiter laden über Y %, Temperatur außerhalb des Bereichs.
Ab Werk aus.

**Sie sperren nicht, wenn ihnen die Messung fehlt.** Ein Schutz, der bei
jedem Aussetzer den Speicher stilllegt, richtet mehr Schaden an als der Fall,
gegen den er schützt — und das Gerät hat sein eigenes Batteriemanagement;
diese Schwellen sind Komfort, nicht Sicherheit. Fehlt die Messung oder ist
sie älter als 15 Minuten, geht der Befehl durch **und das wird gemeldet**, in
der Antwort und im Protokoll. Ein Schutz, der stillschweigend durchlässt,
täuscht Sicherheit vor.

### MQTT sendet nur noch Änderungen

Bis 0.9.10 gingen bei Vorgabetakt 15 s rund 5760 Durchgänge am Tag mit je
etwa zwanzig Feldern **je Gerät** unverändert hinaus. Jetzt nur noch, was
sich geändert hat — und alle 300 s trotzdem alles, damit ein neu gestartetes
Gateway einen vollständigen Stand bekommt.

### Antwortzeit und Firmware

`MS` misst, wie lange das Gerät für die Antwort braucht. Ein Speicher, dessen
Antwortzeit von 40 auf 3000 ms steigt, hat ein Problem, lange bevor er ganz
ausfällt. Nur für HTTP-Geräte — ein MQTT-Gerät meldet von selbst, da gibt es
keine Anfrage, deren Dauer sich messen ließe.

`FW` ist ein Feld **ohne Vorgabe**, und das ist Absicht: unter welchem Namen
ein Zendure-Gerät seine Firmware meldet, ist nirgends belegt. Einen Namen zu
raten hieße, ein leeres Feld gegen ein falsches zu tauschen. Der
Feld-Erkunder zeigt, wie es bei Ihnen heißt; erst dann trägt `FW` einen Wert.

### Die Loxone-Vorlagen sind vollständig geworden

Gegen einen echten Export aus Loxone Config gemessen. Bis 0.9.10 fehlten:

* `HintText=""` am Wurzelelement, und zwar **vorn**
* `<Info templateType="2" minVersion="17010727"/>` als erstes Kindelement —
  gezählt über den Arbeitsordner: 32 von 51 Plugin-Ordnern setzen es, dieser
  war nicht darunter
* `Unit` und `HintText` an jedem Eintrag

Dazu trägt die Befehlserkennung jetzt das **führende Semikolon**. Ohne es
findet `LADEN=` auch die Stelle in `ENTLADEN=`; dass es bisher stimmte, lag
allein an der Reihenfolge der Zeile. Bestehende Eingänge müssen **nicht**
geändert werden.

Und es gibt drei Vorlagen statt einer: Messwerte, Energiezähler (mit eigenem
Zyklus von 300 s) und die Summe. Der Knopf war bis 0.9.10 fest auf Gerät 1
verdrahtet — bei sechs Geräten fehlten fünf Vorlagen.

## Version 0.9.10 — fünf Funktionen gegen die eigene Unsicherheit

Dieses Plugin sagt über sich selbst, was es nicht weiß: die
Eigenschaftsnamen der jeweiligen Firmware, die Wirkung der vier
Befehlssätze, die Einheit von Temperatur und Zellspannung. Bis 0.9.9 stand
das im Hilfetext und blieb dort. Diese Fassung gibt Ihnen die Messung in
die Hand.

Auch hier gilt: zu jeder Funktion gibt es eine Prüfzeile, die an 0.9.9
**rot** und an 0.9.10 **grün** ist.

### Feld-Erkunder und freie Feldzuordnung

Der Reiter *Test* führt jetzt **jede** Eigenschaft auf, die Ihr Gerät
geliefert hat — unter dem Namen, den *Ihre* Firmware benutzt —, mit Wert und
der Auskunft, ob das Plugin sie verwendet. Ein Punkt kennzeichnet die
Stellgrößen.

Und im Reiter *Einstellungen* lässt sich die Zuordnung umbiegen:

    Feld des Plugins   Vorgabe            eigener Name    gelesener Wert
    soc                electricLevel      meinSocFeld     71

Damit passt sich das Plugin an eine abweichende Firmware an, **ohne** dass
jemand Quelltext ändert. Leer lassen heißt „Vorgabe benutzen", nicht „keine
Zuordnung" — sonst verschwände ein Wert, sobald man ein Feld leert.

### Soll/Ist-Quittung: hat der Befehl gewirkt?

Die Statuszeile trägt drei neue Felder: `SOLL`, `SOLLALTER` und `SOLLOK`.
Der Dienst merkt sich nach jedem geglückten Schreibvorgang, **was** er
vorgegeben hat und woran sich das ablesen ließe, und vergleicht beim
nächsten Abruf.

Drei Antworten, nicht zwei:

| `SOLLOK` | Bedeutung |
|---|---|
| `1` | das Gerät meldet den vorgegebenen Wert zurück |
| `0` | es meldet etwas anderes, und die Nachlaufzeit ist um |
| `-` | noch keine Aussage möglich |

Der Strich ist der ehrliche Regelfall bei den drei `invoke`-Befehlssätzen:
dort ist **nirgends** belegt, in welcher Eigenschaft sich ein Befehl
niederschlägt. Wer es an seinem Gerät gesehen hat, trägt das Feld als
*Quittungsfeld* ein — dann urteilt die Quittung auch dort.

### Satz-Assistent

Das README sagte schon immer: „Ein falscher Satz führt nicht zu einer
Fehlermeldung — es passiert schlicht nichts." Und für Hub 2000,
SolarFlow 1600 AC+ und 4000 AC+ stand dort, man möge die Sätze „im Reiter
*Test* durchprobieren". Durchprobieren hieß bis 0.9.9: raten, senden, in der
Zendure-App nachsehen.

Der Assistent macht daraus eine Messung. Je Satz nimmt er alle
Eigenschaften auf, sendet **einen** Entladebefehl, wartet und vergleicht.
Was sich geändert hat, ist die Antwort — und zwar zweifach: welcher Satz
ankommt und welche Eigenschaft ihn quittiert.

Er ist ehrlich über seine Grenzen. `hyper2000` und `ace_aio` bauen für das
Entladen **buchstäblich dieselbe** Nachricht; sie unterscheiden sich nur
beim Laden. Der Assistent nennt deshalb beide und sagt, dass sie hier nicht
auseinanderzuhalten sind, statt einen davon zu benennen.

### Trockenlauf

`&dry=1` an jedem schaltenden Aufruf, dazu ein Haken im Reiter *Test*: der
Befehl wird vollständig fertiggerechnet — Grenzen, Rasterung, Befehlssatz,
Nutzlast — und **nicht** gesendet. Die Antwort nennt die fertige Nutzlast:

    TROCKENLAUF, nichts gesendet. Gesendet wuerde: HTTP
    http://192.168.1.50/properties/write {"properties":{"smartMode":1,
    "acMode":2,"outputLimit":250,"inputLimit":0},"sn":""}
    Auf 250 W gerastert (Schrittweite 50 W, schuetzt den Flash-Speicher).

Dafür muss die Steuerung nicht freigegeben sein — es wird ja nichts
geschrieben. Gemessen wurde beides: dass er rechnet, und dass die
Gegenstelle dabei **keinen** Schreibzugriff zählt.

### Temperatur-Einheit: Vorschlag statt Hilfetext

Der Reiter *Test* stellt alle drei Umrechnungen des aktuellen Rohwerts
nebeneinander, beurteilt jede an der Frage „kann das eine Akkutemperatur
sein?" und übernimmt sie auf einen Klick.

    Rohwert 2985
      roh              2985      unplausibel
      Zehntel-Kelvin    25,4 °C  plausibel      <- Vorschlag
      Zehntel          298,5 °C  unplausibel

Ein Vorschlag, keine Messung — und wo zwei Umrechnungen plausibel sind,
wird **keine** gewählt. Das ist kein Ausweichen: meldet Ihr Gerät die
Temperatur schon in Grad, kann 25 auch 2,5 Grad heißen. Das entscheidet ein
Thermometer, kein Plausibilitätstest.

### Was der Umbau darunter ändert

Befehle werden jetzt erst **gebaut** und dann gesendet. Das klingt nach
Innerei, trägt aber drei der fünf Funktionen zugleich: nur wer die fertige
Nutzlast in der Hand hat, kann sie zeigen ohne zu senden (Trockenlauf),
festhalten was er vorgegeben hat (Quittung) und zwei Sätze gegeneinander
halten (Assistent). `zd_befehl_senden()` ist die einzige Stelle, die ein
Gerät beschreibt — wer eine zweite baut, umgeht alle drei auf einen Schlag.

## Version 0.9.9 — neun Befunde aus einer zeilenweisen Durchsicht

Zu jedem Punkt gibt es eine Prüfzeile, die an 0.9.8 **rot** und an 0.9.9
**grün** ist. Eine Prüfung, die nur an der neuen Fassung grün wird, beweist
nichts über die alte — deshalb sind alle neun in beide Richtungen geeicht.

### Der MQTT-Lesepfad war zur Hälfte tot

Der Horcher abonniert je Gerät **beide** belegten Schreibweisen. Zerlegen
konnte die Auswertung nur die zweite:

```
/PK/DEV/properties/report      -> VERWORFEN
iot/PK/DEV/properties/report   -> 42
```

Ohne das führende `iot/` landete nur `properties` im Vergleich, und die
Meldung fiel lautlos heraus. Ein Gerät, das unter der ersten Form meldet,
blieb dauerhaft `OK=0` — ohne eine Zeile im Protokoll, während das
**Schreiben** weiter funktionierte, weil das immer über `iot/` läuft. Lesen
tot, Schreiben heil: die verwirrendste aller Fehlerlagen.

### Der HTTP-Status wurde nirgends geprüft

`ignore_errors => true` ist richtig — sonst käme bei einem Fehlerstatus gar
kein Körper an. Dann muss der Status aber selbst geprüft werden. Gemessen
gegen eine Gegenstelle:

| Fall | bisher | jetzt |
|---|---|---|
| Schreiben, Gerät antwortet HTTP 500 | `SET;OK=1` | `SET;OK=0` mit dem Wortlaut des Geräts |
| Lesen, Gerät antwortet HTTP 403 | Fehlerkörper wird als Messwert übernommen, `OK=1 ALTER=0` | als Störung erkannt, `OK` fällt, `ALTER` läuft |

Der zweite Fall wiegt schwerer: die Anlage sah gesund aus, obwohl nichts
gemessen wurde, und in `zustand.json` stand kein Fehler.

### Ein Tippfehler warf das ganze Formular weg

Ein einziges Leerzeichen in einer IP-Adresse verwarf Gerätename, Takt,
Schreibbremse, Schrittweite, Aufbewahrungsdauer, Wartezeit und
Temperaturumrechnung gleich mit. Jetzt wird die betroffene Zeile übergangen,
alles Übrige gespeichert und die Beanstandung daneben gemeldet.

Übergangen heißt: die **bisherige** Angabe derselben Zeile bleibt stehen. Sie
einfach wegzulassen wäre schlimmer als das alte Verhalten gewesen — dann
löschte ein Tippfehler das Gerät.

Das gilt nicht mehr (Entscheidung vom 30.09.2026): Bei einer Beanstandung wird
**nichts** gespeichert, auch nicht das Übrige. Dafür stehen die eingetippten
Werte danach wieder im Formular, das beanstandete Feld rot umrandet; das
Broker-Passwort kommt nie zurück. Auch still Zurechtgebogenes wird
beanstandet statt gespeichert: Anführungs- und Steuerzeichen in einem Feld
der Gerätetabelle, in Broker-Adresse oder Broker-Benutzer (bisher still
entfernt), ein unbekannter Weg, Befehlssatz, ein Modell außerhalb der
Auswahl und eine unbekannte Temperatur-Umrechnung (bisher still durch die
Vorgabe ersetzt). Nur Leerraum am Rand fällt still weg.

### Fremde Formulare wirkten

`htmlauth/` schützt gegen den unangemeldeten Aufruf — nicht dagegen, dass der
Browser eines angemeldeten Bedieners ein Formular abschickt, das auf einer
fremden Seite steht. Gemessen: ein POST mit nichts als `token_neu=1` würfelte
das Aktionstoken neu.

```
vorher : pruftokenpruftoken1234
nachher: 5zxg6v3fb7uzx69patkspcc8
```

Danach beantwortet der Endpunkt jeden virtuellen Eingang des Miniservers mit
HTTP 403 — die Überwachung ist tot, ohne jede Rückmeldung. Jedes Formular
trägt jetzt ein aus dem Aktionstoken abgeleitetes Merkmal, geprüft an **einer**
Stelle vor allen Handlern. Eine Zeile im Reiter *Test* zählt nach, ob wirklich
jedes Formular es mitschickt.

### „Rohdaten als JSON ansehen" zeigte keine Rohdaten

Der Knopf lieferte das bereits **umgesetzte** Abbild mit den Feldnamen dieses
Plugins. Gemessen mit einer Geräteantwort, die zwei unbekannte Eigenschaften
mitbrachte: keine davon war zu sehen. Damit führte der einzige Weg, den Hilfe
und README für den Hauptzweifel dieses Plugins nennen, ins Leere.

Neu ist `aktion=rohgeraet`: die Antwort des Geräts, unverändert, mit den
Eigenschaftsnamen Ihrer Firmware. Der Knopf zeigt jetzt dorthin; das
umgesetzte Abbild steht als zweiter Knopf daneben.

### Ein gestorbener MQTT-Horcher kam nie wieder

Neu gestartet wurde er nur, wenn sich die **Geräteliste** änderte. Stirbt
`mosquitto_sub` — Broker-Neustart, Netzhänger, ein fremdes `pkill` —, lieferten
alle MQTT-Geräte bis zum nächsten Dienstneustart nichts mehr, und der Wächter
merkte nichts: der PHP-Prozess lief ja. Der Wiederanlauf ist gebremst (5 s,
verdoppelnd bis 5 min), damit ein Broker, der die Anmeldung ablehnt, nicht
fünfmal je Sekunde einen neuen Prozess bekommt.

### Der Wächter konnte den Dienst vervielfachen

`dienst.sh` wartete nach dem Start genau eine Sekunde und löschte bei
negativem Befund die PID-Datei — **ohne** den eben gestarteten Prozess zu
beenden. Gemessen an echten Prozessen mit einem Start, der drei Sekunden
braucht: nach einem Wächterlauf liefen zwei Dienste auf derselben
Warteschlange, der nächste hätte den dritten nachgelegt. Jetzt wird bis zu
zehn Sekunden gewartet, im Fehlerfall aufgeräumt, und ein `flock` schließt
zwei gleichzeitige Läufe aus.

Dazu blieb nach einem *wirklich* gescheiterten Start der Sollmerker liegen —
der Wächter lief dann im Minutentakt in denselben Fehlschlag. Auslösbar allein
dadurch, dass jemand „Dienst starten" drückt, bevor ein Gerät eingetragen ist.

### Verlauf und Sollmerker überlebten kein Update

`plugininstall.pl` räumt `data/plugins/<ordner>/` bei **jedem** Update
vollständig ab. Dort lagen der SOC-Verlauf — eingestellt sind acht Tage — und
der Sollmerker. Nach jedem Update war die Kurve leer, und der Wächter startete
den Dienst nicht wieder.

Beides liegt jetzt in **`data/plugins/<ordner>.bestand`**, also *neben* dem
Ordner. Der Punkt im Namen ist kein Zufall: er liegt im selben Verzeichnis,
wird von `rm -rf <ordner>/` aber nicht getroffen. Vorhandene Verlaufsdateien
zieht der erste Start einmalig hinüber, und `uninstall` räumt den Ordner
wieder weg.

### Ein Semikolon im Gerätenamen zerlegte die Antwort

Der Eingabefilter entfernte Steuerzeichen und Anführungszeichen — Semikolon
und Gleichheitszeichen nicht. Der Name ging roh in eine semikolongetrennte
Zeile:

```
Name: Keller;OK=1;SOC=99
  1;Keller;OK=1;SOC=99;http;zensdk;Packs=1;OK=1
          ^^^^^^^^^^^^ frei getippter Text, und OK= steht zweimal
```

Eine Befehlserkennung `\iOK=\i\v` greift die erste Fundstelle — und das ist
der Name. Solche Namen werden jetzt beim Speichern abgewiesen, und die Ausgabe
säubert zusätzlich: in einer bestehenden Konfiguration kann so ein Name schon
stehen. Dasselbe galt für die Pack-Seriennummer im MQTT-Themenpfad; sie kommt
vom Gerät und lässt sich nicht abweisen, also wird sie bereinigt.

### Zwei Kleinigkeiten am Rande

Die Kennung des MQTT-Horchers hieß bei **jeder** Installation
`loxberry-zendure-<pid>`. `dienst.sh stop` und `preupgrade.sh` sammeln
herrenlose Horcher mit einem `pkill` auf diese Zeichenkette ein — ein Update
von `zendure_01` erschlug damit den Horcher der Installation `zendure` gleich
mit. Die Kennung trägt jetzt den Ordnernamen.

Und `uninstall` entfernte nur **eine** der beiden Sicherungen mit dem
Aktionstoken und meldete danach trotzdem, Token und Zugangsdaten seien fort.
Die von `preupgrade.sh` angelegte Zweitschrift blieb liegen. Eine unzutreffende
Sicherheitszusage ist schlimmer als gar keine, weil sie weitergegeben wird.

### Was beim Bau dieser Fassung schiefging

Der Sperrmerker gegen zwei gleichzeitige Läufe war zuerst als
`flock <datei> <befehl>` gebaut. In dieser Form **erbt** der gestartete Dienst
den Dateizeiger und hält die Sperre, solange er läuft — jedes spätere `stop`
wartete danach 60 Sekunden vergeblich und tat dann gar nichts. Gefunden hat
das nicht die Durchsicht, sondern der Prüfstand: die Zeile „stop beendet den
Dienst nicht" wurde rot. Behoben mit einer eigenen Dateizeigernummer, die beim
Start des Dienstes ausdrücklich geschlossen wird.

## Version 0.9.1 — nachgemessen und korrigiert

### Ein echtes Aktionstoken lag in der mitgelieferten Konfiguration

`config/zendure.json` und `config/zendure.backup.json` sind Vorlagen, die
LoxBerry bei der Installation nach `config/plugins/<ordner>/` legt. In beiden
stand ein **fertiges Aktionstoken** aus einer echten Installation.

Das ist genau der Schlüssel, der den unangemeldeten Endpunkt schützt — den,
über den sich der Speicher laden, entladen und begrenzen lässt. Wäre die
Datei so veröffentlicht worden, hätte **jede** Installation dasselbe, öffentlich
nachlesbare Token gehabt.

Beide Vorlagen tragen jetzt ein leeres Token. Das ist kein Verlust:
`zd_token()` erzeugt beim ersten Öffnen der Oberfläche ein zufälliges und
speichert es. Und der Endpunkt ist für den Zwischenzustand richtig gebaut —
er weist bei leerem Soll-Token **vor** dem Vergleich mit einer eigenen
Meldung ab, statt `hash_equals('', '')` zu vertrauen, das `true` liefert.

### `uninstall/uninstall` gab es nicht

Die Sicherung `config/plugins/<ordner>.backup.json` liegt bewusst neben dem
Konfigordner, damit sie ein Update übersteht — beim Deinstallieren bleibt sie
damit liegen, mitsamt Aktionstoken und, falls eingetragen, den Zugangsdaten
des MQTT-Brokers. Das Skript hält jetzt den Dienst an, überschreibt die
Sicherung und entfernt sie.

### Der Plugin-Ordner wird ermittelt, nicht geraten

`zd_paths()` fiel auf den festen Namen `zendure` zurück, sobald
`config/plugins/<ordner>` noch fehlte. Eine Zweitinstallation (`zendure_01`)
hätte damit die Konfiguration der ersten benutzt — und darin steht das
Aktionstoken. Maßgeblich ist jetzt `LBPPLUGINDIR`.

### Eine leere Befehlsdatei konnte in die Warteschlange geraten

`zd_befehl_senden()` schrieb `json_encode($befehl)` direkt weiter. Gibt
`json_encode` bei ungültigem UTF-8 `false` zurück, schreibt
`file_put_contents` null Byte und meldet **Erfolg** — der Rückgabewert ist
`0`, nicht `false`. Bei einem Speicher, der geladen oder entladen werden
soll, ist ein unlesbarer Befehl kein Schönheitsfehler.

Dreizehn Punkte aus einer Durchsicht: elf trafen zu, einer traf halb zu, einer
war falsch. Was beim Nachmessen zusätzlich auffiel, ist mit erledigt. Zu jedem
Punkt steht unten, was tatsächlich gemessen wurde — nicht, was plausibel klang.

### Was nicht zutraf, und was nur halb

**„`zd_mosq_heim()` schreibt eine ungültige mosquitto-Konfiguration."** Der
schwerwiegendste Vorwurf — und falsch. Behauptet wurde, `-h 127.0.0.1` in einer
Zeile werde nicht verstanden; Schlüssel und Wert gehörten getrennt. Nachgemessen
mit `mosquitto_sub 2.0.11` gegen einen toten Port:

```
so wie im Plugin: '-h 127.0.0.1'      -> Error: Connection refused
getrennte Zeilen: '-h' / '127.0.0.1'  -> Error: -h argument given but no host specified.
Langform:         'host 127.0.0.1'    -> Error: Unknown option 'host'.
```

Nur die Form, die im Plugin steht, funktioniert. Dass die Datei überhaupt
gelesen wird, zeigt der Gegenversuch: mit `-h gibtesnicht.invalid` kommt
*„Unable to connect (Lookup error.)"*, ohne die Datei *„Connection refused"*.
Und gegen einen nachgebauten Broker enthielt das CONNECT-Paket Benutzername und
Passwort. Die vorgeschlagene Änderung hätte MQTT für Hub 1200, Hub 2000,
Hyper 2000, Ace 1500 und AIO 2400 abgeschaltet — genau der Ausfall, den sie
verhindern sollte.

**„Log-Ende über `exec("tail -n 400")` lesen."** Der Speicherhinweis war
berechtigt, der Vorschlag ist der langsamste der drei Wege. 12.000 Zeilen
(610 kB), je 20 Durchläufe:

| Weg | Zeit | Speicher zusätzlich |
|---|---|---|
| bisher, ganz einlesen | 0,37 ms | 2048 kB |
| `exec("tail -n 400")` | 2,17 ms | 0 kB |
| **neu, rückwärts mit `fseek`** | **0,05 ms** | **0 kB** |

Ein Prozessstart kostet mehr, als das Einlesen je gespart hat. Umgestellt auf
`fseek`; die Ausgabe ist Zeile für Zeile dieselbe wie bisher.

### Zutreffend und behoben

**Zerteilte MQTT-Nachrichten gingen verloren.** `fgets()` liefert eine Zeile
auch dann, wenn sie noch nicht vollständig angekommen ist. Der Rest wurde als
eigene Nachricht gedeutet und verworfen. Reproduziert:

```
bisher:  thema1 => {"a":1}      neu:  thema1 => {"a":1}
         thema2 => {"b":              thema2 => {"b":2}
         VERWORFEN: '2}'               thema3 => {"c":3}
         thema3 => {"c":3}
```

Angefangene Zeilen werden jetzt zwischengespeichert und beim nächsten Durchlauf
vervollständigt; über 64 kB ohne Zeilenumbruch wird der Puffer verworfen und
gemeldet, damit ein hängender Broker den Speicher nicht füllt.

**`apt-get install` in `postinstall.sh`.** Das konnte nie gelingen —
`postinstall.sh` läuft als Benutzer `loxberry`, apt braucht root. Weil die
Ausgabe nach `/dev/null` ging, sah man nur den Ersatztext dahinter.
`mosquitto-clients` steht jetzt in **`dpkg/apt`**; das ist der vorgesehene Weg,
und LoxBerry installiert es mit den nötigen Rechten.

**MQTT-Horcher überlebte den Stopp.** `proc_terminate()` schickt SIGTERM und
kehrt sofort zurück; `mosquitto_sub` lief bei einem Neustart mitunter weiter und
hielt die Broker-Verbindung. Jetzt wird bis zu zwei Sekunden gewartet, danach
SIGKILL. Der Aufruf beginnt mit `exec`, damit kein Shell-Zwischenprozess bleibt.

**Konfiguration mit dem Broker-Passwort kurzzeitig lesbar.** Geschrieben wurde
erst, `chmod` kam danach:

```
bisher: während des Schreibens 0644, danach 0600
neu   : während des Schreibens 0600, danach 0600
```

**Akkupacks blieben ewig stehen.** Eine einmal gesehene Seriennummer wurde nie
wieder entfernt — ein ausgebauter Akku erschien weiter mit dem Ladestand vom
Ausbautag. Ein Wert, der sich nie mehr ändert und trotzdem wie eine Messung
aussieht, ist schlimmer als gar keiner. Nach sechs Stunden ohne Meldung fällt
ein Pack heraus.

**Prozessprüfung traf Fremdprozesse.** `grep` über die gesamte Befehlszeile
erkannte auch einen Editor mit geöffneter `zendure_dienst.php`, sobald die
Prozessnummer wiederverwendet wurde. Geprüft wird jetzt argumentweise: zweites
Argument gleich unser Skript **und** erstes Argument ein PHP.

**Ohne JavaScript war die Seite leer.** `.sm-seite` steht auf `display:none`,
und `sm-active` setzte erst das Skript — der Kommentar an der Reiterleiste
behauptete das Gegenteil. Der Server entscheidet jetzt mit, welcher Reiter offen
ist; nachgeprüft unter PHP 7.4 und 8.1 für alle Reiter und für einen ungültigen
`form`-Wert.

**Reiterliste stand dreimal da** — als Positivliste, als Leiste und als `id`.
Jetzt entsteht alles aus einem Feld; vergessen kann man nichts mehr.

**Wartezeit im Webfrontend auf 20 s gedeckelt** — länger als so mancher
Webserver wartet, der Benutzer sah einen 504 statt einer Auskunft. Jetzt 10 s;
der Dienst arbeitet den Befehl trotzdem zu Ende, das Ergebnis steht im
Protokoll.

**Antwortdateien blieben liegen** und sammelten sich im Datenordner. Gelesen ist
erledigt, also gelöscht.

**Gerätenummer `"01"`** bestand die Prüfung, wurde vom Dienst aber mit Zahlen
verglichen und fand kein Gerät. Jetzt als Ganzzahl weitergegeben.

**Cron rief `dienst.sh` unmittelbar auf** — ohne Ausführungsrecht schlägt das
lautlos fehl, die Ausgabe geht nach `/dev/null`. Jetzt ausdrücklich über
`/bin/bash`.

## Zwei Wege, beide lokal

| | HTTP | MQTT |
|---|---|---|
| Geräte | SolarFlow 800 / 800 Plus / 800 Pro, AC-Reihe | Hub 1200, Hub 2000, Hyper 2000, Ace 1500, AIO 2400 |
| Einrichtung | IP-Adresse eintragen, fertig | Gerät einmalig auf den LoxBerry-Broker umstellen |
| Abruf | `GET http://<ip>/properties/report` | Gerät meldet von selbst |
| Schreiben | `POST http://<ip>/properties/write` | `iot/<Produktschlüssel>/<Gerätekennung>/properties/write` bzw. `.../function/invoke` |
| Zendure-App | läuft weiter | verliert die Verbindung zu diesem Gerät |

Ein Gerät kann entweder Cloud oder lokal, nicht beides.

## Reines PHP

Kein Python, keine virtuelle Umgebung, kein Umweg um PEP 668. Gebraucht werden
nur `mosquitto_sub` und `mosquitto_pub` — und die auch nur, wenn mindestens ein
Gerät über MQTT läuft. Die Broker-Zugangsdaten stehen dabei **nicht** auf der
Kommandozeile, sondern in der Vorgabedatei von mosquitto mit den Rechten 0600;
auf der Kommandozeile stünden sie in der Prozessliste.

## Aufbau

    bin/zendure_dienst.php    Abrufdienst: HTTP-Abruf, MQTT-Horcher,
                              Befehlswarteschlange, MQTT-Publish, Selbsttest
    bin/dienst.sh             Start, Stopp, Wächter
    cron/cron.01min           minütlicher Wächter
    webfrontend/htmlauth/     Bedienoberfläche (fünf Reiter)
    webfrontend/html/         Endpunkt für den Miniserver + gemeinsame Bibliothek

Und ein Ordner, der **nicht** im Archiv liegt, sondern zur Laufzeit entsteht:

    data/plugins/<ordner>.bestand/    SOC-Verlauf, Sollmerker, Energiezähler

Er liegt bewusst NEBEN `data/plugins/<ordner>`, weil der Installer diesen bei
jedem Update vollständig abräumt. `uninstall` entfernt ihn wieder.

Drei Aufgaben, drei Dateien. Weder Oberfläche noch Endpunkt sprechen je selbst
mit einem Gerät — sie lesen den Zwischenspeicher und legen Befehle in einer
Warteschlange ab, die der Dienst im Sekundentakt abarbeitet.

## Vier Befehlssätze

Die Geräte nehmen Steuerbefehle in **unterschiedlicher Form** entgegen. Ein
falscher Satz führt nicht zu einer Fehlermeldung — es passiert schlicht nichts.
Jede Form ist im Quelltext der offiziellen Home-Assistant-Integration
nachgesehen:

| Satz | Form | Geräte |
|---|---|---|
| `zensdk` | `properties/write` mit `smartMode`, `acMode`, `outputLimit`, `inputLimit` | SolarFlow 800 / 2400 |
| `hyper2000` | `function/invoke` `deviceAutomation`, `autoModelValue` als Objekt, Laden über `autoModelProgram 1` mit Preisliste | Hyper 2000 |
| `ace_aio` | wie oben, aber Laden über `autoModelProgram 2` ohne Preisliste | Ace 1500, AIO 2400 |
| `hub` | `autoModelValue` als **blosse Zahl** statt als Objekt; kein Netzladen | Hub 1200 |

Nicht nachgesehen und deshalb **nicht** in der Modelltabelle: Hub 2000,
SolarFlow 1600 AC+, SolarFlow 4000 AC+. Für diese wird der Satz von Hand
gewählt und im Reiter *Test* durchprobiert.

## Schreibbremse — bitte nicht abschalten

Die offizielle Integration merkt zur Ace 1500 an, dass jeder Schreibvorgang im
Flash des Geräts landet und ein ungebremster Regelkreis dessen
Schreibfestigkeit binnen Monaten aufbrauchen würde. Dieses Plugin lässt deshalb
für **alle** Geräte höchstens einen Befehl je 30 s durch und rastert Sollwerte
auf 50 W. Die Rasterung wird in der Antwort gemeldet, nicht verschwiegen.

**Folge für Loxone:** Der Sendetakt muss länger sein als die Bremse. 60 s gegen
30 s Bremse ist ein sicheres Verhältnis.

Seit 0.9.11 kommt die **Wiederholungssperre** dazu, und sie wirkt stärker als
die Bremse: ein unveränderter Sollwert wird gar nicht erst geschrieben. Bei
60 s Takt fallen damit statt 1440 Schreibvorgängen am Tag nur noch die
tatsächlichen Änderungen an.

Davor sitzt am Endpunkt die **Gleichwert-Unterdrückung**: derselbe Wert
innerhalb von 60 s erreicht den Dienst gar nicht und wird mit
`UNVERAENDERT=1` beantwortet. Bisher kam ein wiederholter gleicher Wert
innerhalb der Bremse als `OK=0` mit HTTP 500 „Schreibbremse“ zurück, und `aus`
sowie die Grenzen gingen ohne Bremse jedes Mal an das Gerät.

## Watchdog: das Gerät hat keinen, das Plugin kann einen

Zendure stoppt nicht von selbst, wenn Loxone schweigt — ein gesetzter Sollwert
bleibt stehen. Bis 0.9.10 stand hier, man möge Loxone vor dem geplanten
Herunterfahren einmal `aktion=aus` senden lassen. Das deckt einen geplanten
Neustart ab, aber keinen Ausfall.

Seit 0.9.11 kann der Dienst die Regie nach einer einstellbaren Zeit selbst
zurückgeben (*Einstellungen → Rückfall*). **Ab Werk aus.**

## Endpunkte für Loxone

Alle Aufrufe brauchen das Token aus dem Reiter *Einbindung in Loxone*.

| Aufruf | Zweck |
|---|---|
| `?token=T&aktion=status&geraet=N` | `ZENDURE;OK=..;SOC=..;SOCMIN=..;SOCMAX=..;PV=..;HAUS=..;NETZ=..;LADEN=..;ENTLADEN=..;BATP=..;GRENZEAUS=..;GRENZEEIN=..;ACMODUS=..;PACKS=..;DVOLT=..;TEMP=..;ZAEHLER=..;MS=..;FW=..;SOLL=..;SOLLALTER=..;SOLLOK=..;RESTZEIT=..;ALTER=..` |
| `?token=T&aktion=packs&geraet=N` | Werte je Akkupack |
| `?token=T&aktion=liste` | alle eingerichteten Geräte |
| `?token=T&aktion=summe` | `SUMME;OK=..;N=..;NOK=..;SOC=..;KAPAZ=..;RESTKWH=..;PV=..;HAUS=..;NETZ=..;BATP=..;ALTER=..` — Ladezustand nach Kapazität gewichtet, fail closed |
| `?token=T&aktion=energie&geraet=N` | `ENERGIE;OK=..;ZEITRAUM=..;PV=..;HAUS=..;NETZ=..;LADEN=..;ENTLADEN=..;GLADEN=..;GENTLADEN=..;WIRKUNG=..;ZYKLEN=..;TAKT=..;ALTER=..` — dazu `&zeitraum=tag`, `monat` oder `jahr` |
| `?token=T&aktion=roh` | das umgesetzte Abbild als JSON — mit den Feldnamen dieses Plugins |
| `?token=T&aktion=rohgeraet[&geraet=N]` | die Antwort des Geräts, unverändert — mit den Eigenschaftsnamen Ihrer Firmware |
| `?token=T&aktion=entladen&watt=W` | Abgabe ins Hausnetz vorgeben |
| `?token=T&aktion=laden&watt=W` | aus dem Netz laden |
| `?token=T&aktion=leistung&watt=W` | laden und entladen in einer Zahl (seit 0.9.47): positiv = laden, negativ = ins Haus abgeben, 0 = anhalten; `W` von −99999 bis 99999 |
| `?token=T&aktion=aus` | Regie an das Gerät zurückgeben |
| `?token=T&aktion=socmin&prozent=P` | untere Ladezustandsgrenze |
| `?token=T&aktion=socmax&prozent=P` | obere Ladezustandsgrenze |
| `?token=T&aktion=grenzeein&watt=W` | obere Schranke für die Ladeleistung |
| `?token=T&aktion=grenzeaus&watt=W` | obere Schranke für die Abgabeleistung |
| `?token=T&aktion=abruf` | sofort abrufen |
| `…&von=K` (an jedem schaltenden Aufruf, optional) | Kennung des Schreibers für die Schreiber-Wache (unten) |
| `?selftest=1&token=T` | `SELFTEST;OK=1;TOKEN=OK` — prüft Erreichbarkeit und Token, **löst nichts aus** |

**Ein Strich als Wert** heißt: das Gerät hat dieses Feld nicht geliefert. Es
wird bewusst keine 0 gesendet — eine 0 wäre eine stille Falschaussage. Loxone
behält dann den letzten gültigen Wert; deshalb gehören `ALTER` und `OK` immer
mit ausgewertet.

Schaltende Aufrufe antworten mit `SET;OK=…`: `1` erledigt, `0` abgelehnt (mit
Grund), `2` eingereiht, aber ohne Antwort in der Wartezeit.

Ein schaltender Aufruf (auch `abruf` und `dry=1`) an eine Gerätenummer, die im
Reiter *Einstellungen* nicht (oder ohne Adresse) eingerichtet ist, bekommt HTTP 404
`SET;OK=0;AKTION=…;GRUND=GERAET_UNBEKANNT;N=…` (`N` = Zahl der eingerichteten
Geräte); gesendet wird nichts. Maßgeblich ist die Geräteliste der
Einstellungen, nicht der letzte Abruf. Bisher kam hier HTTP 200 mit der
Statuszeile `ZENDURE;OK=0;GRUND=GERAET_UNBEKANNT`, auch für ein eingerichtetes
Gerät, solange es im letzten Abbild fehlte. Ein gerade eingetragenes Gerät
übernimmt der Dienst mit seinem nächsten Abruf; bis dahin lehnt er einen
Befehl daran mit `OK=0` ab. Lesende Aufrufe (`status`, `packs`) zu
einer unbekannten Nummer antworten weiter mit HTTP 200 und
`OK=0;GRUND=GERAET_UNBEKANNT`. `geraet` nimmt die Nummer ohne führende Null:
`geraet=01` wird mit HTTP 400 `GRUND=PARAMETER` abgewiesen.

Derselbe Sollwert (`laden`, `entladen`, `aus`, `socmin`, `socmax`, `grenzeein`,
`grenzeaus`) je Gerät wird innerhalb von 60 s nicht erneut gesendet: die
Antwort ist `SET;OK=1;AKTION=…;UNVERAENDERT=1;SEIT_S=…` mit HTTP 200.
`laden`, `entladen` und `aus` gelten dabei als ein Sollwert, die Leistung;
`leistung` zählt als `laden` beziehungsweise `entladen` mit dem Betrag.
Ein anderer Wert geht sofort an den Dienst, dort gilt weiter die
Schreibbremse. `abruf` und `dry=1` sind nicht betroffen. Lässt sich der
Merker dafür nicht öffnen, antwortet der Endpunkt mit HTTP 503
`GRUND=GLEICHWERT_MERKER` und sendet nichts.

**Schreiber-Wache:** Jeder schaltende Aufruf darf `&von=<kennung>` tragen
(1 bis 32 Zeichen aus Buchstaben, Ziffern, `_` und `-`); die Loxone-Vorlage
setzt am Ende jeder Befehlsadresse `von=loxone`. Kennungen der Hausplugins:
`loxone`, `einspeisebremse`, `awattar`, `evcc`. Eine ungültige Kennung wird mit
HTTP 400 `SET;OK=0;AKTION=…;GRUND=VON` abgewiesen, es wird nichts eingereiht;
eine Adresse ohne `von` geht immer und erscheint als „ohne Kennung“. An den
Sollwert-Befehlen (`laden`, `entladen`, `aus`, `socmin`, `socmax`, `grenzeaus`,
`grenzeein`) merkt sich der Endpunkt je Gerät Kennung und Absenderadresse;
`abruf` und lesende Aufrufe sind nicht betroffen.

* **Melden (ab Werk an):** Schicken innerhalb des Zeitfensters (ab Werk 15 min,
  einstellbar 1–120) mehrere Schreiber Sollwerte an dasselbe Gerät, steht das
  gebremst im Protokoll, im Reiter *Test* (Tabelle „Schreiber der letzten 24
  Stunden“) und in jeder weiteren Antwort als `;SCHREIBER=n` vor `MELDUNG`.
  Abgewiesen wird nichts. Mit einem Schreiber bleibt die Antwort, wie sie war.
  Auf Wunsch kommt eine LoxBerry-Meldung dazu, sobald neue Schreiber
  hinzukommen (ab Werk aus).
* **Fremde Schreiber abweisen (ab Werk aus):** Sollwerte eines Schreibers, der
  nicht in der Liste der erlaubten Schreiber steht, bekommen HTTP 409
  `SET;OK=0;AKTION=…;GRUND=FREMDSCHREIBER`, und nichts wird eingereiht; ein
  Trockenlauf (`dry=1`) bekommt dieselbe Antwort mit `;DRY=1`. Die Liste nennt je
  Eintrag eine Kennung, eine Adresse oder Kennung@Adresse (höchstens 16). Das gilt
  auch für `aus`: beim Befehlssatz zensdk setzt es dieselben Werte wie `entladen`
  mit 0 W, ist also ein Sollwert. Der Rückfall des Dienstes und die Knöpfe im
  Reiter *Test* gehen nicht durch den Endpunkt und sind nicht betroffen. Erst
  einschalten, wenn der Reiter *Test* eine Woche lang nur die erwarteten Schreiber
  zeigt.
* Lässt sich der Merker (im Datenordner, je Gerät) nicht schreiben, geht der
  Befehl trotzdem hinaus; die Antwort trägt dann `;WACHE=MERKER`. Der Trockenlauf
  merkt sich nichts, prüft die Sperre aber wie echt. Gleichwert-Unterdrückung und
  Schreibbremse bleiben, wie sie waren. Ein neues MQTT-Thema gibt es nicht. Nach
  einem Update beginnt die Wache leer.
* Eine bestehende Einbindung ohne `von=loxone` arbeitet weiter. Es genügt, an die
  bestehenden Befehle `&von=loxone` anzuhängen, statt die Vorlage neu zu
  importieren — ein Neuimport legt die Befehle doppelt an.

Jeder schaltende Aufruf nimmt zusätzlich **`&dry=1`**: dann wird der Befehl
vollständig fertiggerechnet und **nicht** gesendet; die Antwort nennt die
fertige Nutzlast. Dafür muss die Steuerung nicht freigegeben sein.

**`SOLL`, `SOLLALTER` und `SOLLOK`** beantworten die Frage, die eine reine
Messwertzeile nicht beantwortet: hat das Gerät den zuletzt gesetzten Wert
übernommen? `SOLLOK=-` heißt „noch keine Aussage" — bei den drei
`invoke`-Befehlssätzen der Regelfall, solange kein Quittungsfeld eingetragen
ist.

## Nicht belegte Einheiten

Temperatur und Zellspannung reicht die Home-Assistant-Integration unverändert
durch — in welcher Einheit sie kommen, steht nirgends. Das Plugin zeigt sie
deshalb ab Werk **roh** an und bietet im Reiter *Einstellungen* zwei
Umrechnungen zur Auswahl, die man nach einem Blick auf den Rohwert einschaltet.

## Datenschutz

Keine persönlichen Daten im Plugin, keine Verbindung nach außen. Alles bleibt
im Heimnetz.

## Lizenz

MIT — siehe [LICENSE](LICENSE). Alle Protokollangaben stammen aus
[Zendure/Zendure-HA](https://github.com/Zendure/Zendure-HA) (ebenfalls MIT).

Zendure und SolarFlow sind Marken der Zendure Technology Co., Ltd. Dieses
Plugin steht in keiner Verbindung zu diesem Unternehmen und wird von ihm
weder herausgegeben noch unterstützt.

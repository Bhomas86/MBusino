# MBusino – Entwicklungs- und Testplan

Stand: 2026-12-04
Status: V0 in Arbeit. Keine funktionalen Firmwareänderungen implementiert oder getestet.
Fork: [Bhomas86/MBusino](https://github.com/Bhomas86/MBusino)
Upstream: [Zeppelin500/MBusino](https://github.com/Zeppelin500/MBusino)
Testbasis: Firmware v1.3.4, Commit `be5159c56227c225f90e5740393a3a5632003665`.

## Ziel und Arbeitsweise

MQTT-Verkehr und Ressourcenbedarf reduzieren, Home-Assistant-Geräteverwaltung verbessern und sichere Firmwareupdates ermöglichen. Bestehende Installationen, MQTT-Topics, Entitäten und Langzeitstatistiken müssen soweit möglich kompatibel bleiben. Keine Änderungen am M-Bus-Abfrageintervall als Teil dieser Optimierung.

Diese Datei ist die zentrale Checkliste. Nach jeder Implementierung und jedem Test aktualisieren: Status, Datum, Commit/Build, Messwerte, Testnachweis, offene Fehler. Ein Häkchen erst nach belegtem Abschluss setzen; bei Regression wieder öffnen. Fehlende Messungen nicht als bestanden markieren. Keine Zugangsdaten, IP/MAC-Adressen, personenbezogene Zählerdaten oder unbereinigten MQTT-Payloads veröffentlichen.

## Lieferumfang: genau drei Upstream-Pull-Requests

| PR | Pakete | Inhalt | Status |
| --- | --- | --- | --- |
| 1 | V1, V2, V3 | MQTT traffic optimization and optional JSON publishing | Geplant |
| 2 | V4 | Home Assistant device hierarchy and configurable meter names | Geplant |
| 3 | V5 | Home Assistant firmware update entity and optional automatic OTA | Geplant |

V0 ist interne Infrastruktur, kein eigener Upstream-PR. Die drei PRs sollen unabhängig gegen die jeweils vom Maintainer bestätigte Zielbranch gebaut und getestet werden. Gemeinsame Änderungen an Discovery/Settings gezielt auf Konflikte prüfen; PR 2 und 3 dürfen PR 1 nicht voraussetzen. Temporäre Integrationsbranches für kombinierte Tests zulässig. Keine Test-BINs, internen Planungsdateien oder unnötigen Build-Artefakte in Upstream-PRs aufnehmen. Upstream vor Einreichung erneut abgleichen; keine PRs ohne abschließende Prüfung und Freigabe erstellen.

## Referenzinstallation und Messungen

- Hardware: MBusinoNano5S, ESP32-C3 SuperMini; v1.3.4 OTA erfolgreich.
- 2 Wärmemengenzähler, M-Bus-Intervall 30 s; ca. 60 s je Zähler.
- MQTT: Mosquitto, Home Assistant Autodiscovery aktiv.
- Messungen zählen neue Publish-Nachrichten im Namespace MBusino/#, ohne initiale Retained-Zustellung. Discovery unter homeassistant/# separat erfassen; bisher nicht enthalten.

| Messgröße | v1.0.2 (60 s) | v1.3.4 (300 s) | v1.3.4 pro Minute |
| --- | ---: | ---: | ---: |
| Settings | 138 | 720 | 144 |
| Debug | 22 | 110 | 22 |
| Zählerdaten | 190 | 562 | 112,4 |
| Gesamt | 350 | 1392 | 278,4 |

v1.3.4: jeweils 281 Nachrichten pro Zähler; je 5 JSON-Pakete, 5 Header-Runden, 4 Einzelmesswert-Runden bei Zähler 1. Verdacht: Discovery-Zyklus überspringt Messwerte; Quellcodezweig bestätigt, korrelierte Laufzeitmessung noch offen. Alte und neue Messdauer unterscheiden sich; beobachtete Reduktion 20,5 %, keine kontrollierte kausale CPU-Aussage.
FreeHeap v1.0.2: 174632 B, minFreeHeap 166552 B. v1.3.4: FreeHeap 169792 B, minFreeHeap 159116 B (2026-12-04, 2 Zähler, 30000 ms). Differenz −4840 B bzw. −7436 B; unterschiedliche Laufzeiten, keine kontrollierte kausale Aussage.
Historische System-CPU-Stichprobe (vor MBusino-Update und OpenDTU-Intervalländerung): HA Core 5,83 %, Mosquitto 1,22 %; keine isolierte MBusino-Referenz.

Quellcode-Referenzen v1.3.4:
- [Settings alle 10 s](https://github.com/Zeppelin500/MBusino/blob/v1.3.4/src/MBusinoNano5S/MBusinoNano5S.ino#L702)
- [Debug](https://github.com/Zeppelin500/MBusino/blob/v1.3.4/src/MBusinoNano5S/MBusinoNano5S.ino#L779)
- [JSON](https://github.com/Zeppelin500/MBusino/blob/v1.3.4/src/MBusinoNano5S/MBusinoNano5S.ino#L941)
- [Discovery/Einzelwerte](https://github.com/Zeppelin500/MBusino/blob/v1.3.4/src/MBusinoNano5S/MBusinoNano5S.ino#L1009)
- [Autodiscovery](https://github.com/Zeppelin500/MBusino/blob/v1.3.4/src/MBusinoNano5S/autodiscover.h)

## V0 – Entwicklungsumgebung und Baseline (intern)

Status: IN ARBEIT
Branch: [build/firmware-ci](https://github.com/Bhomas86/MBusino/tree/build/firmware-ci)

- [x] Fork erstellen und Zugriff prüfen.
- [x] Offizielle Firmware v1.3.4 als Referenz festlegen.
- [x] Referenzmessung MBusino/# über 300 s erfassen.
- [x] Build-Branch von v1.3.4 erstellen.
- [x] [Arduino-CLI-Workflow](https://github.com/Bhomas86/MBusino/blob/build/firmware-ci/.github/workflows/reference-build.yml) erstellen (Commit bb2a6a87050736ed43f58fce4a564399113ae55e).
- [x] Zentralen Projektplan erstellen.
- [x] GitHub Actions aktivieren und ersten Lauf nachweisen: [Run 47304681408](https://github.com/Bhomas86/MBusino/actions/runs/47304681408), erfolgreich.
- [x] Unveränderten Nano5S-Quellcode erfolgreich kompilieren; [Artefakt 15825931866](https://github.com/Bhomas86/MBusino/actions/runs/47304681408/artifacts/15825931866) vorhanden, 1289184 B BIN, SHA256SUMS im Build erzeugt.
- [x] Heruntergeladene eigene Nano5S-OTA-BIN lokal in Termux verifiziert: SHA256 ed2a8e74ca49ba2bb14f68ff69b1e3ef9a3eb871810a2d5d463b407d82428f8c stimmt exakt mit CI-Referenz überein.
- [x] Arduino CLI 1.6.0 und Bibliotheksversionen im Workflow festlegen; Nano5S-Abhängigkeiten durch ersten Build bestätigt. Zusätzliche Bibliotheken anderer Varianten noch im Matrix-Build zu prüfen; keine bitidentische Reproduktion behaupten.
- [x] Offizielle Nano5S-Partitionstabelle und Build-Größen prüfen: je OTA-Slot 1310720 B, BIN 1289184 B, Reserve 21536 B; statischer RAM 61720 B von 327680 B.
- [x] Offizielle Nano5S-OTA-BIN v1.3.4 lokal vorhanden: SHA256 stimmt mit der aus dem Upstream-Binary berechneten Prüfsumme überein; 1290688 B im Upstream.
- [x] Offizielles USB-Rettungspaket vollständig lokal vorhanden und alle drei BIN-Dateien per SHA256 gegen Upstream v1.3.4 verifiziert.
- [x] USB-Verbindung und Bootmodus am ESP32-C3 vom Nutzer erfolgreich bestätigt; offizielles Rettungspaket vorhanden.
- [ ] Tatsächlich installierte Gerätepartitionierung lesend prüfen; keine Wiederherstellung/Erase durchgeführt.
- [x] MBusino-Einstellungen und HA-Konfiguration lokal gesichert; Nutzer bestätigt beide Sicherungen (inkl. HA-Datenbank). Entitätszuordnung bereits als TSV erfasst. Wiederherstellung nicht praktisch getestet.
- [x] HA-Zustandsstichprobe: 52 aktive MQTT-Sensoren mit MBusino im Entity-ID-Namen, 26 je Zähler (16 Records inkl. berechneter Leistung + 10 Header), alle mit gültigem Zustand.
- [x] JSON-Struktur Zähler 1 erfasst und synthetisches Testfixture mit 27 Records erstellt: [sensostar-reference-synthetic.json](tests/fixtures/sensostar-reference-synthetic.json).
- [x] JSON-Struktur Zähler 2 mit Zähler 1 verglichen: 27 Records, identische Reihenfolge/Metadaten; [zweites synthetisches Fixture](tests/fixtures/sensostar-warmwater-synthetic.json) erstellt.
- [x] MQTT-Discovery lokal erfasst (76 Nachrichten); vier repräsentative Konfigurationen geprüft und als [Discovery-Referenzfixture](tests/fixtures/discovery-v1.3.4-reference.json) gespeichert.
- [x] 76 eindeutige Discovery-Topics bestätigt (38 pro Zähler); aktive HA-Gerätezuordnung über device_entities geprüft: 52 Entitäten (26 pro Zähler).
- [x] HA-Geräteseite visuell geprüft: zusätzliche Records ausgegraut/ohne Messwert; Nutzer bestätigt individuell umbenannte Entitäten.
- [x] Entity Registry geprüft: 76 MQTT-Entitäten, 52 aktiv, 24 disabled_by=user. Entity-ID, Unique-ID, individueller Anzeigename und Deaktivierungsstatus lokal als TSV gesichert.
- [x] Aktive YAML-Referenzen auf MBusino erfasst: zwei Leistungssensoren in Templates, zwei Energiesensoren in monatlicher Zählerstandsmail.
- [x] COP-Template und direkte Dashboard-Abhängigkeiten analysiert: sechs relevante MBusino-Entitäten; bestehende kW/kWh-Anzeige bzw. W für power_calc erhalten.
- [x] COP-Stichprobe im Stillstand geprüft: alle zehn abgefragten Entitäten gültig, direkte Leistung kW/measurement, power_calc W/measurement, Energie kWh/total_increasing; COP 0 bei thermischer Leistung 0 und elektrischer Leistungsaufnahme >0.
- [x] Statistik-Übersicht vor Hardwaretest geprüft: bei sichtbaren aktiven MBusino-Entitäten keine Warnungen; vorhandene Warnungen betreffen offenbar benutzerseitig deaktivierte Records. Keine Statistikreparatur vorgenommen.
- [ ] Historische Kontinuität der beiden Energiezähler und COP unter aktiver Wärmeerzeugung beim Hardware-/Migrationstest prüfen; genaue Warnungsursache deaktivierter Entitäten bei Bedarf separat prüfen.
- [x] [Read-only-Messscript](tools/measure-mqtt.sh) und [lokales V0-Testprotokoll](V0_TEST_PROTOCOL.md) vorbereitet; Script am produktiven Broker erfolgreich ausgeführt (301 s, 1500 Nachrichten).
- [x] Erste erweiterte Referenzmessung (MQTT-Anzahl, Payload-/Topic-Bytes, Discovery) dokumentieren.
- [x] Erste Laufzeit-Heap-Stichprobe v1.3.4 dokumentieren (169792 / 159116 B).
- [x] MQTT-Aktualisierungsabstände direkt gemessen: je Zähler 60 s, Versatz 30 s; unveränderte Werte werden ebenfalls übertragen.
- [x] Erste CPU-Referenzmessung HA Core/Mosquitto dokumentiert: 20 Stichproben, 343 s zwischen erster und letzter Stichprobe, Mittelwerte 7,10 % / 0,66 %. [CSV-Rohmesswerte](tests/baselines/2026-12-04-v1.3.4-cpu.csv).
- [x] Zweite erweiterte MQTT-Referenzmessung dokumentiert: 1500 Nachrichten in 301 s, 33777 Payload-B, 48650 Topic-B.
- [x] Dritte erweiterte MQTT-Referenzmessung dokumentiert; alle drei Wiederholungen mit je 1500 Nachrichten abgeschlossen. [CSV](tests/baselines/2026-12-04-v1.3.4-mqtt.csv).
- [x] Heap-Verlauf dokumentiert: 30 Stichproben, FreeHeap 169792–173072 B (Mittel 170993,87 B), MinFreeHeap konstant 159116 B. [CSV](tests/baselines/2026-12-04-v1.3.4-heap.csv).
- [x] Separaten Mosquitto-Testbroker als Docker-Stack eingerichtet; Version 2.1.4 startet laut Nutzerlogs fehlerfrei, zunächst keine Retained-Nachrichten oder Clients.
- [x] Testbroker am Docker-Host über veröffentlichten Port geprüft: authentifiziertes Publish (QoS 1), anschließendes Subscribe und Retained-Zustellung erfolgreich.
- [x] Anonymer MQTT-Zugriff wird korrekt verweigert; authentifizierter Zugriff mit lokal gespeicherten Test-Zugangsdaten funktioniert auch ohne Root-Rechte.
- [x] Authentifizierten MQTT-Zugriff auf den separaten Testbroker von einem anderen LAN-Gerät (HA-SSH-Terminal) erfolgreich geprüft; Retained-Testnachricht empfangen.
- [x] Separate Home-Assistant-Container-Testinstanz auf bestehendem Docker-Host installiert (Nutzerbestätigung).
- [x] MQTT-Integration der separaten HA-Testinstanz mit isoliertem Broker verbunden (Nutzerbestätigung nach Bereinigung/Neusetzen der lokalen Test-Zugangsdaten).
- [x] Vier synthetische Discovery-Referenzkonfigurationen und fünf Status-/Messwertnachrichten erfolgreich per MQTT QoS 1 retained an isolierten Testbroker übertragen (Nutzerprotokoll).
- [x] Synthetische Discovery in separater HA-Testinstanz erfolgreich: ein Gerät MBusino, Hersteller MBusino, Modell V1.3.4 und vier Sensoren mit korrekten Werten/Einheiten laut Nutzer-Screenshot.
- [x] Entity-IDs und Unique-IDs aller vier synthetischen Discovery-Entitäten exakt gegen Referenz bestätigt; alle vier derselben internen Geräte-ID zugeordnet (HA 2026.12.0).
- [x] Timeout-Verhalten der drei numerischen Sensoren mit expire_after 180 s bestätigt; Headerstatus ohne Timeout bleibt 8. Exakte Ablaufdauer nicht separat gemessen.
- [x] Gemeinsame MQTT-Verfügbarkeit offline/online und Wiederkehr frischer Messwerte anhand zweier Nutzer-Screenshots erfolgreich geprüft: alle vier Sensoren offline nicht verfügbar, nach online und neuen Messwerten wieder verfügbar.
- [ ] Unveränderten Referenzbuild auf Hardware testen, Rückkehr zur offiziellen Firmware absichern.
- [x] Build-Matrix für sechs Varianten aus offiziellen Build-Konfigurationen ermittelt und im Workflow implementiert (Commit 065fb1a483fc73265cda869cf40f54948eed1c16).
- [x] Alle sechs Matrix-Builds erfolgreich ausgeführt: [Run 47306292440](https://github.com/Bhomas86/MBusino/actions/runs/47306292440); sechs Artefakte vorhanden, Nano5S-BIN im CI erfolgreich gegen SHA256SUMS geprüft.

Abnahme V0: dokumentierter erfolgreicher Referenzbuild mit passenden Artefakten; sichere Rückkehrmöglichkeit; belastbare Messbasis; Hardware- und HA-Funktionen bestätigt.

## PR 1 – MQTT- und Ressourcenoptimierung

### V1 – Einstellungen und Debug

Status: GEPLANT
Arbeitsbranch (geplant): feature/mqtt-diagnostics

Ziel: unnötige Diagnose-Publishes verringern, ohne Zählermessungen oder bestehende MQTT-Clients zu beeinträchtigen.

- [ ] Statische Einstellungen bei Verbindungsaufbau, Änderung und optional auf Anforderung veröffentlichen; Retain-/Reconnect-Verhalten definieren.
- [ ] Separates konfigurierbares Diagnoseintervall einführen (Vorschlag: 60 s im optimierten Modus; Legacy-Standard 10 s).
- [ ] Dynamische Werte wie RSSI, Heap und Reconnect-Zähler separat behandeln; Status-/Fehlernachrichten erhalten.
- [ ] Reguläre MQTT-Debug-Nachrichten optional deaktivierbar machen; echte Fehler und lokale Debug-Webseite erhalten.
- [ ] Einstellungen in Weboberfläche und persistenter Konfiguration ergänzen, alte EEPROM-Daten sicher migrieren, Grenzen und Defaultwerte validieren.
- [ ] Einzelne Änderungen separat messen; MQTT-Namen und Standardverhalten für Bestandsinstallationen erhalten.
- [ ] Neustart, MQTT-Reconnect, Konfigurationsänderung und Fehlerfall testen.

Abnahme V1: identische Zählerwerte und Abfrageintervalle, keine verlorenen Fehler/Verfügbarkeitsmeldungen, Legacy-Modus funktionsgleich. Bei 60 s Settings und deaktiviertem Debug theoretisch ca. 136,4 Nachrichten/min (−51 %); tatsächliche Messung dokumentieren.

### V2 – Messwerte, Einheiten, Header und Discovery

Status: GEPLANT
Arbeitsbranch (geplant): feature/mqtt-measurements

- [ ] Statische Einheiten und Header-Metadaten optional bei Änderung/Verbindungsaufbau statt bei jeder Abfrage senden; neue Subscriber und retained Metadaten berücksichtigen.
- [ ] Dynamische Header-Werte, Fehlerstatus und Zugriffs-/Telegrammstatus nicht versehentlich als statisch klassifizieren.
- [ ] Discovery vom regulären Messwert-Publish entkoppeln; vermutete Aktualisierungslücke mit zeitlich korrelierter Messung bestätigen.
- [ ] Unique-IDs, Discovery-Topics, Einheiten, state_class, device_class und expire_after erhalten, soweit keine begründete Fehlerkorrektur erforderlich.
- [ ] Sensostar-Berechnung 4_power_calc, Mehrfachtelegramme, unterschiedliche Zählertypen und fehlende Werte testen.
- [ ] MQTT-Neuverbindung, HA-Neustart, Discovery-Zyklus und Wechsel der Konfiguration testen.
- [ ] Vorher-Nachher-Messung mit V1 durchführen.

Abnahme V2: kein fehlender Messzyklus durch Discovery; bestehende Entitäten und Statistiken bleiben korrekt; reduzierte redundante Publishes. Theoretische kombinierte Zielgröße ca. 98/min vor zusätzlichem Discovery-Verkehr und nach bisheriger Stichprobe; nicht als garantierter Zielwert.

### V3 – Optionaler JSON-Übertragungsmodus

Status: GEPLANT
Arbeitsbranch (geplant): feature/mqtt-json

- [ ] Vorhandenes jsonstring-Format und Größenlimits analysieren; stabiles dokumentiertes Schema festlegen.
- [ ] Legacy- und JSON-Modus (optional paralleler Migrationsmodus) definieren. Legacy bleibt Standard; JSON-only ersetzt Einzelpublishes, nicht bloß zusätzliche JSON-Nachrichten.
- [ ] Pro Zähler vollständige konsistente Datensätze veröffentlichen; mehrteilige Telegramme korrekt zusammenführen und Teildatensätze/Fehler kennzeichnen.
- [ ] Berechnete Leistung 4_power_calc, Header, Einheiten, Fehler und Verfügbarkeit berücksichtigen.
- [ ] HA-Discovery mit gemeinsamem state_topic und passenden value_templates erstellen; Unique-IDs erhalten.
- [ ] Moduswechsel in beide Richtungen mit HA testen, alte retained Discovery-Einträge gezielt aktualisieren; keine Duplikate oder Verlust der Historie.
- [ ] MQTT-Paketgrenzen, ArduinoJson-Puffer, Heap/Fragmentierung, Parsingkosten und Datenmenge prüfen; Übergrößen sicher behandeln.
- [ ] Tests mit unterschiedlichen Zählern, fehlenden Werten, Mehrfachtelegrammen, Reconnect, HA-Neustart und längerer Laufzeit.
- [ ] Nachrichtenanzahl, Bytes, CPU und Heap im Vergleich zu Legacy dokumentieren.

Abnahme V3: alle benötigten HA-Entitäten funktionieren in beiden Modi; JSON-only reduziert Publish-Anzahl deutlich ohne Datenverlust oder unvertretbaren RAM-/CPU-Anstieg. Idealisierte 3 Nachrichten/min nur bei 2 Zählerpaketen plus 1 gebündelten Diagnosepaket/min; Status, Discovery, Fehler und weitere Sensoren erhöhen die reale Rate.

### PR 1 – Freigabe

- [ ] V1 vollständig abgenommen.
- [ ] V2 vollständig abgenommen.
- [ ] V3 vollständig abgenommen.
- [ ] Gemeinsame Regressionstests und alle offiziellen Build-Varianten erfolgreich.
- [ ] Dokumentation, Changelog, Migration, Messvergleich und Testnachweise erstellt.
- [ ] Upstream-Zielbranch und sauberer Diff ohne interne Dateien geprüft.
- [ ] PR durch Nutzer freigegeben und eingereicht.
- [ ] Maintainer-Feedback / Merge dokumentiert.

## PR 2 / V4 – Home-Assistant-Gerätehierarchie

Status: GEPLANT
Arbeitsbranch (geplant): feature/ha-device-hierarchy

Ziel: MBusino als Gateway und je M-Bus-Zähler ein eigenständiges HA-Gerät mit frei konfigurierbarem Namen, analog OpenDTU. Beispiel: Wärmezähler Heizung und Wärmezähler Warmwasserspeicher. Zuordnung für die Referenzinstallation: Adresse 1 Heizung, Adresse 2 Warmwasserspeicher (vom Nutzer bestätigt).

- [ ] Optionale getrennte HA-Geräte für alle bis zu fünf unterstützten Zähler; Namen je Adresse/Slot in Weboberfläche konfigurierbar, sinnvoller Fallback bei leerem Namen.
- [ ] Persistente Namen mit sicherer Migration, Längenbegrenzung und korrektem JSON-/HTML-Escaping (Umlaute, Anführungszeichen).
- [ ] Stabile Geräte-Identifier unabhängig vom Anzeigenamen; eindeutige Identität je Gateway/Zähler; Adressänderung und Entfernen eines Zählers definieren.
- [ ] Gateway als eigenes HA-Gerät (mit mindestens einer eigenen Entität), via_device-Verknüpfung zu den Zählern.
- [ ] Alle jeweiligen Messwerte und Header dem passenden Zähler zuordnen; Gateway-Diagnose separat. OneWire/BME-Zuordnung für andere Varianten kompatibel lassen.
- [ ] Verständliche Entitätsnamen ohne überflüssige Adresspräfixe; eindeutige Namen bei wiederholten/historischen Records.
- [ ] Hersteller/Seriennummer nur aus verifizierten Header-Daten; Firmwareversion und Konfigurationslink am Gateway.
- [ ] Diagnoseentitäten passend kategorisieren; historische Werte optional deaktivieren, niemals ungefragt vorhandene Nutzerentitäten löschen/deaktivieren.
- [ ] Bestehende Unique-IDs, Discovery-Topics, Entitäts-IDs, Automationen und Statistikzuordnung bei Migration überprüfen. Individuelle HA-Anzeigenamen und Aktivierungs-/Deaktivierungszustände unverändert erhalten; auch bei erneutem Discovery-Publish und Rückwechsel testen.
- [ ] Per-Zähler-Verfügbarkeit und Gateway-Verfügbarkeit sinnvoll erhalten.
- [ ] Legacy-Gruppierung als Standard bzw. Rückfallmodus; Migration, Umbenennung, Rückwechsel, Neustart und Entfernen testen.
- [ ] Eigenständigen Build ohne PR 1 und kombinierten Test mit JSON-Modus durchführen.

Abnahme V4: zwei vorhandene Zähler erscheinen als eigene benannte HA-Geräte mit Gateway-Beziehung. Keine Duplikate, keine ungewollte Änderung bestehender Entity-IDs oder Verlust der Statistik. HA-UI muss die Gerätebeziehung anzeigen; konkrete Darstellung abhängig von HA-Version.

### PR 2 – Freigabe

- [ ] V4 vollständig abgenommen.
- [ ] Alle betroffenen Build-Varianten und Regressionstests erfolgreich.
- [ ] Dokumentation, Changelog, Screenshots und Migrationstest erstellt.
- [ ] Eigenständiger Diff gegen Upstream ohne PR-1-Abhängigkeit geprüft.
- [ ] PR durch Nutzer freigegeben und eingereicht.
- [ ] Maintainer-Feedback / Merge dokumentiert.

## PR 3 / V5 – Home-Assistant-Firmwareupdates

Status: GEPLANT
Arbeitsbranch (geplant): feature/ha-firmware-update

Ziel: native MQTT-Update-Entität am Gateway, manuelle Installation über HA, optional automatische Installation stabiler Releases auch ohne laufendes HA. Kein zusätzlicher HACS-Baustein.

- [ ] HA MQTT Update-Discovery und State-/Command-Schema validieren: installierte/verfügbare Version, Release-URL, Hinweise, Fortschritt, Fehlerstatus.
- [ ] Release-Erkennung für alle unterstützten Hardwarevarianten und stabile Versionsvergleiche (inkl. v-Präfix, Pre-Releases) festlegen.
- [ ] Vertrauenswürdiges Release-Manifest mit eindeutiger Hardware/Firmwarevariante, Version, URL, Größe, Prüfsumme; ggf. signierte Metadaten; mit Maintainer abstimmen.
- [ ] Sicheren HTTPS-Download mit Zertifikatsprüfung, Redirect-/Timeout-/Größenlimits, Integritätsprüfung und Variantenprüfung implementieren. Keine unsichere TLS-Abkürzung.
- [ ] Flash-Layout und freie OTA-Partition sowie Heap vor Installation prüfen; Upload streamen statt ganze BIN im RAM halten.
- [ ] Nicht blockierende bzw. kontrollierte OTA-Zustandsmaschine; parallele Installation verhindern, Status anzeigen, MQTT-Verfügbarkeit korrekt melden.
- [ ] Automatische Prüfung (Vorschlag 24 h, konfigurierbar) und opt-in Auto-Update als Web-Option und HA-Switch. Auto-Install standardmäßig aus; nur stabile offizielle Releases; optional Zeitfenster.
- [ ] MQTT-Installationsbefehle nicht retained; alte/replayed Befehle auch auf Empfängerseite sicher ignorieren bzw. durch versionsbezogene idempotente Befehle absichern. Broker-ACLs dokumentieren.
- [ ] Fehlerfälle testen: kein Internet/DNS, ungültiges Zertifikat, falsche Variante, beschädigte BIN, unzureichender Flash/Heap, Verbindungsabbruch, Stromausfall, Downgrade, wiederholte Befehle.
- [ ] Konfiguration bei Upgrade erhalten; Bootbestätigung/Rollback prüfen, soweit Plattform unterstützt; andernfalls sichere USB-Wiederherstellung dokumentieren.
- [ ] Bestehenden manuellen Web-OTA-Weg erhalten; Experimental-/Fork-Builds nicht versehentlich als offizielles Stable veröffentlichen.
- [ ] Eigenständigen Build ohne PR 1/2 sowie kombinierten Test mit beiden durchführen.

Abnahme V5: korrektes Updateangebot und sichere manuelle Installation einer passenden Test-Firmware; opt-in Auto-Update erfolgreich getestet; alle Negativtests bestehen. Kein automatischer Installationsmodus freigeben, solange Integrität, Flash-Kompatibilität und Wiederherstellung nicht nachgewiesen sind. Internetzugriff, Manifest-Veröffentlichung und Rollback-Unterstützung sind noch offene Voraussetzungen.

### PR 3 – Freigabe

- [ ] V5 vollständig abgenommen.
- [ ] Alle betroffenen Build-Varianten und Regressionstests erfolgreich.
- [ ] Sicherheits-/OTA-Testnachweise, Dokumentation und Changelog erstellt.
- [ ] Eigenständiger Diff gegen Upstream geprüft.
- [ ] PR durch Nutzer freigegeben und eingereicht.
- [ ] Maintainer-Feedback / Merge dokumentiert.

## Gemeinsames Testprotokoll

Jede Testversion bekommt einen eindeutig zuordenbaren Commit, Build-Link und SHA256. Zuerst Testbroker/HA-Testinstanz nutzen; erst dann produktives Gerät per OTA aktualisieren. Originalfirmware und Rückweg bereithalten. Abfrageintervall 30 s und zwei Zähler konstant halten. Andere HA-/MQTT-Last und Betriebszustand protokollieren. Mindestens drei vergleichbare 5-min-Messungen je Variante anstreben, zusätzlich 24–48 h Langzeittest vor PR-Freigabe.

| Prüfkriterium | Referenz v1.3.4 | V1 | V2 | V3 | V4 | V5 |
| --- | --- | --- | --- | --- | --- | --- |
| MBusino/# Nachrichten/5 min | 1392/300 s; 1500 je Messung (301/301/300 s; 3 erweiterte Messungen), 299,33/min | — | — | — | — | — |
| Settings / Debug / Zähler je 5 min | 720 / 110 / 562 (300 s); 720 / 110 / 670 (alle drei erweiterten Messungen) | — | — | — | — | — |
| Discovery-Nachrichten | 0 in allen drei erweiterten Messungen beobachtet; gezielter Discovery-Test offen | — | — | — | — | — |
| Topic-/Payload-Bytes, Broker-Netzwerkbytes | 48650 / 33775 B im Mittel (3 Messungen); Netzwerkbytes offen | — | — | — | — | — |
| HA Core / Mosquitto CPU, vergleichbare Last | 7,10 % / 0,66 % (20 Stichproben; Systemlast, Vergleich unter gleichen Bedingungen offen) | — | — | — | — | — |
| FreeHeap / minFreeHeap | Mittel 170994 B (169792–173072 B), MinFreeHeap konstant 159116 B; 30 Stichproben | — | — | — | — | — |
| Zählerwerte/Intervall/COP | HA-Stichprobe gültig; 60 s je Zähler, 30 s Versatz bestätigt; COP im Stillstand korrekt, Lasttest offen | — | — | — | — | — |
| HA-Entitäten/Unique-IDs/Statistik | 76 Registry-Entitäten und Discovery-Topics; 52 aktiv, 24 disabled_by=user; lokale TSV-Referenz; sichtbare aktive Statistiken ohne Warnung, deaktivierte Records mit bestehenden Warnungen; Historienkontinuität offen | — | — | — | — | — |
| Reconnect/Neustart/Fehler | offen | — | — | — | — | — |
| Langzeittest | offen | — | — | — | — | — |
| Build / Commit / Artefakt / SHA256 | offizielles Release; eigener Build offen | — | — | — | — | — |

Messungen ohne Geheimnisse ablegen. CPU-/Recorder-Einsparungen nicht allein aus Publish-Anzahlen ableiten. Alle sechs Firmwarevarianten kompilieren; nur tatsächlich getestete Hardware als getestet bezeichnen.

## Status und Änderungsprotokoll

| Paket | Status | Nächster Nachweis |
| --- | --- | --- |
| V0 | In Arbeit | Gerätepartitionierung, Hardwaretest und COP-/Statistikkontinuität |
| V1 | Geplant | Design und Tests für Settings/Debug |
| V2 | Geplant | Discovery-Laufzeitmessung und Metadatenstrategie |
| V3 | Geplant | JSON-Referenzdatensatz und Schema |
| V4 | Geplant | HA-Geräte-/Entitätsmigration |
| V5 | Geplant | OTA-/Manifest-/Sicherheitskonzept |
| PR 1–3 | Nicht eingereicht | Abnahme und Nutzerfreigabe |

- 2026-12-04: Ausgangsmessungen, Update auf v1.3.4, Quellcodebefunde, Fork und Referenzbuild-Workflow dokumentiert.
- 2026-12-04: Projektplan mit fünf Funktionspaketen und genau drei Upstream-PRs (V1–V3, V4, V5) angelegt. Kein erfolgreicher eigener Build nachgewiesen; keine Funktionsänderungen und keine Upstream-PRs.

- 2026-12-04: Erster Referenzbuild erfolgreich (Run 47304681408, Artefakt 15825931866, ZIP SHA256 dfedbac6468e819f3395a3fbe5d19c0128c754bacb0f94f0b23ca5c11599b3ca). BIN 1289184 B, Flashreserve 21536 B, statischer RAM 61720 B. ZIP-Metadaten und Build-Log geprüft, BIN-Prüfsumme lokal noch offen. CLI 1.6.0 gepinnt, sechs Varianten im Matrix-Workflow ergänzt. Read-only-Messscript und V0-Testprotokoll angelegt. Matrix-Status zum Zeitpunkt der Prüfung: MBusinoNano5S / c3: in_progress; MBusinoNano / c3: in_progress; MBusino5S / s2: in_progress; MBusino5S / esp8266: success; MBusino / s2: in_progress; MBusino / esp8266: success. Kein Hardwaretest und keine Funktionsänderung.

- 2026-12-04: Alle sechs Matrix-Builds erfolgreich, sechs Artefakte vorhanden ([Run 47306292440](https://github.com/Bhomas86/MBusino/actions/runs/47306292440)). Nano5S-Artefakt [15825838671](https://github.com/Bhomas86/MBusino/actions/runs/47306292440/artifacts/15825838671), BIN 1289184 B, CI-SHA256 ed2a8e74ca49ba2bb14f68ff69b1e3ef9a3eb871810a2d5d463b407d82428f8c; Prüfung im CI OK, lokale Prüfung/Hardwaretest offen.
- 2026-12-04: Erweiterte Referenzmessung im Normalbetrieb, v1.3.4, 301 s: 1500 Nachrichten (299,00/min), keine Discovery-Nachricht beobachtet. Zähler 1: 335 Nachrichten / 14954 Payload-B / 13640 Topic-B; Zähler 2: 335 / 14865 / 13640; Debug: 110 / 110 / 3250; Settings: 720 / 3840 / 18120. Gesamt 33769 Payload-B + 48650 Topic-B = 82419 B; 59,0 % Topic-Namen. Keine Netzwerkheader/Fan-out erfasst. Gegenüber erster 300-s-Messung 54 zusätzliche Einzelpublishes pro Zähler; passt zur vermuteten Discovery-Unterbrechung, gezielte Korrelation fehlt. Weitere zwei Wiederholungen, Heap, CPU, Aktualisierungsabstände und lokale Tests offen.

- 2026-12-04: Laufzeitparameter bestätigt: Firmware 1.3.4, mbusInterval 30000 ms, slaves 2, freeHeap 169792 B, minFreeHeap 159116 B. Erste Heap-Referenz erfasst; Langzeitverlauf und kontrollierter Vergleich offen. Keine Firmwareänderung.

- 2026-12-04: HA-Zustandsstichprobe: 52 Sensoren (je 16 Messwert-/Record- und 10 Header-Entitäten pro Adresse), keine unknown/unavailable in dieser Auswahl. Abfrage filtert nach MBusino im MQTT-Entity-ID-Namen und kann umbenannte/deaktivierte Entitäten nicht erfassen. Beide Access Counter aktualisiert; bei unveränderten Messwerten teils mehrere Stunden alte last_reported-Zeitstempel. HA dokumentiert, dass MQTT ohne force_update last_reported bei unverändertem Zustand nicht fortschreibt (https://www.home-assistant.io/integrations/mqtt/). Daher kein Nachweis für fehlende Telegramme; direkte MQTT-Zeitstempel pro Topic messen. force_update nicht aktivieren, um unnötige State-Writes zu vermeiden. Beide Header melden permanent_error=on, status=8, temporary_error=off, battery_low=off; Record error_flags=96. Ursache/Modellabhängigkeit und Anzeige am physischen Zähler ungeklärt, kein Nachweis für Firmwarefehler. Private Seriennummern, Verbrauchsstände und andere Rohmesswerte bewusst nicht ins öffentliche Repository übernommen. COP, Statistik, vollständige Registry-Sicherung und direkte Aktualisierungsintervalle offen.

- 2026-12-04: Zählerzuordnung bestätigt: Adresse 1 Heizung, Adresse 2 Warmwasserspeicher. Direkte MQTT-Stichprobe von 11:30:55 bis 11:33:25 (150 s zwischen erster und letzter Nachricht), je Zähler drei Publishes auf 4_power_calc und header/access_counter, insgesamt 12 Nachrichten. Je Topic zwei Abstände von exakt 60 s; Zählerwechsel alle 30 s. Auch identische Payloads erneut publiziert; Access Counter teilweise unverändert. Damit regelmäßige MQTT-Ausgabe in der Stichprobe bestätigt, nicht zwingend neue M-Bus-Telegramme oder Langzeitstabilität. Keine privaten Rohmesswerte übernommen. COP, Registry/Statistik-Sicherung und weitere Baseline-Messungen offen.

- 2026-12-04: JSON-Referenz Zähler 1 geprüft: header und records (27), inklusive status_details, value_scaled, units, optional value_string/storage/tariff/subUnit. Wiederholte Namen (energy, volume) durch Record-Index plus Metadaten unterscheiden; keine alleinige Zuordnung per name. power_calc fehlt; im Quellcode wird erst JSON veröffentlicht, dann Sensostar-Leistung delta*flow*1163 separat berechnet (Records 10/6, nullbasierte Indizes 9/5). Original-Discovery übernimmt Roh-Einheiten aus records; HA-Anzeige teilweise in kWh/kW, daher vorhandene Discovery und Registry vor Migration prüfen, keine doppelte Umrechnung. JSON-Puffer 4096 B, MQTT-Puffer 6000 B im Nano5S-Quellcode; Größenbegrenzung und Mehrtelegrammfälle testen. Synthetisches Fixture mit erfundenen Seriennummern, Zählerständen, Zeiten und Betriebswerten angelegt; erwartete berechnete Leistung 3489 W (0,6 m³/h, 5 K). Kein Rohpayload mit privaten Zählerdaten veröffentlicht. Fixture ist noch kein ausgeführter Firmwaretest.

- 2026-12-04: JSON Zähler 2 (Warmwasser) geprüft. Gleiche 27 Record-Typen/Reihenfolge und Header-Struktur wie Zähler 1; gleicher Header-Fehlerstatus und error_flags. Unter Last stimmt die nach der Firmwareformel berechnete Leistung bis auf rund 0,68 % mit der gemeldeten Leistung überein; kein Nachweis der Messgenauigkeit. Auffällig: massiv negativer, physikalisch unplausibler volume_flow_max, Ursache (Rohtelegramm/Zähler bzw. Dekodierung) offen; nicht als gültigen Maximalwert behandeln und nicht ungeprüft korrigieren. Separater Diagnosebefund, keine zusätzliche Upstream-PR im Rahmen des Plans. Zweites synthetisches Fixture mit erfundenen Betriebsdaten und negativem Maximalfluss als Regressionstest angelegt; erwartete berechnete Leistung 2907,5 W (5 K, 0,5 m³/h); keine privaten Rohwerte/Seriennummern veröffentlicht. Automatisierte Ausführung noch offen.

- 2026-12-04: Discovery-Abfrage ohne -R ergab 76 Nachrichten, lokale Rohdatei vorhanden. Erwartet 38 Konfigurationen pro Zähler (27 Records + power_calc + 10 Header), eindeutige Topics noch zählen. 52 aktive Sensoren in gefilterter HA-Stichprobe; 24 Differenz bei 76 eindeutigen Topics, Ursache (deaktiviert/umbenannt/sonstige) noch offen. Vier Konfigurationen als Fixture gesichert: eindeutige IDs unverändert übernehmen; Roh-Energie Wh mit total_increasing/energy, power_calc W mit measurement/power, expire_after 180 s für diese Messwerte; Header status ohne expire_after, alle am Gerät MBusino und availability_topic MBusino/status mit online/offline. HA zeigt manche Werte in kWh/kW; keine zusätzliche Umrechnung bei identischen Rohwerten/Discovery-Einheiten. Kein produktiver Registry-Eingriff und kein Firmwaretest erfolgt.

- 2026-12-04: 76 eindeutige Discovery-Topics bestätigt. device_entities() liefert 52 aktive Geräteentitäten (26 pro Zähler), alle mit gültigen Zuständen. Je Zähler fehlen in der aktiven Liste exakt Records 5 (power_max), 7 (volume_flow_max), 18–21 (tarifbezogene energy), 22–27 (volume mit subUnit/storage). Offizielle HA-Dokumentation bestätigt: device_entities schließt deaktivierte Entitäten aus, versteckte sind enthalten (https://www.home-assistant.io/template-functions/device_entities/). Daher sind deaktivierte Entitäten plausibel, aber erst Registry-Abgleich bestätigt den Status. Keine Entitäten aktiviert, gelöscht oder umbenannt; V3/V4 müssen vorhandene Unique-IDs und Benutzerentscheidungen erhalten. Keine privaten Rohwerte übernommen.

- 2026-12-04: Nutzer bestätigt individuelle HA-Entitätsnamen (Heizung/Warmwasser). Geräteseite zeigt zusätzliche erwartete Records ausgegraut ohne Zustandswert; dies stützt die Vermutung deaktivierter Entitäten, exakte Registry-Felder noch nicht geprüft. V4-Abnahmekriterium ergänzt: benutzerdefinierte Anzeigenamen, Entity-IDs, Unique-IDs, Einheiten, Statistik und Aktivierungszustände bewahren; lediglich Gerätezuordnung ändern. Keine privaten Zählerstände oder Screenshots ins öffentliche Repository übernommen.

- 2026-12-04: Entity-Registry-Abgleich erfolgreich: 76 MQTT-Entitäten, 52 aktiv, 24 disabled_by=user. Lokale TSV-Referenz mit Entity-ID, Unique-ID, Anzeigename und disabled_by erstellt. Keine Registry-Änderung. V3/V4-Migration muss alle 76 Entitäten einschließlich der 24 benutzerseitig deaktivierten sowie individuelle Namen und IDs erhalten. Vollständige lokale TSV nicht ins öffentliche Repository übernommen. COP, Statistik, vollständiges Backup, CPU-/Heap-Verlauf, weitere MQTT-Messungen und Hardwaretest bleiben offen.

- 2026-12-04: Erste CPU-Referenz v1.3.4 erfasst: 19:58:19–20:04:02 lokale Zeit (343 s, 20 Stichproben, Abstand meist 18 s inkl. Befehlslaufzeit). HA Core Mittel 7,0965 %, Min 1,61 %, Max 19,26 %; Mosquitto Mittel 0,6585 %, Min 0,02 %, Max 4,20 %. Arithmetische Mittel der Stichproben, keine kontinuierliche Lastmessung. [CSV](tests/baselines/2026-12-04-v1.3.4-cpu.csv). Historische Systemwerte 5,83 %/1,22 % stammen aus anderen Betriebsbedingungen; keine isolierte MBusino-Einsparung ableitbar. Weitere MQTT-Wiederholungen, Heap-Verlauf, COP/Statistik und lokale Testvorbereitung offen.

- 2026-12-04: Zweite erweiterte MQTT-Referenzmessung v1.3.4 (301 s): Zähler 1 335 Nachrichten / 14952 Payload-B / 13640 Topic-B; Zähler 2 335 / 14875 / 13640; Debug 110 / 110 / 3250; Settings 720 / 3840 / 18120. Gesamt 1500 Nachrichten (299,00/min), 33777 Payload-B + 48650 Topic-B = 82427 B; keine Discovery-Nachrichten beobachtet. Nachrichtenanzahl und Topic-Bytes identisch zur ersten erweiterten Messung; Nutzdaten +8 B. Settings+Debug 830/1500 = 55,33 % der Nachrichten. Dritte Messung und Heap-Verlauf ausstehend; keine Aussage über isolierte CPU-Einsparung.

- 2026-12-04: Dritte erweiterte MQTT-Messung, 300 s: Zähler 1 335 Nachrichten / 14954 Payload-B / 13640 Topic-B; Zähler 2 335 / 14875 / 13640; Debug 110 / 110 / 3250; Settings 720 / 3840 / 18120. Gesamt 1500 Nachrichten, 33779 Payload-B + 48650 Topic-B = 82429 B. Drei Messungen abgeschlossen: 4500 Nachrichten in 902 s (299,33/min), mittlere Payload 33775 B, Topic 48650 B, zusammen 82425 B je Messung, Spannweite 10 B; keine Discovery beobachtet. [CSV](tests/baselines/2026-12-04-v1.3.4-mqtt.csv). Heap-Verlauf sowie weitere lokale Abnahmeschritte offen.

- 2026-12-04: Heap-Referenzmessung 20:34:50–20:39:40 lokale Zeit (290 s zwischen erster und letzter Stichprobe, 30 Werte im 10-s-Raster). FreeHeap 169792 B (16x), 171428 B (6x), 173072 B (8x), Mittel 170993,87 B, Spannweite 3280 B, Start=Ende 169792 B. MinFreeHeap durchgehend 159116 B, gleich der früheren Stichprobe. Kein abnehmender Trend in diesem Messfenster; Langzeit-Speicherleck damit nicht ausgeschlossen. [CSV](tests/baselines/2026-12-04-v1.3.4-heap.csv). Laufzeit-Heap gemessen; tatsächliche Gerätepartitionierung und USB-Wiederherstellung bleiben offen. Keine Firmwareänderung.

- 2026-12-04: Read-only YAML-Suche: template.yaml Zeilen 437/439/441 nutzt sensor.mbusino_2_4_power und sensor.mbusino_1_4_power (direkte Leistung, HA-Anzeige kW); Zeilen 529/531/533 auskommentiert. automations.yaml Zeilen 82/83: monatliche Zählerstandsmail nutzt sensor.mbusino_1_2_energy und sensor.mbusino_2_2_energy (HA-Anzeige kWh). Vier unterschiedliche aktive Entity-ID-Referenzen im untersuchten YAML-Bestand. COP-Berechnungszusammenhang, UI-Dashboards, Energie-Dashboard und Langzeitstatistiken noch nicht vollständig geprüft. V3/V4: Entity-IDs, Einheiten und bestehende HA-Umrechnungen beibehalten; keine Anpassung der produktiven Konfiguration. Keine privaten Zählerstände oder vollständige HA-Konfiguration veröffentlicht.

- 2026-12-04: COP-Template geprüft: sensor.waermepumpe_cop nutzt Warmwasserleistung (sensor.mbusino_2_4_power) wenn numerisch >0, andernfalls Heizleistung (sensor.mbusino_1_4_power); kW *1000 geteilt durch Summe sensor.l1_leistung und sensor.l2_leistung in W, auf zwei Dezimalstellen gerundet; Abtauzustand ergibt 0, sonst Obergrenze 8. Bestehende Schwachstelle: Division vor Abtauprüfung, keine Absicherung gegen Nenner 0 oder ungültige Eingangswerte. Nicht im Rahmen der Firmwaremigration ändern. UI-Dashboard Keller nutzt beide direkten Leistungssensoren; Dashboard Wärmepumpe beide power_calc-Sensoren (W). Monatsmail nutzt beide Energiezähler (HA kWh). Insgesamt sechs direkte MBusino-Entity-IDs identifiziert; auch indirekte Abhängigkeiten über COP möglich. Kein Treffer im untersuchten Energie-Dashboard-Dateibestand, daraus keine Aussage über Langzeitstatistiken ableiten. COP-Laufzeitstichprobe und Statistikprüfung offen. Keine vollständigen privaten Konfigurationen oder Rohmesswerte veröffentlicht.

- 2026-12-04: COP-Referenzstichprobe im Stillstand: alle zehn abgefragten Zustände gültig, beide direkten Wärmeleistungen 0 kW, elektrische Leistungsaufnahme L1+L2 >0, Abtauung aus, COP 0. Beide direkten Leistungssensoren kW/measurement, beide power_calc W/measurement, beide Energiezähler kWh/total_increasing. Geringe negative berechnete Heizleistung beobachtet; bestehendes Vorzeichenverhalten nicht ungefragt verändern. COP nutzt direkte Wärmeleistung, nicht power_calc. COP bei aktiver Wärmeerzeugung und Energiehistorie/Statistik noch offen. Keine individuellen Verbrauchsstände oder Rohmesswerte veröffentlicht. Keine produktive Änderung.

- 2026-12-04: Statistik-Übersicht in HA anhand sechs Screenshots geprüft. Sichtbare aktive Messwertstatistiken ohne Problemhinweis; Recorder-Einheiten Wh/W entsprechen Discovery-Roheinheiten, HA-Zustandsanzeige teils kWh/kW. Sichtbare Reparaturhinweise entsprechen den benutzerseitig deaktivierten Records 5, 7, 18–27 beider Zähler; genaue Meldung abgeschnitten, fehlende aktuelle Zustände bei vorhandener Historie plausible Ursache, nicht abschließend bestätigt. Keine Reparatur, keine Löschung und keine Aktivierung vorgenommen. Bestehende Warnungen als Baseline festhalten; nach Migration keine neuen Warnungen bei aktiven Entitäten, Statistik-IDs/Einheiten und kontinuierliche Energiehistorie prüfen. COP unter Last noch offen. Screenshots nicht veröffentlicht.

- 2026-12-04: Nutzer bestätigt lokale Sicherung der MBusino-Einstellungen und ein aktuelles vollständiges HA-Backup inklusive Datenbank. Entitätszuordnung bereits lokal vorhanden. Sicherungsinhalte nicht eingesehen und Restore nicht getestet; keine Geheimnisse oder Backup-Dateien veröffentlicht. Nächste Schritte: lokale BIN-Prüfsumme, Originalfirmware/USB-Rettungsweg, isolierter Testbroker, Hardwaretest mit COP/Statistikprüfung.

- 2026-12-04: Offizielle Nano5S-OTA-BIN v1.3.4 aus Upstream-Tag verifiziert (Git-Blob a71dda1327fc9002e587640cb5d3eda11816d70d, 1290688 B, SHA256 f27637e9442f652bb3279a374308e667eae46bb52f5c152eefb109487f471cac). Nutzer hat dieselbe SHA256 lokal in Termux ermittelt. Original-OTA-Rückfalldatei damit bestätigt; selbst kompilierte BIN (1289184 B, SHA256 ed2a8e74ca49ba2bb14f68ff69b1e3ef9a3eb871810a2d5d463b407d82428f8c) lokal noch nicht bestätigt. Keine Installation; USB-Rettungsdateien/Partitionierung weiterhin offen.

- 2026-12-04: Nutzer bestätigt SHA256 der lokal entpackten eigenen Nano5S-Referenz-BIN (ed2a8e74ca49ba2bb14f68ff69b1e3ef9a3eb871810a2d5d463b407d82428f8c), identisch zum Matrix-Build. Beide OTA-Dateien lokal verifiziert. Original 1290688 B, eigener Build laut CI 1289184 B, Differenz 1504 B; keine bitidentische Reproduktion und kein Nachweis funktionaler Gleichwertigkeit. USB-Rettungsdateien, tatsächliche Gerätepartitionierung, Testbroker und Hardwaretest noch offen. Keine Installation durchgeführt.

- 2026-12-04: Vollständiges offizielles Nano5S-USB-Rettungspaket vom Nutzer lokal heruntergeladen; alle drei SHA256-Werte unabhängig gegen Upstream-Tag v1.3.4 bestätigt. App 1290688 B, Offset 0x10000, SHA256 f27637e9442f652bb3279a374308e667eae46bb52f5c152eefb109487f471cac; Bootloader 19520 B, Offset 0x0000, SHA256 e6397e68487ada6e81a273c4b24966418ef6cbf389bae7801363c97ddcbdaeb9; Partitionstabelle 3072 B, Offset 0x8000, SHA256 148b959cbff1c38aa8e1d5c0ba9d612c54997b945e56a63f41223eef650653a1. Offsets gemäß offizieller C3-Anleitung. USB-Zugriff/Bootmodus und tatsächlich installierte Partitionstabelle noch nicht geprüft; keine Wiederherstellung, kein Erase, keine Firmwareinstallation erfolgt.

- 2026-12-04: Nutzer bestätigt erfolgreichen USB-Zugriff auf ESP32-C3 im Bootmodus. Original-Rettungsdateien und beide OTA-Images zuvor per SHA256 verifiziert. Tatsächlich installierte Partitionstabelle nicht ausgelesen; Restore nicht praktisch getestet. Kein Erase oder Flash erforderlich. Separater Testbroker und Hardwaretest bleiben offen.

- 2026-12-05: Isolierter Mosquitto-Testbroker als separater Dockge-Stack gestartet (Mosquitto 2.1.4, Listener intern 1883, vorgesehener externer Port 18883). Logs bestätigen Konfigurationsdatei, Basic-Auth-Modul, IPv4/IPv6-Listener und leeren initialen Nachrichten-/Clientbestand. Netzwerkverbindung, gültige Anmeldung, Ablehnung anonymer Zugriffe und Retained-Funktion noch praktisch zu prüfen. Produktiver MBusino und HA-MQTT-Konfiguration bleiben unverändert. Keine lokalen IP-Adressen oder Zugangsdaten veröffentlicht.

- 2026-12-05: Testbroker-Verbindung am Docker-Host erfolgreich: authentifiziertes Publish/Subscribe mit Retained-Nachricht, nachdem Brokerpasswort mit lokal gespeicherter Test-Zugangsdaten-Datei synchronisiert wurde. Zugriff als root erfolgreich; normaler SSH-Benutzer konnte zunächst die lokale Passwortdatei nicht lesen. Eigentümerkorrektur bei Modus 0600 empfohlen, noch nicht bestätigt. Keine Zugangsdaten ins Repo übernommen. Anonymer Zugriff, Erreichbarkeit von anderem LAN-Gerät und HA-Testinstanz weiterhin offen. Produktivbroker unverändert.

- 2026-12-05: Nutzer bestätigt erfolgreichen authentifizierten MQTT-Test als normaler SSH-Benutzer nach Eigentümerkorrektur der lokalen Passwortdatei. Anonymer Verbindungsversuch liefert erwartungsgemäß `Connection Refused: not authorised.` Zugriff von anderem LAN-Gerät und HA-Testinstanz bleiben offen. Keine Zugangsdaten veröffentlicht; produktiver Broker unverändert.

- 2026-12-05: Nutzer bestätigt erfolgreichen Zugriff vom HA-SSH-Terminal auf den Testbroker nach direkter Übernahme des lokal gespeicherten Testpassworts über SSH. Vorangegangene manuelle Anmeldeversuche wurden verweigert; genaue Ursache nicht bestimmt. Authentifizierung und LAN-Erreichbarkeit bestätigt. Testbroker einsatzbereit; keine Änderung der produktiven MQTT-Integration. Separate HA-Testinstanz und Zugriff durch MBusino selbst noch nicht geprüft. Keine Zugangsdaten veröffentlicht.

- 2026-12-05: Nutzer bestätigt Installation einer separaten Home-Assistant-Container-Testinstanz. Docker-Host zuvor durch Entfernung von 24 unreferenzierten ungetaggten Images bereinigt; Dateisystembelegung 76 % auf 46 %, verfügbar ca. 13 auf 28 GiB (vor HA-Installation), alle 14 Container und 33 Volumes erhalten, 11 Container weiterhin laufend. MQTT-Konfiguration, HA-Version, tatsächlicher Ressourcenverbrauch und Discovery-Funktion noch zu prüfen. Produktive MQTT-Integration und MBusino-Firmware unverändert.

- 2026-12-05: Nutzer bestätigt erfolgreiche MQTT-Einrichtung der separaten HA-Testinstanz nach sauberem Neusetzen des Testpassworts. Ursprüngliche lokale Passwortdatei enthielt unbeabsichtigte Leer-/Steuerzeichen; keine Passwortinhalte veröffentlicht. Synthetischer Discovery-Test, Gerätepartitionierung und Firmware-Hardwaretest noch offen. Produktive MQTT-Integration und Firmware unverändert.

- 2026-12-06: Nutzerprotokoll bestätigt erfolgreiche Veröffentlichung aller neun synthetischen MQTT-Nachrichten (vier Discovery-Konfigurationen aus tests/fixtures/discovery-v1.3.4-reference.json, Status online, Energie 12500000 Wh und 4200000 Wh, berechnete Leistung 3489 W, Headerstatus 8) auf isoliertem Testbroker. Download zunächst wegen curl-Schreibfehler abgebrochen, danach mit temporärer Datei erfolgreich. HA-seitige Erkennung und Zustände noch nicht bestätigt; numerische Entitäten mit expire_after 180 s. Produktivsystem unverändert.

- 2026-12-06: Screenshot aus isolierter HA-Testinstanz bestätigt ein gemeinsames MBusino-Gerät (Hersteller MBusino, Modell V1.3.4) mit Addr1_2_energy = 12500000 Wh, Addr2_2_energy = 4200000 Wh, Addr1_4_power_calc = 3489 W und Addr1_status = 8. Alle vier Sollwerte und Einheiten stimmen überein. Entity-Registry-IDs/Unique-IDs, Verfügbarkeitswechsel und Timeout noch nicht geprüft. Keine echten Zählerdaten veröffentlicht, keine produktive Firmwareänderung.

- 2026-12-06: Entity-Registry-Ausgabe aus isolierter HA 2026.12.0 bestätigt sensor.mbusino_1_2_energy / MBusino_1_2_energy, sensor.mbusino_1_4_power_calc / MBusino_1_4_power_calc, sensor.mbusino_2_2_energy / MBusino_2_2_energy und sensor.mbusino_header_1_status / MBusino_header_1_status; alle vier dieselbe interne Geräte-ID. Docker-stats-Momentaufnahme: HA-Test 451,1 MiB RAM und 0,29 % CPU, Mosquitto-Test 4,266 MiB und 0,02 % CPU; zusammen 455,366 MiB bzw. 5,56 % des 8-GiB-LXC-Limits. Keine Langzeitmessung. Online-/Offline- und Timeout-Test sowie Hardwaretest und tatsächliche Partitionierung noch offen. Produktivsystem unverändert.

- 2026-12-06: Nutzer-Screenshot bestätigt drei numerische Sensoren nach ausbleibenden Messwerten nicht verfügbar, Headerstatus weiterhin 8. Verhalten entspricht expire_after 180 s; exakte Dauer nicht separat gemessen. Expliziter offline/online-Wechsel und Wiederkehr frischer Messwerte noch offen. Produktivsystem unverändert.

- 2026-12-06: Synthetischer Offline-/Online-Test in isolierter HA 2026.12.0 erfolgreich. Screenshot 00:07 zeigt alle vier Sensoren nicht verfügbar nach explizitem offline-Status; Screenshot 00:08 bestätigt Wiederkehr aller vier Sensoren mit Energie 12501000 Wh (+1000 Wh), 4200500 Wh (+500 Wh), Leistung 3500 W (+11 W), Headerstatus 8. Discovery, IDs, Werte, Einheiten, Timeout und gemeinsame Availability erfolgreich geprüft. Simulierter Statuswechsel, kein echter Hardware-/MQTT-Verbindungsabbruch; Langzeitstatistik noch nicht verifiziert. Produktivsystem unverändert.

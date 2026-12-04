# V0 – Lokale Testvorbereitung

## Ausgangspunkt

Firmware v1.3.4, zwei Zähler, 30 s Abfrageintervall. Keine Änderung produktiver Einstellungen für die Baseline. Referenzbuild und Projektstatus siehe PROJECT_PLAN.md.

## 1. Read-only MQTT-Messung

Im HA-Terminal (Bash, mosquitto_sub, timeout, awk erforderlich) das Script von diesem Branch herunterladen, vor Ausführung ansehen und lokal ausführen:

```bash
curl -fL https://raw.githubusercontent.com/Bhomas86/MBusino/project/roadmap/tools/measure-mqtt.sh -o /tmp/measure-mqtt.sh
bash -n /tmp/measure-mqtt.sh
bash /tmp/measure-mqtt.sh 300
```

Dreimal mit unverändertem Betriebszustand durchführen. Nur die aggregierten Ergebnisse teilen. Das Script erfasst keine Payload-Werte, aber die lokale Capture-Datei enthält Topic-Namen und Zeitstempel. Sie ist nicht für öffentliche Commits bestimmt. MQTT-Anmeldedaten werden abgefragt, nicht in Dateien gespeichert; wie bei mosquitto_sub üblich können Prozessargumente lokal sichtbar sein. Möglichst einen nur lesenden MQTT-Benutzer verwenden. Das Script veröffentlicht nichts und entfernt keine Retained-Daten.

MQTT 3.1.1 + -R ignoriert initiale Retained-Zustellungen. Die beiden Subscriptions erfassen MBusino/# und die aktuelle Discovery-Struktur homeassistant/+/MBusino/#. Die Nutzdaten- und Topic-Bytes sind keine exakten Netzwerkbytes; Broker-Fan-out, Protokollheader, QoS und TCP/IP sind nicht enthalten. Die Messung selbst erzeugt zusätzlichen Broker-Aufwand; CPU-Messung mit identischen Bedingungen durchführen.

## 2. Lokale Referenzdaten

- HA-Konfiguration und Entity Registry sichern (vollständiges HA-Backup; keine Registry-Dateien im öffentlichen Repo).
- Relevante Entitäts-IDs, Unique-IDs, Units, device_class/state_class, Statistik-IDs, Zeitstempel und COP lokal festhalten.
- Zähleradressen eindeutig Heizung/Warmwasser zuordnen.
- JSON beider Zähler über ihre jsonstring-Topics sichern und für Testfixtures Seriennummern, historische Verbrauchswerte und private Daten anonymisieren bzw. synthetisch ersetzen.
- Discovery-Konfiguration lokal erfassen und sensitive Informationen vor Weitergabe entfernen.
- Heap und CPU im Normalbetrieb separat messen; unveränderten anderen MQTT-Verkehr dokumentieren.

## 3. Isolierter Testbroker

Separaten Mosquitto-2-Container im vorhandenen Docker-Umfeld oder in eigener VM/LXC verwenden. Eigenes Netz/Port, eigene Benutzer und Passwortdatei, kein anonymer Zugriff, keine Bridge zum Produktivbroker. Zugang auf Testgeräte begrenzen. Eine separate HA-Testinstanz ist für Registry-/Discovery-Migrationstests erforderlich. Erst synthetische/gesäuberte JSON- und Discovery-Daten wiedergeben. Wenn später das echte MBusino zum Testbroker umgestellt wird, werden keine produktiven Messwerte geliefert; nur in einem kontrollierten Wartungsfenster mit dokumentierten Rückkehr-Einstellungen durchführen. Keinen Netzwerkausfall während einer laufenden Regelungsaufgabe erzwingen.

Die Testumgebung ist noch nicht bereitgestellt. Vor dem Anlegen die konkrete Docker-/Netzwerkumgebung und Testbroker-Adresse festlegen.

## 4. Wiederherstellung und Flash-Grenze

Offizielle Nano5S-OTA-BIN v1.3.4:
https://github.com/Zeppelin500/MBusino/blob/v1.3.4/src/MBusinoNano5S/build/esp32.esp32.makergo_c3_supermini/MBusinoNano5S.ino.bin

Offizielle USB-Anleitung (C3):
https://github.com/Zeppelin500/MBusino/blob/v1.3.4/tutorial/Flashing_ESP3_C3_Supermini/README.md

Die im offiziellen Build enthaltene Partitionstabelle hat zwei OTA-App-Slots mit jeweils 1310720 B (app0 @ 0x10000, app1 @ 0x150000). Tatsächliche Partitionierung des Geräts vor Änderungen bestätigen. Der eigene Referenzbuild verwendet 1289184 B als BIN und lässt rechnerisch 21536 B Platz. Keine Partitionierung oder Bootloader per OTA ersetzen. USB-Zugriff, passende Originaldateien und Konfiguration vor Experimenten sicherstellen; ein Erase löscht Einstellungen. Nicht auf automatischen Rollback vertrauen, solange Bootloader-/Firmwareunterstützung nicht nachgewiesen ist.

## 5. Freigabe des Hardwaretests

Erst nach Prüfung der Artefakt-Prüfsumme, Gerätevariante, Referenzdaten, Originalfirmware und Rückkehrmöglichkeit die unveränderte selbst kompilierte BIN installieren. Nach Neustart beide Zähler, HA-Entitäten, Energie/COP, Ethernet und MQTT, Einstellungen und Heap prüfen. Nur die app-BIN über die bestehende OTA-Seite hochladen. Erfolgreicher CI-Build ist kein Hardwaretest.

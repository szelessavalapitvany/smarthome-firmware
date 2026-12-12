# OpenWrt_25

**EN:** Installer and support files of the Szélessáv SmartHome system for OpenWrt 25 (25.12 or later). The installer downloads these files automatically – you don't need to download them manually. For installation instructions, see the [main README](../README.md#installation).

**HU:** A Szélessáv SmartHome rendszer telepítője és kiegészítő fájljai OpenWrt 25-höz (25.12 vagy újabb). Ezeket a telepítő automatikusan letölti, kézzel nem kell letölteni őket. A telepítési útmutató a [fő README-ben](../README.md#telepites) található.

| File / Fájl | EN | HU |
|---|---|---|
| `smarthome_install_router_EN.sh` | Installer, English | Telepítő, angol nyelvű |
| `smarthome_install_router_HU.sh` | Installer, Hungarian | Telepítő, magyar nyelvű |
| `Database_EN/`, `Database_HU/` | Domoticz starter database (`domoticz.db`), English / Hungarian | Domoticz alapadatbázis (`domoticz.db`), angol / magyar |
| `config/domoticz` | Domoticz service configuration (`/etc/config/domoticz`) | A Domoticz szolgáltatás beállításai (`/etc/config/domoticz`) |
| `init.d/domoticz` | Domoticz startup script (`/etc/init.d/domoticz`) | A Domoticz indítószkriptje (`/etc/init.d/domoticz`) |
| `MemoryLogging.sh` | Logs Domoticz and system memory use and free storage to Domoticz; restarts Domoticz if it stops, uses too much memory or storage runs low | Naplózza a Domoticz és a rendszer memóriahasználatát és a szabad tárhelyet a Domoticzba; újraindítja a Domoticzot, ha leáll, túl sok memóriát használ vagy elfogy a tárhely |
| `crontabs/root` | Runs `MemoryLogging.sh` every 10 minutes | 10 percenként futtatja a `MemoryLogging.sh`-t |

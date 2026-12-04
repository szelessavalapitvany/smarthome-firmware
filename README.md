# Szélessáv SmartHome – OpenWrt Made Easy / OpenWrt egyszerűen

**Professional network protection, convenient Internet access, and smart home automation – in one router.**  
**Professzionális hálózatvédelem, kényelmes internethasználat és intelligens otthon – egyetlen routerben.**

[**English**](#english) · [**Magyar**](#magyar) · [**Download firmware / Firmware letöltése**](#firmware-letöltések--firmware-downloads) · [**GitHub Releases**](https://github.com/szelessavalapitvany/smarthome-firmware/releases/tag/openwrt-25)

---

<a id="english"></a>

# English

## OpenWrt made easy – without limiting your options

**OpenWrt** is a powerful open-source router operating system offering detailed configuration of routing, firewalls, wireless networks, VPNs, DNS, access rules, and many other services. That flexibility is valuable, but it can also make initial setup challenging.

**Szélessáv SmartHome** makes these capabilities more accessible **without removing the advanced OpenWrt settings**. The original LuCI administration interface and command-line access remain available for experienced users. At the same time, preconfigured services and purpose-built management pages help people who are new to OpenWrt or simply prefer not to configure everything manually.

The router can also become a **local Domoticz smart home controller**, bringing network security, convenient Internet access, presence detection, heating and cooling, hot water, shading, irrigation, and energy management together in one device.

![Szélessáv SmartHome OpenWrt dashboard](docs/01-openwrt-dashboard.png)

## What is included beyond standard OpenWrt?

### Network+ – simpler networking tasks

The custom **Network+** pages simplify common tasks while retaining OpenWrt's full configuration capabilities.

| Feature | What it provides |
|---|---|
| **WireGuard VPN** | Server and client management, client creation, renaming, enable/disable, removal, configuration export, and QR-code setup. |
| **Remote access** | Separate control of Internet-side access to LuCI, SSH, and Domoticz. |
| **Guest Wi-Fi** | Easy management of an isolated guest wireless network. |
| **Managed Wi-Fi** | A dedicated wireless network with **time-based and content-based Internet access controls**, also suitable for parental supervision. |

**WireGuard VPN management**

![WireGuard VPN management](docs/03-wireguard-vpn.png)

**Remote access**

![Remote access settings](docs/04-remote-access.png)

**Guest Wi-Fi**

![Guest Wi-Fi settings](docs/05-guest-wifi.png)

**Managed Wi-Fi – schedule and content controls**

![Managed Wi-Fi settings](docs/06-managed-wifi.png)

### Security and convenience

- **OpenWrt firewall:** all detailed routing and access rules remain available.
- **Adblock-fast:** network-wide DNS-based advertising and tracking filtering.
- **BanIP:** support for IP-based traffic filtering.
- **DDNS and name resolution:** support for dynamic WAN addresses and network naming.
- **Preinstalled management and diagnostic utilities** for administration and troubleshooting.
- **Hungarian and English editions** with matching language configuration and Domoticz starter databases.

OpenWrt, WireGuard, Adblock-fast, BanIP, and Domoticz are independent open-source projects. Our contribution is their **integration, preconfiguration, and purpose-built management and automation modules**. Effective security also depends on appropriate configuration and continued maintenance.

### Presence detection built into the router

The router can monitor the presence of configured devices on the local network and provide that information to home automation rules. Presence can influence heating and cooling modes, shutters, lights, or other electrical loads, without requiring a separate cloud-based presence hub. Accuracy depends on the network behavior and availability of monitored devices.

![Presence detection integrated into the router](docs/07-presence-detection.png)

## Integrated Domoticz and our automation modules

The platform integrates **Domoticz**, **MQTT services**, a prepared Hungarian/English starter database, **Szélessáv Light/Dark** themes, and our custom plugins.

| Area | Capabilities |
|---|---|
| **DSVT heating, cooling, and DHW** | Multi-zone control, presence-aware and predictive temperature management, heating/cooling modes, hybrid heat sources, and domestic hot water. |
| **ASC shutters and blinds** | Shading automation based on light, indoor/outdoor temperatures, presence, and protective constraints. |
| **Automatic watering** | Irrigation informed by soil moisture, rainfall, and weather information. |
| **Presence Switch** | Presence-driven device switching and automation. |
| **Solar Collector** | Solar thermal monitoring and data display. |
| **Energy monitoring** | P1 meters, HomeWizard integration, and energy information. |
| **EV charging** | Charging information and associated control features. |
| **IR climate** | Integration of compatible air conditioners using infrared control. |

The project particularly targets **affordable retrofits for existing homes**, improved comfort, and lower energy consumption. Detailed plugin descriptions and interfaces belong to their [individual GitHub projects](https://github.com/szelessavalapitvany).

## Choosing an edition: BASE, NORMAL, or ZIGBEE

**Once installation is complete, BASE provides the same core OpenWrt and Domoticz features as NORMAL.** The key difference is **how and where the additional components are installed**. ZIGBEE adds resource-intensive Zigbee integration.

| Feature | BASE | NORMAL | ZIGBEE |
|---|---|---|---|
| OpenWrt, Network+, presence | Yes | Yes | Yes |
| Domoticz and custom plugins | Installed automatically afterward | Preinstalled | Preinstalled |
| External storage/extroot | Required for complete installation | Normally not needed | Normally not needed |
| One-button full installation | Yes | Not required | Not required |
| Zigbee integration | No | No | Yes |
| Target hardware | Limited internal flash | Sufficient internal storage | Higher-capacity routers |

### BASE – complete installation at the press of a button

**BASE** is intended for routers with limited internal flash storage. It is **not a reduced-function edition**: after the automated installation it provides the core features of NORMAL.

Connect suitable external storage and start the Szélessáv installation process. The system handles storage preparation, **extroot** configuration (using the external device for OpenWrt's writable filesystem), downloads the necessary software from GitHub, installs Domoticz and the plugins, and configures the supporting services.

**No manual disk-partitioning, extroot, or Domoticz installation commands are required.** You will still need to customize your network and smart home devices afterward.

> **Use an external HDD or SSD over USB**, preferably with reliable power. Ordinary USB flash drives are not recommended as continuously written system disks: frequent filesystem and database writes can cause premature failure. Storage preparation may erase existing data, so back up the drive first.

![BASE one-button installation and extroot](docs/08-base-installer.png)

### NORMAL – ready-to-configure integrated system

**NORMAL** includes OpenWrt, Domoticz, MQTT services, the selected language database, Szélessáv plugins, and Light/Dark themes **directly in the firmware**. It is intended for routers with sufficient internal storage. After flashing, configure your network and automation devices.

### ZIGBEE – optimized for higher-capacity routers

**ZIGBEE** includes all NORMAL capabilities plus Domoticz-Zigbee and its Python dependencies. Because Zigbee adds substantial storage and runtime overhead, it is offered for higher-capacity devices such as **OpenWrt One** and **Dynalink DL-WRX36**.

Components, especially the Zigbee integration, have been **optimized for router operation**. Unnecessarily verbose logging has been reduced to limit flash writes, log growth, and resource overhead while retaining useful diagnostics. A compatible Zigbee radio adapter is required.

<a id="firmware-letöltések--firmware-downloads"></a>

## Firmware downloads / Firmware letöltések

**[Complete OpenWrt 25 release / Teljes OpenWrt 25 kiadás](https://github.com/szelessavalapitvany/smarthome-firmware/releases/tag/openwrt-25)**  
**[SHA256 checksums / Ellenőrzőösszegek](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/SHA256SUMS)**

Choose a firmware image matching the exact router model and hardware revision. **Factory** images are for device-specific initial installation procedures; **Sysupgrade** images are generally for updating existing OpenWrt installations. These images **are not interchangeable**. Always follow device-specific instructions.

*A router pontos típusa és hardververziója alapján válassz firmware-t. A Factory és a Sysupgrade fájlok nem felcserélhetők; mindig kövesd az adott eszköz telepítési útmutatóját.*

### 1. OpenWrt One — ZIGBEE

Full system with Zigbee support. / Teljes rendszer Zigbee-támogatással.

- **Sysupgrade:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-mediatek-filogic-openwrt_one-squashfs-sysupgrade-ZIGBEE-HU.itb) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-mediatek-filogic-openwrt_one-squashfs-sysupgrade-ZIGBEE-EN.itb)

*For initial installation, follow the OpenWrt One procedure; this release provides sysupgrade images. / Első telepítéshez kövesd az OpenWrt One megfelelő eljárását.*

### 2. ASUS RT-AC65P — NORMAL

- **Factory:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-asus_rt-ac65p-squashfs-factory-NORMAL-HU.bin) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-asus_rt-ac65p-squashfs-factory-NORMAL-EN.bin)
- **Sysupgrade:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-asus_rt-ac65p-squashfs-sysupgrade-NORMAL-HU.bin) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-asus_rt-ac65p-squashfs-sysupgrade-NORMAL-EN.bin)

### 3. Linksys WRT3200ACM — NORMAL

- **Factory:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-mvebu-cortexa9-linksys_wrt3200acm-squashfs-factory-NORMAL-HU.img) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-mvebu-cortexa9-linksys_wrt3200acm-squashfs-factory-NORMAL-EN.img)
- **Sysupgrade:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-mvebu-cortexa9-linksys_wrt3200acm-squashfs-sysupgrade-NORMAL-HU.bin) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-mvebu-cortexa9-linksys_wrt3200acm-squashfs-sysupgrade-NORMAL-EN.bin)

### 4. Dynalink DL-WRX36 — ZIGBEE

- **Factory:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-qualcommax-ipq807x-dynalink_dl-wrx36-squashfs-factory-ZIGBEE-HU.ubi) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-qualcommax-ipq807x-dynalink_dl-wrx36-squashfs-factory-ZIGBEE-EN.ubi)
- **Sysupgrade:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-qualcommax-ipq807x-dynalink_dl-wrx36-squashfs-sysupgrade-ZIGBEE-HU.bin) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-qualcommax-ipq807x-dynalink_dl-wrx36-squashfs-sysupgrade-ZIGBEE-EN.bin)

### 5. Linksys WRT1200AC — NORMAL

- **Factory:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-mvebu-cortexa9-linksys_wrt1200ac-squashfs-factory-NORMAL-HU.img) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-mvebu-cortexa9-linksys_wrt1200ac-squashfs-factory-NORMAL-EN.img)
- **Sysupgrade:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-mvebu-cortexa9-linksys_wrt1200ac-squashfs-sysupgrade-NORMAL-HU.bin) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-mvebu-cortexa9-linksys_wrt1200ac-squashfs-sysupgrade-NORMAL-EN.bin)

### 6. Xiaomi Mi Router 3G — NORMAL

- **Sysupgrade:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-xiaomi_mi-router-3g-squashfs-sysupgrade-NORMAL-HU.bin) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-xiaomi_mi-router-3g-squashfs-sysupgrade-NORMAL-EN.bin)
- **kernel1:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-xiaomi_mi-router-3g-squashfs-kernel1-NORMAL-HU.bin) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-xiaomi_mi-router-3g-squashfs-kernel1-NORMAL-EN.bin)
- **rootfs0:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-xiaomi_mi-router-3g-squashfs-rootfs0-NORMAL-HU.bin) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-xiaomi_mi-router-3g-squashfs-rootfs0-NORMAL-EN.bin)

*The `kernel1` and `rootfs0` files are intended for specific installation procedures, not general factory flashing. / A `kernel1` és `rootfs0` fájlok speciális telepítési eljáráshoz tartoznak.*

### 7. D-Link DIR-860L B1 — BASE

- **Factory:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-dlink_dir-860l-b1-squashfs-factory-BASE-HU.bin) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-dlink_dir-860l-b1-squashfs-factory-BASE-EN.bin)
- **Sysupgrade:** [HU](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-dlink_dir-860l-b1-squashfs-sysupgrade-BASE-HU.bin) · [EN](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-ramips-mt7621-dlink_dir-860l-b1-squashfs-sysupgrade-BASE-EN.bin)

## First-time setup for new OpenWrt users

**On a fresh installation with default settings, Wi-Fi starts disabled. Initial setup requires a wired Ethernet connection.**

1. Connect your computer by Ethernet to a **LAN port** on the router. Enable automatic IP configuration (DHCP) on the computer.
2. Start the router and open **http://192.168.1.1** in a browser.
3. Sign in as **`root`**. On a fresh default configuration, no administrator password has been set yet.
4. **Set a strong, unique administrator password immediately.** Go to **System → Administration** in LuCI.
5. Open **Network → Wireless**, choose your SSID, configure strong wireless security and password, and enable the Wi-Fi network.
6. Verify Internet connectivity. Depending on your provider, WAN may work with DHCP or require PPPoE or other settings.
7. Configure Network+ and your smart home devices. For **BASE**, connect an HDD/SSD and run the automated installer from the Szélessáv interface.

**Note:** an upgrade that preserves previous settings may retain the prior address, password, and Wi-Fi configuration. Always back up configuration and use only the correct firmware image and device-specific flashing instructions.

## Project and source code

- [Szélessáv Műhely](https://www.szelessavmuhely.hu/en/)
- [Firmware Releases](https://github.com/szelessavalapitvany/smarthome-firmware/releases)
- [OpenWrt 25 installer and HU/EN starter databases](OpenWrt_25/)
- [Szélessáv Light / Dark themes](https://github.com/szelessavalapitvany/Domoticz-Szelessav-Themes)
- [Szélessáv GitHub projects](https://github.com/szelessavalapitvany)

---

<a id="magyar"></a>

# Magyar

## OpenWrt egyszerűen – a szabadság megtartásával

Az **OpenWrt** professzionális, nyílt forráskódú router-operációs rendszer. Részletesen szabályozható hálózati funkciókat biztosít: tűzfalat, vezetékes és vezeték nélküli hálózatokat, VPN-t, névfeloldást, hozzáférés-vezérlést és számos további szolgáltatást. Ez a rugalmasság azonban kezdők számára bonyolult is lehet.

A **Szélessáv SmartHome** célja nem az OpenWrt funkcióinak elvétele vagy elrejtése, hanem **a használatuk egyszerűbbé tétele**. Az eredeti LuCI-felület és a részletes, haladó beállítások megmaradnak, miközben előre konfigurált szolgáltatásokkal és saját fejlesztésű kezelőfelületekkel segítjük azokat is, akik nem hálózati szakemberek, vagy nem szeretnének minden beállítást kézzel elvégezni.

A router egyúttal helyben működő **Domoticz okosotthon-központ** is lehet: fűtés, hűtés, melegvíz, árnyékolás, öntözés, energiafigyelés és számos további automatizálás egyetlen eszközben. A megfelelő routerhez előkészített firmware-ekkel nem kell a teljes rendszert külön összeszerelni és konfigurálni.

![Szélessáv SmartHome OpenWrt kezelőfelület](docs/01-openwrt-dashboard.png)

## Mit adunk hozzá az alap OpenWrt-hez?

### Hálózat+ – egyszerűbb beállítások

Az egyedileg fejlesztett **Hálózat+ (Network+)** menü összetett feladatokhoz biztosít könnyebben kezelhető felületeket, miközben az OpenWrt eredeti beállítási lehetőségei is elérhetők.

| Funkció | Mit tesz egyszerűbbé? |
|---|---|
| **WireGuard VPN** | VPN-szerver és kliensek kezelése, új kliens létrehozása, átnevezése, tiltása és törlése, konfigurációexport és QR-kódos csatlakozás. |
| **Távoli hozzáférés** | A LuCI, az SSH és a Domoticz internet felőli elérésének külön-külön szabályozása. |
| **Vendég-Wi-Fi** | A belső hálózattól elkülönített vendéghálózat egyszerű létrehozása és kezelése. |
| **Szabályozott Wi-Fi** | Külön Wi-Fi-hálózat az internethozzáférés **idejének és tartalmának** szabályozására; gyermekfelügyeletre is alkalmas. |

**WireGuard VPN-kezelő**

![WireGuard VPN kezelőfelület](docs/03-wireguard-vpn.png)

**Távoli hozzáférés**

![Távoli hozzáférés kezelése](docs/04-remote-access.png)

**Vendég-Wi-Fi**

![Vendég-Wi-Fi beállításai](docs/05-guest-wifi.png)

**Szabályozott Wi-Fi – időbeli és tartalmi korlátozás**

![Szabályozott Wi-Fi beállításai](docs/06-managed-wifi.png)

### Biztonság és kényelmi szolgáltatások

- **OpenWrt tűzfal:** a részletes hálózati szabályok és elkülönített hálózatok lehetősége megmarad.
- **Adblock-fast:** DNS-szintű reklám- és követésblokkolás az otthoni hálózaton.
- **BanIP:** IP-alapú forgalomszűréshez használható védelem.
- **DDNS és névfeloldás:** a változó internetkapcsolati címek és a hálózati névkezelés támogatása.
- **Előre telepített diagnosztikai és karbantartó eszközök:** a router kezelése és hibakeresése egyszerűbbé válik.
- **Magyar és angol kiadások:** megfelelő nyelvi beállítások és Domoticz-alapadatbázis.

A fenti nyílt forráskódú csomagok nem mind saját fejlesztések; a hozzáadott értéket az **integrációjuk, előkonfigurálásuk és a saját kezelőmodulok** jelentik. A hálózatbiztonság a helyes beállításoktól és a rendszeres frissítéstől is függ.

### Routerbe integrált jelenlétkezelés

A router a helyi hálózaton beállított eszközök jelenlétét figyelve közvetlenül szolgáltathat információt az otthonautomatizálás számára. Ez használható például fűtési és hűtési üzemmódok, árnyékolás, világítás vagy egyéb fogyasztók jelenlétfüggő vezérlésére.

A jelenlétkezeléshez nincs szükség külön, felhőalapú központra. A hálózati eszközök elérhetősége természetesen befolyásolhatja a jelenlétérzékelés pontosságát.

![Routerbe integrált jelenlétkezelés](docs/07-presence-detection.png)

## Domoticz – helyi okosotthon-vezérlés

A Szélessáv SmartHome a **Domoticz** rendszert, az **MQTT-kommunikációt**, a magyar/angol alapadatbázist, a **Szélessáv Light/Dark** témákat és a saját fejlesztésű pluginokat integrálja.

| Terület | Funkciók |
|---|---|
| **DSVT hűtés-fűtés és HMV** | Többzónás, jelenlétfüggő és előrelátó hőmérséklet-szabályozás, fűtés/hűtés módváltás, hibrid hőtermelők és használati melegvíz kezelése. |
| **ASC redőny- és rolóvezérlés** | Árnyékolás fényerő, hőmérséklet, jelenlét és védelmi feltételek alapján. |
| **Automatikus öntözés** | Öntözési automatizálás talajnedvesség, csapadékadatok és időjárási információk felhasználásával. |
| **Jelenlétkapcsoló** | Jelenlétállapotra épülő kapcsolások és automatizálások. |
| **Napkollektor** | Napkollektoros rendszer felügyelete és adatainak megjelenítése. |
| **Energiafigyelés** | P1 fogyasztásmérők, HomeWizard-integráció és energiaadatok. |
| **Elektromosautó-töltés** | Töltési információk és a kapcsolódó vezérlési funkciók. |
| **IR klímavezérlés** | Kompatibilis klímák integrálása infravörös vezérléssel. |

A cél különösen **meglévő családi házak utólagos automatizálása**, a komfort növelése és az energiafelhasználás csökkentése. A részletes modulismertetők és kezelőfelületek a saját [GitHub-projektoldalakon](https://github.com/szelessavalapitvany) találhatók.

## BASE, NORMAL vagy ZIGBEE?

**A BASE telepítés után ugyanazt az alapvető OpenWrt + Domoticz szolgáltatáskészletet nyújtja, mint a NORMAL.** A két változat elsősorban abban különbözik, **hová és milyen módszerrel** települ a rendszer. A ZIGBEE ezen felül helyi Zigbee-integrációt tartalmaz.

| Jellemző | BASE | NORMAL | ZIGBEE |
|---|---|---|---|
| OpenWrt, Hálózat+ és jelenlétkezelés | Igen | Igen | Igen |
| Domoticz és Szélessáv pluginok | Automatikus utótelepítéssel | Előtelepítve | Előtelepítve |
| Extroot / külső háttértár | A teljes rendszerhez szükséges | Nem szükséges a szokásos telepítéshez | Nem szükséges a szokásos telepítéshez |
| Egygombos telepítési folyamat | Igen | Nincs rá szükség | Nincs rá szükség |
| Zigbee integráció | Nem | Nem | Igen |
| Célhardver | Kis belső tárhelyű router | Megfelelő belső tárhelyű router | Nagyobb tárhelyű és erőforrású router |

### BASE – teljes rendszer egyetlen gombnyomásra

A **BASE** változat a kisebb belső flashmemóriával rendelkező routerekhez készült. Nem csökkentett képességű kiadás: **a telepítés befejezése után a NORMAL szolgáltatásait biztosítja**.

A felhasználó egy megfelelő külső meghajtót csatlakoztat, majd elindítja a Szélessáv telepítőjét. A rendszer a szükséges lépéseket automatizálja: előkészíti a meghajtót, beállítja az **extrootot** (az OpenWrt írható rendszerterületének külső meghajtón történő használatát), letölti a szoftvereket a GitHubról, telepíti a Domoticz rendszert és a pluginokat, majd elvégzi a szükséges konfigurációt.

**Nincs szükség kézi particionálási, extroot- vagy Domoticz-telepítési parancsokra.** A saját hálózatot és okosotthon-eszközöket a folyamat végén természetesen be kell állítani.

> **Ajánlott külső háttértár: USB-n csatlakozó HDD vagy SSD**, stabil tápellátással. A hagyományos USB-pendrive folyamatos rendszermeghajtónak nem javasolt: a rendszer és a Domoticz adatbázisa gyakori írásai miatt a pendrive idő előtt meghibásodhat. A meghajtó előkészítése adatvesztéssel járhat, ezért csak mentett vagy üres eszközt használj.

![BASE – egygombos extroot-telepítés](docs/08-base-installer.png)

### NORMAL – előtelepített OpenWrt és Domoticz

A **NORMAL** kiadás a teljes hálózatkezelő és okosotthon-környezetet már a firmware-ben tartalmazza: Domoticz, szükséges szolgáltatások, magyar/angol adatbázis, Szélessáv-pluginok és Light/Dark témák. Elsősorban azokhoz a routerekhez készült, amelyek belső tárhelye elegendő ehhez. A telepítés után a saját hálózatot és okosotthon-eszközöket kell beállítani.

### ZIGBEE – optimalizált Zigbee a nagyobb routerekhez

A **ZIGBEE** a NORMAL funkcióin túl a Domoticz-Zigbee integrációt és annak Python-függőségeit is tartalmazza. A Zigbee jelentős tárhely- és erőforrásigénye miatt ezt a kiadást a nagyobb kapacitású routerek számára készítettük, például az **OpenWrt One** és a **Dynalink DL-WRX36** típusokhoz.

A komponenseket – különösen a Zigbee-rendszert – routeres használatra optimalizáltuk. **Csökkentettük a szükségtelenül részletes naplózást**, így mérsékelhető a felesleges háttértár-írás, a naplóállományok növekedése és az erőforrás-terhelés. A működéshez kompatibilis Zigbee-rádióadapter is szükséges.

**[Routertípusonkénti firmware-letöltések](#firmware-letöltések--firmware-downloads)**

## Első használat – ha most találkozol először OpenWrt-vel

**Fontos: frissen telepített, alapbeállításokkal induló firmware esetén a Wi-Fi kezdetben ki van kapcsolva. A kezdeti beállításhoz vezetékkel kell csatlakozni.**

1. Csatlakoztass egy számítógépet Ethernet-kábellel a router **LAN-portjához**. A számítógép legyen automatikus (DHCP) IP-címkérésre beállítva.
2. Indítsd el a routert, majd nyisd meg a böngészőben: **http://192.168.1.1**.
3. Az első belépésnél a felhasználónév **`root`**. Új, alapbeállítású telepítésnél a jelszó még nincs beállítva.
4. **Azonnal állíts be erős, egyedi rendszergazdai jelszót!** LuCI: **Rendszer → Adminisztráció** (*System → Administration*).
5. A **Hálózat → Vezeték nélküli** (*Network → Wireless*) menüben állítsd be a Wi-Fi nevét, erős jelszavát és megfelelő titkosítását, majd engedélyezd a rádiót/hálózatot.
6. Ellenőrizd az internetkapcsolatot. Az internetszolgáltatótól függően a WAN-alapbeállítások elegendők lehetnek, de PPPoE vagy más konfiguráció is szükséges lehet.
7. Ezután beállíthatod a Hálózat+ funkcióit és az okosotthon-eszközöket. **BASE** esetén csatlakoztasd a HDD-t/SSD-t és indítsd az egygombos telepítést a Szélessáv felületén.

**Megjegyzés:** korábbi beállításokat megőrző frissítés esetén az IP-cím, jelszó vagy Wi-Fi-állapot eltérhet a fentiektől. Firmware-frissítés előtt készíts biztonsági mentést, és mindig a pontos routertípushoz és telepítési módhoz tartozó képfájlt használd.

## Források és projektoldalak

- [Szélessáv Műhely](https://www.szelessavmuhely.hu/)
- [Firmware Releases](https://github.com/szelessavalapitvany/smarthome-firmware/releases)
- [OpenWrt 25 telepítő és HU/EN adatbázisok](OpenWrt_25/)
- [Szélessáv Light / Dark témák](https://github.com/szelessavalapitvany/Domoticz-Szelessav-Themes)
- [Szélessáv GitHub-projektek](https://github.com/szelessavalapitvany)

---


## License and credits / Licencek és közreműködők

A projektet a **Szélessáv Közhasznú Alapítvány** fejleszti. A firmware különálló nyílt forráskódú rendszereket és csomagokat integrál; az egyes összetevőkre azok saját licencei és szerzői jogi feltételei vonatkoznak.

Developed by **Szélessáv Közhasznú Alapítvány**. The firmware integrates independent open-source projects and packages, each governed by its respective license and copyright terms.

**Website:** https://www.szelessavmuhely.hu/  
**GitHub:** https://github.com/szelessavalapitvany

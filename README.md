# Szélessáv SmartHome – OpenWrt Made Easy / OpenWrt egyszerűen

**Professional networking, network security and local smart home automation – in one router.**

**Professzionális hálózatkezelés, hálózatvédelem és helyben működő intelligens otthon – egyetlen routerben.**

[English](#english) · [Magyar](#magyar) · [Installation](#installation) · [Telepítés](#telepites) · [OpenWrt ONE firmware](#openwrt-one-firmware) · [GitHub Releases](https://github.com/szelessavalapitvany/smarthome-firmware/releases)

---

<a id="english"></a>

# English

## OpenWrt made easy – without limiting your options

**Szélessáv SmartHome is an automated installer that transforms a compatible OpenWrt router into a professionally configured network device and a complete local smart home platform.**

OpenWrt provides outstanding flexibility, advanced networking capabilities and access to a wide range of open-source software. However, installing, configuring and integrating multiple services can require considerable technical knowledge and time.

Our goal is to make these capabilities accessible without restricting the original functionality of OpenWrt.

The installer automatically prepares the required storage, installs software packages, configures supporting services and integrates our custom management interfaces and automation applications.

After installation, users can focus on configuring their own network and smart home devices instead of manually assembling the software environment.

**We simplify the use of OpenWrt, not its capabilities.**

![Szélessáv SmartHome OpenWrt dashboard](docs/01-openwrt-dashboard.png)

## Two installation options

The same Szélessáv SmartHome platform is available through two installation methods.

| Feature | Universal installer | OpenWrt ONE firmware |
|---|---|---|
| Target hardware | Compatible OpenWrt routers | OpenWrt ONE only |
| Installation method | Automated shell script | Prebuilt firmware image |
| External USB storage | Required | Not required |
| OpenWrt 25 or later | Required, automatic upgrade supported | Included |
| Network+ | Yes | Yes |
| WireGuard VPN | Yes | Yes |
| Network-wide advertising filtering | Yes | Yes |
| Network presence detection | Yes | Yes |
| Domoticz | Yes | Yes |
| Mosquitto MQTT | Yes | Yes |
| Custom automation plugins | Yes | Yes |
| Hungarian / English starter database | Yes | Yes |
| Custom OpenWrt and Domoticz themes | Yes | Yes |
| Zigbee software environment | Optional, chosen during installation (the installer recommends based on the hardware) | Yes |
| Zigbee integration logging | Available | Disabled to save storage |
| Zigbee USB coordinator | Shares the USB port with the storage drive (a USB hub may be needed) | Connects directly to the free USB port |
| Email sending (curl with SMTP) | Not yet – expected in a future OpenWrt release | Yes |
| Updating Szélessáv software | Installed from GitHub with git | Manual updates only |

The universal installer is the primary installation method.

Prebuilt Szélessáv SmartHome firmware images are provided exclusively for OpenWrt ONE.

There is no longer a need to select between separate networking, smart home or Zigbee firmware editions.

---

<a id="installation"></a>

## Installation

### Requirements

- A router supported by OpenWrt.
- OpenWrt 25 or a later compatible release.
- At least 8 MB of internal flash.
- At least 128 MB of RAM and sufficient CPU performance. For Zigbee, 512 MB of RAM and a multi-core CPU are recommended (see [Zigbee: yes or no?](#zigbee-choice)).
- A USB port supporting external storage.
- An external USB HDD or SSD of at least 4 GB: 4 GB becomes the system partition, the rest is mounted under `/mnt`.
- Working Internet access.
- Root access to the router: either through the LuCI web terminal (no extra software needed) or via SSH.
- Availability of the required software packages for the router architecture.

The installer is not restricted to a predefined list of router models.

Any suitable OpenWrt router may be used, provided that its hardware resources and software compatibility are sufficient.

Tested routers include: OpenWrt ONE, Dynalink DL-WRX36, ASUS RT-AC65P, Linksys WRT1200AC / WRT1900ACS / WRT3200ACM, D-Link DIR-860L B1 and Xiaomi Mi Router 3G.

External storage increases the available filesystem capacity, but does not increase physical RAM or CPU performance.

OpenWrt supported hardware:

https://openwrt.org/toh/start

### Older OpenWrt versions

The SmartHome software environment requires OpenWrt 25 or a later compatible release.

If an older OpenWrt version is installed, you have two options:

1. Upgrade the router manually to a compatible OpenWrt release before running the installer.
2. Allow the SmartHome installer to perform the required firmware upgrade automatically.

The installer checks the installed OpenWrt version and, when necessary and supported, upgrades the operating system while preserving the existing configuration.

Automatic upgrades from OpenWrt 22 and 23 have been tested.

The upgrade requires a compatible firmware image for the actual router model. Device-specific configuration changes between OpenWrt releases may still require manual adjustments.

Always back up your existing configuration before installation.

### External storage

Connect an external USB HDD or SSD before starting the installer.

The installer prepares the required external storage and configures extroot, allowing OpenWrt to use the external drive for its writable system filesystem.

Manual partitioning, filesystem creation and extroot configuration are normally unnecessary.

A reliable USB SSD or HDD is recommended for continuous operation.

Ordinary USB flash drives are not recommended as permanent system disks because frequent filesystem, database and logging operations may cause premature wear.

> [!WARNING]
> Storage preparation may erase existing data. Back up the entire drive before connecting it to the router for installation.
>
> Once configured as extroot, the external storage becomes part of the operating system and must not be disconnected while the router is running.

If the router has only one USB port, a compatible USB hub may be required to connect both the external storage and a Zigbee coordinator.

### Step 1 – Open a command line on the router

The installer is started from a command line on the router. You do not need any special software for this: the router's own web interface (LuCI) can provide a terminal in your browser. If you prefer, you can use SSH instead.

#### Option A – LuCI web terminal (recommended, no SSH client needed)

1. Connect your computer to the router and open the LuCI web interface, usually `http://192.168.1.1`.
2. Log in as `root`. If the router has no password yet, set one first under **System → Administration**.
3. Go to **System → Software** and click **Update lists…** (the router needs Internet access).
4. In the **Filter** box type `luci-app-ttyd`, then click **Install** next to the package and confirm.
5. Log out of LuCI and log in again.
6. Open **Services → Terminal** (in some versions: **System → Terminal**).
7. A black terminal window opens in the browser. Log in with the username `root` and the router password.

You are now ready to continue with Step 2.

> [!NOTE]
> The web terminal gives full root access to the router. Use it only from the local network and do not expose it to the Internet. When the installation is finished, you can remove the package under **System → Software** if you no longer need it.

#### Option B – SSH

Connect to the router via SSH as root, using the terminal of your operating system or an SSH client such as PuTTY:

```sh
ssh root@192.168.1.1
```

Use the router's actual IP address if it is different.

### Step 2 – Download and run the installer

In the terminal, download the installer directly from GitHub:

```sh
wget -O /tmp/smarthome_install.sh https://raw.githubusercontent.com/szelessavalapitvany/smarthome-firmware/main/OpenWrt_25/smarthome_install_router_EN.sh
```

Make the installer executable:

```sh
chmod +x /tmp/smarthome_install.sh
```

Start the installation:

```sh
/tmp/smarthome_install.sh
```

Tips for the web terminal:

- To paste a command, use **Ctrl+Shift+V** (or the right mouse button). Pressing Enter runs it.
- The installer must be started from the downloaded file as shown above. Do not pipe it directly from the Internet into the shell.

The installer may ask you simple questions during the process, for example:

- whether to install Zigbee support – the installer first shows the router's memory and CPU and whether Zigbee is recommended on this device (see [Zigbee: yes or no?](#zigbee-choice)). Answer `y` or `n`; pressing Enter accepts the recommendation;
- if the router runs an OpenWrt version older than 25.12, whether it may be upgraded to the current stable release – answer `y` to upgrade. Any other answer stops the installation, because it cannot continue without the upgrade;
- if more than one USB drive is connected, which one to use – type the number of the drive. **The selected drive will be completely erased.** With only one drive connected, it is selected automatically.

Type the answer in the terminal and press Enter. The installer handles the remaining installation steps automatically.

<a id="zigbee-choice"></a>

#### Zigbee: yes or no?

The Zigbee environment (the Domoticz Zigbee plugin and its Python libraries) needs a lot of memory and CPU. On weaker routers it can make the whole system slow, so it is optional. At the start the installer checks the hardware and tells you whether it recommends Zigbee:

| Hardware | Recommendation | Default answer |
|---|---|---|
| At least 512 MB of RAM and a multi-core CPU (not MIPS) | Recommended | yes |
| 256–512 MB of RAM, or a MIPS CPU (e.g. MT7621) | Possible, but not recommended – only if you really need it, with few Zigbee devices | no |
| Less than 256 MB of RAM, or a single-core CPU | Not recommended | no |

It also shows whether a USB serial adapter (a possible Zigbee coordinator) is connected. This is only a hint: the coordinator can be connected later.

The choice is kept across the automatic reboots. If you answer `n`, all Zigbee steps are skipped and the rest of the system is installed normally.

To run the installer without the question, give the answer on the command line:

```sh
/tmp/smarthome_install.sh --zigbee      # install Zigbee
/tmp/smarthome_install.sh --no-zigbee   # skip Zigbee
```

**Adding Zigbee later.** If you skipped Zigbee, you can add it to the finished installation at any time (this also retries a failed Zigbee installation):

```sh
sh /etc/smarthome-installer/install.sh --add-zigbee
```

This runs in the foreground and can take a long time; keep the terminal open until it finishes.

> [!CAUTION]
> **Do not interrupt the installation process.**
>
> On older or less powerful routers, the complete installation may take 30–40 minutes or longer.
>
> The router may automatically reboot several times during installation.
>
> - Do not switch off the router.
> - Do not disconnect its power supply.
> - Do not remove the external USB storage.
> - Do not manually reboot the router.
> - Do not start another installer instance.
> - Do not close the browser tab or the terminal window while the installer is running.
>
> Temporary loss of SSH, Internet access or the web interface is normal during reboot and configuration.
>
> The installation process automatically resumes after the required reboots.
>
> Please allow the entire installation process to complete.

> [!NOTE]
> **If you use the web terminal:** the terminal connection is lost every time the router reboots. This is normal. After a reboot, wait a few minutes, reload the page and open the terminal again if it is available.
>
> If the installer upgrades the OpenWrt firmware, the upgrade removes the packages you installed earlier, including the web terminal. In this case the installation continues automatically in the background and the terminal is no longer available. Simply wait until the installation is complete (up to 30–40 minutes or longer) and then open the Domoticz interface (see *First steps after installation*).
>
> If you want to follow the progress, connect with SSH and run `tail -f /etc/smarthome-installer/install.log` (see [Viewing the installation log](#install-log)).

### What the installer does

The automated installation process includes:

1. Detection of the installed OpenWrt version and hardware environment, with a Zigbee recommendation and question.
2. OpenWrt firmware upgrade when required and supported.
3. Preparation of external storage.
4. Configuration of extroot.
5. Installation of required OpenWrt packages.
6. Installation of networking and security services.
7. Installation of Szélessáv management interfaces.
8. Installation of Domoticz and Mosquitto MQTT.
9. Installation of Python and Zigbee dependencies (only if Zigbee was chosen).
10. Installation of custom automation plugins.
11. Installation of the selected language starter database.
12. Installation of custom OpenWrt and Domoticz themes.
13. Configuration of supporting services and system startup.
14. Automatic continuation after required reboots.

The installer uses the official OpenWrt package repositories and the Szélessáv GitHub repositories.

<a id="install-log"></a>

### Viewing the installation log

The installer writes its progress to the log file `/etc/smarthome-installer/install.log` on the router. This is a text file, not a command: do not type its path on its own, use one of the commands below to read it.

The first part of the installation (up to the first automatic reboot) is shown only in the terminal where you started the installer. After each automatic reboot the installer continues in the background, and from then on all of its output goes into this log file. The file is kept after the installation finishes, so you can look at it later too.

**Open a terminal on the router.** Use the LuCI web terminal or SSH, as described in *Step 1*. If the installer upgraded the OpenWrt firmware, the web terminal has been removed, so use SSH:

```sh
ssh root@192.168.1.1
```

**Check the installer status and the last 30 log lines** with a single command:

```sh
sh /etc/smarthome-installer/install.sh --status
```

The status is `kesz` when the installation has finished successfully, and `kesz-zigbee-hibaval` when it has finished but the Zigbee components could not be installed. Any other value means the installation is still in progress or has stopped.

The second line shows the Zigbee state: `installed`, `not requested (skipped)`, `requested, not installed yet` or `installation error`.

**Follow the installation live** (new lines appear as the installer writes them):

```sh
tail -f /etc/smarthome-installer/install.log
```

Press **Ctrl+C** to stop watching. This only closes the log view; the installer keeps running in the background. When the router reboots, the connection is lost: wait a few minutes, connect again and run the command again.

**Show the last 100 lines:**

```sh
tail -n 100 /etc/smarthome-installer/install.log
```

**Read the whole log page by page:**

```sh
less /etc/smarthome-installer/install.log
```

Use the arrow keys or **Space** to scroll, and press **q** to quit. If `less` is not available, use `cat /etc/smarthome-installer/install.log`.

**Find errors and warnings** (with line numbers):

```sh
grep -n -i -E 'error|warning|failed' /etc/smarthome-installer/install.log
```

Messages from the installer start with `[Installer]`, warnings with `[WARNING]`, and fatal errors with `[ERROR]`. When the installation stops, the relevant error message is usually in the last lines of the log.

**Save the log to your computer** (run this on your computer, not on the router), for example to attach it to an issue:

```sh
scp -O root@192.168.1.1:/etc/smarthome-installer/install.log .
```

If `scp` complains about `sftp-server`, the `-O` option above is what fixes it. With the web terminal, you can also select the text with the mouse and copy it with **Ctrl+Shift+C**.

### If the installation gets stuck

The OpenWrt base system usually keeps working – problems typically occur while installing individual components (packages, plugins, Python libraries). The causes vary by device and environment and are very hard to diagnose remotely, so we cannot provide individual support.

- Check the installer log (see [Viewing the installation log](#install-log)), for example: `sh /etc/smarthome-installer/install.sh --status`
- Ask an AI assistant for help: give it the exact router model, the OpenWrt version, the component where the installation stopped and the error message from the log.
- Open an [issue](https://github.com/szelessavalapitvany/smarthome-firmware/issues) with the router model and a description of the problem. We review all reports and use them to improve the installer, but we cannot promise a quick or individual fix.

---

## Installed software and technical components

The installer provides an integrated, preconfigured environment rather than simply downloading individual applications.

The following tables describe the main components and their purpose.

Package names and dependencies may vary according to the installed OpenWrt release and hardware architecture.

### Networking and security

| Component | Purpose |
|---|---|
| OpenWrt | Linux-based router operating system |
| LuCI | Original OpenWrt web administration interface |
| Szélessáv OpenWrt Theme | Custom LuCI appearance and integrated menu |
| Network+ | Simplified network configuration |
| WireGuard | Encrypted VPN connections |
| luci-proto-wireguard | Native LuCI WireGuard configuration |
| qrencode | VPN client configuration QR codes |
| ddns-scripts | Dynamic DNS update service |
| ddns-scripts-services | DDNS provider definitions |
| luci-app-ddns | Dynamic DNS management |
| ipdns.hu configuration | Additional Hungarian DDNS provider support |
| banIP | IP-based network traffic filtering |
| luci-app-banip | banIP management interface |
| Domoticz banIP Filter | Processing Domoticz access events for IP-based protection |
| adblock-fast | Network-wide DNS-based advertising filtering |
| luci-app-adblock-fast | Advertising filtering management |
| OpenWrt Presence | Local network-based presence detection |
| Access Points | Configuration of additional access points for presence detection |
| curl / libcurl | Network and API communication |
| CA certificates / CA bundle | Trusted certificate authorities for encrypted connections |
| bind-host | DNS lookups and diagnostics |
| iputils-ping | Network connectivity diagnostics |
| Connection tracking modules | Connection tracking and firewall support |
| NAT helper modules | Additional protocol support |

### Storage and system administration

| Component | Purpose |
|---|---|
| block-mount | Filesystem mounting and automatic mounting |
| kmod-usb-storage | USB storage support |
| kmod-usb-storage-uas | USB Attached SCSI support |
| USB controller modules | Hardware-specific USB support |
| kmod-fs-ext4 | EXT4 filesystem support |
| e2fsprogs | EXT filesystem creation and maintenance |
| fdisk | Disk partition management |
| usbutils | USB device identification |
| nano | Command-line text editor |
| jq | JSON processing |
| LuCI package management | Installation and management of additional software |
| Extroot configuration | External writable system filesystem |
| Installation startup services | Automatic installation continuation after reboot |

### Smart home infrastructure

| Component | Purpose |
|---|---|
| Domoticz | Local smart home automation platform |
| Mosquitto | Local MQTT message broker |
| luci-app-mosquitto | MQTT service configuration |
| Python 3 | Runtime environment for Python-based plugins |
| Domoticz starter database | Prepared Hungarian or English configuration |
| Szélessáv Light | Custom light Domoticz theme |
| Szélessáv Dark | Custom dark Domoticz theme |
| HTML Viewers | Custom automation dashboards and management interfaces |
| MemoryLogging | Periodic system resource monitoring |
| Supporting Python libraries | Plugin and device communication dependencies |

### Zigbee environment

The integrated Zigbee environment uses the Domoticz Zigbee integration and its supporting Python libraries. It is optional: the installer asks whether to install it and recommends based on the hardware (see [Zigbee: yes or no?](#zigbee-choice)).

| Component | Purpose |
|---|---|
| Domoticz-Zigbee | Zigbee device integration with Domoticz |
| zigpy | Python-based Zigbee framework |
| zigpy-znp | Texas Instruments coordinator support |
| bellows | Silicon Labs coordinator support |
| zigpy-deconz | deCONZ coordinator support |
| zigpy-blz | Additional coordinator communication support |
| z4d-certified-devices | Zigbee device definitions |
| cryptography | Cryptographic operations |
| Cryptodome | Additional cryptographic functions |
| pyserial | Serial communication |
| kmod-usb-acm | USB ACM communication |
| kmod-usb-serial | USB serial communication |
| kmod-usb-serial-cp210x | CP210x USB serial adapters |
| Supporting Python dependencies | Zigbee framework runtime requirements |

A compatible physical Zigbee coordinator is required. We have tested the system with Sonoff adapters. Supported coordinator families (see the [Zigbee for Domoticz coordinator list](https://zigbeefordomoticz.github.io/wiki/en-eng/Coordinators.html)):

- Texas Instruments CC2652 / CC1352 – e.g. Sonoff ZBDongle-P (Koenkk Z-Stack coordinator firmware only).
- Silicon Labs EFR32MG21 / MG24 – e.g. Sonoff ZBDongle-E.
- deCONZ – e.g. ConBee II.

ZiGate, ConBee III and the outdated CC2531 / CC2530 adapters are not recommended.

The coordinator must be configured in Domoticz before Zigbee devices can be paired.

---

## Network+ – professional networking made easy

Network+ is our custom LuCI management interface for frequently used networking tasks.

The original OpenWrt configuration interface remains available without restrictions.

| Feature | Capabilities |
|---|---|
| Own Wi-Fi | Wireless network names, passwords and basic configuration |
| Guest Wi-Fi | Isolated guest network management |
| Managed Wi-Fi | Time-based and content-based Internet access control |
| WireGuard VPN | Prepared server configuration and client management |
| Remote access | Separate WAN access controls for LuCI, SSH and Domoticz |

### WireGuard VPN

The WireGuard service and its custom management interface are installed and prepared for use.

Features include:

- VPN client creation.
- Automatic cryptographic key generation.
- Client renaming.
- Client enable and disable.
- Client removal.
- Configuration export.
- Mobile configuration using QR codes.
- Dynamic DNS integration.

An externally reachable VPN endpoint is required for remote access. ISP NAT or CGNAT may require additional network configuration.

![WireGuard VPN management](docs/03-wireguard-vpn.png)

### Remote access

Separate management of Internet-side access to:

- OpenWrt LuCI.
- SSH.
- Domoticz.

Direct Internet access to management interfaces is not recommended. Use WireGuard VPN whenever possible.

![Remote access settings](docs/04-remote-access.png)

### Guest Wi-Fi

An isolated wireless network for visitors, providing Internet access without unnecessary access to private network resources.

![Guest Wi-Fi settings](docs/05-guest-wifi.png)

### Managed Wi-Fi

Dedicated wireless networks with configurable Internet access schedules and DNS-based content filtering.

Suitable for families, children, small offices and other user groups.

![Managed Wi-Fi settings](docs/06-managed-wifi.png)

Project:

https://github.com/szelessavalapitvany/openwrt-networkplus

## Network security and convenient Internet access

The installed environment includes:

- OpenWrt firewall configuration.
- Adblock-fast network-wide advertising and tracking filtering.
- banIP network protection.
- Dynamic DNS services.
- Prepared WireGuard VPN.
- Network isolation and access management.
- Network diagnostics and administration utilities.

These services are installed with the required supporting components and management interfaces.

User-specific configuration, activation, credentials and security policies may still be required.

DNS-based filtering cannot block every advertisement or unwanted Internet resource.

## Router-integrated presence detection

The router can monitor the availability of configured devices on the local network.

Presence information can be used by Domoticz automation applications to control:

- Heating and cooling modes.
- Energy-saving modes.
- Shutters and blinds.
- Lighting.
- Other electrical devices.

No separate GPS tracking application or mandatory cloud-based presence service is required.

The system supports presence groups and additional wireless access points.

Presence detection reflects network device availability and does not guarantee the physical presence of an individual.

![Presence detection integrated into the router](docs/07-presence-detection.png)

Project:

https://github.com/szelessavalapitvany/openwrt-presence

---

## Domoticz – integrated local smart home automation

The installer prepares the complete Domoticz software environment.

The following components are installed together:

- Domoticz automation platform.
- Mosquitto MQTT broker.
- Python runtime and plugin dependencies.
- Hungarian or English starter database.
- Custom Szélessáv automation plugins.
- HTML dashboards and management interfaces.
- Plugin translation files.
- Szélessáv Light and Dark themes.
- Zigbee software environment on supported hardware.
- System resource monitoring.

There is no need to install these components manually after the SmartHome installation.

The user only needs to integrate the actual physical devices and configure the required automation functions.

### Custom automation plugins

| Plugin | Main capabilities |
|---|---|
| [DSVT](https://github.com/szelessavalapitvany/Domoticz-DSVT) | Intelligent heating, cooling, domestic hot water and buffer tank control. Up to 12 zones, predictive control, hybrid heat sources, virtual hydraulic separator, dew-point control and energy management. |
| [ASC Shutter Controller](https://github.com/szelessavalapitvany/Domoticz-ASC-Shutter-Controller) | Automated shutters and blinds based on light intensity, temperature, presence and protective conditions. |
| [JEK Presence Switch](https://github.com/szelessavalapitvany/Domoticz-JEK-Presence-Switch) | Presence-based device switching and automation. |
| [Automatic Watering System](https://github.com/szelessavalapitvany/Domoticz-Automatic-Watering-System) | Irrigation control based on schedules, soil moisture, previous rainfall and weather forecasts. |
| [Solar Collector](https://github.com/szelessavalapitvany/Domoticz-Solar-Collector) | Solar thermal collector and hot water system monitoring and control. |
| [EV Charge Control](https://github.com/szelessavalapitvany/EV_Charge_Control) | Integration and control of compatible electric vehicle charging equipment. |
| [IR Climate Controller](https://github.com/szelessavalapitvany/domoticz-ir-climate-controller) | Local infrared control of compatible air conditioners from multiple manufacturers. |
| [ADA P1 Meter](https://github.com/szelessavalapitvany/ADA_P1_meter_for_Domoticz) | Electricity meter data integration through compatible P1 interfaces. |
| [HomeWizard P1 Extended](https://github.com/szelessavalapitvany/HomeWizard-Wifi-p1-plugin-Extended) | Detailed electricity measurements, per-phase data, tariffs, monthly and annual energy balances, configurable settlement date and gas consumption data where available. |

Many of our plugins and their custom management interfaces are available in 16 languages.

The automation algorithms are already implemented. Users do not need to develop their own software to use the supported functions.

Individual device compatibility, system configuration and applicable electrical and mechanical safety requirements must still be considered.

### Local MQTT communication

Mosquitto provides local communication between Domoticz and compatible devices.

Examples include:

- Tasmota-based Wi-Fi devices.
- ESP8266 and ESP32 devices.
- Temperature and humidity sensors.
- Smart relays.
- Compatible electricity meters.
- Other MQTT-enabled equipment.

### Local Zigbee integration

The Zigbee software environment enables compatible devices from multiple manufacturers to communicate with Domoticz through a supported coordinator.

Examples include:

- Battery-powered temperature and humidity sensors.
- Door and window sensors.
- Motion sensors.
- Smart thermostatic radiator valves.
- Switches and buttons.
- Smart sockets.

Separate manufacturer-specific gateways are not required for supported devices using local Zigbee integration.

### Custom themes

The installer integrates our custom OpenWrt theme and the two Domoticz themes.

- [Szélessáv OpenWrt Theme](https://github.com/szelessavalapitvany/OpenWrt-Szelessav-Theme)
- [Szélessáv Light and Dark Domoticz Themes](https://github.com/szelessavalapitvany/Domoticz-Szelessav-Themes)

### System resource monitoring

The MemoryLogging utility records:

- Available OpenWrt memory.
- Available storage space.
- Domoticz memory consumption.

The starter database includes the corresponding Domoticz virtual devices, allowing historical resource usage to be monitored directly from the automation interface.

---

## First steps after installation

Open the router's LuCI interface using its existing local IP address.

For a new installation with default network settings, this is generally:

```text
http://192.168.1.1
```

The Domoticz interface is available on port 8080:

```text
http://192.168.1.1:8080
```

If an existing configuration has been preserved, use the router's actual local IP address instead.

### Initial configuration

1. Verify the router administrator password.
2. Verify Internet connectivity.
3. Configure or verify wireless networks.
4. Configure the required Network+ services.
5. Verify DDNS and WireGuard settings if remote access is required.
6. Open Domoticz and configure user authentication.
7. Verify timezone and geographical location.
8. Connect and configure the required physical devices.
9. Configure the Zigbee coordinator if applicable.
10. Assign devices to the desired automation plugins.

A freshly installed OpenWrt router may have Wi-Fi disabled by default. Use a wired Ethernet connection for initial setup.

The system can be used exclusively as a router, an energy monitoring platform, a heating controller or a complete smart home system.

There is no requirement to use every installed automation function.

---

## Local operation and open-source development

Szélessáv SmartHome combines professional networking and local automation on a single hardware platform.

The main advantages are:

- No mandatory proprietary cloud platform for supported local functions.
- No mandatory Szélessáv software subscription.
- Local storage of measurement and automation data.
- Compatibility with devices from different manufacturers.
- Reuse of existing routers and building equipment.
- Customizable automation algorithms.
- Independent maintenance and development possibilities.
- Reduced need for separate always-on controller hardware.

Internet-dependent features such as weather forecasts, software downloads, DDNS and remote access still require appropriate Internet connectivity.

OpenWrt, Domoticz, Mosquitto, WireGuard and other integrated components are independent open-source projects.

Our contribution is their integration, preconfiguration, custom management interfaces and intelligent automation applications.

### Project information

- [Szélessáv Műhely – English documentation](https://www.szelessavmuhely.hu/en/startpage)
- [Installer and starter databases](OpenWrt_25/)
- [All Szélessáv GitHub projects](https://github.com/szelessavalapitvany)
- [OpenWrt](https://openwrt.org/)
- [Domoticz](https://www.domoticz.com/)

---

<a id="magyar"></a>

# Magyar

## OpenWrt egyszerűen – kompromisszumok nélkül

**A Szélessáv SmartHome egy automatikus telepítőprogram, amely egy megfelelő OpenWrt routerből professzionális hálózati eszközt és teljes értékű, helyben működő okosotthon-központot alakít ki.**

Az OpenWrt rendkívül rugalmas hálózati operációs rendszer, amely professzionális hálózati funkciókat és számos nyílt forráskódú szoftver használatát teszi lehetővé. A különböző szolgáltatások telepítése, konfigurálása és összehangolása azonban jelentős műszaki ismereteket és időráfordítást igényelhet.

Célunk, hogy ezeket a lehetőségeket az OpenWrt eredeti funkcionalitásának korlátozása nélkül tegyük elérhetőbbé.

A telepítőprogram automatikusan előkészíti a szükséges háttértárat, telepíti a szoftvercsomagokat, konfigurálja a háttérszolgáltatásokat, valamint integrálja saját fejlesztésű kezelőfelületeinket és automatizálási alkalmazásainkat.

A telepítés után a felhasználó a szoftverkörnyezet kézi összeállítása helyett saját hálózatának és okosotthon-eszközeinek beállítására koncentrálhat.

**Nem az OpenWrt képességeit egyszerűsítjük le, hanem az OpenWrt használatát.**

![Szélessáv SmartHome OpenWrt kezelőfelület](docs/01-openwrt-dashboard.png)

## Két telepítési lehetőség

Ugyanaz a Szélessáv SmartHome szoftverkörnyezet két különböző telepítési módszerrel érhető el.

| Jellemző | Univerzális telepítő | OpenWrt ONE firmware |
|---|---|---|
| Célhardver | Kompatibilis OpenWrt routerek | Kizárólag OpenWrt ONE |
| Telepítési mód | Automatikus shell script | Előre elkészített firmware |
| Külső USB-háttértár | Szükséges | Nem szükséges |
| OpenWrt 25 vagy újabb | Szükséges, automatikus frissítés támogatott | Beépítve |
| Hálózat+ | Igen | Igen |
| WireGuard VPN | Igen | Igen |
| Hálózati reklámblokkolás | Igen | Igen |
| Hálózati jelenlétérzékelés | Igen | Igen |
| Domoticz | Igen | Igen |
| Mosquitto MQTT | Igen | Igen |
| Saját automatizálási pluginok | Igen | Igen |
| Magyar / angol alapadatbázis | Igen | Igen |
| Saját OpenWrt és Domoticz témák | Igen | Igen |
| Zigbee szoftverkörnyezet | Választható a telepítéskor (a telepítő a hardver alapján javasol) | Igen |
| Zigbee integráció naplózása | Elérhető | Tárhelytakarékosság miatt kikapcsolva |
| Zigbee USB-koordinátor | A háttértárral osztozik az USB-porton (USB-hub szükséges lehet) | Közvetlenül a szabad USB-portba csatlakoztatható |
| E-mail-küldés (curl SMTP) | Még nem – várhatóan egy későbbi OpenWrt-kiadásban | Igen |
| Szélessáv programok frissítése | GitHubról, git-tel települnek | Csak kézzel |

Az elsődleges telepítési módszer az univerzális automatikus telepítőprogram.

Előre elkészített Szélessáv SmartHome firmware-t kizárólag az OpenWrt ONE routerhez biztosítunk.

Nem szükséges külön hálózati, okosotthon- vagy Zigbee firmware-változatok közül választani.

---

<a id="telepites"></a>

## Telepítés

### Követelmények

- OpenWrt által támogatott router.
- OpenWrt 25 vagy újabb, kompatibilis verzió.
- Legalább 8 MB belső flash-tároló.
- Legalább 128 MB RAM és megfelelő processzorteljesítmény. Zigbee használatához 512 MB RAM és többmagos processzor ajánlott (lásd: [Zigbee: igen vagy nem?](#zigbee-valasztas)).
- Külső háttértárat támogató USB-port.
- Legalább 4 GB-os külső USB HDD vagy SSD: ebből 4 GB lesz a rendszerterület, a maradék a `/mnt` alá kerül.
- Működő internetkapcsolat.
- Root jogosultságú hozzáférés a routerhez: a LuCI webes terminálján keresztül (nem kell hozzá külön program) vagy SSH-val.
- Az adott hardverarchitektúrához elérhető szükséges szoftvercsomagok.

A telepítőprogram használata nem korlátozódik előre meghatározott routertípusokra.

Bármely megfelelő OpenWrt router használható, amennyiben a szükséges hardveres erőforrások és szoftveres támogatás rendelkezésre állnak.

Tesztelt routerek többek között: OpenWrt ONE, Dynalink DL-WRX36, ASUS RT-AC65P, Linksys WRT1200AC / WRT1900ACS / WRT3200ACM, D-Link DIR-860L B1 és Xiaomi Mi Router 3G.

A külső háttértár a rendelkezésre álló fájlrendszer kapacitását növeli, nem a router fizikai memóriáját vagy processzorteljesítményét.

Az OpenWrt által támogatott hardverek adatbázisa:

https://openwrt.org/toh/start

### Régebbi OpenWrt-verziók

A SmartHome szoftverkörnyezet OpenWrt 25 vagy újabb, kompatibilis verziót igényel.

Amennyiben a routeren régebbi OpenWrt-verzió működik, két lehetőség közül választhatunk:

1. A telepítő indítása előtt kézzel frissítjük a routert egy megfelelő OpenWrt-verzióra.
2. A szükséges firmware-frissítést az automatikus SmartHome telepítőprogramra bízzuk.

A telepítő ellenőrzi a működő OpenWrt-verziót, és szükség esetén, támogatott hardveren, a meglévő konfiguráció megtartásával elvégzi az operációs rendszer frissítését.

Az automatikus frissítést OpenWrt 22-es és 23-as verziókról is teszteltük.

A frissítéshez az adott routertípushoz megfelelő firmware-nek rendelkezésre kell állnia. A különböző OpenWrt-verziók közötti hardverspecifikus konfigurációs eltérések esetén további kézi beállításokra lehet szükség.

A telepítés előtt minden esetben készítsünk biztonsági mentést a meglévő konfigurációról.

### Külső háttértár

A telepítőprogram indítása előtt csatlakoztassunk egy külső USB HDD-t vagy SSD-t a routerhez.

A telepítő automatikusan előkészíti a szükséges háttértárat és konfigurálja az extrootot, amely lehetővé teszi az OpenWrt írható rendszerterületének külső háttértáron történő elhelyezését.

Normál esetben nincs szükség kézi particionálásra, fájlrendszer-létrehozásra vagy extroot-konfigurációra.

Folyamatos működéshez megbízható USB SSD vagy HDD használata javasolt.

A hagyományos USB-pendrive tartós rendszermeghajtónak nem ajánlott, mivel a rendszer, az adatbázis és a naplóállományok gyakori írása idő előtti elhasználódást eredményezhet.

> [!WARNING]
> A háttértár előkészítése a rajta található adatok törlésével járhat. A telepítés előtt készítsünk teljes biztonsági mentést a meghajtóról.
>
> Az extrootként konfigurált háttértár az operációs rendszer szerves részévé válik, ezért működés közben nem szabad eltávolítani.

Egyetlen USB-porttal rendelkező router esetén a háttértár és a Zigbee-koordinátor együttes csatlakoztatásához kompatibilis USB-hub használata válhat szükségessé.

### 1. lépés – Parancssor megnyitása a routeren

A telepítőt a routeren, parancssorból kell elindítani. Ehhez nincs szükség különleges programra: a router saját webes felülete (LuCI) is képes terminált nyitni a böngészőben. Ha jobban szeretnénk, SSH-t is használhatunk.

#### A) lehetőség – LuCI webes terminál (ajánlott, nem kell hozzá SSH-kliens)

1. Csatlakoztassuk a számítógépet a routerhez, és nyissuk meg a LuCI webes felületet, általában a `http://192.168.1.1` címen.
2. Jelentkezzünk be `root` felhasználóként. Ha a routeren még nincs jelszó, először állítsunk be egyet a **System → Administration** (Rendszer → Adminisztráció) menüpontban.
3. Nyissuk meg a **System → Software** (Rendszer → Szoftver) oldalt, és kattintsunk az **Update lists…** (Csomaglisták frissítése) gombra. Ehhez a routernek internetkapcsolat kell.
4. A **Filter** (Szűrő) mezőbe írjuk be: `luci-app-ttyd`, majd kattintsunk a csomag melletti **Install** (Telepítés) gombra, és hagyjuk jóvá.
5. Jelentkezzünk ki a LuCI-ból, majd be újra.
6. Nyissuk meg a **Services → Terminal** (Szolgáltatások → Terminál) menüt (egyes verzióknál: **System → Terminal**).
7. A böngészőben megnyílik egy fekete terminálablak. Jelentkezzünk be a `root` felhasználónévvel és a router jelszavával.

Ezzel készen állunk a 2. lépésre.

> [!NOTE]
> A webes terminál teljes root jogosultságot ad a routerhez. Csak a helyi hálózatról használjuk, és ne tegyük elérhetővé az internet felől. A telepítés befejezése után, ha már nincs rá szükség, a csomagot a **System → Software** oldalon eltávolíthatjuk.

#### B) lehetőség – SSH

Csatlakozzunk a routerhez SSH-n keresztül, root felhasználóként, az operációs rendszer termináljával vagy egy SSH-klienssel (például PuTTY):

```sh
ssh root@192.168.1.1
```

Ha a router IP-címe más, azt használjuk.

### 2. lépés – A telepítő letöltése és indítása

A terminálban töltsük le a telepítőprogramot közvetlenül a GitHubról:

```sh
wget -O /tmp/smarthome_install.sh https://raw.githubusercontent.com/szelessavalapitvany/smarthome-firmware/main/OpenWrt_25/smarthome_install_router_HU.sh
```

Tegyük futtathatóvá:

```sh
chmod +x /tmp/smarthome_install.sh
```

Indítsuk el a telepítést:

```sh
/tmp/smarthome_install.sh
```

Tippek a webes terminálhoz:

- Parancs beillesztéséhez használjuk a **Ctrl+Shift+V** billentyűkombinációt (vagy a jobb egérgombot). Az Enter lenyomására a parancs lefut.
- A telepítőt a fent látható módon, a letöltött fájlból kell indítani. Ne közvetlenül az internetről csővezetéken keresztül adjuk át a shellnek.

A telepítő a folyamat során egyszerű kérdéseket tehet fel, például:

- telepítse-e a Zigbee támogatást – a telepítő előbb kiírja a router memóriáját és processzorát, és hogy ezen az eszközön javasoljuk-e a Zigbee-t (lásd: [Zigbee: igen vagy nem?](#zigbee-valasztas)). Válaszoljunk `i`-vel vagy `n`-nel; az Enter a javaslatot fogadja el;
- ha a routeren 25.12-nél régebbi OpenWrt fut, frissítheti-e a jelenlegi stabil kiadásra – a frissítéshez válaszoljunk `i`-vel. Bármely más válasz leállítja a telepítést, mert frissítés nélkül nem folytatható;
- ha több USB-meghajtó csatlakozik, melyiket használja – írjuk be a meghajtó sorszámát. **A kiválasztott meghajtó teljes tartalma törlődik.** Ha csak egy meghajtó csatlakozik, a telepítő automatikusan azt választja.

A választ gépeljük be a terminálba, majd nyomjunk Entert. A további telepítési lépéseket a program automatikusan elvégzi.

<a id="zigbee-valasztas"></a>

#### Zigbee: igen vagy nem?

A Zigbee szoftverkörnyezet (a Domoticz Zigbee plugin és Python-könyvtárai) sok memóriát és processzoridőt igényel. Gyengébb routereken a teljes rendszert lelassíthatja, ezért telepítése választható. A telepítő az elején felméri a hardvert, és kiírja, hogy javasoljuk-e a Zigbee-t:

| Hardver | Javaslat | Alapértelmezett válasz |
|---|---|---|
| Legalább 512 MB RAM és többmagos processzor (nem MIPS) | Javasolt | igen |
| 256–512 MB RAM vagy MIPS processzor (pl. MT7621) | Telepíthető, de nem javasolt – csak ha valóban szükség van rá, kevés Zigbee-eszközzel | nem |
| 256 MB-nál kevesebb RAM vagy egymagos processzor | Nem javasolt | nem |

Azt is kiírja, hogy csatlakozik-e USB-soros adapter (lehetséges Zigbee-koordinátor). Ez csak tájékoztató jellegű: a koordinátor később is csatlakoztatható.

A választást a telepítő az automatikus újraindulások után is megjegyzi. Ha `n`-nel válaszolunk, minden Zigbee-lépés kimarad, a rendszer többi része normálisan települ.

Ha kérdés nélkül szeretnénk futtatni a telepítőt, a választ a parancssorban is megadhatjuk:

```sh
/tmp/smarthome_install.sh --zigbee      # Zigbee telepítése
/tmp/smarthome_install.sh --no-zigbee   # Zigbee kihagyása
```

**A Zigbee utólagos hozzáadása.** Ha a Zigbee-t kihagytuk, a befejezett telepítéshez bármikor hozzáadhatjuk (ez egy sikertelen Zigbee-telepítést is újrapróbál):

```sh
sh /etc/smarthome-installer/install.sh --add-zigbee
```

Ez az előtérben fut, és hosszabb ideig tarthat; a befejezésig ne zárjuk be a terminált.

> [!CAUTION]
> **A telepítési folyamatot ne szakítsuk meg!**
>
> Régebbi vagy kisebb teljesítményű routereken a teljes telepítés akár 30–40 percig, kedvezőtlen körülmények között ennél tovább is tarthat.
>
> A router a telepítés során több alkalommal automatikusan újraindulhat.
>
> - Ne kapcsoljuk ki a routert!
> - Ne áramtalanítsuk a berendezést!
> - Ne távolítsuk el a csatlakoztatott USB-háttértárat!
> - Ne indítsuk újra kézzel a routert!
> - Ne indítsuk el ismét a telepítőprogramot!
> - Ne zárjuk be a böngészőlapot vagy a terminálablakot, amíg a telepítő fut!
>
> Az SSH-kapcsolat, az internetelérés és a webes kezelőfelület átmeneti megszakadása az újraindulások és konfigurációs műveletek természetes következménye lehet.
>
> A telepítő a szükséges újraindulások után automatikusan folytatja a telepítést.
>
> Várjuk meg türelemmel a teljes folyamat befejeződését.

> [!NOTE]
> **Webes terminál használata esetén:** a terminálkapcsolat a router minden újraindulásakor megszakad. Ez természetes. Újraindulás után várjunk néhány percet, töltsük újra az oldalt, és nyissuk meg újra a terminált, ha elérhető.
>
> Ha a telepítő frissíti az OpenWrt firmware-t, a frissítés eltávolítja a korábban telepített csomagokat, így a webes terminált is. Ilyenkor a telepítés a háttérben automatikusan folytatódik, a terminál pedig már nem érhető el. Egyszerűen várjuk meg a telepítés végét (akár 30–40 percig vagy tovább is tarthat), majd nyissuk meg a Domoticz felületét (lásd: *Első lépések a telepítés után*).
>
> Ha követni szeretnénk a folyamat állását, csatlakozzunk SSH-val, és futtassuk: `tail -f /etc/smarthome-installer/install.log` (lásd: [A telepítési napló megtekintése](#telepitesi-naplo)).

### Mit végez el automatikusan a telepítőprogram?

1. Az OpenWrt-verzió és a hardverkörnyezet ellenőrzése, Zigbee-javaslat és -kérdés.
2. Szükség esetén az OpenWrt firmware frissítése.
3. A külső háttértár előkészítése.
4. Az extroot konfigurálása.
5. A szükséges OpenWrt szoftvercsomagok telepítése.
6. Hálózati és hálózatvédelmi szolgáltatások telepítése.
7. A saját Szélessáv kezelőfelületek telepítése.
8. A Domoticz és a Mosquitto MQTT telepítése.
9. A Python és Zigbee függőségek telepítése (csak ha a Zigbee-t választottuk).
10. A saját automatizálási pluginok telepítése.
11. A megfelelő nyelvű alapadatbázis telepítése.
12. A saját OpenWrt és Domoticz témák telepítése.
13. A háttérszolgáltatások és az automatikus rendszerindítás konfigurálása.
14. A telepítés automatikus folytatása a szükséges újraindulások után.

A telepítő az OpenWrt hivatalos csomagtárolóit és a Szélessáv GitHub fejlesztési adattárait használja.

<a id="telepitesi-naplo"></a>

### A telepítési napló megtekintése

A telepítő a routeren a `/etc/smarthome-installer/install.log` naplófájlba írja, hol tart és mi történik. Ez szövegfájl, nem parancs: ne az elérési útját írjuk be önmagában, hanem az alábbi parancsok egyikével olvassuk el.

A telepítés első része (az első automatikus újraindulásig) csak abban a terminálban látszik, amelyben a telepítőt elindítottuk. Minden automatikus újraindulás után a telepítő a háttérben folytatja a munkát, és ettől kezdve minden kimenete ebbe a naplófájlba kerül. A fájl a telepítés befejezése után is megmarad, így később is visszanézhető.

**Nyissunk terminált a routeren.** Használjuk a LuCI webes terminált vagy az SSH-t az *1. lépés* szerint. Ha a telepítő frissítette az OpenWrt firmware-t, a webes terminál már nincs meg, ezért SSH-val csatlakozzunk:

```sh
ssh root@192.168.1.1
```

**A telepítő állapota és a napló utolsó 30 sora** egyetlen paranccsal:

```sh
sh /etc/smarthome-installer/install.sh --status
```

Az állapot `kesz`, ha a telepítés sikeresen befejeződött, és `kesz-zigbee-hibaval`, ha befejeződött, de a Zigbee-összetevőket nem sikerült telepíteni. Minden más érték azt jelenti, hogy a telepítés még folyamatban van, vagy megállt.

A második sor a Zigbee állapotát mutatja: `telepítve`, `nem kért (kihagyva)`, `kért, még nincs telepítve` vagy `telepítési hiba`.

**A telepítés követése élőben** (az új sorok azonnal megjelennek, ahogy a telepítő írja őket):

```sh
tail -f /etc/smarthome-installer/install.log
```

A figyelést a **Ctrl+C** billentyűkombinációval állíthatjuk le. Ez csak a napló megjelenítését zárja be, a telepítő a háttérben tovább fut. Ha a router újraindul, a kapcsolat megszakad: várjunk néhány percet, csatlakozzunk újra, és adjuk ki ismét a parancsot.

**Az utolsó 100 sor megjelenítése:**

```sh
tail -n 100 /etc/smarthome-installer/install.log
```

**A teljes napló végigolvasása oldalanként:**

```sh
less /etc/smarthome-installer/install.log
```

Görgetni a nyílbillentyűkkel vagy a **Szóköz** billentyűvel lehet, kilépni a **q** billentyűvel. Ha a `less` nem érhető el, használjuk a `cat /etc/smarthome-installer/install.log` parancsot.

**Hibák és figyelmeztetések keresése** (sorszámmal együtt):

```sh
grep -n -i -E 'hiba|figyelem|error|failed' /etc/smarthome-installer/install.log
```

A telepítő üzenetei `[Telepítő]`, a figyelmeztetések `[FIGYELEM]`, a végzetes hibák `[HIBA]` előtaggal kezdődnek. Ha a telepítés megáll, a hozzá tartozó hibaüzenet általában a napló utolsó soraiban található.

**A napló mentése a saját számítógépre** (ezt a parancsot a saját gépünkön futtassuk, ne a routeren), például hogy egy hibajegyhez csatoljuk:

```sh
scp -O root@192.168.1.1:/etc/smarthome-installer/install.log .
```

Ha az `scp` az `sftp-server` hiányára panaszkodik, éppen ezt javítja a fenti `-O` kapcsoló. Webes terminál esetén a szöveget egérrel is kijelölhetjük, és a **Ctrl+Shift+C** billentyűkombinációval másolhatjuk.

### Ha elakad a telepítés

Az OpenWrt alaprendszer általában működőképes marad – elakadni jellemzően az egyes összetevők (csomagok, pluginok, Python-könyvtárak) telepítése szokott. Az ilyen hibák oka eszközönként és környezetenként eltérő, és távolról nagyon nehezen vizsgálható, ezért egyedi segítséget nem tudunk vállalni.

- Nézzük meg a telepítő naplóját (lásd: [A telepítési napló megtekintése](#telepitesi-naplo)), például: `sh /etc/smarthome-installer/install.sh --status`
- Kérjünk segítséget egy AI-asszisztenstől: adjuk meg a router pontos típusát, az OpenWrt-verziót, az összetevőt, amelynél a telepítés elakadt, és a naplóban látható hibaüzenetet.
- Nyissunk [hibajegyet](https://github.com/szelessavalapitvany/smarthome-firmware/issues) a router típusával és a hiba leírásával. A bejelentéseket megnézzük, és a telepítő javításához felhasználjuk, de gyors, egyedi megoldást nem tudunk ígérni.

---

## Telepített szoftverek és műszaki összetevők

A telepítő nem egyszerűen egymástól független szoftvercsomagokat tölt le, hanem integrált, előre konfigurált szoftverkörnyezetet alakít ki.

Az alábbi táblázatok a rendszer főbb összetevőit és azok feladatát mutatják be.

A csomagnevek és a függőségek az OpenWrt-verzió és a hardverarchitektúra függvényében eltérhetnek.

### Hálózatkezelés és hálózatvédelem

| Összetevő | Feladat |
|---|---|
| OpenWrt | Linux-alapú hálózati operációs rendszer |
| LuCI | Az OpenWrt eredeti webes kezelőfelülete |
| Szélessáv OpenWrt Theme | Saját LuCI megjelenés és integrált menürendszer |
| Network+ | Egyszerűsített hálózatkezelés |
| WireGuard | Titkosított VPN-kapcsolatok |
| luci-proto-wireguard | Az OpenWrt eredeti WireGuard-konfigurációja |
| qrencode | VPN-klienskonfigurációk QR-kódos átadása |
| ddns-scripts | Dinamikus DNS-frissítési szolgáltatás |
| ddns-scripts-services | DDNS-szolgáltatódefiníciók |
| luci-app-ddns | Dinamikus DNS webes konfigurációja |
| ipdns.hu konfiguráció | Magyar DDNS-szolgáltató támogatása |
| banIP | IP-alapú hálózati forgalomszűrés |
| luci-app-banip | A banIP kezelőfelülete |
| Domoticz banIP Filter | Domoticz hozzáférési események feldolgozása hálózatvédelmi célokra |
| adblock-fast | DNS-alapú hálózati reklámblokkolás |
| luci-app-adblock-fast | Reklámblokkolás webes konfigurációja |
| OpenWrt Presence | Helyi hálózaton alapuló jelenlétérzékelés |
| Access Points | További hozzáférési pontok konfigurálása jelenlétérzékeléshez |
| curl / libcurl | Hálózati és API-kommunikáció |
| CA certificates / CA bundle | Titkosított kapcsolatok tanúsítványai |
| bind-host | DNS-lekérdezés és diagnosztika |
| iputils-ping | Hálózati elérhetőség ellenőrzése |
| Connection tracking modulok | Hálózati kapcsolatok követése és tűzfaltámogatás |
| NAT helper modulok | Kiegészítő hálózati protokolltámogatás |

### Háttértár és rendszeradminisztráció

| Összetevő | Feladat |
|---|---|
| block-mount | Fájlrendszerek csatolása és automatikus csatolás |
| kmod-usb-storage | USB-háttértárak támogatása |
| kmod-usb-storage-uas | USB Attached SCSI támogatás |
| USB-vezérlőmodulok | Hardverspecifikus USB-támogatás |
| kmod-fs-ext4 | EXT4 fájlrendszer támogatása |
| e2fsprogs | EXT fájlrendszerek létrehozása és karbantartása |
| fdisk | Háttértárak particionálása |
| usbutils | USB-eszközök azonosítása |
| nano | Parancssori szövegszerkesztő |
| jq | JSON-adatok feldolgozása |
| LuCI csomagkezelés | További szoftvercsomagok telepítése és kezelése |
| Extroot konfiguráció | Külső írható rendszerterület |
| Telepítési indítószolgáltatások | A telepítés automatikus folytatása újraindítás után |

### Okosotthon-infrastruktúra

| Összetevő | Feladat |
|---|---|
| Domoticz | Helyi okosotthon-automatizálási rendszer |
| Mosquitto | Helyi MQTT üzenetközvetítő |
| luci-app-mosquitto | Az MQTT-szolgáltatás konfigurálása |
| Python 3 | Python-alapú pluginok futtatókörnyezete |
| Domoticz alapadatbázis | Előre konfigurált magyar vagy angol adatbázis |
| Szélessáv Light | Saját világos Domoticz téma |
| Szélessáv Dark | Saját sötét Domoticz téma |
| HTML Viewers | Saját automatizálási kezelő- és megjelenítőfelületek |
| MemoryLogging | Rendszererőforrások rendszeres figyelése |
| Kiegészítő Python-könyvtárak | Pluginok és eszközkommunikáció szoftverfüggőségei |

### Zigbee szoftverkörnyezet

Az integrált Zigbee szoftverkörnyezet a Domoticz Zigbee-integrációjára és a kapcsolódó Python-könyvtárakra épül. Telepítése választható: a telepítő rákérdez, és a hardver alapján javasol (lásd: [Zigbee: igen vagy nem?](#zigbee-valasztas)).

| Összetevő | Feladat |
|---|---|
| Domoticz-Zigbee | Zigbee-eszközök Domoticz-integrációja |
| zigpy | Python-alapú Zigbee keretrendszer |
| zigpy-znp | Texas Instruments koordinátorok támogatása |
| bellows | Silicon Labs koordinátorok támogatása |
| zigpy-deconz | deCONZ koordinátorok támogatása |
| zigpy-blz | Kiegészítő koordinátorkommunikáció |
| z4d-certified-devices | Zigbee-eszközleírások |
| cryptography | Kriptográfiai műveletek |
| Cryptodome | Kiegészítő kriptográfiai funkciók |
| pyserial | Soros kommunikáció |
| kmod-usb-acm | USB ACM kommunikáció |
| kmod-usb-serial | USB-soros kommunikáció |
| kmod-usb-serial-cp210x | CP210x USB-soros adapterek támogatása |
| Kiegészítő Python-függőségek | A Zigbee keretrendszer működéséhez szükséges könyvtárak |

A működéshez kompatibilis fizikai Zigbee-koordinátor szükséges. A rendszert Sonoff adapterekkel teszteltük. Támogatott koordinátorcsaládok (lásd a [Zigbee for Domoticz koordinátorlistáját](https://zigbeefordomoticz.github.io/wiki/en-eng/Coordinators.html)):

- Texas Instruments CC2652 / CC1352 – pl. Sonoff ZBDongle-P (kizárólag Koenkk Z-Stack koordinátor-firmware-rel).
- Silicon Labs EFR32MG21 / MG24 – pl. Sonoff ZBDongle-E.
- deCONZ – pl. ConBee II.

A ZiGate, a ConBee III és az elavult CC2531 / CC2530 adapterek nem ajánlottak.

A Zigbee-eszközök párosítása előtt a koordinátort konfigurálni kell a Domoticz rendszerben.

---

## Hálózat+ – professzionális hálózatkezelés egyszerűen

A Hálózat+ saját fejlesztésű LuCI kezelőfelületünk a gyakran előforduló hálózatkezelési feladatok egyszerűsítésére.

Az OpenWrt eredeti konfigurációs felülete változatlanul elérhető.

| Funkció | Lehetőségek |
|---|---|
| Saját Wi-Fi | Hálózatnevek, jelszavak és alapvető vezeték nélküli beállítások |
| Vendég Wi-Fi | Elkülönített vendéghálózat kezelése |
| Szabályozott Wi-Fi | Időalapú és tartalomalapú internethozzáférés-szabályozás |
| WireGuard VPN | Előkészített szerverkonfiguráció és klienskezelés |
| Távoli hozzáférés | LuCI, SSH és Domoticz WAN-hozzáférésének külön szabályozása |

### WireGuard VPN

A WireGuard szolgáltatás és a hozzá tartozó saját kezelőfelület telepítve és használatra előkészítve áll rendelkezésre.

Főbb lehetőségek:

- VPN-kliensek létrehozása.
- Titkosítási kulcsok automatikus generálása.
- Kliensek átnevezése.
- Kliensek engedélyezése és letiltása.
- Kliensek törlése.
- Konfigurációk exportálása.
- Mobiltelefonos konfiguráció QR-kóddal.
- Dinamikus DNS integráció.

A távoli csatlakozáshoz kívülről elérhető VPN-végpont szükséges. A szolgáltatói NAT vagy CGNAT további hálózati beállításokat igényelhet.

![WireGuard VPN kezelőfelület](docs/03-wireguard-vpn.png)

### Távoli hozzáférés

Az alábbi szolgáltatások internet felőli elérésének külön-külön történő kezelése:

- OpenWrt LuCI.
- SSH.
- Domoticz.

A kezelőfelületek közvetlen internetes elérése nem ajánlott. Lehetőség szerint WireGuard VPN-t használjunk.

![Távoli hozzáférés kezelése](docs/04-remote-access.png)

### Vendég Wi-Fi

Elkülönített vezeték nélküli hálózat a vendégek számára, amely internetelérést biztosít a saját belső hálózati erőforrások szükségtelen megosztása nélkül.

![Vendég Wi-Fi beállításai](docs/05-guest-wifi.png)

### Szabályozott Wi-Fi

Önálló vezeték nélküli hálózatok konfigurálható internetelérési időbeosztásokkal és DNS-alapú tartalomszűréssel.

Családok, gyermekek, kisebb irodák és egyéb felhasználói csoportok számára egyaránt használható.

![Szabályozott Wi-Fi beállításai](docs/06-managed-wifi.png)

Projekt:

https://github.com/szelessavalapitvany/openwrt-networkplus

## Hálózatvédelem és kényelmes internethasználat

A telepített környezet tartalmazza:

- Az OpenWrt tűzfal-konfigurációs lehetőségeit.
- Az Adblock-fast hálózati reklám- és követésblokkolást.
- A banIP hálózatvédelmi szolgáltatást.
- A dinamikus DNS-szolgáltatásokat.
- Az előkészített WireGuard VPN-t.
- A hálózatok elkülönítésének és hozzáférés-kezelésének lehetőségeit.
- A hálózati diagnosztikai és adminisztrációs segédprogramokat.

A szolgáltatások a szükséges háttérösszetevőkkel és kezelőfelületekkel együtt kerülnek telepítésre.

A saját hálózathoz tartozó konfiguráció, aktiválás, hozzáférési adatok és biztonsági szabályok beállítása továbbra is szükséges lehet.

A DNS-alapú szűrés nem képes minden reklám vagy nem kívánt internetes tartalom blokkolására.

## Routerbe integrált jelenlétérzékelés

A router képes figyelni a konfigurált eszközök helyi hálózati elérhetőségét.

A jelenléti információk a Domoticz automatizálási alkalmazásaiban is felhasználhatók:

- Fűtési és hűtési üzemmódok.
- Energiatakarékos üzemmódok.
- Redőnyök és árnyékolók.
- Világítás.
- Egyéb elektromos berendezések.

Nincs szükség külön GPS-alapú helymeghatározó alkalmazásra vagy kötelező felhőalapú jelenlétérzékelési szolgáltatásra.

A rendszer támogatja a jelenléti csoportokat és a további vezeték nélküli hozzáférési pontokat.

A jelenlétérzékelés a hálózati eszközök elérhetőségét jelzi, nem pedig az egyes személyek fizikai jelenlétét állapítja meg teljes bizonyossággal.

![Routerbe integrált jelenlétérzékelés](docs/07-presence-detection.png)

Projekt:

https://github.com/szelessavalapitvany/openwrt-presence

---

## Domoticz – integrált, helyben működő okosotthon

A telepítőprogram kialakítja a teljes Domoticz szoftverkörnyezetet.

Az alábbi összetevők együttesen kerülnek telepítésre:

- Domoticz automatizálási rendszer.
- Mosquitto MQTT-broker.
- Python futtatókörnyezet és pluginfüggőségek.
- Magyar vagy angol alapadatbázis.
- Saját Szélessáv automatizálási pluginok.
- HTML kezelő- és megjelenítőfelületek.
- A pluginok fordítási állományai.
- Szélessáv Light és Dark témák.
- Zigbee szoftverkörnyezet a támogatott hardvereken.
- Rendszererőforrások figyelése.

A SmartHome telepítése után ezeket az összetevőket nem kell külön kézzel telepíteni.

A felhasználónak csak a saját fizikai berendezéseit kell integrálnia és a használni kívánt automatizálási funkciókat konfigurálnia.

### Saját fejlesztésű automatizálási pluginok

| Plugin | Főbb funkciók |
|---|---|
| [DSVT](https://github.com/szelessavalapitvany/Domoticz-DSVT) | Intelligens fűtés-, hűtés-, HMV- és puffertartály-vezérlés. Akár 12 zóna, előrelátó szabályozás, hibrid hőtermelők, virtuális hidraulikus váltó, harmatpont-szabályozás és energiamenedzsment. |
| [ASC Shutter Controller](https://github.com/szelessavalapitvany/Domoticz-ASC-Shutter-Controller) | Automatikus redőny- és árnyékolásvezérlés a fényintenzitás, hőmérséklet, jelenlét és védelmi feltételek alapján. |
| [JEK Presence Switch](https://github.com/szelessavalapitvany/Domoticz-JEK-Presence-Switch) | Jelenlétfüggő eszközkapcsolások és automatizálások. |
| [Automatic Watering System](https://github.com/szelessavalapitvany/Domoticz-Automatic-Watering-System) | Automatikus öntözésvezérlés időzítések, talajnedvesség, korábbi csapadék és időjárás-előrejelzés alapján. |
| [Solar Collector](https://github.com/szelessavalapitvany/Domoticz-Solar-Collector) | Napkollektoros és használati melegvíz-rendszerek felügyelete és vezérlése. |
| [EV Charge Control](https://github.com/szelessavalapitvany/EV_Charge_Control) | Kompatibilis elektromosautó-töltő berendezések integrálása és vezérlése. |
| [IR Climate Controller](https://github.com/szelessavalapitvany/domoticz-ir-climate-controller) | Különböző gyártók kompatibilis klímaberendezéseinek helyi infravörös vezérlése. |
| [ADA P1 Meter](https://github.com/szelessavalapitvany/ADA_P1_meter_for_Domoticz) | Villamosenergia-mérési adatok integrálása kompatibilis P1 interfészeken keresztül. |
| [HomeWizard P1 Extended](https://github.com/szelessavalapitvany/HomeWizard-Wifi-p1-plugin-Extended) | Részletes villamosenergia-mérés, fázisonkénti adatok, tarifák, havi és éves energiamérleg, egyedi elszámolási fordulónap és rendelkezésre álló gázfogyasztási adatok. |

Számos saját pluginunk és azok grafikus kezelőfelülete 16 nyelven érhető el.

Az automatizálási algoritmusokat előre elkészítettük. A támogatott funkciók használatához nem szükséges saját programokat fejleszteni.

A fizikai eszközök kompatibilitását, a rendszer megfelelő konfigurációját, valamint a szükséges villamos és gépészeti biztonsági követelményeket továbbra is figyelembe kell venni.

### Helyi MQTT-kommunikáció

A Mosquitto biztosítja a Domoticz és a kompatibilis eszközök közötti helyi kommunikációt.

Például:

- Tasmota-alapú Wi-Fi-eszközök.
- ESP8266 és ESP32 alapú berendezések.
- Hőmérséklet- és páratartalom-érzékelők.
- Intelligens relék.
- Kompatibilis villamosenergia-mérők.
- Egyéb MQTT-kompatibilis berendezések.

### Helyi Zigbee-integráció

A Zigbee szoftverkörnyezet lehetővé teszi különböző gyártók kompatibilis Zigbee-eszközeinek Domoticz-integrációját egy megfelelő koordinátor segítségével.

Például:

- Elemes hőmérséklet- és páratartalom-érzékelők.
- Nyitásérzékelők.
- Mozgásérzékelők.
- Motoros termosztatikus radiátorfejek.
- Kapcsolók és nyomógombok.
- Intelligens dugaljak.

A helyi Zigbee-integrációval támogatott eszközök esetén nincs szükség külön gyártóspecifikus átjárókra.

### Saját fejlesztésű témák

A telepítő integrálja a saját OpenWrt témánkat és a két Domoticz megjelenési témát.

- [Szélessáv OpenWrt Theme](https://github.com/szelessavalapitvany/OpenWrt-Szelessav-Theme)
- [Szélessáv Light és Dark Domoticz témák](https://github.com/szelessavalapitvany/Domoticz-Szelessav-Themes)

### Rendszererőforrások figyelése

A MemoryLogging segédprogram az alábbi értékeket naplózza:

- Az OpenWrt rendelkezésre álló memóriája.
- A rendelkezésre álló szabad tárhely.
- A Domoticz memóriahasználata.

Az alapadatbázis tartalmazza a megfelelő Domoticz virtuális eszközöket, így az erőforrások történeti adatai közvetlenül az automatizálási kezelőfelületen is nyomon követhetők.

---

## Első lépések a telepítés után

Nyissuk meg a router LuCI kezelőfelületét annak meglévő helyi IP-címén.

Új, alapértelmezett hálózati konfiguráció esetén ez általában:

```text
http://192.168.1.1
```

A Domoticz kezelőfelülete a 8080-as porton érhető el:

```text
http://192.168.1.1:8080
```

Amennyiben a meglévő konfiguráció megmaradt, a router tényleges helyi IP-címét használjuk.

### Kezdeti konfiguráció

1. Ellenőrizzük a router adminisztrátori jelszavát.
2. Ellenőrizzük az internetkapcsolatot.
3. Állítsuk be vagy ellenőrizzük a vezeték nélküli hálózatokat.
4. Konfiguráljuk a használni kívánt Hálózat+ szolgáltatásokat.
5. Távoli hozzáférés esetén ellenőrizzük a DDNS és WireGuard beállításokat.
6. Nyissuk meg a Domoticz rendszert és állítsuk be a felhasználói hitelesítést.
7. Ellenőrizzük az időzónát és a földrajzi helyet.
8. Csatlakoztassuk és konfiguráljuk a szükséges fizikai eszközöket.
9. Zigbee használata esetén konfiguráljuk a koordinátort.
10. Rendeljük hozzá az eszközöket a használni kívánt automatizálási pluginokhoz.

Frissen telepített OpenWrt esetén a Wi-Fi kezdetben kikapcsolt állapotban lehet. A kezdeti konfigurációhoz használjunk vezetékes Ethernet-kapcsolatot.

A rendszer használható kizárólag routerként, energiamegfigyelő rendszerként, intelligens fűtésvezérlőként vagy teljes értékű okosotthon-központként.

Nem szükséges valamennyi telepített automatizálási funkciót használatba venni.

---

## Helyi működés és nyílt forráskódú fejlesztés

A Szélessáv SmartHome egyetlen hardverplatformon egyesíti a professzionális hálózatkezelést és a helyi automatizálást.

A rendszer főbb előnyei:

- A támogatott helyi funkciókhoz nincs kötelező gyártói felhőplatform.
- Nincs kötelező Szélessáv szoftver-előfizetés.
- Helyben tárolható mérési és automatizálási adatok.
- Különböző gyártók kompatibilis eszközeinek integrálása.
- Meglévő routerek és épületgépészeti berendezések továbbhasznosítása.
- Testre szabható automatizálási algoritmusok.
- Független karbantartási és fejlesztési lehetőségek.
- Kevesebb különálló, folyamatosan működő központi hardver.

Az internetfüggő szolgáltatásokhoz, például az időjárás-előrejelzéshez, szoftverletöltésekhez, DDNS-hez és távoli hozzáféréshez továbbra is megfelelő internetkapcsolat szükséges.

Az OpenWrt, Domoticz, Mosquitto, WireGuard és más integrált összetevők önálló nyílt forráskódú projektek.

A saját hozzáadott értékünk az integrációjuk, előkonfigurálásuk, a saját kezelőfelületek és az intelligens automatizálási alkalmazások fejlesztése.

### Projektinformációk

- [Szélessáv Műhely – magyar dokumentáció](https://www.szelessavmuhely.hu/hu/kezdolap)
- [Telepítőprogram és alapadatbázisok](OpenWrt_25/)
- [Valamennyi Szélessáv GitHub-projekt](https://github.com/szelessavalapitvany)
- [OpenWrt](https://openwrt.org/)
- [Domoticz](https://www.domoticz.com/)

---

<a id="openwrt-one-firmware"></a>

# OpenWrt ONE – Standalone SmartHome Firmware

## English

OpenWrt ONE is the only router for which we provide a complete, prebuilt Szélessáv SmartHome firmware.

The firmware contains the integrated OpenWrt networking and Domoticz smart home environment, including Network+, WireGuard, MQTT, Zigbee and our custom automation applications.

It has been specifically optimized for the internal storage capacity of OpenWrt ONE.

**No external HDD or SSD is required.**

To save internal storage space, Zigbee integration logging is disabled. Normal Zigbee device integration and automation remain available.

The available USB port can be used directly for a compatible Zigbee coordinator.

The firmware's curl is built with SMTP support, so the system can send email notifications. The universal installer does not support this yet; it is expected in a future OpenWrt release.

The Szélessáv software in this firmware is not installed with git, so it can only be updated manually.

### Included

- OpenWrt operating system.
- Original LuCI administration interface.
- Szélessáv OpenWrt theme.
- Network+ management interface.
- WireGuard VPN and DDNS.
- Adblock-fast and banIP.
- Local network presence detection.
- Domoticz.
- Mosquitto MQTT.
- Python runtime.
- Custom automation plugins.
- Hungarian or English starter database.
- Szélessáv Light and Dark themes.
- Integrated Zigbee software environment.
- System resource monitoring.

The firmware is available in Hungarian and English.

No separate SmartHome installer is required after flashing the prebuilt firmware.

## Magyar

Az OpenWrt ONE az egyetlen router, amelyhez teljes, előre elkészített Szélessáv SmartHome firmware-t biztosítunk.

A firmware tartalmazza a teljes integrált OpenWrt hálózati és Domoticz okosotthon-környezetet, beleértve a Hálózat+ kezelőfelületet, a WireGuard VPN-t, az MQTT és Zigbee szoftverkörnyezetet, valamint saját automatizálási alkalmazásainkat.

A firmware-t kifejezetten az OpenWrt ONE rendelkezésre álló belső tárkapacitásához optimalizáltuk.

**Nincs szükség külső HDD vagy SSD csatlakoztatására.**

A belső tárhely megtakarítása érdekében a Zigbee integráció naplózását kikapcsoltuk. A Zigbee-eszközök integrálása és automatizált vezérlése továbbra is rendelkezésre áll.

A szabad USB-porthoz közvetlenül csatlakoztatható egy kompatibilis Zigbee-koordinátor.

A firmware-ben a curl SMTP-támogatással készült, így a rendszer e-mail-értesítéseket is tud küldeni. Az univerzális telepítő ezt még nem támogatja; várhatóan egy későbbi OpenWrt-kiadásban lesz elérhető.

A firmware-ben lévő Szélessáv programok nem git-tel települnek, ezért csak kézzel frissíthetők.

### A firmware tartalma

- OpenWrt operációs rendszer.
- Eredeti LuCI kezelőfelület.
- Szélessáv OpenWrt téma.
- Hálózat+ kezelőfelület.
- WireGuard VPN és DDNS.
- Adblock-fast és banIP.
- Helyi hálózati jelenlétérzékelés.
- Domoticz.
- Mosquitto MQTT.
- Python futtatókörnyezet.
- Saját automatizálási pluginok.
- Magyar vagy angol alapadatbázis.
- Szélessáv Light és Dark témák.
- Integrált Zigbee szoftverkörnyezet.
- Rendszererőforrások figyelése.

A firmware magyar és angol nyelvű változatban érhető el.

Az előre elkészített firmware telepítése után nincs szükség a külön SmartHome telepítőprogram futtatására.

## Firmware downloads / Firmware letöltések

**OpenWrt ONE only / Kizárólag OpenWrt ONE**

| Language / Nyelv | Firmware |
|---|---|
| Hungarian / Magyar | [Download HU firmware](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-mediatek-filogic-openwrt_one-squashfs-sysupgrade-ZIGBEE-HU.itb) |
| English / Angol | [Download EN firmware](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/openwrt-25-mediatek-filogic-openwrt_one-squashfs-sysupgrade-ZIGBEE-EN.itb) |

**[GitHub Release](https://github.com/szelessavalapitvany/smarthome-firmware/releases/tag/openwrt-25)**

**[SHA256SUMS](https://github.com/szelessavalapitvany/smarthome-firmware/releases/download/openwrt-25/SHA256SUMS)**

Verify the download / A letöltés ellenőrzése (Linux, macOS: `shasum -a 256 <file>`):

```sh
sha256sum -c SHA256SUMS --ignore-missing
```

> [!IMPORTANT]
> These firmware images are designed exclusively for OpenWrt ONE.
>
> Verify the SHA256 checksum before flashing.
>
> Always follow the official device-specific installation procedure and back up your configuration before upgrading.
>
> ---
>
> Ezek a firmware-állományok kizárólag az OpenWrt ONE routerhez készültek.
>
> Telepítés előtt ellenőrizzük az SHA256 ellenőrzőösszeget.
>
> Mindig az eszközhöz tartozó hivatalos telepítési eljárást kövessük, és frissítés előtt készítsünk biztonsági mentést a konfigurációról.

Official OpenWrt ONE documentation / Hivatalos OpenWrt ONE dokumentáció:

https://openwrt.org/toh/openwrt/one

---

## License and credits / Licencek és közreműködők

Developed by **Szélessáv Közhasznú Alapítvány**.

The project integrates independent open-source software components, each governed by its respective license and copyright terms.

The publicly available Szélessáv software is provided under the license terms of the individual repositories, without mandatory software subscription fees.

A projektet a **Szélessáv Közhasznú Alapítvány** fejleszti.

A rendszer különálló nyílt forráskódú szoftvereket integrál, amelyekre az egyes projektek saját licenc- és szerzői jogi feltételei vonatkoznak.

A nyilvánosan közzétett Szélessáv szoftverek a hozzájuk tartozó licencfeltételek szerint kötelező szoftver-előfizetés nélkül használhatók.

**Website:** https://www.szelessavmuhely.hu/

**GitHub:** https://github.com/szelessavalapitvany

**OpenWrt made easy – without limiting your options.**

**OpenWrt egyszerűen – kompromisszumok nélkül.**

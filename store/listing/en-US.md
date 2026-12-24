# Microsoft Store listing copy — English

> Paste these into the matching Partner Center fields. Keep the product name exactly
> `devdatapod`; Store policy forbids marketing or keyword text in the title.

## Product name

`devdatapod`

## Short description (<= 255 characters)

A portable local development services panel: multi-version Nginx, MySQL/MariaDB and Redis, one-click control, loopback-only ports, all data on your PC.

## Full description

devdatapod is a local services panel for developers. It brings the web servers and databases
you use every day into a single window, so you can install, switch, start, stop and configure
them without memorizing command-line flags.

**What you can do**

- Run multiple versions side by side. Each version has its own data directory, and each kind
  has exactly one default instance. Defaults own the canonical ports (HTTP 80, MySQL 3306,
  Redis 6379); every other instance is assigned a high port in the 30000-32000 range.
- Start, restart and stop services with one click. Promoting an instance to default is a
  transaction with rollback: if the new instance fails to come up, the old one is restored.
- Create local sites by domain name. devdatapod writes a managed nginx block and a
  `WWW/<domain>` placeholder page. Hand-edited configuration outside the managed block is
  never overwritten.
- Watch CPU and memory gauges, processor topology, machine/network information and the live
  panel log from one screen.
- Install components on demand from the Software page, with progress and uninstall support.
- Keep it in the tray: closing the window minimizes to the system tray; a second launch wakes
  the existing window instead of opening a duplicate.
- Keep ports local. Apart from the canonical ports of default instances, panel and service
  ports stay in 30000-32000 and bind only to 127.0.0.1.

**Use cases**

Local PHP and web development, front-end integration, testing against several database or
Redis versions, and local virtual-host debugging. This is a local development tool, not a
production server control panel; do not expose these services to the public internet.

**Microsoft Store edition notes**

- Runtime data (settings, logs, site roots and downloaded components) is stored under
  `%LOCALAPPDATA%\devdatapod`, because the MSIX install directory is read-only. Uninstalling
  the app from Settings removes the application.
- Components are downloaded on demand from their official sources, so an internet connection
  is needed the first time you use a component. The panel does not upload your project files.
- The interface uses the system WebView2 runtime, preinstalled on Windows 11 and most
  Windows 10 systems.

## Features (<= 200 characters each, max 20; no bullets of your own)

1. Multi-version Nginx, MySQL, MariaDB and Redis with isolated data directories
2. One-click start, stop and restart; transactional default switch with rollback
3. Automatic port planning: non-default instances use 30000-32000, loopback only
4. Local virtual hosts with managed nginx blocks; hand edits are preserved
5. CPU, memory and network info plus a live log on one dashboard
6. On-demand component installation with progress and uninstall
7. System tray, minimize-on-close and single-instance activation
8. Portable data: settings and sites stay on your PC

## Search terms

local development, nginx, MySQL, MariaDB, Redis, PHP, local server, virtual host, port manager, multi version

## What's new in this version

v2.1.1: Standardized install and data directories. Settings, logs, downloaded components, and
site files now live directly in `%LOCALAPPDATA%\devdatapod` for easier backup, and the WebView2
cache is consolidated so upgrades no longer leave extra cache folders behind.

## Age rating suggestion

Everyone. No user-generated content, social features or adult content.

## Developed by

devdatapod contributors

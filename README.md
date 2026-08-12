Motivation
----------

The `vpn helper` script allows you to connect, disconnect, and check the status of your VPN from the command line using [Netbird](https://netbird.io/). This comes in handy when your workflow includes tiling window managers & GUI-less setups.

Prerequisites
-------------

[Netbird](https://netbird.io/) must be installed and configured on your system before using this script.

Installation
-------------

To install the `vpn helper` script run:

```bash
make install
```

Installation does not require elevated privileges. All components are installed into current user space & available only to a current user.

To uninstall the `vpn helper` script run:

```bash
make uninstall
```

Usage
-----

```
vpn [up|down|status|help]
```

| Command    | Description                        |
|------------|------------------------------------|
| `up`       | Connect to VPN via Netbird         |
| `down`     | Disconnect from VPN via Netbird    |
| `status`   | Show current Netbird VPN status    |
| `help`     | Show usage information             |

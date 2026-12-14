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
vpn [up|down|extend|status|help]
```

| Command    | Description                                          |
|------------|------------------------------------------------------|
| `up`       | Connect to VPN via Netbird                           |
| `down`     | Disconnect from VPN via Netbird                      |
| `extend`   | Refresh the Netbird SSO session (no tunnel teardown) |
| `status`   | Show current Netbird VPN status                      |
| `help`     | Show usage information                               |

Unattended usage
---------------

By default `netbird up` authenticates via SSO, which opens a browser and asks
for your password each time the login session expires. There is no way to pass
SSO credentials through the command line.

For unattended connections (e.g. the systemd service at system startup) use a
NetBird **setup key** instead. A setup key is a pre-authorized registration key
that replaces the SSO login entirely:

1. Create a *reusable* setup key in the NetBird dashboard (Setup Keys section).
   On a managed/corporate NetBird instance ask the administrators for one.
   Make sure the key carries the same groups your peer had before, so the
   same access policies apply.
2. Store it in a private file (the path can be overridden with the
   `NETBIRD_SETUP_KEY_FILE` environment variable):

   ```bash
   mkdir -p ~/.config/netbird
   echo '<your-setup-key>' > ~/.config/netbird/setup.key
   chmod 600 ~/.config/netbird/setup.key
   ```

3. Run `vpn up` as usual. When the daemon has no valid login session and the
   key file exists, the script registers with the setup key instead of
   waiting for an interactive SSO login. If the session is still valid, the
   setup key is not used at all.

Note: registering with a setup key may show up as a new peer in the NetBird
dashboard, and your previous SSO-registered peer entry may need to be removed
by an administrator.

Keeping the SSO session alive
-----------------------------

The `vpn.service` unit is accompanied by a `vpn-extend.timer` that runs
`vpn extend` (`netbird login --extend`) periodically: 10 minutes after login
and then every 6 hours, with `Persistent=true` so missed runs are caught up
after a reboot. This refreshes the SSO session expiry without tearing down
the tunnel, so an interactive SSO password prompt is only needed after the
machine has been offline long enough for the SSO session to fully expire.

`vpn extend` never launches a browser: when netbird prints the SSO login
URL, the script completes the OIDC flow itself with `curl`, authenticating
to Red Hat SSO with the local Kerberos ticket (SPNEGO). This requires a
valid Kerberos TGT (`kinit`), which an IPA-enrolled machine normally has
for the logged-in user. When no ticket is available the script falls back
to the setup key, or to an interactive browser login when run from a
terminal.

If the session does expire despite the timer, `vpn extend` also re-registers
with the setup key (when available, see above), so the timer acts as an
unattended recovery path as well.

Check the timer state with:

```bash
systemctl --user list-timers | grep vpn
```

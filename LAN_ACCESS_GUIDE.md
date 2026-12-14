# Access at https://evli-task.management.system

## On the server (once)
1. Run `Install_Dependencies.bat` if this folder has never been set up.
2. Double-click `Setup_LAN_Access.bat` and allow administrator access.
   It detects the server's IP, starts HTTPS, builds the certificate package, opens the firewall and
   re-checks the address every 5 minutes. The end of the window shows the address new devices type.
3. In your router, reserve that IP address for the server (DHCP reservation).
4. Write down the fingerprint shown in step 3 of the setup and give it to staff.

## How other devices find the name
A certificate does not tell a device where `evli-task.management.system` is. One of these must:

| Device | What to do |
|---|---|
| Windows | Nothing extra: the installer adds the name on that PC. |
| Phone, tablet, Mac | Best: add a DNS record in the router, `evli-task.management.system` -> server IP. |
| Router cannot add records | Run `Enable_LAN_DNS.bat`, then set the router's DHCP DNS server to the server IP. |

With the last option the server must stay on, or devices lose internet browsing.
Remove the router setting before running `Disable_LAN_DNS.bat`.

## On a new device (once)
1. Join the hotel network and type the server address, for example `http://192.168.1.50/`.
2. Follow the steps shown for your device to install the certificate.
3. Tap "check again". From then on open `https://evli-task.management.system` and bookmark it.
   Type `https://` the first time, otherwise the browser may search the web instead.

A web page cannot install a certificate by itself: the person has to approve it. A device without it only
gets the setup page or a browser security warning. Install it on staff devices only. Firefox keeps its own
certificate list.

## If the server's IP changes
The server updates itself within 5 minutes. Router DNS records, and Windows PCs set up with the old address,
do not: this is why step 3 above matters. On such a PC, download and run the installer again.

## Check these on your server (not testable outside Windows)
- [ ] `Setup_LAN_Access.bat` finishes with DONE.
- [ ] `https://evli-task.management.system` opens on the server with a padlock.
- [ ] `https://<server IP>/` opens on a set-up device.
- [ ] One Windows PC and one phone complete the new-device steps.
- [ ] `Check_System_Health.bat` shows no FAIL.

If setup fails, send `services\HotelTask-Caddy.err.log` and the text in the setup window.

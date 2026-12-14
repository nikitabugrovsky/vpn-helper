PROG ?= vpn
PREFIX ?= $(HOME)/.local
DESTDIR ?= /bin
SYSTEMD_DIR ?= $(HOME)/.config/systemd/user
SYSTEMD_VPN_SERVICE ?= vpn.service
SYSTEMD_VPN_EXTEND_SERVICE ?= vpn-extend.service
SYSTEMD_VPN_EXTEND_TIMER ?= vpn-extend.timer

install:
	install -d "$(PREFIX)$(DESTDIR)"
	install -m 0755 $(PROG) "$(PREFIX)$(DESTDIR)/$(PROG)"
	install -d $(SYSTEMD_DIR)
	install -m 0644 $(SYSTEMD_VPN_SERVICE) "$(SYSTEMD_DIR)/"
	install -m 0644 $(SYSTEMD_VPN_EXTEND_SERVICE) "$(SYSTEMD_DIR)/"
	install -m 0644 $(SYSTEMD_VPN_EXTEND_TIMER) "$(SYSTEMD_DIR)/"
	systemctl --user daemon-reload
	systemctl --user enable $(SYSTEMD_VPN_SERVICE)
	systemctl --user enable $(SYSTEMD_VPN_EXTEND_TIMER)
	systemctl --user start $(SYSTEMD_VPN_SERVICE)
	systemctl --user start $(SYSTEMD_VPN_EXTEND_TIMER)

uninstall:
	systemctl --user stop $(SYSTEMD_VPN_SERVICE) $(SYSTEMD_VPN_EXTEND_TIMER)
	systemctl --user disable $(SYSTEMD_VPN_SERVICE) $(SYSTEMD_VPN_EXTEND_TIMER)
	rm "$(SYSTEMD_DIR)/$(SYSTEMD_VPN_EXTEND_TIMER)"
	rm "$(SYSTEMD_DIR)/$(SYSTEMD_VPN_EXTEND_SERVICE)"
	rm "$(SYSTEMD_DIR)/$(SYSTEMD_VPN_SERVICE)"
	systemctl --user daemon-reload
	rm "$(PREFIX)$(DESTDIR)/$(PROG)"

.PHONY: install uninstall

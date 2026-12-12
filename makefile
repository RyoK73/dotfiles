.PHONY: keyd-kill keyd-boot

keyd-kill:
	pkill -f /usr/bin/python3\ /usr/bin/keyd-application-mapper\ -d
keyd-boot:
	keyd-application-mapper -d

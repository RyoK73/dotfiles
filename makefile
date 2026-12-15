.PHONY: keyd-kill keyd-boot pkg-record

keyd-kill:
	pkill -f /usr/bin/python3\ /usr/bin/keyd-application-mapper\ -d
keyd-boot:
	keyd-application-mapper -d
pkg-record:
	pacman -Qqem > pkglist-foreign.txt
	pacman -Qqen > pkglist-native.txt

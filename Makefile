GREP_TRIXIE := $(shell grep -q -E 'testing|trixie' /etc/apt/sources.list.d/*.sources && echo 1 || echo 0)
GREP_SID := $(shell grep -q -E 'sid|unstable' /etc/apt/sources.list.d/*.sources && echo 1 || echo 0)

install:
ifneq ($(shell id -u), 0)
	sudo make $@
else
	apt-get -U -y install debsecan
	mv -vf /etc/apt/sources.list{,.bak}
ifeq ($GREP_TRIXIE, 0)
	install -o root -g root -m 0644 /usr/share/doc/apt/examples/debian.sources /etc/apt/sources.list.d/hybrid-testing.sources
endif
ifeq ($GREP_SID, 0)
	install -v -o root -g root -m 0644 sid.sources /etc/apt/sources.list.d/hybrid-sid.sources
endif
	install -v -o root -g root -m 0644 99debsecan /etc/apt/apt.conf.d/
	install -v -o root -g root -m 0755 debsecan-apt-priority /usr/sbin/
	install -v -o root -g root -m 0644 pinning /etc/apt/preferences.d/20-hybrid-non-default
	apt-get update
	apt-cache policy
endif
uninstall:
ifneq ($(shell id -u), 0)
	sudo make $@
else
	rm -vf /etc/apt/sources.list.d/hybrid-testing.sources
	rm -vf /etc/apt/sources.list.d/hybrid-sid.sources
	rm -vf /etc/apt/apt.conf.d/99debsecan
	rm -vf /usr/sbin/debsecan-apt-priority
	rm -vf /etc/apt/preferences.d/20-hybrid-non-default
	rm -vf /etc/apt/preferences.d/unstable-packages
	#sed 's/bookworm/testing/g' /usr/share/doc/apt/examples/sources.list > /etc/apt/sources.list
	install -o root -g root -m 0644 /usr/share/doc/apt/examples/debian.sources /etc/apt/sources.list.d/debian.sources
	apt-get update
	apt-cache policy
endif
browser:
ifneq ($(shell id -u), 0)
	sudo make $@
else
	install -o root -g root -m 0644 unstable-packages /etc/apt/preferences.d/
	apt-get update
	apt-cache policy chromium firefox
endif

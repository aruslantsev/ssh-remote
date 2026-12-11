.PHONY: all rpm deb clean

VERSION := $(shell cat Version)
DEB_ROOT := build/ssh-remote_$(VERSION)-1_all

all: rpm deb

rpm:
	set -e; \
	sed -e "s/{{ VERSION }}/$(VERSION)/g" build/ssh-remote.spec.template > build/ssh-remote.spec; \
	rpmbuild -ba --build-in-place build/ssh-remote.spec; \
	cp "$$(rpm --eval '%{_rpmdir}')/noarch/"ssh-remote-$(VERSION)-1*.noarch.rpm build/

deb:
	set -e; \
	sed -e "s/{{ VERSION }}/$(VERSION)/g" build/control.template > build/control; \
	rm -rf $(DEB_ROOT); \
	mkdir -p $(DEB_ROOT)/usr/lib/systemd/system; \
	cp src/systemd/ssh-remote@.service $(DEB_ROOT)/usr/lib/systemd/system/; \
	mkdir -p $(DEB_ROOT)/etc/init.d; \
	cp src/init.d/ssh-remote $(DEB_ROOT)/etc/init.d/ssh-remote; \
	chmod 755 $(DEB_ROOT)/etc/init.d/ssh-remote; \
	mkdir -p $(DEB_ROOT)/etc/ssh-remote; \
	cp src/conf.d/ssh-remote.example $(DEB_ROOT)/etc/ssh-remote/ssh-remote.example; \
	mkdir -p $(DEB_ROOT)/usr/share/doc/ssh-remote; \
	cp README.md Changelog.md LICENSE $(DEB_ROOT)/usr/share/doc/ssh-remote/; \
	mkdir -p $(DEB_ROOT)/DEBIAN; \
	cp build/control $(DEB_ROOT)/DEBIAN/control; \
	dpkg-deb --build --root-owner-group $(DEB_ROOT); \
	rm -rf $(DEB_ROOT)

clean:
	rm -rf $(DEB_ROOT)
	rm -f build/ssh-remote.spec build/control
	rm -f build/ssh-remote-*.rpm build/ssh-remote_*.deb

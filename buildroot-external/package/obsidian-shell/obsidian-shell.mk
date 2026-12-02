OBSIDIAN_SHELL_VERSION = 0.9.0
OBSIDIAN_SHELL_SITE = $(BR2_EXTERNAL_OBSIDIAN_PATH)/../desktop
OBSIDIAN_SHELL_SITE_METHOD = local
OBSIDIAN_SHELL_DEPENDENCIES = qt6base qt6declarative
define OBSIDIAN_SHELL_USERS
	obby -1 obby -1 * /home/obby /bin/sh video,input Obsidian desktop
endef
define OBSIDIAN_SHELL_INSTALL_SESSION
	$(INSTALL) -D -m 0755 $(BR2_EXTERNAL_OBSIDIAN_PATH)/../board/obsidian/graphics/start-desktop.sh $(TARGET_DIR)/usr/bin/obsidian-session
	$(INSTALL) -D -m 0644 $(BR2_EXTERNAL_OBSIDIAN_PATH)/../board/obsidian/graphics/weston.ini $(TARGET_DIR)/etc/obsidian/weston.ini
	$(INSTALL) -d $(TARGET_DIR)/usr/share/obsidian/icons
	for icon in $(BR2_EXTERNAL_OBSIDIAN_PATH)/../desktop/assets/icons/*.png; do \
		if [ -f "$icon" ]; then $(INSTALL) -m 0644 "$icon" $(TARGET_DIR)/usr/share/obsidian/icons/; fi; \
	done
endef
OBSIDIAN_SHELL_POST_INSTALL_TARGET_HOOKS += OBSIDIAN_SHELL_INSTALL_SESSION
$(eval $(cmake-package))


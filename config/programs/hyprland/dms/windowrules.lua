-- DMS Window Rules — managed by Dux Modular Shell
-- Do not edit manually; changes may be overwritten

-- DMS-RULE: id=dms-floating-windows, name=DMS Floating Windows
hl.window_rule({ match = { class = "^(dev\\.duxlabs\\.shell|com\\.danklinux\\.dms)$" }, float = true })

-- DMS-RULE: id=wr_1795946384106479104, name=xdg-desktop-portal-gtk
hl.window_rule({ match = { class = "^xdg-desktop-portal-gtk$" }, float = true, size = { 900, 700 } })

-- DMS-RULE: id=wr_1797094665305660949, name=chrome
hl.window_rule({ match = { class = "^google-chrome$" }, workspace = "9 silent", no_initial_focus = true, focus_on_activate = false })

-- DMS-RULE: id=dms-window-opaque, name=DMS Window Opaque
hl.window_rule({ match = { class = "^(dev\\.duxlabs\\.shell|com\\.danklinux\\.dms)$" }, opaque = true })

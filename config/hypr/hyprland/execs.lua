hl.on("hyprland.start", function()
	hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

	hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'")
	hl.exec_cmd("gsettings set gsettings set org.gnome.nautilus.preferences default-folder-viewer 'list-view'")
	hl.exec_cmd("gsettings set org.gnome.nautilus.preferences default-sort-order 'type'")
	hl.exec_cmd("gsettings set org.gnome.desktop.interface font-name 'Inter 11'")

	hl.exec_cmd("quickshell")

	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)

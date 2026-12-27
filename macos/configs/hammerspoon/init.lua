-- Raccourcis clavier seuls, sans gestion des fenêtres.
-- https://www.hammerspoon.org/docs/hs.hotkey.html
--
-- Super (Hyprland) devient Cmd + Ctrl, comme dans aerospace.toml.

hs.autoLaunch(true)
hs.dockIcon(false)

local super = { "cmd", "ctrl" }
local super_shift = { "cmd", "ctrl", "shift" }

local function open(...)
  local args = { ... }
  return function() hs.task.new("/usr/bin/open", nil, args):start() end
end

-- Terminal
hs.hotkey.bind(super, "return", open("-na", "Ghostty"))

-- Lettres : code de leur place en bépo, pour ne pas dépendre de la disposition
-- active au lancement

-- B : navigateur
hs.hotkey.bind(super, 12, open("-na", "Google Chrome", "--args", "--new-window"))

-- F : Finder, sur le dossier personnel. Sans Maj, macOS met en plein écran.
hs.hotkey.bind(super_shift, 44, open(os.getenv("HOME")))


-------------------------------------------------------------------------------
-- {{{ Imports
-------------------------------------------------------------------------------

-- If LuaRocks is installed, make sure that packages installed through it are
-- found (e.g. lgi). If LuaRocks is not installed, do nothing.
pcall(require, "luarocks.loader")
-- Standard awesome library
local awful = require("awful")
local gears = require("gears")
require("awful.autofocus")
-- Widget and layout library
local wibox = require("wibox")
-- Theme handling library
local beautiful = require("beautiful")
-- Low-level system library
local glib = require("lgi").GLib
-- Notification library
local naughty = require("naughty")
-- Declarative object management
local ruled         = require("ruled")
local menubar       = require("menubar")
local hotkeys_popup = require("awful.hotkeys_popup")
-- other stuff
local lockscreen   = require("lockscreen")
local freedesktop  = require("freedesktop")
local modalawesome = require("modalawesome")
local utils        = require("utils")
local battery      = require("widgets.battery")
local volume       = require("widgets.volume")
local playback     = require("widgets.playback")
local net_widget   = require("widgets.net")
local run_shell    = require("widgets.run-shell")
local unpack       = unpack or table.unpack -- luacheck: globals unpack (compatibility with Lua 5.1)

-- }}}
-------------------------------------------------------------------------------
-- {{{ Error handling
-------------------------------------------------------------------------------

-- Check if awesome encountered an error during startup and fell back to
-- another config (This code will only ever execute for the fallback config)
naughty.connect_signal("request::display_error", function(message, startup)
  naughty.notification{
    urgency = "critical",
    title   = "Oops, an error happened" .. (startup and " during startup!" or "!"),
    message = message
  }
end)

-- temporary fixes for inconsistencies between somewm and awesome and related issues
utils.patches.apply()

-- }}}
-------------------------------------------------------------------------------
-- {{{ Variable & fractional scaling definitions
-------------------------------------------------------------------------------

-- Themes define colors, icons, font and wallpapers.
beautiful.init(gears.filesystem.get_dir("config") .. "/themes/gruvbox/theme.lua")

-- This is used later as the default terminal, browser and editor to run.
local terminal = os.getenv("TERMCMD") or "alacritty"
local browser  = os.getenv("BROWSER") or "qutebrowser"
local editor   = os.getenv("EDITOR") or "nvim"
local editor_cmd = terminal .. " -e " .. editor .. " "

-- Set the terminal for applications that require it.
menubar.utils.terminal = terminal

-- Default modkey.
local modkey = "Mod4"

-- Table of layouts to cover with awful.layout.inc, order matters.
tag.connect_signal("request::default_layouts", function()
  awful.layout.append_default_layouts({
    utils.layout.centerwork,
    awful.layout.suit.tile,
    awful.layout.suit.carousel,
    awful.layout.suit.tile.bottom,
    awful.layout.suit.fair,
    awful.layout.suit.spiral,
    awful.layout.suit.corner.nw,
    awful.layout.suit.max,
  })
end)

-- Different scale based on screen size
awful.screen.connect_for_each_screen(function(s)
  local values = {[1500] = 4 / 3, [2000] = 5 / 3}
  for height, scale in pairs(values) do
    if s.geometry.height >= height then
      s.scale = scale
    end
  end
end)

-- }}}
-------------------------------------------------------------------------------
-- {{{ Menu
-------------------------------------------------------------------------------

-- Create a launcher widget and a main menu
local myawesomemenu = {
  { "Hotkeys", function() return false, hotkeys_popup.show_help end},
  { "Edit Config", editor_cmd .. awesome.conffile },
  { "Restart", awesome.restart },
  { "Quit", function() awesome.quit() end},
  { "Open Terminal", terminal },
  { "Lock", function() awesome.lock() end },
  { "Reboot", function() awesome.spawn("systemctl reboot") end },
  { "Shutdown", function() awesome.spawn("systemctl poweroff") end },
}

local mymainmenu = freedesktop.menu.build({
  icon_size = beautiful.menu_height,
  before = {{ "Awesome", myawesomemenu, beautiful.awesome_icon }},
})

local status_box = wibox.widget.textbox(modalawesome.active_mode.text)
local mylauncher = wibox.widget(utils.widget.compose{{
  {
    awful.widget.launcher {
      image = beautiful.archlinux_icon,
      menu  = { toggle = function()
          mymainmenu:toggle {
            coords = {
              x = beautiful.gap,
              y = beautiful.wibar_height + beautiful.gap
            }
          }
        end
      }
    },
    status_box,
    spacing = beautiful.gap,
    layout  = wibox.layout.fixed.horizontal,
  },
  shape = utils.shape.rightangled.left,
  color = beautiful.lightaqua,
  margin = beautiful.small_gap
}})

modalawesome.active_mode:connect_signal("widget::redraw_needed", function()
  local text, color = modalawesome.active_mode.text

  if     text == 'tag'      then color = beautiful.lightaqua
  elseif text == 'layout'   then color = beautiful.lightgreen
  elseif text == 'client'   then color = beautiful.lightblue
  elseif text == 'launcher' then color = beautiful.lightyellow
  end

  mylauncher:set_bg(color)
  status_box:set_markup(beautiful.widget_markup:format(beautiful.bg_normal, string.upper(text)))
  beautiful.taglist_bg_focus = color

  -- use of undocumented function :(
  for s in screen do s.mytaglist._do_taglist_update() end
end)

-- menu of clients that match a particular rule.
local function clientmenu(filter, selected_tags_only)
  local scr, clients, items = awful.screen.focused(), {}, {
    theme = {
      width        = beautiful.clientsmenu_width,
      border_color = beautiful.clientsmenu_border_color
    }
  }

  if selected_tags_only then
    clients = gears.table.join(unpack(gears.table.map(function(t) return t:clients() end, scr.selected_tags)))
  else
    for s in screen do gears.table.merge(clients, client.get(s)) end
  end

  for c in gears.table.iterate(clients, function(c) return awful.rules.match(c, filter) end) do
    table.insert(items, {
      c.name,
      function() c:jump_to() end,
      -- most clients which do not have an icon are terminal applications
      c.icon or menubar.utils.lookup_icon("terminal")
    })
  end

  table.sort(items, function(a, b) return a[1] < b[1] end)
  local menu, geom = awful.menu(items), scr.geometry
  menu:show{
    coords = {
      x = geom.x + (geom.width - menu.width) / 2,
      y = geom.y + (geom.height - menu.height) / 2
    }
  }
end

-- }}}
-------------------------------------------------------------------------------
-- {{{ Wibar
-------------------------------------------------------------------------------

-- Clock
-------------------------------------------------------------------------------
-- Create a textclock widget and attach a calendar to it
local mytextclock = wibox.widget.textclock(beautiful.widget_markup:format(beautiful.bg_normal, "%H:%M"), 60)
local month_calendar = awful.widget.calendar_popup.month {
  long_weekdays = true,
  margin = beautiful.gap
}

mytextclock:connect_signal("mouse::enter", function()
  month_calendar:call_calendar(0, "tr", awful.screen.focused())
  month_calendar.visible = true
end)
mytextclock:connect_signal("mouse::leave", function()
  month_calendar.visible = false
end)
mytextclock:buttons(gears.table.join(
  awful.button({ }, 1, function() month_calendar:call_calendar(-1) end),
  awful.button({ }, 3, function() month_calendar:call_calendar( 1) end)
))

-- Wallpaper
-------------------------------------------------------------------------------

-- Scales wallpaper to height of screen and then repeat along width axis.
screen.connect_signal("request::wallpaper", function(s)
  local wallpaper = gears.surface.load_uncached(beautiful.wallpaper)
  local width, height = gears.surface.get_size(wallpaper)

  awful.wallpaper{
    screen = s,
    widget = {
      {
        vertical_fit_policy = "fit",
        scaling_quality     = "nearest",
        widget              = wibox.widget.imagebox,
        image               = gears.surface.crop_surface{
          surface = wallpaper,
          left    = math.max(width - s.geometry.width / (s.geometry.height / height), 0),
        },
      },
      tiled  = true,
      halign = "right",
      widget = wibox.container.tile,
    }
  }
end)

-- Widget Initialization
-------------------------------------------------------------------------------
volume.init()
battery.init()
net_widget.init()
playback.init()
lockscreen.init()

-- create new playback widgets for each screen so that mouse feedback isn't shown in every wibar
function playback.create_widget()
  local title = playback.text
  local widget = wibox.widget{
    {
      {
        title,
        max_size = beautiful.playback_width,
        speed = 70,
        step_function = wibox.container.scroll.step_functions.waiting_nonlinear_back_and_forth,
        layout = wibox.container.scroll.horizontal,
      },
      top = beautiful.small_gap,
      bottom = beautiful.small_gap,
      left = beautiful.med_gap,
      right = beautiful.med_gap,
      draw_empty = false,
      widget = wibox.container.margin
    },
    shape = gears.shape.rectangle,
    bg = beautiful.bg_focus,
    widget = wibox.container.background,
    buttons = awful.button({ }, 1, function(self)
      self.widget.bg = beautiful.playback_bg_press
      if #title.text > 0 then
        -- save titles of interesting songs for later, useful for radio streams
        local songlist = io.open(os.getenv("HOME") .. "/Documents/songlist", "a+")
        if songlist then
          if not string.find(songlist:read("*a"), title.text, 1, true) then
            songlist:write(title.text .. "\n")
          end
          songlist:close()
        end
      end
    end,
    function(self) self.widget.bg = beautiful.playback_bg_hover end),
  }

  widget:connect_signal('mouse::enter', function() widget.bg = beautiful.playback_bg_hover end)
  widget:connect_signal('mouse::leave', function() widget.bg = beautiful.playback_bg_normal end)

  return widget
end

-- Taglist
-------------------------------------------------------------------------------
-- Each screen has its own tag table.
local tags = { "❶", "❷", "❸", "❹", "❺", "❻" }

-- Assign the buttons for the taglist
local taglist_buttons = gears.table.join(
awful.button({ }, 1, function(t) t:view_only() end),
awful.button({ modkey }, 1, function(t)
  if client.focus then
    client.focus:move_to_tag(t)
  end
end),
awful.button({ }, 3, awful.tag.viewtoggle),
awful.button({ modkey }, 3, function(t)
  if client.focus then
    client.focus:toggle_tag(t)
  end
end),
awful.button({ }, 4, function(t) awful.tag.viewnext(t.screen) end),
awful.button({ }, 5, function(t) awful.tag.viewprev(t.screen) end)
)

local widget_template = {
  {
    {
      id     = 'text_role',
      widget = wibox.widget.textbox,
    },
    id     = 'text_margin_role',
    left   = beautiful.big_gap,
    right  = beautiful.big_gap,
    widget = wibox.container.margin
  },
  id     = 'background_role',
  widget = wibox.container.background,
  create_callback = function(self, tag, index, taglist)
    -- Add support for hover colors
    local bg_empty = table.concat{gears.color(beautiful.taglist_bg_empty):get_rgba()}
    local bg_occupied = table.concat{gears.color(beautiful.taglist_bg_occupied):get_rgba()}
    local bg_hover = table.concat{gears.color(beautiful.taglist_bg_hover):get_rgba()}
    self:connect_signal('mouse::enter', function()
      local bg = table.concat{self.bg:get_rgba()}
      if  bg == bg_empty or bg == bg_occupied then
        self.bg = beautiful.taglist_bg_hover
      end
    end)
    self:connect_signal('mouse::leave', function()
      if table.concat{self.bg:get_rgba()} == bg_hover then
        self.bg = #tag:clients() == 0 and beautiful.taglist_bg_empty or beautiful.taglist_bg_occupied
      end
    end)

    -- modify the shape of the last tag
    if index == #taglist then
      self:get_children_by_id('text_margin_role')[1]:set_right(beautiful.med_gap)
      self:connect_signal("widget::redraw_needed", function()
        self:set_shape(utils.shape.rightangled.right_mirrored)
      end)
    end
  end,
}

-- Systray (and typed sequence)
-------------------------------------------------------------------------------
local systray_visible = false -- visibilty can be toggled with keybinding
local systray_sequence = wibox.widget{
  {
    {
      {
        {
          {
            id        = "text_role",
            ellipsize = "start",
            widget    = wibox.widget.textbox,
          },
          {
            wibox.widget.systray,
            id      = "image_role",
            visible = systray_visible,
            widget  = wibox.container.background,
          },
          layout = wibox.layout.stack
        },
        top        = beautiful.small_gap,
        bottom     = beautiful.small_gap,
        left       = beautiful.med_gap,
        right      = beautiful.med_gap,
        draw_empty = false,
        widget     = wibox.container.margin
      },
      bg     = beautiful.bg_focus,
      widget = wibox.container.background,
    },
    width  = beautiful.playback_width, -- symmetric max width with playback
    widget = wibox.container.constraint
  },
  right  = beautiful.pgram_slope,
  widget = wibox.container.margin
}

modalawesome.sequence:connect_signal("widget::redraw_needed", function()
  local sequency = systray_sequence:get_children_by_id("text_role")[1]
  local systray = systray_sequence:get_children_by_id("image_role")[1]
  local text = gears.string.xml_escape(modalawesome.sequence.text or "")

  systray.visible = systray_visible and text == ""
  sequency:set_markup(beautiful.widget_markup:format(beautiful.fg_normal, text))
  systray_sequence:emit_signal("widget::layout_changed")
end)

screen.connect_signal("request::desktop_decoration", function(s)
  local output_name = s.output and s.output.name
  local restore = output_name and awful.permissions.saved_tags[output_name]
  if restore then
    awful.permissions.saved_tags[output_name] = nil
    -- Pass 1: recreate tags and build per-client tag lists
    local client_tags = {}
    for _, td in ipairs(restore) do
      local t = awful.tag.add(td.name, {
        screen = s,
        layout = td.layout,
        master_width_factor = td.master_width_factor,
        master_count = td.master_count,
        gap = td.gap,
        selected = td.selected,
      })
      for _, c in ipairs(td.clients) do
        if c.valid then
          if not client_tags[c] then
            client_tags[c] = {}
          end
          table.insert(client_tags[c], t)
        end
      end
    end
    -- Pass 2: move clients and assign full tag lists
    for c, tags in pairs(client_tags) do
      c:move_to_screen(s)
      c:tags(tags)
    end
  else
    -- Taglist
    local ultrawide, highres = s.geometry.width / s.geometry.height > 2, s.geometry.height >= 1440
    for index, tag in ipairs(tags) do
      awful.tag.add(tag, {
        layout   = awful.layout.layouts[ultrawide and 1 or 2],
        gap      = highres and beautiful.useless_gap or 0,
        screen   = s,
        selected = index == 1,
      })
    end
  end

  -- Create an imagebox widget which will contain an icon indicating which layout we're using.
  -- We need one layoutbox per screen.
  s.mylayoutbox = awful.widget.layoutbox(s)
  s.mylayoutbox:buttons(gears.table.join(
    awful.button({ }, 1, function() awful.layout.inc( 1) end),
    awful.button({ }, 3, function() awful.layout.inc(-1) end),
    awful.button({ }, 4, function() awful.layout.inc( 1) end),
    awful.button({ }, 5, function() awful.layout.inc(-1) end)
  ))
  -- Create a taglist widget
  s.mytaglist = awful.widget.taglist{
    screen = s,
    filter = awful.widget.taglist.filter.all,
    style  = {
      shape = utils.shape.parallelogram.left
    },
    layout = {
      spacing = beautiful.negative_gap,
      layout  = wibox.layout.fixed.horizontal
    },
    widget_template = widget_template,
    buttons = taglist_buttons
  }

-- Wibar
-------------------------------------------------------------------------------
  -- Create the wibar
  s.mywibox = awful.wibar({position = "top", screen = s, height = beautiful.wibar_height})
  --global titlebar title container
  s.title_container = wibox.container.margin()
  -- global titlebar buttons contianer
  s.buttonsbox_container = wibox.container.margin()

  -- add widgets to the wibar
  s.mywibox:setup {
    { -- Left widgets
      mylauncher,
      s.mytaglist,
      wibox.container.margin(playback.create_widget(), beautiful.pgram_slope),
      spacing = beautiful.negative_gap,
      layout = wibox.layout.fixed.horizontal,
    },
    { -- Middle widgets
      s.title_container,
      layout = wibox.layout.align.horizontal,
    },
    { -- Right widgets

      -- systray + typed sequence
      systray_sequence,

      -- Internet Widget
      utils.widget.compose{
        {
          net_widget.text,
          color = beautiful.fg_normal,
          shape = utils.shape.rightangled.left_mirrored
        },
        {
          net_widget.image,
          color = beautiful.bg_focus,
          shape = utils.shape.parallelogram.right,
          margin = beautiful.gap,
        }
      },

      -- Audio Volume
      utils.widget.compose{
        {
          volume.text,
          color = beautiful.fg_normal,
          shape = utils.shape.parallelogram.right
        },
        {
          volume.image,
          color = beautiful.bg_focus,
          shape = utils.shape.parallelogram.right,
          margin = beautiful.gap,
        }
      },

      -- Battery Indicator
      utils.widget.compose{
        {
          battery.text,
          color = beautiful.fg_normal,
          shape = utils.shape.parallelogram.right
        },
        {
          battery.image,
          color = beautiful.bg_focus,
          shape = utils.shape.parallelogram.right,
          margin = beautiful.gap,
        }
      },

      -- Clock / Layout / Global Titlebar Buttons
      utils.widget.compose{
        {
          mytextclock,
          color = beautiful.fg_normal,
          shape = utils.shape.parallelogram.right
        },
        {
          {
            s.mylayoutbox,
            s.buttonsbox_container,
            spacing = beautiful.small_gap,
            layout = wibox.layout.fixed.horizontal
          },
          color = beautiful.bg_focus,
          shape = utils.shape.rightangled.right,
          margin = beautiful.gap,
        }
      },

      spacing = beautiful.negative_gap,
      fill_space = true,
      layout = wibox.layout.fixed.horizontal,
    },
    expand = "none",
    layout = wibox.layout.align.horizontal,
  }
end)

-- }}}
-------------------------------------------------------------------------------
-- {{{ Bindings
-------------------------------------------------------------------------------

client.connect_signal("request::default_mousebindings", function()
    awful.mouse.append_client_mousebindings({
        awful.button({ }, 1, function (c)
            c:activate { context = "mouse_click" }
        end),
        awful.button({ modkey }, 1, function (c)
            c:activate { context = "mouse_click", action = "mouse_move"  }
        end),
        awful.button({ modkey }, 3, function (c)
            c:activate { context = "mouse_click", action = "mouse_resize"}
        end),
    })
end)

-- Initialize modalawesome & customize modes
-------------------------------------------------------------------------------
local modes = require("modalawesome.modes")

local keybindings = {
  -- Media keys
  {{}, "XF86AudioLowerVolume", volume.lower},
  {{}, "XF86AudioRaiseVolume", volume.raise},
  {{}, "XF86AudioMute", volume.toggle},
  {{}, "XF86AudioMicMute", function() awful.spawn("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", false) end},
  {{}, "XF86MonBrightnessDown", function() awful.spawn("brightnessctl -e set 10%-", false) end},
  {{}, "XF86MonBrightnessUp", function() awful.spawn("brightnessctl -e set +10%", false) end},
  {{}, "XF86Tools", function() awful.spawn(editor_cmd .. awesome.conffile) end},
  {{}, "XF86Display", function()
      local s = awful.screen.focused()
      s.scale = s.scale % 2 + 1/3
      s._cid = naughty.notify({
        title = "Fractional Scaling",
        text = ("Now using a scale factor of <b>%.3f</b>."):format(s.scale),
        icon = menubar.utils.lookup_icon("display"),
        replaces_id = s._cid,
      }).id
  end},
}

modes.tag = gears.table.join(
  {
    {
      description = "show all clients on all screens",
      pattern = {'s', 's'},
      handler = function() clientmenu{focusable = true} end
    },
    {
      description = "show all clients on current tag",
      pattern = {'s', 't'},
      handler = function() clientmenu({focusable = true}, true) end
    },
    {
      description = "hide all visible clients until keypress",
      pattern = {'d'},
      handler = function(mode)
        local tags_ = awful.screen.focused().selected_tags
        local grabber

        awful.tag.viewnone(awful.screen.focused())
        mode.grabber:stop()

        grabber = awful.keygrabber{
          autostart = true,
          keypressed_callback = function()
            awful.tag.viewmore(tags_)
            grabber:stop()
            mode.grabber:start()
          end
        }
      end,
    },
    {
      description = "focus client by index",
      pattern = {'%d*', '[,.]'},
      handler = function(_, count, direction)
        count = count == '' and 1 or tonumber(count)

        if direction == '.' then
          awful.client.focus.byidx(count)
        else
          awful.client.focus.byidx(-count)
        end
      end
    },
    {
      description = "set focused screen as primary",
      pattern = {'o'},
      handler = function()
        screen.primary = awful.screen.focused()
      end
    },
  },
  modes.tag
)

modes.launcher = gears.table.join(
  {
    {
      description = "lower volume",
      pattern = { "F1" },
      handler = keybindings[2][3]
    },
    {
      description = "raise volume",
      pattern = { "F2" },
      handler = keybindings[2][3]
    },
    {
      description = "toggle volume",
      pattern = { "F3" },
      handler = keybindings[3][3]
    },
    {
      description = "toggle mic",
      pattern = { "F4" },
      handler = keybindings[4][3]
    },
    {
      description = "decrease backlight",
      pattern = { "F5" },
      handler = keybindings[5][3]
    },
    {
      description = "increase backlight",
      pattern = { "F6" },
      handler = keybindings[6][3]
    },
    {
      description = "cycle fractional scaling",
      pattern = { "F7" },
      handler = keybindings[7][3]
    },
    {
      description = "launch ranger",
      pattern = {'f'},
      handler = function() awful.spawn(terminal.." -e ranger") end
    },
    {
      description = "take screenshot",
      pattern = {"%d*", "[cC]"},
      handler = function(mode, delay, trigger)
        mode.grabber:stop()
        local ss = awful.screenshot{
          frame_color     = beautiful.border_marked,
          directory       = ("%s/Pictures/Screenshots/"):format(os.getenv("HOME")),
          interactive     = trigger:match("%u"),
          screen          = awful.screen.focused()
        }

        gears.filesystem.make_directories(ss.directory)
        -- set after construction to avoid a pairs() ordering race with `directory`
        ss.auto_save_delay = delay == '' and 0 or tonumber(delay)

        if ss.auto_save_delay > 0 then
          local countdown = naughty.notification{
            title   = "Screenshot in:",
            message = tostring(ss.auto_save_delay) .. " seconds"
          }

          ss:connect_signal("timer::tick", function(_, remain)
            countdown.message = tostring(remain) .. " seconds"
          end)

          ss:connect_signal("timer::timeout", function()
            if countdown then countdown:destroy() end
          end)
        end

        local function finalize(self)
          mode.grabber:start()
          naughty.notification{
            title     = self.file_name,
            message   = "Screenshot saved",
            icon      = self.surface,
            icon_size = 128,
          }
        end

        if ss.auto_save_delay > 0 or ss.interactive then
          ss:connect_signal("file::saved", finalize)
        else
          finalize(ss)
        end
      end
    },
    {
      description = "launch browser",
      pattern = {'b'},
      handler = function() awful.spawn(browser) end
    },
    {
      description = "launch keepassxc",
      pattern = {'k'},
      handler = function() awful.spawn.raise_or_spawn("keepassxc") end
    },
    {
      description = "lock screen",
      pattern = {'l'},
      handler = function() awesome.lock() end
    },
    {
      description = "turn displays off",
      pattern = { "o" },
      handler = function(mode)
        mode.grabber:stop()
        awful.keygrabber{
          autostart = true,
          keyreleased_callback = function(self)
            self:stop()
            mode.grabber:start()
            awesome.dpms_off()
          end
        }
      end
    },
    {
      description = "launch scratch terminal",
      pattern = {'T'},
      handler = function(mode)
        awful.spawn.single_instance(
          terminal .. " --title scratch -o 'window.dimensions = { columns = 80, lines = 20 }'",
          { floating = true, placement = awful.placement.centered },
          nil,
          nil,
          function(c)
            mode.stop()
            c:connect_signal("unfocus", function()
              c:kill()
            end)
          end)
      end
    },
    {
      description = "launch ncmpcpp",
      pattern = {'n'},
      handler = function()
        local host = os.getenv("MPD_HOST") or "localhost"
        local port = os.getenv("MPD_PORT") or 6600

        awful.spawn.raise_or_spawn(
          terminal .. " --title ncmpcpp -e ncmpcpp --host " .. host .. " --port " .. port
        )
      end
    },
    {
      description = "toggle mpd playback",
      pattern = {'p'},
      handler = function() playback.mpd.toggle() end
    },
    {
      description = "lua execute prompt",
      pattern = {'x'},
      handler = function()
        run_shell.launch{
          prompt = 'Lua: ',
          exe_callback = awful.util.eval,
          history_path = awful.util.get_cache_dir() .. "/history_eval"
        }
      end,
    },
    {
      description = "run prompt",
      pattern = {'s'},
      handler = function()
        run_shell.launch{
          prompt = 'Run: ',
          completion_callback = awful.completion.shell,
          history_path = awful.util.get_cache_dir() .. "/history",
          exe_callback = function(cmd)
            awful.spawn.easy_async_with_shell(cmd, function(stdout, stderr, _, code)
              if code ~= 0 then
                naughty.notify({ preset = naughty.config.presets.critical,
                  timeout = naughty.config.defaults.timeout,
                  text = stderr ~= "" and stderr:gsub("%s$", "") or
                    "Command terminated with exit code " .. code .. "!"})
              elseif stdout ~= "" then
                naughty.notify({ text = stdout:gsub("%s$", "")})
              end
            end)
          end
        }
      end
    },
    {
      description = "toggle systray",
      pattern = {'e'},
      handler = function()
        systray_visible = not systray_visible
        systray_sequence:get_children_by_id("image_role")[1].visible = systray_visible
      end
    },
    {
      description = "toggle dedicated GPU",
      pattern = {'g'},
      handler = function()
        local vars, uses_dedicated

        if gears.filesystem.is_dir("/sys/module/nvidia") then
          vars = {
            -- variables copied from prime-run utility
            __NV_PRIME_RENDER_OFFLOAD = "1",
            __VK_LAYER_NV_optimus = "NVIDIA_only",
            __GLX_VENDOR_LIBRARY_NAME = "nvidia"
          }
        else
          vars = {DRI_PRIME = "1"}
        end

        for var, val in pairs(vars) do
          if uses_dedicated == nil then
            uses_dedicated = glib.getenv(var) == val
          end
          if uses_dedicated then
            glib.unsetenv(var)
          else
            glib.setenv(var, val, true)
          end
        end

        modes.launcher._cid = naughty.notify({
          title = "Switching GPU",
          text = ("Now using <b>%s</b> GPU."):format(uses_dedicated and "integrated" or "dedicated"),
          icon = menubar.utils.lookup_icon("GPU_Viewer"),
          replaces_id = modes.launcher._cid,
        }).id
      end
    },
    {
      description = "execute duckduckgo search",
      pattern = {'d'},
      handler = function(mode)
        run_shell.launch{
          prompt = 'DDG: ',
          exe_callback = function(command)
            local search = " https://duckduckgo.com/?q=" .. command:gsub('%s', '+')
            awful.spawn.easy_async(browser .. search, function()
              local find_browser = function(c) return awful.rules.match(c, {class = browser, urgent = true}) end
              local browser_instance = awful.client.iterate(find_browser)()
              browser_instance:jump_to()
              mode.stop()
            end)
          end,
        }
      end
    },
    {
      description = "show the menubar",
      pattern = {'m'},
      handler = function()
        local sgeo = awful.screen.focused().geometry
        menubar.show_categories = false
        menubar.geometry.height = beautiful.wibar_height
        menubar.geometry.y = sgeo.y + sgeo.height - menubar.geometry.height - 2 * beautiful.menubar_border_width
        menubar.show()
      end
    },
  },
  modes.launcher
)

modalawesome.init{
  modkey      = modkey,
  modes       = modes,
  keybindings = keybindings,
}

-- }}}
-------------------------------------------------------------------------------
-- {{{ Rules & Filters
-------------------------------------------------------------------------------

-- keyboard layout
awful.input.xkb_layout = "eu"

-- Rules to apply to new clients .
ruled.client.connect_signal("request::rules", function()
  -- All clients will match this rule.
  ruled.client.append_rule{
    rule = { },
    properties = {
      border_color = beautiful.border_normal,
      focus = awful.client.focus.filter,
      raise = true,
      screen = awful.screen.preferred,
      placement = awful.placement.no_overlap+awful.placement.no_offscreen,
      size_hints_honor = false,
    }
  }

  -- Browser & keepassxc always on tag 1
  ruled.client.append_rule{
    rule_any = { class = { browser, "KeePassXC" }},
    except_any = { name = { "Unlock Database - KeePassXC", "Auto-Type - KeePassXC" }},
    properties = { tag = tags[1] }
  }

  -- Spawn keepassxc prompts on tags were they were called (which they don't do by default)
  ruled.client.append_rule{
    rule_any = { name = { "Unlock Database - KeePassXC", "Auto-Type - KeePassXC" }},
    properties = { tag = function() return awful.screen.focused().selected_tag end }
  }

  -- dirty hack to preven Ctrl-q from closing firefox
  ruled.client.append_rule{
    rule = { class = "firefox" },
    properties = { keys = awful.key({ "Control" }, "q", function() end) }
  }

  -- Make dragon sticky for easy drag and drop in ranger
  ruled.client.append_rule{
    rule = { class = "dragon-drop" },
    properties = { ontop = true, sticky = true }
  }

  -- askpass has wrong height on multi-screen setups somehow
  ruled.client.append_rule{
    rule = { class = "Git-gui--askpass" },
    properties = { height = 200 }
  }

  -- some applications like password prompt for keepassxc autotype should be floating and centered
  ruled.client.append_rule{
    rule_any = { name = { "Unlock Database - KeePassXC", "Auto-Type - KeePassXC" }, class = { "Git-gui--askpass" }},
    properties = { floating = true, placement = awful.placement.centered }
  }

  -- always put ncmpcpp on last tag
  ruled.client.append_rule{
    rule = { name = "^ncmpcpp$" },
    properties = { tag = tags[#tags] }
  }

  -- display keyboard (and mouse) status nicely
  ruled.client.append_rule{
    rule = { class = "Key-mon" },
    properties = { placement = awful.placement.bottom, sticky = true, floating = true, focusable = false }
  }

  -- subtitle overlay for any window
  ruled.client.append_rule{
    id = "subtitle-overlay",
    rule = { name = "Penguin Subtitle Player" },
    properties = {
      placement = awful.placement.bottom, floating = true, focusable = false, ontop = true, maximized_horizontal = true
    },
    callback = function(c)
      awful.titlebar.hide(c, "bottom")
    end
  }

  -- honor size hints of mpv video player
  ruled.client.append_rule{
    rule = { class = "mpv" },
    properties = { size_hints_honor = true }
  }

  ruled.client.append_rule{
    rule = { class = browser },
    callback = function(c)
      -- quickfix for screen blanking inhibition (https://github.com/qutebrowser/qutebrowser/issues/5504)
      c:connect_signal("property::fullscreen", function()
        awesome.idle_inhibit = c.fullscreen
      end)
    end
  }

  -- make yomichad under wayland make behave like a popup under X11
  ruled.client.append_rule{
    rule = {class = "yomichad"},
    properties = {placement = awful.placement.centered},
    callback = function(c)
      awful.titlebar.hide(c, "bottom")
      c:connect_signal("unfocus", function() c:kill() end)
    end
  }

  -- conky uses the native Wayland (wlr-layer-shell) backend, so it arrives as a
  -- layer_surface, not a client -- hence a ruled.client rule never matched it.
  -- Position/anchor/layer are client-driven (read-only here), so placement lives
  -- in conky's own config; this rule just keeps it out of keyboard focus and
  -- re-triggers conky's placement when the screen layout changes.
  ruled.layer_surface.append_rule{
    rule = { namespace = "conky_namespace" },
    callback = function()
      if not awful.rules.conky_signals_connected then
        local function conky_restart()
          awful.spawn("killall -SIGUSR1 conky", false)
        end

        -- restart conky when a screen is removed or its geometry changes, or when awesome restarts
        screen.connect_signal("property::geometry", conky_restart)
        screen.connect_signal("property::scale", conky_restart)
        screen.connect_signal("removed", conky_restart)
        awesome.connect_signal("exit", conky_restart)

        awful.rules.conky_signals_connected = true
      end
    end
  }

  -- super ugly hack to hide menubar in qpdfview which is not possible (yet)
  -- through its configuration options (see https://answers.launchpad.net/qpdfview/+question/681572)
  ruled.client.append_rule{
    rule = { class = "qpdfview" },
    callback = function(c)
        if not c.transient_for then
          local function hide_menu_bar()
            -- we need to do wait until the end of the next main loop because
            -- the actual SetInputFocus request is only send to the X11 server at
            -- the end of the current main loop iteration (thanks psychon for
            -- figuring this out)
            utils.timer.next_main_loop(function()
              local kb = awful.keygrabber.current_instance
              if kb then kb:stop() end
              -- execute qpdfview keybinding which hides menu bar
              awful.key.execute({"Control"}, "m")
              if kb then kb:start() end
            end)
            c:disconnect_signal("focus", hide_menu_bar)
          end
          c:connect_signal("focus", hide_menu_bar)
        end
    end
  }
end)

-- notification rules
ruled.notification.connect_signal('request::rules', function()
    -- All notifications will match this rule.
    ruled.notification.append_rule {
        rule       = { },
        properties = {
            screen           = awful.screen.preferred,
            implicit_timeout = 5,
        }
    }
end)

-- filter for qpdfview to prevent focus stealing after compiling latex documents
awful.permissions.add_activate_filter(function(c)
  if c.class == "qpdfview" then
    return false
  end
end, "ewmh")

-- dim displays after 10 minutes
awesome.set_idle_timeout("dim", 600, function()
  awesome.dpms_off()
end)

-- lock after 60 minutes
awesome.set_idle_timeout("lock", 3600, function()
  awesome.lock()
end)

-- lock on suspend
awesome.connect_signal("logind::prepare_sleep", function(going_to_sleep)
  if going_to_sleep then
    awesome.lock()
  end
end)

-- }}}
-------------------------------------------------------------------------------
-- {{{ Signals
-------------------------------------------------------------------------------

-- Signal function to execute when a new client appears.
client.connect_signal("manage", function(c)
  if awesome.startup and
    not c.size_hints.user_position
    and not c.size_hints.program_position then
    -- Prevent clients from being unreachable after screen count changes.
    awful.placement.no_offscreen(c)
  else
    -- Set the windows at the slave,
    -- i.e. put it at the end of others instead of setting it master.
    awful.client.setslave(c)
  end
end)

-- Add a titlebar if titlebars_enabled is set to true in the rules.
client.connect_signal("request::titlebars", function(c)
  -- buttons for the titlebar
  local buttons = gears.table.join(
    awful.button({ }, 1, function()
      c:emit_signal("request::activate", "titlebar", {raise = true})
      awful.mouse.client.move(c)
    end),
    awful.button({ }, 3, function()
      c:emit_signal("request::activate", "titlebar", {raise = true})
      awful.mouse.client.resize(c)
    end)
  )

  awful.titlebar(c, {size = beautiful.titlebar_height, position = "bottom"}):setup {
    nil,
    nil,
    {
      awful.titlebar.widget.floatingbutton(c),
      left = beautiful.gap,
      right = beautiful.gap + beautiful.small_gap,
      top = beautiful.gap,
      bottom = beautiful.gap,
      widget = wibox.container.margin
    },
    buttons = buttons,
    layout = wibox.layout.align.horizontal
  }
end)

-- Enable sloppy focus, so that focus follows mouse.
client.connect_signal("mouse::enter", function(c)
    c:emit_signal("request::activate", "mouse_enter", {raise = false})
end)

-- smart border
-------------------------------------------------------------------------------
local function update_borders(s, t)
  local max = awful.layout.get(s).name == "max"
  local only_one = #s.tiled_clients == 1 -- use tiled_clients so that other floating windows don't affect the count
  local nogap = (t.gap == 0 or (only_one and not t.gap_single_client)) and t.layout ~= awful.layout.layouts[1]

  -- but iterate over clients instead of tiled_clients as tiled_clients doesn't include maximized windows
  for _, c in pairs(s.clients) do
    if (max or only_one) and nogap and not c.floating or c.maximized or not c.focusable then
      c.border_width = 0
    else
      c.border_width = beautiful.border_width
    end
  end
end

local function update_borders_by_client(c)
  if c.screen and c.screen.selected_tag then
    update_borders(c.screen, c.screen.selected_tag)
  end
end

local function update_borders_by_tag(t)
  if t.screen then
    update_borders(t.screen, t)
  end
end

-- this is definitely not optimal, but as good as it gets (https://github.com/awesomeWM/awesome/issues/2518)
for _, signal in pairs({"%sfloating", "%sfullscreen", "%smaximized_vertical", "%smaximized_horizontal", "%smaximized",
  "%sminimized", "%shidden", "manage", "unmanage"}) do
  client.connect_signal(string.format(signal, "property::"), update_borders_by_client)
end

for _, signal in pairs({"%sselected", "%sactivated", "tagged"}) do
  tag.connect_signal(string.format(signal, "property::"), update_borders_by_tag)
end

client.connect_signal("property::screen", function(c, old_screen)
  update_borders_by_client(c)
  if old_screen and old_screen.selected_tag then
    update_borders(old_screen, old_screen.selected_tag)
  end
end)

client.connect_signal("focus", function(c)
  c.border_color = beautiful.border_focus
end)
client.connect_signal("unfocus", function(c)
  c.border_color = beautiful.border_normal
end)

-- global titlebar
-------------------------------------------------------------------------------
local function get_title(c)
  local class = c.class or "client"
  if gears.string.startswith(class, "org.") then
    return select(-1, unpack(gears.string.split(class, ".")))
  end
  return gears.string.split(class, ".")[1]
end

local function title_create(c)
  return wibox.widget {
    markup = "<b>" .. get_title(c) .. "</b>",
    align = "center",
    widget = wibox.widget.textbox,
  }
end

local function title_insert(c)
  if not c.title then
    c.title = title_create(c)
  end
  if c.screen.title_container then
    c.screen.title_container.widget = c.title
    c.title_container = c.screen.title_container
  end
end

local function title_update(c)
  if c.title then
    c.title:set_markup("<b>" .. get_title(c) .. "</b>")
  end
end

local function title_remove(c)
  -- delay unsetting of titlebar text to remove flickering on change
  gears.timer.delayed_call(function(title, container)
    if title and container and container.widget == title then
      container.widget = nil
    end
  end, c.title, c.title_container)
end

client.connect_signal("property::name", title_update)
client.connect_signal("focus", title_insert)
client.connect_signal("unfocus", title_remove)

-- Update Titlbar Buttons in Wibar on focus / unfocus
--------------------------------------------------------------------------------
local function buttons_create(c)
  return wibox.widget {
    wibox.container.margin(awful.titlebar.widget.maximizedbutton(c), beautiful.small_gap, beautiful.small_gap),
    wibox.container.margin(awful.titlebar.widget.ontopbutton(c), beautiful.small_gap, beautiful.small_gap),
    wibox.container.margin(awful.titlebar.widget.stickybutton(c), beautiful.small_gap, beautiful.small_gap),
    layout = wibox.layout.fixed.horizontal
  }
end

local function buttons_insert(c)
  if not c.buttonsbox then
    c.buttonsbox = buttons_create(c)
  end
  if c.screen.buttonsbox_container then
    c.screen.buttonsbox_container.widget = c.buttonsbox
    c.container = c.screen.buttonsbox_container
  end
end

local function buttons_remove(c)
  -- delay removal for smoother transitions
  gears.timer.delayed_call(gears.timer.delayed_call, function(buttonsbox, container)
    if buttonsbox and container and container.widget == buttonsbox then
      container.widget = nil
    end
  end, c.buttonsbox, c.container)
end

client.connect_signal("focus", buttons_insert)
client.connect_signal("unfocus", buttons_remove)

-- turn titlebar on when client is floating
-------------------------------------------------------------------------------
client.connect_signal("property::floating", function(c)
  if c.floating and not (c.maximized or c.requests_no_titlebar) then
    awful.titlebar.show(c, "bottom")
  else
    awful.titlebar.hide(c, "bottom")
  end
end)

-- }}}

-- vim: foldmethod=marker

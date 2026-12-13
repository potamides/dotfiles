<a href="#readme">
  <img alt="🍙 Dotfiles" width="100%" src="https://user-images.githubusercontent.com/53401822/162452560-4addbc36-c894-47b0-8479-c99e7fb5818c.svg"/>
</a>

---

This repository contains my personal
[dotfiles](https://wiki.archlinux.org/title/Dotfiles) for most of the programs
I use on a daily basis. Primarily, this allows me to organize my
[rice](https://thatnixguy.github.io/posts/ricing) and to easily set up the
computing experience I enjoy on any machine I come across. However, it also
allows me to share my preferences with others. I think there are some
interesting things here worth discovering, and that's why I take the time to
write (or at least try to write) sufficient comments and documentation.

My principles are to find a satisfactory balance between functionality and
design while keeping an eye on resource consumption. I prefer keyboard-focused
control over everything else and place a high value on visual consistency
(preferably by using the [gruvbox](https://github.com/morhetz/gruvbox) color
scheme). I use [Arch Linux](https://archlinux.org) as my daily driver, but
there shouldn't be much here requiring this specific distribution, so using my
configurations on other distros or, in the worst case, porting them shouldn't be
too hard. I prefer a slightly retro design, but I don't shy away from
occasionally using Unicode symbols and [Nerd Font](https://www.nerdfonts.com)
glyphs in my terminal applications. However, since I sometimes only work with
the [Linux console](https://wiki.archlinux.org/title/Linux_console), I always
make sure to fall back to settings that look good in [VGA text
mode](https://en.wikipedia.org/wiki/VGA_text_mode) with [code page
437](https://en.wikipedia.org/wiki/Code_page_437), if that should be the case.

<details><summary>Past Discussions</summary>

  * [Vi-like keybindings for awesome](https://www.reddit.com/r/awesomewm/comments/i4pj35/vilike_keybindings_for_awesome_with_motions_and) (6. Aug. 2020)
  * [Streets of Gruvbox](https://www.reddit.com/r/unixporn/comments/i60b10/awesome_streets_of_gruvbox) (8. Aug. 2020)
  * [Confload: Create dotfiles-manageable weechat configs with password manager integration](https://www.reddit.com/r/unixporn/comments/l1unqe/oc_confload_create_dotfilesmanageable_weechat) (21. Jan. 2021)
  * [Snipcomp.lua: LuaSnip companion plugin for omni completion](https://www.reddit.com/r/neovim/comments/rddugs/snipcomplua_luasnip_companion_plugin_for_omni) (10. Dec. 2021)
</details>

<a href="https://user-images.githubusercontent.com/53401822/162453427-35cd1699-0b5b-49b6-9023-783bbeea0ebf.png">
  <img alt="CRT Monitor with rice" width="100%" src="https://user-images.githubusercontent.com/53401822/162453210-a2e00d8d-9f14-4ffa-a511-fbc99f99aecb.svg"/>
</a>

## Installation
> [!CAUTION]
>My dotfiles are heavily customized to my own needs. I, therefore, advise
>everyone not to use this repository blindly. Instead, I recommend that you
>treat this project solely as a source of inspiration, or at least thoroughly
>check each relevant component before using it to avoid unexpected
>complications.

If you just want to hack at your own leisure, this repository and its
submodules can be cloned with the following command:
```sh
git clone --recurse-submodules https://github.com/potamides/dotfiles
```
For actual use, I recommend the installation as a bare Git repository. This
makes it possible to manage dotfiles with git only in an uncomplicated and
effective way without having to rely on additional external tools[^1]. For this
use case, I provide a [script](.local/bin/install-dotfiles) that installs a
bare git repository to `$HOME/.dotfiles` and updates configuration files in
`$HOME` with the contents of this project (conflicting files are moved to
`$HOME/dotfiles.backup`). For convenience the script can be executed as
follows:
```sh
bash <(curl -LfsS https://github.com/potamides/dotfiles/raw/master/.local/bin/install-dotfiles)
```
With a simple alias (already included in [bashrc](.bashrc)) this dotfiles
project can then be managed like any other git repository:
```sh
alias dotfiles='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
```
This repository also contains a [script](.local/bin/install-packages) which can
be used to install all required packages. However, please note that it is
specific to [Arch Linux](https://www.archlinux.org). When this script is
sourced it defines the array variables `PKG` and `AUR`. You can then use
`pacman` and an [AUR
helper](https://wiki.archlinux.org/index.php/AUR_helpers) of your choice to
install everything:
```sh
source <(curl -LfsS https://github.com/potamides/dotfiles/raw/master/.local/bin/install-packages)
sudo pacman -S "${PKG[@]}" && yay -Sa "${AUR[@]}"
```

## Content
Configuration files and other information for the core components of this rice
are listed in the following table. Many programs do not differ significantly
from the default settings in terms of usage, which is why I simply refer to the
respective homepages for further information. For applications where I
developed a more individual workflow, I give additional instructions below.
| | Name | Files & Directories | Links |
|-| ---- | ------- | ----- |
| **Shell**                | bash        | [.config/readline](.config/readline), [.bashrc](.bashrc), [.bash\_profile](.bash_profile) | [Repository](https://git.savannah.gnu.org/cgit/bash.git), [Homepage](https://www.gnu.org/software/bash) |
| **Window Manager**       | SomeWM      | [.config/somewm](.config/somewm), [.winitrc](.winitrc) | [Repository](https://github.com/trip-zip/somewm), [Homepage](https://somewm.org) |
| **Editor**               | neovim      | [.config/nvim](.config/nvim) | [Repository](https://github.com/neovim/neovim), [Homepage](https://neovim.io) |
| **Terminal**             | alacritty   | [.config/alacritty](.config/alacritty) | [Repository](https://github.com/alacritty/alacritty), [Homepage](https://alacritty.org) |
| **Terminal Multiplexer** | tmux        | [.config/tmux](.config/tmux) | [Repository](https://github.com/tmux/tmux), [Homepage](https://tmux.github.io) |
| **Music Player**         | ncmpcpp     | [.config/ncmpcpp](.config/ncmpcpp) | [Repository](https://github.com/ncmpcpp/ncmpcpp), [Homepage](https://rybczak.net/ncmpcpp) |
| **System Monitor**       | conky       | [.config/conky](.config/conky) | [Repository](https://github.com/brndnmtthws/conky), [Homepage](https://github.com/brndnmtthws/conky/wiki) |
| **Mail Client**          | aerc        | [.local/bin/aerc](.local/bin/aerc), [.config/aerc](.config/aerc) | [Repository](https://git.sr.ht/~rjarry/aerc), [Homepage](https://aerc-mail.org) |
| **IRC Client**           | weechat     | [.config/weechat](.config/weechat) | [Repository](https://github.com/weechat/weechat), [Homepage](https://weechat.org) |
| **File Manager**         | ranger      | [.config/ranger](.config/ranger) | [Repository](https://github.com/ranger/ranger), [Homepage](https://ranger.github.io) |
| **Calculator** ;-)       | ptpython    | [.config/ptpython](.config/ptpython) | [Repository](https://github.com/prompt-toolkit/ptpython) |
| **Calendar**             | when        | [.config/when](.config/when) | [Repository](https://github.com/bcrowell/when), [Homepage](http://www.lightandmatter.com/when/when.html) |
| **Document Viewer**      | qpdfview    | [.config/qpdfview](.config/qpdfview) | [Repository](https://launchpad.net/qpdfview) |
| **Web Browser**          | qutebrowser | [.config/qutebrowser](.config/qutebrowser) | [Repository](https://github.com/qutebrowser/qutebrowser), [Homepage](https://qutebrowser.org) |

Apart from the applications mentioned in the table, this repository also
contains some additional [scripts](.local/bin) to automate or facilitate
various tasks. All scripts contain a header explaining how to use them.

### SomeWM
Instead of the standard
[awful.key](https://awesomewm.org/doc/api/libraries/awful.key.html)
keybindings, my awesome configuration uses
[modalawesome](https://github.com/potamides/modalawesome) to create vi-like
keybindings with motions, counts and multiple modes. To understand how to
control my SomeWM configuration, I recommend to check it out beforehand.

Additionally, if an [mpd](https://www.musicpd.org) server is running on
`$MPD_HOST:$MPD_PORT`, song information is displayed in the status bar. Songs
are also played back via [mpv](https://mpv.io) by listening on
`$MPD_HOST:$MPD_STREAM_PORT`. In my case, my audio files are located on a
remote server where I connect via WireGuard, but I've kept the SSH tunnel
configuration (via a [systemd user
service](.config/systemd/user/mpd-tunnel.service)) I used previously for easy
testing.
```sh
systemctl --user enable --now mpd-tunnel
```

Since the [awesome window manager](https://awesomewm.org) was my daily driver
for a long time, I am still accustomed to how things worked under
[X11](https://en.wikipedia.org/wiki/X_Window_System) and miss having a
dedicated [.xinitrc](https://wiki.archlinux.org/title/Xinit#xinitrc) to launch
programs with the window manager. To simplify my
[Wayland](https://wayland.freedesktop.org) journey, I therefore configured
SomeWM to launch [.winitrc](.winitrc) instead.

### Conky
My conky configuration merges with my background image, so the position and
size must be set precisely. Since I often use multiple screens with different
resolutions throughout the day, I need to be able to scale conky's dimensions
accordingly. Unfortunately, I am not aware of any built-in feature that could
solve this problem. For this reason I wrote the conky plugin
[scaling.lua](.config/conky/scaling.lua). It introduces new configuration
options through a new table `conky.sizes`, which can be used to specify
different sizes for arbitrary screen resolutions. For unspecified screen
resolutions, the plugin tries to calculate the best scaling automatically.

### Neovim
For my Neovim configuration, I made heavy use of the new features introduced
with [Neovim 0.5+](https://neovim.io/news/2021/07) and wrote it entirely in
[Lua](https://neovim.io/doc/user/luaref). All required plugins and external
files should be downloaded and installed automatically on the first launch,
eliminating the need for further setup steps. I tried to keep the main
configuration file, [init.lua](.config/nvim/init.lua), mostly language
agnostic. Therefore, I refactored language-specific and buffer-local code into
[ftplugins and lsp servers](.config/nvim/after). Similarly, I moved a lot of
functionality into standalone [libraries](.config/nvim/lua). Some examples
include [statusline.lua](.config/nvim/lua/statusline.lua), a custom statusline
based on [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim), and
[snipcomp.lua](.config/nvim/plugin/snipcomp.lua), a companion plugin for the
[LuaSnip](https://github.com/L3MON4D3/LuaSnip) snippet engine which provides a
snippet completion function for the built-in insert mode completion commands.
Consult `:h ins-completion` for details. There is also a Neovim [remote
wrapper](.config/nvim/bin/nvim) used, e.g., within embedded terminals to open
files in the parent instance and a custom [Lua interpreter](.local/bin/nlua)
that communicates with Neovim under the hood, making it possible to
interactively explore its stdlib (it also has other useful features like
automatic pretty-printing).

### Aerc
Aerc uses [dosini](https://vim.fandom.com/wiki/Dosini_files) as its
configuration language which has only limited support for branching statements.
Therefore, I wrote a [custom wrapper](.local/bin/aerc) that expands
[m4](https://www.gnu.org/software/m4) macros and environment variables inside
its config files, e.g., to set the colorscheme to something
[ANSI-compatible](https://en.wikipedia.org/wiki/ANSI_escape_code#3-bit_and_4-bit)
*only* when working on the Linux console. In addition, the wrapper parses
configured account names and looks up their credentials using the command line
tool distributed with the [KeePassXC](https://keepassxc.org) password manager.
The location of the password database and the keyfile can be controlled with
the `$KEEPASSXC_DATABASE` and `$KEEPASSXC_KEYFILE` environment variables. This
is more powerful than aerc's built-in password lookup, as it supports looking
up arbitrary information, such as the email addresses themselves which I want
to keep out of version control to protect myself from spambots.

My aerc config also contains a custom
[addressbook](.config/aerc/filters/addressbook.py) script that automatically
imports addresses when reading emails, and a [display
filter](.config/aerc/filters/arxiv.py) for filtering papers from the
[arXiv](https://arxiv.org) mailing lists according to my interests. Finally,
another script, [invite.py](.config/aerc/scripts/invite.py), can be used to
create and attach [calendar invitations](https://icalendar.org/) in a popover
dialog when composing emails.

### Weechat
Weechat keeps a lot of separate configuration files, which contain both default
options and options altered by the user. Also some of the files contain highly
sensitive information. Combined with the fact, that weechat doesn't support
standalone password managers to obtain secrets, this makes it hard to manage a
weechat config with a dotfiles repository.

That's why I wrote the script
[confload.py](.config/weechat/python/confload.py). It reads a configuration
file called [weechatrc](.config/weechat/weechatrc) located in the weechat home
directory. The file itself should be written in
[m4](https://www.gnu.org/software/m4) macro language and after processing
should contain valid weechat commands. The script also provides the special
macro `KEEPASS(<title>, <attr>)`, which can be used to obtain sensitive
information managed with KeePassXC. When this script is loaded for the first
time it prompts the user for the KeePassXC password and then loads the config
file. On subsequent launches of weechat this process can be manually invoked
with the command `/confload <passphrase>`. Again you can use the
`$KEEPASSXC_DATABASE` and `$KEEPASSXC_KEYFILE` environment variables for the
locations of KeePassXC files.

### Ptpython
I configured ptpython to embed itself into the default Python REPL. That way,
it can be started simply by executing the standard Python binary. This is
realized through the environment variable `$PYTHONSTARTUP`, which points to a
setup [script](.config/python/config.py) that is executed when Python is
launched in interactive mode.

## Miscellaneous
Besides the things mentioned above, this repository also contains configuration
files for a number of other programs. However, these are only optionally
required and perform specific tasks that are often not needed. Therefore, these
programs are not included in the package installation script and must be
installed manually. The corresponding packages and their functions are listed
below:
* For Kana, Kanji, and Hangul input, install
  [fcitx5-im](https://archlinux.org/groups/x86_64/fcitx5-im),
  [fcitx5-mozc](https://archlinux.org/packages/community/x86_64/fcitx5-mozc),
  and
  [fcitx5-hangul](https://archlinux.org/packages/community/x86_64/fcitx5-hangul).
* To enable automounting, install
  [udiskie](https://archlinux.org/packages/community/any/udiskie).
* To compile L<sup>A</sup>T<sub>E</sub>X with Neovim using qpdfview as the
  previewer, install [T<sub>E</sub>X
  Live](https://wiki.archlinux.org/title/TeX_Live). For inverse search set
  `nvim +%2 %1` as the source editor in qpdfview.
* Install [mythes](https://archlinux.org/packages/?sort=&q=mythes-) for
  thesaurus lookup and
  [languagetool-word2vec](https://aur.archlinux.org/packages/?K=languagetool-word2vec-)
  and/or
  [languagetool-ngrams](https://aur.archlinux.org/packages/?K=languagetool-ngrams-)
  to detect confusion errors with [LT<sub>E</sub>X+](https://github.com/ltex-plus/ltex-ls-plus)
  in Neovim.
* For Japanese pop-up dictionary search in qutebrowser install
  [jamdict](https://pypi.org/project/jamdict) and
  [jamdict-data](https://pypi.org/project/jamdict-data) (for further
  information see [yomichad](https://github.com/potamides/yomichad)).
* For agentic coding with open-weight models install [strata](https://aur.archlinux.org/packages/strata-terminal-bin) and/or
  [llama-cpp](https://archlinux.org/packages/extra/x86_64/llama-cpp) and one of
  its [backends](https://wiki.archlinux.org/title/Llama.cpp#Installation), the
  [pi](https://aur.archlinux.org/packages/pi) agent, and
  [bubblewrap](https://archlinux.org/packages/extra/x86_64/bubblewrap) for
  the sandboxed [pi-safe](.local/bin/pi-safe) wrapper. Then, enable the
  following user services as needed:
  ```sh
  systemctl --user enable --now llama-server.service
  systemctl --user enable --now strata-server.service
  ```

[^1]: [Ask HN: What do you use to manage dotfiles?](https://news.ycombinator.com/item?id=11070797)  
  [The best way to store your dotfiles: A bare Git repository](https://developer.atlassian.com/blog/2016/02/best-way-to-store-dotfiles-git-bare-repo)  
  [Manage Dotfiles With a Bare Git Repository](https://harfangk.github.io/2016/09/18/manage-dotfiles-with-a-git-bare-repository.html)  

[[ -z $DISPLAY && -z $WAYLAND_DISPLAY && -n ${XDG_VTNR:-} ]] || return 0

export XMODIFIERS='@im=fcitx'
export QT_IM_MODULE=fcitx

[[ $XDG_VTNR == 1 ]] || return 0

() {
  # On TTY1, i3 (X11) is the default. To switch at the next login, set
  # tty1_session=hyprland or tty1_session=niri in $ZDOTDIR/.zprofile.local.
  local tty1_session=i3
  if [[ -f $ZDOTDIR/.zprofile.local ]]; then
    source "$ZDOTDIR/.zprofile.local" || return 1
  fi

  local -a cmd
  case $tty1_session in
    i3) cmd=(startx) ;;
    hyprland)
      if [[ ! -r $XDG_CONFIG_HOME/hypr/hyprland.lua ]]; then
        print -u2 "Cannot read $XDG_CONFIG_HOME/hypr/hyprland.lua"
        return 1
      fi
      cmd=(start-hyprland)
      ;;
    niri) cmd=(niri-session -l) ;;
    *)
      print -u2 "Unknown tty1_session: $tty1_session"
      return 1
      ;;
  esac

  if ! ((${+commands[$cmd[1]]})); then
    print -u2 "Cannot start $tty1_session: $cmd[1] not found"
    return 1
  fi
  exec "${cmd[@]}"
}

#!/usr/bin/env bash

# Run as the logged-in user after `dotkoke install` to enable the user services
# for future Wayland sessions. Undo with
# `./misc/uninstall-systemd-user-units.sh` from the same checkout.

set -euo pipefail

if (($# != 0)); then
  printf 'Usage: %s\n' "$0" >&2
  exit 2
fi

config_dir=${XDG_CONFIG_HOME:-$HOME/.config}
unit_dir=$config_dir/systemd/user
target=dotfiles-graphical-session.target
target_file=$(realpath -e -- "$(dirname -- "${BASH_SOURCE[0]}")/$target")
for service in waybar.service swayidle.service mako.service swaybg.service; do
  if [[ ! -f $unit_dir/$service ]]; then
    printf 'Missing %s. Run dotkoke install first.\n' "$unit_dir/$service" >&2
    exit 1
  fi
done

exec 9< "$unit_dir"
flock 9

for link in "$unit_dir/$target" "$unit_dir/graphical-session.target.wants/$target"; do
  if [[ -e $link || -L $link ]] && [[ ! -L $link || ! $link -ef $target_file ]]; then
    printf 'Conflicting systemd unit at %s.\n' "$link" >&2
    exit 1
  fi
done

# Check the user manager before enable creates its link on disk.
systemctl --user show-environment > /dev/null
systemctl --user enable "$target_file"

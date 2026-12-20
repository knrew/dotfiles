#!/usr/bin/env bash

set -euo pipefail

if (($# != 0)); then
  printf 'Usage: %s\n' "$0" >&2
  exit 2
fi

config_dir=${XDG_CONFIG_HOME:-$HOME/.config}
unit_dir=$config_dir/systemd/user
target=dotfiles-graphical-session.target

if [[ ! -d $unit_dir ]]; then
  exit 0
fi

exec 9< "$unit_dir"
flock 9

target_file=$(realpath -e -- "$(dirname -- "${BASH_SOURCE[0]}")/$target")
unit_link=$unit_dir/$target
wanted_link=$unit_dir/graphical-session.target.wants/$target
if [[ (-L $unit_link && $unit_link -ef $target_file) || (-L $wanted_link && $wanted_link -ef $target_file) ]]; then
  state=$(systemctl --user show --property=ActiveState --value "$target")
  if [[ $state != inactive ]]; then
    systemctl --user stop "$target"
  fi
  systemctl --user disable "$target"
fi

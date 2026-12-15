#!/usr/bin/env bash

ui_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=theme.sh
source "${ui_dir}/theme.sh"
# shellcheck source=terminal.sh
source "${ui_dir}/terminal.sh"
# shellcheck source=screen.sh
source "${ui_dir}/screen.sh"
# shellcheck source=primitives.sh
source "${ui_dir}/primitives.sh"
# shellcheck source=input.sh
source "${ui_dir}/input.sh"
# shellcheck source=progress.sh
source "${ui_dir}/progress.sh"
# shellcheck source=table.sh
source "${ui_dir}/table.sh"
# shellcheck source=panel.sh
source "${ui_dir}/panel.sh"
# shellcheck source=menu.sh
source "${ui_dir}/menu.sh"
# shellcheck source=dialog.sh
source "${ui_dir}/dialog.sh"
# shellcheck source=tree.sh
source "${ui_dir}/tree.sh"
# shellcheck source=multiselect.sh
source "${ui_dir}/multiselect.sh"
# shellcheck source=stage.sh
source "${ui_dir}/stage.sh"
# shellcheck source=timeline.sh
source "${ui_dir}/timeline.sh"

unset ui_dir

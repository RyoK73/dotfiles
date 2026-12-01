#!/bin/bash

# Usage: apply-template.sh [<language>/<tool>] [destination] [--force]
#   no arguments : list available templates.
#   destination  : defaults to the current directory.
#   --force      : overwrite existing files instead of skipping them.

script_dir="$(cd "$(dirname "$0")" && pwd)"
templates_dir="$script_dir/../templates"

list_templates() {
	echo "Available templates:"
	local dir
	for dir in "$templates_dir"/*/*/; do
		[[ -d "$dir" ]] || continue
		echo "  ${dir#"$templates_dir"/}" | sed 's|/$||'
	done
}

force=false
args=()
for arg in "$@"; do
	case "$arg" in
	--force) force=true ;;
	-*)
		echo "Unknown option: $arg" >&2
		exit 1
		;;
	*) args+=("$arg") ;;
	esac
done

if [[ ${#args[@]} -eq 0 ]]; then
	list_templates
	exit 0
fi

template="${args[0]}"
destination="${args[1]:-.}"

if [[ ! "$template" =~ ^[A-Za-z0-9_-]+/[A-Za-z0-9_-]+$ ]]; then
	echo "Invalid template name: $template (expected <language>/<tool>)" >&2
	exit 1
fi

template_dir="$templates_dir/$template"
if [[ ! -d "$template_dir" ]]; then
	echo "Template not found: $template" >&2
	list_templates >&2
	exit 1
fi

if [[ ! -d "$destination" ]]; then
	echo "Destination directory not found: $destination" >&2
	exit 1
fi

copied=0
skipped=0
while IFS= read -r -d '' file; do
	relative_path="${file#"$template_dir"/}"
	# DEPENDENCIES.md is shown after copying, not copied.
	[[ "$relative_path" == "DEPENDENCIES.md" ]] && continue

	target="$destination/$relative_path"
	if [[ -e "$target" && "$force" == false ]]; then
		echo "Skipped (already exists): $target" >&2
		skipped=$((skipped + 1))
		continue
	fi

	mkdir -p "$(dirname "$target")"
	cp "$file" "$target"
	echo "Copied: $target"
	copied=$((copied + 1))
done < <(find "$template_dir" -type f -print0)

echo "Done: $copied copied, $skipped skipped."
if [[ $skipped -gt 0 ]]; then
	echo "Use --force to overwrite the skipped files."
fi

if [[ -f "$template_dir/DEPENDENCIES.md" ]]; then
	echo
	cat "$template_dir/DEPENDENCIES.md"
fi

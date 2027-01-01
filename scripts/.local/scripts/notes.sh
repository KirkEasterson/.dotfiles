#!/usr/bin/env bash

set -eo pipefail

notes_dir="${NOTES:=${HOME}/Documents/notes}"
src_dir="${notes_dir}/src"
pdf_dir="${notes_dir}/pdf"

today_subdir() {
  date +%Y/%m
}

today_srcdir() {
  echo "${src_dir}/$(today_subdir)"
}

today_pdfdir() {
  echo "${pdf_dir}/$(today_subdir)"
}

ensure_today_srcdir_exists() {
  mkdir -p "$(today_srcdir)"
}

ensure_today_pdfdir_exists() {
  mkdir -p "$(today_pdfdir)"
}

today_file() {
  echo "note_$(date +%Y-%m-%d).md"
}

today_src_path() {
  echo "$(today_srcdir)/$(today_file)"
}

# edit toay's note
edit_today() {
  ensure_today_srcdir_exists
  today_note_file="$(today_src_path)"
  now=$(date +%H:%M:%S)

  # check if file exists
  if [ ! -f "${today_note_file}" ]; then
    {
      printf '%s\n' '---'
      printf 'title: "Notes for %s"\n' "$(date +%Y-%m-%d)"
      printf 'author: %s\n' "$USER"
      printf 'created: %s\n' "$(date '+%Y-%m-%d %H:%M:%S')"
      printf 'weekday: %s\n' "$(date +%A)"
      printf 'week: %s\n' "$(date +%V)"
      printf '%s\n' '---'
      printf '# Notes for %s\n' "$(date +%Y-%m-%d)"
    } >"${today_note_file}"
  fi

  vim \
    -c "call append(line('$'), ['', '## ${now}', '', ''])" \
    -c 'setlocal nomodified' \
    -c 'normal! G' \
    -c 'startinsert' "${today_note_file}"
}

# build a specified note
build() {
  ensure_today_srcdir_exists
  ensure_today_pdfdir_exists
  subdir=$(today_subdir)
  today_note_dir="${pdf_dir}/${subdir}"

  src="$1"
  target="${today_note_dir}/$(basename "$src" .md).pdf"
  default_title="Notes for $(basename "$src" .md | sed 's/^note_//')"

  # https://typst.app/universe/package/cmarker/
  printf '%s\n' \
    '#import "@preview/cmarker:0.1.10"' \
    "#let (raw-meta, body) = cmarker.render-with-metadata(read(\"$src\"), metadata-block: \"frontmatter-yaml\")" \
    '#let meta = if raw-meta == none { (:) } else { raw-meta }' \
    '#set document(' \
    "  title: meta.at(\"title\", default: \"$default_title\")," \
    "  author: (meta.at(\"author\", default: \"$USER\"),)," \
    '  keywords: ("daily", "notes",),' \
    '  description: ("daily notes"),' \
    ')' \
    '#body' |
    typst compile --root / - "$target" &
  disown
}

# view the latest note
view_latest() {
  ensure_today_pdfdir_exists
  year=$(date +%Y)
  month=$(date +%m)

  today_note_dir="${pdf_dir}/${year}/${month}"

  latest=$(
    find "${today_note_dir}" \( -name "*.pdf" \) -print |
      sort -r |
      head -n 1
  )

  if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    xdg-open "$latest"
  elif [[ "$OSTYPE" == "darwin"* ]]; then
    open "$latest"
  fi
}

# initialize variables
notes_dir="${NOTES:=${HOME}/Documents/notes}"
src_dir="${notes_dir}/src"
pdf_dir="${notes_dir}/pdf"

# ensure notes directories exist
if [ ! -d "${src_dir}" ]; then
  mkdir -p "${src_dir}"
fi
if [ ! -d "${pdf_dir}" ]; then
  mkdir -p "${pdf_dir}"
fi

# process args
case "${1}" in
"edit")
  edit_today
  ;;
"build")
  build "$2"
  ;;
"view")
  view_latest
  ;;
*)
  exit 0
  ;;
esac

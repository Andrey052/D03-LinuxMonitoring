#!/usr/bin/env bash

CONFIG_FILE="config.conf"

# Дефолтные цвета
DEF_C1_BG=6   # black
DEF_C1_FG=1   # white
DEF_C2_BG=2   # red
DEF_C2_FG=4   # blue

# Цвета беруться из конфига
if [[ $# -ne 0 ]]; then
  echo "Ошибка: Этот скрипт не принимает параметры. Цвета берутся из config.conf."
  exit 1
fi

# Загрузка пременных из файла config.conf если он есть.
if [[ -f "$CONFIG_FILE" ]]; then
  source "$CONFIG_FILE"
fi

# проверка переменных указанных в конфиге или дефолтные?
c1b_set=false
c1f_set=false
c2b_set=false
c2f_set=false

[[ -n "${column1_background+x}"  ]] && c1b_set=true
[[ -n "${column1_font_color+x}"  ]] && c1f_set=true
[[ -n "${column2_background+x}"  ]] && c2b_set=true
[[ -n "${column2_font_color+x}"  ]] && c2f_set=true

# Значения по умолчанию
c1_bg="${column1_background:-$DEF_C1_BG}"
c1_fg="${column1_font_color:-$DEF_C1_FG}"
c2_bg="${column2_background:-$DEF_C2_BG}"
c2_fg="${column2_font_color:-$DEF_C2_FG}"

# Проверяем что это целые числа (1..6)
for c in "$c1_bg" "$c1_fg" "$c2_bg" "$c2_fg"; do
  if ! [[ "$c" =~ ^[1-6]$ ]]; then
    echo "Ошибка: Цветовые параметры должны быть числами от 1 до 6."
    exit 1
  fi
done

# Проверка одинаковых цветов в колонке 
if [[ "$c1_bg" -eq "$c1_fg" ]]; then
  echo "Ошибка: в колонке 1 цвет фона и текста совпадают."
  exit 1
fi

if [[ "$c2_bg" -eq "$c2_fg" ]]; then
  echo "Ошибка: в колонке 2 цвет фона и текста совпадают."
  exit 1
fi

# Подключение файлов
source ./info.sh
source ./color.sh

# Преобразование цветов
C1_FG=$(get_fg "$c1_fg")
C1_BG=$(get_bg "$c1_bg")
C2_FG=$(get_fg "$c2_fg")
C2_BG=$(get_bg "$c2_bg")
RESET=$'\e[0m'

# Вывод в цвете
print_info | while IFS='=' read -r left right; do
  name=$(echo "$left" | sed 's/[[:space:]]*$//')
  value=$(echo "$right" | sed 's/^ *//')
  printf "\e[%s;%sm%-16s\e[0m = \e[%s;%sm%-23s\e[0m\n" \
    "$C1_FG" "$C1_BG" "$name" \
    "$C2_FG" "$C2_BG" "$value"
done

echo

# вывод схемы цвета
print_scheme_line() {
  local label="$1"
  local val="$2"
  local def="$3"
  local from_conf="$4"

  if [[ "$from_conf" == true ]]; then
    printf "%s = %s (%s)\n" "$label" "$val" "$(color_name "$val")"
  else
    printf "%s = default (%s)\n" "$label" "$(color_name "$def")"
  fi
}

print_scheme_line "Column 1 background" "$c1_bg" "$DEF_C1_BG" "$c1b_set"
print_scheme_line "Column 1 font color" "$c1_fg" "$DEF_C1_FG" "$c1f_set"
print_scheme_line "Column 2 background" "$c2_bg" "$DEF_C2_BG" "$c2b_set"
print_scheme_line "Column 2 font color" "$c2_fg" "$DEF_C2_FG" "$c2f_set"
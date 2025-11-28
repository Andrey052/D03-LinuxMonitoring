#!/bin/bash

# Проверка параметров
if [ $# -ne 4 ]; then
  echo "Использование: $0 col1_bg col1_fg col2_bg col2_fg (значения 1..6)"
  exit 1
fi

c1_bg="$1" # фон левой колонки
c1_fg="$2" # цвет текста левой колонки
c2_bg="$3" # фон правой колонки
c2_fg="$4" # цвет текста правой колонки

# Проверяем что это целые числа (1..6)
for c in "$c1_bg" "$c1_fg" "$c2_bg" "$c2_fg"; do
  if ! [[ "$c" =~ ^[1-6]$ ]]; then
    echo "Ошибка: значения должны быть числами 1..6."
    exit 1
  fi
done

# Проверка одинаковых цветов в колонке 
if [ "$c1_bg" -eq "$c1_fg" ]; then
  echo "Ошибка: в колонке 1 цвет фона и текста совпадают."
  exit 1
fi

if [ "$c2_bg" -eq "$c2_fg" ]; then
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
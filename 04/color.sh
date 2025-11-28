#!/usr/bin/env bash
# цвет текста
get_fg() {
  case "$1" in
    1) echo 97 ;;  # white
    2) echo 31 ;;  # red
    3) echo 32 ;;  # green
    4) echo 34 ;;  # blue
    5) echo 35 ;;  # purple
    6) echo 30 ;;  # black
  esac
}
# цвет фона
get_bg() {
  case "$1" in
    1) echo 107 ;; # white (bright)
    2) echo 41  ;; # red
    3) echo 42  ;; # green
    4) echo 44  ;; # blue
    5) echo 45  ;; # purple
    6) echo 40  ;; # black
  esac
}
# вывод текста названия цвета
color_name() {
  case "$1" in
    1) echo "white" ;;
    2) echo "red" ;;
    3) echo "green" ;;
    4) echo "blue" ;;
    5) echo "purple" ;;
    6) echo "black" ;;
    *) echo "unknown" ;;
  esac
}
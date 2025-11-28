#!/usr/bin/env bash

# Функция: конвертация KB в читаемый формат (KB, MB, GB)
fmt_kb() {
  awk -v kb="$1" 'BEGIN {
    if (kb >= 1024*1024)      printf "%.0f GB", kb/1024/1024;
    else if (kb >= 1024)      printf "%.0f MB", kb/1024;
    else                      printf "%d KB", kb;
  }'
}

# Функция: вычисление MD5 для Linux
file_md5() {
  local f="$1"
  md5sum "$f" 2>/dev/null | awk '{print $1}'
}
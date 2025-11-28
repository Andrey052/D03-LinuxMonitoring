#!/usr/bin/env bash

# 1. Проверка входных параметров
if [ $# -ne 1 ]; then
  echo "Usage: $0 /path/to/dir/"
  exit 1
fi

DIR="$1"

# Путь "/"
if [[ "$DIR" != */ ]]; then
  echo "Error: path must end with '/'"
  exit 1
fi

# Директория
if [ ! -d "$DIR" ]; then
  echo "Error: directory does not exist"
  exit 1
fi

# 2. Подключение вспомогательных функций
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ ! -f "$SCRIPT_DIR/utils.sh" ]]; then
  echo "Error: utils.sh not found in $SCRIPT_DIR"
  exit 1
fi

source "$SCRIPT_DIR/utils.sh"

# время старта
start=$(date +%s)

# 3. Подсчёт папок
total_dirs=$(find "$DIR" -type d 2>/dev/null | wc -l | awk '{print $1}')

# 4. TOP 5 папок по размеру
top5_dirs=$(find "$DIR" -type d -print0 2>/dev/null \
  | xargs -0 du -sk 2>/dev/null \
  | sort -nrk1 \
  | head -n 5)

# 5. Общее число файлов
total_files=$(find "$DIR" -type f 2>/dev/null | wc -l | awk '{print $1}')

# 6. Число файлов по типам
conf_cnt=$(find "$DIR" -type f -name "*.conf" 2>/dev/null | wc -l)
log_cnt=$(find "$DIR" -type f -name "*.log" 2>/dev/null | wc -l)

archive_cnt=$(find "$DIR" -type f \( \
  -iname "*.zip" -o -iname "*.tar" -o -iname "*.gz" -o -iname "*.bz2" -o -iname "*.xz" -o \
  -iname "*.7z"  -o -iname "*.rar" -o -iname "*.tgz" -o -iname "*.tbz" -o -iname "*.txz" \
\) 2>/dev/null | wc -l)

symlink_cnt=$(find "$DIR" -type l 2>/dev/null | wc -l)
exec_cnt=$(find "$DIR" -type f -perm -111 2>/dev/null | wc -l)

# Текстовые файлы: MIME type text/*
text_cnt=$(find "$DIR" -type f -print0 2>/dev/null \
  | xargs -0 file -i 2>/dev/null \
  | grep -c "text/")

# 7. TOP 10 файлов по размеру
top10_files=$(find "$DIR" -type f -exec stat -c "%s %n" {} \; 2>/dev/null \
  | sort -nrk1 \
  | head -n 10)

# 8. TOP 10 исполняемых файлов по размеру (с MD5)
top10_exec=$(find "$DIR" -type f -perm -111 -exec stat -c "%s %n" {} \; 2>/dev/null \
  | sort -nrk1 \
  | head -n 10)

# 9. Вывод результатов
echo "Total number of folders (including all nested ones) = $total_dirs"

echo "TOP 5 folders of maximum size arranged in descending order (path and size):"
i=1
while IFS= read -r line; do
  [ -z "$line" ] && continue
  size_kb=$(echo "$line" | awk '{print $1}')
  # защита от мусорных строк
  if ! [[ "$size_kb" =~ ^[0-9]+$ ]]; then
    continue
  fi
  path=$(echo "$line" | awk '{$1=""; sub(/^ /,""); print}')
  echo "$i - $path, $(fmt_kb "$size_kb")"
  i=$((i+1))
done <<< "$top5_dirs"

echo "Total number of files = $total_files"
echo "Number of:"
echo "Configuration files (with the .conf extension) = $conf_cnt"
echo "Text files = $text_cnt"
echo "Executable files = $exec_cnt"
echo "Log files (with the extension .log) = $log_cnt"
echo "Archive files = $archive_cnt"
echo "Symbolic links = $symlink_cnt"

echo "TOP 10 files of maximum size arranged in descending order (path, size and type):"
i=1
while IFS= read -r line; do
  [ -z "$line" ] && continue
  size_bytes=$(echo "$line" | awk '{print $1}')
  if ! [[ "$size_bytes" =~ ^[0-9]+$ ]]; then
    continue
  fi
  path=$(echo "$line" | awk '{$1=""; sub(/^ /,""); print}')
  size_kb=$((size_bytes/1024))

  filename=$(basename "$path")
  if [[ "$filename" == *.* ]]; then
    ext="${filename##*.}"
  else
    ext="noext"
  fi
  ext_lower=$(echo "$ext" | tr '[:upper:]' '[:lower:]')

  echo "$i - $path, $(fmt_kb "$size_kb"), $ext_lower"
  i=$((i+1))
done <<< "$top10_files"

echo "TOP 10 executable files of the maximum size arranged in descending order (path, size and MD5 hash of file):"
i=1
while IFS= read -r line; do
  [ -z "$line" ] && continue
  size_bytes=$(echo "$line" | awk '{print $1}')
  if ! [[ "$size_bytes" =~ ^[0-9]+$ ]]; then
    continue
  fi
  path=$(echo "$line" | awk '{$1=""; sub(/^ /,""); print}')
  size_kb=$((size_bytes/1024))
  hash=$(file_md5 "$path")

  echo "$i - $path, $(fmt_kb "$size_kb"), ${hash:-N/A}"
  i=$((i+1))
done <<< "$top10_exec"

# 10. Время выполнения
end=$(date +%s)
echo "Script execution time (in seconds) = $((end - start))"
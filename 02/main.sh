#!/usr/bin/env bash

# Скрипт не должен принимать параметры
if [ $# -ne 0 ]; then
    echo "Параметры командной строки не поддерживаются."
    exit 1
fi

# Проверяем наличие info.sh
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ ! -f "$SCRIPT_DIR/info.sh" ]]; then
    echo "Ошибка: файл info.sh не найден!"
    exit 1
fi

# Подключаем print_info() из info.sh
source "$SCRIPT_DIR/info.sh"

# Вывод системной информации
print_info

# Предложение сохранить в файл
echo
read -r -p "Сохранить в файл? (Y/N): " ans # ввод (Y/N)

if [[ "$ans" == "Y" || "$ans" == "y" ]]; then
    # Формат создаваемого файла: DD_MM_YY_HH_MM_SS.status
    filename="$(date '+%d_%m_%y_%H_%M_%S').status"
    print_info > "$filename"
    echo "Сохранено в $filename"
else
    echo "Не сохранено" # если (N) то выход
fi
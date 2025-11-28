#!/usr/bin/env bash

# Ввод аргумента
if [[ $# -ne 1 ]]; then
	echo "Usage: $0 <text>" # что именно вводить
	exit 1 
fi

arg="$1"

source ./info.sh # подкдючение внешнего файла

# проверка аргумента, является ли числом
if is_number "$arg"; then
	echo "Invalid input: parameter must be text, not a number"
	exit 0
fi

echo "$arg"
#!/usr/bin/env bash

# проверка, является ли строка числом
is_number() {
	local input="$1" # значение пререданное фнкции

	if [[ "$input" =~ ^[+-]?[0-9]+([.][0-9]+)?$ ]]; then
		return 0
	fi

	return 1
}

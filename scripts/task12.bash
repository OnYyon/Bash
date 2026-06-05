#!/bin/bash

get_next_id() {
  local id="$1"

  if [[ "$id" =~ ^[0-9]$ ]]; then
    if [ "$id" -lt 9 ]; then
      echo $((id + 1))
    else
      echo "a"
    fi
    return
  fi

  if [[ "$id" =~ ^[a-z]$ ]]; then
    if [ "$id" != "z" ]; then
      printf "\\$(printf '%03o' $(($(printf '%d' "'$id") + 1)))"
    else
      echo "aa"
    fi
    return
  fi

  if [[ "$id" =~ ^[a-z]{2}$ ]]; then
    local first="${id:0:1}"
    local second="${id:1:1}"

    if [ "$second" != "z" ]; then
      local next_second=$(printf "\\$(printf '%03o' $(($(printf '%d' "'$second") + 1)))")
      echo "${first}${next_second}"
    else
      if [ "$first" != "z" ]; then
        local next_first=$(printf "\\$(printf '%03o' $(($(printf '%d' "'$first") + 1)))")
        echo "${next_first}a"
      else
        echo "aaa"
      fi
    fi
    return
  fi

  echo ""
}

SOURCE_FILE="$1"
NUM_COPIES="$2"
START_CHAR="$3"
TARGET_DIR="${4:-$(pwd)}"

if [ ! -f "$SOURCE_FILE" ]; then
  echo "Ошибка: файл '$SOURCE_FILE' не найден"
  exit 1
fi

mkdir -p "$TARGET_DIR"

FILE_BASE=$(basename "$SOURCE_FILE")

if [[ "$FILE_BASE" == *.* ]]; then
  EXTENSION=".${FILE_BASE##*.}"
  NAME_WO_EXT="${FILE_BASE%.*}"
else
  EXTENSION=""
  NAME_WO_EXT="$FILE_BASE"
fi

echo "Исходный файл: $SOURCE_FILE"
echo "Число копий: $NUM_COPIES"
echo "Начальный идентификатор: $START_CHAR"
echo "Куда положу: $TARGET_DIR"

CURRENT="$START_CHAR"
SUCCESS_COUNT=0

for ((i = 1; i <= NUM_COPIES; i++)); do
  NEW_NAME="${NAME_WO_EXT}_${CURRENT}${EXTENSION}"

  if [ -f "$TARGET_DIR/$NEW_NAME" ]; then
    echo "Файл '$NEW_NAME' уже существует, пропускаем"
    CURRENT=$(get_next_id "$CURRENT")
    continue
  fi

  cp "$SOURCE_FILE" "$TARGET_DIR/$NEW_NAME"

  if [ $? -eq 0 ]; then
    echo "[$i/$NUM_COPIES] $NEW_NAME"
    SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
  else
    echo "[$i/$NUM_COPIES] Ошибка при копировании $NEW_NAME"
  fi

  NEXT=$(get_next_id "$CURRENT")

  if [ -z "$NEXT" ]; then
    echo ""
    echo "Достигнут предел генерации идентификаторов"
    echo "Создано только $SUCCESS_COUNT копий из $NUM_COPIES"
    break
  fi

  CURRENT="$NEXT"
done

echo "Готово. Создано $SUCCESS_COUNT копий"

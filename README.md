# Кто делал
ФИО: Ким Олег Артурович
Группа: М8О-105БВ-25

## Поставленая задача

> Генерация заданного числа копий указанного файла. Имена копий генерировать добавлением к имени исходного файла следующией по порядку буквы или цифры, начиная с заданной буквы или цифры

## Решение:

Основная функция для генерации след индетификатора файла:
```bash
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
```
Глобально функция разделена на 3 случая:

1. Если текущий `id` - это число. Проверям спомощью регулярки и выполняем просто прибалвние 1. Как-только цифры закончились идем к буквам
2. Если текущий `id` - это буква. Так же спомощью регулярки проверям и пытаемся перевести в ASCII и сдивнуться по таблице вперед
3. Если текущий `id` - это две буквы. +- аналогично 2 пункту просто внимательно следим когда добалвять и к первой букве

```bash
FILE_BASE=$(basename "$SOURCE_FILE")

if [[ "$FILE_BASE" == *.* ]]; then
  EXTENSION=".${FILE_BASE##*.}"
  NAME_WO_EXT="${FILE_BASE%.*}"
else
  EXTENSION=""
  NAME_WO_EXT="$FILE_BASE"
fi
```
Здесь пытаемя разделить по точке расширение и имя. Не будет работать со скрытыми файлами, так как точка в начале

Дальше просто генерируем айди и файлы, потом пермешаем в папку
```bash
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
```

## Пример использования
Общий синтаксис:
```sh
bash scripts/task12.bash <имя файла для копии:должен существовать> <кол-во копий> <начальный символ из [0-9a-zA-Z] <куда все положить>
```

Сам пример
```sh
bash scripts/task12.bash test 100 a logs
```

## Вывод
Получены практические навыки в работе с файлами в bash. Интресный опыт по написанию на скриптовом языке.

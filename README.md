# ComfortRP — файлы для лаунчера

Отсюда **ComfortRP Launcher** скачивает машины для сервера ComfortRP (188.127.241.74:4533).

- `manifest.json` — список файлов с контрольными суммами (по нему лаунчер решает, что докачать);
- `files/` — модели `.dff` / `.txd`, которые лаунчер вставляет в `models/gta3.img`.

| ID | Заменяется | Машина |
|---|---|---|
| 451 | Turismo | McLaren MP4-12C |
| 494 | Hotring Racer | Chevrolet SS NASCAR |
| 507 | Elegant | Mercedes CLS63 AMG |
| 516 | Nebula | BMW 320d F30 |
| 526 | Fortune | Ford Mustang GT-R Concept |
| 540 | Vincent | Mercedes CLS350 |
| 560 | Sultan | BMW M3 E36 |
| 562 | Elegy | Porsche 911 Turbo |
| 579 | Huntley | Mercedes G63 Brabus |
| 581 | BF-400 | Ducati Desmosedici RR |

Добавить машины: положить `.dff/.txd` в папку, выполнить
`python build_manifest.py <папка с машинами> . <версия>` и закоммитить `manifest.json` и `files/`.

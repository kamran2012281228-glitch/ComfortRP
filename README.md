# ComfortRP — файлы для лаунчера

Отсюда **ComfortRP Launcher** скачивает машины для сервера ComfortRP (188.127.241.74:4533).

- `manifest.json` — список файлов с контрольными суммами (по нему лаунчер решает, что докачать);
- `files/` — модели `.dff` / `.txd`, которые лаунчер вставляет в `models/gta3.img`.

| ID | Заменяется | Машина |
|---|---|---|
| 400 | Landstalker | Dongfeng Voyah Free |
| 401 | Bravura | BMW 3 E30 |
| 402 | Buffalo | Zeekr 001 FR |
| 404 | Perennial | Changan UNI-T |
| 405 | Sentinel | BMW M5 F90 |
| 410 | Manana | Kia Picanto GT-Line |
| 411 | Infernus | BMW i8 |
| 415 | Cheetah | Audi A9 Concept |
| 416 | Ambulance | GMC Savana |
| 418 | Moonbeam | LiXiang Li9 |
| 421 | Washington | Rolls-Royce Cullinan Mansory |
| 426 | Premier | Changan UNI-V |
| 429 | Banshee | Tesla Roadster 2020 |
| 436 | Previon | Hyundai Kona Electric |
| 445 | Admiral | BYD Seal 06 GT |
| 451 | Turismo | McLaren MP4-12C |
| 458 | Solair | Xiaomi YU7 |
| 470 | Patriot | Zeekr 9X Mansory |
| 477 | ZR-350 | Mazda RX-7 |
| 480 | Comet | Chevrolet Corvette 6x6 |
| 489 | Rancher | Skoda Karoq |
| 494 | Hotring Racer | Chevrolet SS NASCAR |
| 495 | Sandking | BMW G07 6x6 |
| 500 | Mesa | Bentley Bentayga |
| 505 | Rancher Lure | Cadillac Escalade |
| 506 | Super GT | Xiaomi SU7 Ultra |
| 507 | Elegant | Mercedes CLS63 AMG |
| 516 | Nebula | BMW 320d F30 |
| 526 | Fortune | Ford Mustang GT-R Concept |
| 540 | Vincent | Mercedes CLS350 |
| 541 | Bullet | Mazda Furai |
| 542 | Clover | Bentley Continental GT |
| 551 | Merit | Haval F7 |
| 554 | Yosemite | Tesla Cybertruck |
| 558 | Uranus | Nissan Silvia S15 |
| 560 | Sultan | BMW M3 E36 |
| 562 | Elegy | Porsche 911 Turbo |
| 579 | Huntley | Mercedes G63 Brabus |
| 581 | BF-400 | Ducati Desmosedici RR |
| 587 | Euros | Mini Cooper S F56 |
| 589 | Club | BYD Dolphin Mini |
| 596 | Police LS | Audi Q7 Police |
| 597 | Police SF | Haval F7 DPS |
| 598 | Police LV | Tesla Model S LAPD |
| 599 | Police Ranger | Chevrolet Tahoe K-9 |
| 602 | Alpha | Rolls-Royce Wraith |

Добавить машины: положить `.dff/.txd` в папку, выполнить
`python build_manifest.py <папка с машинами> . <версия>` и закоммитить `manifest.json` и `files/`.

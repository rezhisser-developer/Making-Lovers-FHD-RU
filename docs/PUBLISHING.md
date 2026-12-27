# Публикация на GitHub — шпаргалка для Rezhisser

GitHub-аккаунт: `rezhisser-developer` (автор/отображаемое имя — Rezhisser).

Локальный репозиторий уже создан и закоммичен:
`E:\перевод\Rezhisser-MakingLovers-FHD-RU` (ветка `main`).
В нём нет тяжёлых DLL: они лежат только в релизном архиве, а архив — в
игнорируемой git папке `dist\`.

Репозиторий и релиз v1.1 уже опубликованы. Версия v1.2 исправляет установщик и инструкцию (перевод тот же): запушьте новый коммит и опубликуйте отдельный Release v1.2 с новым архивом.

Рекомендуемое имя публичного репозитория:
**`rezhisser-developer/Making-Lovers-FHD-RU`**.
Все ссылки в README и руководстве Steam уже рассчитаны на него. Если вы создадите
репозиторий с другим именем — замените `Making-Lovers-FHD-RU` в ссылках README.

## 1. Создать репозиторий на GitHub

Вариант через сайт (проще):

1. <https://github.com/new>
2. Owner: **rezhisser-developer** (отображается как Rezhisser), Repository name: **Making-Lovers-FHD-RU**.
3. Public. **Не** ставьте галочки README, .gitignore или license — они уже есть.
4. Create repository.

Вариант через GitHub CLI (если установить `winget install --id GitHub.cli -e`
и выполнить `gh auth login`):

```powershell
gh repo create Making-Lovers-FHD-RU --public --source . --remote origin --push `
  --description "Русская локализация Making*Lovers FHD: основная история, H-сцены и After Story Vol.1–2"
```

## 2. Запушить уже готовый локальный коммит

```powershell
cd E:\перевод\Rezhisser-MakingLovers-FHD-RU
git remote add origin https://github.com/rezhisser-developer/Making-Lovers-FHD-RU.git
git push -u origin main
```

Если используете через сайт и он создал пустой репозиторий — эти команды именно
то, что нужно. При запросе авторизации войдите в свой GitHub (пароль от GitHub
в терминал вводить не нужно: современный Git использует браузер/менеджер
учётных данных или токен).

Проверка:

```powershell
git remote -v
git log --oneline -1
```

## 3. Опубликовать GitHub Release v1.2 с ZIP-архивом

Архив уже подготовлен:
`E:\перевод\Rezhisser-MakingLovers-FHD-RU\dist\Making_Lovers_RU_Patch_v1.2.zip`
и его контрольная сумма:
`dist\SHA256SUMS-release.txt`.

### Через сайт

1. Откройте `https://github.com/rezhisser-developer/Making-Lovers-FHD-RU/releases`.
2. **Draft a new release**.
3. Tag: `v1.2`, Target: `main`. Заголовок например:
   `v1.2 — Полное издание: After Story Vol.1–2 + H-сцены`.
4. В описание вставьте содержимое `CHANGELOG.md` (раздел v1.2) и обязательно
   строку SHA-256 архива из `dist\SHA256SUMS-release.txt`.
5. Прикрепите файл `dist\Making_Lovers_RU_Patch_v1.2.zip`.
6. Publish release. Не включайте в release официальный `ML_Steam_Patch.7z`
   HIKARI FIELD — он скачивается с их сайта.

### Через GitHub CLI

```powershell
cd E:\перевод\Rezhisser-MakingLovers-FHD-RU
gh release create v1.2 .\dist\Making_Lovers_RU_Patch_v1.2.zip .\dist\SHA256SUMS-release.txt `
  --title "v1.2 — Полное издание: After Story Vol.1–2 + H-сцены" `
  --notes-file .\CHANGELOG.md
```

После релиза ссылка `https://github.com/rezhisser-developer/Making-Lovers-FHD-RU/releases/latest`
сразу заработает в README и руководстве Steam.

## 4. Настройки репозитория (2 минуты)

- About → Description: `Полный русский перевод Making*Lovers FHD: основная история + After Story Vol.1–2 (Steam, Windows)`.
- Website можно не указывать.
- Topics: `making-lovers`, `visual-novel`, `russian-translation`, `русский-перевод`, `steam`, `fhd`.
- Issues включены (нужны для обратной связи).
- About → Releases: отметьте релиз v1.2 как Latest (GitHub делает это сам, если
  это единственный/самый новый релиз).
- При желании закрепите репозиторий у себя в профиле.

## 5. Опубликовать руководство Steam

Готовый текст: [`STEAM_GUIDE_RU.txt`](STEAM_GUIDE_RU.txt).
Он уже содержит ссылку на GitHub Releases, автора **Rezhisser** и почту
**rezhisser.support@gmail.com**. Скопируйте текст в
Steam → Making*Lovers CN Edition → Сообщество → Руководства → Создать
руководство. При публикации убедитесь, что ссылка на Releases открывается.
Можно приложить 2–4 скриншота из игры.

## 6. Что проверить после публикации

- [ ] `https://github.com/rezhisser-developer/Making-Lovers-FHD-RU` открывается.
- [ ] `.../releases/latest` ведёт на v1.2 и архив скачивается.
- [ ] SHA-256 скачанного ZIP совпадает с `dist\SHA256SUMS-release.txt`.
- [ ] В README работают ссылки на лицензию и инструкции.
- [ ] В Steam-руководстве ссылка на GitHub Releases открывается, контакты указаны.

## Если что-то нужно исправить

```powershell
cd E:\перевод\Rezhisser-MakingLovers-FHD-RU
# ... правки файлов ...
git add .
git commit -m "docs: исправить ..."
git push
```

Новый архив версии — приложить к новому Release с тегом `v1.2` и обновить
ссылку latest автоматически (она всегда ведёт на последний).

## О правовых рисках (коротко)

GitHub автоматически не банит за фанатский перевод, но:

- у HIKARI FIELD / SMEE остаются авторские права на игру и её код;
- ваш архив содержит пропатченные `Assembly-CSharp.dll` и `Scenario.dll` —
  это производные файлы игры, а не только текст;
- разрешение Zesshou относится к его переводу, а не к правам издателя;
- возможна жалоба/DMCA и снятие релиза или репозитория; повторные нарушения
  могут привести к блокировке аккаунта.

Что снижает риск: не включать игру/официальные архивы, не продавать патч,
явно указывать авторство и неофициальность (уже сделано в README/NOTICE),
при желании — заранее написать издателю HIKARI FIELD и получить письменное
разрешение. Если опасаетесь блокировки, наиболее осторожный вариант — держать
на GitHub только документацию и ссылку на внешнее облако с архивом; но GitHub
Releases — обычная практика для фанатских переводов.

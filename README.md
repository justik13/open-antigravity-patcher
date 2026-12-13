# Open AG Patcher

Локальный патчер, снимающий региональную блокировку **Antigravity** (IDE, приложение 2.0 / `language_server`, CLI `agy`, VS Code extension). Работает офлайн, без ключей и телеметрии. Все изменения обратимы: перед правкой создаётся резервная копия `*.agybak`.

> **Актуально для Antigravity 2.40.0.** В `language_server.exe` изменилась сигнатура гейта авторизации (`disp8` → `disp32`), поэтому старые сборки патчера падали с `gate signature not found`. Здесь сигнатура обновлена.

## Что патчится

| Компонент | Файл | Что делается |
|---|---|---|
| Antigravity IDE | `main.js` | обход `isGoogleInternal` |
| Antigravity 2.0 | `language_server(.exe)` | `HasValidAuth = true` |
| Antigravity CLI | `agy(.exe)` | обход проверки eligibility |
| Antigravity VS Code Extension | `extension.js` + `agy` | патч `google.google-antigravity` и обход проверки eligibility |

## Быстрый старт (Windows)

1. Скачай `Open_AG_Patcher_Windows_x64.exe` из [Releases](../../releases) или собери сам (см. ниже).
2. Полностью закрой Antigravity (включая иконку в трее).
3. Запусти патчер **от имени администратора**.
4. В меню выбери нужный пункт:
   - `1` — Antigravity IDE
   - `2` — Antigravity 2.0 (`language_server`)
   - `3` — Antigravity CLI (`agy`)
   - `4` — Antigravity VS Code Extension
5. Дождись `PATCH COMPLETE` и перезапусти Antigravity.

Патчер работает в консоли.

**Linux:** готовый пакет исходников — в [Releases](../../releases), инструкция — `docs/LINUX-START.txt`.

Проверить статус можно в шапке меню: `Patch: not patched / already patched`.

## Восстановление

- Меню: `5` — IDE, `6` — Antigravity 2.0, `7` — CLI, `8` — VS Code extension.
- Вручную: закрой приложение и верни файл из резервной копии `*.agybak`.

## Сборка из исходников

Нужен Python 3.10+.

```bash
pip install -r source/requirements-build.txt
```

**Windows (CLI):**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/build-windows.ps1
```

Результат — `dist/Open_AG_Patcher_Windows_x64.exe` (Python и зависимости внутри).

**Linux / macOS:** см. `source/build.txt`.

## Требования

- Windows x64 (основная платформа), Linux x64 и macOS также поддерживаются кодом.
- Antigravity **2.15.0+**. Проверено на **2.40.0**.
- Права администратора для записи в каталог установки (обычно не требуется, если Antigravity стоит в `%LOCALAPPDATA%`).

## Лицензия и происхождение

Это форк оригинального **Open AG Patcher** от **AvenCores**.

Проект распространяется под **GPL-3.0** — см. [LICENSE](LICENSE). Отдельные части основаны на [QNIX-Dev/eligibility-antigravity-patcher](https://github.com/QNIX-Dev/eligibility-antigravity-patcher) (MIT, Copyright (c) 2026 QNIX-Dev) — см. [THIRD-PARTY-LICENSES.txt](THIRD-PARTY-LICENSES.txt).

## Дисклеймер

Инструмент изменяет локальные файлы приложения и может нарушать условия использования Antigravity. Используй на свой риск: возможны проверки аккаунта и блокировки. Автор форка не связан с Google и не несёт ответственности за последствия.

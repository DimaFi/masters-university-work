# Состав локальных коммитов B-11

После просмотра сообщений владелец разрешил создание локальных коммитов. Коммит приложения создан: `34fb977738124336e9e39efb595459b3ec72fe7e`. Материалы сохраняются отдельным локальным коммитом в личной копии. Push и PR не выполнялись.

## Приложение

Репозиторий: `D:\Code\cruc\dem-frontend`.

Ветка: `feature/B-11-event-card-v2`.

Сообщение коммита:

```text
feat(events): implement event card v2 (B-11)
```

Один коммит содержит четыре связанных файла:

- `src/containers/Widgets/EventCard/EventCard.tsx`
- `src/containers/Widgets/EventCard/EventCard.module.scss`
- `src/containers/Widgets/EventCard/EventCardSkeleton.tsx`
- `src/containers/pages/Events/EventsPage.module.scss`

Карточка, её стили и skeleton используют общую структуру, поэтому сохраняются вместе. Отступы страницы исправляют непосредственно мешавшую адаптивности сетки проблему. В коммите приложения не будет отчётов, скриншотов, проверочной страницы, изменений зависимостей или изменений EventsList друга.

Файлы добавлены отдельной командой с перечислением путей. `git add .` в приложении не использовался. Текущий автор из настроек Git — DimaF. Автор и история B-10 не переписываются.

Использованная команда создания:

```powershell
Set-Location -LiteralPath 'D:\Code\cruc\dem-frontend'
git diff --cached --check
git diff --cached --stat
git commit -F 'D:\Code\cruc\dem_fronted_pus\B-11-event-card-v2\checks\commit-app.txt'
```

## Личные материалы

Репозиторий: `D:\Code\cruc\dem_fronted_pus`.

Ветка: `feature/B-11-event-card-v2`. Хеш коммита материалов можно посмотреть командой `git log -1 --oneline` в этой копии.

Сообщение:

```text
docs(b-11): add implementation notes and checks
```

Включаются только `README-local.md` и папка `B-11-event-card-v2/`: требования, объяснение решений, проверки, patch, копии исходников, скриншоты и текст будущего PR. Кеш npm, локальный Node.js и клон приложения находятся вне этого репозитория и не попадут в него.

Команда сохранения материалов:

```powershell
Set-Location -LiteralPath 'D:\Code\cruc\dem_fronted_pus'
git diff --cached --check -- . ':(exclude)B-11-event-card-v2/implementation.patch'
git diff --cached --stat
git commit -F 'D:\Code\cruc\dem_fronted_pus\B-11-event-card-v2\checks\commit-artifacts.txt'
```

Patch проверяется отдельно через `git apply --reverse --check` в приложении: его строки контекста имеют обязательный пробел-префикс формата diff. Текстовые логи сохранены с LF и без пробелов в конце строк; содержание результатов проверок сохранено.

Разрешение на внешнюю перепубликацию копий командного кода не подтверждено. Локальная подготовка коммита не означает разрешения на push этих материалов.

## Pull Request

У друга в PR №70 английское название и русское описание поведения. Отдельных комментариев в PR на момент проверки нет. Это описание Pull Request, а не тело сообщения коммита.

Для B-11 подготовлен такой же формат: название `feat(events): implement event card v2 (B-11)` и выбранное владельцем русское описание в `PR_BODY.md`.

PR №70 ещё открыт. При создании PR прямо от текущей истории базой должна быть `b-10-accessible-event-cards`: тогда diff покажет только B-11. Для PR в main сначала нужно учесть слияние B-10. Если B-10 будет принят через squash/rebase с другим SHA, собственный коммит B-11 следует перенести на актуальный main, не добавляя коммит друга повторно.

Пример будущих команд публикации зависимого PR, пока **не выполненных**:

```powershell
Set-Location -LiteralPath 'D:\Code\cruc\dem-frontend'
git push -u origin feature/B-11-event-card-v2
gh pr create --repo english-it-lab/dem-frontend --base b-10-accessible-event-cards --head feature/B-11-event-card-v2 --title 'feat(events): implement event card v2 (B-11)' --body-file 'D:\Code\cruc\dem_fronted_pus\B-11-event-card-v2\PR_BODY.md'
```

Это предварительный порядок для текущего состояния B-10. Перед отправкой нужно повторно проверить его статус и базовую ветку. Команда gh приведена как пример; наличие и авторизация CLI не проверялись, публикация также возможна через GitHub. Обе публикации остаются отдельными действиями после решения владельца.

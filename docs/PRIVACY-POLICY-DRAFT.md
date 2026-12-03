# ETERNIA — Privacy Policy Draft

> **Draft status:** Engineering draft for publisher/owner and legal review. This is not an approved legal policy and must not be submitted to RuStore or published until the publisher identity, contact details, jurisdictional requirements and final production build have been confirmed.

**App:** ETERNIA  
**Package:** `com.eternia.game` (current engineering identity; final store identity remains subject to owner confirmation)  
**Publisher:** [Insert legal publisher/developer name]  
**Contact:** [Insert monitored privacy/support email]  
**Effective date:** [Insert publication date]  
**Policy version:** 0.1-draft

## 1. Scope

This draft describes the data practices of the current ETERNIA Android game build. ETERNIA is designed as an offline, single-player game. The app does not require an account or an internet connection.

The statements below describe the current engineering implementation and must be rechecked against the final production-signed APK before publication.

## 2. Information handled by the app

The app stores gameplay and preference data locally in its Android application storage so that a player can continue a journey. Depending on play, this may include:

- Current region and player position within the game world.
- Quest stage, collected Continuum Shards and regional progress.
- Player level, experience, health, inventory and Field Rations.
- Weapon and armour upgrade tiers.
- Local enemy encounter state needed to restore gameplay.
- Save timestamps.
- App preferences such as selected language and joystick side.

This is game-state data, not a player account or a real-world location record. The current game does not ask the player to provide a name, email address, phone number or other account profile information.

## 3. Collection, transmission and sharing

The current implementation:

- Does not create player accounts or authenticate users.
- Does not send gameplay data to a developer-operated server.
- Does not include cloud synchronisation or remote backups.
- Does not include advertising, analytics, tracking or attribution SDKs.
- Does not make in-app purchases or call paid APIs.
- Does not share local save data with third parties.

The Run #178 debug APK manifest audit verified that the package does not declare Android's `INTERNET` permission. This is evidence for that tested debug artifact only; the final production APK must be audited again before release.

The app store, Android operating system and device manufacturer may process information under their own policies when a user downloads or runs the app. Those platform practices are separate from the app's own data handling.

## 4. Storage, retention and deletion

Gameplay and preference data remain in the app's local Android storage. The app retains this data while it remains installed and its app data has not been cleared.

A player can remove locally stored game data through Android Settings by clearing ETERNIA's app storage, or by uninstalling the app. Clearing storage or uninstalling may permanently remove saved progress. The current version does not provide account-based recovery or cloud restoration.

## 5. Security

The app uses Android's application storage boundary and validates local save payloads before applying them. It maintains a primary save and a recovery backup to reduce the risk of losing progress after a damaged or incomplete save. These safeguards do not guarantee that data can never be lost or accessed through a compromised or rooted device.

## 6. Children and age rating

The publisher must confirm the intended audience, age rating and any child-directed requirements before store submission. The current offline game does not collect account profile information, but this technical fact alone does not determine the applicable age-rating or children's privacy obligations.

## 7. Changes to this policy

The publisher should update this policy if the app's data practices change, including if networking, accounts, cloud saves, analytics, advertising, purchases or third-party SDKs are introduced. Any such feature requires a separate privacy and security review before release.

## 8. Contact

For privacy questions or requests, contact:

**Publisher:** [Insert legal publisher/developer name]  
**Privacy contact:** [Insert monitored privacy/support email]  
**Postal address (if required):** [Insert publisher's legally appropriate contact address]

Do not publish this draft with unresolved placeholders.

---

# Русский перевод — проект политики конфиденциальности

> **Статус:** инженерный проект для проверки издателем/владельцем и юристом. Это не утверждённая юридическая политика. Перед публикацией необходимо подтвердить данные издателя, контактную информацию, применимые требования законодательства и окончательную производственную сборку.

**Приложение:** ETERNIA  
**Пакет:** `com.eternia.game` (текущий технический идентификатор; окончательное имя для магазина подтверждает владелец)  
**Издатель:** [Укажите юридическое наименование издателя/разработчика]  
**Контакт:** [Укажите действующий адрес электронной почты для вопросов конфиденциальности]  
**Дата вступления в силу:** [Укажите дату публикации]  
**Версия политики:** 0.1-draft

## 1. Область действия

Этот проект описывает обработку данных в текущей версии игры ETERNIA для Android. ETERNIA разрабатывается как автономная однопользовательская игра. Для игры не требуется учётная запись или подключение к Интернету.

Приведённые ниже сведения описывают текущую техническую реализацию и должны быть повторно проверены на окончательном APK, подписанном для выпуска.

## 2. Данные, используемые приложением

Приложение хранит игровые данные и настройки локально в памяти приложения Android, чтобы игрок мог продолжить прохождение. В зависимости от игрового процесса могут сохраняться:

- Текущий регион и положение персонажа внутри игрового мира.
- Этап задания, собранные Осколки Континуума и региональный прогресс.
- Уровень, опыт, здоровье, инвентарь и припасы персонажа.
- Уровни улучшения оружия и брони.
- Состояние локальных вражеских столкновений, необходимое для восстановления игры.
- Время сохранения.
- Настройки приложения, например выбранный язык и расположение виртуального джойстика.

Это игровые данные, а не учётная запись игрока и не сведения о его реальном местоположении. Текущая версия игры не запрашивает имя, адрес электронной почты, номер телефона или другие данные профиля.

## 3. Сбор, передача и раскрытие данных

Текущая реализация:

- Не создаёт учётные записи и не выполняет аутентификацию игроков.
- Не отправляет игровые данные на сервер разработчика.
- Не использует облачную синхронизацию или удалённые резервные копии.
- Не содержит рекламных, аналитических, отслеживающих SDK или SDK атрибуции.
- Не выполняет встроенные покупки и не обращается к платным API.
- Не передаёт локальные сохранения третьим лицам.

Проверка манифеста отладочного APK в Run #178 подтвердила отсутствие разрешения Android `INTERNET`. Это подтверждение относится только к проверенной отладочной сборке. Перед выпуском необходимо повторно проверить окончательный производственный APK.

Магазин приложений, операционная система Android и производитель устройства могут обрабатывать сведения в соответствии со своими собственными политиками при загрузке или запуске приложения. Такая обработка платформой не относится к собственной обработке данных приложением.

## 4. Хранение, срок хранения и удаление

Игровые данные и настройки хранятся локально в памяти приложения Android. Они сохраняются, пока приложение установлено и его данные не были очищены.

Игрок может удалить локальные данные через настройки Android, очистив хранилище приложения ETERNIA, либо удалив приложение. Очистка хранилища или удаление приложения может привести к безвозвратной потере сохранённого прогресса. В текущей версии нет восстановления через учётную запись или облако.

## 5. Безопасность

Приложение использует изолированное хранилище Android и проверяет локальные файлы сохранений перед применением игровых данных. Основное сохранение и резервная копия используются для снижения риска потери прогресса при повреждении или неполной записи файла. Эти меры не гарантируют абсолютную защиту от потери данных или доступа скомпрометированного либо рутированного устройства.

## 6. Дети и возрастной рейтинг

До отправки приложения в магазин издатель должен подтвердить целевую аудиторию, возрастной рейтинг и применимые требования к приложениям для детей. Тот факт, что текущая автономная игра не собирает данные профиля, сам по себе не определяет применимые требования к возрастному рейтингу и конфиденциальности детей.

## 7. Изменения политики

Издатель должен обновить политику, если изменится обработка данных, в том числе при добавлении сетевых функций, учётных записей, облачных сохранений, аналитики, рекламы, покупок или сторонних SDK. Любая такая функция требует отдельной проверки конфиденциальности и безопасности до выпуска.

## 8. Контакты

По вопросам конфиденциальности обращайтесь:

**Издатель:** [Укажите юридическое наименование издателя/разработчика]  
**Контакт по вопросам конфиденциальности:** [Укажите действующий адрес электронной почты]  
**Почтовый адрес (если требуется):** [Укажите юридически надлежащий контактный адрес издателя]

Не публикуйте этот проект, пока в нём остаются незаполненные поля.

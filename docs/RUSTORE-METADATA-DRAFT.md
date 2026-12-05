# ETERNIA — RuStore Listing Metadata Draft

> **Status:** Draft for owner review only. Not a submission-ready listing. Confirm the final publisher account, release version, age/content questionnaire, platform character limits and store policy requirements before entering this metadata in RuStore.

## App identity

| Field | Draft value | Owner action |
|---|---|---|
| App title | ETERNIA (7 characters) | Confirm final brand spelling; RuStore limit is 30 characters |
| Package | `com.eternia.game` | Owner-confirmed Android package identity; recheck exact match during production-signed APK audit |
| Current engineering version | 0.0.1 / version code 1 | Set release version after signing/release freeze |
| Category | Role-playing / Adventure | Select from current RuStore game categories and required in-game content labels; owner must confirm |
| Monetization | No ads / no in-app purchases in current implementation | Recheck final APK |
| Network | Offline single-player; no account or cloud service | Recheck final APK manifest |
| Languages | English and Russian | Confirm store listing language coverage |
| Publisher | [Legal publisher name] | Required |
| Support contact | [Monitored support email] | At least one developer contact field is required: email, VK group or website; owner must supply a monitored option |
| Privacy policy | [Publicly accessible approved policy URL] | Publish approved policy; do not use the internal draft URL |

## English listing

**Short description**

Explore five fractured realms in an offline action RPG.

Character count: 55 / 80 maximum.

**Full description**

Character count: approximately 1,050 / 4,000 maximum (under the 2,000-character shortened view).

ETERNIA is an offline single-player journey across five fractured realms. Meet regional guides, face the creatures of the rifts, gather the light of the Continuum and reopen the paths between worlds.

Explore five distinct regions:
- Verdant Reach — woodland trails and ancient roots.
- Frostveil — frozen crossings and towering ice.
- Ashen Dominion — scorched ground and awakening fire.
- Drowned Expanse — flooded roads and forgotten ruins.
- Celestial Divide — floating isles beneath a fractured starfield.

Build your journey through:
- Touch movement and responsive landscape controls.
- Regional guide encounters and localized dialogue.
- Melee combat, enemy pursuit and recovery.
- Quests, regional gates and collectible Continuum Shards.
- Character levels, experience and Field Rations.
- Weapon and armour upgrades using collected resources.
- Local save and recovery so you can continue your journey on the same device.

ETERNIA currently supports English and Russian. It is designed to play offline and does not require a player account.

**Proposed optional search tags (owner to confirm; RuStore allows up to five)**
- Offline
- Role-playing
- Fantasy
- Adventure
- Single-player

**Feature bullets**
- Five procedural regional environments.
- Offline single-player gameplay.
- Local save and recovery.
- English and Russian language support.
- Combat, quests, progression and equipment upgrades.

## Русский вариант

**Краткое описание**

Исследуйте пять расколотых миров в автономной ролевой игре.

**Полное описание**

Количество символов: примерно 1 093 / 4 000 максимум (меньше сокращённого представления в 2 000 символов).

ETERNIA — это автономное одиночное приключение в пяти расколотых мирах. Встречайте региональных проводников, сражайтесь с существами разломов, собирайте свет Континуума и открывайте пути между мирами.

Исследуйте пять разных регионов:
- Verdant Reach — лесные тропы и древние корни.
- Frostveil — замёрзшие переправы и ледяные шпили.
- Ashen Dominion — выжженная земля и пробуждающийся огонь.
- Drowned Expanse — затопленные дороги и забытые руины.
- Celestial Divide — парящие острова под расколотым звёздным небом.

Развивайте своё путешествие:
- Сенсорное управление и адаптивный горизонтальный интерфейс.
- Встречи с региональными проводниками и локализованные диалоги.
- Ближний бой, преследование врагами и восстановление после поражения.
- Задания, региональные врата и осколки Континуума.
- Уровни персонажа, опыт и полевые припасы.
- Улучшение оружия и брони за собранные ресурсы.
- Локальное сохранение и восстановление прогресса на том же устройстве.

В текущей версии ETERNIA поддерживает английский и русский языки. Игра рассчитана на автономный режим и не требует учётной записи.

**Краткие особенности**
- Пять процедурно оформленных регионов.
- Автономная одиночная игра.
- Локальное сохранение и восстановление.
- Поддержка английского и русского языков.
- Бои, задания, развитие персонажа и улучшение экипировки.

## Verified RuStore listing and upload requirements

The official RuStore publishing guide currently specifies:

- App name: maximum 30 characters.
- Short description: maximum 80 characters.
- Detailed description: maximum 4,000 characters; account for the fact that the user may initially see a shortened 2,000-character view.
- Up to five optional search tags.
- For games, select the applicable in-game content labels and an age rating; do not infer the rating from the game's genre or difficulty.
- Mobile app icon: 512×512 PNG or JPG, maximum 3 MB, with a fully filled background and no transparent/unfilled outer edge.
- Phone screenshots are required; upload at least three. If separate tablet screenshots are provided, upload at least three for that device type. Supported screenshot formats are PNG/JPG; phone images up to 3 MB, tablet images up to 5 MB; recommended aspect ratio 16:9.
- The APK must be digitally signed. For updates, the signature and package must match the previous version and the version number must increase. The first package name must be unique.
- At least one developer contact method is required: email, VK group or website.
- Complete data-safety and sensitive-permission declarations. All uploaded files are checked; prohibited permissions can block moderation.
- RuStore's developer guidance says moderation usually takes up to seven days; allow for review and any requested changes.

These are current published requirements and must be rechecked in the Console at submission time.

**Validated Android compatibility:** Run #193's exported debug APK manifest audit confirms minimum SDK 24 (Android 7.0) and target SDK 36. Run #196's manifest audit verifies Android `appCategory=game`, `isGame=true` and landscape orientation; this classification is the Android 16 large-screen game exception. The Android manifest audit in the workflow now asserts both values so they cannot drift silently. The final production-signed APK must be checked again.

## Screenshot capture plan (after the 24:00 IST physical acceptance)

RuStore requires at least three phone screenshots. The game is landscape-only, so use horizontal captures with a consistent aspect ratio and ensure all screenshots show the actual current game build (not mockups or fabricated UI).

Proposed phone set:
1. Verdant Reach — player, regional guide and woodland environment.
2. Frostveil or Ashen Dominion — active encounter/combat and distinct regional environment.
3. Celestial Divide — exploration and the five-region visual identity.
4. Inventory — resources, equipment tiers and upgrade costs (optional additional screenshot).
5. Quest Journal — regional objective and progress (optional additional screenshot).

If a separate tablet screenshot set is submitted, capture at least three real tablet screenshots as well. Capture only after the owner completes the physical acceptance session and the final candidate build is confirmed. Current final store icon and screenshots remain pending.

## Age-rating questionnaire preparation (not a rating decision)

The current source/build supports the following factual review notes for the owner completing RuStore's age/content questionnaire:

- Fantasy melee combat and enemy encounters are present.
- Current visuals are procedural and do not depict blood or gore.
- Fantasy peril, hostile creatures and darker regional environments are present.
- No sexual content, nudity, gambling, alcohol, tobacco or recreational-drug content is implemented.
- No user-generated content, online chat, multiplayer interaction, account system, advertising or in-app purchases are implemented.
- The game has no network permission in the validated APK.

These notes are not an age-rating recommendation. The owner must inspect the final visual/audio build, complete RuStore's current questionnaire and choose the rating/content labels. Any future art, audio, dialogue or monetization change requires this review to be repeated.

## Store submission fields still requiring owner confirmation

- Legal publisher/developer identity and support contact.
- Release version name and version code; package identity `com.eternia.game` is owner-confirmed and must be preserved.
- RuStore account ownership and signing/upload credentials.
- Age rating/content questionnaire and target audience.
- Store category and all current text/asset character limits.
- Approved public privacy-policy URL; the bilingual engineering draft is not a public legal policy.
- Final app icon/adaptive icon, phone/tablet screenshots and any required promotional graphics.
- Content-rights declarations and confirmation that all final art/audio assets are original or appropriately licensed.
- Final production-signed APK and post-signing manifest/package/checksum verification.

No age rating, legal identity, content-rights declaration, signing credential or final production version has been invented in this draft.


## Official RuStore references

- Publishing and app-card requirements: https://www.rustore.ru/help/en/developers/publishing-and-verifying-apps/app-publication
- Age ratings: https://www.rustore.ru/help/en/developers/publishing-and-verifying-apps/app-publication/new-version-app/age-restrictions
- Listing review guidance: https://www.rustore.ru/developer/en/blog/app-listing-in-rustore-what-to-check-before-moderation
- Moderation overview: https://www.rustore.ru/developer/en/blog/moderation-in-rustore-requirements-timelines-and-review-stages

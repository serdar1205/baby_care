# Ene Mahri App API — для мобильщика

Папка Bruno: `back/bruno/ene-mahri-app`

Открой в Bruno → окружение Local / Production.

## Новое приложение — обязательные пути

| Что | Запрос |
|---|---|
| Force update | `GET /api/v2/app-version?platform=android\|ios&version=1.0.0` |
| OTP запрос | `POST /api/v2/auth/request-otp` `{ "phone" }` |
| OTP вход/регистрация | `POST /api/v2/auth/verify-otp` `{ "phone", "code" }` |
| Категории корня | `GET /api/v2/article-categories/roots` |
| Категории main | `GET /api/v2/article-categories/main` |
| Подкатегории | `GET /api/v2/article-categories/{id}/children` |
| Баннеры категории | `GET /api/v2/article-categories/{id}/banners` |
| Статьи категории | `GET /api/v2/articles?category_id=` |

В `roots` / `main` / `children` в `data` бывают `item_type: "category"` и `item_type: "banner"`.
В `children` и `articles` есть `meta.banners` (слайдер).

## Не использовать в новом приложении

- `POST /api/login` — пароль (старые приложения)
- `POST /api/register` — пароль (старые приложения)
- `GET /api/article-categories/...` без `v2` — без рекламных баннеров

## Общее (без версии)

login-legacy, profile, refresh, logout, slides, new-articles, media, payments, promo — пути `/api/...` без изменений.

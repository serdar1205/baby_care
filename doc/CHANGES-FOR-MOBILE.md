# Что изменилось в API приложения (для мобильщика)

Кратко: **старые пути `/api/...` не ломаем**. Новое приложение берёт **новые фичи через `/api/v2/...`**.

Bruno-коллекция: `back/bruno/ene-mahri-app` (там уже всё под новое приложение).

---

## 1. Не трогать (как было)

Эти эндпоинты **не менялись**:

| Метод | Путь |
|---|---|
| POST | `/api/login` |
| POST | `/api/register` |
| POST | `/api/refresh` |
| POST | `/api/logout` |
| GET/PATCH | `/api/profile` |
| GET | `/api/slides` |
| GET | `/api/new-articles` |
| GET | `/api/new-media-videos` |
| GET | `/api/articles/{id}` |
| POST | `/api/articles/{id}/read` |
| POST | `/api/articles/{id}/like` |
| GET | `/api/articles/search` |
| GET | `/api/media/...`, `/api/media-files/...` |
| GET | `/api/stream/...` |
| подписка / промо / платежи | `/api/subscription-plans`, `/api/promo-codes/...`, `/api/payment/...` |

Парольный login/register — **только для старых сборок**. В новом приложении их **не использовать**.

Также старые пути категорий **остались без баннеров** (как раньше):

| Метод | Путь | Ответ |
|---|---|---|
| GET | `/api/article-categories/roots` | только категории |
| GET | `/api/article-categories/main` | только категории |
| GET | `/api/article-categories/{id}/children` | только категории |
| GET | `/api/articles?category_id=` | только статьи, **без** `meta.banners` |

---

## 2. Новые эндпоинты — брать эти в НОВОМ приложении

### 2.1. Версия приложения / force update

```
GET /api/v2/app-version?platform=android|ios&version=1.0.0
```

Auth: нет

Ответ:
```json
{
  "success": true,
  "data": {
    "platform": "android",
    "current_version": "1.0.0",
    "required_version": "1.2.0",
    "update_available": true,
    "force_update": true
  }
}
```

- `force_update: true` → блокировать приложение, требовать обновление
- `update_available: true` и `force_update: false` → мягко предложить обновиться

---

### 2.2. Вход / регистрация по OTP (вместо пароля)

**Шаг 1 — запросить код:**
```
POST /api/v2/auth/request-otp
Body: { "phone": "+9936..." }
```

Ответ:
```json
{
  "success": true,
  "message": "...",
  "delivery": "sms",
  "delivery_message": null
}
```

- `delivery: "sms"` — код ушёл в SMS (можно слушать SMS / OTP autofill)
- `delivery: "manual"` — SMS не ушла, код в админке; `delivery_message` — текст для пользователя

**Шаг 2 — проверить код (вход или регистрация):**
```
POST /api/v2/auth/verify-otp
Body: { "phone": "+9936...", "code": "123456" }
```

Ответ как у login, плюс `is_new`:
```json
{
  "success": true,
  "data": {
    "user": { "...": "..." },
    "token": "eyJ...",
    "token_type": "bearer",
    "expires_in": 3600,
    "is_new": true
  }
}
```

- `is_new: true` — номер новый, пользователь создан
- `is_new: false` — существующий пользователь вошёл
- JWT в `data.token`, refresh — cookie `refresh_token` (как у старого login)

---

### 2.3. Категории с рекламными баннерами в ленте

```
GET /api/v2/article-categories/roots
GET /api/v2/article-categories/main
GET /api/v2/article-categories/{id}/children   ← нужен JWT + подписка
```

**Главное отличие от старого API:** в `data` смешанный список. Смотри поле `item_type`.

Пример:
```json
{
  "success": true,
  "data": [
    {
      "item_type": "category",
      "id": 1,
      "title": "...",
      "image": "http://...",
      "order": 0,
      "category_id": null
    },
    {
      "item_type": "category",
      "id": 2,
      "title": "..."
    },
    {
      "item_type": "category",
      "id": 3,
      "title": "..."
    },
    {
      "item_type": "category",
      "id": 4,
      "title": "..."
    },
    {
      "item_type": "banner",
      "id": 10,
      "image": "http://...",
      "link_type": "article",
      "link": "babejigim://article/55",
      "article_id": 55,
      "deeplink": "babejigim://article/55",
      "sort_order": 0
    }
  ]
}
```

Правила UI:
1. Если `item_type == "category"` → открывать категорию как раньше
2. Если `item_type == "banner"`:
   - `link_type == "article"` → открыть статью по `article_id` / `deeplink` (`babejigim://article/{id}`)
   - `link_type == "url"` → открыть внешний `link`
3. Баннер вставляется **после каждых 4 категорий** (если в админке есть активные ad-баннеры)

У `children` дополнительно:
```json
"meta": {
  "banners": [
    { "id": 1, "image": "http://...", "sort_order": 0 }
  ]
}
```
Это **слайдер описания** родительской категории (не реклама в ленте).

---

### 2.4. Отдельный эндпоинт слайдера категории

```
GET /api/v2/article-categories/{id}/banners
Auth: JWT + подписка
```

Тот же список, что в `meta.banners`.

---

### 2.5. Список статей категории + слайдер

```
GET /api/v2/articles?category_id={id}
Auth: JWT + подписка
```

```json
{
  "success": true,
  "data": [ { "id": 1, "title": "...", "is_liked": 0 } ],
  "meta": {
    "banners": [
      { "id": 1, "image": "http://...", "sort_order": 0 }
    ]
  }
}
```

Старый `GET /api/articles?category_id=` — без `meta.banners`.

---

## 3. Что делать в новом приложении (чеклист)

1. При старте → `GET /api/v2/app-version`
2. Авторизация → только OTP (`request-otp` → `verify-otp`), **не** login/register по паролю
3. Главная / категории → только `/api/v2/article-categories/...`
4. Список статей категории → `/api/v2/articles?category_id=`
5. В ленте категорий парсить `item_type` (`category` | `banner`)
6. Показывать `meta.banners` как слайдер (если массив не пустой)
7. Остальное (профиль, медиа, платежи, like/read) — старые `/api/...` пути

---

## 4. Частые ошибки

| Ошибка | Почему |
|---|---|
| «Баннеров нет» | Смотришь `/api/...` без `v2` |
| Краш на списке категорий | Не проверяешь `item_type`, ждёшь что каждый элемент — категория |
| Нет OTP | Бьёшь в `/api/login` вместо `/api/v2/auth/...` |
| Нет `meta.banners` | Берёшь `/api/articles` вместо `/api/v2/articles` |

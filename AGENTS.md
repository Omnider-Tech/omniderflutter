# Agent notes — omniderflutter

## Amaç

pub.dev paketi **`omnider`**: Flutter / Dart client for Omnider REST. Mobil + desktop Flutter uygulamalarında kullanılır (`omnidermobil` ayrı ürün uygulamasıdır; bu paket genel SDK’dır).

## Bağımsızlık

- Diğer Omnider SDK’lara path/git dependency yok.
- `omnidermobil` bu paketi path ile bağlayabilir; tersine SDK mobil app koduna bağlanmaz.

## Kimlik

| | |
|--|--|
| pub.dev | `omnider` |
| Dart | `>=3.3.0 <4.0.0` |
| Flutter | `>=3.19.0` |
| HTTP | `package:http` (veya eşdeğeri) |
| Base URI | `https://rest.omnider.com` |

## Superpowers

Orta/büyük işlerde brainstorm → plan → TDD. Küçük fix’te atlanabilir.

## Kaynak gerçek

- `omniderweb2` API reference
- `omniderrest/routes/`

## Hedef klasör yapısı

```
omniderflutter/
  lib/
    omnider.dart               # export barrel
    src/
      client.dart
      http/http_client.dart
      errors.dart
      resources/
        contacts.dart
        conversations.dart
        emails.dart
        …
  test/
  pubspec.yaml
  README.md
  AGENTS.md
```

## Responses (v1)

- JSON → **`Map<String, dynamic>`** (ve listeler).
- Ağır freezed/DTO modeli zorunlu değil; gerekirse sonra eklenir.
- Hafif typed getter’lar opsiyonel; v1’de map yeterli.

```dart
final res = await omnider.contacts.list(page: 1);
final id = (res['data'] as List).first['id'];
```

## Resource sırası

Http/Auth/Errors → Contacts → Conversations (+ send) → Emails → kalanlar.

## Kurallar

- `flutter analyze` / testleri bozma.
- Platform channel gerekmez; saf HTTP client.
- UI widget’ı bu paketin işi değil.

## Commit

Kullanıcı istemeden commit/push yok.

## Integration tests

- Secrets: gitignored `.env` (see `.env.example`). Never commit tokens.
- Vars: `OMNIDER_BASE_URI`, `OMNIDER_API_TOKEN`, `OMNIDER_REFRESH_TOKEN`.
- Live tests skip when those vars are unset.

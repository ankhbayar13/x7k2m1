# Дээрмийн серверийн хамгаалалт (санал, ХЭРЭГЖҮҮЛЭЭГҮЙ)

bal.js нь хохирогчийн утсан дээр дээрмийг хязгаарладаг (≤15%, нөөцийн 50% хамгаалагдсан, 8 цагийн бамбай, өдөрт 3).
Гэхдээ өөрчилсөн клиент `raid/{uid}` баримтад хогийн бичлэг их хэмжээгээр бичиж болно. Үүнийг серверт хаах санал:

```
match /raid/{uid} {
  allow read: if request.auth != null && request.auth.uid == uid;
  allow create, update: if request.auth != null
    && request.resource.data.lt == request.time.toMillis()   // эсвэл serverTimestamp ашиглана
    && request.resource.data.log.size() <= 50
    && (resource == null || request.time.toMillis() - resource.data.lt > 8 * 3600 * 1000);
}
```

Илүү найдвартай нь: дээрмийг Cloud Function (сервер) тооцоолох. Firebase-ийн rules-ийг өөрчлөх нь бүх тоглогчид шууд нөлөөлдөг тул эзний зөвшөөрөлгүйгээр хийхгүй.

## 3v3 хамгаалагчийн Эло (эзэн зөвшөөрсөн 2026-12-19)

Firebase Console → Firestore Database → Rules. `match /databases/{database}/documents {` дотор, бусад `match`-уудын хажууд энэ блокийг НЭМНЭ (одоо байгаа мөрийг өөрчлөхгүй):

```
    match /taHit/{uid}/h/{hid} {
      allow read, delete: if request.auth != null && request.auth.uid == uid;
      allow create: if request.auth != null
        && request.auth.uid != uid
        && hid == request.auth.uid + '_' + string(math.floor(request.time.toMillis() / 86400000))
        && request.resource.data.keys().hasOnly(['from', 'd'])
        && request.resource.data.from == request.auth.uid
        && request.resource.data.d is int
        && request.resource.data.d >= -40 && request.resource.data.d <= 40;
    }
```

- Шинэ цуглуулга тул одоогийн тоглоом өөрчлөгдөхгүй.
- Нэг дайрагч нэг хамгаалагчид өдөрт 1 бичлэг, ±40-өөс хэтрэхгүй.
- Буцаах: энэ блокийг устгаад Publish.
- Клиентийн хэсэг (bal.js 7з2) тоглоом live болсон үед л ажиллана.

## Кланы дайны оноо (ctm) — заль хийхийг хаах

Одоо тоглогчийн утас өөрийн оноог шууд бичдэг тул өөрчилсөн клиент 100% бичиж чадна.
Доорх дүрэм: зөвхөн өөрийн бичлэгээ, зөвхөн энэ (эсвэл өнгөрсөн) 7 хоногт, дайны өдөр бүрт довтолгоо ≤ 3, хохирол ≤ 100%.

1. `match /databases/{database}/documents {` мөрийн шууд доор энэ функцийг нэмнэ:

```
    function ctmWar(v) { return v is int && v >= 0 && v <= 310000 && v % 100000 <= 10000; }
```

2. Хэрэв `match /ctm/{id}` блок аль хэдийн байгаа бол түүнийг бүхэлд нь доорхоор солино, байхгүй бол нэмнэ:

```
    match /ctm/{id} {
      allow read: if request.auth != null;
      allow delete: if false;
      allow create, update: if request.auth != null
        && request.resource.data.w is int
        && id == string(request.resource.data.w) + '_' + request.auth.uid
        && request.resource.data.w >= math.floor((request.time.toMillis() - 1704038400000) / 604800000) - 1
        && request.resource.data.w <= math.floor((request.time.toMillis() - 1704038400000) / 604800000)
        && request.resource.data.keys().hasOnly(['w', 'c', 'n', 's', 'd', 't'])
        && request.resource.data.d is list && request.resource.data.d.size() == 7
        && ctmWar(request.resource.data.d[4]) && ctmWar(request.resource.data.d[5]) && ctmWar(request.resource.data.d[6]);
    }
```

3. Publish. Буцаах: хуучин блокоо буцааж тавиад Publish.

## Админ, хамгаалалт, модераци (2026-12-18)

Одоо «админ мөн эсэх»-ийг зөвхөн утас шалгадаг. Өөрчилсөн клиенттэй хүн зарлал, бэлэг бичих, бусдын хадгалалт уншиж болзошгүй.
Доорх дүрмүүд үүнийг серверт шалгана: зөвхөн `ankhbayarbatzorig13@gmail.com` имэйлээр нэвтэрсэн хүн админ.

Firebase Console → Firestore Database → Rules дээр:

1. `match /databases/{database}/documents {` мөрийн шууд доор энэ функцуудыг нэмнэ:

```
    function isAdmin() { return request.auth != null && request.auth.token.email == 'ankhbayarbatzorig13@gmail.com'; }
    function modOf(u) { return get(/databases/$(database)/documents/mod/$(u)).data; }
    function notMuted() {
      return !exists(/databases/$(database)/documents/mod/$(request.auth.uid))
        || (modOf(request.auth.uid).get('mu', 0) < request.time.toMillis() && modOf(request.auth.uid).get('bu', 0) < request.time.toMillis());
    }
```

2. Доорх блокуудыг нэмнэ. Ижил нэртэй (`match /ann/...`, `match /gifts/...`, `match /chat/...`, `match /saves/...`) блок аль хэдийн байгаа бол хуучныг нь бүхэлд нь эдгээрээр солино:

```
    match /ann/{id} {
      allow read: if request.auth != null;
      allow write: if isAdmin();
    }
    match /gifts/{id} {
      allow read: if request.auth != null;
      allow write: if isAdmin();
    }
    match /saves/{uid} {
      allow read: if request.auth != null && (request.auth.uid == uid || isAdmin());
      allow write: if request.auth != null && request.auth.uid == uid;
    }
    match /chat/{id} {
      allow read: if request.auth != null;
      allow update: if false;
      allow delete: if isAdmin() || (request.auth != null && resource.data.uid == request.auth.uid);
      allow create: if request.auth != null && notMuted()
        && request.resource.data.uid == request.auth.uid
        && request.resource.data.keys().hasOnly(['uid', 'n', 'lv', 'sp', 'ti', 'tc', 'im', 'm', 't'])
        && request.resource.data.m is string && request.resource.data.m.size() >= 1 && request.resource.data.m.size() <= 120
        && (!('im' in request.resource.data) || request.resource.data.im.size() < 9100)
        && request.resource.data.t == request.time;
    }
    match /mod/{uid} {
      allow read: if request.auth != null && (request.auth.uid == uid || isAdmin());
      allow write: if isAdmin();
    }
    match /rep/{id} {
      allow read, delete: if isAdmin();
      allow update: if false;
      allow create: if request.auth != null
        && request.resource.data.from == request.auth.uid
        && request.resource.data.keys().hasOnly(['from', 'fp', 'tg', 'tp', 'tn', 'm', 'im', 'mid', 'room', 't'])
        && request.resource.data.m is string && request.resource.data.m.size() <= 120
        && request.resource.data.im is string && request.resource.data.im.size() < 9100
        && request.resource.data.t == request.time;
    }
    match /errs/{id} {
      allow read, delete: if isAdmin();
      allow update: if false;
      allow create: if request.auth != null
        && request.resource.data.u == request.auth.uid
        && request.resource.data.keys().hasOnly(['u', 'v', 'm', 's', 'k', 'p', 'd', 't'])
        && request.resource.data.m is string && request.resource.data.m.size() <= 200
        && request.resource.data.s is string && request.resource.data.s.size() <= 600
        && request.resource.data.t == request.time;
    }
```

3. Одоо байгаа `match /lb/{...}`, `match /clans/{...}`, `match /names/{...}` блок бүрийн дотор нэг мөр нэмнэ (админ муу нэр, хуучин бичлэг устгах):

```
      allow delete: if isAdmin();
```

4. Publish.

Анхаарах:
- Rules дотор `match /{document=**}` гэсэн бүх зүйлийг зөвшөөрдөг мөр байвал дээрх бүх хамгаалалт хүчингүй болно. Байгаа эсэхийг шалгаад, байвал зургийг нь илгээнэ үү, хамтдаа засна.
- Нэмэлт хамгаалалт: админ имэйл баталгаажсан (Google-ээр нэвтэрсэн) бол `isAdmin()` дотор `&& request.auth.token.email_verified == true` нэмж болно. Имэйл+нууц үгээр бүртгүүлээд баталгаажуулаагүй бол нэмэхгүй (өөрөө орж чадахгүй болно).
- Кланы чат, Supabase чат дээрх «чат хаах» нь одоогоор зөвхөн утсан дээр ажиллана (сервер шалгахгүй).
- Дүрэм нэмэхээс өмнө: гомдол, алдааны бүртгэл, хаах товч «permission» алдаа өгнө. Тоглоом эвдрэхгүй.
- Буцаах: хуучин дүрмээ хуулж хадгалаад, асуудал гарвал буцааж тавиад Publish.


## 3v3 Багийн арена: Эло, Топ хуурахаас хамгаалах (ta3) — эзэн өөрөө нэмнэ

Одоо 3v3-ийн бичлэг `duel/ta_<uid>` дээр байдаг, дүрэм нь зөвхөн «өөрийн uid» эсэхийг шалгадаг тул өөрчилсөн апп ямар ч Эло бичиж Топ 1 болно.
Шинэ клиент `ta3/{uid}` цуглуулгыг ашиглана. Энэ дүрэм нэмэгдээгүй бол ta3-ийг уншиж чадахгүй тул автоматаар хуучин `duel` руу буцна (тоглоом эвдрэхгүй).
Дүрэм нэмсний дараа: нэг бичилтэд Эло ≤ 45 × (шинэ тулаан) + хамгаалалтын өсөлт (өдөрт ≤ 40), өдөрт ≤ 10 тулаан, устгаж дахин эхлэхийг хориглоно. Анхны бичлэг Эло ≤ 2500.
Бүрэн хамгаалалт биш (тулааны дүнг сервер тооцдоггүй), гэхдээ хуурагч өдөрт ~450 Элогоос илүү өсгөж чадахгүй, Топ шагналын өмнө шалгахад хялбар болно.

1. `match /databases/{database}/documents {` мөрийн шууд доор энэ 3 функцийг нэмнэ:

```
    function ta3Day() { return math.floor((request.time.toMillis() + 28800000) / 86400000); }
    function ta3Base(d, uid) {
      return d.u == uid && d.g == 't'
        && d.er is int && d.er >= 0
        && d.mn is int && d.mn >= 0
        && d.mi is int && d.mp is int
        && d.mp == (d.mn > 0 ? d.er : 0)
        && d.sc == d.mi * 1000000 + d.mp
        && d.dd is int && d.dd >= ta3Day() - 1 && d.dd <= ta3Day() + 1
        && d.dc is int && d.dc >= 0 && d.dc <= 10
        && d.hg is int && d.hg >= 0 && d.hg <= 40
        && d.t is int && d.t <= request.time.toMillis() + 120000;
    }
    function ta3Step(d, o) {
      return (d.mi == o.mi
          && d.mn >= o.mn && d.mn <= o.mn + 10
          && (d.dd == o.dd ? (d.dc == o.dc + (d.mn - o.mn) && d.hg >= o.hg) : (d.dd > o.dd && d.dc <= d.mn - o.mn))
          && d.er - o.er <= 45 * (d.mn - o.mn) + (d.dd == o.dd ? d.hg - o.hg : d.hg))
        || (d.mi > o.mi
          && d.mn <= 10
          && d.er <= 1000 + (o.er - 1000) / 2 + 1 + 45 * d.mn);
    }
```

2. Бусад `match`-уудын хажууд энэ блокийг нэмнэ (одоо байгаа мөрийг өөрчлөхгүй):

```
    match /ta3/{uid} {
      allow read: if request.auth != null;
      allow delete: if false;
      allow create: if request.auth != null && request.auth.uid == uid
        && ta3Base(request.resource.data, uid)
        && request.resource.data.er <= 2500;
      allow update: if request.auth != null && request.auth.uid == uid
        && ta3Base(request.resource.data, uid)
        && ta3Step(request.resource.data, resource.data);
    }
```

3. Publish. Буцаах: блок ба функцийг устгаад Publish (клиент өөрөө duel руу буцна).
- Одоогийн тоглогчдын Эло, Топ байр хэвээр шилжинэ (2500 хүртэл).
- Топ 50 шинэ цуглуулгаас уншина: тоглогч бүр аренад орох үед жагсаалтад нэмэгдэнэ.

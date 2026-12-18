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

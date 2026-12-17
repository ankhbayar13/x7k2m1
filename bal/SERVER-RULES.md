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

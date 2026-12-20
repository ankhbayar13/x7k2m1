/* bal/sumfit.js — «Баатар худалдаж авах» цонх утсанд бүтэн багтана (доод 1/5 товч харагдана). Бүх тоглогчид (index.html); /bal/ дээр post.js-ээр давхар ачаалагдах ч нэг л удаа ажиллана.
   Шалтгаан: цонхны хайрцаг 82vh өндөртэй, зураг 92vh-аар хэмжигдэж, дээр нь «Үнэгүй дуудлага» мөр нэмэгдэхэд доод хэсэг дэлгэцээс гарч байсан.
   Засвар: зургийг боломжит өндөрт тааруулж жижигрүүлнэ (үнэгүй мөр байвал түүний зайг хасна); багтахгүй бол гүйлгэнэ. */
(function(){
  if(window.__sumfit) return; window.__sumfit = 1;
  var st = document.createElement('style'); st.id = 'sumfitcss';
  st.textContent =
    '#modal .box:has(#sumimg){width:min(440px,97vw,calc(79vh*941/1672))!important;width:min(440px,97vw,calc(79dvh*941/1672))!important;'+
      'max-height:82vh!important;max-height:82dvh!important;overflow-y:auto!important;overflow-x:hidden!important;-webkit-overflow-scrolling:touch}'+
    '#modal .box:has(.card+#sumimg){width:min(440px,97vw,calc((79vh - 92px)*941/1672))!important;width:min(440px,97vw,calc((79dvh - 92px)*941/1672))!important}'+
    '#modal .box:has(#sumimg)>.card{margin:0 auto 6px!important}';
  document.head.appendChild(st);
})();

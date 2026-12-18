/* bal/pre.js — ЗӨВХӨН тест холбоост. Жинхэнэ тоглогчдын өгөгдөлд юу ч бичихгүй.
   - localStorage: 'bt:' угтвартай тусдаа хадгалалт (анх удаа жинхэнэ хадгалалтаас хуулна)
   - Firebase/Supabase: унших зөвшөөрнө, бичих бүгдийг хоосон болгоно */
(function(){
  window.__BT = 1;
  try{
    var ls = window.localStorage, P = 'bt:', SP = Storage.prototype, g = SP.getItem, s = SP.setItem, r = SP.removeItem;
    SP.getItem = function(k){ if(this !== ls) return g.call(this, k); var v = g.call(this, P+k); if(v !== null) return v; if(g.call(this, P+'~'+k) !== null) return null; var o = g.call(this, k); if(o !== null){ try{ s.call(this, P+k, o); }catch(e){} } return o; };
    SP.setItem = function(k, v){ if(this !== ls) return s.call(this, k, v); try{ r.call(this, P+'~'+k); }catch(e){} return s.call(this, P+k, v); };
    SP.removeItem = function(k){ if(this !== ls) return r.call(this, k); r.call(this, P+k); try{ s.call(this, P+'~'+k, '1'); }catch(e){} };
  }catch(e){}
  window.__btF = function(F){
    var H = Object.assign({}, F), no = async function(){};
    H.setDoc = no; H.updateDoc = no; H.deleteDoc = no;
    H.addDoc = async function(){ return {id: 'bt'+Date.now()}; };
    H.writeBatch = function(){ var b = {set: function(){ return b; }, update: function(){ return b; }, delete: function(){ return b; }, commit: no}; return b; };
    H.runTransaction = async function(db, fn){ var t = {get: function(x){ return F.getDoc(x); }, set: function(){ return t; }, update: function(){ return t; }, delete: function(){ return t; }}; return fn(t); };
    return H;
  };
})();

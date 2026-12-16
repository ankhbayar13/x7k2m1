var Kh=0,nl=1,jh=2;var as=1,Qh=2,Ys=3,Vi=0,$e=1,ze=2,os=0,Un=1,cs=2,il=3,sl=4,tu=5;var ls=100,eu=101,nu=102,iu=103,su=104,ru=200,au=201,ou=202,cu=203,rl=204,al=205,lu=206,hu=207,uu=208,du=209,fu=210,pu=211,mu=212,gu=213,xu=214,Na=0,Ua=1,Fa=2,Ns=3,Oa=4,Ba=5,za=6,Ha=7,fo=0,_u=1,vu=2,oi=0,ol=1,cl=2,ll=3,Hr=4,hl=5,ul=6,dl=7;var fl=300,hs=301,Zs=302,po=303,mo=304,ka=1e3,Ln=1001,Ga=1002,Xe=1003,yu=1004;var kr=1005;var Ue=1006,go=1007;var Zn=1008;var sn=1009,pl=1010,ml=1011,$s=1012,xo=1013,$n=1014,Fn=1015,Sn=1016,_o=1017,vo=1018,us=1020,gl=35902,xl=35899,_l=1021,vl=1022,Jn=1023,Si=1026,bi=1027,Wi=1028,yo=1029,Xi=1030,Mo=1031;var So=1033,Gr=33776,Vr=33777,Wr=33778,Xr=33779,Eo=35840,wo=35841,bo=35842,To=35843,Ao=36196,Ro=37492,Co=37496,Po=37488,Io=37489,qr=37490,Lo=37491,Do=37808,No=37809,Uo=37810,Fo=37811,Oo=37812,Bo=37813,zo=37814,Ho=37815,ko=37816,Go=37817,Vo=37818,Wo=37819,Xo=37820,qo=37821,Yo=36492,Zo=36494,$o=36495,Jo=36283,Ko=36284,Yr=36285,jo=36286;var _r=2300,Va=2301,Ia=2302,Yc=2303,Zc=2400,$c=2401,Jc=2402;var Mu=3200;var Qo=0,Su=1,Ti="",Oe="srgb",vr="srgb-linear",yr="linear",ue="srgb";var La=7680;var Eu=519,wu=512,bu=513,Tu=514,yl=515,Au=516,Ru=517,Ml=518,Sl=519,Cu=35044;var El="300 es",Dn=2e3,Us=2001;function hf(i){for(let t=i.length-1;t>=0;--t)if(i[t]>=65535)return!0;return!1}function uf(i){return ArrayBuffer.isView(i)&&!(i instanceof DataView)}function Fs(i){return document.createElementNS("http://www.w3.org/1999/xhtml",i)}function Pu(){let i=Fs("canvas");return i.style.display="block",i}var _h={},Os=null;function wl(...i){let t="THREE."+i.shift();Os?Os("log",t,...i):console.log(t,...i)}function Iu(i){let t=i[0];if(typeof t=="string"&&t.startsWith("TSL:")){let e=i[1];e&&e.isStackTrace?i[0]+=" "+e.getLocation():i[1]='Stack trace not available. Enable "THREE.Node.captureStackTrace" to capture stack traces.'}return i}function zt(...i){i=Iu(i);let t="THREE."+i.shift();if(Os)Os("warn",t,...i);else{let e=i[0];e&&e.isStackTrace?console.warn(e.getError(t)):console.warn(t,...i)}}function Wt(...i){i=Iu(i);let t="THREE."+i.shift();if(Os)Os("error",t,...i);else{let e=i[0];e&&e.isStackTrace?console.error(e.getError(t)):console.error(t,...i)}}function mr(...i){let t=i.join(" ");t in _h||(_h[t]=!0,zt(...i))}function Lu(i,t,e){return new Promise(function(n,s){function r(){switch(i.clientWaitSync(t,i.SYNC_FLUSH_COMMANDS_BIT,0)){case i.WAIT_FAILED:s();break;case i.TIMEOUT_EXPIRED:setTimeout(r,e);break;default:n()}}setTimeout(r,e)})}var Du={[Na]:Na,[Fa]:za,[Oa]:Oa,[Ns]:Ba,[Ua]:Ua,[za]:Fa,[Ha]:Ha,[Ba]:Ns},ei=class{addEventListener(t,e){this._listeners===void 0&&(this._listeners={});let n=this._listeners;n[t]===void 0&&(n[t]=[]),n[t].indexOf(e)===-1&&n[t].push(e)}hasEventListener(t,e){let n=this._listeners;return n===void 0?!1:n[t]!==void 0&&n[t].indexOf(e)!==-1}removeEventListener(t,e){let n=this._listeners;if(n===void 0)return;let s=n[t];if(s!==void 0){let r=s.indexOf(e);r!==-1&&s.splice(r,1)}}dispatchEvent(t){let e=this._listeners;if(e===void 0)return;let n=e[t.type];if(n!==void 0){t.target=this;let s=n.slice(0);for(let r=0,a=s.length;r<a;r++)s[r].call(this,t);t.target=null}}},Qe=["00","01","02","03","04","05","06","07","08","09","0a","0b","0c","0d","0e","0f","10","11","12","13","14","15","16","17","18","19","1a","1b","1c","1d","1e","1f","20","21","22","23","24","25","26","27","28","29","2a","2b","2c","2d","2e","2f","30","31","32","33","34","35","36","37","38","39","3a","3b","3c","3d","3e","3f","40","41","42","43","44","45","46","47","48","49","4a","4b","4c","4d","4e","4f","50","51","52","53","54","55","56","57","58","59","5a","5b","5c","5d","5e","5f","60","61","62","63","64","65","66","67","68","69","6a","6b","6c","6d","6e","6f","70","71","72","73","74","75","76","77","78","79","7a","7b","7c","7d","7e","7f","80","81","82","83","84","85","86","87","88","89","8a","8b","8c","8d","8e","8f","90","91","92","93","94","95","96","97","98","99","9a","9b","9c","9d","9e","9f","a0","a1","a2","a3","a4","a5","a6","a7","a8","a9","aa","ab","ac","ad","ae","af","b0","b1","b2","b3","b4","b5","b6","b7","b8","b9","ba","bb","bc","bd","be","bf","c0","c1","c2","c3","c4","c5","c6","c7","c8","c9","ca","cb","cc","cd","ce","cf","d0","d1","d2","d3","d4","d5","d6","d7","d8","d9","da","db","dc","dd","de","df","e0","e1","e2","e3","e4","e5","e6","e7","e8","e9","ea","eb","ec","ed","ee","ef","f0","f1","f2","f3","f4","f5","f6","f7","f8","f9","fa","fb","fc","fd","fe","ff"],vh=1234567,gr=Math.PI/180,Bs=180/Math.PI;function Js(){let i=Math.random()*4294967295|0,t=Math.random()*4294967295|0,e=Math.random()*4294967295|0,n=Math.random()*4294967295|0;return(Qe[i&255]+Qe[i>>8&255]+Qe[i>>16&255]+Qe[i>>24&255]+"-"+Qe[t&255]+Qe[t>>8&255]+"-"+Qe[t>>16&15|64]+Qe[t>>24&255]+"-"+Qe[e&63|128]+Qe[e>>8&255]+"-"+Qe[e>>16&255]+Qe[e>>24&255]+Qe[n&255]+Qe[n>>8&255]+Qe[n>>16&255]+Qe[n>>24&255]).toLowerCase()}function ne(i,t,e){return Math.max(t,Math.min(e,i))}function bl(i,t){return(i%t+t)%t}function df(i,t,e,n,s){return n+(i-t)*(s-n)/(e-t)}function ff(i,t,e){return i!==t?(e-i)/(t-i):0}function xr(i,t,e){return(1-e)*i+e*t}function pf(i,t,e,n){return xr(i,t,1-Math.exp(-e*n))}function mf(i,t=1){return t-Math.abs(bl(i,t*2)-t)}function gf(i,t,e){return i<=t?0:i>=e?1:(i=(i-t)/(e-t),i*i*(3-2*i))}function xf(i,t,e){return i<=t?0:i>=e?1:(i=(i-t)/(e-t),i*i*i*(i*(i*6-15)+10))}function _f(i,t){return i+Math.floor(Math.random()*(t-i+1))}function vf(i,t){return i+Math.random()*(t-i)}function yf(i){return i*(.5-Math.random())}function Mf(i){i!==void 0&&(vh=i);let t=vh+=1831565813;return t=Math.imul(t^t>>>15,t|1),t^=t+Math.imul(t^t>>>7,t|61),((t^t>>>14)>>>0)/4294967296}function Sf(i){return i*gr}function Ef(i){return i*Bs}function wf(i){return i>0&&Number.isInteger(i)&&2**Math.round(Math.log2(i))===i}function bf(i){return Math.pow(2,Math.ceil(Math.log(i)/Math.LN2))}function Tl(i){return Math.pow(2,Math.floor(Math.log(i)/Math.LN2))}function Tf(i,t,e,n,s){let r=Math.cos,a=Math.sin,o=r(e/2),c=a(e/2),l=r((t+n)/2),h=a((t+n)/2),d=r((t-n)/2),f=a((t-n)/2),u=r((n-t)/2),p=a((n-t)/2);switch(s){case"XYX":i.set(o*h,c*d,c*f,o*l);break;case"YZY":i.set(c*f,o*h,c*d,o*l);break;case"ZXZ":i.set(c*d,c*f,o*h,o*l);break;case"XZX":i.set(o*h,c*p,c*u,o*l);break;case"YXY":i.set(c*u,o*h,c*p,o*l);break;case"ZYZ":i.set(c*p,c*u,o*h,o*l);break;default:zt("MathUtils: .setQuaternionFromProperEuler() encountered an unknown order: "+s)}}function Al(i){switch(i.constructor){case Uint32Array:return 4294967295;case Uint16Array:return 65535;case Uint8Array:case Uint8ClampedArray:return 255;case Int32Array:return 2147483647;case Int16Array:return 32767;case Int8Array:return 127;default:return}}function Nu(i,t){if(t.constructor===Float32Array)return i;let e=Al(t);if(e===void 0)throw new Error("THREE.MathUtils: Invalid component type.");return Math.max(i/e,-1)}function Uu(i,t){if(t.constructor===Float32Array)return i;let e=Al(t);if(e===void 0)throw new Error("THREE.MathUtils: Invalid component type.");return Math.round(i*e)}var he={DEG2RAD:gr,RAD2DEG:Bs,generateUUID:Js,clamp:ne,euclideanModulo:bl,mapLinear:df,inverseLerp:ff,lerp:xr,damp:pf,pingpong:mf,smoothstep:gf,smootherstep:xf,randInt:_f,randFloat:vf,randFloatSpread:yf,seededRandom:Mf,degToRad:Sf,radToDeg:Ef,isPowerOfTwo:wf,ceilPowerOfTwo:bf,floorPowerOfTwo:Tl,setQuaternionFromProperEuler:Tf,normalize:Uu,denormalize:Nu},Ut=class{static{this.prototype.isVector2=!0}constructor(t=0,e=0){this.x=t,this.y=e}get width(){return this.x}set width(t){this.x=t}get height(){return this.y}set height(t){this.y=t}set(t,e){return this.x=t,this.y=e,this}setScalar(t){return this.x=t,this.y=t,this}setX(t){return this.x=t,this}setY(t){return this.y=t,this}setComponent(t,e){switch(t){case 0:this.x=e;break;case 1:this.y=e;break;default:throw new Error("THREE.Vector2: index is out of range: "+t)}return this}getComponent(t){switch(t){case 0:return this.x;case 1:return this.y;default:throw new Error("THREE.Vector2: index is out of range: "+t)}}clone(){return new this.constructor(this.x,this.y)}copy(t){return this.x=t.x,this.y=t.y,this}add(t){return this.x+=t.x,this.y+=t.y,this}addScalar(t){return this.x+=t,this.y+=t,this}addVectors(t,e){return this.x=t.x+e.x,this.y=t.y+e.y,this}addScaledVector(t,e){return this.x+=t.x*e,this.y+=t.y*e,this}sub(t){return this.x-=t.x,this.y-=t.y,this}subScalar(t){return this.x-=t,this.y-=t,this}subVectors(t,e){return this.x=t.x-e.x,this.y=t.y-e.y,this}multiply(t){return this.x*=t.x,this.y*=t.y,this}multiplyScalar(t){return this.x*=t,this.y*=t,this}divide(t){return this.x/=t.x,this.y/=t.y,this}divideScalar(t){return this.multiplyScalar(1/t)}applyMatrix3(t){let e=this.x,n=this.y,s=t.elements;return this.x=s[0]*e+s[3]*n+s[6],this.y=s[1]*e+s[4]*n+s[7],this}min(t){return this.x=Math.min(this.x,t.x),this.y=Math.min(this.y,t.y),this}max(t){return this.x=Math.max(this.x,t.x),this.y=Math.max(this.y,t.y),this}clamp(t,e){return this.x=ne(this.x,t.x,e.x),this.y=ne(this.y,t.y,e.y),this}clampScalar(t,e){return this.x=ne(this.x,t,e),this.y=ne(this.y,t,e),this}clampLength(t,e){let n=this.length();return this.divideScalar(n||1).multiplyScalar(ne(n,t,e))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this}negate(){return this.x=-this.x,this.y=-this.y,this}dot(t){return this.x*t.x+this.y*t.y}cross(t){return this.x*t.y-this.y*t.x}lengthSq(){return this.x*this.x+this.y*this.y}length(){return Math.sqrt(this.x*this.x+this.y*this.y)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)}normalize(){return this.divideScalar(this.length()||1)}angle(){return Math.atan2(-this.y,-this.x)+Math.PI}angleTo(t){let e=Math.sqrt(this.lengthSq()*t.lengthSq());if(e===0)return Math.PI/2;let n=this.dot(t)/e;return Math.acos(ne(n,-1,1))}distanceTo(t){return Math.sqrt(this.distanceToSquared(t))}distanceToSquared(t){let e=this.x-t.x,n=this.y-t.y;return e*e+n*n}manhattanDistanceTo(t){return Math.abs(this.x-t.x)+Math.abs(this.y-t.y)}setLength(t){return this.normalize().multiplyScalar(t)}lerp(t,e){return this.x+=(t.x-this.x)*e,this.y+=(t.y-this.y)*e,this}lerpVectors(t,e,n){return this.x=t.x+(e.x-t.x)*n,this.y=t.y+(e.y-t.y)*n,this}equals(t){return t.x===this.x&&t.y===this.y}fromArray(t,e=0){return this.x=t[e],this.y=t[e+1],this}toArray(t=[],e=0){return t[e]=this.x,t[e+1]=this.y,t}fromBufferAttribute(t,e){return this.x=t.getX(e),this.y=t.getY(e),this}rotateAround(t,e){let n=Math.cos(e),s=Math.sin(e),r=this.x-t.x,a=this.y-t.y;return this.x=r*n-a*s+t.x,this.y=r*s+a*n+t.y,this}random(){return this.x=Math.random(),this.y=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y}},me=class{constructor(t=0,e=0,n=0,s=1){this.isQuaternion=!0,this._x=t,this._y=e,this._z=n,this._w=s}static slerpFlat(t,e,n,s,r,a,o){let c=n[s+0],l=n[s+1],h=n[s+2],d=n[s+3],f=r[a+0],u=r[a+1],p=r[a+2],v=r[a+3];if(d!==v||c!==f||l!==u||h!==p){let g=c*f+l*u+h*p+d*v;g<0&&(f=-f,u=-u,p=-p,v=-v,g=-g);let m=1-o;if(g<.9995){let _=Math.acos(g),E=Math.sin(_);m=Math.sin(m*_)/E,o=Math.sin(o*_)/E,c=c*m+f*o,l=l*m+u*o,h=h*m+p*o,d=d*m+v*o}else{c=c*m+f*o,l=l*m+u*o,h=h*m+p*o,d=d*m+v*o;let _=1/Math.sqrt(c*c+l*l+h*h+d*d);c*=_,l*=_,h*=_,d*=_}}t[e]=c,t[e+1]=l,t[e+2]=h,t[e+3]=d}static multiplyQuaternionsFlat(t,e,n,s,r,a){let o=n[s],c=n[s+1],l=n[s+2],h=n[s+3],d=r[a],f=r[a+1],u=r[a+2],p=r[a+3];return t[e]=o*p+h*d+c*u-l*f,t[e+1]=c*p+h*f+l*d-o*u,t[e+2]=l*p+h*u+o*f-c*d,t[e+3]=h*p-o*d-c*f-l*u,t}get x(){return this._x}set x(t){this._x=t,this._onChangeCallback()}get y(){return this._y}set y(t){this._y=t,this._onChangeCallback()}get z(){return this._z}set z(t){this._z=t,this._onChangeCallback()}get w(){return this._w}set w(t){this._w=t,this._onChangeCallback()}set(t,e,n,s){return this._x=t,this._y=e,this._z=n,this._w=s,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._w)}copy(t){return this._x=t.x,this._y=t.y,this._z=t.z,this._w=t.w,this._onChangeCallback(),this}setFromEuler(t,e=!0){let n=t._x,s=t._y,r=t._z,a=t._order,o=Math.cos,c=Math.sin,l=o(n/2),h=o(s/2),d=o(r/2),f=c(n/2),u=c(s/2),p=c(r/2);switch(a){case"XYZ":this._x=f*h*d+l*u*p,this._y=l*u*d-f*h*p,this._z=l*h*p+f*u*d,this._w=l*h*d-f*u*p;break;case"YXZ":this._x=f*h*d+l*u*p,this._y=l*u*d-f*h*p,this._z=l*h*p-f*u*d,this._w=l*h*d+f*u*p;break;case"ZXY":this._x=f*h*d-l*u*p,this._y=l*u*d+f*h*p,this._z=l*h*p+f*u*d,this._w=l*h*d-f*u*p;break;case"ZYX":this._x=f*h*d-l*u*p,this._y=l*u*d+f*h*p,this._z=l*h*p-f*u*d,this._w=l*h*d+f*u*p;break;case"YZX":this._x=f*h*d+l*u*p,this._y=l*u*d+f*h*p,this._z=l*h*p-f*u*d,this._w=l*h*d-f*u*p;break;case"XZY":this._x=f*h*d-l*u*p,this._y=l*u*d-f*h*p,this._z=l*h*p+f*u*d,this._w=l*h*d+f*u*p;break;default:zt("Quaternion: .setFromEuler() encountered an unknown order: "+a)}return e===!0&&this._onChangeCallback(),this}setFromAxisAngle(t,e){let n=e/2,s=Math.sin(n);return this._x=t.x*s,this._y=t.y*s,this._z=t.z*s,this._w=Math.cos(n),this._onChangeCallback(),this}setFromRotationMatrix(t){let e=t.elements,n=e[0],s=e[4],r=e[8],a=e[1],o=e[5],c=e[9],l=e[2],h=e[6],d=e[10],f=n+o+d;if(f>0){let u=.5/Math.sqrt(f+1);this._w=.25/u,this._x=(h-c)*u,this._y=(r-l)*u,this._z=(a-s)*u}else if(n>o&&n>d){let u=2*Math.sqrt(1+n-o-d);this._w=(h-c)/u,this._x=.25*u,this._y=(s+a)/u,this._z=(r+l)/u}else if(o>d){let u=2*Math.sqrt(1+o-n-d);this._w=(r-l)/u,this._x=(s+a)/u,this._y=.25*u,this._z=(c+h)/u}else{let u=2*Math.sqrt(1+d-n-o);this._w=(a-s)/u,this._x=(r+l)/u,this._y=(c+h)/u,this._z=.25*u}return this._onChangeCallback(),this}setFromUnitVectors(t,e){let n=t.dot(e)+1;return n<1e-8?(n=0,Math.abs(t.x)>Math.abs(t.z)?(this._x=-t.y,this._y=t.x,this._z=0,this._w=n):(this._x=0,this._y=-t.z,this._z=t.y,this._w=n)):(this._x=t.y*e.z-t.z*e.y,this._y=t.z*e.x-t.x*e.z,this._z=t.x*e.y-t.y*e.x,this._w=n),this.normalize()}angleTo(t){return 2*Math.acos(Math.abs(ne(this.dot(t),-1,1)))}rotateTowards(t,e){let n=this.angleTo(t);if(n===0)return this;let s=Math.min(1,e/n);return this.slerp(t,s),this}identity(){return this.set(0,0,0,1)}invert(){return this.conjugate()}conjugate(){return this._x*=-1,this._y*=-1,this._z*=-1,this._onChangeCallback(),this}dot(t){return this._x*t._x+this._y*t._y+this._z*t._z+this._w*t._w}lengthSq(){return this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w}length(){return Math.sqrt(this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w)}normalize(){let t=this.length();return t===0?(this._x=0,this._y=0,this._z=0,this._w=1):(t=1/t,this._x=this._x*t,this._y=this._y*t,this._z=this._z*t,this._w=this._w*t),this._onChangeCallback(),this}multiply(t){return this.multiplyQuaternions(this,t)}premultiply(t){return this.multiplyQuaternions(t,this)}multiplyQuaternions(t,e){let n=t._x,s=t._y,r=t._z,a=t._w,o=e._x,c=e._y,l=e._z,h=e._w;return this._x=n*h+a*o+s*l-r*c,this._y=s*h+a*c+r*o-n*l,this._z=r*h+a*l+n*c-s*o,this._w=a*h-n*o-s*c-r*l,this._onChangeCallback(),this}slerp(t,e){let n=t._x,s=t._y,r=t._z,a=t._w,o=this.dot(t);o<0&&(n=-n,s=-s,r=-r,a=-a,o=-o);let c=1-e;if(o<.9995){let l=Math.acos(o),h=Math.sin(l);c=Math.sin(c*l)/h,e=Math.sin(e*l)/h,this._x=this._x*c+n*e,this._y=this._y*c+s*e,this._z=this._z*c+r*e,this._w=this._w*c+a*e,this._onChangeCallback()}else this._x=this._x*c+n*e,this._y=this._y*c+s*e,this._z=this._z*c+r*e,this._w=this._w*c+a*e,this.normalize();return this}slerpQuaternions(t,e,n){return this.copy(t).slerp(e,n)}random(){let t=2*Math.PI*Math.random(),e=2*Math.PI*Math.random(),n=Math.random(),s=Math.sqrt(1-n),r=Math.sqrt(n);return this.set(s*Math.sin(t),s*Math.cos(t),r*Math.sin(e),r*Math.cos(e))}equals(t){return t._x===this._x&&t._y===this._y&&t._z===this._z&&t._w===this._w}fromArray(t,e=0){return this._x=t[e],this._y=t[e+1],this._z=t[e+2],this._w=t[e+3],this._onChangeCallback(),this}toArray(t=[],e=0){return t[e]=this._x,t[e+1]=this._y,t[e+2]=this._z,t[e+3]=this._w,t}fromBufferAttribute(t,e){return this._x=t.getX(e),this._y=t.getY(e),this._z=t.getZ(e),this._w=t.getW(e),this._onChangeCallback(),this}toJSON(){return this.toArray()}_onChange(t){return this._onChangeCallback=t,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._w}},k=class{static{this.prototype.isVector3=!0}constructor(t=0,e=0,n=0){this.x=t,this.y=e,this.z=n}set(t,e,n){return n===void 0&&(n=this.z),this.x=t,this.y=e,this.z=n,this}setScalar(t){return this.x=t,this.y=t,this.z=t,this}setX(t){return this.x=t,this}setY(t){return this.y=t,this}setZ(t){return this.z=t,this}setComponent(t,e){switch(t){case 0:this.x=e;break;case 1:this.y=e;break;case 2:this.z=e;break;default:throw new Error("THREE.Vector3: index is out of range: "+t)}return this}getComponent(t){switch(t){case 0:return this.x;case 1:return this.y;case 2:return this.z;default:throw new Error("THREE.Vector3: index is out of range: "+t)}}clone(){return new this.constructor(this.x,this.y,this.z)}copy(t){return this.x=t.x,this.y=t.y,this.z=t.z,this}add(t){return this.x+=t.x,this.y+=t.y,this.z+=t.z,this}addScalar(t){return this.x+=t,this.y+=t,this.z+=t,this}addVectors(t,e){return this.x=t.x+e.x,this.y=t.y+e.y,this.z=t.z+e.z,this}addScaledVector(t,e){return this.x+=t.x*e,this.y+=t.y*e,this.z+=t.z*e,this}sub(t){return this.x-=t.x,this.y-=t.y,this.z-=t.z,this}subScalar(t){return this.x-=t,this.y-=t,this.z-=t,this}subVectors(t,e){return this.x=t.x-e.x,this.y=t.y-e.y,this.z=t.z-e.z,this}multiply(t){return this.x*=t.x,this.y*=t.y,this.z*=t.z,this}multiplyScalar(t){return this.x*=t,this.y*=t,this.z*=t,this}multiplyVectors(t,e){return this.x=t.x*e.x,this.y=t.y*e.y,this.z=t.z*e.z,this}applyEuler(t){return this.applyQuaternion(yh.setFromEuler(t))}applyAxisAngle(t,e){return this.applyQuaternion(yh.setFromAxisAngle(t,e))}applyMatrix3(t){let e=this.x,n=this.y,s=this.z,r=t.elements;return this.x=r[0]*e+r[3]*n+r[6]*s,this.y=r[1]*e+r[4]*n+r[7]*s,this.z=r[2]*e+r[5]*n+r[8]*s,this}applyNormalMatrix(t){return this.applyMatrix3(t).normalize()}applyMatrix4(t){let e=this.x,n=this.y,s=this.z,r=t.elements,a=1/(r[3]*e+r[7]*n+r[11]*s+r[15]);return this.x=(r[0]*e+r[4]*n+r[8]*s+r[12])*a,this.y=(r[1]*e+r[5]*n+r[9]*s+r[13])*a,this.z=(r[2]*e+r[6]*n+r[10]*s+r[14])*a,this}applyQuaternion(t){let e=this.x,n=this.y,s=this.z,r=t.x,a=t.y,o=t.z,c=t.w,l=2*(a*s-o*n),h=2*(o*e-r*s),d=2*(r*n-a*e);return this.x=e+c*l+a*d-o*h,this.y=n+c*h+o*l-r*d,this.z=s+c*d+r*h-a*l,this}project(t){return this.applyMatrix4(t.matrixWorldInverse).applyMatrix4(t.projectionMatrix)}unproject(t){return this.applyMatrix4(t.projectionMatrixInverse).applyMatrix4(t.matrixWorld)}transformDirection(t){let e=this.x,n=this.y,s=this.z,r=t.elements;return this.x=r[0]*e+r[4]*n+r[8]*s,this.y=r[1]*e+r[5]*n+r[9]*s,this.z=r[2]*e+r[6]*n+r[10]*s,this.normalize()}divide(t){return this.x/=t.x,this.y/=t.y,this.z/=t.z,this}divideScalar(t){return this.multiplyScalar(1/t)}min(t){return this.x=Math.min(this.x,t.x),this.y=Math.min(this.y,t.y),this.z=Math.min(this.z,t.z),this}max(t){return this.x=Math.max(this.x,t.x),this.y=Math.max(this.y,t.y),this.z=Math.max(this.z,t.z),this}clamp(t,e){return this.x=ne(this.x,t.x,e.x),this.y=ne(this.y,t.y,e.y),this.z=ne(this.z,t.z,e.z),this}clampScalar(t,e){return this.x=ne(this.x,t,e),this.y=ne(this.y,t,e),this.z=ne(this.z,t,e),this}clampLength(t,e){let n=this.length();return this.divideScalar(n||1).multiplyScalar(ne(n,t,e))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this}dot(t){return this.x*t.x+this.y*t.y+this.z*t.z}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)}normalize(){return this.divideScalar(this.length()||1)}setLength(t){return this.normalize().multiplyScalar(t)}lerp(t,e){return this.x+=(t.x-this.x)*e,this.y+=(t.y-this.y)*e,this.z+=(t.z-this.z)*e,this}lerpVectors(t,e,n){return this.x=t.x+(e.x-t.x)*n,this.y=t.y+(e.y-t.y)*n,this.z=t.z+(e.z-t.z)*n,this}cross(t){return this.crossVectors(this,t)}crossVectors(t,e){let n=t.x,s=t.y,r=t.z,a=e.x,o=e.y,c=e.z;return this.x=s*c-r*o,this.y=r*a-n*c,this.z=n*o-s*a,this}projectOnVector(t){let e=t.lengthSq();if(e===0)return this.set(0,0,0);let n=t.dot(this)/e;return this.copy(t).multiplyScalar(n)}projectOnPlane(t){return Tc.copy(this).projectOnVector(t),this.sub(Tc)}reflect(t){return this.sub(Tc.copy(t).multiplyScalar(2*this.dot(t)))}angleTo(t){let e=Math.sqrt(this.lengthSq()*t.lengthSq());if(e===0)return Math.PI/2;let n=this.dot(t)/e;return Math.acos(ne(n,-1,1))}distanceTo(t){return Math.sqrt(this.distanceToSquared(t))}distanceToSquared(t){let e=this.x-t.x,n=this.y-t.y,s=this.z-t.z;return e*e+n*n+s*s}manhattanDistanceTo(t){return Math.abs(this.x-t.x)+Math.abs(this.y-t.y)+Math.abs(this.z-t.z)}setFromSpherical(t){return this.setFromSphericalCoords(t.radius,t.phi,t.theta)}setFromSphericalCoords(t,e,n){let s=Math.sin(e)*t;return this.x=s*Math.sin(n),this.y=Math.cos(e)*t,this.z=s*Math.cos(n),this}setFromCylindrical(t){return this.setFromCylindricalCoords(t.radius,t.theta,t.y)}setFromCylindricalCoords(t,e,n){return this.x=t*Math.sin(e),this.y=n,this.z=t*Math.cos(e),this}setFromMatrixPosition(t){let e=t.elements;return this.x=e[12],this.y=e[13],this.z=e[14],this}setFromMatrixScale(t){let e=this.setFromMatrixColumn(t,0).length(),n=this.setFromMatrixColumn(t,1).length(),s=this.setFromMatrixColumn(t,2).length();return this.x=e,this.y=n,this.z=s,this}setFromMatrixColumn(t,e){return this.fromArray(t.elements,e*4)}setFromMatrix3Column(t,e){return this.fromArray(t.elements,e*3)}setFromEuler(t){return this.x=t._x,this.y=t._y,this.z=t._z,this}setFromColor(t){return this.x=t.r,this.y=t.g,this.z=t.b,this}equals(t){return t.x===this.x&&t.y===this.y&&t.z===this.z}fromArray(t,e=0){return this.x=t[e],this.y=t[e+1],this.z=t[e+2],this}toArray(t=[],e=0){return t[e]=this.x,t[e+1]=this.y,t[e+2]=this.z,t}fromBufferAttribute(t,e){return this.x=t.getX(e),this.y=t.getY(e),this.z=t.getZ(e),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this}randomDirection(){let t=Math.random()*Math.PI*2,e=Math.random()*2-1,n=Math.sqrt(1-e*e);return this.x=n*Math.cos(t),this.y=e,this.z=n*Math.sin(t),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z}},Tc=new k,yh=new me,kt=class{static{this.prototype.isMatrix3=!0}constructor(t,e,n,s,r,a,o,c,l){this.elements=[1,0,0,0,1,0,0,0,1],t!==void 0&&this.set(t,e,n,s,r,a,o,c,l)}set(t,e,n,s,r,a,o,c,l){let h=this.elements;return h[0]=t,h[1]=s,h[2]=o,h[3]=e,h[4]=r,h[5]=c,h[6]=n,h[7]=a,h[8]=l,this}identity(){return this.set(1,0,0,0,1,0,0,0,1),this}copy(t){let e=this.elements,n=t.elements;return e[0]=n[0],e[1]=n[1],e[2]=n[2],e[3]=n[3],e[4]=n[4],e[5]=n[5],e[6]=n[6],e[7]=n[7],e[8]=n[8],this}extractBasis(t,e,n){return t.setFromMatrix3Column(this,0),e.setFromMatrix3Column(this,1),n.setFromMatrix3Column(this,2),this}setFromMatrix4(t){let e=t.elements;return this.set(e[0],e[4],e[8],e[1],e[5],e[9],e[2],e[6],e[10]),this}multiply(t){return this.multiplyMatrices(this,t)}premultiply(t){return this.multiplyMatrices(t,this)}multiplyMatrices(t,e){let n=t.elements,s=e.elements,r=this.elements,a=n[0],o=n[3],c=n[6],l=n[1],h=n[4],d=n[7],f=n[2],u=n[5],p=n[8],v=s[0],g=s[3],m=s[6],_=s[1],E=s[4],M=s[7],w=s[2],S=s[5],x=s[8];return r[0]=a*v+o*_+c*w,r[3]=a*g+o*E+c*S,r[6]=a*m+o*M+c*x,r[1]=l*v+h*_+d*w,r[4]=l*g+h*E+d*S,r[7]=l*m+h*M+d*x,r[2]=f*v+u*_+p*w,r[5]=f*g+u*E+p*S,r[8]=f*m+u*M+p*x,this}multiplyScalar(t){let e=this.elements;return e[0]*=t,e[3]*=t,e[6]*=t,e[1]*=t,e[4]*=t,e[7]*=t,e[2]*=t,e[5]*=t,e[8]*=t,this}determinant(){let t=this.elements,e=t[0],n=t[1],s=t[2],r=t[3],a=t[4],o=t[5],c=t[6],l=t[7],h=t[8];return e*a*h-e*o*l-n*r*h+n*o*c+s*r*l-s*a*c}invert(){let t=this.elements,e=t[0],n=t[1],s=t[2],r=t[3],a=t[4],o=t[5],c=t[6],l=t[7],h=t[8],d=h*a-o*l,f=o*c-h*r,u=l*r-a*c,p=e*d+n*f+s*u;if(p===0)return this.set(0,0,0,0,0,0,0,0,0);let v=1/p;return t[0]=d*v,t[1]=(s*l-h*n)*v,t[2]=(o*n-s*a)*v,t[3]=f*v,t[4]=(h*e-s*c)*v,t[5]=(s*r-o*e)*v,t[6]=u*v,t[7]=(n*c-l*e)*v,t[8]=(a*e-n*r)*v,this}transpose(){let t,e=this.elements;return t=e[1],e[1]=e[3],e[3]=t,t=e[2],e[2]=e[6],e[6]=t,t=e[5],e[5]=e[7],e[7]=t,this}getNormalMatrix(t){return this.setFromMatrix4(t).invert().transpose()}transposeIntoArray(t){let e=this.elements;return t[0]=e[0],t[1]=e[3],t[2]=e[6],t[3]=e[1],t[4]=e[4],t[5]=e[7],t[6]=e[2],t[7]=e[5],t[8]=e[8],this}setUvTransform(t,e,n,s,r,a,o){let c=Math.cos(r),l=Math.sin(r);return this.set(n*c,n*l,-n*(c*a+l*o)+a+t,-s*l,s*c,-s*(-l*a+c*o)+o+e,0,0,1),this}scale(t,e){return mr("Matrix3: .scale() is deprecated. Use .makeScale() instead."),this.premultiply(Ac.makeScale(t,e)),this}rotate(t){return mr("Matrix3: .rotate() is deprecated. Use .makeRotation() instead."),this.premultiply(Ac.makeRotation(-t)),this}translate(t,e){return mr("Matrix3: .translate() is deprecated. Use .makeTranslation() instead."),this.premultiply(Ac.makeTranslation(t,e)),this}makeTranslation(t,e){return t.isVector2?this.set(1,0,t.x,0,1,t.y,0,0,1):this.set(1,0,t,0,1,e,0,0,1),this}makeRotation(t){let e=Math.cos(t),n=Math.sin(t);return this.set(e,-n,0,n,e,0,0,0,1),this}makeScale(t,e){return this.set(t,0,0,0,e,0,0,0,1),this}equals(t){let e=this.elements,n=t.elements;for(let s=0;s<9;s++)if(e[s]!==n[s])return!1;return!0}fromArray(t,e=0){for(let n=0;n<9;n++)this.elements[n]=t[n+e];return this}toArray(t=[],e=0){let n=this.elements;return t[e]=n[0],t[e+1]=n[1],t[e+2]=n[2],t[e+3]=n[3],t[e+4]=n[4],t[e+5]=n[5],t[e+6]=n[6],t[e+7]=n[7],t[e+8]=n[8],t}clone(){return new this.constructor().fromArray(this.elements)}},Ac=new kt,Mh=new kt().set(.4123908,.3575843,.1804808,.212639,.7151687,.0721923,.0193308,.1191948,.9505322),Sh=new kt().set(3.2409699,-1.5373832,-.4986108,-.9692436,1.8759675,.0415551,.0556301,-.203977,1.0569715);function Af(){let i={enabled:!0,workingColorSpace:vr,spaces:{},convert:function(s,r,a){return this.enabled===!1||r===a||!r||!a||(this.spaces[r].transfer===ue&&(s.r=Mi(s.r),s.g=Mi(s.g),s.b=Mi(s.b)),this.spaces[r].primaries!==this.spaces[a].primaries&&(s.applyMatrix3(this.spaces[r].toXYZ),s.applyMatrix3(this.spaces[a].fromXYZ)),this.spaces[a].transfer===ue&&(s.r=Ds(s.r),s.g=Ds(s.g),s.b=Ds(s.b))),s},workingToColorSpace:function(s,r){return this.convert(s,this.workingColorSpace,r)},colorSpaceToWorking:function(s,r){return this.convert(s,r,this.workingColorSpace)},getPrimaries:function(s){return this.spaces[s].primaries},getTransfer:function(s){return s===Ti?yr:this.spaces[s].transfer},getToneMappingMode:function(s){return this.spaces[s].outputColorSpaceConfig.toneMappingMode||"standard"},getLuminanceCoefficients:function(s,r=this.workingColorSpace){return s.fromArray(this.spaces[r].luminanceCoefficients)},define:function(s){Object.assign(this.spaces,s)},_getMatrix:function(s,r,a){return s.copy(this.spaces[a].fromXYZ).multiply(this.spaces[r].toXYZ)},_getDrawingBufferColorSpace:function(s){return this.spaces[s].outputColorSpaceConfig.drawingBufferColorSpace},_getUnpackColorSpace:function(s=this.workingColorSpace){return this.spaces[s].workingColorSpaceConfig.unpackColorSpace}},t=[.64,.33,.3,.6,.15,.06],e=[.2126,.7152,.0722],n=[.3127,.329];return i.define({[vr]:{primaries:t,whitePoint:n,transfer:yr,toXYZ:Mh,fromXYZ:Sh,luminanceCoefficients:e,workingColorSpaceConfig:{unpackColorSpace:Oe},outputColorSpaceConfig:{drawingBufferColorSpace:Oe}},[Oe]:{primaries:t,whitePoint:n,transfer:ue,toXYZ:Mh,fromXYZ:Sh,luminanceCoefficients:e,outputColorSpaceConfig:{drawingBufferColorSpace:Oe}}}),i}var re=Af();function Mi(i){return i<.04045?i*.0773993808:Math.pow(i*.9478672986+.0521327014,2.4)}function Ds(i){return i<.0031308?i*12.92:1.055*Math.pow(i,.41666)-.055}var _s,Wa=class{static getDataURL(t,e="image/png"){if(/^data:/i.test(t.src)||typeof HTMLCanvasElement>"u")return t.src;let n;if(t instanceof HTMLCanvasElement)n=t;else{_s===void 0&&(_s=Fs("canvas")),_s.width=t.width,_s.height=t.height;let s=_s.getContext("2d");t instanceof ImageData?s.putImageData(t,0,0):s.drawImage(t,0,0,t.width,t.height),n=_s}return n.toDataURL(e)}static sRGBToLinear(t){if(typeof HTMLImageElement<"u"&&t instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&t instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&t instanceof ImageBitmap){let e=Fs("canvas");e.width=t.width,e.height=t.height;let n=e.getContext("2d");n.drawImage(t,0,0,t.width,t.height);let s=n.getImageData(0,0,t.width,t.height),r=s.data;for(let a=0;a<r.length;a++)r[a]=Mi(r[a]/255)*255;return n.putImageData(s,0,0),e}else if(t.data){let e=t.data.slice(0);for(let n=0;n<e.length;n++)e instanceof Uint8Array||e instanceof Uint8ClampedArray?e[n]=Math.floor(Mi(e[n]/255)*255):e[n]=Mi(e[n]);return{data:e,width:t.width,height:t.height}}else return zt("ImageUtils.sRGBToLinear(): Unsupported image type. No color space conversion applied."),t}},Rf=0,zs=class{constructor(t=null){this.isTextureSource=!0,Object.defineProperty(this,"id",{value:Rf++}),this.uuid=Js(),this.data=t,this.dataReady=!0,this.version=0}getSize(t){let e=this.data;return typeof HTMLVideoElement<"u"&&e instanceof HTMLVideoElement?t.set(e.videoWidth,e.videoHeight,0):typeof VideoFrame<"u"&&e instanceof VideoFrame?t.set(e.displayWidth,e.displayHeight,0):e!==null?t.set(e.width||0,e.height||0,e.depth||0):t.set(0,0,0),t}set needsUpdate(t){t===!0&&this.version++}toJSON(t){let e=t===void 0||typeof t=="string";if(!e&&t.images[this.uuid]!==void 0)return t.images[this.uuid];let n={uuid:this.uuid,url:""},s=this.data;if(s!==null){let r;if(Array.isArray(s)){r=[];for(let a=0,o=s.length;a<o;a++)s[a].isDataTexture?r.push(Rc(s[a].image)):r.push(Rc(s[a]))}else r=Rc(s);n.url=r}return e||(t.images[this.uuid]=n),n}};function Rc(i){return typeof HTMLImageElement<"u"&&i instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&i instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&i instanceof ImageBitmap?Wa.getDataURL(i):i.data?{data:Array.from(i.data),width:i.width,height:i.height,type:i.data.constructor.name}:(zt("Texture: Unable to serialize Texture."),{})}var Cf=0,Cc=new k,en=class i extends ei{constructor(t=i.DEFAULT_IMAGE,e=i.DEFAULT_MAPPING,n=Ln,s=Ln,r=Ue,a=Zn,o=Jn,c=sn,l=i.DEFAULT_ANISOTROPY,h=Ti){super(),this.isTexture=!0,Object.defineProperty(this,"id",{value:Cf++}),this.uuid=Js(),this.name="",this.source=new zs(t),this.mipmaps=[],this.mapping=e,this.channel=0,this.wrapS=n,this.wrapT=s,this.magFilter=r,this.minFilter=a,this.anisotropy=l,this.format=o,this.internalFormat=null,this.type=c,this.offset=new Ut(0,0),this.repeat=new Ut(1,1),this.center=new Ut(0,0),this.rotation=0,this.matrixAutoUpdate=!0,this.matrix=new kt,this.generateMipmaps=!0,this.mipmapsAutoUpdate=!0,this.premultiplyAlpha=!1,this.flipY=!0,this.unpackAlignment=4,this.colorSpace=h,this.userData={},this.updateRanges=[],this.version=0,this.onUpdate=null,this.renderTarget=null,this.isRenderTargetTexture=!1,this.isArrayTexture=!!(t&&t.depth&&t.depth>1),this.pmremVersion=0,this.isPMREMTexture=!1,this.normalized=!1}get width(){return this.source.getSize(Cc).x}get height(){return this.source.getSize(Cc).y}get depth(){return this.source.getSize(Cc).z}get image(){return this.source.data}set image(t){this.source.data=t}updateMatrix(){this.matrix.setUvTransform(this.offset.x,this.offset.y,this.repeat.x,this.repeat.y,this.rotation,this.center.x,this.center.y)}addUpdateRange(t,e){this.updateRanges.push({start:t,count:e})}clearUpdateRanges(){this.updateRanges.length=0}clone(){return new this.constructor().copy(this)}copy(t){return this.name=t.name,this.source=t.source,this.mipmaps=t.mipmaps.slice(0),this.mapping=t.mapping,this.channel=t.channel,this.wrapS=t.wrapS,this.wrapT=t.wrapT,this.magFilter=t.magFilter,this.minFilter=t.minFilter,this.anisotropy=t.anisotropy,this.format=t.format,this.internalFormat=t.internalFormat,this.type=t.type,this.normalized=t.normalized,this.offset.copy(t.offset),this.repeat.copy(t.repeat),this.center.copy(t.center),this.rotation=t.rotation,this.matrixAutoUpdate=t.matrixAutoUpdate,this.matrix.copy(t.matrix),this.generateMipmaps=t.generateMipmaps,this.mipmapsAutoUpdate=t.mipmapsAutoUpdate,this.premultiplyAlpha=t.premultiplyAlpha,this.flipY=t.flipY,this.unpackAlignment=t.unpackAlignment,this.colorSpace=t.colorSpace,this.renderTarget=t.renderTarget,this.isRenderTargetTexture=t.isRenderTargetTexture,this.isPMREMTexture=t.isPMREMTexture,this.isArrayTexture=t.isArrayTexture,this.userData=JSON.parse(JSON.stringify(t.userData)),this.needsUpdate=!0,this}setValues(t){for(let e in t){let n=t[e];if(n===void 0){zt(`Texture.setValues(): parameter '${e}' has value of undefined.`);continue}let s=this[e];if(s===void 0){zt(`Texture.setValues(): property '${e}' does not exist.`);continue}s&&n&&s.isVector2&&n.isVector2||s&&n&&s.isVector3&&n.isVector3||s&&n&&s.isMatrix3&&n.isMatrix3?s.copy(n):this[e]=n}}toJSON(t){let e=t===void 0||typeof t=="string";if(!e&&t.textures[this.uuid]!==void 0)return t.textures[this.uuid];let n={metadata:{version:4.7,type:"Texture",generator:"Texture.toJSON"},uuid:this.uuid,name:this.name,image:this.source.toJSON(t).uuid,mapping:this.mapping,channel:this.channel,repeat:[this.repeat.x,this.repeat.y],offset:[this.offset.x,this.offset.y],center:[this.center.x,this.center.y],rotation:this.rotation,wrap:[this.wrapS,this.wrapT],format:this.format,internalFormat:this.internalFormat,type:this.type,normalized:this.normalized,colorSpace:this.colorSpace,minFilter:this.minFilter,magFilter:this.magFilter,anisotropy:this.anisotropy,flipY:this.flipY,generateMipmaps:this.generateMipmaps,mipmapsAutoUpdate:this.mipmapsAutoUpdate,premultiplyAlpha:this.premultiplyAlpha,unpackAlignment:this.unpackAlignment};return Object.keys(this.userData).length>0&&(n.userData=this.userData),e||(t.textures[this.uuid]=n),n}dispose(){this.dispatchEvent({type:"dispose"})}transformUv(t){if(this.mapping!==fl)return t;if(t.applyMatrix3(this.matrix),t.x<0||t.x>1)switch(this.wrapS){case ka:t.x=t.x-Math.floor(t.x);break;case Ln:t.x=t.x<0?0:1;break;case Ga:Math.abs(Math.floor(t.x)%2)===1?t.x=Math.ceil(t.x)-t.x:t.x=t.x-Math.floor(t.x);break}if(t.y<0||t.y>1)switch(this.wrapT){case ka:t.y=t.y-Math.floor(t.y);break;case Ln:t.y=t.y<0?0:1;break;case Ga:Math.abs(Math.floor(t.y)%2)===1?t.y=Math.ceil(t.y)-t.y:t.y=t.y-Math.floor(t.y);break}return this.flipY&&(t.y=1-t.y),t}set needsUpdate(t){t===!0&&(this.version++,this.source.needsUpdate=!0)}set needsPMREMUpdate(t){t===!0&&this.pmremVersion++}};en.DEFAULT_IMAGE=null;en.DEFAULT_MAPPING=fl;en.DEFAULT_ANISOTROPY=1;var ve=class{static{this.prototype.isVector4=!0}constructor(t=0,e=0,n=0,s=1){this.x=t,this.y=e,this.z=n,this.w=s}get width(){return this.z}set width(t){this.z=t}get height(){return this.w}set height(t){this.w=t}set(t,e,n,s){return this.x=t,this.y=e,this.z=n,this.w=s,this}setScalar(t){return this.x=t,this.y=t,this.z=t,this.w=t,this}setX(t){return this.x=t,this}setY(t){return this.y=t,this}setZ(t){return this.z=t,this}setW(t){return this.w=t,this}setComponent(t,e){switch(t){case 0:this.x=e;break;case 1:this.y=e;break;case 2:this.z=e;break;case 3:this.w=e;break;default:throw new Error("THREE.Vector4: index is out of range: "+t)}return this}getComponent(t){switch(t){case 0:return this.x;case 1:return this.y;case 2:return this.z;case 3:return this.w;default:throw new Error("THREE.Vector4: index is out of range: "+t)}}clone(){return new this.constructor(this.x,this.y,this.z,this.w)}copy(t){return this.x=t.x,this.y=t.y,this.z=t.z,this.w=t.w!==void 0?t.w:1,this}add(t){return this.x+=t.x,this.y+=t.y,this.z+=t.z,this.w+=t.w,this}addScalar(t){return this.x+=t,this.y+=t,this.z+=t,this.w+=t,this}addVectors(t,e){return this.x=t.x+e.x,this.y=t.y+e.y,this.z=t.z+e.z,this.w=t.w+e.w,this}addScaledVector(t,e){return this.x+=t.x*e,this.y+=t.y*e,this.z+=t.z*e,this.w+=t.w*e,this}sub(t){return this.x-=t.x,this.y-=t.y,this.z-=t.z,this.w-=t.w,this}subScalar(t){return this.x-=t,this.y-=t,this.z-=t,this.w-=t,this}subVectors(t,e){return this.x=t.x-e.x,this.y=t.y-e.y,this.z=t.z-e.z,this.w=t.w-e.w,this}multiply(t){return this.x*=t.x,this.y*=t.y,this.z*=t.z,this.w*=t.w,this}multiplyScalar(t){return this.x*=t,this.y*=t,this.z*=t,this.w*=t,this}applyMatrix4(t){let e=this.x,n=this.y,s=this.z,r=this.w,a=t.elements;return this.x=a[0]*e+a[4]*n+a[8]*s+a[12]*r,this.y=a[1]*e+a[5]*n+a[9]*s+a[13]*r,this.z=a[2]*e+a[6]*n+a[10]*s+a[14]*r,this.w=a[3]*e+a[7]*n+a[11]*s+a[15]*r,this}divide(t){return this.x/=t.x,this.y/=t.y,this.z/=t.z,this.w/=t.w,this}divideScalar(t){return this.multiplyScalar(1/t)}setAxisAngleFromQuaternion(t){this.w=2*Math.acos(t.w);let e=Math.sqrt(1-t.w*t.w);return e<1e-4?(this.x=1,this.y=0,this.z=0):(this.x=t.x/e,this.y=t.y/e,this.z=t.z/e),this}setAxisAngleFromRotationMatrix(t){let e,n,s,r,c=t.elements,l=c[0],h=c[4],d=c[8],f=c[1],u=c[5],p=c[9],v=c[2],g=c[6],m=c[10];if(Math.abs(h-f)<.01&&Math.abs(d-v)<.01&&Math.abs(p-g)<.01){if(Math.abs(h+f)<.1&&Math.abs(d+v)<.1&&Math.abs(p+g)<.1&&Math.abs(l+u+m-3)<.1)return this.set(1,0,0,0),this;e=Math.PI;let E=(l+1)/2,M=(u+1)/2,w=(m+1)/2,S=(h+f)/4,x=(d+v)/4,y=(p+g)/4;return E>M&&E>w?E<.01?(n=0,s=.707106781,r=.707106781):(n=Math.sqrt(E),s=S/n,r=x/n):M>w?M<.01?(n=.707106781,s=0,r=.707106781):(s=Math.sqrt(M),n=S/s,r=y/s):w<.01?(n=.707106781,s=.707106781,r=0):(r=Math.sqrt(w),n=x/r,s=y/r),this.set(n,s,r,e),this}let _=Math.sqrt((g-p)*(g-p)+(d-v)*(d-v)+(f-h)*(f-h));return Math.abs(_)<.001&&(_=1),this.x=(g-p)/_,this.y=(d-v)/_,this.z=(f-h)/_,this.w=Math.acos((l+u+m-1)/2),this}setFromMatrixPosition(t){let e=t.elements;return this.x=e[12],this.y=e[13],this.z=e[14],this.w=e[15],this}min(t){return this.x=Math.min(this.x,t.x),this.y=Math.min(this.y,t.y),this.z=Math.min(this.z,t.z),this.w=Math.min(this.w,t.w),this}max(t){return this.x=Math.max(this.x,t.x),this.y=Math.max(this.y,t.y),this.z=Math.max(this.z,t.z),this.w=Math.max(this.w,t.w),this}clamp(t,e){return this.x=ne(this.x,t.x,e.x),this.y=ne(this.y,t.y,e.y),this.z=ne(this.z,t.z,e.z),this.w=ne(this.w,t.w,e.w),this}clampScalar(t,e){return this.x=ne(this.x,t,e),this.y=ne(this.y,t,e),this.z=ne(this.z,t,e),this.w=ne(this.w,t,e),this}clampLength(t,e){let n=this.length();return this.divideScalar(n||1).multiplyScalar(ne(n,t,e))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this.w=Math.floor(this.w),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this.w=Math.ceil(this.w),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this.w=Math.round(this.w),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this.w=Math.trunc(this.w),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this.w=-this.w,this}dot(t){return this.x*t.x+this.y*t.y+this.z*t.z+this.w*t.w}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)+Math.abs(this.w)}normalize(){return this.divideScalar(this.length()||1)}setLength(t){return this.normalize().multiplyScalar(t)}lerp(t,e){return this.x+=(t.x-this.x)*e,this.y+=(t.y-this.y)*e,this.z+=(t.z-this.z)*e,this.w+=(t.w-this.w)*e,this}lerpVectors(t,e,n){return this.x=t.x+(e.x-t.x)*n,this.y=t.y+(e.y-t.y)*n,this.z=t.z+(e.z-t.z)*n,this.w=t.w+(e.w-t.w)*n,this}equals(t){return t.x===this.x&&t.y===this.y&&t.z===this.z&&t.w===this.w}fromArray(t,e=0){return this.x=t[e],this.y=t[e+1],this.z=t[e+2],this.w=t[e+3],this}toArray(t=[],e=0){return t[e]=this.x,t[e+1]=this.y,t[e+2]=this.z,t[e+3]=this.w,t}fromBufferAttribute(t,e){return this.x=t.getX(e),this.y=t.getY(e),this.z=t.getZ(e),this.w=t.getW(e),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this.w=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z,yield this.w}},Xa=class extends ei{constructor(t=1,e=1,n={}){super(),n=Object.assign({generateMipmaps:!1,internalFormat:null,minFilter:Ue,depthBuffer:!0,stencilBuffer:!1,resolveColorBuffer:!0,resolveDepthBuffer:!0,resolveStencilBuffer:!0,storeMultisampledColorBuffer:!0,storeMultisampledDepthBuffer:!0,storeMultisampledStencilBuffer:!0,depthTexture:null,samples:0,count:1,depth:1,multiview:!1,useArrayDepthTexture:!1},n),this.isRenderTarget=!0,this.width=t,this.height=e,this.depth=n.depth,this.scissor=new ve(0,0,t,e),this.scissorTest=!1,this.viewport=new ve(0,0,t,e),this.textures=[];let s=n.count;for(let r=0;r<s;r++)this.textures[r]=new en({width:t,height:e,depth:n.depth}),this.textures[r].isRenderTargetTexture=!0,this.textures[r].renderTarget=this;this._setTextureOptions(n),this.depthBuffer=n.depthBuffer,this.stencilBuffer=n.stencilBuffer,this.resolveColorBuffer=n.resolveColorBuffer,this.resolveDepthBuffer=n.resolveDepthBuffer,this.resolveStencilBuffer=n.resolveStencilBuffer,this.storeMultisampledColorBuffer=n.storeMultisampledColorBuffer,this.storeMultisampledDepthBuffer=n.storeMultisampledDepthBuffer,this.storeMultisampledStencilBuffer=n.storeMultisampledStencilBuffer,this._depthTexture=null,this.depthTexture=n.depthTexture,this.samples=n.samples,this.multiview=n.multiview,this.useArrayDepthTexture=n.useArrayDepthTexture}_setTextureOptions(t={}){let e={minFilter:Ue,generateMipmaps:!1,flipY:!1,internalFormat:null};t.mapping!==void 0&&(e.mapping=t.mapping),t.wrapS!==void 0&&(e.wrapS=t.wrapS),t.wrapT!==void 0&&(e.wrapT=t.wrapT),t.wrapR!==void 0&&(e.wrapR=t.wrapR),t.magFilter!==void 0&&(e.magFilter=t.magFilter),t.minFilter!==void 0&&(e.minFilter=t.minFilter),t.format!==void 0&&(e.format=t.format),t.type!==void 0&&(e.type=t.type),t.anisotropy!==void 0&&(e.anisotropy=t.anisotropy),t.colorSpace!==void 0&&(e.colorSpace=t.colorSpace),t.flipY!==void 0&&(e.flipY=t.flipY),t.generateMipmaps!==void 0&&(e.generateMipmaps=t.generateMipmaps),t.mipmapsAutoUpdate!==void 0&&(e.mipmapsAutoUpdate=t.mipmapsAutoUpdate),t.internalFormat!==void 0&&(e.internalFormat=t.internalFormat);for(let n=0;n<this.textures.length;n++)this.textures[n].setValues(e)}get texture(){return this.textures[0]}set texture(t){this.textures[0]=t}set depthTexture(t){this._depthTexture!==null&&this._depthTexture.renderTarget===this&&(this._depthTexture.renderTarget=null),t!==null&&t.renderTarget===null&&(t.renderTarget=this),this._depthTexture=t}get depthTexture(){return this._depthTexture}setSize(t,e,n=1){if(this.width!==t||this.height!==e||this.depth!==n){this.width=t,this.height=e,this.depth=n;for(let s=0,r=this.textures.length;s<r;s++)this.textures[s].image.width=t,this.textures[s].image.height=e,this.textures[s].image.depth=n,this.textures[s].isData3DTexture!==!0&&(this.textures[s].isArrayTexture=this.textures[s].image.depth>1);this.dispose()}this.viewport.set(0,0,t,e),this.scissor.set(0,0,t,e)}clone(){return new this.constructor().copy(this)}copy(t){this.width=t.width,this.height=t.height,this.depth=t.depth,this.scissor.copy(t.scissor),this.scissorTest=t.scissorTest,this.viewport.copy(t.viewport),this.textures.length=0;for(let e=0,n=t.textures.length;e<n;e++){this.textures[e]=t.textures[e].clone(),this.textures[e].isRenderTargetTexture=!0,this.textures[e].renderTarget=this;let s=Object.assign({},t.textures[e].image);this.textures[e].source=new zs(s)}if(this.depthBuffer=t.depthBuffer,this.stencilBuffer=t.stencilBuffer,this.resolveColorBuffer=t.resolveColorBuffer,this.resolveDepthBuffer=t.resolveDepthBuffer,this.resolveStencilBuffer=t.resolveStencilBuffer,this.storeMultisampledColorBuffer=t.storeMultisampledColorBuffer,this.storeMultisampledDepthBuffer=t.storeMultisampledDepthBuffer,this.storeMultisampledStencilBuffer=t.storeMultisampledStencilBuffer,t.depthTexture!==null)if(t.depthTexture.renderTarget===t){let e=t.depthTexture.clone();e.renderTarget=null,this.depthTexture=e}else this.depthTexture=t.depthTexture;else this.depthTexture=null;return this.samples=t.samples,this.multiview=t.multiview,this.useArrayDepthTexture=t.useArrayDepthTexture,this}dispose(){this.dispatchEvent({type:"dispose"})}},vn=class extends Xa{constructor(t=1,e=1,n={}){super(t,e,n),this.isWebGLRenderTarget=!0}},Mr=class extends en{constructor(t=null,e=1,n=1,s=1){super(null),this.isDataArrayTexture=!0,this.image={data:t,width:e,height:n,depth:s},this.magFilter=Xe,this.minFilter=Xe,this.wrapR=Ln,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1,this.layerUpdates=new Set}copy(t){return super.copy(t),this.wrapR=t.wrapR,this}addLayerUpdate(t){this.layerUpdates.add(t)}clearLayerUpdates(){this.layerUpdates.clear()}};var qa=class extends en{constructor(t=null,e=1,n=1,s=1){super(null),this.isData3DTexture=!0,this.image={data:t,width:e,height:n,depth:s},this.magFilter=Xe,this.minFilter=Xe,this.wrapR=Ln,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}copy(t){return super.copy(t),this.wrapR=t.wrapR,this}};var Vt=class i{static{this.prototype.isMatrix4=!0}constructor(t,e,n,s,r,a,o,c,l,h,d,f,u,p,v,g){this.elements=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1],t!==void 0&&this.set(t,e,n,s,r,a,o,c,l,h,d,f,u,p,v,g)}set(t,e,n,s,r,a,o,c,l,h,d,f,u,p,v,g){let m=this.elements;return m[0]=t,m[4]=e,m[8]=n,m[12]=s,m[1]=r,m[5]=a,m[9]=o,m[13]=c,m[2]=l,m[6]=h,m[10]=d,m[14]=f,m[3]=u,m[7]=p,m[11]=v,m[15]=g,this}identity(){return this.set(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1),this}clone(){return new i().fromArray(this.elements)}copy(t){let e=this.elements,n=t.elements;return e[0]=n[0],e[1]=n[1],e[2]=n[2],e[3]=n[3],e[4]=n[4],e[5]=n[5],e[6]=n[6],e[7]=n[7],e[8]=n[8],e[9]=n[9],e[10]=n[10],e[11]=n[11],e[12]=n[12],e[13]=n[13],e[14]=n[14],e[15]=n[15],this}copyPosition(t){let e=this.elements,n=t.elements;return e[12]=n[12],e[13]=n[13],e[14]=n[14],this}setFromMatrix3(t){let e=t.elements;return this.set(e[0],e[3],e[6],0,e[1],e[4],e[7],0,e[2],e[5],e[8],0,0,0,0,1),this}extractBasis(t,e,n){return this.determinantAffine()===0?(t.set(1,0,0),e.set(0,1,0),n.set(0,0,1),this):(t.setFromMatrixColumn(this,0),e.setFromMatrixColumn(this,1),n.setFromMatrixColumn(this,2),this)}makeBasis(t,e,n){return this.set(t.x,e.x,n.x,0,t.y,e.y,n.y,0,t.z,e.z,n.z,0,0,0,0,1),this}extractRotation(t){if(t.determinantAffine()===0)return this.identity();let e=this.elements,n=t.elements,s=1/vs.setFromMatrixColumn(t,0).length(),r=1/vs.setFromMatrixColumn(t,1).length(),a=1/vs.setFromMatrixColumn(t,2).length();return e[0]=n[0]*s,e[1]=n[1]*s,e[2]=n[2]*s,e[3]=0,e[4]=n[4]*r,e[5]=n[5]*r,e[6]=n[6]*r,e[7]=0,e[8]=n[8]*a,e[9]=n[9]*a,e[10]=n[10]*a,e[11]=0,e[12]=0,e[13]=0,e[14]=0,e[15]=1,this}makeRotationFromEuler(t){let e=this.elements,n=t.x,s=t.y,r=t.z,a=Math.cos(n),o=Math.sin(n),c=Math.cos(s),l=Math.sin(s),h=Math.cos(r),d=Math.sin(r);if(t.order==="XYZ"){let f=a*h,u=a*d,p=o*h,v=o*d;e[0]=c*h,e[4]=-c*d,e[8]=l,e[1]=u+p*l,e[5]=f-v*l,e[9]=-o*c,e[2]=v-f*l,e[6]=p+u*l,e[10]=a*c}else if(t.order==="YXZ"){let f=c*h,u=c*d,p=l*h,v=l*d;e[0]=f+v*o,e[4]=p*o-u,e[8]=a*l,e[1]=a*d,e[5]=a*h,e[9]=-o,e[2]=u*o-p,e[6]=v+f*o,e[10]=a*c}else if(t.order==="ZXY"){let f=c*h,u=c*d,p=l*h,v=l*d;e[0]=f-v*o,e[4]=-a*d,e[8]=p+u*o,e[1]=u+p*o,e[5]=a*h,e[9]=v-f*o,e[2]=-a*l,e[6]=o,e[10]=a*c}else if(t.order==="ZYX"){let f=a*h,u=a*d,p=o*h,v=o*d;e[0]=c*h,e[4]=p*l-u,e[8]=f*l+v,e[1]=c*d,e[5]=v*l+f,e[9]=u*l-p,e[2]=-l,e[6]=o*c,e[10]=a*c}else if(t.order==="YZX"){let f=a*c,u=a*l,p=o*c,v=o*l;e[0]=c*h,e[4]=v-f*d,e[8]=p*d+u,e[1]=d,e[5]=a*h,e[9]=-o*h,e[2]=-l*h,e[6]=u*d+p,e[10]=f-v*d}else if(t.order==="XZY"){let f=a*c,u=a*l,p=o*c,v=o*l;e[0]=c*h,e[4]=-d,e[8]=l*h,e[1]=f*d+v,e[5]=a*h,e[9]=u*d-p,e[2]=p*d-u,e[6]=o*h,e[10]=v*d+f}return e[3]=0,e[7]=0,e[11]=0,e[12]=0,e[13]=0,e[14]=0,e[15]=1,this}makeRotationFromQuaternion(t){return this.compose(Pf,t,If)}lookAt(t,e,n){let s=this.elements;return gn.subVectors(t,e),gn.lengthSq()===0&&(gn.z=1),gn.normalize(),Di.crossVectors(n,gn),Di.lengthSq()===0&&(Math.abs(n.z)===1?gn.x+=1e-4:gn.z+=1e-4,gn.normalize(),Di.crossVectors(n,gn)),Di.normalize(),aa.crossVectors(gn,Di),s[0]=Di.x,s[4]=aa.x,s[8]=gn.x,s[1]=Di.y,s[5]=aa.y,s[9]=gn.y,s[2]=Di.z,s[6]=aa.z,s[10]=gn.z,this}multiply(t){return this.multiplyMatrices(this,t)}premultiply(t){return this.multiplyMatrices(t,this)}multiplyMatrices(t,e){let n=t.elements,s=e.elements,r=this.elements,a=n[0],o=n[4],c=n[8],l=n[12],h=n[1],d=n[5],f=n[9],u=n[13],p=n[2],v=n[6],g=n[10],m=n[14],_=n[3],E=n[7],M=n[11],w=n[15],S=s[0],x=s[4],y=s[8],b=s[12],T=s[1],R=s[5],L=s[9],F=s[13],I=s[2],B=s[6],q=s[10],X=s[14],Z=s[3],D=s[7],O=s[11],U=s[15];return r[0]=a*S+o*T+c*I+l*Z,r[4]=a*x+o*R+c*B+l*D,r[8]=a*y+o*L+c*q+l*O,r[12]=a*b+o*F+c*X+l*U,r[1]=h*S+d*T+f*I+u*Z,r[5]=h*x+d*R+f*B+u*D,r[9]=h*y+d*L+f*q+u*O,r[13]=h*b+d*F+f*X+u*U,r[2]=p*S+v*T+g*I+m*Z,r[6]=p*x+v*R+g*B+m*D,r[10]=p*y+v*L+g*q+m*O,r[14]=p*b+v*F+g*X+m*U,r[3]=_*S+E*T+M*I+w*Z,r[7]=_*x+E*R+M*B+w*D,r[11]=_*y+E*L+M*q+w*O,r[15]=_*b+E*F+M*X+w*U,this}multiplyScalar(t){let e=this.elements;return e[0]*=t,e[4]*=t,e[8]*=t,e[12]*=t,e[1]*=t,e[5]*=t,e[9]*=t,e[13]*=t,e[2]*=t,e[6]*=t,e[10]*=t,e[14]*=t,e[3]*=t,e[7]*=t,e[11]*=t,e[15]*=t,this}determinant(){let t=this.elements,e=t[0],n=t[4],s=t[8],r=t[12],a=t[1],o=t[5],c=t[9],l=t[13],h=t[2],d=t[6],f=t[10],u=t[14],p=t[3],v=t[7],g=t[11],m=t[15],_=c*u-l*f,E=o*u-l*d,M=o*f-c*d,w=a*u-l*h,S=a*f-c*h,x=a*d-o*h;return e*(v*_-g*E+m*M)-n*(p*_-g*w+m*S)+s*(p*E-v*w+m*x)-r*(p*M-v*S+g*x)}determinantAffine(){let t=this.elements,e=t[0],n=t[4],s=t[8],r=t[1],a=t[5],o=t[9],c=t[2],l=t[6],h=t[10];return e*(a*h-o*l)-n*(r*h-o*c)+s*(r*l-a*c)}transpose(){let t=this.elements,e;return e=t[1],t[1]=t[4],t[4]=e,e=t[2],t[2]=t[8],t[8]=e,e=t[6],t[6]=t[9],t[9]=e,e=t[3],t[3]=t[12],t[12]=e,e=t[7],t[7]=t[13],t[13]=e,e=t[11],t[11]=t[14],t[14]=e,this}setPosition(t,e,n){let s=this.elements;return t.isVector3?(s[12]=t.x,s[13]=t.y,s[14]=t.z):(s[12]=t,s[13]=e,s[14]=n),this}invert(){let t=this.elements,e=t[0],n=t[1],s=t[2],r=t[3],a=t[4],o=t[5],c=t[6],l=t[7],h=t[8],d=t[9],f=t[10],u=t[11],p=t[12],v=t[13],g=t[14],m=t[15],_=e*o-n*a,E=e*c-s*a,M=e*l-r*a,w=n*c-s*o,S=n*l-r*o,x=s*l-r*c,y=h*v-d*p,b=h*g-f*p,T=h*m-u*p,R=d*g-f*v,L=d*m-u*v,F=f*m-u*g,I=_*F-E*L+M*R+w*T-S*b+x*y;if(I===0)return this.set(0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0);let B=1/I;return t[0]=(o*F-c*L+l*R)*B,t[1]=(s*L-n*F-r*R)*B,t[2]=(v*x-g*S+m*w)*B,t[3]=(f*S-d*x-u*w)*B,t[4]=(c*T-a*F-l*b)*B,t[5]=(e*F-s*T+r*b)*B,t[6]=(g*M-p*x-m*E)*B,t[7]=(h*x-f*M+u*E)*B,t[8]=(a*L-o*T+l*y)*B,t[9]=(n*T-e*L-r*y)*B,t[10]=(p*S-v*M+m*_)*B,t[11]=(d*M-h*S-u*_)*B,t[12]=(o*b-a*R-c*y)*B,t[13]=(e*R-n*b+s*y)*B,t[14]=(v*E-p*w-g*_)*B,t[15]=(h*w-d*E+f*_)*B,this}scale(t){let e=this.elements,n=t.x,s=t.y,r=t.z;return e[0]*=n,e[4]*=s,e[8]*=r,e[1]*=n,e[5]*=s,e[9]*=r,e[2]*=n,e[6]*=s,e[10]*=r,e[3]*=n,e[7]*=s,e[11]*=r,this}getMaxScaleOnAxis(){let t=this.elements,e=t[0]*t[0]+t[1]*t[1]+t[2]*t[2],n=t[4]*t[4]+t[5]*t[5]+t[6]*t[6],s=t[8]*t[8]+t[9]*t[9]+t[10]*t[10];return Math.sqrt(Math.max(e,n,s))}makeTranslation(t,e,n){return t.isVector3?this.set(1,0,0,t.x,0,1,0,t.y,0,0,1,t.z,0,0,0,1):this.set(1,0,0,t,0,1,0,e,0,0,1,n,0,0,0,1),this}makeRotationX(t){let e=Math.cos(t),n=Math.sin(t);return this.set(1,0,0,0,0,e,-n,0,0,n,e,0,0,0,0,1),this}makeRotationY(t){let e=Math.cos(t),n=Math.sin(t);return this.set(e,0,n,0,0,1,0,0,-n,0,e,0,0,0,0,1),this}makeRotationZ(t){let e=Math.cos(t),n=Math.sin(t);return this.set(e,-n,0,0,n,e,0,0,0,0,1,0,0,0,0,1),this}makeRotationAxis(t,e){let n=Math.cos(e),s=Math.sin(e),r=1-n,a=t.x,o=t.y,c=t.z,l=r*a,h=r*o;return this.set(l*a+n,l*o-s*c,l*c+s*o,0,l*o+s*c,h*o+n,h*c-s*a,0,l*c-s*o,h*c+s*a,r*c*c+n,0,0,0,0,1),this}makeScale(t,e,n){return this.set(t,0,0,0,0,e,0,0,0,0,n,0,0,0,0,1),this}makeShear(t,e,n,s,r,a){return this.set(1,n,r,0,t,1,a,0,e,s,1,0,0,0,0,1),this}compose(t,e,n){let s=this.elements,r=e._x,a=e._y,o=e._z,c=e._w,l=r+r,h=a+a,d=o+o,f=r*l,u=r*h,p=r*d,v=a*h,g=a*d,m=o*d,_=c*l,E=c*h,M=c*d,w=n.x,S=n.y,x=n.z;return s[0]=(1-(v+m))*w,s[1]=(u+M)*w,s[2]=(p-E)*w,s[3]=0,s[4]=(u-M)*S,s[5]=(1-(f+m))*S,s[6]=(g+_)*S,s[7]=0,s[8]=(p+E)*x,s[9]=(g-_)*x,s[10]=(1-(f+v))*x,s[11]=0,s[12]=t.x,s[13]=t.y,s[14]=t.z,s[15]=1,this}decompose(t,e,n){let s=this.elements;t.x=s[12],t.y=s[13],t.z=s[14];let r=this.determinantAffine();if(r===0)return n.set(1,1,1),e.identity(),this;let a=vs.set(s[0],s[1],s[2]).length(),o=vs.set(s[4],s[5],s[6]).length(),c=vs.set(s[8],s[9],s[10]).length();r<0&&(a=-a),Gn.copy(this);let l=1/a,h=1/o,d=1/c;return Gn.elements[0]*=l,Gn.elements[1]*=l,Gn.elements[2]*=l,Gn.elements[4]*=h,Gn.elements[5]*=h,Gn.elements[6]*=h,Gn.elements[8]*=d,Gn.elements[9]*=d,Gn.elements[10]*=d,e.setFromRotationMatrix(Gn),n.x=a,n.y=o,n.z=c,this}makePerspective(t,e,n,s,r,a,o=Dn,c=!1){let l=this.elements,h=2*r/(e-t),d=2*r/(n-s),f=(e+t)/(e-t),u=(n+s)/(n-s),p,v;if(c)p=r/(a-r),v=a*r/(a-r);else if(o===Dn)p=-(a+r)/(a-r),v=-2*a*r/(a-r);else if(o===Us)p=-a/(a-r),v=-a*r/(a-r);else throw new Error("THREE.Matrix4.makePerspective(): Invalid coordinate system: "+o);return l[0]=h,l[4]=0,l[8]=f,l[12]=0,l[1]=0,l[5]=d,l[9]=u,l[13]=0,l[2]=0,l[6]=0,l[10]=p,l[14]=v,l[3]=0,l[7]=0,l[11]=-1,l[15]=0,this}makeOrthographic(t,e,n,s,r,a,o=Dn,c=!1){let l=this.elements,h=2/(e-t),d=2/(n-s),f=-(e+t)/(e-t),u=-(n+s)/(n-s),p,v;if(c)p=1/(a-r),v=a/(a-r);else if(o===Dn)p=-2/(a-r),v=-(a+r)/(a-r);else if(o===Us)p=-1/(a-r),v=-r/(a-r);else throw new Error("THREE.Matrix4.makeOrthographic(): Invalid coordinate system: "+o);return l[0]=h,l[4]=0,l[8]=0,l[12]=f,l[1]=0,l[5]=d,l[9]=0,l[13]=u,l[2]=0,l[6]=0,l[10]=p,l[14]=v,l[3]=0,l[7]=0,l[11]=0,l[15]=1,this}equals(t){let e=this.elements,n=t.elements;for(let s=0;s<16;s++)if(e[s]!==n[s])return!1;return!0}fromArray(t,e=0){for(let n=0;n<16;n++)this.elements[n]=t[n+e];return this}toArray(t=[],e=0){let n=this.elements;return t[e]=n[0],t[e+1]=n[1],t[e+2]=n[2],t[e+3]=n[3],t[e+4]=n[4],t[e+5]=n[5],t[e+6]=n[6],t[e+7]=n[7],t[e+8]=n[8],t[e+9]=n[9],t[e+10]=n[10],t[e+11]=n[11],t[e+12]=n[12],t[e+13]=n[13],t[e+14]=n[14],t[e+15]=n[15],t}},vs=new k,Gn=new Vt,Pf=new k(0,0,0),If=new k(1,1,1),Di=new k,aa=new k,gn=new k,Eh=new Vt,wh=new me,Pe=class i{constructor(t=0,e=0,n=0,s=i.DEFAULT_ORDER){this.isEuler=!0,this._x=t,this._y=e,this._z=n,this._order=s}get x(){return this._x}set x(t){this._x=t,this._onChangeCallback()}get y(){return this._y}set y(t){this._y=t,this._onChangeCallback()}get z(){return this._z}set z(t){this._z=t,this._onChangeCallback()}get order(){return this._order}set order(t){this._order=t,this._onChangeCallback()}set(t,e,n,s=this._order){return this._x=t,this._y=e,this._z=n,this._order=s,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._order)}copy(t){return this._x=t._x,this._y=t._y,this._z=t._z,this._order=t._order,this._onChangeCallback(),this}setFromRotationMatrix(t,e=this._order,n=!0){let s=t.elements,r=s[0],a=s[4],o=s[8],c=s[1],l=s[5],h=s[9],d=s[2],f=s[6],u=s[10];switch(e){case"XYZ":this._y=Math.asin(ne(o,-1,1)),Math.abs(o)<.9999999?(this._x=Math.atan2(-h,u),this._z=Math.atan2(-a,r)):(this._x=Math.atan2(f,l),this._z=0);break;case"YXZ":this._x=Math.asin(-ne(h,-1,1)),Math.abs(h)<.9999999?(this._y=Math.atan2(o,u),this._z=Math.atan2(c,l)):(this._y=Math.atan2(-d,r),this._z=0);break;case"ZXY":this._x=Math.asin(ne(f,-1,1)),Math.abs(f)<.9999999?(this._y=Math.atan2(-d,u),this._z=Math.atan2(-a,l)):(this._y=0,this._z=Math.atan2(c,r));break;case"ZYX":this._y=Math.asin(-ne(d,-1,1)),Math.abs(d)<.9999999?(this._x=Math.atan2(f,u),this._z=Math.atan2(c,r)):(this._x=0,this._z=Math.atan2(-a,l));break;case"YZX":this._z=Math.asin(ne(c,-1,1)),Math.abs(c)<.9999999?(this._x=Math.atan2(-h,l),this._y=Math.atan2(-d,r)):(this._x=0,this._y=Math.atan2(o,u));break;case"XZY":this._z=Math.asin(-ne(a,-1,1)),Math.abs(a)<.9999999?(this._x=Math.atan2(f,l),this._y=Math.atan2(o,r)):(this._x=Math.atan2(-h,u),this._y=0);break;default:zt("Euler: .setFromRotationMatrix() encountered an unknown order: "+e)}return this._order=e,n===!0&&this._onChangeCallback(),this}setFromQuaternion(t,e,n){return Eh.makeRotationFromQuaternion(t),this.setFromRotationMatrix(Eh,e,n)}setFromVector3(t,e=this._order){return this.set(t.x,t.y,t.z,e)}reorder(t){return wh.setFromEuler(this),this.setFromQuaternion(wh,t)}equals(t){return t._x===this._x&&t._y===this._y&&t._z===this._z&&t._order===this._order}fromArray(t){return this._x=t[0],this._y=t[1],this._z=t[2],t[3]!==void 0&&(this._order=t[3]),this._onChangeCallback(),this}toArray(t=[],e=0){return t[e]=this._x,t[e+1]=this._y,t[e+2]=this._z,t[e+3]=this._order,t}_onChange(t){return this._onChangeCallback=t,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._order}};Pe.DEFAULT_ORDER="XYZ";var Hs=class{constructor(){this.mask=1}set(t){this.mask=(1<<t|0)>>>0}enable(t){this.mask|=1<<t|0}enableAll(){this.mask=-1}toggle(t){this.mask^=1<<t|0}disable(t){this.mask&=~(1<<t|0)}disableAll(){this.mask=0}test(t){return(this.mask&t.mask)!==0}isEnabled(t){return(this.mask&(1<<t|0))!==0}},Lf=0,bh=new k,ys=new me,mi=new Vt,oa=new k,cr=new k,Df=new k,Nf=new me,Th=new k(1,0,0),Ah=new k(0,1,0),Rh=new k(0,0,1),Ch={type:"added"},Uf={type:"removed"},Ms={type:"childadded",child:null},Pc={type:"childremoved",child:null},qe=class i extends ei{constructor(){super(),this.isObject3D=!0,Object.defineProperty(this,"id",{value:Lf++}),this.uuid=Js(),this.name="",this.type="Object3D",this.parent=null,this.children=[],this.up=i.DEFAULT_UP.clone();let t=new k,e=new Pe,n=new me,s=new k(1,1,1);function r(){n.setFromEuler(e,!1)}function a(){e.setFromQuaternion(n,void 0,!1)}e._onChange(r),n._onChange(a),Object.defineProperties(this,{position:{configurable:!0,enumerable:!0,value:t},rotation:{configurable:!0,enumerable:!0,value:e},quaternion:{configurable:!0,enumerable:!0,value:n},scale:{configurable:!0,enumerable:!0,value:s},modelViewMatrix:{value:new Vt},normalMatrix:{value:new kt}}),this.matrix=new Vt,this.matrixWorld=new Vt,this.matrixAutoUpdate=i.DEFAULT_MATRIX_AUTO_UPDATE,this.matrixWorldAutoUpdate=i.DEFAULT_MATRIX_WORLD_AUTO_UPDATE,this.matrixWorldNeedsUpdate=!1,this.layers=new Hs,this.visible=!0,this.castShadow=!1,this.receiveShadow=!1,this.frustumCulled=!0,this.renderOrder=0,this.animations=[],this.customDepthMaterial=void 0,this.customDistanceMaterial=void 0,this.static=!1,this.userData={},this.pivot=null}onBeforeShadow(){}onAfterShadow(){}onBeforeRender(){}onAfterRender(){}applyMatrix4(t){this.matrixAutoUpdate&&this.updateMatrix(),this.matrix.premultiply(t),this.matrix.decompose(this.position,this.quaternion,this.scale),this.pivot!==null&&this.position.copy(this.pivot).applyMatrix4(this.matrix).sub(this.pivot)}applyQuaternion(t){return this.quaternion.premultiply(t),this}setRotationFromAxisAngle(t,e){this.quaternion.setFromAxisAngle(t,e)}setRotationFromEuler(t){this.quaternion.setFromEuler(t,!0)}setRotationFromMatrix(t){this.quaternion.setFromRotationMatrix(t)}setRotationFromQuaternion(t){this.quaternion.copy(t)}rotateOnAxis(t,e){return ys.setFromAxisAngle(t,e),this.quaternion.multiply(ys),this}rotateOnWorldAxis(t,e){return ys.setFromAxisAngle(t,e),this.quaternion.premultiply(ys),this}rotateX(t){return this.rotateOnAxis(Th,t)}rotateY(t){return this.rotateOnAxis(Ah,t)}rotateZ(t){return this.rotateOnAxis(Rh,t)}translateOnAxis(t,e){return bh.copy(t).applyQuaternion(this.quaternion),this.position.add(bh.multiplyScalar(e)),this}translateX(t){return this.translateOnAxis(Th,t)}translateY(t){return this.translateOnAxis(Ah,t)}translateZ(t){return this.translateOnAxis(Rh,t)}localToWorld(t){return this.updateWorldMatrix(!0,!1),t.applyMatrix4(this.matrixWorld)}worldToLocal(t){return this.updateWorldMatrix(!0,!1),t.applyMatrix4(mi.copy(this.matrixWorld).invert())}lookAt(t,e,n){t.isVector3?oa.copy(t):oa.set(t,e,n);let s=this.parent;this.updateWorldMatrix(!0,!1),cr.setFromMatrixPosition(this.matrixWorld),this.isCamera||this.isLight?mi.lookAt(cr,oa,this.up):mi.lookAt(oa,cr,this.up),this.quaternion.setFromRotationMatrix(mi),s&&(mi.extractRotation(s.matrixWorld),ys.setFromRotationMatrix(mi),this.quaternion.premultiply(ys.invert()))}add(t){if(arguments.length>1){for(let e=0;e<arguments.length;e++)this.add(arguments[e]);return this}return t===this?(Wt("Object3D.add: object can't be added as a child of itself.",t),this):(t&&t.isObject3D?(t.removeFromParent(),t.parent=this,this.children.push(t),t.dispatchEvent(Ch),Ms.child=t,this.dispatchEvent(Ms),Ms.child=null):Wt("Object3D.add: object not an instance of THREE.Object3D.",t),this)}remove(t){if(arguments.length>1){for(let n=0;n<arguments.length;n++)this.remove(arguments[n]);return this}let e=this.children.indexOf(t);return e!==-1&&(t.parent=null,this.children.splice(e,1),t.dispatchEvent(Uf),Pc.child=t,this.dispatchEvent(Pc),Pc.child=null),this}removeFromParent(){let t=this.parent;return t!==null&&t.remove(this),this}clear(){return this.remove(...this.children)}attach(t){return this.updateWorldMatrix(!0,!1),mi.copy(this.matrixWorld).invert(),t.parent!==null&&(t.parent.updateWorldMatrix(!0,!1),mi.multiply(t.parent.matrixWorld)),t.applyMatrix4(mi),t.removeFromParent(),t.parent=this,this.children.push(t),t.updateWorldMatrix(!1,!0),t.dispatchEvent(Ch),Ms.child=t,this.dispatchEvent(Ms),Ms.child=null,this}getObjectById(t){return this.getObjectByProperty("id",t)}getObjectByName(t){return this.getObjectByProperty("name",t)}getObjectByProperty(t,e){if(this[t]===e)return this;for(let n=0,s=this.children.length;n<s;n++){let a=this.children[n].getObjectByProperty(t,e);if(a!==void 0)return a}}getObjectsByProperty(t,e,n=[]){this[t]===e&&n.push(this);let s=this.children;for(let r=0,a=s.length;r<a;r++)s[r].getObjectsByProperty(t,e,n);return n}getWorldPosition(t){return this.updateWorldMatrix(!0,!1),t.setFromMatrixPosition(this.matrixWorld)}getWorldQuaternion(t){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(cr,t,Df),t}getWorldScale(t){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(cr,Nf,t),t}getWorldDirection(t){this.updateWorldMatrix(!0,!1);let e=this.matrixWorld.elements;return t.set(e[8],e[9],e[10]).normalize()}raycast(){}intersectsFrustum(){return!0}traverse(t){t(this);let e=this.children;for(let n=0,s=e.length;n<s;n++)e[n].traverse(t)}traverseVisible(t){if(this.visible===!1)return;t(this);let e=this.children;for(let n=0,s=e.length;n<s;n++)e[n].traverseVisible(t)}traverseAncestors(t){let e=this.parent;e!==null&&(t(e),e.traverseAncestors(t))}updateMatrix(){this.matrix.compose(this.position,this.quaternion,this.scale);let t=this.pivot;if(t!==null){let e=t.x,n=t.y,s=t.z,r=this.matrix.elements;r[12]+=e-r[0]*e-r[4]*n-r[8]*s,r[13]+=n-r[1]*e-r[5]*n-r[9]*s,r[14]+=s-r[2]*e-r[6]*n-r[10]*s}this.matrixWorldNeedsUpdate=!0}updateMatrixWorld(t){this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||t)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,t=!0);let e=this.children;for(let n=0,s=e.length;n<s;n++)e[n].updateMatrixWorld(t)}updateWorldMatrix(t,e,n=!1){let s=this.parent;if(t===!0&&s!==null&&s.updateWorldMatrix(!0,!1),this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||n)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,n=!0),e===!0){let r=this.children;for(let a=0,o=r.length;a<o;a++)r[a].updateWorldMatrix(!1,!0,n)}}toJSON(t){let e=t===void 0||typeof t=="string",n={};e&&(t={geometries:{},materials:{},textures:{},images:{},shapes:{},skeletons:{},animations:{},nodes:{}},n.metadata={version:4.7,type:"Object",generator:"Object3D.toJSON"});let s={};s.uuid=this.uuid,s.type=this.type,s.name=this.name,s.castShadow=this.castShadow,s.receiveShadow=this.receiveShadow,s.visible=this.visible,s.frustumCulled=this.frustumCulled,s.renderOrder=this.renderOrder,s.static=this.static,s.matrixAutoUpdate=this.matrixAutoUpdate,Object.keys(this.userData).length>0&&(s.userData=this.userData),s.layers=this.layers.mask,s.matrix=this.matrix.toArray(),s.up=this.up.toArray(),this.pivot!==null&&(s.pivot=this.pivot.toArray()),this.morphTargetDictionary!==void 0&&(s.morphTargetDictionary=Object.assign({},this.morphTargetDictionary)),this.morphTargetInfluences!==void 0&&(s.morphTargetInfluences=this.morphTargetInfluences.slice()),this.isInstancedMesh&&(s.type="InstancedMesh",s.count=this.count,s.instanceMatrix=this.instanceMatrix.toJSON(),this.instanceColor!==null&&(s.instanceColor=this.instanceColor.toJSON())),this.isBatchedMesh&&(s.type="BatchedMesh",s.perObjectFrustumCulled=this.perObjectFrustumCulled,s.sortObjects=this.sortObjects,s.drawRanges=this._drawRanges,s.reservedRanges=this._reservedRanges,s.geometryInfo=this._geometryInfo.map(o=>({...o,boundingBox:o.boundingBox?o.boundingBox.toJSON():void 0,boundingSphere:o.boundingSphere?o.boundingSphere.toJSON():void 0})),s.instanceInfo=this._instanceInfo.map(o=>({...o})),s.availableInstanceIds=this._availableInstanceIds.slice(),s.availableGeometryIds=this._availableGeometryIds.slice(),s.nextIndexStart=this._nextIndexStart,s.nextVertexStart=this._nextVertexStart,s.geometryCount=this._geometryCount,s.maxInstanceCount=this._maxInstanceCount,s.maxVertexCount=this._maxVertexCount,s.maxIndexCount=this._maxIndexCount,s.geometryInitialized=this._geometryInitialized,s.matricesTexture=this._matricesTexture.toJSON(t),s.indirectTexture=this._indirectTexture.toJSON(t),this._colorsTexture!==null&&(s.colorsTexture=this._colorsTexture.toJSON(t)),this.boundingSphere!==null&&(s.boundingSphere=this.boundingSphere.toJSON()),this.boundingBox!==null&&(s.boundingBox=this.boundingBox.toJSON()));function r(o,c){return o[c.uuid]===void 0&&(o[c.uuid]=c.toJSON(t)),c.uuid}if(this.isScene)this.background&&(this.background.isColor?s.background=this.background.toJSON():this.background.isTexture&&(s.background=this.background.toJSON(t).uuid)),this.environment&&this.environment.isTexture&&this.environment.isRenderTargetTexture!==!0&&(s.environment=this.environment.toJSON(t).uuid);else if(this.isMesh||this.isLine||this.isPoints){s.geometry=r(t.geometries,this.geometry);let o=this.geometry.parameters;if(o!==void 0&&o.shapes!==void 0){let c=o.shapes;if(Array.isArray(c))for(let l=0,h=c.length;l<h;l++){let d=c[l];r(t.shapes,d)}else r(t.shapes,c)}}if(this.isSkinnedMesh&&(s.bindMode=this.bindMode,s.bindMatrix=this.bindMatrix.toArray(),this.skeleton!==void 0&&(r(t.skeletons,this.skeleton),s.skeleton=this.skeleton.uuid)),this.material!==void 0)if(Array.isArray(this.material)){let o=[];for(let c=0,l=this.material.length;c<l;c++)o.push(r(t.materials,this.material[c]));s.material=o}else s.material=r(t.materials,this.material);if(this.children.length>0){s.children=[];for(let o=0;o<this.children.length;o++)s.children.push(this.children[o].toJSON(t).object)}if(this.animations.length>0){s.animations=[];for(let o=0;o<this.animations.length;o++){let c=this.animations[o];s.animations.push(r(t.animations,c))}}if(e){let o=a(t.geometries),c=a(t.materials),l=a(t.textures),h=a(t.images),d=a(t.shapes),f=a(t.skeletons),u=a(t.animations),p=a(t.nodes);o.length>0&&(n.geometries=o),c.length>0&&(n.materials=c),l.length>0&&(n.textures=l),h.length>0&&(n.images=h),d.length>0&&(n.shapes=d),f.length>0&&(n.skeletons=f),u.length>0&&(n.animations=u),p.length>0&&(n.nodes=p)}return n.object=s,n;function a(o){let c=[];for(let l in o){let h=o[l];delete h.metadata,c.push(h)}return c}}clone(t){return new this.constructor().copy(this,t)}copy(t,e=!0){if(this.name=t.name,this.up.copy(t.up),this.position.copy(t.position),this.rotation.order=t.rotation.order,this.quaternion.copy(t.quaternion),this.scale.copy(t.scale),this.pivot=t.pivot!==null?t.pivot.clone():null,this.matrix.copy(t.matrix),this.matrixWorld.copy(t.matrixWorld),this.matrixAutoUpdate=t.matrixAutoUpdate,this.matrixWorldAutoUpdate=t.matrixWorldAutoUpdate,this.matrixWorldNeedsUpdate=t.matrixWorldNeedsUpdate,this.layers.mask=t.layers.mask,this.visible=t.visible,this.castShadow=t.castShadow,this.receiveShadow=t.receiveShadow,this.frustumCulled=t.frustumCulled,this.renderOrder=t.renderOrder,this.static=t.static,this.animations=t.animations.slice(),this.userData=JSON.parse(JSON.stringify(t.userData)),e===!0)for(let n=0;n<t.children.length;n++){let s=t.children[n];this.add(s.clone())}return this}dispose(){this.dispatchEvent({type:"dispose"})}};qe.DEFAULT_UP=new k(0,1,0);qe.DEFAULT_MATRIX_AUTO_UPDATE=!0;qe.DEFAULT_MATRIX_WORLD_AUTO_UPDATE=!0;var _n=class extends qe{constructor(){super(),this.isGroup=!0,this.type="Group"}},Ff={type:"move"},ks=class{constructor(){this._targetRay=null,this._grip=null,this._hand=null}getHandSpace(){return this._hand===null&&(this._hand=new _n,this._hand.matrixAutoUpdate=!1,this._hand.visible=!1,this._hand.joints={},this._hand.inputState={pinching:!1}),this._hand}getTargetRaySpace(){return this._targetRay===null&&(this._targetRay=new _n,this._targetRay.matrixAutoUpdate=!1,this._targetRay.visible=!1,this._targetRay.hasLinearVelocity=!1,this._targetRay.linearVelocity=new k,this._targetRay.hasAngularVelocity=!1,this._targetRay.angularVelocity=new k),this._targetRay}getGripSpace(){return this._grip===null&&(this._grip=new _n,this._grip.matrixAutoUpdate=!1,this._grip.visible=!1,this._grip.hasLinearVelocity=!1,this._grip.linearVelocity=new k,this._grip.hasAngularVelocity=!1,this._grip.angularVelocity=new k,this._grip.eventsEnabled=!1),this._grip}dispatchEvent(t){return this._targetRay!==null&&this._targetRay.dispatchEvent(t),this._grip!==null&&this._grip.dispatchEvent(t),this._hand!==null&&this._hand.dispatchEvent(t),this}connect(t){if(t&&t.hand){let e=this._hand;if(e)for(let n of t.hand.values())this._getHandJoint(e,n)}return this.dispatchEvent({type:"connected",data:t}),this}disconnect(t){return this.dispatchEvent({type:"disconnected",data:t}),this._targetRay!==null&&(this._targetRay.visible=!1),this._grip!==null&&(this._grip.visible=!1),this._hand!==null&&(this._hand.visible=!1),this}update(t,e,n){let s=null,r=null,a=null,o=this._targetRay,c=this._grip,l=this._hand;if(t&&e.session.visibilityState!=="visible-blurred"){if(l&&t.hand){a=!0;for(let v of t.hand.values()){let g=e.getJointPose(v,n),m=this._getHandJoint(l,v);g!==null&&(m.matrix.fromArray(g.transform.matrix),m.matrix.decompose(m.position,m.quaternion,m.scale),m.matrixWorldNeedsUpdate=!0,m.jointRadius=g.radius),m.visible=g!==null}let h=l.joints["index-finger-tip"],d=l.joints["thumb-tip"],f=h.position.distanceTo(d.position),u=.02,p=.005;l.inputState.pinching&&f>u+p?(l.inputState.pinching=!1,this.dispatchEvent({type:"pinchend",handedness:t.handedness,target:this})):!l.inputState.pinching&&f<=u-p&&(l.inputState.pinching=!0,this.dispatchEvent({type:"pinchstart",handedness:t.handedness,target:this}))}else c!==null&&t.gripSpace&&(r=e.getPose(t.gripSpace,n),r!==null&&(c.matrix.fromArray(r.transform.matrix),c.matrix.decompose(c.position,c.quaternion,c.scale),c.matrixWorldNeedsUpdate=!0,r.linearVelocity?(c.hasLinearVelocity=!0,c.linearVelocity.copy(r.linearVelocity)):c.hasLinearVelocity=!1,r.angularVelocity?(c.hasAngularVelocity=!0,c.angularVelocity.copy(r.angularVelocity)):c.hasAngularVelocity=!1,c.eventsEnabled&&c.dispatchEvent({type:"gripUpdated",data:t,target:this})));o!==null&&(s=e.getPose(t.targetRaySpace,n),s===null&&r!==null&&(s=r),s!==null&&(o.matrix.fromArray(s.transform.matrix),o.matrix.decompose(o.position,o.quaternion,o.scale),o.matrixWorldNeedsUpdate=!0,s.linearVelocity?(o.hasLinearVelocity=!0,o.linearVelocity.copy(s.linearVelocity)):o.hasLinearVelocity=!1,s.angularVelocity?(o.hasAngularVelocity=!0,o.angularVelocity.copy(s.angularVelocity)):o.hasAngularVelocity=!1,this.dispatchEvent(Ff)))}return o!==null&&(o.visible=s!==null),c!==null&&(c.visible=r!==null),l!==null&&(l.visible=a!==null),this}_getHandJoint(t,e){if(t.joints[e.jointName]===void 0){let n=new _n;n.matrixAutoUpdate=!1,n.visible=!1,t.joints[e.jointName]=n,t.add(n)}return t.joints[e.jointName]}},Fu={aliceblue:15792383,antiquewhite:16444375,aqua:65535,aquamarine:8388564,azure:15794175,beige:16119260,bisque:16770244,black:0,blanchedalmond:16772045,blue:255,blueviolet:9055202,brown:10824234,burlywood:14596231,cadetblue:6266528,chartreuse:8388352,chocolate:13789470,coral:16744272,cornflowerblue:6591981,cornsilk:16775388,crimson:14423100,cyan:65535,darkblue:139,darkcyan:35723,darkgoldenrod:12092939,darkgray:11119017,darkgreen:25600,darkgrey:11119017,darkkhaki:12433259,darkmagenta:9109643,darkolivegreen:5597999,darkorange:16747520,darkorchid:10040012,darkred:9109504,darksalmon:15308410,darkseagreen:9419919,darkslateblue:4734347,darkslategray:3100495,darkslategrey:3100495,darkturquoise:52945,darkviolet:9699539,deeppink:16716947,deepskyblue:49151,dimgray:6908265,dimgrey:6908265,dodgerblue:2003199,firebrick:11674146,floralwhite:16775920,forestgreen:2263842,fuchsia:16711935,gainsboro:14474460,ghostwhite:16316671,gold:16766720,goldenrod:14329120,gray:8421504,green:32768,greenyellow:11403055,grey:8421504,honeydew:15794160,hotpink:16738740,indianred:13458524,indigo:4915330,ivory:16777200,khaki:15787660,lavender:15132410,lavenderblush:16773365,lawngreen:8190976,lemonchiffon:16775885,lightblue:11393254,lightcoral:15761536,lightcyan:14745599,lightgoldenrodyellow:16448210,lightgray:13882323,lightgreen:9498256,lightgrey:13882323,lightpink:16758465,lightsalmon:16752762,lightseagreen:2142890,lightskyblue:8900346,lightslategray:7833753,lightslategrey:7833753,lightsteelblue:11584734,lightyellow:16777184,lime:65280,limegreen:3329330,linen:16445670,magenta:16711935,maroon:8388608,mediumaquamarine:6737322,mediumblue:205,mediumorchid:12211667,mediumpurple:9662683,mediumseagreen:3978097,mediumslateblue:8087790,mediumspringgreen:64154,mediumturquoise:4772300,mediumvioletred:13047173,midnightblue:1644912,mintcream:16121850,mistyrose:16770273,moccasin:16770229,navajowhite:16768685,navy:128,oldlace:16643558,olive:8421376,olivedrab:7048739,orange:16753920,orangered:16729344,orchid:14315734,palegoldenrod:15657130,palegreen:10025880,paleturquoise:11529966,palevioletred:14381203,papayawhip:16773077,peachpuff:16767673,peru:13468991,pink:16761035,plum:14524637,powderblue:11591910,purple:8388736,rebeccapurple:6697881,red:16711680,rosybrown:12357519,royalblue:4286945,saddlebrown:9127187,salmon:16416882,sandybrown:16032864,seagreen:3050327,seashell:16774638,sienna:10506797,silver:12632256,skyblue:8900331,slateblue:6970061,slategray:7372944,slategrey:7372944,snow:16775930,springgreen:65407,steelblue:4620980,tan:13808780,teal:32896,thistle:14204888,tomato:16737095,turquoise:4251856,violet:15631086,wheat:16113331,white:16777215,whitesmoke:16119285,yellow:16776960,yellowgreen:10145074},Ni={h:0,s:0,l:0},ca={h:0,s:0,l:0};function Ic(i,t,e){return e<0&&(e+=1),e>1&&(e-=1),e<1/6?i+(t-i)*6*e:e<1/2?t:e<2/3?i+(t-i)*6*(2/3-e):i}var Lt=class{constructor(t,e,n){return this.isColor=!0,this.r=1,this.g=1,this.b=1,this.set(t,e,n)}set(t,e,n){if(e===void 0&&n===void 0){let s=t;s&&s.isColor?this.copy(s):typeof s=="number"?this.setHex(s):typeof s=="string"&&this.setStyle(s)}else this.setRGB(t,e,n);return this}setScalar(t){return this.r=t,this.g=t,this.b=t,this}setHex(t,e=Oe){return t=Math.floor(t),this.r=(t>>16&255)/255,this.g=(t>>8&255)/255,this.b=(t&255)/255,re.colorSpaceToWorking(this,e),this}setRGB(t,e,n,s=re.workingColorSpace){return this.r=t,this.g=e,this.b=n,re.colorSpaceToWorking(this,s),this}setHSL(t,e,n,s=re.workingColorSpace){if(t=bl(t,1),e=ne(e,0,1),n=ne(n,0,1),e===0)this.r=this.g=this.b=n;else{let r=n<=.5?n*(1+e):n+e-n*e,a=2*n-r;this.r=Ic(a,r,t+1/3),this.g=Ic(a,r,t),this.b=Ic(a,r,t-1/3)}return re.colorSpaceToWorking(this,s),this}setStyle(t,e=Oe){function n(r){r!==void 0&&parseFloat(r)<1&&zt("Color: Alpha component of "+t+" will be ignored.")}let s;if(s=/^(\w+)\(([^\)]*)\)/.exec(t)){let r,a=s[1],o=s[2];switch(a){case"rgb":case"rgba":if(r=/^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return n(r[4]),this.setRGB(Math.min(255,parseInt(r[1],10))/255,Math.min(255,parseInt(r[2],10))/255,Math.min(255,parseInt(r[3],10))/255,e);if(r=/^\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return n(r[4]),this.setRGB(Math.min(100,parseFloat(r[1]))/100,Math.min(100,parseFloat(r[2]))/100,Math.min(100,parseFloat(r[3]))/100,e);break;case"hsl":case"hsla":if(r=/^\s*([+-]?(?:\d+(?:\.\d+)?|\.\d+))\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return n(r[4]),this.setHSL(parseFloat(r[1])/360,parseFloat(r[2])/100,parseFloat(r[3])/100,e);break;default:zt("Color: Unknown color model "+t)}}else if(s=/^\#([A-Fa-f\d]+)$/.exec(t)){let r=s[1],a=r.length;if(a===3)return this.setRGB(parseInt(r.charAt(0),16)/15,parseInt(r.charAt(1),16)/15,parseInt(r.charAt(2),16)/15,e);if(a===6)return this.setHex(parseInt(r,16),e);zt("Color: Invalid hex color "+t)}else if(t&&t.length>0)return this.setColorName(t,e);return this}setColorName(t,e=Oe){let n=Fu[t.toLowerCase()];return n!==void 0?this.setHex(n,e):zt("Color: Unknown color "+t),this}clone(){return new this.constructor(this.r,this.g,this.b)}copy(t){return this.r=t.r,this.g=t.g,this.b=t.b,this}copySRGBToLinear(t){return this.r=Mi(t.r),this.g=Mi(t.g),this.b=Mi(t.b),this}copyLinearToSRGB(t){return this.r=Ds(t.r),this.g=Ds(t.g),this.b=Ds(t.b),this}convertSRGBToLinear(){return this.copySRGBToLinear(this),this}convertLinearToSRGB(){return this.copyLinearToSRGB(this),this}getHex(t=Oe){return re.workingToColorSpace(tn.copy(this),t),Math.round(ne(tn.r*255,0,255))*65536+Math.round(ne(tn.g*255,0,255))*256+Math.round(ne(tn.b*255,0,255))}getHexString(t=Oe){return("000000"+this.getHex(t).toString(16)).slice(-6)}getHSL(t,e=re.workingColorSpace){re.workingToColorSpace(tn.copy(this),e);let n=tn.r,s=tn.g,r=tn.b,a=Math.max(n,s,r),o=Math.min(n,s,r),c,l,h=(o+a)/2;if(o===a)c=0,l=0;else{let d=a-o;switch(l=h<=.5?d/(a+o):d/(2-a-o),a){case n:c=(s-r)/d+(s<r?6:0);break;case s:c=(r-n)/d+2;break;case r:c=(n-s)/d+4;break}c/=6}return t.h=c,t.s=l,t.l=h,t}getRGB(t,e=re.workingColorSpace){return re.workingToColorSpace(tn.copy(this),e),t.r=tn.r,t.g=tn.g,t.b=tn.b,t}getStyle(t=Oe){re.workingToColorSpace(tn.copy(this),t);let e=tn.r,n=tn.g,s=tn.b;return t!==Oe?`color(${t} ${e.toFixed(3)} ${n.toFixed(3)} ${s.toFixed(3)})`:`rgb(${Math.round(e*255)},${Math.round(n*255)},${Math.round(s*255)})`}offsetHSL(t,e,n){return this.getHSL(Ni),this.setHSL(Ni.h+t,Ni.s+e,Ni.l+n)}add(t){return this.r+=t.r,this.g+=t.g,this.b+=t.b,this}addColors(t,e){return this.r=t.r+e.r,this.g=t.g+e.g,this.b=t.b+e.b,this}addScalar(t){return this.r+=t,this.g+=t,this.b+=t,this}sub(t){return this.r=Math.max(0,this.r-t.r),this.g=Math.max(0,this.g-t.g),this.b=Math.max(0,this.b-t.b),this}multiply(t){return this.r*=t.r,this.g*=t.g,this.b*=t.b,this}multiplyScalar(t){return this.r*=t,this.g*=t,this.b*=t,this}lerp(t,e){return this.r+=(t.r-this.r)*e,this.g+=(t.g-this.g)*e,this.b+=(t.b-this.b)*e,this}lerpColors(t,e,n){return this.r=t.r+(e.r-t.r)*n,this.g=t.g+(e.g-t.g)*n,this.b=t.b+(e.b-t.b)*n,this}lerpHSL(t,e){this.getHSL(Ni),t.getHSL(ca);let n=xr(Ni.h,ca.h,e),s=xr(Ni.s,ca.s,e),r=xr(Ni.l,ca.l,e);return this.setHSL(n,s,r),this}setFromVector3(t){return this.r=t.x,this.g=t.y,this.b=t.z,this}applyMatrix3(t){let e=this.r,n=this.g,s=this.b,r=t.elements;return this.r=r[0]*e+r[3]*n+r[6]*s,this.g=r[1]*e+r[4]*n+r[7]*s,this.b=r[2]*e+r[5]*n+r[8]*s,this}equals(t){return t.r===this.r&&t.g===this.g&&t.b===this.b}fromArray(t,e=0){return this.r=t[e],this.g=t[e+1],this.b=t[e+2],this}toArray(t=[],e=0){return t[e]=this.r,t[e+1]=this.g,t[e+2]=this.b,t}fromBufferAttribute(t,e){return this.r=t.getX(e),this.g=t.getY(e),this.b=t.getZ(e),this}toJSON(){return this.getHex()}*[Symbol.iterator](){yield this.r,yield this.g,yield this.b}},tn=new Lt;Lt.NAMES=Fu;var Sr=class i{constructor(t,e=1,n=1e3){this.isFog=!0,this.name="",this.color=new Lt(t),this.near=e,this.far=n}clone(){return new i(this.color,this.near,this.far)}toJSON(){return{type:"Fog",name:this.name,color:this.color.getHex(),near:this.near,far:this.far}}},Er=class extends qe{constructor(){super(),this.isScene=!0,this.type="Scene",this.background=null,this.environment=null,this.fog=null,this.backgroundBlurriness=0,this.backgroundIntensity=1,this.backgroundRotation=new Pe,this.environmentIntensity=1,this.environmentRotation=new Pe,this.overrideMaterial=null,typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}copy(t,e){return super.copy(t,e),this.background=t.background!==null?t.background.clone():null,this.environment=t.environment!==null?t.environment.clone():null,this.fog=t.fog!==null?t.fog.clone():null,this.backgroundBlurriness=t.backgroundBlurriness,this.backgroundIntensity=t.backgroundIntensity,this.backgroundRotation.copy(t.backgroundRotation),this.environmentIntensity=t.environmentIntensity,this.environmentRotation.copy(t.environmentRotation),this.overrideMaterial=t.overrideMaterial!==null?t.overrideMaterial.clone():null,this.matrixAutoUpdate=t.matrixAutoUpdate,this}toJSON(t){let e=super.toJSON(t);return this.fog!==null&&(e.object.fog=this.fog.toJSON()),e.object.backgroundBlurriness=this.backgroundBlurriness,e.object.backgroundIntensity=this.backgroundIntensity,e.object.backgroundRotation=this.backgroundRotation.toArray(),e.object.environmentIntensity=this.environmentIntensity,e.object.environmentRotation=this.environmentRotation.toArray(),e}},Vn=new k,gi=new k,Lc=new k,xi=new k,Ss=new k,Es=new k,Ph=new k,Dc=new k,Nc=new k,Uc=new k,Fc=new ve,Oc=new ve,Bc=new ve,Bi=class i{constructor(t=new k,e=new k,n=new k){this.a=t,this.b=e,this.c=n}static getNormal(t,e,n,s){s.subVectors(n,e),Vn.subVectors(t,e),s.cross(Vn);let r=s.lengthSq();return r>0?s.multiplyScalar(1/Math.sqrt(r)):s.set(0,0,0)}static getBarycoord(t,e,n,s,r){Vn.subVectors(s,e),gi.subVectors(n,e),Lc.subVectors(t,e);let a=Vn.dot(Vn),o=Vn.dot(gi),c=Vn.dot(Lc),l=gi.dot(gi),h=gi.dot(Lc),d=a*l-o*o;if(d===0)return r.set(0,0,0),null;let f=1/d,u=(l*c-o*h)*f,p=(a*h-o*c)*f;return r.set(1-u-p,p,u)}static containsPoint(t,e,n,s){return this.getBarycoord(t,e,n,s,xi)===null?!1:xi.x>=0&&xi.y>=0&&xi.x+xi.y<=1}static getInterpolation(t,e,n,s,r,a,o,c){return this.getBarycoord(t,e,n,s,xi)===null?(c.x=0,c.y=0,"z"in c&&(c.z=0),"w"in c&&(c.w=0),null):(c.setScalar(0),c.addScaledVector(r,xi.x),c.addScaledVector(a,xi.y),c.addScaledVector(o,xi.z),c)}static getInterpolatedAttribute(t,e,n,s,r,a){return Fc.setScalar(0),Oc.setScalar(0),Bc.setScalar(0),Fc.fromBufferAttribute(t,e),Oc.fromBufferAttribute(t,n),Bc.fromBufferAttribute(t,s),a.setScalar(0),a.addScaledVector(Fc,r.x),a.addScaledVector(Oc,r.y),a.addScaledVector(Bc,r.z),a}static isFrontFacing(t,e,n,s){return Vn.subVectors(n,e),gi.subVectors(t,e),Vn.cross(gi).dot(s)<0}set(t,e,n){return this.a.copy(t),this.b.copy(e),this.c.copy(n),this}setFromPointsAndIndices(t,e,n,s){return this.a.copy(t[e]),this.b.copy(t[n]),this.c.copy(t[s]),this}setFromAttributeAndIndices(t,e,n,s){return this.a.fromBufferAttribute(t,e),this.b.fromBufferAttribute(t,n),this.c.fromBufferAttribute(t,s),this}clone(){return new this.constructor().copy(this)}copy(t){return this.a.copy(t.a),this.b.copy(t.b),this.c.copy(t.c),this}getArea(){return Vn.subVectors(this.c,this.b),gi.subVectors(this.a,this.b),Vn.cross(gi).length()*.5}getMidpoint(t){return t.addVectors(this.a,this.b).add(this.c).multiplyScalar(1/3)}getNormal(t){return i.getNormal(this.a,this.b,this.c,t)}getPlane(t){return t.setFromCoplanarPoints(this.a,this.b,this.c)}getBarycoord(t,e){return i.getBarycoord(t,this.a,this.b,this.c,e)}getInterpolation(t,e,n,s,r){return i.getInterpolation(t,this.a,this.b,this.c,e,n,s,r)}containsPoint(t){return i.containsPoint(t,this.a,this.b,this.c)}isFrontFacing(t){return i.isFrontFacing(this.a,this.b,this.c,t)}intersectsBox(t){return t.intersectsTriangle(this)}closestPointToPoint(t,e){let n=this.a,s=this.b,r=this.c,a,o;Ss.subVectors(s,n),Es.subVectors(r,n),Dc.subVectors(t,n);let c=Ss.dot(Dc),l=Es.dot(Dc);if(c<=0&&l<=0)return e.copy(n);Nc.subVectors(t,s);let h=Ss.dot(Nc),d=Es.dot(Nc);if(h>=0&&d<=h)return e.copy(s);let f=c*d-h*l;if(f<=0&&c>=0&&h<=0&&c-h>0)return a=c/(c-h),e.copy(n).addScaledVector(Ss,a);Uc.subVectors(t,r);let u=Ss.dot(Uc),p=Es.dot(Uc);if(p>=0&&u<=p)return e.copy(r);let v=u*l-c*p;if(v<=0&&l>=0&&p<=0)return o=l/(l-p),e.copy(n).addScaledVector(Es,o);let g=h*p-u*d;if(g<=0&&d-h>=0&&u-p>=0)return Ph.subVectors(r,s),o=(d-h)/(d-h+(u-p)),e.copy(s).addScaledVector(Ph,o);let m=1/(g+v+f);return a=v*m,o=f*m,e.copy(n).addScaledVector(Ss,a).addScaledVector(Es,o)}equals(t){return t.a.equals(this.a)&&t.b.equals(this.b)&&t.c.equals(this.c)}},ni=class{constructor(t=new k(1/0,1/0,1/0),e=new k(-1/0,-1/0,-1/0)){this.isBox3=!0,this.min=t,this.max=e}set(t,e){return this.min.copy(t),this.max.copy(e),this}setFromArray(t){this.makeEmpty();for(let e=0,n=t.length;e<n;e+=3)this.expandByPoint(Wn.fromArray(t,e));return this}setFromBufferAttribute(t){this.makeEmpty();for(let e=0,n=t.count;e<n;e++)this.expandByPoint(Wn.fromBufferAttribute(t,e));return this}setFromPoints(t){this.makeEmpty();for(let e=0,n=t.length;e<n;e++)this.expandByPoint(t[e]);return this}setFromCenterAndSize(t,e){let n=Wn.copy(e).multiplyScalar(.5);return this.min.copy(t).sub(n),this.max.copy(t).add(n),this}setFromObject(t,e=!1){return this.makeEmpty(),this.expandByObject(t,e)}clone(){return new this.constructor().copy(this)}copy(t){return this.min.copy(t.min),this.max.copy(t.max),this}makeEmpty(){return this.min.x=this.min.y=this.min.z=1/0,this.max.x=this.max.y=this.max.z=-1/0,this}isEmpty(){return this.max.x<this.min.x||this.max.y<this.min.y||this.max.z<this.min.z}getCenter(t){return this.isEmpty()?t.set(0,0,0):t.addVectors(this.min,this.max).multiplyScalar(.5)}getSize(t){return this.isEmpty()?t.set(0,0,0):t.subVectors(this.max,this.min)}expandByPoint(t){return this.min.min(t),this.max.max(t),this}expandByVector(t){return this.min.sub(t),this.max.add(t),this}expandByScalar(t){return this.min.addScalar(-t),this.max.addScalar(t),this}expandByObject(t,e=!1){t.updateWorldMatrix(!1,!1);let n=t.geometry;if(n!==void 0){let r=n.getAttribute("position");if(e===!0&&r!==void 0&&t.isInstancedMesh!==!0&&t.isBatchedMesh!==!0)for(let a=0,o=r.count;a<o;a++)t.isMesh===!0?t.getVertexPosition(a,Wn):Wn.fromBufferAttribute(r,a),Wn.applyMatrix4(t.matrixWorld),this.expandByPoint(Wn);else t.boundingBox!==void 0?(t.boundingBox===null&&t.computeBoundingBox(),la.copy(t.boundingBox)):(n.boundingBox===null&&n.computeBoundingBox(),la.copy(n.boundingBox)),la.applyMatrix4(t.matrixWorld),this.union(la)}let s=t.children;for(let r=0,a=s.length;r<a;r++)this.expandByObject(s[r],e);return this}containsPoint(t){return t.x>=this.min.x&&t.x<=this.max.x&&t.y>=this.min.y&&t.y<=this.max.y&&t.z>=this.min.z&&t.z<=this.max.z}containsBox(t){return this.min.x<=t.min.x&&t.max.x<=this.max.x&&this.min.y<=t.min.y&&t.max.y<=this.max.y&&this.min.z<=t.min.z&&t.max.z<=this.max.z}getParameter(t,e){return e.set((t.x-this.min.x)/(this.max.x-this.min.x),(t.y-this.min.y)/(this.max.y-this.min.y),(t.z-this.min.z)/(this.max.z-this.min.z))}intersectsBox(t){return t.max.x>=this.min.x&&t.min.x<=this.max.x&&t.max.y>=this.min.y&&t.min.y<=this.max.y&&t.max.z>=this.min.z&&t.min.z<=this.max.z}intersectsSphere(t){return this.clampPoint(t.center,Wn),Wn.distanceToSquared(t.center)<=t.radius*t.radius}intersectsPlane(t){let e,n;return t.normal.x>0?(e=t.normal.x*this.min.x,n=t.normal.x*this.max.x):(e=t.normal.x*this.max.x,n=t.normal.x*this.min.x),t.normal.y>0?(e+=t.normal.y*this.min.y,n+=t.normal.y*this.max.y):(e+=t.normal.y*this.max.y,n+=t.normal.y*this.min.y),t.normal.z>0?(e+=t.normal.z*this.min.z,n+=t.normal.z*this.max.z):(e+=t.normal.z*this.max.z,n+=t.normal.z*this.min.z),e<=-t.constant&&n>=-t.constant}intersectsTriangle(t){if(this.isEmpty())return!1;this.getCenter(lr),ha.subVectors(this.max,lr),ws.subVectors(t.a,lr),bs.subVectors(t.b,lr),Ts.subVectors(t.c,lr),Ui.subVectors(bs,ws),Fi.subVectors(Ts,bs),ji.subVectors(ws,Ts);let e=[0,-Ui.z,Ui.y,0,-Fi.z,Fi.y,0,-ji.z,ji.y,Ui.z,0,-Ui.x,Fi.z,0,-Fi.x,ji.z,0,-ji.x,-Ui.y,Ui.x,0,-Fi.y,Fi.x,0,-ji.y,ji.x,0];return!zc(e,ws,bs,Ts,ha)||(e=[1,0,0,0,1,0,0,0,1],!zc(e,ws,bs,Ts,ha))?!1:(ua.crossVectors(Ui,Fi),e=[ua.x,ua.y,ua.z],zc(e,ws,bs,Ts,ha))}clampPoint(t,e){return e.copy(t).clamp(this.min,this.max)}distanceToPoint(t){return this.clampPoint(t,Wn).distanceTo(t)}getBoundingSphere(t){return this.isEmpty()?t.makeEmpty():(this.getCenter(t.center),t.radius=this.getSize(Wn).length()*.5),t}intersect(t){return this.min.max(t.min),this.max.min(t.max),this.isEmpty()&&this.makeEmpty(),this}union(t){return this.min.min(t.min),this.max.max(t.max),this}applyMatrix4(t){return this.isEmpty()?this:(_i[0].set(this.min.x,this.min.y,this.min.z).applyMatrix4(t),_i[1].set(this.min.x,this.min.y,this.max.z).applyMatrix4(t),_i[2].set(this.min.x,this.max.y,this.min.z).applyMatrix4(t),_i[3].set(this.min.x,this.max.y,this.max.z).applyMatrix4(t),_i[4].set(this.max.x,this.min.y,this.min.z).applyMatrix4(t),_i[5].set(this.max.x,this.min.y,this.max.z).applyMatrix4(t),_i[6].set(this.max.x,this.max.y,this.min.z).applyMatrix4(t),_i[7].set(this.max.x,this.max.y,this.max.z).applyMatrix4(t),this.setFromPoints(_i),this)}translate(t){return this.min.add(t),this.max.add(t),this}equals(t){return t.min.equals(this.min)&&t.max.equals(this.max)}toJSON(){return{min:this.min.toArray(),max:this.max.toArray()}}fromJSON(t){return this.min.fromArray(t.min),this.max.fromArray(t.max),this}},_i=[new k,new k,new k,new k,new k,new k,new k,new k],Wn=new k,la=new ni,ws=new k,bs=new k,Ts=new k,Ui=new k,Fi=new k,ji=new k,lr=new k,ha=new k,ua=new k,Qi=new k;function zc(i,t,e,n,s){for(let r=0,a=i.length-3;r<=a;r+=3){Qi.fromArray(i,r);let o=s.x*Math.abs(Qi.x)+s.y*Math.abs(Qi.y)+s.z*Math.abs(Qi.z),c=t.dot(Qi),l=e.dot(Qi),h=n.dot(Qi);if(Math.max(-Math.max(c,l,h),Math.min(c,l,h))>o)return!1}return!0}var yi=Of();function Of(){let i=new ArrayBuffer(4),t=new Float32Array(i),e=new Uint32Array(i),n=new Uint32Array(512),s=new Uint32Array(512);for(let c=0;c<256;++c){let l=c-127;l<-27?(n[c]=0,n[c|256]=32768,s[c]=24,s[c|256]=24):l<-14?(n[c]=1024>>-l-14,n[c|256]=1024>>-l-14|32768,s[c]=-l-1,s[c|256]=-l-1):l<=15?(n[c]=l+15<<10,n[c|256]=l+15<<10|32768,s[c]=13,s[c|256]=13):l<128?(n[c]=31744,n[c|256]=64512,s[c]=24,s[c|256]=24):(n[c]=31744,n[c|256]=64512,s[c]=13,s[c|256]=13)}let r=new Uint32Array(2048),a=new Uint32Array(64),o=new Uint32Array(64);for(let c=1;c<1024;++c){let l=c<<13,h=0;for(;(l&8388608)===0;)l<<=1,h-=8388608;l&=-8388609,h+=947912704,r[c]=l|h}for(let c=1024;c<2048;++c)r[c]=939524096+(c-1024<<13);for(let c=1;c<31;++c)a[c]=c<<23;a[31]=1199570944,a[32]=2147483648;for(let c=33;c<63;++c)a[c]=2147483648+(c-32<<23);a[63]=3347054592;for(let c=1;c<64;++c)c!==32&&(o[c]=1024);return{floatView:t,uint32View:e,baseTable:n,shiftTable:s,mantissaTable:r,exponentTable:a,offsetTable:o}}function Bf(i){Math.abs(i)>65504&&zt("DataUtils.toHalfFloat(): Value out of range."),i=ne(i,-65504,65504),yi.floatView[0]=i;let t=yi.uint32View[0],e=t>>23&511;return yi.baseTable[e]+((t&8388607)>>yi.shiftTable[e])}function zf(i){let t=i>>10;return yi.uint32View[0]=yi.mantissaTable[yi.offsetTable[t]+(i&1023)]+yi.exponentTable[t],yi.floatView[0]}var wr=class{static toHalfFloat(t){return Bf(t)}static fromHalfFloat(t){return zf(t)}},Ne=new k,da=new Ut,Hf=0,hn=class extends ei{constructor(t,e,n=!1){if(super(),Array.isArray(t))throw new TypeError("THREE.BufferAttribute: array should be a Typed Array.");this.isBufferAttribute=!0,Object.defineProperty(this,"id",{value:Hf++}),this.name="",this.array=t,this.itemSize=e,this.count=t!==void 0?t.length/e:0,this.normalized=n,this.usage=Cu,this.updateRanges=[],this.gpuType=Fn,this.version=0,this._normalizationScale=t!==void 0?Al(t):void 0}onUploadCallback(){}set needsUpdate(t){t===!0&&this.version++}setUsage(t){return this.usage=t,this}addUpdateRange(t,e){this.updateRanges.push({start:t,count:e})}clearUpdateRanges(){this.updateRanges.length=0}copy(t){return this.name=t.name,this.array=new t.array.constructor(t.array),this.itemSize=t.itemSize,this.count=t.count,this.normalized=t.normalized,this.usage=t.usage,this.gpuType=t.gpuType,this._normalizationScale=t._normalizationScale,this}copyAt(t,e,n){t*=this.itemSize,n*=e.itemSize;for(let s=0,r=this.itemSize;s<r;s++)this.array[t+s]=e.array[n+s];return this}copyArray(t){return this.array.set(t),this}applyMatrix3(t){if(this.itemSize===2)for(let e=0,n=this.count;e<n;e++)da.fromBufferAttribute(this,e),da.applyMatrix3(t),this.setXY(e,da.x,da.y);else if(this.itemSize===3)for(let e=0,n=this.count;e<n;e++)Ne.fromBufferAttribute(this,e),Ne.applyMatrix3(t),this.setXYZ(e,Ne.x,Ne.y,Ne.z);return this}applyMatrix4(t){for(let e=0,n=this.count;e<n;e++)Ne.fromBufferAttribute(this,e),Ne.applyMatrix4(t),this.setXYZ(e,Ne.x,Ne.y,Ne.z);return this}applyNormalMatrix(t){for(let e=0,n=this.count;e<n;e++)Ne.fromBufferAttribute(this,e),Ne.applyNormalMatrix(t),this.setXYZ(e,Ne.x,Ne.y,Ne.z);return this}transformDirection(t){for(let e=0,n=this.count;e<n;e++)Ne.fromBufferAttribute(this,e),Ne.transformDirection(t),this.setXYZ(e,Ne.x,Ne.y,Ne.z);return this}set(t,e=0){return this.array.set(t,e),this}getComponent(t,e){let n=this.array[t*this.itemSize+e];return this.normalized&&(n=this._denormalize(n)),n}setComponent(t,e,n){return this.normalized&&(n=this._normalize(n)),this.array[t*this.itemSize+e]=n,this}getX(t){let e=this.array[t*this.itemSize];return this.normalized&&(e=this._denormalize(e)),e}setX(t,e){return this.normalized&&(e=this._normalize(e)),this.array[t*this.itemSize]=e,this}getY(t){let e=this.array[t*this.itemSize+1];return this.normalized&&(e=this._denormalize(e)),e}setY(t,e){return this.normalized&&(e=this._normalize(e)),this.array[t*this.itemSize+1]=e,this}getZ(t){let e=this.array[t*this.itemSize+2];return this.normalized&&(e=this._denormalize(e)),e}setZ(t,e){return this.normalized&&(e=this._normalize(e)),this.array[t*this.itemSize+2]=e,this}getW(t){let e=this.array[t*this.itemSize+3];return this.normalized&&(e=this._denormalize(e)),e}setW(t,e){return this.normalized&&(e=this._normalize(e)),this.array[t*this.itemSize+3]=e,this}setXY(t,e,n){return t*=this.itemSize,this.normalized&&(e=this._normalize(e),n=this._normalize(n)),this.array[t+0]=e,this.array[t+1]=n,this}setXYZ(t,e,n,s){return t*=this.itemSize,this.normalized&&(e=this._normalize(e),n=this._normalize(n),s=this._normalize(s)),this.array[t+0]=e,this.array[t+1]=n,this.array[t+2]=s,this}setXYZW(t,e,n,s,r){return t*=this.itemSize,this.normalized&&(e=this._normalize(e),n=this._normalize(n),s=this._normalize(s),r=this._normalize(r)),this.array[t+0]=e,this.array[t+1]=n,this.array[t+2]=s,this.array[t+3]=r,this}onUpload(t){return this.onUploadCallback=t,this}clone(){return new this.constructor(this.array,this.itemSize).copy(this)}toJSON(){let t={itemSize:this.itemSize,type:this.array.constructor.name,array:Array.from(this.array),normalized:this.normalized};return t.name=this.name,t.usage=this.usage,t.gpuType=this.gpuType,t}dispose(){this.dispatchEvent({type:"dispose"})}_denormalize(t){let e=this._normalizationScale;return e!==void 0?Math.max(t/e,-1):Nu(t,this.array)}_normalize(t){let e=this._normalizationScale;return e!==void 0?Math.round(t*e):Uu(t,this.array)}};var ns=class extends hn{constructor(t,e,n){super(new Uint16Array(t),e,n)}};var is=class extends hn{constructor(t,e,n){super(new Uint32Array(t),e,n)}};var Mt=class extends hn{constructor(t,e,n){super(new Float32Array(t),e,n)}},kf=new ni,hr=new k,Hc=new k,ii=class{constructor(t=new k,e=-1){this.isSphere=!0,this.center=t,this.radius=e}set(t,e){return this.center.copy(t),this.radius=e,this}setFromPoints(t,e){let n=this.center;e!==void 0?n.copy(e):kf.setFromPoints(t).getCenter(n);let s=0;for(let r=0,a=t.length;r<a;r++)s=Math.max(s,n.distanceToSquared(t[r]));return this.radius=Math.sqrt(s),this}copy(t){return this.center.copy(t.center),this.radius=t.radius,this}isEmpty(){return this.radius<0}makeEmpty(){return this.center.set(0,0,0),this.radius=-1,this}containsPoint(t){return t.distanceToSquared(this.center)<=this.radius*this.radius}distanceToPoint(t){return t.distanceTo(this.center)-this.radius}intersectsSphere(t){let e=this.radius+t.radius;return t.center.distanceToSquared(this.center)<=e*e}intersectsBox(t){return t.intersectsSphere(this)}intersectsPlane(t){return Math.abs(t.distanceToPoint(this.center))<=this.radius}clampPoint(t,e){let n=this.center.distanceToSquared(t);return e.copy(t),n>this.radius*this.radius&&(e.sub(this.center).normalize(),e.multiplyScalar(this.radius).add(this.center)),e}getBoundingBox(t){return this.isEmpty()?(t.makeEmpty(),t):(t.set(this.center,this.center),t.expandByScalar(this.radius),t)}applyMatrix4(t){return this.center.applyMatrix4(t),this.radius=this.radius*t.getMaxScaleOnAxis(),this}translate(t){return this.center.add(t),this}expandByPoint(t){if(this.isEmpty())return this.center.copy(t),this.radius=0,this;hr.subVectors(t,this.center);let e=hr.lengthSq();if(e>this.radius*this.radius){let n=Math.sqrt(e),s=(n-this.radius)*.5;this.center.addScaledVector(hr,s/n),this.radius+=s}return this}union(t){return t.isEmpty()?this:this.isEmpty()?(this.copy(t),this):(this.center.equals(t.center)===!0?this.radius=Math.max(this.radius,t.radius):(Hc.subVectors(t.center,this.center).setLength(t.radius),this.expandByPoint(hr.copy(t.center).add(Hc)),this.expandByPoint(hr.copy(t.center).sub(Hc))),this)}equals(t){return t.center.equals(this.center)&&t.radius===this.radius}clone(){return new this.constructor().copy(this)}toJSON(){return{radius:this.radius,center:this.center.toArray()}}fromJSON(t){return this.radius=t.radius,this.center.fromArray(t.center),this}},Gf=0,In=new Vt,kc=new qe,As=new k,xn=new ni,ur=new ni,We=new k,$t=class i extends ei{constructor(){super(),this.isBufferGeometry=!0,Object.defineProperty(this,"id",{value:Gf++}),this.uuid=Js(),this.name="",this.type="BufferGeometry",this.index=null,this.indirect=null,this.indirectOffset=0,this.attributes={},this.morphAttributes={},this.morphTargetsRelative=!1,this.groups=[],this.boundingBox=null,this.boundingSphere=null,this.drawRange={start:0,count:1/0},this.userData={},this._transformed=!1}getIndex(){return this.index}setIndex(t){return Array.isArray(t)?this.index=new(hf(t)?is:ns)(t,1):this.index=t,this}setIndirect(t,e=0){return this.indirect=t,this.indirectOffset=e,this}getIndirect(){return this.indirect}getAttribute(t){return this.attributes[t]}setAttribute(t,e){return this.attributes[t]=e,this}deleteAttribute(t){return delete this.attributes[t],this}hasAttribute(t){return this.attributes[t]!==void 0}addGroup(t,e,n=0){this.groups.push({start:t,count:e,materialIndex:n})}clearGroups(){this.groups=[]}setDrawRange(t,e){this.drawRange.start=t,this.drawRange.count=e}applyMatrix4(t){let e=this.attributes.position;e!==void 0&&(e.applyMatrix4(t),e.needsUpdate=!0);let n=this.attributes.normal;if(n!==void 0){let r=new kt().getNormalMatrix(t);n.applyNormalMatrix(r),n.needsUpdate=!0}let s=this.attributes.tangent;return s!==void 0&&(s.transformDirection(t),s.needsUpdate=!0),this.boundingBox!==null&&this.computeBoundingBox(),this.boundingSphere!==null&&this.computeBoundingSphere(),this._transformed=!0,this}applyQuaternion(t){return In.makeRotationFromQuaternion(t),this.applyMatrix4(In),this}rotateX(t){return In.makeRotationX(t),this.applyMatrix4(In),this}rotateY(t){return In.makeRotationY(t),this.applyMatrix4(In),this}rotateZ(t){return In.makeRotationZ(t),this.applyMatrix4(In),this}translate(t,e,n){return In.makeTranslation(t,e,n),this.applyMatrix4(In),this}scale(t,e,n){return In.makeScale(t,e,n),this.applyMatrix4(In),this}lookAt(t){return kc.lookAt(t),kc.updateMatrix(),this.applyMatrix4(kc.matrix),this}center(){return this.computeBoundingBox(),this.boundingBox.getCenter(As).negate(),this.translate(As.x,As.y,As.z),this}setFromPoints(t){let e=this.getAttribute("position");if(e===void 0){let n=[];for(let s=0,r=t.length;s<r;s++){let a=t[s];n.push(a.x,a.y,a.z||0)}this.setAttribute("position",new Mt(n,3))}else{let n=Math.min(t.length,e.count);for(let s=0;s<n;s++){let r=t[s];e.setXYZ(s,r.x,r.y,r.z||0)}t.length>e.count&&zt("BufferGeometry: Buffer size too small for points data. Use .dispose() and create a new geometry."),e.needsUpdate=!0}return this}computeBoundingBox(){this.boundingBox===null&&(this.boundingBox=new ni);let t=this.attributes.position,e=this.morphAttributes.position;if(t&&t.isGLBufferAttribute){Wt("BufferGeometry.computeBoundingBox(): GLBufferAttribute requires a manual bounding box.",this),this.boundingBox.set(new k(-1/0,-1/0,-1/0),new k(1/0,1/0,1/0));return}if(t!==void 0){if(this.boundingBox.setFromBufferAttribute(t),e)for(let n=0,s=e.length;n<s;n++){let r=e[n];xn.setFromBufferAttribute(r),this.morphTargetsRelative?(We.addVectors(this.boundingBox.min,xn.min),this.boundingBox.expandByPoint(We),We.addVectors(this.boundingBox.max,xn.max),this.boundingBox.expandByPoint(We)):(this.boundingBox.expandByPoint(xn.min),this.boundingBox.expandByPoint(xn.max))}}else this.boundingBox.makeEmpty();(isNaN(this.boundingBox.min.x)||isNaN(this.boundingBox.min.y)||isNaN(this.boundingBox.min.z))&&Wt('BufferGeometry.computeBoundingBox(): Computed min/max have NaN values. The "position" attribute is likely to have NaN values.',this)}computeBoundingSphere(){this.boundingSphere===null&&(this.boundingSphere=new ii);let t=this.attributes.position,e=this.morphAttributes.position;if(t&&t.isGLBufferAttribute){Wt("BufferGeometry.computeBoundingSphere(): GLBufferAttribute requires a manual bounding sphere.",this),this.boundingSphere.set(new k,1/0);return}if(t){let n=this.boundingSphere.center;if(xn.setFromBufferAttribute(t),e)for(let r=0,a=e.length;r<a;r++){let o=e[r];ur.setFromBufferAttribute(o),this.morphTargetsRelative?(We.addVectors(xn.min,ur.min),xn.expandByPoint(We),We.addVectors(xn.max,ur.max),xn.expandByPoint(We)):(xn.expandByPoint(ur.min),xn.expandByPoint(ur.max))}xn.getCenter(n);let s=0;for(let r=0,a=t.count;r<a;r++)We.fromBufferAttribute(t,r),s=Math.max(s,n.distanceToSquared(We));if(e)for(let r=0,a=e.length;r<a;r++){let o=e[r],c=this.morphTargetsRelative;for(let l=0,h=o.count;l<h;l++)We.fromBufferAttribute(o,l),c&&(As.fromBufferAttribute(t,l),We.add(As)),s=Math.max(s,n.distanceToSquared(We))}this.boundingSphere.radius=Math.sqrt(s),isNaN(this.boundingSphere.radius)&&Wt('BufferGeometry.computeBoundingSphere(): Computed radius is NaN. The "position" attribute is likely to have NaN values.',this)}}computeTangents(){let t=this.index,e=this.attributes;if(t===null||e.position===void 0||e.normal===void 0||e.uv===void 0){Wt("BufferGeometry: .computeTangents() failed. Missing required attributes (index, position, normal or uv)");return}let n=e.position,s=e.normal,r=e.uv,a=this.getAttribute("tangent");(a===void 0||a.count!==n.count)&&(a=new hn(new Float32Array(4*n.count),4),this.setAttribute("tangent",a));let o=[],c=[],l=new Uint8Array(n.count);for(let b=0;b<n.count;b++)o[b]=new k,c[b]=new k;let h=new k,d=new k,f=new k,u=new Ut,p=new Ut,v=new Ut,g=new k,m=new k;function _(b,T,R){l[b]=l[T]=l[R]=1,h.fromBufferAttribute(n,b),d.fromBufferAttribute(n,T),f.fromBufferAttribute(n,R),u.fromBufferAttribute(r,b),p.fromBufferAttribute(r,T),v.fromBufferAttribute(r,R),d.sub(h),f.sub(h),p.sub(u),v.sub(u);let L=1/(p.x*v.y-v.x*p.y);isFinite(L)&&(g.copy(d).multiplyScalar(v.y).addScaledVector(f,-p.y).multiplyScalar(L),m.copy(f).multiplyScalar(p.x).addScaledVector(d,-v.x).multiplyScalar(L),o[b].add(g),o[T].add(g),o[R].add(g),c[b].add(m),c[T].add(m),c[R].add(m))}let E=this.groups;E.length===0&&(E=[{start:0,count:t.count}]);for(let b=0,T=E.length;b<T;++b){let R=E[b],L=R.start,F=R.count;for(let I=L,B=L+F;I<B;I+=3)_(t.getX(I+0),t.getX(I+1),t.getX(I+2))}let M=new k,w=new k,S=new k,x=new k;function y(b){S.fromBufferAttribute(s,b),x.copy(S);let T=o[b];M.copy(T),M.sub(S.multiplyScalar(S.dot(T))).normalize(),w.crossVectors(x,T);let L=w.dot(c[b])<0?-1:1;a.setXYZW(b,M.x,M.y,M.z,L)}for(let b=0,T=n.count;b<T;++b)l[b]&&y(b);this._transformed=!0}computeVertexNormals(){let t=this.index,e=this.getAttribute("position");if(e!==void 0){let n=this.getAttribute("normal");if(n===void 0||n.count!==e.count)n=new hn(new Float32Array(e.count*3),3),this.setAttribute("normal",n);else for(let f=0,u=n.count;f<u;f++)n.setXYZ(f,0,0,0);let s=new k,r=new k,a=new k,o=new k,c=new k,l=new k,h=new k,d=new k;if(t)for(let f=0,u=t.count;f<u;f+=3){let p=t.getX(f+0),v=t.getX(f+1),g=t.getX(f+2);s.fromBufferAttribute(e,p),r.fromBufferAttribute(e,v),a.fromBufferAttribute(e,g),h.subVectors(a,r),d.subVectors(s,r),h.cross(d),o.fromBufferAttribute(n,p),c.fromBufferAttribute(n,v),l.fromBufferAttribute(n,g),o.add(h),c.add(h),l.add(h),n.setXYZ(p,o.x,o.y,o.z),n.setXYZ(v,c.x,c.y,c.z),n.setXYZ(g,l.x,l.y,l.z)}else for(let f=0,u=e.count;f<u;f+=3)s.fromBufferAttribute(e,f+0),r.fromBufferAttribute(e,f+1),a.fromBufferAttribute(e,f+2),h.subVectors(a,r),d.subVectors(s,r),h.cross(d),n.setXYZ(f+0,h.x,h.y,h.z),n.setXYZ(f+1,h.x,h.y,h.z),n.setXYZ(f+2,h.x,h.y,h.z);this.normalizeNormals(),n.needsUpdate=!0}}normalizeNormals(){let t=this.attributes.normal;for(let e=0,n=t.count;e<n;e++)We.fromBufferAttribute(t,e),We.normalize(),t.setXYZ(e,We.x,We.y,We.z)}toNonIndexed(){function t(o,c){let l=o.array,h=o.itemSize,d=o.normalized,f=new l.constructor(c.length*h),u=0,p=0;for(let v=0,g=c.length;v<g;v++){o.isInterleavedBufferAttribute?u=c[v]*o.data.stride+o.offset:u=c[v]*h;for(let m=0;m<h;m++)f[p++]=l[u++]}return new hn(f,h,d)}if(this.index===null)return zt("BufferGeometry.toNonIndexed(): BufferGeometry is already non-indexed."),this;let e=new i,n=this.index.array,s=this.attributes;for(let o in s){let c=s[o],l=t(c,n);e.setAttribute(o,l)}let r=this.morphAttributes;for(let o in r){let c=[],l=r[o];for(let h=0,d=l.length;h<d;h++){let f=l[h],u=t(f,n);c.push(u)}e.morphAttributes[o]=c}e.morphTargetsRelative=this.morphTargetsRelative;let a=this.groups;for(let o=0,c=a.length;o<c;o++){let l=a[o];e.addGroup(l.start,l.count,l.materialIndex)}return e}toJSON(){let t={metadata:{version:4.7,type:"BufferGeometry",generator:"BufferGeometry.toJSON"}};if(t.uuid=this.uuid,t.type=this.parameters!==void 0&&this._transformed===!0?"BufferGeometry":this.type,t.name=this.name,Object.keys(this.userData).length>0&&(t.userData=this.userData),this.parameters!==void 0&&this._transformed!==!0){let c=this.parameters;for(let l in c)c[l]!==void 0&&(t[l]=c[l]);return t}t.data={attributes:{}};let e=this.index;e!==null&&(t.data.index={type:e.array.constructor.name,array:Array.prototype.slice.call(e.array)});let n=this.attributes;for(let c in n){let l=n[c];t.data.attributes[c]=l.toJSON(t.data)}let s={},r=!1;for(let c in this.morphAttributes){let l=this.morphAttributes[c],h=[];for(let d=0,f=l.length;d<f;d++){let u=l[d];h.push(u.toJSON(t.data))}h.length>0&&(s[c]=h,r=!0)}r&&(t.data.morphAttributes=s,t.data.morphTargetsRelative=this.morphTargetsRelative);let a=this.groups;a.length>0&&(t.data.groups=JSON.parse(JSON.stringify(a)));let o=this.boundingSphere;return o!==null&&(t.data.boundingSphere=o.toJSON()),t}clone(){return new this.constructor().copy(this)}copy(t){this.index=null,this.attributes={},this.morphAttributes={},this.groups=[],this.boundingBox=null,this.boundingSphere=null;let e={};this.name=t.name;let n=t.index;n!==null&&this.setIndex(n.clone());let s=t.attributes;for(let l in s){let h=s[l];this.setAttribute(l,h.clone(e))}let r=t.morphAttributes;for(let l in r){let h=[],d=r[l];for(let f=0,u=d.length;f<u;f++)h.push(d[f].clone(e));this.morphAttributes[l]=h}this.morphTargetsRelative=t.morphTargetsRelative;let a=t.groups;for(let l=0,h=a.length;l<h;l++){let d=a[l];this.addGroup(d.start,d.count,d.materialIndex)}let o=t.boundingBox;o!==null&&(this.boundingBox=o.clone());let c=t.boundingSphere;return c!==null&&(this.boundingSphere=c.clone()),this.drawRange.start=t.drawRange.start,this.drawRange.count=t.drawRange.count,this.userData=t.userData,this._transformed=t._transformed,this}dispose(){this.dispatchEvent({type:"dispose"})}};var Gc=new k,Vf=new k,Wf=new kt,cn=class{constructor(t=new k(1,0,0),e=0){this.isPlane=!0,this.normal=t,this.constant=e}set(t,e){return this.normal.copy(t),this.constant=e,this}setComponents(t,e,n,s){return this.normal.set(t,e,n),this.constant=s,this}setFromNormalAndCoplanarPoint(t,e){return this.normal.copy(t),this.constant=-e.dot(this.normal),this}setFromCoplanarPoints(t,e,n){let s=Gc.subVectors(n,e).cross(Vf.subVectors(t,e)).normalize();return this.setFromNormalAndCoplanarPoint(s,t),this}copy(t){return this.normal.copy(t.normal),this.constant=t.constant,this}normalize(){let t=1/this.normal.length();return this.normal.multiplyScalar(t),this.constant*=t,this}negate(){return this.constant*=-1,this.normal.negate(),this}distanceToPoint(t){return this.normal.dot(t)+this.constant}distanceToSphere(t){return this.distanceToPoint(t.center)-t.radius}projectPoint(t,e){return e.copy(t).addScaledVector(this.normal,-this.distanceToPoint(t))}intersectLine(t,e,n=!0){let s=t.delta(Gc),r=this.normal.dot(s);if(r===0)return this.distanceToPoint(t.start)===0?e.copy(t.start):null;let a=-(t.start.dot(this.normal)+this.constant)/r;return n===!0&&(a<0||a>1)?null:e.copy(t.start).addScaledVector(s,a)}intersectsLine(t){let e=this.distanceToPoint(t.start),n=this.distanceToPoint(t.end);return e<0&&n>0||n<0&&e>0}intersectsBox(t){return t.intersectsPlane(this)}intersectsSphere(t){return t.intersectsPlane(this)}coplanarPoint(t){return t.copy(this.normal).multiplyScalar(-this.constant)}applyMatrix4(t,e){let n=e||Wf.getNormalMatrix(t),s=this.coplanarPoint(Gc).applyMatrix4(t),r=this.normal.applyMatrix3(n).normalize();return this.constant=-s.dot(r),this}translate(t){return this.constant-=t.dot(this.normal),this}equals(t){return t.normal.equals(this.normal)&&t.constant===this.constant}clone(){return new this.constructor().copy(this)}toJSON(){return{normal:this.normal.toArray(),constant:this.constant}}fromJSON(t){return this.normal.fromArray(t.normal),this.constant=t.constant,this}},Xf=0,si=class extends ei{constructor(){super(),this.isMaterial=!0,Object.defineProperty(this,"id",{value:Xf++}),this.uuid=Js(),this.name="",this.type="Material",this.blending=Un,this.side=Vi,this.vertexColors=!1,this.opacity=1,this.transparent=!1,this.alphaHash=!1,this.blendSrc=rl,this.blendDst=al,this.blendEquation=ls,this.blendSrcAlpha=null,this.blendDstAlpha=null,this.blendEquationAlpha=null,this.blendColor=new Lt(0,0,0),this.blendAlpha=0,this.depthFunc=Ns,this.depthTest=!0,this.depthWrite=!0,this.stencilWriteMask=255,this.stencilFunc=Eu,this.stencilRef=0,this.stencilFuncMask=255,this.stencilFail=La,this.stencilZFail=La,this.stencilZPass=La,this.stencilWrite=!1,this.clippingPlanes=null,this.clipIntersection=!1,this.clipShadows=!1,this.shadowSide=null,this.colorWrite=!0,this.precision=null,this.polygonOffset=!1,this.polygonOffsetFactor=0,this.polygonOffsetUnits=0,this.dithering=!1,this.alphaToCoverage=!1,this.premultipliedAlpha=!1,this.forceSinglePass=!1,this.allowOverride=!0,this.visible=!0,this.toneMapped=!0,this.userData={},this.version=0,this._alphaTest=0}get alphaTest(){return this._alphaTest}set alphaTest(t){this._alphaTest>0!=t>0&&this.version++,this._alphaTest=t}onBeforeRender(){}onBeforeCompile(){}customProgramCacheKey(){return this.onBeforeCompile.toString()}setValues(t){if(t!==void 0)for(let e in t){let n=t[e];if(n===void 0){zt(`Material: parameter '${e}' has value of undefined.`);continue}let s=this[e];if(s===void 0){zt(`Material: '${e}' is not a property of THREE.${this.type}.`);continue}s&&s.isColor?s.set(n):s&&s.isVector2&&n&&n.isVector2||s&&s.isEuler&&n&&n.isEuler||s&&s.isVector3&&n&&n.isVector3?s.copy(n):this[e]=n}}toJSON(t){let e=t===void 0||typeof t=="string";e&&(t={textures:{},images:{}});let n={metadata:{version:4.7,type:"Material",generator:"Material.toJSON"}};n.uuid=this.uuid,n.type=this.type,n.blending=this.blending,n.side=this.side,n.shadowSide=this.shadowSide,n.vertexColors=this.vertexColors,n.opacity=this.opacity,n.transparent=this.transparent,n.blendSrc=this.blendSrc,n.blendDst=this.blendDst,n.blendEquation=this.blendEquation,n.blendSrcAlpha=this.blendSrcAlpha,n.blendDstAlpha=this.blendDstAlpha,n.blendEquationAlpha=this.blendEquationAlpha,n.blendColor=this.blendColor.getHex(),n.blendAlpha=this.blendAlpha,n.depthFunc=this.depthFunc,n.depthTest=this.depthTest,n.depthWrite=this.depthWrite,n.colorWrite=this.colorWrite,n.clipIntersection=this.clipIntersection,n.clipShadows=this.clipShadows,n.stencilWriteMask=this.stencilWriteMask,n.stencilFunc=this.stencilFunc,n.stencilRef=this.stencilRef,n.stencilFuncMask=this.stencilFuncMask,n.stencilFail=this.stencilFail,n.stencilZFail=this.stencilZFail,n.stencilZPass=this.stencilZPass,n.stencilWrite=this.stencilWrite,n.polygonOffset=this.polygonOffset,n.polygonOffsetFactor=this.polygonOffsetFactor,n.polygonOffsetUnits=this.polygonOffsetUnits,n.dithering=this.dithering,n.alphaTest=this.alphaTest,n.alphaHash=this.alphaHash,n.alphaToCoverage=this.alphaToCoverage,n.premultipliedAlpha=this.premultipliedAlpha,n.forceSinglePass=this.forceSinglePass,n.allowOverride=this.allowOverride,n.visible=this.visible,n.toneMapped=this.toneMapped,n.name=this.name,this.color&&this.color.isColor&&(n.color=this.color.getHex()),this.roughness!==void 0&&(n.roughness=this.roughness),this.metalness!==void 0&&(n.metalness=this.metalness),this.sheen!==void 0&&(n.sheen=this.sheen),this.sheenColor&&this.sheenColor.isColor&&(n.sheenColor=this.sheenColor.getHex()),this.sheenRoughness!==void 0&&(n.sheenRoughness=this.sheenRoughness),this.emissive&&this.emissive.isColor&&(n.emissive=this.emissive.getHex()),this.emissiveIntensity!==void 0&&(n.emissiveIntensity=this.emissiveIntensity),this.specular&&this.specular.isColor&&(n.specular=this.specular.getHex()),this.specularIntensity!==void 0&&(n.specularIntensity=this.specularIntensity),this.specularColor&&this.specularColor.isColor&&(n.specularColor=this.specularColor.getHex()),this.shininess!==void 0&&(n.shininess=this.shininess),this.clearcoat!==void 0&&(n.clearcoat=this.clearcoat),this.clearcoatRoughness!==void 0&&(n.clearcoatRoughness=this.clearcoatRoughness),this.diffuseRoughness!==void 0&&(n.diffuseRoughness=this.diffuseRoughness),this.diffuseRoughnessMap&&this.diffuseRoughnessMap.isTexture&&(n.diffuseRoughnessMap=this.diffuseRoughnessMap.toJSON(t).uuid),this.clearcoatMap&&this.clearcoatMap.isTexture&&(n.clearcoatMap=this.clearcoatMap.toJSON(t).uuid),this.clearcoatRoughnessMap&&this.clearcoatRoughnessMap.isTexture&&(n.clearcoatRoughnessMap=this.clearcoatRoughnessMap.toJSON(t).uuid),this.clearcoatNormalMap&&this.clearcoatNormalMap.isTexture&&(n.clearcoatNormalMap=this.clearcoatNormalMap.toJSON(t).uuid,n.clearcoatNormalScale=this.clearcoatNormalScale.toArray()),this.sheenColorMap&&this.sheenColorMap.isTexture&&(n.sheenColorMap=this.sheenColorMap.toJSON(t).uuid),this.sheenRoughnessMap&&this.sheenRoughnessMap.isTexture&&(n.sheenRoughnessMap=this.sheenRoughnessMap.toJSON(t).uuid),this.dispersion!==void 0&&(n.dispersion=this.dispersion),this.retroreflectivity!==void 0&&(n.retroreflectivity=this.retroreflectivity),this.iridescence!==void 0&&(n.iridescence=this.iridescence),this.iridescenceIOR!==void 0&&(n.iridescenceIOR=this.iridescenceIOR),this.iridescenceThicknessMinimum!==void 0&&(n.iridescenceThicknessMinimum=this.iridescenceThicknessMinimum),this.iridescenceThicknessMaximum!==void 0&&(n.iridescenceThicknessMaximum=this.iridescenceThicknessMaximum),this.iridescenceMap&&this.iridescenceMap.isTexture&&(n.iridescenceMap=this.iridescenceMap.toJSON(t).uuid),this.iridescenceThicknessMap&&this.iridescenceThicknessMap.isTexture&&(n.iridescenceThicknessMap=this.iridescenceThicknessMap.toJSON(t).uuid),this.anisotropy!==void 0&&(n.anisotropy=this.anisotropy),this.anisotropyRotation!==void 0&&(n.anisotropyRotation=this.anisotropyRotation),this.anisotropyMap&&this.anisotropyMap.isTexture&&(n.anisotropyMap=this.anisotropyMap.toJSON(t).uuid),this.map&&this.map.isTexture&&(n.map=this.map.toJSON(t).uuid),this.matcap&&this.matcap.isTexture&&(n.matcap=this.matcap.toJSON(t).uuid),this.alphaMap&&this.alphaMap.isTexture&&(n.alphaMap=this.alphaMap.toJSON(t).uuid),this.lightMap&&this.lightMap.isTexture&&(n.lightMap=this.lightMap.toJSON(t).uuid,n.lightMapIntensity=this.lightMapIntensity),this.aoMap&&this.aoMap.isTexture&&(n.aoMap=this.aoMap.toJSON(t).uuid,n.aoMapIntensity=this.aoMapIntensity),this.bumpMap&&this.bumpMap.isTexture&&(n.bumpMap=this.bumpMap.toJSON(t).uuid,n.bumpScale=this.bumpScale),this.normalMap&&this.normalMap.isTexture&&(n.normalMap=this.normalMap.toJSON(t).uuid,n.normalMapType=this.normalMapType,n.normalScale=this.normalScale.toArray()),this.displacementMap&&this.displacementMap.isTexture&&(n.displacementMap=this.displacementMap.toJSON(t).uuid,n.displacementScale=this.displacementScale,n.displacementBias=this.displacementBias),this.roughnessMap&&this.roughnessMap.isTexture&&(n.roughnessMap=this.roughnessMap.toJSON(t).uuid),this.metalnessMap&&this.metalnessMap.isTexture&&(n.metalnessMap=this.metalnessMap.toJSON(t).uuid),this.emissiveMap&&this.emissiveMap.isTexture&&(n.emissiveMap=this.emissiveMap.toJSON(t).uuid),this.specularMap&&this.specularMap.isTexture&&(n.specularMap=this.specularMap.toJSON(t).uuid),this.specularIntensityMap&&this.specularIntensityMap.isTexture&&(n.specularIntensityMap=this.specularIntensityMap.toJSON(t).uuid),this.specularColorMap&&this.specularColorMap.isTexture&&(n.specularColorMap=this.specularColorMap.toJSON(t).uuid),this.envMap&&this.envMap.isTexture&&(n.envMap=this.envMap.toJSON(t).uuid,this.combine!==void 0&&(n.combine=this.combine)),this.envMapRotation!==void 0&&(n.envMapRotation=this.envMapRotation.toArray()),this.envMapIntensity!==void 0&&(n.envMapIntensity=this.envMapIntensity),this.reflectivity!==void 0&&(n.reflectivity=this.reflectivity),this.refractionRatio!==void 0&&(n.refractionRatio=this.refractionRatio),this.gradientMap&&this.gradientMap.isTexture&&(n.gradientMap=this.gradientMap.toJSON(t).uuid),this.transmission!==void 0&&(n.transmission=this.transmission),this.transmissionMap&&this.transmissionMap.isTexture&&(n.transmissionMap=this.transmissionMap.toJSON(t).uuid),this.thickness!==void 0&&(n.thickness=this.thickness),this.thicknessMap&&this.thicknessMap.isTexture&&(n.thicknessMap=this.thicknessMap.toJSON(t).uuid),this.attenuationDistance!==void 0&&(n.attenuationDistance=this.attenuationDistance),this.attenuationColor!==void 0&&(n.attenuationColor=this.attenuationColor.getHex()),this.size!==void 0&&(n.size=this.size),this.sizeAttenuation!==void 0&&(n.sizeAttenuation=this.sizeAttenuation),Array.isArray(this.clippingPlanes)&&this.clippingPlanes.length>0&&(n.clippingPlanes=this.clippingPlanes.map(r=>r.toJSON())),this.rotation!==void 0&&(n.rotation=this.rotation),this.depthPacking!==void 0&&(n.depthPacking=this.depthPacking),this.linewidth!==void 0&&(n.linewidth=this.linewidth),this.linecap!==void 0&&(n.linecap=this.linecap),this.linejoin!==void 0&&(n.linejoin=this.linejoin),this.dashSize!==void 0&&(n.dashSize=this.dashSize),this.gapSize!==void 0&&(n.gapSize=this.gapSize),this.scale!==void 0&&(n.scale=this.scale),this.wireframe!==void 0&&(n.wireframe=this.wireframe),this.wireframeLinewidth!==void 0&&(n.wireframeLinewidth=this.wireframeLinewidth),this.wireframeLinecap!==void 0&&(n.wireframeLinecap=this.wireframeLinecap),this.wireframeLinejoin!==void 0&&(n.wireframeLinejoin=this.wireframeLinejoin),this.flatShading!==void 0&&(n.flatShading=this.flatShading),this.fog!==void 0&&(n.fog=this.fog),Object.keys(this.userData).length>0&&(n.userData=this.userData);function s(r){let a=[];for(let o in r){let c=r[o];delete c.metadata,a.push(c)}return a}if(e){let r=s(t.textures),a=s(t.images);r.length>0&&(n.textures=r),a.length>0&&(n.images=a)}return n}fromJSON(t,e){if(t.uuid!==void 0&&(this.uuid=t.uuid),t.name!==void 0&&(this.name=t.name),t.color!==void 0&&this.color!==void 0&&this.color.setHex(t.color),t.roughness!==void 0&&(this.roughness=t.roughness),t.metalness!==void 0&&(this.metalness=t.metalness),t.sheen!==void 0&&(this.sheen=t.sheen),t.sheenColor!==void 0&&(this.sheenColor=new Lt().setHex(t.sheenColor)),t.sheenRoughness!==void 0&&(this.sheenRoughness=t.sheenRoughness),t.emissive!==void 0&&this.emissive!==void 0&&this.emissive.setHex(t.emissive),t.specular!==void 0&&this.specular!==void 0&&this.specular.setHex(t.specular),t.specularIntensity!==void 0&&(this.specularIntensity=t.specularIntensity),t.specularColor!==void 0&&this.specularColor!==void 0&&this.specularColor.setHex(t.specularColor),t.shininess!==void 0&&(this.shininess=t.shininess),t.clearcoat!==void 0&&(this.clearcoat=t.clearcoat),t.clearcoatRoughness!==void 0&&(this.clearcoatRoughness=t.clearcoatRoughness),t.diffuseRoughness!==void 0&&(this.diffuseRoughness=t.diffuseRoughness),t.dispersion!==void 0&&(this.dispersion=t.dispersion),t.retroreflectivity!==void 0&&(this.retroreflectivity=t.retroreflectivity),t.iridescence!==void 0&&(this.iridescence=t.iridescence),t.iridescenceIOR!==void 0&&(this.iridescenceIOR=t.iridescenceIOR),t.iridescenceThicknessMinimum!==void 0&&(this.iridescenceThicknessMinimum=t.iridescenceThicknessMinimum),t.iridescenceThicknessMaximum!==void 0&&(this.iridescenceThicknessMaximum=t.iridescenceThicknessMaximum),t.iridescenceThicknessRange!==void 0&&(this.iridescenceThicknessMinimum=t.iridescenceThicknessRange[0],this.iridescenceThicknessMaximum=t.iridescenceThicknessRange[1]),t.transmission!==void 0&&(this.transmission=t.transmission),t.thickness!==void 0&&(this.thickness=t.thickness),t.attenuationDistance!==void 0&&(this.attenuationDistance=t.attenuationDistance),t.attenuationColor!==void 0&&this.attenuationColor!==void 0&&this.attenuationColor.setHex(t.attenuationColor),t.anisotropy!==void 0&&(this.anisotropy=t.anisotropy),t.anisotropyRotation!==void 0&&(this.anisotropyRotation=t.anisotropyRotation),t.fog!==void 0&&(this.fog=t.fog),t.flatShading!==void 0&&(this.flatShading=t.flatShading),t.blending!==void 0&&(this.blending=t.blending),t.combine!==void 0&&(this.combine=t.combine),t.side!==void 0&&(this.side=t.side),t.shadowSide!==void 0&&(this.shadowSide=t.shadowSide),t.opacity!==void 0&&(this.opacity=t.opacity),t.transparent!==void 0&&(this.transparent=t.transparent),t.alphaTest!==void 0&&(this.alphaTest=t.alphaTest),t.alphaHash!==void 0&&(this.alphaHash=t.alphaHash),t.depthFunc!==void 0&&(this.depthFunc=t.depthFunc),t.depthTest!==void 0&&(this.depthTest=t.depthTest),t.depthWrite!==void 0&&(this.depthWrite=t.depthWrite),t.colorWrite!==void 0&&(this.colorWrite=t.colorWrite),t.clippingPlanes!==void 0&&(this.clippingPlanes=t.clippingPlanes.map(n=>new cn().fromJSON(n))),t.clipIntersection!==void 0&&(this.clipIntersection=t.clipIntersection),t.clipShadows!==void 0&&(this.clipShadows=t.clipShadows),t.depthPacking!==void 0&&(this.depthPacking=t.depthPacking),t.blendSrc!==void 0&&(this.blendSrc=t.blendSrc),t.blendDst!==void 0&&(this.blendDst=t.blendDst),t.blendEquation!==void 0&&(this.blendEquation=t.blendEquation),t.blendSrcAlpha!==void 0&&(this.blendSrcAlpha=t.blendSrcAlpha),t.blendDstAlpha!==void 0&&(this.blendDstAlpha=t.blendDstAlpha),t.blendEquationAlpha!==void 0&&(this.blendEquationAlpha=t.blendEquationAlpha),t.blendColor!==void 0&&this.blendColor!==void 0&&this.blendColor.setHex(t.blendColor),t.blendAlpha!==void 0&&(this.blendAlpha=t.blendAlpha),t.stencilWriteMask!==void 0&&(this.stencilWriteMask=t.stencilWriteMask),t.stencilFunc!==void 0&&(this.stencilFunc=t.stencilFunc),t.stencilRef!==void 0&&(this.stencilRef=t.stencilRef),t.stencilFuncMask!==void 0&&(this.stencilFuncMask=t.stencilFuncMask),t.stencilFail!==void 0&&(this.stencilFail=t.stencilFail),t.stencilZFail!==void 0&&(this.stencilZFail=t.stencilZFail),t.stencilZPass!==void 0&&(this.stencilZPass=t.stencilZPass),t.stencilWrite!==void 0&&(this.stencilWrite=t.stencilWrite),t.wireframe!==void 0&&(this.wireframe=t.wireframe),t.wireframeLinewidth!==void 0&&(this.wireframeLinewidth=t.wireframeLinewidth),t.wireframeLinecap!==void 0&&(this.wireframeLinecap=t.wireframeLinecap),t.wireframeLinejoin!==void 0&&(this.wireframeLinejoin=t.wireframeLinejoin),t.rotation!==void 0&&(this.rotation=t.rotation),t.linewidth!==void 0&&(this.linewidth=t.linewidth),t.linecap!==void 0&&(this.linecap=t.linecap),t.linejoin!==void 0&&(this.linejoin=t.linejoin),t.dashSize!==void 0&&(this.dashSize=t.dashSize),t.gapSize!==void 0&&(this.gapSize=t.gapSize),t.scale!==void 0&&(this.scale=t.scale),t.polygonOffset!==void 0&&(this.polygonOffset=t.polygonOffset),t.polygonOffsetFactor!==void 0&&(this.polygonOffsetFactor=t.polygonOffsetFactor),t.polygonOffsetUnits!==void 0&&(this.polygonOffsetUnits=t.polygonOffsetUnits),t.dithering!==void 0&&(this.dithering=t.dithering),t.alphaToCoverage!==void 0&&(this.alphaToCoverage=t.alphaToCoverage),t.premultipliedAlpha!==void 0&&(this.premultipliedAlpha=t.premultipliedAlpha),t.forceSinglePass!==void 0&&(this.forceSinglePass=t.forceSinglePass),t.allowOverride!==void 0&&(this.allowOverride=t.allowOverride),t.visible!==void 0&&(this.visible=t.visible),t.toneMapped!==void 0&&(this.toneMapped=t.toneMapped),t.userData!==void 0&&(this.userData=t.userData),t.vertexColors!==void 0&&(typeof t.vertexColors=="number"?this.vertexColors=t.vertexColors>0:this.vertexColors=t.vertexColors),t.size!==void 0&&(this.size=t.size),t.sizeAttenuation!==void 0&&(this.sizeAttenuation=t.sizeAttenuation),t.map!==void 0&&(this.map=e[t.map]||null),t.matcap!==void 0&&(this.matcap=e[t.matcap]||null),t.alphaMap!==void 0&&(this.alphaMap=e[t.alphaMap]||null),t.bumpMap!==void 0&&(this.bumpMap=e[t.bumpMap]||null),t.bumpScale!==void 0&&(this.bumpScale=t.bumpScale),t.normalMap!==void 0&&(this.normalMap=e[t.normalMap]||null),t.normalMapType!==void 0&&(this.normalMapType=t.normalMapType),t.normalScale!==void 0){let n=t.normalScale;Array.isArray(n)===!1&&(n=[n,n]),this.normalScale=new Ut().fromArray(n)}return t.displacementMap!==void 0&&(this.displacementMap=e[t.displacementMap]||null),t.displacementScale!==void 0&&(this.displacementScale=t.displacementScale),t.displacementBias!==void 0&&(this.displacementBias=t.displacementBias),t.roughnessMap!==void 0&&(this.roughnessMap=e[t.roughnessMap]||null),t.metalnessMap!==void 0&&(this.metalnessMap=e[t.metalnessMap]||null),t.emissiveMap!==void 0&&(this.emissiveMap=e[t.emissiveMap]||null),t.emissiveIntensity!==void 0&&(this.emissiveIntensity=t.emissiveIntensity),t.specularMap!==void 0&&(this.specularMap=e[t.specularMap]||null),t.specularIntensityMap!==void 0&&(this.specularIntensityMap=e[t.specularIntensityMap]||null),t.specularColorMap!==void 0&&(this.specularColorMap=e[t.specularColorMap]||null),t.envMap!==void 0&&(this.envMap=e[t.envMap]||null),t.envMapRotation!==void 0&&this.envMapRotation.fromArray(t.envMapRotation),t.envMapIntensity!==void 0&&(this.envMapIntensity=t.envMapIntensity),t.reflectivity!==void 0&&(this.reflectivity=t.reflectivity),t.refractionRatio!==void 0&&(this.refractionRatio=t.refractionRatio),t.lightMap!==void 0&&(this.lightMap=e[t.lightMap]||null),t.lightMapIntensity!==void 0&&(this.lightMapIntensity=t.lightMapIntensity),t.aoMap!==void 0&&(this.aoMap=e[t.aoMap]||null),t.aoMapIntensity!==void 0&&(this.aoMapIntensity=t.aoMapIntensity),t.gradientMap!==void 0&&(this.gradientMap=e[t.gradientMap]||null),t.clearcoatMap!==void 0&&(this.clearcoatMap=e[t.clearcoatMap]||null),t.clearcoatRoughnessMap!==void 0&&(this.clearcoatRoughnessMap=e[t.clearcoatRoughnessMap]||null),t.clearcoatNormalMap!==void 0&&(this.clearcoatNormalMap=e[t.clearcoatNormalMap]||null),t.clearcoatNormalScale!==void 0&&(this.clearcoatNormalScale=new Ut().fromArray(t.clearcoatNormalScale)),t.diffuseRoughnessMap!==void 0&&(this.diffuseRoughnessMap=e[t.diffuseRoughnessMap]||null),t.iridescenceMap!==void 0&&(this.iridescenceMap=e[t.iridescenceMap]||null),t.iridescenceThicknessMap!==void 0&&(this.iridescenceThicknessMap=e[t.iridescenceThicknessMap]||null),t.transmissionMap!==void 0&&(this.transmissionMap=e[t.transmissionMap]||null),t.thicknessMap!==void 0&&(this.thicknessMap=e[t.thicknessMap]||null),t.anisotropyMap!==void 0&&(this.anisotropyMap=e[t.anisotropyMap]||null),t.sheenColorMap!==void 0&&(this.sheenColorMap=e[t.sheenColorMap]||null),t.sheenRoughnessMap!==void 0&&(this.sheenRoughnessMap=e[t.sheenRoughnessMap]||null),this}clone(){return new this.constructor().copy(this)}copy(t){this.name=t.name,this.blending=t.blending,this.side=t.side,this.vertexColors=t.vertexColors,this.opacity=t.opacity,this.transparent=t.transparent,this.blendSrc=t.blendSrc,this.blendDst=t.blendDst,this.blendEquation=t.blendEquation,this.blendSrcAlpha=t.blendSrcAlpha,this.blendDstAlpha=t.blendDstAlpha,this.blendEquationAlpha=t.blendEquationAlpha,this.blendColor.copy(t.blendColor),this.blendAlpha=t.blendAlpha,this.depthFunc=t.depthFunc,this.depthTest=t.depthTest,this.depthWrite=t.depthWrite,this.stencilWriteMask=t.stencilWriteMask,this.stencilFunc=t.stencilFunc,this.stencilRef=t.stencilRef,this.stencilFuncMask=t.stencilFuncMask,this.stencilFail=t.stencilFail,this.stencilZFail=t.stencilZFail,this.stencilZPass=t.stencilZPass,this.stencilWrite=t.stencilWrite;let e=t.clippingPlanes,n=null;if(e!==null){let s=e.length;n=new Array(s);for(let r=0;r!==s;++r)n[r]=e[r].clone()}return this.clippingPlanes=n,this.clipIntersection=t.clipIntersection,this.clipShadows=t.clipShadows,this.shadowSide=t.shadowSide,this.colorWrite=t.colorWrite,this.precision=t.precision,this.polygonOffset=t.polygonOffset,this.polygonOffsetFactor=t.polygonOffsetFactor,this.polygonOffsetUnits=t.polygonOffsetUnits,this.dithering=t.dithering,this.alphaTest=t.alphaTest,this.alphaHash=t.alphaHash,this.alphaToCoverage=t.alphaToCoverage,this.premultipliedAlpha=t.premultipliedAlpha,this.forceSinglePass=t.forceSinglePass,this.allowOverride=t.allowOverride,this.visible=t.visible,this.toneMapped=t.toneMapped,this.userData=JSON.parse(JSON.stringify(t.userData)),this}dispose(){this.dispatchEvent({type:"dispose"})}set needsUpdate(t){t===!0&&this.version++}};var vi=new k,Vc=new k,fa=new k,pa=new k,ss=class{constructor(t=new k,e=new k(0,0,-1)){this.origin=t,this.direction=e}set(t,e){return this.origin.copy(t),this.direction.copy(e),this}copy(t){return this.origin.copy(t.origin),this.direction.copy(t.direction),this}at(t,e){return e.copy(this.origin).addScaledVector(this.direction,t)}lookAt(t){return this.direction.copy(t).sub(this.origin).normalize(),this}recast(t){return this.origin.copy(this.at(t,vi)),this}closestPointToPoint(t,e){e.subVectors(t,this.origin);let n=e.dot(this.direction);return n<0?e.copy(this.origin):e.copy(this.origin).addScaledVector(this.direction,n)}distanceToPoint(t){return Math.sqrt(this.distanceSqToPoint(t))}distanceSqToPoint(t){let e=vi.subVectors(t,this.origin).dot(this.direction);return e<0?this.origin.distanceToSquared(t):(vi.copy(this.origin).addScaledVector(this.direction,e),vi.distanceToSquared(t))}distanceSqToSegment(t,e,n,s){Vc.copy(t).add(e).multiplyScalar(.5),fa.copy(e).sub(t).normalize(),pa.copy(this.origin).sub(Vc);let r=t.distanceTo(e)*.5,a=-this.direction.dot(fa),o=pa.dot(this.direction),c=-pa.dot(fa),l=pa.lengthSq(),h=Math.abs(1-a*a),d,f,u,p;if(h>0)if(d=a*c-o,f=a*o-c,p=r*h,d>=0)if(f>=-p)if(f<=p){let v=1/h;d*=v,f*=v,u=d*(d+a*f+2*o)+f*(a*d+f+2*c)+l}else f=r,d=Math.max(0,-(a*f+o)),u=-d*d+f*(f+2*c)+l;else f=-r,d=Math.max(0,-(a*f+o)),u=-d*d+f*(f+2*c)+l;else f<=-p?(d=Math.max(0,-(-a*r+o)),f=d>0?-r:Math.min(Math.max(-r,-c),r),u=-d*d+f*(f+2*c)+l):f<=p?(d=0,f=Math.min(Math.max(-r,-c),r),u=f*(f+2*c)+l):(d=Math.max(0,-(a*r+o)),f=d>0?r:Math.min(Math.max(-r,-c),r),u=-d*d+f*(f+2*c)+l);else f=a>0?-r:r,d=Math.max(0,-(a*f+o)),u=-d*d+f*(f+2*c)+l;return n&&n.copy(this.origin).addScaledVector(this.direction,d),s&&s.copy(Vc).addScaledVector(fa,f),u}intersectSphere(t,e){if(t.radius<0)return null;vi.subVectors(t.center,this.origin);let n=vi.dot(this.direction),s=vi.dot(vi)-n*n,r=t.radius*t.radius;if(s>r)return null;let a=Math.sqrt(r-s),o=n-a,c=n+a;return c<0?null:o<0?this.at(c,e):this.at(o,e)}intersectsSphere(t){return t.radius<0?!1:this.distanceSqToPoint(t.center)<=t.radius*t.radius}distanceToPlane(t){let e=t.normal.dot(this.direction);if(e===0)return t.distanceToPoint(this.origin)===0?0:null;let n=-(this.origin.dot(t.normal)+t.constant)/e;return n>=0?n:null}intersectPlane(t,e){let n=this.distanceToPlane(t);return n===null?null:this.at(n,e)}intersectsPlane(t){let e=t.distanceToPoint(this.origin);return e===0||t.normal.dot(this.direction)*e<0}intersectBox(t,e){let n,s,r,a,o,c,l=1/this.direction.x,h=1/this.direction.y,d=1/this.direction.z,f=this.origin;return l>=0?(n=(t.min.x-f.x)*l,s=(t.max.x-f.x)*l):(n=(t.max.x-f.x)*l,s=(t.min.x-f.x)*l),h>=0?(r=(t.min.y-f.y)*h,a=(t.max.y-f.y)*h):(r=(t.max.y-f.y)*h,a=(t.min.y-f.y)*h),n>a||r>s||((r>n||isNaN(n))&&(n=r),(a<s||isNaN(s))&&(s=a),d>=0?(o=(t.min.z-f.z)*d,c=(t.max.z-f.z)*d):(o=(t.max.z-f.z)*d,c=(t.min.z-f.z)*d),n>c||o>s)||((o>n||n!==n)&&(n=o),(c<s||s!==s)&&(s=c),s<0)?null:this.at(n>=0?n:s,e)}intersectsBox(t){return this.intersectBox(t,vi)!==null}intersectTriangle(t,e,n,s,r){let a=this.origin,o=this.direction,c=o.x,l=o.y,h=o.z,d=t.x-a.x,f=t.y-a.y,u=t.z-a.z,p=e.x-a.x,v=e.y-a.y,g=e.z-a.z,m=n.x-a.x,_=n.y-a.y,E=n.z-a.z,M=Math.abs(c),w=Math.abs(l),S=Math.abs(h),x,y,b,T,R,L,F,I,B,q,X,Z;if(M>=w&&M>=S?(b=c,L=d,B=p,Z=m,c>=0?(x=l,y=h,T=f,R=u,F=v,I=g,q=_,X=E):(x=h,y=l,T=u,R=f,F=g,I=v,q=E,X=_)):w>=S?(b=l,L=f,B=v,Z=_,l>=0?(x=h,y=c,T=u,R=d,F=g,I=p,q=E,X=m):(x=c,y=h,T=d,R=u,F=p,I=g,q=m,X=E)):(b=h,L=u,B=g,Z=E,h>=0?(x=c,y=l,T=d,R=f,F=p,I=v,q=m,X=_):(x=l,y=c,T=f,R=d,F=v,I=p,q=_,X=m)),b===0)return null;let D=x/b,O=y/b,U=1/b,$=T-D*L,H=R-O*L,P=F-D*B,V=I-O*B,Q=q-D*Z,lt=X-O*Z,et=Q*V-lt*P,wt=$*lt-H*Q,Ot=P*H-V*$;if(s){if(et<0||wt<0||Ot<0)return null}else if((et<0||wt<0||Ot<0)&&(et>0||wt>0||Ot>0))return null;let Ct=et+wt+Ot;if(Ct===0)return null;let Xt=U*(et*L+wt*B+Ot*Z);return(Ct>0?Xt<0:Xt>0)?null:this.at(Xt/Ct,r)}applyMatrix4(t){return this.origin.applyMatrix4(t),this.direction.transformDirection(t),this}equals(t){return t.origin.equals(this.origin)&&t.direction.equals(this.direction)}clone(){return new this.constructor().copy(this)}},Gs=class extends si{constructor(t){super(),this.isMeshBasicMaterial=!0,this.type="MeshBasicMaterial",this.color=new Lt(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new Pe,this.combine=fo,this.reflectivity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.fog=!0,this.setValues(t)}copy(t){return super.copy(t),this.color.copy(t.color),this.map=t.map,this.lightMap=t.lightMap,this.lightMapIntensity=t.lightMapIntensity,this.aoMap=t.aoMap,this.aoMapIntensity=t.aoMapIntensity,this.specularMap=t.specularMap,this.alphaMap=t.alphaMap,this.envMap=t.envMap,this.envMapRotation.copy(t.envMapRotation),this.combine=t.combine,this.reflectivity=t.reflectivity,this.refractionRatio=t.refractionRatio,this.wireframe=t.wireframe,this.wireframeLinewidth=t.wireframeLinewidth,this.wireframeLinecap=t.wireframeLinecap,this.wireframeLinejoin=t.wireframeLinejoin,this.fog=t.fog,this}},Ih=new Vt,ts=new ss,ma=new ii,Lh=new k,ga=new k,xa=new k,_a=new k,Wc=new k,va=new k,Dh=new k,ya=new k,le=class extends qe{constructor(t=new $t,e=new Gs){super(),this.isMesh=!0,this.type="Mesh",this.geometry=t,this.material=e,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.count=1,this.updateMorphTargets()}copy(t,e){return super.copy(t,e),t.morphTargetInfluences!==void 0?this.morphTargetInfluences=t.morphTargetInfluences.slice():this.morphTargetInfluences=void 0,t.morphTargetDictionary!==void 0?this.morphTargetDictionary=Object.assign({},t.morphTargetDictionary):this.morphTargetDictionary=void 0,this.material=Array.isArray(t.material)?t.material.slice():t.material,this.geometry=t.geometry,this}updateMorphTargets(){let e=this.geometry.morphAttributes,n=Object.keys(e);if(n.length>0){let s=e[n[0]];if(s!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let r=0,a=s.length;r<a;r++){let o=s[r].name||String(r);this.morphTargetInfluences.push(0),this.morphTargetDictionary[o]=r}}}}getVertexPosition(t,e){let n=this.geometry,s=n.attributes.position,r=n.morphAttributes.position,a=n.morphTargetsRelative;e.fromBufferAttribute(s,t);let o=this.morphTargetInfluences;if(r&&o){va.set(0,0,0);for(let c=0,l=r.length;c<l;c++){let h=o[c],d=r[c];h!==0&&(Wc.fromBufferAttribute(d,t),a?va.addScaledVector(Wc,h):va.addScaledVector(Wc.sub(e),h))}e.add(va)}return e}intersectsFrustum(t){return t.intersectsObject(this)}raycast(t,e){let n=this.geometry,s=this.material,r=this.matrixWorld;s!==void 0&&(n.boundingSphere===null&&n.computeBoundingSphere(),ma.copy(n.boundingSphere),ma.applyMatrix4(r),ts.copy(t.ray).recast(t.near),!(ma.containsPoint(ts.origin)===!1&&(ts.intersectSphere(ma,Lh)===null||ts.origin.distanceToSquared(Lh)>(t.far-t.near)**2))&&(Ih.copy(r).invert(),ts.copy(t.ray).applyMatrix4(Ih),!(n.boundingBox!==null&&ts.intersectsBox(n.boundingBox)===!1)&&this._computeIntersections(t,e,ts)))}_computeIntersections(t,e,n){let s,r=this.geometry,a=this.material,o=r.index,c=r.attributes.position,l=r.attributes.uv,h=r.attributes.uv1,d=r.attributes.normal,f=r.groups,u=r.drawRange;if(o!==null)if(Array.isArray(a))for(let p=0,v=f.length;p<v;p++){let g=f[p],m=a[g.materialIndex],_=Math.max(g.start,u.start),E=Math.min(o.count,Math.min(g.start+g.count,u.start+u.count));for(let M=_,w=E;M<w;M+=3){let S=o.getX(M),x=o.getX(M+1),y=o.getX(M+2);s=Ma(this,m,t,n,l,h,d,S,x,y),s&&(s.faceIndex=Math.floor(M/3),s.face.materialIndex=g.materialIndex,e.push(s))}}else{let p=Math.max(0,u.start),v=Math.min(o.count,u.start+u.count);for(let g=p,m=v;g<m;g+=3){let _=o.getX(g),E=o.getX(g+1),M=o.getX(g+2);s=Ma(this,a,t,n,l,h,d,_,E,M),s&&(s.faceIndex=Math.floor(g/3),e.push(s))}}else if(c!==void 0)if(Array.isArray(a))for(let p=0,v=f.length;p<v;p++){let g=f[p],m=a[g.materialIndex],_=Math.max(g.start,u.start),E=Math.min(c.count,Math.min(g.start+g.count,u.start+u.count));for(let M=_,w=E;M<w;M+=3){let S=M,x=M+1,y=M+2;s=Ma(this,m,t,n,l,h,d,S,x,y),s&&(s.faceIndex=Math.floor(M/3),s.face.materialIndex=g.materialIndex,e.push(s))}}else{let p=Math.max(0,u.start),v=Math.min(c.count,u.start+u.count);for(let g=p,m=v;g<m;g+=3){let _=g,E=g+1,M=g+2;s=Ma(this,a,t,n,l,h,d,_,E,M),s&&(s.faceIndex=Math.floor(g/3),e.push(s))}}}};function qf(i,t,e,n,s,r,a,o){let c;if(t.side===$e?c=n.intersectTriangle(a,r,s,!0,o):c=n.intersectTriangle(s,r,a,t.side===Vi,o),c===null)return null;ya.copy(o),ya.applyMatrix4(i.matrixWorld);let l=e.ray.origin.distanceTo(ya);return l<e.near||l>e.far?null:{distance:l,point:ya.clone(),object:i}}function Ma(i,t,e,n,s,r,a,o,c,l){i.getVertexPosition(o,ga),i.getVertexPosition(c,xa),i.getVertexPosition(l,_a);let h=qf(i,t,e,n,ga,xa,_a,Dh);if(h){let d=new k;Bi.getBarycoord(Dh,ga,xa,_a,d),s&&(h.uv=Bi.getInterpolatedAttribute(s,o,c,l,d,new Ut)),r&&(h.uv1=Bi.getInterpolatedAttribute(r,o,c,l,d,new Ut)),a&&(h.normal=Bi.getInterpolatedAttribute(a,o,c,l,d,new k),h.normal.dot(n.direction)>0&&h.normal.multiplyScalar(-1));let f={a:o,b:c,c:l,normal:new k,materialIndex:0};Bi.getNormal(ga,xa,_a,f.normal),h.face=f,h.barycoord=d}return h}var Ei=class extends en{constructor(t=null,e=1,n=1,s,r,a,o,c,l=Xe,h=Xe,d,f){super(null,a,o,c,l,h,s,r,d,f),this.isDataTexture=!0,this.image={data:t,width:e,height:n},this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}};var un=class extends hn{constructor(t,e,n,s=1){super(t,e,n),this.isInstancedBufferAttribute=!0,this.meshPerAttribute=s}copy(t){return super.copy(t),this.meshPerAttribute=t.meshPerAttribute,this}toJSON(){let t=super.toJSON();return t.meshPerAttribute=this.meshPerAttribute,t.isInstancedBufferAttribute=!0,t}},Rs=new Vt,Nh=new Vt,Sa=[],Uh=new ni,Yf=new Vt,dr=new le,fr=new ii,nn=class extends le{constructor(t,e,n){super(t,e),this.isInstancedMesh=!0,this.instanceMatrix=new un(new Float32Array(n*16),16),this.instanceColor=null,this.morphTexture=null,this.count=n,this.boundingBox=null,this.boundingSphere=null;for(let s=0;s<n;s++)this.setMatrixAt(s,Yf)}computeBoundingBox(){let t=this.geometry,e=this.count;this.boundingBox===null&&(this.boundingBox=new ni),t.boundingBox===null&&t.computeBoundingBox(),this.boundingBox.makeEmpty();for(let n=0;n<e;n++)this.getMatrixAt(n,Rs),Uh.copy(t.boundingBox).applyMatrix4(Rs),this.boundingBox.union(Uh)}computeBoundingSphere(){let t=this.geometry,e=this.count;this.boundingSphere===null&&(this.boundingSphere=new ii),t.boundingSphere===null&&t.computeBoundingSphere(),this.boundingSphere.makeEmpty();for(let n=0;n<e;n++)this.getMatrixAt(n,Rs),fr.copy(t.boundingSphere).applyMatrix4(Rs),this.boundingSphere.union(fr)}copy(t,e){return super.copy(t,e),this.instanceMatrix.copy(t.instanceMatrix),this.morphTexture=t.morphTexture!==null?t.morphTexture.clone():null,this.instanceColor=t.instanceColor!==null?t.instanceColor.clone():null,this.count=t.count,this.boundingBox=t.boundingBox!==null?t.boundingBox.clone():null,this.boundingSphere=t.boundingSphere!==null?t.boundingSphere.clone():null,this}getColorAt(t,e){return this.instanceColor===null?e.setRGB(1,1,1):e.fromArray(this.instanceColor.array,t*3)}getMatrixAt(t,e){return e.fromArray(this.instanceMatrix.array,t*16)}getMorphAt(t,e){let n=e.morphTargetInfluences,s=this.morphTexture.source.data.data,r=n.length+1,a=t*r+1;for(let o=0;o<n.length;o++)n[o]=s[a+o]}raycast(t,e){let n=this.matrixWorld,s=this.count;if(dr.geometry=this.geometry,dr.material=this.material,dr.material!==void 0&&(this.boundingSphere===null&&this.computeBoundingSphere(),fr.copy(this.boundingSphere),fr.applyMatrix4(n),t.ray.intersectsSphere(fr)!==!1))for(let r=0;r<s;r++){this.getMatrixAt(r,Rs),Nh.multiplyMatrices(n,Rs),dr.matrixWorld=Nh,dr.raycast(t,Sa);for(let a=0,o=Sa.length;a<o;a++){let c=Sa[a];c.instanceId=r,c.object=this,e.push(c)}Sa.length=0}}setColorAt(t,e){return this.instanceColor===null&&(this.instanceColor=new un(new Float32Array(this.instanceMatrix.count*3).fill(1),3)),e.toArray(this.instanceColor.array,t*3),this}setMatrixAt(t,e){return e.toArray(this.instanceMatrix.array,t*16),this}setMorphAt(t,e){let n=e.morphTargetInfluences,s=n.length+1;this.morphTexture===null&&(this.morphTexture=new Ei(new Float32Array(s*this.count),s,this.count,Wi,Fn));let r=this.morphTexture.source.data.data,a=0;for(let l=0;l<n.length;l++)a+=n[l];let o=this.geometry.morphTargetsRelative?1:1-a,c=s*t;return r[c]=o,r.set(n,c+1),this}updateMorphTargets(){}dispose(){super.dispose(),this.instanceMatrix.dispose(),this.instanceColor!==null&&this.instanceColor.dispose(),this.morphTexture!==null&&(this.morphTexture.dispose(),this.morphTexture=null)}},es=new ii,Zf=new Ut(.5,.5),Ea=new k,ri=class{constructor(t=new cn,e=new cn,n=new cn,s=new cn,r=new cn,a=new cn){this.planes=[t,e,n,s,r,a]}set(t,e,n,s,r,a){let o=this.planes;return o[0].copy(t),o[1].copy(e),o[2].copy(n),o[3].copy(s),o[4].copy(r),o[5].copy(a),this}copy(t){let e=this.planes;for(let n=0;n<6;n++)e[n].copy(t.planes[n]);return this}setFromProjectionMatrix(t,e=Dn,n=!1){let s=this.planes,r=t.elements,a=r[0],o=r[1],c=r[2],l=r[3],h=r[4],d=r[5],f=r[6],u=r[7],p=r[8],v=r[9],g=r[10],m=r[11],_=r[12],E=r[13],M=r[14],w=r[15];if(s[0].setComponents(l-a,u-h,m-p,w-_).normalize(),s[1].setComponents(l+a,u+h,m+p,w+_).normalize(),s[2].setComponents(l+o,u+d,m+v,w+E).normalize(),s[3].setComponents(l-o,u-d,m-v,w-E).normalize(),n)s[4].setComponents(c,f,g,M).normalize(),s[5].setComponents(l-c,u-f,m-g,w-M).normalize();else if(s[4].setComponents(l-c,u-f,m-g,w-M).normalize(),e===Dn)s[5].setComponents(l+c,u+f,m+g,w+M).normalize();else if(e===Us)s[5].setComponents(c,f,g,M).normalize();else throw new Error("THREE.Frustum.setFromProjectionMatrix(): Invalid coordinate system: "+e);return this}intersectsObject(t){if(t.boundingSphere!==void 0)t.boundingSphere===null&&t.computeBoundingSphere(),es.copy(t.boundingSphere).applyMatrix4(t.matrixWorld);else{let e=t.geometry;e.boundingSphere===null&&e.computeBoundingSphere(),es.copy(e.boundingSphere).applyMatrix4(t.matrixWorld)}return this.intersectsSphere(es)}intersectsSprite(t){es.center.set(0,0,0);let e=Zf.distanceTo(t.center);return es.radius=.7071067811865476+e,es.applyMatrix4(t.matrixWorld),this.intersectsSphere(es)}intersectsSphere(t){let e=this.planes,n=t.center,s=-t.radius;for(let r=0;r<6;r++)if(e[r].distanceToPoint(n)<s)return!1;return!0}intersectsBox(t){let e=this.planes;for(let n=0;n<6;n++){let s=e[n];if(Ea.x=s.normal.x>0?t.max.x:t.min.x,Ea.y=s.normal.y>0?t.max.y:t.min.y,Ea.z=s.normal.z>0?t.max.z:t.min.z,s.distanceToPoint(Ea)<0)return!1}return!0}containsPoint(t){let e=this.planes;for(let n=0;n<6;n++)if(e[n].distanceToPoint(t)<0)return!1;return!0}clone(){return new this.constructor().copy(this)}},Fh=new Vt,Ya=class i{constructor(){this.coordinateSystem=Dn,this._frustums=[],this._count=0}setFromArrayCamera(t){let e=t.cameras,n=this._frustums;for(let s=0;s<e.length;s++){let r=e[s];Fh.multiplyMatrices(r.projectionMatrix,r.matrixWorldInverse),n[s]===void 0&&(n[s]=new ri),n[s].setFromProjectionMatrix(Fh,r.coordinateSystem,r.reversedDepth)}return this._count=e.length,this}getFrustum(t){return this._frustums[t]}intersectsObject(t){let e=this._frustums;for(let n=0;n<this._count;n++)if(e[n].intersectsObject(t))return!0;return!1}intersectsSprite(t){let e=this._frustums;for(let n=0;n<this._count;n++)if(e[n].intersectsSprite(t))return!0;return!1}intersectsSphere(t){let e=this._frustums;for(let n=0;n<this._count;n++)if(e[n].intersectsSphere(t))return!0;return!1}intersectsBox(t){let e=this._frustums;for(let n=0;n<this._count;n++)if(e[n].intersectsBox(t))return!0;return!1}containsPoint(t){let e=this._frustums;for(let n=0;n<this._count;n++)if(e[n].containsPoint(t))return!0;return!1}copy(t){this.coordinateSystem=t.coordinateSystem;let e=this._frustums,n=t._frustums;for(let s=0;s<t._count;s++)e[s]===void 0&&(e[s]=new ri),e[s].copy(n[s]);return this._count=t._count,this}clone(){return new i().copy(this)}};var br=class extends si{constructor(t){super(),this.isLineBasicMaterial=!0,this.type="LineBasicMaterial",this.color=new Lt(16777215),this.map=null,this.linewidth=1,this.linecap="round",this.linejoin="round",this.fog=!0,this.setValues(t)}copy(t){return super.copy(t),this.color.copy(t.color),this.map=t.map,this.linewidth=t.linewidth,this.linecap=t.linecap,this.linejoin=t.linejoin,this.fog=t.fog,this}},Za=new k,$a=new k,Oh=new Vt,pr=new ss,wa=new ii,Xc=new k,Bh=new k,Tr=class extends qe{constructor(t=new $t,e=new br){super(),this.isLine=!0,this.type="Line",this.geometry=t,this.material=e,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(t,e){return super.copy(t,e),t.morphTargetInfluences!==void 0?this.morphTargetInfluences=t.morphTargetInfluences.slice():this.morphTargetInfluences=void 0,t.morphTargetDictionary!==void 0?this.morphTargetDictionary=Object.assign({},t.morphTargetDictionary):this.morphTargetDictionary=void 0,this.material=Array.isArray(t.material)?t.material.slice():t.material,this.geometry=t.geometry,this}computeLineDistances(){let t=this.geometry;if(t.index===null){let e=t.attributes.position,n=[0];for(let s=1,r=e.count;s<r;s++)Za.fromBufferAttribute(e,s-1),$a.fromBufferAttribute(e,s),n[s]=n[s-1],n[s]+=Za.distanceTo($a);t.setAttribute("lineDistance",new Mt(n,1))}else zt("Line.computeLineDistances(): Computation only possible with non-indexed BufferGeometry.");return this}intersectsFrustum(t){return t.intersectsObject(this)}raycast(t,e){let n=this.geometry,s=this.matrixWorld,r=t.params.Line.threshold,a=n.drawRange;if(n.boundingSphere===null&&n.computeBoundingSphere(),wa.copy(n.boundingSphere),wa.applyMatrix4(s),wa.radius+=r,t.ray.intersectsSphere(wa)===!1)return;Oh.copy(s).invert(),pr.copy(t.ray).applyMatrix4(Oh);let o=r/((this.scale.x+this.scale.y+this.scale.z)/3),c=o*o,l=this.isLineSegments?2:1,h=n.index,f=n.attributes.position;if(h!==null){let u=Math.max(0,a.start),p=Math.min(h.count,a.start+a.count);for(let v=u,g=p-1;v<g;v+=l){let m=h.getX(v),_=h.getX(v+1),E=ba(this,t,pr,c,m,_,v);E&&e.push(E)}if(this.isLineLoop){let v=h.getX(p-1),g=h.getX(u),m=ba(this,t,pr,c,v,g,p-1);m&&e.push(m)}}else{let u=Math.max(0,a.start),p=Math.min(f.count,a.start+a.count);for(let v=u,g=p-1;v<g;v+=l){let m=ba(this,t,pr,c,v,v+1,v);m&&e.push(m)}if(this.isLineLoop){let v=ba(this,t,pr,c,p-1,u,p-1);v&&e.push(v)}}}updateMorphTargets(){let e=this.geometry.morphAttributes,n=Object.keys(e);if(n.length>0){let s=e[n[0]];if(s!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let r=0,a=s.length;r<a;r++){let o=s[r].name||String(r);this.morphTargetInfluences.push(0),this.morphTargetDictionary[o]=r}}}}};function ba(i,t,e,n,s,r,a){let o=i.geometry.attributes.position;if(Za.fromBufferAttribute(o,s),$a.fromBufferAttribute(o,r),e.distanceSqToSegment(Za,$a,Xc,Bh)>n)return;Xc.applyMatrix4(i.matrixWorld);let l=t.ray.origin.distanceTo(Xc);if(!(l<t.near||l>t.far))return{distance:l,point:Bh.clone().applyMatrix4(i.matrixWorld),index:a,face:null,faceIndex:null,barycoord:null,object:i}}var Ja=class extends si{constructor(t){super(),this.isPointsMaterial=!0,this.type="PointsMaterial",this.color=new Lt(16777215),this.map=null,this.alphaMap=null,this.size=1,this.sizeAttenuation=!0,this.fog=!0,this.setValues(t)}copy(t){return super.copy(t),this.color.copy(t.color),this.map=t.map,this.alphaMap=t.alphaMap,this.size=t.size,this.sizeAttenuation=t.sizeAttenuation,this.fog=t.fog,this}},zh=new Vt,Kc=new ss,Ta=new ii,Aa=new k,Xn=class extends qe{constructor(t=new $t,e=new Ja){super(),this.isPoints=!0,this.type="Points",this.geometry=t,this.material=e,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(t,e){return super.copy(t,e),t.morphTargetInfluences!==void 0?this.morphTargetInfluences=t.morphTargetInfluences.slice():this.morphTargetInfluences=void 0,t.morphTargetDictionary!==void 0?this.morphTargetDictionary=Object.assign({},t.morphTargetDictionary):this.morphTargetDictionary=void 0,this.material=Array.isArray(t.material)?t.material.slice():t.material,this.geometry=t.geometry,this}intersectsFrustum(t){return t.intersectsObject(this)}raycast(t,e){let n=this.geometry,s=this.matrixWorld,r=t.params.Points.threshold,a=n.drawRange;if(n.boundingSphere===null&&n.computeBoundingSphere(),Ta.copy(n.boundingSphere),Ta.applyMatrix4(s),Ta.radius+=r,t.ray.intersectsSphere(Ta)===!1)return;zh.copy(s).invert(),Kc.copy(t.ray).applyMatrix4(zh);let o=r/((this.scale.x+this.scale.y+this.scale.z)/3),c=o*o,l=n.index,d=n.attributes.position;if(l!==null){let f=Math.max(0,a.start),u=Math.min(l.count,a.start+a.count);for(let p=f,v=u;p<v;p++){let g=l.getX(p);Aa.fromBufferAttribute(d,g),Hh(Aa,g,c,s,t,e,this)}}else{let f=Math.max(0,a.start),u=Math.min(d.count,a.start+a.count);for(let p=f,v=u;p<v;p++)Aa.fromBufferAttribute(d,p),Hh(Aa,p,c,s,t,e,this)}}updateMorphTargets(){let e=this.geometry.morphAttributes,n=Object.keys(e);if(n.length>0){let s=e[n[0]];if(s!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let r=0,a=s.length;r<a;r++){let o=s[r].name||String(r);this.morphTargetInfluences.push(0),this.morphTargetDictionary[o]=r}}}}};function Hh(i,t,e,n,s,r,a){let o=Kc.distanceSqToPoint(i);if(o<e){let c=new k;Kc.closestPointToPoint(i,c),c.applyMatrix4(n);let l=s.ray.origin.distanceTo(c);if(l<s.near||l>s.far)return;r.push({distance:l,distanceToRay:Math.sqrt(o),point:c,index:t,face:null,faceIndex:null,barycoord:null,object:a})}}var Ar=class extends en{constructor(t=[],e=hs,n,s,r,a,o,c,l,h){super(t,e,n,s,r,a,o,c,l,h),this.isCubeTexture=!0,this.flipY=!1}get images(){return this.image}set images(t){this.image=t}},Vs=class extends en{constructor(t,e,n,s,r,a,o,c,l){super(t,e,n,s,r,a,o,c,l),this.isCanvasTexture=!0,this.needsUpdate=!0}};var wi=class extends en{constructor(t,e,n=$n,s,r,a,o=Xe,c=Xe,l,h=Si,d=1){if(h!==Si&&h!==bi)throw new Error("THREE.DepthTexture: format must be either THREE.DepthFormat or THREE.DepthStencilFormat");let f={width:t,height:e,depth:d};super(f,s,r,a,o,c,h,n,l),this.isDepthTexture=!0,this.flipY=!1,this.generateMipmaps=!1,this.compareFunction=null}copy(t){return super.copy(t),this.source=new zs(Object.assign({},t.image)),this.compareFunction=t.compareFunction,this}toJSON(t){let e=super.toJSON(t);return e.compareFunction=this.compareFunction,e}},Rr=class extends wi{constructor(t,e=$n,n=hs,s,r,a=Xe,o=Xe,c,l=Si){let h={width:t,height:t,depth:1},d=[h,h,h,h,h,h];super(t,t,e,n,s,r,a,o,c,l),this.image=d,this.isCubeDepthTexture=!0,this.isCubeTexture=!0}get images(){return this.image}set images(t){this.image=t}},Cr=class extends en{constructor(t=null){super(),this.sourceTexture=t,this.isExternalTexture=!0}copy(t){return super.copy(t),this.sourceTexture=t.sourceTexture,this}},Et=class i extends $t{constructor(t=1,e=1,n=1,s=1,r=1,a=1){super(),this.type="BoxGeometry",this.parameters={width:t,height:e,depth:n,widthSegments:s,heightSegments:r,depthSegments:a};let o=this;s=Math.floor(s),r=Math.floor(r),a=Math.floor(a);let c=[],l=[],h=[],d=[],f=0,u=0;p("z","y","x",-1,-1,n,e,t,a,r,0),p("z","y","x",1,-1,n,e,-t,a,r,1),p("x","z","y",1,1,t,n,e,s,a,2),p("x","z","y",1,-1,t,n,-e,s,a,3),p("x","y","z",1,-1,t,e,n,s,r,4),p("x","y","z",-1,-1,t,e,-n,s,r,5),this.setIndex(c),this.setAttribute("position",new Mt(l,3)),this.setAttribute("normal",new Mt(h,3)),this.setAttribute("uv",new Mt(d,2));function p(v,g,m,_,E,M,w,S,x,y,b){let T=M/x,R=w/y,L=M/2,F=w/2,I=S/2,B=x+1,q=y+1,X=0,Z=0,D=new k;for(let O=0;O<q;O++){let U=O*R-F;for(let $=0;$<B;$++){let H=$*T-L;D[v]=H*_,D[g]=U*E,D[m]=I,l.push(D.x,D.y,D.z),D[v]=0,D[g]=0,D[m]=S>0?1:-1,h.push(D.x,D.y,D.z),d.push($/x),d.push(1-O/y),X+=1}}for(let O=0;O<y;O++)for(let U=0;U<x;U++){let $=f+U+B*O,H=f+U+B*(O+1),P=f+(U+1)+B*(O+1),V=f+(U+1)+B*O;c.push($,H,V),c.push(H,P,V),Z+=6}o.addGroup(u,Z,b),u+=Z,f+=X}}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.width,t.height,t.depth,t.widthSegments,t.heightSegments,t.depthSegments)}};var ye=class i extends $t{constructor(t=1,e=1,n=1,s=32,r=1,a=!1,o=0,c=Math.PI*2){super(),this.type="CylinderGeometry",this.parameters={radiusTop:t,radiusBottom:e,height:n,radialSegments:s,heightSegments:r,openEnded:a,thetaStart:o,thetaLength:c};let l=this;s=Math.floor(s),r=Math.floor(r);let h=[],d=[],f=[],u=[],p=0,v=[],g=n/2,m=0;_(),a===!1&&(t>0&&E(!0),e>0&&E(!1)),this.setIndex(h),this.setAttribute("position",new Mt(d,3)),this.setAttribute("normal",new Mt(f,3)),this.setAttribute("uv",new Mt(u,2));function _(){let M=new k,w=new k,S=0,x=(e-t)/n;for(let y=0;y<=r;y++){let b=[],T=y/r,R=T*(e-t)+t;for(let L=0;L<=s;L++){let F=L/s,I=F*c+o,B=Math.sin(I),q=Math.cos(I);w.x=R*B,w.y=-T*n+g,w.z=R*q,d.push(w.x,w.y,w.z),M.set(B,x,q).normalize(),f.push(M.x,M.y,M.z),u.push(F,1-T),b.push(p++)}v.push(b)}for(let y=0;y<s;y++)for(let b=0;b<r;b++){let T=v[b][y],R=v[b+1][y],L=v[b+1][y+1],F=v[b][y+1];(t>0||b!==0)&&(h.push(T,R,F),S+=3),(e>0||b!==r-1)&&(h.push(R,L,F),S+=3)}l.addGroup(m,S,0),m+=S}function E(M){let w=p,S=new Ut,x=new k,y=0,b=M===!0?t:e,T=M===!0?1:-1;for(let L=1;L<=s;L++)d.push(0,g*T,0),f.push(0,T,0),u.push(.5,.5),p++;let R=p;for(let L=0;L<=s;L++){let I=L/s*c+o,B=Math.cos(I),q=Math.sin(I);x.x=b*q,x.y=g*T,x.z=b*B,d.push(x.x,x.y,x.z),f.push(0,T,0),S.x=B*.5+.5,S.y=q*.5*T+.5,u.push(S.x,S.y),p++}for(let L=0;L<s;L++){let F=w+L,I=R+L;M===!0?h.push(I,I+1,F):h.push(I+1,I,F),y+=3}l.addGroup(m,y,M===!0?1:2),m+=y}}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.radiusTop,t.radiusBottom,t.height,t.radialSegments,t.heightSegments,t.openEnded,t.thetaStart,t.thetaLength)}},we=class i extends ye{constructor(t=1,e=1,n=32,s=1,r=!1,a=0,o=Math.PI*2){super(0,t,e,n,s,r,a,o),this.type="ConeGeometry",this.parameters={radius:t,height:e,radialSegments:n,heightSegments:s,openEnded:r,thetaStart:a,thetaLength:o}}static fromJSON(t){return new i(t.radius,t.height,t.radialSegments,t.heightSegments,t.openEnded,t.thetaStart,t.thetaLength)}},Ws=class i extends $t{constructor(t=[],e=[],n=1,s=0){super(),this.type="PolyhedronGeometry",this.parameters={vertices:t,indices:e,radius:n,detail:s};let r=[],a=[];o(s),l(n),h(),this.setAttribute("position",new Mt(r,3)),this.setAttribute("normal",new Mt(r.slice(),3)),this.setAttribute("uv",new Mt(a,2)),s===0?this.computeVertexNormals():this.normalizeNormals();function o(_){let E=new k,M=new k,w=new k;for(let S=0;S<e.length;S+=3)u(e[S+0],E),u(e[S+1],M),u(e[S+2],w),c(E,M,w,_)}function c(_,E,M,w){let S=w+1,x=[];for(let y=0;y<=S;y++){x[y]=[];let b=_.clone().lerp(M,y/S),T=E.clone().lerp(M,y/S),R=S-y;for(let L=0;L<=R;L++)L===0&&y===S?x[y][L]=b:x[y][L]=b.clone().lerp(T,L/R)}for(let y=0;y<S;y++)for(let b=0;b<2*(S-y)-1;b++){let T=Math.floor(b/2);b%2===0?(f(x[y][T+1]),f(x[y+1][T]),f(x[y][T])):(f(x[y][T+1]),f(x[y+1][T+1]),f(x[y+1][T]))}}function l(_){let E=new k;for(let M=0;M<r.length;M+=3)E.x=r[M+0],E.y=r[M+1],E.z=r[M+2],E.normalize().multiplyScalar(_),r[M+0]=E.x,r[M+1]=E.y,r[M+2]=E.z}function h(){let _=new k;for(let E=0;E<r.length;E+=3){_.x=r[E+0],_.y=r[E+1],_.z=r[E+2];let M=g(_)/2/Math.PI+.5,w=m(_)/Math.PI+.5;a.push(M,1-w)}p(),d()}function d(){for(let _=0;_<a.length;_+=6){let E=a[_+0],M=a[_+2],w=a[_+4],S=Math.max(E,M,w),x=Math.min(E,M,w);S>.9&&x<.1&&(E<.2&&(a[_+0]+=1),M<.2&&(a[_+2]+=1),w<.2&&(a[_+4]+=1))}}function f(_){r.push(_.x,_.y,_.z)}function u(_,E){let M=_*3;E.x=t[M+0],E.y=t[M+1],E.z=t[M+2]}function p(){let _=new k,E=new k,M=new k,w=new k,S=new Ut,x=new Ut,y=new Ut;for(let b=0,T=0;b<r.length;b+=9,T+=6){_.set(r[b+0],r[b+1],r[b+2]),E.set(r[b+3],r[b+4],r[b+5]),M.set(r[b+6],r[b+7],r[b+8]),S.set(a[T+0],a[T+1]),x.set(a[T+2],a[T+3]),y.set(a[T+4],a[T+5]),w.copy(_).add(E).add(M).divideScalar(3);let R=g(w);v(S,T+0,_,R),v(x,T+2,E,R),v(y,T+4,M,R)}}function v(_,E,M,w){w<0&&_.x===1&&(a[E]=_.x-1),M.x===0&&M.z===0&&(a[E]=w/2/Math.PI+.5)}function g(_){return Math.atan2(_.z,-_.x)}function m(_){return Math.atan2(-_.y,Math.sqrt(_.x*_.x+_.z*_.z))}}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.vertices,t.indices,t.radius,t.detail)}},qn=class i extends Ws{constructor(t=1,e=0){let n=(1+Math.sqrt(5))/2,s=1/n,r=[-1,-1,-1,-1,-1,1,-1,1,-1,-1,1,1,1,-1,-1,1,-1,1,1,1,-1,1,1,1,0,-s,-n,0,-s,n,0,s,-n,0,s,n,-s,-n,0,-s,n,0,s,-n,0,s,n,0,-n,0,-s,n,0,-s,-n,0,s,n,0,s],a=[3,11,7,3,7,15,3,15,13,7,19,17,7,17,6,7,6,15,17,4,8,17,8,10,17,10,6,8,0,16,8,16,2,8,2,10,0,12,1,0,1,18,0,18,16,6,10,2,6,2,13,6,13,15,2,16,18,2,18,3,2,3,13,18,1,9,18,9,11,18,11,3,4,14,12,4,12,0,4,0,8,11,9,5,11,5,19,11,19,7,19,5,14,19,14,4,19,4,17,1,12,14,1,14,5,1,5,9];super(r,a,t,e),this.type="DodecahedronGeometry",this.parameters={radius:t,detail:e}}static fromJSON(t){return new i(t.radius,t.detail)}};var Nn=class i extends Ws{constructor(t=1,e=0){let n=(1+Math.sqrt(5))/2,s=[-1,n,0,1,n,0,-1,-n,0,1,-n,0,0,-1,n,0,1,n,0,-1,-n,0,1,-n,n,0,-1,n,0,1,-n,0,-1,-n,0,1],r=[0,11,5,0,5,1,0,1,7,0,7,10,0,10,11,1,5,9,5,11,4,11,10,2,10,7,6,7,1,8,3,9,4,3,4,2,3,2,6,3,6,8,3,8,9,4,9,5,2,4,11,6,2,10,8,6,7,9,8,1];super(s,r,t,e),this.type="IcosahedronGeometry",this.parameters={radius:t,detail:e}}static fromJSON(t){return new i(t.radius,t.detail)}},Pr=class i extends $t{constructor(t=[new Ut(0,-.5),new Ut(.5,0),new Ut(0,.5)],e=12,n=0,s=Math.PI*2){super(),this.type="LatheGeometry",this.parameters={points:t,segments:e,phiStart:n,phiLength:s},e=Math.floor(e),s=ne(s,0,Math.PI*2);let r=[],a=[],o=[],c=[],l=[],h=1/e,d=new k,f=new Ut,u=new k,p=new k,v=new k,g=0,m=0;for(let _=0;_<=t.length-1;_++)switch(_){case 0:g=t[_+1].x-t[_].x,m=t[_+1].y-t[_].y,u.x=m*1,u.y=-g,u.z=m*0,v.copy(u),u.normalize(),c.push(u.x,u.y,u.z);break;case t.length-1:v.normalize(),c.push(v.x,v.y,v.z);break;default:g=t[_+1].x-t[_].x,m=t[_+1].y-t[_].y,u.x=m*1,u.y=-g,u.z=m*0,p.copy(u),u.x+=v.x,u.y+=v.y,u.z+=v.z,u.normalize(),c.push(u.x,u.y,u.z),v.copy(p)}for(let _=0;_<=e;_++){let E=n+_*h*s,M=Math.sin(E),w=Math.cos(E);for(let S=0;S<=t.length-1;S++){d.x=t[S].x*M,d.y=t[S].y,d.z=t[S].x*w,a.push(d.x,d.y,d.z),f.x=_/e,f.y=S/(t.length-1),o.push(f.x,f.y);let x=c[3*S+0]*M,y=c[3*S+1],b=c[3*S+0]*w;l.push(x,y,b)}}for(let _=0;_<e;_++)for(let E=0;E<t.length-1;E++){let M=E+_*t.length,w=M,S=M+t.length,x=M+t.length+1,y=M+1;r.push(w,S,y),r.push(x,y,S)}this.setIndex(r),this.setAttribute("position",new Mt(a,3)),this.setAttribute("uv",new Mt(o,2)),this.setAttribute("normal",new Mt(l,3))}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.points,t.segments,t.phiStart,t.phiLength)}},Yn=class i extends Ws{constructor(t=1,e=0){let n=[1,0,0,-1,0,0,0,1,0,0,-1,0,0,0,1,0,0,-1],s=[0,2,4,0,4,3,0,3,5,0,5,2,1,2,5,1,5,3,1,3,4,1,4,2];super(n,s,t,e),this.type="OctahedronGeometry",this.parameters={radius:t,detail:e}}static fromJSON(t){return new i(t.radius,t.detail)}},zi=class i extends $t{constructor(t=1,e=1,n=1,s=1){super(),this.type="PlaneGeometry",this.parameters={width:t,height:e,widthSegments:n,heightSegments:s};let r=t/2,a=e/2,o=Math.floor(n),c=Math.floor(s),l=o+1,h=c+1,d=t/o,f=e/c,u=[],p=[],v=[],g=[];for(let m=0;m<h;m++){let _=m*f-a;for(let E=0;E<l;E++){let M=E*d-r;p.push(M,-_,0),v.push(0,0,1),g.push(E/o),g.push(1-m/c)}}for(let m=0;m<c;m++)for(let _=0;_<o;_++){let E=_+l*m,M=_+l*(m+1),w=_+1+l*(m+1),S=_+1+l*m;u.push(E,M,S),u.push(M,w,S)}this.setIndex(u),this.setAttribute("position",new Mt(p,3)),this.setAttribute("normal",new Mt(v,3)),this.setAttribute("uv",new Mt(g,2))}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.width,t.height,t.widthSegments,t.heightSegments)}};var yn=class i extends $t{constructor(t=1,e=32,n=16,s=0,r=Math.PI*2,a=0,o=Math.PI){super(),this.type="SphereGeometry",this.parameters={radius:t,widthSegments:e,heightSegments:n,phiStart:s,phiLength:r,thetaStart:a,thetaLength:o},e=Math.max(3,Math.floor(e)),n=Math.max(2,Math.floor(n));let c=Math.min(a+o,Math.PI),l=0,h=[],d=new k,f=new k,u=[],p=[],v=[],g=[];for(let m=0;m<=n;m++){let _=[],E=m/n,M=a+E*o,w=t*Math.cos(M),S=Math.sqrt(t*t-w*w),x=0;m===0&&a===0?x=.5/e:m===n&&c===Math.PI&&(x=-.5/e);for(let y=0;y<=e;y++){let b=y/e,T=s+b*r;d.x=-S*Math.cos(T),d.y=w,d.z=S*Math.sin(T),p.push(d.x,d.y,d.z),f.copy(d).normalize(),v.push(f.x,f.y,f.z),g.push(b+x,1-E),_.push(l++)}h.push(_)}for(let m=0;m<n;m++)for(let _=0;_<e;_++){let E=h[m][_+1],M=h[m][_],w=h[m+1][_],S=h[m+1][_+1];(m!==0||a>0)&&u.push(E,M,S),(m!==n-1||c<Math.PI)&&u.push(M,w,S)}this.setIndex(u),this.setAttribute("position",new Mt(p,3)),this.setAttribute("normal",new Mt(v,3)),this.setAttribute("uv",new Mt(g,2))}copy(t){return super.copy(t),this.parameters=Object.assign({},t.parameters),this}static fromJSON(t){return new i(t.radius,t.widthSegments,t.heightSegments,t.phiStart,t.phiLength,t.thetaStart,t.thetaLength)}};function ds(i){let t={};for(let e in i){t[e]={};for(let n in i[e]){let s=i[e][n];if(kh(s))s.isRenderTargetTexture?(zt("UniformsUtils: Textures of render targets cannot be cloned via cloneUniforms() or mergeUniforms()."),t[e][n]=null):t[e][n]=s.clone();else if(Array.isArray(s))if(kh(s[0])){let r=[];for(let a=0,o=s.length;a<o;a++)r[a]=s[a].clone();t[e][n]=r}else t[e][n]=s.slice();else t[e][n]=s}}return t}function rn(i){let t={};for(let e=0;e<i.length;e++){let n=ds(i[e]);for(let s in n)t[s]=n[s]}return t}function kh(i){return i&&(i.isColor||i.isMatrix3||i.isMatrix4||i.isVector2||i.isVector3||i.isVector4||i.isTexture||i.isQuaternion)}function $f(i){let t=[];for(let e=0;e<i.length;e++)t.push(i[e].clone());return t}function Rl(i){let t=i.getRenderTarget();return t===null?i.outputColorSpace:t.isXRRenderTarget===!0?t.texture.colorSpace:re.workingColorSpace}var ci={clone:ds,merge:rn},Jf=`void main() {
	gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
}`,Kf=`void main() {
	gl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );
}`,Re=class extends si{constructor(t){super(),this.isShaderMaterial=!0,this.type="ShaderMaterial",this.defines={},this.uniforms={},this.uniformsGroups=[],this.vertexShader=Jf,this.fragmentShader=Kf,this.linewidth=1,this.wireframe=!1,this.wireframeLinewidth=1,this.fog=!1,this.lights=!1,this.clipping=!1,this.forceSinglePass=!0,this.extensions={clipCullDistance:!1,multiDraw:!1},this.defaultAttributeValues={color:[1,1,1],uv:[0,0],uv1:[0,0]},this.index0AttributeName=void 0,this.uniformsNeedUpdate=!1,this.glslVersion=null,t!==void 0&&this.setValues(t)}copy(t){return super.copy(t),this.fragmentShader=t.fragmentShader,this.vertexShader=t.vertexShader,this.uniforms=ds(t.uniforms),this.uniformsGroups=$f(t.uniformsGroups),this.defines=Object.assign({},t.defines),this.wireframe=t.wireframe,this.wireframeLinewidth=t.wireframeLinewidth,this.fog=t.fog,this.lights=t.lights,this.clipping=t.clipping,this.extensions=Object.assign({},t.extensions),this.glslVersion=t.glslVersion,this.defaultAttributeValues=Object.assign({},t.defaultAttributeValues),this.index0AttributeName=t.index0AttributeName,this.uniformsNeedUpdate=t.uniformsNeedUpdate,this}toJSON(t){let e=super.toJSON(t);e.glslVersion=this.glslVersion,e.uniforms={};for(let s in this.uniforms){let a=this.uniforms[s].value;a&&a.isTexture?e.uniforms[s]={type:"t",value:a.toJSON(t).uuid}:a&&a.isColor?e.uniforms[s]={type:"c",value:a.getHex()}:a&&a.isVector2?e.uniforms[s]={type:"v2",value:a.toArray()}:a&&a.isVector3?e.uniforms[s]={type:"v3",value:a.toArray()}:a&&a.isVector4?e.uniforms[s]={type:"v4",value:a.toArray()}:a&&a.isMatrix3?e.uniforms[s]={type:"m3",value:a.toArray()}:a&&a.isMatrix4?e.uniforms[s]={type:"m4",value:a.toArray()}:e.uniforms[s]={value:a}}Object.keys(this.defines).length>0&&(e.defines=this.defines),e.vertexShader=this.vertexShader,e.fragmentShader=this.fragmentShader,e.lights=this.lights,e.clipping=this.clipping;let n={};for(let s in this.extensions)this.extensions[s]===!0&&(n[s]=!0);return Object.keys(n).length>0&&(e.extensions=n),e}fromJSON(t,e){if(super.fromJSON(t,e),t.uniforms!==void 0)for(let n in t.uniforms){let s=t.uniforms[n];switch(this.uniforms[n]={},s.type){case"t":this.uniforms[n].value=e[s.value]||null;break;case"c":this.uniforms[n].value=new Lt().setHex(s.value);break;case"v2":this.uniforms[n].value=new Ut().fromArray(s.value);break;case"v3":this.uniforms[n].value=new k().fromArray(s.value);break;case"v4":this.uniforms[n].value=new ve().fromArray(s.value);break;case"m3":this.uniforms[n].value=new kt().fromArray(s.value);break;case"m4":this.uniforms[n].value=new Vt().fromArray(s.value);break;default:this.uniforms[n].value=s.value}}if(t.defines!==void 0&&(this.defines=t.defines),t.vertexShader!==void 0&&(this.vertexShader=t.vertexShader),t.fragmentShader!==void 0&&(this.fragmentShader=t.fragmentShader),t.glslVersion!==void 0&&(this.glslVersion=t.glslVersion),t.extensions!==void 0)for(let n in t.extensions)this.extensions[n]=t.extensions[n];return t.lights!==void 0&&(this.lights=t.lights),t.clipping!==void 0&&(this.clipping=t.clipping),this}},Ka=class extends Re{constructor(t){super(t),this.isRawShaderMaterial=!0,this.type="RawShaderMaterial"}};var Be=class extends si{constructor(t){super(),this.isMeshLambertMaterial=!0,this.type="MeshLambertMaterial",this.color=new Lt(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new Lt(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=Qo,this.normalScale=new Ut(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new Pe,this.combine=fo,this.reflectivity=1,this.envMapIntensity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(t)}copy(t){return super.copy(t),this.color.copy(t.color),this.map=t.map,this.lightMap=t.lightMap,this.lightMapIntensity=t.lightMapIntensity,this.aoMap=t.aoMap,this.aoMapIntensity=t.aoMapIntensity,this.emissive.copy(t.emissive),this.emissiveMap=t.emissiveMap,this.emissiveIntensity=t.emissiveIntensity,this.bumpMap=t.bumpMap,this.bumpScale=t.bumpScale,this.normalMap=t.normalMap,this.normalMapType=t.normalMapType,this.normalScale.copy(t.normalScale),this.displacementMap=t.displacementMap,this.displacementScale=t.displacementScale,this.displacementBias=t.displacementBias,this.specularMap=t.specularMap,this.alphaMap=t.alphaMap,this.envMap=t.envMap,this.envMapRotation.copy(t.envMapRotation),this.combine=t.combine,this.reflectivity=t.reflectivity,this.envMapIntensity=t.envMapIntensity,this.refractionRatio=t.refractionRatio,this.wireframe=t.wireframe,this.wireframeLinewidth=t.wireframeLinewidth,this.wireframeLinecap=t.wireframeLinecap,this.wireframeLinejoin=t.wireframeLinejoin,this.flatShading=t.flatShading,this.fog=t.fog,this}},ja=class extends si{constructor(t){super(),this.isMeshDepthMaterial=!0,this.type="MeshDepthMaterial",this.depthPacking=Mu,this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.wireframe=!1,this.wireframeLinewidth=1,this.setValues(t)}copy(t){return super.copy(t),this.depthPacking=t.depthPacking,this.map=t.map,this.alphaMap=t.alphaMap,this.displacementMap=t.displacementMap,this.displacementScale=t.displacementScale,this.displacementBias=t.displacementBias,this.wireframe=t.wireframe,this.wireframeLinewidth=t.wireframeLinewidth,this}},Qa=class extends si{constructor(t){super(),this.isMeshDistanceMaterial=!0,this.type="MeshDistanceMaterial",this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.setValues(t)}copy(t){return super.copy(t),this.map=t.map,this.alphaMap=t.alphaMap,this.displacementMap=t.displacementMap,this.displacementScale=t.displacementScale,this.displacementBias=t.displacementBias,this}};var Ir=class extends br{constructor(t){super(),this.isLineDashedMaterial=!0,this.type="LineDashedMaterial",this.scale=1,this.dashSize=3,this.gapSize=1,this.setValues(t)}copy(t){return super.copy(t),this.scale=t.scale,this.dashSize=t.dashSize,this.gapSize=t.gapSize,this}};function Cs(i,t){return!i||i.constructor===t?i:typeof t.BYTES_PER_ELEMENT=="number"?new t(i):Array.prototype.slice.call(i)}function Ra(i){return i!==void 0&&i.inTangents!==void 0&&i.outTangents!==void 0}var Hi=class{constructor(t,e,n,s){this.parameterPositions=t,this._cachedIndex=0,this.resultBuffer=s!==void 0?s:new e.constructor(n),this.sampleValues=e,this.valueSize=n,this.settings=null,this.DefaultSettings_={}}evaluate(t){let e=this.parameterPositions,n=this._cachedIndex,s=e[n],r=e[n-1];n:{t:{let a;e:{i:if(!(t<s)){for(let o=n+2;;){if(s===void 0){if(t<r)break i;return n=e.length,this._cachedIndex=n,this.copySampleValue_(n-1)}if(n===o)break;if(r=s,s=e[++n],t<s)break t}a=e.length;break e}if(!(t>=r)){let o=e[1];t<o&&(n=2,r=o);for(let c=n-2;;){if(r===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(n===c)break;if(s=r,r=e[--n-1],t>=r)break t}a=n,n=0;break e}break n}for(;n<a;){let o=n+a>>>1;t<e[o]?a=o:n=o+1}if(s=e[n],r=e[n-1],r===void 0)return this._cachedIndex=0,this.copySampleValue_(0);if(s===void 0)return n=e.length,this._cachedIndex=n,this.copySampleValue_(n-1)}this._cachedIndex=n,this.intervalChanged_(n,r,s)}return this.interpolate_(n,r,t,s)}getSettings_(){return this.settings||this.DefaultSettings_}copySampleValue_(t){let e=this.resultBuffer,n=this.sampleValues,s=this.valueSize,r=t*s;for(let a=0;a!==s;++a)e[a]=n[r+a];return e}interpolate_(){throw new Error("THREE.Interpolant: Call to abstract method.")}intervalChanged_(){}},to=class extends Hi{constructor(t,e,n,s){super(t,e,n,s),this._weightPrev=-0,this._offsetPrev=-0,this._weightNext=-0,this._offsetNext=-0,this.DefaultSettings_={endingStart:Zc,endingEnd:Zc}}intervalChanged_(t,e,n){let s=this.parameterPositions,r=t-2,a=t+1,o=s[r],c=s[a];if(o===void 0)switch(this.getSettings_().endingStart){case $c:r=t,o=2*e-n;break;case Jc:r=s.length-2,o=e+s[r]-s[r+1];break;default:r=t,o=n}if(c===void 0)switch(this.getSettings_().endingEnd){case $c:a=t,c=2*n-e;break;case Jc:a=1,c=n+s[1]-s[0];break;default:a=t-1,c=e}let l=(n-e)*.5,h=this.valueSize;this._weightPrev=l/(e-o),this._weightNext=l/(c-n),this._offsetPrev=r*h,this._offsetNext=a*h}interpolate_(t,e,n,s){let r=this.resultBuffer,a=this.sampleValues,o=this.valueSize,c=t*o,l=c-o,h=this._offsetPrev,d=this._offsetNext,f=this._weightPrev,u=this._weightNext,p=(n-e)/(s-e),v=p*p,g=v*p,m=-f*g+2*f*v-f*p,_=(1+f)*g+(-1.5-2*f)*v+(-.5+f)*p+1,E=(-1-u)*g+(1.5+u)*v+.5*p,M=u*g-u*v;for(let w=0;w!==o;++w)r[w]=m*a[h+w]+_*a[l+w]+E*a[c+w]+M*a[d+w];return r}},eo=class extends Hi{constructor(t,e,n,s){super(t,e,n,s)}interpolate_(t,e,n,s){let r=this.resultBuffer,a=this.sampleValues,o=this.valueSize,c=t*o,l=c-o,h=(n-e)/(s-e),d=1-h;for(let f=0;f!==o;++f)r[f]=a[l+f]*d+a[c+f]*h;return r}},no=class extends Hi{constructor(t,e,n,s){super(t,e,n,s)}interpolate_(t){return this.copySampleValue_(t-1)}},io=class extends Hi{interpolate_(t,e,n,s){let r=this.resultBuffer,a=this.sampleValues,o=this.valueSize,c=t*o,l=c-o,h=this.inTangents,d=this.outTangents;if(!h||!d){let p=(n-e)/(s-e),v=1-p;for(let g=0;g!==o;++g)r[g]=a[l+g]*v+a[c+g]*p;return r}let f=o*2,u=t-1;for(let p=0;p!==o;++p){let v=a[l+p],g=a[c+p],m=u*f+p*2,_=d[m],E=d[m+1],M=t*f+p*2,w=h[M],S=h[M+1],x=Qf(n,e,_,w,s);r[p]=Ou(x,v,E,S,g)}return r}};function Ou(i,t,e,n,s){let r=1-i;return r*r*r*t+3*r*r*i*e+3*r*i*i*n+i*i*i*s}function jf(i,t,e,n,s){let r=1-i;return 3*r*r*(e-t)+6*r*i*(n-e)+3*i*i*(s-n)}function Qf(i,t,e,n,s){let r=(i-t)/(s-t);for(let a=0;a<8;a++){let o=Ou(r,t,e,n,s)-i;if(Math.abs(o)<1e-10)break;let c=jf(r,t,e,n,s);if(Math.abs(c)<1e-10)break;r=Math.max(0,Math.min(1,r-o/c))}return r}var Mn=class{constructor(t,e,n,s){if(t===void 0)throw new Error("THREE.KeyframeTrack: track name is undefined");if(e===void 0||e.length===0)throw new Error("THREE.KeyframeTrack: no keyframes in track named "+t);this.name=t,this.times=Cs(e,this.TimeBufferType),this.values=Cs(n,this.ValueBufferType),this.setInterpolation(s||this.DefaultInterpolation)}static toJSON(t){let e=t.constructor,n;if(e.toJSON!==this.toJSON)n=e.toJSON(t);else{n={name:t.name,times:Cs(t.times,Array),values:Cs(t.values,Array)};let s=t.getInterpolation();s!==t.DefaultInterpolation&&(n.interpolation=s),Ra(t.settings)&&(n.settings={inTangents:Cs(t.settings.inTangents,Array),outTangents:Cs(t.settings.outTangents,Array)})}return n.type=t.ValueTypeName,n}InterpolantFactoryMethodDiscrete(t){return new no(this.times,this.values,this.getValueSize(),t)}InterpolantFactoryMethodLinear(t){return new eo(this.times,this.values,this.getValueSize(),t)}InterpolantFactoryMethodSmooth(t){return new to(this.times,this.values,this.getValueSize(),t)}InterpolantFactoryMethodBezier(t){let e=new io(this.times,this.values,this.getValueSize(),t);return this.settings&&(e.inTangents=this.settings.inTangents,e.outTangents=this.settings.outTangents),e}setInterpolation(t){let e;switch(t){case _r:e=this.InterpolantFactoryMethodDiscrete;break;case Va:e=this.InterpolantFactoryMethodLinear;break;case Ia:e=this.InterpolantFactoryMethodSmooth;break;case Yc:e=this.InterpolantFactoryMethodBezier;break}if(e===void 0){let n="unsupported interpolation for "+this.ValueTypeName+" keyframe track named "+this.name;if(this.createInterpolant===void 0)if(t!==this.DefaultInterpolation)this.setInterpolation(this.DefaultInterpolation);else throw new Error(n);return zt("KeyframeTrack:",n),this}return this.createInterpolant=e,this}getInterpolation(){switch(this.createInterpolant){case this.InterpolantFactoryMethodDiscrete:return _r;case this.InterpolantFactoryMethodLinear:return Va;case this.InterpolantFactoryMethodSmooth:return Ia;case this.InterpolantFactoryMethodBezier:return Yc}}getValueSize(){return this.values.length/this.times.length}shift(t){if(t!==0){let e=this.times;for(let n=0,s=e.length;n!==s;++n)e[n]+=t;Ra(this.settings)&&(Gh(this.settings.inTangents,t),Gh(this.settings.outTangents,t))}return this}scale(t){if(t!==1){let e=this.times;for(let n=0,s=e.length;n!==s;++n)e[n]*=t;Ra(this.settings)&&(Vh(this.settings.inTangents,t),Vh(this.settings.outTangents,t))}return this}trim(t,e){let n=this.times,s=n.length,r=0,a=s-1;for(;r!==s&&n[r]<t;)++r;for(;a!==-1&&n[a]>e;)--a;if(++a,r!==0||a!==s){r>=a&&(a=Math.max(a,1),r=a-1);let o=this.getValueSize();this.times=n.slice(r,a),this.values=this.values.slice(r*o,a*o)}return this}validate(){let t=!0,e=this.getValueSize();e-Math.floor(e)!==0&&(Wt("KeyframeTrack: Invalid value size in track.",this),t=!1);let n=this.times,s=this.values,r=n.length;r===0&&(Wt("KeyframeTrack: Track is empty.",this),t=!1);let a=null;for(let o=0;o!==r;o++){let c=n[o];if(typeof c=="number"&&isNaN(c)){Wt("KeyframeTrack: Time is not a valid number.",this,o,c),t=!1;break}if(a!==null&&a>c){Wt("KeyframeTrack: Out of order keys.",this,o,c,a),t=!1;break}a=c}if(s!==void 0&&uf(s))for(let o=0,c=s.length;o!==c;++o){let l=s[o];if(isNaN(l)){Wt("KeyframeTrack: Value is not a valid number.",this,o,l),t=!1;break}}return t}optimize(){let t=this.times.slice(),e=this.values.slice(),n=this.getValueSize(),s=this.getInterpolation()===Ia,r=t.length-1,a=1;for(let o=1;o<r;++o){let c=!1,l=t[o],h=t[o+1];if(l!==h&&(o!==1||l!==t[0]))if(s)c=!0;else{let d=o*n,f=d-n,u=d+n;for(let p=0;p!==n;++p){let v=e[d+p];if(v!==e[f+p]||v!==e[u+p]){c=!0;break}}}if(c){if(o!==a){t[a]=t[o];let d=o*n,f=a*n;for(let u=0;u!==n;++u)e[f+u]=e[d+u]}++a}}if(r>0){t[a]=t[r];for(let o=r*n,c=a*n,l=0;l!==n;++l)e[c+l]=e[o+l];++a}return a!==t.length?(this.times=t.slice(0,a),this.values=e.slice(0,a*n)):(this.times=t,this.values=e),this}clone(){let t=this.times.slice(),e=this.values.slice(),n=this.constructor,s=new n(this.name,t,e);return s.createInterpolant=this.createInterpolant,Ra(this.settings)&&(s.settings={inTangents:this.settings.inTangents.slice(),outTangents:this.settings.outTangents.slice()}),s}};function Gh(i,t){for(let e=0,n=i.length;e!==n;e+=2)i[e]+=t}function Vh(i,t){for(let e=0,n=i.length;e!==n;e+=2)i[e]*=t}Mn.prototype.ValueTypeName="";Mn.prototype.TimeBufferType=Float32Array;Mn.prototype.ValueBufferType=Float32Array;Mn.prototype.DefaultInterpolation=Va;var ki=class extends Mn{constructor(t,e,n){super(t,e,n)}};ki.prototype.ValueTypeName="bool";ki.prototype.ValueBufferType=Array;ki.prototype.DefaultInterpolation=_r;ki.prototype.InterpolantFactoryMethodLinear=void 0;ki.prototype.InterpolantFactoryMethodSmooth=void 0;var so=class extends Mn{constructor(t,e,n,s){super(t,e,n,s)}};so.prototype.ValueTypeName="color";var ro=class extends Mn{constructor(t,e,n,s){super(t,e,n,s)}};ro.prototype.ValueTypeName="number";var ao=class extends Hi{constructor(t,e,n,s){super(t,e,n,s)}interpolate_(t,e,n,s){let r=this.resultBuffer,a=this.sampleValues,o=this.valueSize,c=(n-e)/(s-e),l=t*o;for(let h=l+o;l!==h;l+=4)me.slerpFlat(r,0,a,l-o,a,l,c);return r}},Lr=class extends Mn{constructor(t,e,n,s){super(t,e,n,s)}InterpolantFactoryMethodLinear(t){return new ao(this.times,this.values,this.getValueSize(),t)}};Lr.prototype.ValueTypeName="quaternion";Lr.prototype.InterpolantFactoryMethodSmooth=void 0;var Gi=class extends Mn{constructor(t,e,n){super(t,e,n)}};Gi.prototype.ValueTypeName="string";Gi.prototype.ValueBufferType=Array;Gi.prototype.DefaultInterpolation=_r;Gi.prototype.InterpolantFactoryMethodLinear=void 0;Gi.prototype.InterpolantFactoryMethodSmooth=void 0;var oo=class extends Mn{constructor(t,e,n,s){super(t,e,n,s)}};oo.prototype.ValueTypeName="vector";var Da={enabled:!1,files:{},add:function(i,t){this.enabled!==!1&&(Wh(i)||(this.files[i]=t))},get:function(i){if(this.enabled!==!1&&!Wh(i))return this.files[i]},remove:function(i){delete this.files[i]},clear:function(){this.files={}}};function Wh(i){try{let t=i.slice(i.indexOf(":")+1);return new URL(t).protocol==="blob:"}catch{return!1}}var co=class{constructor(t,e,n){let s=this,r=!1,a=0,o=0,c,l=[];this.onStart=void 0,this.onLoad=t,this.onProgress=e,this.onError=n,this._abortController=null,this.itemStart=function(h){o++,r===!1&&s.onStart!==void 0&&s.onStart(h,a,o),r=!0},this.itemEnd=function(h){a++,s.onProgress!==void 0&&s.onProgress(h,a,o),a===o&&(r=!1,s.onLoad!==void 0&&s.onLoad())},this.itemError=function(h){s.onError!==void 0&&s.onError(h)},this.resolveURL=function(h){return h=h.normalize("NFC"),c?c(h):h},this.setURLModifier=function(h){return c=h,this},this.addHandler=function(h,d){return l.push(h,d),this},this.removeHandler=function(h){let d=l.indexOf(h);return d!==-1&&l.splice(d,2),this},this.getHandler=function(h){for(let d=0,f=l.length;d<f;d+=2){let u=l[d],p=l[d+1];if(u.global&&(u.lastIndex=0),u.test(h))return p}return null},this.abort=function(){return this.abortController.abort(),this._abortController=null,this}}get abortController(){return this._abortController||(this._abortController=new AbortController),this._abortController}},Bu=new co,Xs=class{constructor(t){this.manager=t!==void 0?t:Bu,this.crossOrigin="anonymous",this.withCredentials=!1,this.path="",this.resourcePath="",this.requestHeader={},this.priority="auto",this.cache="default",typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}load(){}loadAsync(t,e){let n=this;return new Promise(function(s,r){n.load(t,s,e,r)})}parse(){}setCrossOrigin(t){return this.crossOrigin=t,this}setWithCredentials(t){return this.withCredentials=t,this}setPath(t){return this.path=t,this}setResourcePath(t){return this.resourcePath=t,this}setRequestHeader(t){return this.requestHeader=t,this}setPriority(t){return this.priority=t,this}setCache(t){return this.cache=t,this}abort(){return this}};Xs.DEFAULT_MATERIAL_NAME="__DEFAULT";var Ps=new WeakMap,lo=class extends Xs{constructor(t){super(t)}load(t,e,n,s){this.path!==void 0&&(t=this.path+t),t=this.manager.resolveURL(t);let r=this,a=Da.get(`image:${t}`);if(a!==void 0){if(a.complete===!0)r.manager.itemStart(t),setTimeout(function(){e&&e(a),r.manager.itemEnd(t)},0);else{let d=Ps.get(a);d===void 0&&(d=[],Ps.set(a,d)),d.push({onLoad:e,onError:s})}return a}let o=Fs("img");function c(){h(),e&&e(this);let d=Ps.get(this)||[];for(let f=0;f<d.length;f++){let u=d[f];u.onLoad&&u.onLoad(this)}Ps.delete(this),r.manager.itemEnd(t)}function l(d){h(),s&&s(d),Da.remove(`image:${t}`);let f=Ps.get(this)||[];for(let u=0;u<f.length;u++){let p=f[u];p.onError&&p.onError(d)}Ps.delete(this),r.manager.itemError(t),r.manager.itemEnd(t)}function h(){o.removeEventListener("load",c,!1),o.removeEventListener("error",l,!1)}return o.addEventListener("load",c,!1),o.addEventListener("error",l,!1),t.slice(0,5)!=="data:"&&this.crossOrigin!==void 0&&(o.crossOrigin=this.crossOrigin),Da.add(`image:${t}`,o),r.manager.itemStart(t),o.fetchPriority=this.priority,o.src=t,o}};var Dr=class extends Xs{constructor(t){super(t)}load(t,e,n,s){let r=new en,a=new lo(this.manager);return a.setPriority(this.priority),a.setCache(this.cache),a.setCrossOrigin(this.crossOrigin),a.setPath(this.path),a.load(t,function(o){r.image=o,r.needsUpdate=!0,e!==void 0&&e(r)},n,s),r}},Nr=class extends qe{static registerNode(t){this.prototype._lightNode=t}constructor(t,e=1){super(),this.isLight=!0,this.type="Light",this.color=new Lt(t),this.intensity=e}copy(t,e){return super.copy(t,e),this.color.copy(t.color),this.intensity=t.intensity,this}toJSON(t){let e=super.toJSON(t);return e.object.color=this.color.getHex(),e.object.intensity=this.intensity,e}},Ur=class extends Nr{constructor(t,e,n){super(t,n),this.isHemisphereLight=!0,this.type="HemisphereLight",this.position.copy(qe.DEFAULT_UP),this.updateMatrix(),this.groundColor=new Lt(e)}copy(t,e){return super.copy(t,e),this.groundColor.copy(t.groundColor),this}toJSON(t){let e=super.toJSON(t);return e.object.groundColor=this.groundColor.getHex(),e}},qc=new Vt,Xh=new k,qh=new k,ho=class{constructor(t){this.camera=t,this.intensity=1,this.bias=0,this.biasNode=null,this.normalBias=0,this.radius=1,this.blurSamples=8,this.mapSize=new Ut(512,512),this.mapType=sn,this.map=null,this.mapPass=null,this.matrix=new Vt,this.autoUpdate=!0,this.needsUpdate=!1,this._frustum=new ri,this._frameExtents=new Ut(1,1),this._viewportCount=1,this._viewports=[new ve(0,0,1,1)]}getViewportCount(){return this._viewportCount}getCamera(){return this.camera}getFrustum(){return this._frustum}updateMatrices(t){let e=this.camera;Xh.setFromMatrixPosition(t.matrixWorld),e.position.copy(Xh),qh.setFromMatrixPosition(t.target.matrixWorld),e.lookAt(qh),e.updateMatrixWorld(),this._updateMatrix(e,this.matrix,this._frustum)}_updateMatrix(t,e,n,s){qc.multiplyMatrices(t.projectionMatrix,t.matrixWorldInverse),n.setFromProjectionMatrix(qc,t.coordinateSystem,t.reversedDepth);let r=this._frameExtents,a=s?s.z/r.x:1,o=s?s.w/r.y:1,c=s?s.x/r.x:0,l=s?s.y/r.y:0;t.coordinateSystem===Us||t.reversedDepth?e.set(.5*a,0,0,.5*a+c,0,.5*o,0,.5*o+l,0,0,1,0,0,0,0,1):e.set(.5*a,0,0,.5*a+c,0,.5*o,0,.5*o+l,0,0,.5,.5,0,0,0,1),e.multiply(qc)}getViewport(t){return this._viewports[t]}getFrameExtents(){return this._frameExtents}dispose(){this.map&&this.map.dispose(),this.mapPass&&this.mapPass.dispose()}copy(t){return this.camera=t.camera.clone(),this.intensity=t.intensity,this.bias=t.bias,this.radius=t.radius,this.autoUpdate=t.autoUpdate,this.needsUpdate=t.needsUpdate,this.normalBias=t.normalBias,this.blurSamples=t.blurSamples,this.mapSize.copy(t.mapSize),this.mapType=t.mapType,this.biasNode=t.biasNode,this}clone(){return new this.constructor().copy(this)}toJSON(){let t={};return t.intensity=this.intensity,t.bias=this.bias,t.normalBias=this.normalBias,t.radius=this.radius,t.blurSamples=this.blurSamples,t.mapSize=this.mapSize.toArray(),t.mapType=this.mapType,t.camera=this.camera.toJSON(!1).object,delete t.camera.matrix,t}},Ca=new k,Pa=new me,ti=new k,Fr=class extends qe{constructor(){super(),this.isCamera=!0,this.type="Camera",this.matrixWorldInverse=new Vt,this.projectionMatrix=new Vt,this.projectionMatrixInverse=new Vt,this.coordinateSystem=Dn,this._reversedDepth=!1}get reversedDepth(){return this._reversedDepth}copy(t,e){return super.copy(t,e),this.matrixWorldInverse.copy(t.matrixWorldInverse),this.projectionMatrix.copy(t.projectionMatrix),this.projectionMatrixInverse.copy(t.projectionMatrixInverse),this.coordinateSystem=t.coordinateSystem,this}getWorldDirection(t){return super.getWorldDirection(t).negate()}updateMatrixWorld(t){super.updateMatrixWorld(t),this.matrixWorld.decompose(Ca,Pa,ti),ti.x===1&&ti.y===1&&ti.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(Ca,Pa,ti.set(1,1,1)).invert()}updateWorldMatrix(t,e,n=!1){super.updateWorldMatrix(t,e,n),this.matrixWorld.decompose(Ca,Pa,ti),ti.x===1&&ti.y===1&&ti.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(Ca,Pa,ti.set(1,1,1)).invert()}clone(){return new this.constructor().copy(this)}},Oi=new k,Yh=new Ut,Zh=new Ut,ln=class extends Fr{constructor(t=50,e=1,n=.1,s=2e3){super(),this.isPerspectiveCamera=!0,this.type="PerspectiveCamera",this.fov=t,this.zoom=1,this.near=n,this.far=s,this.focus=10,this.aspect=e,this.view=null,this.filmGauge=35,this.filmOffset=0,this.updateProjectionMatrix()}copy(t,e){return super.copy(t,e),this.fov=t.fov,this.zoom=t.zoom,this.near=t.near,this.far=t.far,this.focus=t.focus,this.aspect=t.aspect,this.view=t.view===null?null:Object.assign({},t.view),this.filmGauge=t.filmGauge,this.filmOffset=t.filmOffset,this}setFocalLength(t){let e=.5*this.getFilmHeight()/t;this.fov=Bs*2*Math.atan(e),this.updateProjectionMatrix()}getFocalLength(){let t=Math.tan(gr*.5*this.fov);return .5*this.getFilmHeight()/t}getEffectiveFOV(){return Bs*2*Math.atan(Math.tan(gr*.5*this.fov)/this.zoom)}getFilmWidth(){return this.filmGauge*Math.min(this.aspect,1)}getFilmHeight(){return this.filmGauge/Math.max(this.aspect,1)}getViewBounds(t,e,n){Oi.set(-1,-1,.5).applyMatrix4(this.projectionMatrixInverse),e.set(Oi.x,Oi.y).multiplyScalar(-t/Oi.z),Oi.set(1,1,.5).applyMatrix4(this.projectionMatrixInverse),n.set(Oi.x,Oi.y).multiplyScalar(-t/Oi.z)}getViewSize(t,e){return this.getViewBounds(t,Yh,Zh),e.subVectors(Zh,Yh)}setViewOffset(t,e,n,s,r,a){this.aspect=t/e,this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=t,this.view.fullHeight=e,this.view.offsetX=n,this.view.offsetY=s,this.view.width=r,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let t=this.near,e=t*Math.tan(gr*.5*this.fov)/this.zoom,n=2*e,s=this.aspect*n,r=-.5*s,a=this.view;if(this.view!==null&&this.view.enabled){let c=a.fullWidth,l=a.fullHeight;r+=a.offsetX*s/c,e-=a.offsetY*n/l,s*=a.width/c,n*=a.height/l}let o=this.filmOffset;o!==0&&(r+=t*o/this.getFilmWidth()),this.projectionMatrix.makePerspective(r,r+s,e,e-n,t,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(t){let e=super.toJSON(t);return e.object.fov=this.fov,e.object.zoom=this.zoom,e.object.near=this.near,e.object.far=this.far,e.object.focus=this.focus,e.object.aspect=this.aspect,this.view!==null&&(e.object.view=Object.assign({},this.view)),e.object.filmGauge=this.filmGauge,e.object.filmOffset=this.filmOffset,e}};var Or=class extends Fr{constructor(t=-1,e=1,n=1,s=-1,r=.1,a=2e3){super(),this.isOrthographicCamera=!0,this.type="OrthographicCamera",this.zoom=1,this.view=null,this.left=t,this.right=e,this.top=n,this.bottom=s,this.near=r,this.far=a,this.updateProjectionMatrix()}copy(t,e){return super.copy(t,e),this.left=t.left,this.right=t.right,this.top=t.top,this.bottom=t.bottom,this.near=t.near,this.far=t.far,this.zoom=t.zoom,this.view=t.view===null?null:Object.assign({},t.view),this}setViewOffset(t,e,n,s,r,a){this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=t,this.view.fullHeight=e,this.view.offsetX=n,this.view.offsetY=s,this.view.width=r,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){let t=(this.right-this.left)/(2*this.zoom),e=(this.top-this.bottom)/(2*this.zoom),n=(this.right+this.left)/2,s=(this.top+this.bottom)/2,r=n-t,a=n+t,o=s+e,c=s-e;if(this.view!==null&&this.view.enabled){let l=(this.right-this.left)/this.view.fullWidth/this.zoom,h=(this.top-this.bottom)/this.view.fullHeight/this.zoom;r+=l*this.view.offsetX,a=r+l*this.view.width,o-=h*this.view.offsetY,c=o-h*this.view.height}this.projectionMatrix.makeOrthographic(r,a,o,c,this.near,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(t){let e=super.toJSON(t);return e.object.zoom=this.zoom,e.object.left=this.left,e.object.right=this.right,e.object.top=this.top,e.object.bottom=this.bottom,e.object.near=this.near,e.object.far=this.far,this.view!==null&&(e.object.view=Object.assign({},this.view)),e}},jc=class extends ho{constructor(){super(new Or(-5,5,5,-5,.5,500)),this.isDirectionalLightShadow=!0}},Br=class extends Nr{constructor(t,e){super(t,e),this.isDirectionalLight=!0,this.type="DirectionalLight",this.position.copy(qe.DEFAULT_UP),this.updateMatrix(),this.target=new qe,this.shadow=new jc}dispose(){super.dispose(),this.shadow.dispose()}copy(t){return super.copy(t),this.target=t.target.clone(),this.shadow=t.shadow.clone(),this}toJSON(t){let e=super.toJSON(t);return e.object.shadow=this.shadow.toJSON(),e.object.target=this.target.uuid,e}};var rs=class extends $t{constructor(){super(),this.isInstancedBufferGeometry=!0,this.type="InstancedBufferGeometry",this.instanceCount=1/0}copy(t){return super.copy(t),this.instanceCount=t.instanceCount,this}toJSON(){let t=super.toJSON();return t.instanceCount=this.instanceCount,t.isInstancedBufferGeometry=!0,t}};var Is=-90,Ls=1,qs=class extends qe{constructor(t,e,n){super(),this.type="CubeCamera",this.renderTarget=n,this.coordinateSystem=null,this.activeMipmapLevel=0;let s=new ln(Is,Ls,t,e);s.layers=this.layers,this.add(s);let r=new ln(Is,Ls,t,e);r.layers=this.layers,this.add(r);let a=new ln(Is,Ls,t,e);a.layers=this.layers,this.add(a);let o=new ln(Is,Ls,t,e);o.layers=this.layers,this.add(o);let c=new ln(Is,Ls,t,e);c.layers=this.layers,this.add(c);let l=new ln(Is,Ls,t,e);l.layers=this.layers,this.add(l)}updateCoordinateSystem(){let t=this.coordinateSystem,e=this.children.concat(),[n,s,r,a,o,c]=e;for(let l of e)this.remove(l);if(t===Dn)n.up.set(0,1,0),n.lookAt(1,0,0),s.up.set(0,1,0),s.lookAt(-1,0,0),r.up.set(0,0,-1),r.lookAt(0,1,0),a.up.set(0,0,1),a.lookAt(0,-1,0),o.up.set(0,1,0),o.lookAt(0,0,1),c.up.set(0,1,0),c.lookAt(0,0,-1);else if(t===Us)n.up.set(0,-1,0),n.lookAt(-1,0,0),s.up.set(0,-1,0),s.lookAt(1,0,0),r.up.set(0,0,1),r.lookAt(0,1,0),a.up.set(0,0,-1),a.lookAt(0,-1,0),o.up.set(0,-1,0),o.lookAt(0,0,1),c.up.set(0,-1,0),c.lookAt(0,0,-1);else throw new Error("THREE.CubeCamera.updateCoordinateSystem(): Invalid coordinate system: "+t);for(let l of e)this.add(l),l.updateMatrixWorld()}update(t,e){this.parent===null&&this.updateMatrixWorld();let{renderTarget:n,activeMipmapLevel:s}=this;this.coordinateSystem!==t.coordinateSystem&&(this.coordinateSystem=t.coordinateSystem,this.updateCoordinateSystem());let[r,a,o,c,l,h]=this.children,d=t.getRenderTarget(),f=t.getActiveCubeFace(),u=t.getActiveMipmapLevel(),p=t.xr.enabled;t.xr.enabled=!1;let v=n.texture.mipmapsAutoUpdate;n.texture.mipmapsAutoUpdate=!1;let g=!1;t.isWebGLRenderer===!0?g=t.state.buffers.depth.getReversed():g=t.reversedDepthBuffer,t.setRenderTarget(n,0,s),g&&t.autoClear===!1&&t.clearDepth(),t.render(e,r),t.setRenderTarget(n,1,s),g&&t.autoClear===!1&&t.clearDepth(),t.render(e,a),t.setRenderTarget(n,2,s),g&&t.autoClear===!1&&t.clearDepth(),t.render(e,o),t.setRenderTarget(n,3,s),g&&t.autoClear===!1&&t.clearDepth(),t.render(e,c),t.setRenderTarget(n,4,s),g&&t.autoClear===!1&&t.clearDepth(),t.render(e,l),n.texture.mipmapsAutoUpdate=v,t.setRenderTarget(n,5,s),g&&t.autoClear===!1&&t.clearDepth(),t.render(e,h),t.setRenderTarget(d,f,u),t.xr.enabled=p,n.texture.needsPMREMUpdate=!0}},uo=class extends ln{constructor(t=[]){super(),this.isArrayCamera=!0,this.isMultiViewCamera=!1,this.cameras=t,this.perCameraFrustumCulled=!1}};var Cl="\\[\\]\\.:\\/",tp=new RegExp("["+Cl+"]","g"),Pl="[^"+Cl+"]",ep="[^"+Cl.replace("\\.","")+"]",np=/((?:WC+[\/:])*)/.source.replace("WC",Pl),ip=/(WCOD+)?/.source.replace("WCOD",ep),sp=/(?:\.(WC+)(?:\[(.+)\])?)?/.source.replace("WC",Pl),rp=/\.(WC+)(?:\[(.+)\])?/.source.replace("WC",Pl),ap=new RegExp("^"+np+ip+sp+rp+"$"),op=["material","materials","bones","map"],Qc=class{constructor(t,e,n){let s=n||Me.parseTrackName(e);this._targetGroup=t,this._bindings=t.subscribe_(e,s)}getValue(t,e){this.bind();let n=this._targetGroup.nCachedObjects_,s=this._bindings[n];s!==void 0&&s.getValue(t,e)}setValue(t,e){let n=this._bindings;for(let s=this._targetGroup.nCachedObjects_,r=n.length;s!==r;++s)n[s].setValue(t,e)}bind(){let t=this._bindings;for(let e=this._targetGroup.nCachedObjects_,n=t.length;e!==n;++e)t[e].bind()}unbind(){let t=this._bindings;for(let e=this._targetGroup.nCachedObjects_,n=t.length;e!==n;++e)t[e].unbind()}},Me=class i{constructor(t,e,n){this.path=e,this.parsedPath=n||i.parseTrackName(e),this.node=i.findNode(t,this.parsedPath.nodeName),this.rootNode=t,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}static create(t,e,n){return t&&t.isAnimationObjectGroup?new i.Composite(t,e,n):new i(t,e,n)}static sanitizeNodeName(t){return t.replace(/\s/g,"_").replace(tp,"")}static parseTrackName(t){let e=ap.exec(t);if(e===null)throw new Error("THREE.PropertyBinding: Cannot parse trackName: "+t);let n={nodeName:e[2],objectName:e[3],objectIndex:e[4],propertyName:e[5],propertyIndex:e[6]},s=n.nodeName&&n.nodeName.lastIndexOf(".");if(s!==void 0&&s!==-1){let r=n.nodeName.substring(s+1);op.indexOf(r)!==-1&&(n.nodeName=n.nodeName.substring(0,s),n.objectName=r)}if(n.propertyName===null||n.propertyName.length===0)throw new Error("THREE.PropertyBinding: can not parse propertyName from trackName: "+t);return n}static findNode(t,e){if(e===void 0||e===""||e==="."||e===-1||e===t.name||e===t.uuid)return t;if(t.skeleton){let n=t.skeleton.getBoneByName(e);if(n!==void 0)return n}if(t.children){let n=function(r){for(let a=0;a<r.length;a++){let o=r[a];if(o.name===e||o.uuid===e)return o;let c=n(o.children);if(c)return c}return null},s=n(t.children);if(s)return s}return null}_getValue_unavailable(){}_setValue_unavailable(){}_getValue_direct(t,e){t[e]=this.targetObject[this.propertyName]}_getValue_array(t,e){let n=this.resolvedProperty;for(let s=0,r=n.length;s!==r;++s)t[e++]=n[s]}_getValue_arrayElement(t,e){t[e]=this.resolvedProperty[this.propertyIndex]}_getValue_toArray(t,e){this.resolvedProperty.toArray(t,e)}_setValue_direct(t,e){this.targetObject[this.propertyName]=t[e]}_setValue_direct_setNeedsUpdate(t,e){this.targetObject[this.propertyName]=t[e],this.targetObject.needsUpdate=!0}_setValue_direct_setMatrixWorldNeedsUpdate(t,e){this.targetObject[this.propertyName]=t[e],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_array(t,e){let n=this.resolvedProperty;for(let s=0,r=n.length;s!==r;++s)n[s]=t[e++]}_setValue_array_setNeedsUpdate(t,e){let n=this.resolvedProperty;for(let s=0,r=n.length;s!==r;++s)n[s]=t[e++];this.targetObject.needsUpdate=!0}_setValue_array_setMatrixWorldNeedsUpdate(t,e){let n=this.resolvedProperty;for(let s=0,r=n.length;s!==r;++s)n[s]=t[e++];this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_arrayElement(t,e){this.resolvedProperty[this.propertyIndex]=t[e]}_setValue_arrayElement_setNeedsUpdate(t,e){this.resolvedProperty[this.propertyIndex]=t[e],this.targetObject.needsUpdate=!0}_setValue_arrayElement_setMatrixWorldNeedsUpdate(t,e){this.resolvedProperty[this.propertyIndex]=t[e],this.targetObject.matrixWorldNeedsUpdate=!0}_setValue_fromArray(t,e){this.resolvedProperty.fromArray(t,e)}_setValue_fromArray_setNeedsUpdate(t,e){this.resolvedProperty.fromArray(t,e),this.targetObject.needsUpdate=!0}_setValue_fromArray_setMatrixWorldNeedsUpdate(t,e){this.resolvedProperty.fromArray(t,e),this.targetObject.matrixWorldNeedsUpdate=!0}_getValue_unbound(t,e){this.bind(),this.getValue(t,e)}_setValue_unbound(t,e){this.bind(),this.setValue(t,e)}bind(){let t=this.node,e=this.parsedPath,n=e.objectName,s=e.propertyName,r=e.propertyIndex;if(t||(t=i.findNode(this.rootNode,e.nodeName),this.node=t),this.getValue=this._getValue_unavailable,this.setValue=this._setValue_unavailable,!t){zt("PropertyBinding: No target node found for track: "+this.path+".");return}if(n){let l=e.objectIndex;switch(n){case"materials":if(!t.material){Wt("PropertyBinding: Can not bind to material as node does not have a material.",this);return}if(!t.material.materials){Wt("PropertyBinding: Can not bind to material.materials as node.material does not have a materials array.",this);return}t=t.material.materials;break;case"bones":if(!t.skeleton){Wt("PropertyBinding: Can not bind to bones as node does not have a skeleton.",this);return}t=t.skeleton.bones;for(let h=0;h<t.length;h++)if(t[h].name===l){l=h;break}break;case"map":if("map"in t){t=t.map;break}if(!t.material){Wt("PropertyBinding: Can not bind to material as node does not have a material.",this);return}if(!t.material.map){Wt("PropertyBinding: Can not bind to material.map as node.material does not have a map.",this);return}t=t.material.map;break;default:if(t[n]===void 0){Wt("PropertyBinding: Can not bind to objectName of node undefined.",this);return}t=t[n]}if(l!==void 0){if(t[l]===void 0){Wt("PropertyBinding: Trying to bind to objectIndex of objectName, but is undefined.",this,t);return}t=t[l]}}let a=t[s];if(a===void 0){let l=e.nodeName;Wt("PropertyBinding: Trying to update property for track: "+l+"."+s+" but it wasn't found.",t);return}let o=this.Versioning.None;this.targetObject=t,t.isMaterial===!0?o=this.Versioning.NeedsUpdate:t.isObject3D===!0&&(o=this.Versioning.MatrixWorldNeedsUpdate);let c=this.BindingType.Direct;if(r!==void 0){if(s==="morphTargetInfluences"){if(!t.geometry){Wt("PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.",this);return}if(!t.geometry.morphAttributes){Wt("PropertyBinding: Can not bind to morphTargetInfluences because node does not have a geometry.morphAttributes.",this);return}t.morphTargetDictionary[r]!==void 0&&(r=t.morphTargetDictionary[r])}c=this.BindingType.ArrayElement,this.resolvedProperty=a,this.propertyIndex=r}else a.fromArray!==void 0&&a.toArray!==void 0?(c=this.BindingType.HasFromToArray,this.resolvedProperty=a):Array.isArray(a)?(c=this.BindingType.EntireArray,this.resolvedProperty=a):this.propertyName=s;this.getValue=this.GetterByBindingType[c],this.setValue=this.SetterByBindingTypeAndVersioning[c][o]}unbind(){this.node=null,this.getValue=this._getValue_unbound,this.setValue=this._setValue_unbound}};Me.Composite=Qc;Me.prototype.BindingType={Direct:0,EntireArray:1,ArrayElement:2,HasFromToArray:3};Me.prototype.Versioning={None:0,NeedsUpdate:1,MatrixWorldNeedsUpdate:2};Me.prototype.GetterByBindingType=[Me.prototype._getValue_direct,Me.prototype._getValue_array,Me.prototype._getValue_arrayElement,Me.prototype._getValue_toArray];Me.prototype.SetterByBindingTypeAndVersioning=[[Me.prototype._setValue_direct,Me.prototype._setValue_direct_setNeedsUpdate,Me.prototype._setValue_direct_setMatrixWorldNeedsUpdate],[Me.prototype._setValue_array,Me.prototype._setValue_array_setNeedsUpdate,Me.prototype._setValue_array_setMatrixWorldNeedsUpdate],[Me.prototype._setValue_arrayElement,Me.prototype._setValue_arrayElement_setNeedsUpdate,Me.prototype._setValue_arrayElement_setMatrixWorldNeedsUpdate],[Me.prototype._setValue_fromArray,Me.prototype._setValue_fromArray_setNeedsUpdate,Me.prototype._setValue_fromArray_setMatrixWorldNeedsUpdate]];var K_=new Float32Array(1);var $h=new Vt,ai=class{constructor(t,e,n=0,s=1/0){this.ray=new ss(t,e),this.near=n,this.far=s,this.camera=null,this.layers=new Hs,this.params={Mesh:{},Line:{threshold:1},LOD:{},Points:{threshold:1},Sprite:{}}}set(t,e){this.ray.set(t,e)}setFromCamera(t,e){e.isPerspectiveCamera?(this.ray.origin.setFromMatrixPosition(e.matrixWorld),this.ray.direction.set(t.x,t.y,.5).unproject(e).sub(this.ray.origin).normalize(),this.camera=e):e.isOrthographicCamera?(this.ray.origin.set(t.x,t.y,e.projectionMatrix.elements[14]).unproject(e),this.ray.direction.set(0,0,-1).transformDirection(e.matrixWorld),this.camera=e):Wt("Raycaster: Unsupported camera type: "+e.type)}setFromXRController(t){return $h.identity().extractRotation(t.matrixWorld),this.ray.origin.setFromMatrixPosition(t.matrixWorld),this.ray.direction.set(0,0,-1).applyMatrix4($h),this}intersectObject(t,e=!0,n=[]){return tl(t,this,n,e),n.sort(Jh),n}intersectObjects(t,e=!0,n=[]){for(let s=0,r=t.length;s<r;s++)tl(t[s],this,n,e);return n.sort(Jh),n}};function Jh(i,t){return i.distance-t.distance}function tl(i,t,e,n){let s=!0;if(i.layers.test(t.layers)&&i.raycast(t,e)===!1&&(s=!1),s===!0&&n===!0){let r=i.children;for(let a=0,o=r.length;a<o;a++)tl(r[a],t,e,!0)}}var zr=class{constructor(t=!0){this.autoStart=t,this.startTime=0,this.oldTime=0,this.elapsedTime=0,this.running=!1,zt("Clock: This module has been deprecated. Please use THREE.Timer instead.")}start(){this.startTime=performance.now(),this.oldTime=this.startTime,this.elapsedTime=0,this.running=!0}stop(){this.getElapsedTime(),this.running=!1,this.autoStart=!1}getElapsedTime(){return this.getDelta(),this.elapsedTime}getDelta(){let t=0;if(this.autoStart&&!this.running)return this.start(),0;if(this.running){let e=performance.now();t=(e-this.oldTime)/1e3,this.oldTime=e,this.elapsedTime+=t}return t}};var el=class{static{this.prototype.isMatrix2=!0}constructor(t,e,n,s){this.elements=[1,0,0,1],t!==void 0&&this.set(t,e,n,s)}identity(){return this.set(1,0,0,1),this}fromArray(t,e=0){for(let n=0;n<4;n++)this.elements[n]=t[n+e];return this}set(t,e,n,s){let r=this.elements;return r[0]=t,r[2]=e,r[1]=n,r[3]=s,this}};function Il(i,t,e,n){let s=cp(n);switch(e){case _l:return i*t;case Wi:return i*t/s.components*s.byteLength;case yo:return i*t/s.components*s.byteLength;case Xi:return i*t*2/s.components*s.byteLength;case Mo:return i*t*2/s.components*s.byteLength;case vl:return i*t*3/s.components*s.byteLength;case Jn:return i*t*4/s.components*s.byteLength;case So:return i*t*4/s.components*s.byteLength;case Gr:case Vr:return Math.floor((i+3)/4)*Math.floor((t+3)/4)*8;case Wr:case Xr:return Math.floor((i+3)/4)*Math.floor((t+3)/4)*16;case wo:case To:return Math.max(i,16)*Math.max(t,8)/4;case Eo:case bo:return Math.max(i,8)*Math.max(t,8)/2;case Ao:case Ro:case Po:case Io:return Math.floor((i+3)/4)*Math.floor((t+3)/4)*8;case Co:case qr:case Lo:return Math.floor((i+3)/4)*Math.floor((t+3)/4)*16;case Do:return Math.floor((i+3)/4)*Math.floor((t+3)/4)*16;case No:return Math.floor((i+4)/5)*Math.floor((t+3)/4)*16;case Uo:return Math.floor((i+4)/5)*Math.floor((t+4)/5)*16;case Fo:return Math.floor((i+5)/6)*Math.floor((t+4)/5)*16;case Oo:return Math.floor((i+5)/6)*Math.floor((t+5)/6)*16;case Bo:return Math.floor((i+7)/8)*Math.floor((t+4)/5)*16;case zo:return Math.floor((i+7)/8)*Math.floor((t+5)/6)*16;case Ho:return Math.floor((i+7)/8)*Math.floor((t+7)/8)*16;case ko:return Math.floor((i+9)/10)*Math.floor((t+4)/5)*16;case Go:return Math.floor((i+9)/10)*Math.floor((t+5)/6)*16;case Vo:return Math.floor((i+9)/10)*Math.floor((t+7)/8)*16;case Wo:return Math.floor((i+9)/10)*Math.floor((t+9)/10)*16;case Xo:return Math.floor((i+11)/12)*Math.floor((t+9)/10)*16;case qo:return Math.floor((i+11)/12)*Math.floor((t+11)/12)*16;case Yo:case Zo:case $o:return Math.ceil(i/4)*Math.ceil(t/4)*16;case Jo:case Ko:return Math.ceil(i/4)*Math.ceil(t/4)*8;case Yr:case jo:return Math.ceil(i/4)*Math.ceil(t/4)*16}throw new Error(`Unable to determine texture byte length for ${e} format.`)}function cp(i){switch(i){case sn:case pl:return{byteLength:1,components:1};case $s:case ml:case Sn:return{byteLength:2,components:1};case _o:case vo:return{byteLength:2,components:4};case $n:case xo:case Fn:return{byteLength:4,components:1};case gl:case xl:return{byteLength:4,components:3}}throw new Error(`THREE.TextureUtils: Unknown texture type ${i}.`)}typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("register",{detail:{revision:"187"}}));typeof window<"u"&&(window.__THREE__?zt("WARNING: Multiple instances of Three.js being imported."):window.__THREE__="187");function ad(){let i=null,t=!1,e=null,n=null;function s(r,a){n=i.requestAnimationFrame(s),e(r,a)}return{start:function(){t!==!0&&e!==null&&i!==null&&(n=i.requestAnimationFrame(s),t=!0)},stop:function(){i!==null&&i.cancelAnimationFrame(n),t=!1},setAnimationLoop:function(r){e=r},setContext:function(r){i=r}}}function hp(i){let t=new WeakMap;function e(o,c){let l=o.array,h=o.usage,d=l.byteLength,f=i.createBuffer();i.bindBuffer(c,f),i.bufferData(c,l,h),o.onUploadCallback();let u;if(l instanceof Float32Array)u=i.FLOAT;else if(typeof Float16Array<"u"&&l instanceof Float16Array)u=i.HALF_FLOAT;else if(l instanceof Uint16Array)o.isFloat16BufferAttribute?u=i.HALF_FLOAT:u=i.UNSIGNED_SHORT;else if(l instanceof Int16Array)u=i.SHORT;else if(l instanceof Uint32Array)u=i.UNSIGNED_INT;else if(l instanceof Int32Array)u=i.INT;else if(l instanceof Int8Array)u=i.BYTE;else if(l instanceof Uint8Array)u=i.UNSIGNED_BYTE;else if(l instanceof Uint8ClampedArray)u=i.UNSIGNED_BYTE;else throw new Error("THREE.WebGLAttributes: Unsupported buffer data format: "+l);return{buffer:f,type:u,bytesPerElement:l.BYTES_PER_ELEMENT,version:o.version,size:d}}function n(o,c,l){let h=c.array,d=c.updateRanges;if(i.bindBuffer(l,o),d.length===0)i.bufferSubData(l,0,h);else{d.sort((u,p)=>u.start-p.start);let f=0;for(let u=1;u<d.length;u++){let p=d[f],v=d[u];v.start<=p.start+p.count+1?p.count=Math.max(p.count,v.start+v.count-p.start):(++f,d[f]=v)}d.length=f+1;for(let u=0,p=d.length;u<p;u++){let v=d[u];i.bufferSubData(l,v.start*h.BYTES_PER_ELEMENT,h,v.start,v.count)}c.clearUpdateRanges()}c.onUploadCallback()}function s(o){return o.isInterleavedBufferAttribute&&(o=o.data),t.get(o)}function r(o){o.isInterleavedBufferAttribute&&(o=o.data);let c=t.get(o);c&&(i.deleteBuffer(c.buffer),t.delete(o))}function a(o,c){if(o.isInterleavedBufferAttribute&&(o=o.data),o.isGLBufferAttribute){let h=t.get(o);(!h||h.version<o.version)&&t.set(o,{buffer:o.buffer,type:o.type,bytesPerElement:o.elementSize,version:o.version});return}let l=t.get(o);if(l===void 0)t.set(o,e(o,c));else if(l.version<o.version){if(l.size!==o.array.byteLength)throw new Error("THREE.WebGLAttributes: The size of the buffer attribute's array buffer does not match the original size. Resizing buffer attributes is not supported.");n(l.buffer,o,c),l.version=o.version}}return{get:s,remove:r,update:a}}var up=`#ifdef USE_ALPHAHASH
	if ( diffuseColor.a < getAlphaHashThreshold( vPosition ) ) discard;
#endif`,dp=`#ifdef USE_ALPHAHASH
	const float ALPHA_HASH_SCALE = 0.05;
	float hash2D( vec2 value ) {
		return fract( 1.0e4 * sin( 17.0 * value.x + 0.1 * value.y ) * ( 0.1 + abs( sin( 13.0 * value.y + value.x ) ) ) );
	}
	float hash3D( vec3 value ) {
		return hash2D( vec2( hash2D( value.xy ), value.z ) );
	}
	float getAlphaHashThreshold( vec3 position ) {
		float maxDeriv = max(
			length( dFdx( position.xyz ) ),
			length( dFdy( position.xyz ) )
		);
		float pixScale = 1.0 / ( ALPHA_HASH_SCALE * maxDeriv );
		vec2 pixScales = vec2(
			exp2( floor( log2( pixScale ) ) ),
			exp2( ceil( log2( pixScale ) ) )
		);
		vec2 alpha = vec2(
			hash3D( floor( pixScales.x * position.xyz ) ),
			hash3D( floor( pixScales.y * position.xyz ) )
		);
		float lerpFactor = fract( log2( pixScale ) );
		float x = ( 1.0 - lerpFactor ) * alpha.x + lerpFactor * alpha.y;
		float a = min( lerpFactor, 1.0 - lerpFactor );
		vec3 cases = vec3(
			x * x / ( 2.0 * a * ( 1.0 - a ) ),
			( x - 0.5 * a ) / ( 1.0 - a ),
			1.0 - ( ( 1.0 - x ) * ( 1.0 - x ) / ( 2.0 * a * ( 1.0 - a ) ) )
		);
		float threshold = ( x < ( 1.0 - a ) )
			? ( ( x < a ) ? cases.x : cases.y )
			: cases.z;
		return clamp( threshold , 1.0e-6, 1.0 );
	}
#endif`,fp=`#ifdef USE_ALPHAMAP
	diffuseColor.a *= texture2D( alphaMap, vAlphaMapUv ).g;
#endif`,pp=`#ifdef USE_ALPHAMAP
	uniform sampler2D alphaMap;
#endif`,mp=`#ifdef USE_ALPHATEST
	#ifdef ALPHA_TO_COVERAGE
	diffuseColor.a = smoothstep( alphaTest, alphaTest + fwidth( diffuseColor.a ), diffuseColor.a );
	if ( diffuseColor.a == 0.0 ) discard;
	#else
	if ( diffuseColor.a < alphaTest ) discard;
	#endif
#endif`,gp=`#ifdef USE_ALPHATEST
	uniform float alphaTest;
#endif`,xp=`#ifdef USE_AOMAP
	float ambientOcclusion = ( texture2D( aoMap, vAoMapUv ).r - 1.0 ) * aoMapIntensity + 1.0;
	reflectedLight.indirectDiffuse *= ambientOcclusion;
	#if defined( USE_CLEARCOAT ) 
		clearcoatSpecularIndirect *= ambientOcclusion;
	#endif
	#if defined( USE_SHEEN ) 
		sheenSpecularIndirect *= ambientOcclusion;
	#endif
	#if defined( USE_ENVMAP ) && defined( STANDARD )
		float dotNV = saturate( dot( geometryNormal, geometryViewDir ) );
		reflectedLight.indirectSpecular *= computeSpecularOcclusion( dotNV, ambientOcclusion, material.roughness );
	#endif
#endif`,_p=`#ifdef USE_AOMAP
	uniform sampler2D aoMap;
	uniform float aoMapIntensity;
#endif`,vp=`#ifdef USE_BATCHING
	#if ! defined( GL_ANGLE_multi_draw )
	#define gl_DrawID _gl_DrawID
	uniform int _gl_DrawID;
	#endif
	uniform highp sampler2D batchingTexture;
	uniform highp usampler2D batchingIdTexture;
	mat4 getBatchingMatrix( const in float i ) {
		int size = textureSize( batchingTexture, 0 ).x;
		int j = int( i ) * 4;
		int x = j % size;
		int y = j / size;
		vec4 v1 = texelFetch( batchingTexture, ivec2( x, y ), 0 );
		vec4 v2 = texelFetch( batchingTexture, ivec2( x + 1, y ), 0 );
		vec4 v3 = texelFetch( batchingTexture, ivec2( x + 2, y ), 0 );
		vec4 v4 = texelFetch( batchingTexture, ivec2( x + 3, y ), 0 );
		return mat4( v1, v2, v3, v4 );
	}
	float getIndirectIndex( const in int i ) {
		int size = textureSize( batchingIdTexture, 0 ).x;
		int x = i % size;
		int y = i / size;
		return float( texelFetch( batchingIdTexture, ivec2( x, y ), 0 ).r );
	}
#endif
#ifdef USE_BATCHING_COLOR
	uniform sampler2D batchingColorTexture;
	vec4 getBatchingColor( const in float i ) {
		int size = textureSize( batchingColorTexture, 0 ).x;
		int j = int( i );
		int x = j % size;
		int y = j / size;
		return texelFetch( batchingColorTexture, ivec2( x, y ), 0 );
	}
#endif`,yp=`#ifdef USE_BATCHING
	mat4 batchingMatrix = getBatchingMatrix( getIndirectIndex( gl_DrawID ) );
#endif`,Mp=`vec3 transformed = vec3( position );
#ifdef USE_ALPHAHASH
	vPosition = vec3( position );
#endif`,Sp=`vec3 objectNormal = vec3( normal );
#ifdef USE_TANGENT
	vec3 objectTangent = vec3( tangent.xyz );
#endif`,Ep=`float G_BlinnPhong_Implicit( ) {
	return 0.25;
}
float D_BlinnPhong( const in float shininess, const in float dotNH ) {
	return RECIPROCAL_PI * ( shininess * 0.5 + 1.0 ) * pow( dotNH, shininess );
}
vec3 BRDF_BlinnPhong( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in vec3 specularColor, const in float shininess ) {
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNH = saturate( dot( normal, halfDir ) );
	float dotVH = saturate( dot( viewDir, halfDir ) );
	vec3 F = F_Schlick( specularColor, 1.0, dotVH );
	float G = G_BlinnPhong_Implicit( );
	float D = D_BlinnPhong( shininess, dotNH );
	return F * ( G * D );
} // validated`,wp=`#ifdef USE_IRIDESCENCE
	const mat3 XYZ_TO_REC709 = mat3(
		 3.2404542, -0.9692660,  0.0556434,
		-1.5371385,  1.8760108, -0.2040259,
		-0.4985314,  0.0415560,  1.0572252
	);
	vec3 Fresnel0ToIor( vec3 fresnel0 ) {
		vec3 sqrtF0 = sqrt( fresnel0 );
		return ( vec3( 1.0 ) + sqrtF0 ) / ( vec3( 1.0 ) - sqrtF0 );
	}
	vec3 IorToFresnel0( vec3 transmittedIor, float incidentIor ) {
		return pow2( ( transmittedIor - vec3( incidentIor ) ) / ( transmittedIor + vec3( incidentIor ) ) );
	}
	float IorToFresnel0( float transmittedIor, float incidentIor ) {
		return pow2( ( transmittedIor - incidentIor ) / ( transmittedIor + incidentIor ));
	}
	vec3 evalSensitivity( float OPD, vec3 shift ) {
		float phase = 2.0 * PI * OPD * 1.0e-9;
		vec3 val = vec3( 5.4856e-13, 4.4201e-13, 5.2481e-13 );
		vec3 pos = vec3( 1.6810e+06, 1.7953e+06, 2.2084e+06 );
		vec3 var = vec3( 4.3278e+09, 9.3046e+09, 6.6121e+09 );
		vec3 xyz = val * sqrt( 2.0 * PI * var ) * cos( pos * phase + shift ) * exp( - pow2( phase ) * var );
		xyz.x += 9.7470e-14 * sqrt( 2.0 * PI * 4.5282e+09 ) * cos( 2.2399e+06 * phase + shift[ 0 ] ) * exp( - 4.5282e+09 * pow2( phase ) );
		xyz /= 1.0685e-7;
		vec3 rgb = XYZ_TO_REC709 * xyz;
		return rgb;
	}
	vec3 evalIridescence( float outsideIOR, float eta2, float cosTheta1, float thinFilmThickness, vec3 baseF0 ) {
		vec3 I;
		float iridescenceIOR = mix( outsideIOR, eta2, smoothstep( 0.0, 0.03, thinFilmThickness ) );
		float sinTheta2Sq = pow2( outsideIOR / iridescenceIOR ) * ( 1.0 - pow2( cosTheta1 ) );
		float cosTheta2Sq = 1.0 - sinTheta2Sq;
		if ( cosTheta2Sq < 0.0 ) {
			return vec3( 1.0 );
		}
		float cosTheta2 = sqrt( cosTheta2Sq );
		float R0 = IorToFresnel0( iridescenceIOR, outsideIOR );
		float R12 = F_Schlick( R0, 1.0, cosTheta1 );
		float T121 = 1.0 - R12;
		float phi12 = 0.0;
		if ( iridescenceIOR < outsideIOR ) phi12 = PI;
		float phi21 = PI - phi12;
		vec3 baseIOR = Fresnel0ToIor( clamp( baseF0, 0.0, 0.9999 ) );		vec3 R1 = IorToFresnel0( baseIOR, iridescenceIOR );
		vec3 R23 = F_Schlick( R1, 1.0, cosTheta2 );
		vec3 phi23 = vec3( 0.0 );
		if ( baseIOR[ 0 ] < iridescenceIOR ) phi23[ 0 ] = PI;
		if ( baseIOR[ 1 ] < iridescenceIOR ) phi23[ 1 ] = PI;
		if ( baseIOR[ 2 ] < iridescenceIOR ) phi23[ 2 ] = PI;
		float OPD = 2.0 * iridescenceIOR * thinFilmThickness * cosTheta2;
		vec3 phi = vec3( phi21 ) + phi23;
		vec3 R123 = clamp( R12 * R23, 1e-5, 0.9999 );
		vec3 r123 = sqrt( R123 );
		vec3 Rs = pow2( T121 ) * R23 / ( vec3( 1.0 ) - R123 );
		vec3 C0 = R12 + Rs;
		I = C0;
		vec3 Cm = Rs - T121;
		for ( int m = 1; m <= 2; ++ m ) {
			Cm *= r123;
			vec3 Sm = 2.0 * evalSensitivity( float( m ) * OPD, float( m ) * phi );
			I += Cm * Sm;
		}
		return max( I, vec3( 0.0 ) );
	}
#endif`,bp=`#ifdef USE_BUMPMAP
	uniform sampler2D bumpMap;
	uniform float bumpScale;
	vec2 dHdxy_fwd() {
		vec2 dSTdx = dFdx( vBumpMapUv );
		vec2 dSTdy = dFdy( vBumpMapUv );
		float Hll = bumpScale * texture2D( bumpMap, vBumpMapUv ).x;
		float dBx = bumpScale * texture2D( bumpMap, vBumpMapUv + dSTdx ).x - Hll;
		float dBy = bumpScale * texture2D( bumpMap, vBumpMapUv + dSTdy ).x - Hll;
		return vec2( dBx, dBy );
	}
	vec3 perturbNormalArb( vec3 surf_pos, vec3 surf_norm, vec2 dHdxy, float faceDirection ) {
		vec3 vSigmaX = normalize( dFdx( surf_pos.xyz ) );
		vec3 vSigmaY = normalize( dFdy( surf_pos.xyz ) );
		vec3 vN = surf_norm;
		vec3 R1 = cross( vSigmaY, vN );
		vec3 R2 = cross( vN, vSigmaX );
		float fDet = dot( vSigmaX, R1 ) * faceDirection;
		vec3 vGrad = sign( fDet ) * ( dHdxy.x * R1 + dHdxy.y * R2 );
		return normalize( abs( fDet ) * surf_norm - vGrad );
	}
#endif`,Tp=`#if NUM_CLIPPING_PLANES > 0
	vec4 plane;
	#ifdef ALPHA_TO_COVERAGE
		float distanceToPlane, distanceGradient;
		float clipOpacity = 1.0;
		#pragma unroll_loop_start
		for ( int i = 0; i < UNION_CLIPPING_PLANES; i ++ ) {
			plane = clippingPlanes[ i ];
			distanceToPlane = - dot( vClipPosition, plane.xyz ) + plane.w;
			distanceGradient = fwidth( distanceToPlane ) / 2.0;
			clipOpacity *= smoothstep( - distanceGradient, distanceGradient, distanceToPlane );
			if ( clipOpacity == 0.0 ) discard;
		}
		#pragma unroll_loop_end
		#if UNION_CLIPPING_PLANES < NUM_CLIPPING_PLANES
			float unionClipOpacity = 1.0;
			#pragma unroll_loop_start
			for ( int i = UNION_CLIPPING_PLANES; i < NUM_CLIPPING_PLANES; i ++ ) {
				plane = clippingPlanes[ i ];
				distanceToPlane = - dot( vClipPosition, plane.xyz ) + plane.w;
				distanceGradient = fwidth( distanceToPlane ) / 2.0;
				unionClipOpacity *= 1.0 - smoothstep( - distanceGradient, distanceGradient, distanceToPlane );
			}
			#pragma unroll_loop_end
			clipOpacity *= 1.0 - unionClipOpacity;
		#endif
		diffuseColor.a *= clipOpacity;
		if ( diffuseColor.a == 0.0 ) discard;
	#else
		#pragma unroll_loop_start
		for ( int i = 0; i < UNION_CLIPPING_PLANES; i ++ ) {
			plane = clippingPlanes[ i ];
			if ( dot( vClipPosition, plane.xyz ) > plane.w ) discard;
		}
		#pragma unroll_loop_end
		#if UNION_CLIPPING_PLANES < NUM_CLIPPING_PLANES
			bool clipped = true;
			#pragma unroll_loop_start
			for ( int i = UNION_CLIPPING_PLANES; i < NUM_CLIPPING_PLANES; i ++ ) {
				plane = clippingPlanes[ i ];
				clipped = ( dot( vClipPosition, plane.xyz ) > plane.w ) && clipped;
			}
			#pragma unroll_loop_end
			if ( clipped ) discard;
		#endif
	#endif
#endif`,Ap=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
	uniform vec4 clippingPlanes[ NUM_CLIPPING_PLANES ];
#endif`,Rp=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
#endif`,Cp=`#if NUM_CLIPPING_PLANES > 0
	vClipPosition = - mvPosition.xyz;
#endif`,Pp=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	diffuseColor *= vColor;
#endif`,Ip=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	varying vec4 vColor;
#endif`,Lp=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
	varying vec4 vColor;
#endif`,Dp=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
	vColor = vec4( 1.0 );
#endif
#ifdef USE_COLOR_ALPHA
	vColor *= color;
#elif defined( USE_COLOR )
	vColor.rgb *= color;
#endif
#ifdef USE_INSTANCING_COLOR
	vColor.rgb *= instanceColor.rgb;
#endif
#ifdef USE_BATCHING_COLOR
	vColor *= getBatchingColor( getIndirectIndex( gl_DrawID ) );
#endif`,Np=`#define PI 3.141592653589793
#define PI2 6.283185307179586
#define PI_HALF 1.5707963267948966
#define RECIPROCAL_PI 0.3183098861837907
#define RECIPROCAL_PI2 0.15915494309189535
#define EPSILON 1e-6
#ifndef saturate
#define saturate( a ) clamp( a, 0.0, 1.0 )
#endif
#define whiteComplement( a ) ( 1.0 - saturate( a ) )
float pow2( const in float x ) { return x*x; }
vec3 pow2( const in vec3 x ) { return x*x; }
float pow3( const in float x ) { return x*x*x; }
float pow4( const in float x ) { float x2 = x*x; return x2*x2; }
float max3( const in vec3 v ) { return max( max( v.x, v.y ), v.z ); }
float average( const in vec3 v ) { return dot( v, vec3( 0.3333333 ) ); }
highp float rand( const in vec2 uv ) {
	const highp float a = 12.9898, b = 78.233, c = 43758.5453;
	highp float dt = dot( uv.xy, vec2( a,b ) ), sn = mod( dt, PI );
	return fract( sin( sn ) * c );
}
#ifdef HIGH_PRECISION
	float precisionSafeLength( vec3 v ) { return length( v ); }
#else
	float precisionSafeLength( vec3 v ) {
		float maxComponent = max3( abs( v ) );
		return length( v / maxComponent ) * maxComponent;
	}
#endif
struct IncidentLight {
	vec3 color;
	vec3 direction;
	bool visible;
};
struct ReflectedLight {
	vec3 directDiffuse;
	vec3 directSpecular;
	vec3 indirectDiffuse;
	vec3 indirectSpecular;
};
#ifdef USE_ALPHAHASH
	varying vec3 vPosition;
#endif
vec3 transformDirection( in vec3 dir, in mat4 matrix ) {
	return normalize( ( matrix * vec4( dir, 0.0 ) ).xyz );
}
#define inverseTransformDirection transformDirectionByInverseViewMatrix
vec3 transformNormalByInverseViewMatrix( in vec3 normal, in mat4 viewMatrix ) {
	return normalize( ( vec4( normal, 0.0 ) * viewMatrix ).xyz );
}
vec3 transformDirectionByInverseViewMatrix( in vec3 dir, in mat4 viewMatrix ) {
	return normalize( ( vec4( dir, 0.0 ) * viewMatrix ).xyz );
}
bool isPerspectiveMatrix( mat4 m ) {
	return m[ 2 ][ 3 ] == - 1.0;
}
vec2 equirectUv( in vec3 dir ) {
	float u = atan( dir.z, dir.x ) * RECIPROCAL_PI2 + 0.5;
	float v = asin( clamp( dir.y, - 1.0, 1.0 ) ) * RECIPROCAL_PI + 0.5;
	return vec2( u, v );
}
vec3 BRDF_Lambert( const in vec3 diffuseColor ) {
	return RECIPROCAL_PI * diffuseColor;
}
vec3 F_Schlick( const in vec3 f0, const in float f90, const in float dotVH ) {
	float fresnel = exp2( ( - 5.55473 * dotVH - 6.98316 ) * dotVH );
	return f0 * ( 1.0 - fresnel ) + ( f90 * fresnel );
}
float F_Schlick( const in float f0, const in float f90, const in float dotVH ) {
	float fresnel = exp2( ( - 5.55473 * dotVH - 6.98316 ) * dotVH );
	return f0 * ( 1.0 - fresnel ) + ( f90 * fresnel );
} // validated`,Up=`vec3 transformedNormal = objectNormal;
#ifdef USE_TANGENT
	vec3 transformedTangent = objectTangent;
#endif
#ifdef USE_BATCHING
	mat3 bm = mat3( batchingMatrix );
	transformedNormal /= vec3( dot( bm[ 0 ], bm[ 0 ] ), dot( bm[ 1 ], bm[ 1 ] ), dot( bm[ 2 ], bm[ 2 ] ) );
	transformedNormal = bm * transformedNormal;
	#ifdef USE_TANGENT
		transformedTangent = bm * transformedTangent;
	#endif
#endif
#ifdef USE_INSTANCING
	mat3 im = mat3( instanceMatrix );
	transformedNormal /= vec3( dot( im[ 0 ], im[ 0 ] ), dot( im[ 1 ], im[ 1 ] ), dot( im[ 2 ], im[ 2 ] ) );
	transformedNormal = im * transformedNormal;
	#ifdef USE_TANGENT
		transformedTangent = im * transformedTangent;
	#endif
#endif
transformedNormal = normalMatrix * transformedNormal;
#ifdef FLIP_SIDED
	transformedNormal = - transformedNormal;
#endif
#ifdef USE_TANGENT
	transformedTangent = ( modelViewMatrix * vec4( transformedTangent, 0.0 ) ).xyz;
#endif`,Fp=`#ifdef USE_DISPLACEMENTMAP
	uniform sampler2D displacementMap;
	uniform float displacementScale;
	uniform float displacementBias;
#endif`,Op=`#ifdef USE_DISPLACEMENTMAP
	transformed += normalize( objectNormal ) * ( texture2D( displacementMap, vDisplacementMapUv ).x * displacementScale + displacementBias );
#endif`,Bp=`#ifdef USE_EMISSIVEMAP
	vec4 emissiveColor = texture2D( emissiveMap, vEmissiveMapUv );
	#ifdef DECODE_VIDEO_TEXTURE_EMISSIVE
		emissiveColor = sRGBTransferEOTF( emissiveColor );
	#endif
	totalEmissiveRadiance *= emissiveColor.rgb;
#endif`,zp=`#ifdef USE_EMISSIVEMAP
	uniform sampler2D emissiveMap;
#endif`,Hp="gl_FragColor = linearToOutputTexel( gl_FragColor );",kp=`vec4 LinearTransferOETF( in vec4 value ) {
	return value;
}
vec4 sRGBTransferEOTF( in vec4 value ) {
	return vec4( mix( pow( value.rgb * 0.9478672986 + vec3( 0.0521327014 ), vec3( 2.4 ) ), value.rgb * 0.0773993808, vec3( lessThanEqual( value.rgb, vec3( 0.04045 ) ) ) ), value.a );
}
vec4 sRGBTransferOETF( in vec4 value ) {
	return vec4( mix( pow( value.rgb, vec3( 0.41666 ) ) * 1.055 - vec3( 0.055 ), value.rgb * 12.92, vec3( lessThanEqual( value.rgb, vec3( 0.0031308 ) ) ) ), value.a );
}`,Gp=`#ifdef USE_ENVMAP
	#ifdef ENV_WORLDPOS
		vec3 cameraToFrag;
		if ( isOrthographic ) {
			cameraToFrag = normalize( vec3( - viewMatrix[ 0 ][ 2 ], - viewMatrix[ 1 ][ 2 ], - viewMatrix[ 2 ][ 2 ] ) );
		} else {
			cameraToFrag = normalize( vWorldPosition - cameraPosition );
		}
		vec3 worldNormal = transformNormalByInverseViewMatrix( normal, viewMatrix );
		#ifdef ENVMAP_MODE_REFLECTION
			vec3 reflectVec = reflect( cameraToFrag, worldNormal );
		#else
			vec3 reflectVec = refract( cameraToFrag, worldNormal, refractionRatio );
		#endif
	#else
		vec3 reflectVec = vReflect;
	#endif
	#ifdef ENVMAP_TYPE_CUBE
		vec4 envColor = textureCube( envMap, envMapRotation * reflectVec );
		#ifdef ENVMAP_BLENDING_MULTIPLY
			outgoingLight = mix( outgoingLight, outgoingLight * envColor.xyz, specularStrength * reflectivity );
		#elif defined( ENVMAP_BLENDING_MIX )
			outgoingLight = mix( outgoingLight, envColor.xyz, specularStrength * reflectivity );
		#elif defined( ENVMAP_BLENDING_ADD )
			outgoingLight += envColor.xyz * specularStrength * reflectivity;
		#endif
	#endif
#endif`,Vp=`#ifdef USE_ENVMAP
	uniform float envMapIntensity;
	uniform mat3 envMapRotation;
	uniform samplerCube envMap;
	#ifdef ENVMAP_TYPE_PMREM
		float roughnessToMip( const in float roughness ) {
			float r = clamp( roughness, 0.0, 1.0 );
			return ENVMAP_MAX_LOD * r * ( 2.0 - r );
		}
	#endif
#endif`,Wp=`#ifdef USE_ENVMAP
	uniform float reflectivity;
	#if defined( USE_BUMPMAP ) || defined( USE_NORMALMAP ) || defined( PHONG ) || defined( LAMBERT )
		#define ENV_WORLDPOS
	#endif
	#ifdef ENV_WORLDPOS
		varying vec3 vWorldPosition;
		uniform float refractionRatio;
	#else
		varying vec3 vReflect;
	#endif
#endif`,Xp=`#ifdef USE_ENVMAP
	#if defined( USE_BUMPMAP ) || defined( USE_NORMALMAP ) || defined( PHONG ) || defined( LAMBERT )
		#define ENV_WORLDPOS
	#endif
	#ifdef ENV_WORLDPOS
		
		varying vec3 vWorldPosition;
	#else
		varying vec3 vReflect;
		uniform float refractionRatio;
	#endif
#endif`,qp=`#ifdef USE_ENVMAP
	#ifdef ENV_WORLDPOS
		vWorldPosition = worldPosition.xyz;
	#else
		vec3 cameraToVertex;
		if ( isOrthographic ) {
			cameraToVertex = normalize( vec3( - viewMatrix[ 0 ][ 2 ], - viewMatrix[ 1 ][ 2 ], - viewMatrix[ 2 ][ 2 ] ) );
		} else {
			cameraToVertex = normalize( worldPosition.xyz - cameraPosition );
		}
		vec3 worldNormal = transformNormalByInverseViewMatrix( transformedNormal, viewMatrix );
		#ifdef ENVMAP_MODE_REFLECTION
			vReflect = reflect( cameraToVertex, worldNormal );
		#else
			vReflect = refract( cameraToVertex, worldNormal, refractionRatio );
		#endif
	#endif
#endif`,Yp=`#ifdef USE_FOG
	vFogDepth = - mvPosition.z;
#endif`,Zp=`#ifdef USE_FOG
	varying float vFogDepth;
#endif`,$p=`#ifdef USE_FOG
	#ifdef FOG_EXP2
		float fogFactor = 1.0 - exp( - fogDensity * fogDensity * vFogDepth * vFogDepth );
	#else
		float fogFactor = smoothstep( fogNear, fogFar, vFogDepth );
	#endif
	gl_FragColor.rgb = mix( gl_FragColor.rgb, fogColor, fogFactor );
#endif`,Jp=`#ifdef USE_FOG
	uniform vec3 fogColor;
	varying float vFogDepth;
	#ifdef FOG_EXP2
		uniform float fogDensity;
	#else
		uniform float fogNear;
		uniform float fogFar;
	#endif
#endif`,Kp=`#ifdef USE_GRADIENTMAP
	uniform sampler2D gradientMap;
#endif
vec3 getGradientIrradiance( vec3 normal, vec3 lightDirection ) {
	float dotNL = dot( normal, lightDirection );
	vec2 coord = vec2( dotNL * 0.5 + 0.5, 0.0 );
	#ifdef USE_GRADIENTMAP
		return vec3( texture2D( gradientMap, coord ).r );
	#else
		vec2 fw = fwidth( coord ) * 0.5;
		return mix( vec3( 0.7 ), vec3( 1.0 ), smoothstep( 0.7 - fw.x, 0.7 + fw.x, coord.x ) );
	#endif
}`,jp=`#ifdef USE_LIGHTMAP
	uniform sampler2D lightMap;
	uniform float lightMapIntensity;
#endif`,Qp=`LambertMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularStrength = specularStrength;`,t0=`varying vec3 vViewPosition;
struct LambertMaterial {
	vec3 diffuseColor;
	float specularStrength;
};
void RE_Direct_Lambert( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in LambertMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
void RE_IndirectDiffuse_Lambert( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in LambertMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_Lambert
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Lambert`,e0=`uniform bool receiveShadow;
uniform vec3 ambientLightColor;
#if defined( USE_LIGHT_PROBES )
	uniform vec3 lightProbe[ 9 ];
#endif
vec3 shGetIrradianceAt( in vec3 normal, in vec3 shCoefficients[ 9 ] ) {
	float x = normal.x, y = normal.y, z = normal.z;
	vec3 result = shCoefficients[ 0 ] * 0.886227;
	result += shCoefficients[ 1 ] * 2.0 * 0.511664 * y;
	result += shCoefficients[ 2 ] * 2.0 * 0.511664 * z;
	result += shCoefficients[ 3 ] * 2.0 * 0.511664 * x;
	result += shCoefficients[ 4 ] * 2.0 * 0.429043 * x * y;
	result += shCoefficients[ 5 ] * 2.0 * 0.429043 * y * z;
	result += shCoefficients[ 6 ] * ( 0.743125 * z * z - 0.247708 );
	result += shCoefficients[ 7 ] * 2.0 * 0.429043 * x * z;
	result += shCoefficients[ 8 ] * 0.429043 * ( x * x - y * y );
	return result;
}
vec3 getLightProbeIrradiance( const in vec3 lightProbe[ 9 ], const in vec3 normal ) {
	vec3 worldNormal = transformNormalByInverseViewMatrix( normal, viewMatrix );
	vec3 irradiance = shGetIrradianceAt( worldNormal, lightProbe );
	return irradiance;
}
vec3 getAmbientLightIrradiance( const in vec3 ambientLightColor ) {
	vec3 irradiance = ambientLightColor;
	return irradiance;
}
float getDistanceAttenuation( const in float lightDistance, const in float cutoffDistance, const in float decayExponent ) {
	float distanceFalloff = 1.0 / max( pow( lightDistance, decayExponent ), 0.01 );
	if ( cutoffDistance > 0.0 ) {
		distanceFalloff *= pow2( saturate( 1.0 - pow4( lightDistance / cutoffDistance ) ) );
	}
	return distanceFalloff;
}
float getSpotAttenuation( const in float coneCosine, const in float penumbraCosine, const in float angleCosine ) {
	return smoothstep( coneCosine, penumbraCosine, angleCosine );
}
#if NUM_SUN_LIGHTS > 0
	struct SunLight {
		vec3 direction;
		vec3 color;
	};
	uniform SunLight sunLights[ NUM_SUN_LIGHTS ];
	void getSunLightInfo( const in SunLight sunLight, out IncidentLight light ) {
		light.color = sunLight.color;
		light.direction = sunLight.direction;
		light.visible = true;
	}
#endif
#if NUM_DIR_LIGHTS > 0
	struct DirectionalLight {
		vec3 direction;
		vec3 color;
	};
	uniform DirectionalLight directionalLights[ NUM_DIR_LIGHTS ];
	void getDirectionalLightInfo( const in DirectionalLight directionalLight, out IncidentLight light ) {
		light.color = directionalLight.color;
		light.direction = directionalLight.direction;
		light.visible = true;
	}
#endif
#if NUM_POINT_LIGHTS > 0
	struct PointLight {
		vec3 position;
		vec3 color;
		float distance;
		float decay;
	};
	uniform PointLight pointLights[ NUM_POINT_LIGHTS ];
	void getPointLightInfo( const in PointLight pointLight, const in vec3 geometryPosition, out IncidentLight light ) {
		vec3 lVector = pointLight.position - geometryPosition;
		light.direction = normalize( lVector );
		float lightDistance = length( lVector );
		light.color = pointLight.color;
		light.color *= getDistanceAttenuation( lightDistance, pointLight.distance, pointLight.decay );
		light.visible = ( light.color != vec3( 0.0 ) );
	}
#endif
#if NUM_SPOT_LIGHTS > 0
	struct SpotLight {
		vec3 position;
		vec3 direction;
		vec3 color;
		float distance;
		float decay;
		float coneCos;
		float penumbraCos;
	};
	uniform SpotLight spotLights[ NUM_SPOT_LIGHTS ];
	void getSpotLightInfo( const in SpotLight spotLight, const in vec3 geometryPosition, out IncidentLight light ) {
		vec3 lVector = spotLight.position - geometryPosition;
		light.direction = normalize( lVector );
		float angleCos = dot( light.direction, spotLight.direction );
		float spotAttenuation = getSpotAttenuation( spotLight.coneCos, spotLight.penumbraCos, angleCos );
		if ( spotAttenuation > 0.0 ) {
			float lightDistance = length( lVector );
			light.color = spotLight.color * spotAttenuation;
			light.color *= getDistanceAttenuation( lightDistance, spotLight.distance, spotLight.decay );
			light.visible = ( light.color != vec3( 0.0 ) );
		} else {
			light.color = vec3( 0.0 );
			light.visible = false;
		}
	}
#endif
#if NUM_RECT_AREA_LIGHTS > 0
	struct RectAreaLight {
		vec3 color;
		vec3 position;
		vec3 halfWidth;
		vec3 halfHeight;
	};
	uniform sampler2D ltc_1;	uniform sampler2D ltc_2;
	uniform RectAreaLight rectAreaLights[ NUM_RECT_AREA_LIGHTS ];
#endif
#if NUM_HEMI_LIGHTS > 0
	struct HemisphereLight {
		vec3 direction;
		vec3 skyColor;
		vec3 groundColor;
	};
	uniform HemisphereLight hemisphereLights[ NUM_HEMI_LIGHTS ];
	vec3 getHemisphereLightIrradiance( const in HemisphereLight hemiLight, const in vec3 normal ) {
		float dotNL = dot( normal, hemiLight.direction );
		float hemiDiffuseWeight = 0.5 * dotNL + 0.5;
		vec3 irradiance = mix( hemiLight.groundColor, hemiLight.skyColor, hemiDiffuseWeight );
		return irradiance;
	}
#endif
#include <lightprobes_pars_fragment>`,n0=`#ifdef USE_ENVMAP
	vec3 getIBLIrradiance( const in vec3 normal ) {
		#ifdef ENVMAP_TYPE_PMREM
			vec3 worldNormal = transformNormalByInverseViewMatrix( normal, viewMatrix );
			vec4 envMapColor = textureLod( envMap, envMapRotation * worldNormal, ENVMAP_MAX_LOD );
			return PI * envMapColor.rgb * envMapIntensity;
		#else
			return vec3( 0.0 );
		#endif
	}
	vec3 getIBLRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness ) {
		#ifdef ENVMAP_TYPE_PMREM
			vec3 reflectVec = reflect( - viewDir, normal );
			reflectVec = normalize( mix( reflectVec, normal, pow4( roughness ) ) );
			reflectVec = transformDirectionByInverseViewMatrix( reflectVec, viewMatrix );
			vec4 envMapColor = textureLod( envMap, envMapRotation * reflectVec, roughnessToMip( roughness ) );
			return envMapColor.rgb * envMapIntensity;
		#else
			return vec3( 0.0 );
		#endif
	}
	#ifdef USE_RETROREFLECTION
		vec3 getIBLRetroRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness ) {
			#ifdef ENVMAP_TYPE_PMREM
				vec3 retroVec = normalize( mix( viewDir, normal, pow4( roughness ) ) );
				retroVec = transformDirectionByInverseViewMatrix( retroVec, viewMatrix );
				vec4 envMapColor = textureLod( envMap, envMapRotation * retroVec, roughnessToMip( roughness ) );
				return envMapColor.rgb * envMapIntensity;
			#else
				return vec3( 0.0 );
			#endif
		}
	#endif
	#ifdef USE_ANISOTROPY
		vec3 getIBLAnisotropyRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness, const in vec3 bitangent, const in float anisotropy ) {
			#ifdef ENVMAP_TYPE_PMREM
				vec3 bentNormal = cross( bitangent, viewDir );
				bentNormal = normalize( cross( bentNormal, bitangent ) );
				bentNormal = normalize( mix( bentNormal, normal, pow2( pow2( 1.0 - anisotropy * ( 1.0 - roughness ) ) ) ) );
				return getIBLRadiance( viewDir, bentNormal, roughness );
			#else
				return vec3( 0.0 );
			#endif
		}
		#ifdef USE_RETROREFLECTION
			vec3 getIBLAnisotropyRetroRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness, const in vec3 bitangent, const in float anisotropy ) {
				#ifdef ENVMAP_TYPE_PMREM
					vec3 bentNormal = cross( bitangent, viewDir );
					bentNormal = normalize( cross( bentNormal, bitangent ) );
					bentNormal = normalize( mix( bentNormal, normal, pow2( pow2( 1.0 - anisotropy * ( 1.0 - roughness ) ) ) ) );
					return getIBLRetroRadiance( viewDir, bentNormal, roughness );
				#else
					return vec3( 0.0 );
				#endif
			}
		#endif
	#endif
#endif`,i0=`ToonMaterial material;
material.diffuseColor = diffuseColor.rgb;`,s0=`varying vec3 vViewPosition;
struct ToonMaterial {
	vec3 diffuseColor;
};
void RE_Direct_Toon( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in ToonMaterial material, inout ReflectedLight reflectedLight ) {
	vec3 irradiance = getGradientIrradiance( geometryNormal, directLight.direction ) * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
void RE_IndirectDiffuse_Toon( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in ToonMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_Toon
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Toon`,r0=`BlinnPhongMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularColor = specular;
material.specularShininess = shininess;
material.specularStrength = specularStrength;`,a0=`varying vec3 vViewPosition;
struct BlinnPhongMaterial {
	vec3 diffuseColor;
	vec3 specularColor;
	float specularShininess;
	float specularStrength;
};
void RE_Direct_BlinnPhong( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in BlinnPhongMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
	reflectedLight.directSpecular += irradiance * BRDF_BlinnPhong( directLight.direction, geometryViewDir, geometryNormal, material.specularColor, material.specularShininess ) * material.specularStrength;
}
void RE_IndirectDiffuse_BlinnPhong( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in BlinnPhongMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_BlinnPhong
#define RE_IndirectDiffuse		RE_IndirectDiffuse_BlinnPhong`,o0=`PhysicalMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.diffuseContribution = diffuseColor.rgb * ( 1.0 - metalnessFactor );
material.metalness = metalnessFactor;
vec3 dxy = max( abs( dFdx( nonPerturbedNormal ) ), abs( dFdy( nonPerturbedNormal ) ) );
float geometryRoughness = max( max( dxy.x, dxy.y ), dxy.z );
material.roughness = max( roughnessFactor, 0.045 );
material.roughness += geometryRoughness;
material.roughness = min( material.roughness, 1.0 );
#ifdef USE_DIFFUSE_ROUGHNESS
	float diffuseRoughnessFactor = diffuseRoughness;
	#ifdef USE_DIFFUSE_ROUGHNESSMAP
		diffuseRoughnessFactor *= texture2D( diffuseRoughnessMap, vDiffuseRoughnessMapUv ).r;
	#endif
	material.diffuseRoughness = saturate( diffuseRoughnessFactor );
#endif
#ifdef IOR
	material.ior = ior;
	#ifdef USE_SPECULAR
		float specularIntensityFactor = specularIntensity;
		vec3 specularColorFactor = specularColor;
		#ifdef USE_SPECULAR_COLORMAP
			specularColorFactor *= texture2D( specularColorMap, vSpecularColorMapUv ).rgb;
		#endif
		#ifdef USE_SPECULAR_INTENSITYMAP
			specularIntensityFactor *= texture2D( specularIntensityMap, vSpecularIntensityMapUv ).a;
		#endif
		material.specularF90 = mix( specularIntensityFactor, 1.0, metalnessFactor );
	#else
		float specularIntensityFactor = 1.0;
		vec3 specularColorFactor = vec3( 1.0 );
		material.specularF90 = 1.0;
	#endif
	material.specularColor = min( pow2( ( material.ior - 1.0 ) / ( material.ior + 1.0 ) ) * specularColorFactor, vec3( 1.0 ) ) * specularIntensityFactor;
	material.specularColorBlended = mix( material.specularColor, diffuseColor.rgb, metalnessFactor );
#else
	material.specularColor = vec3( 0.04 );
	material.specularColorBlended = mix( material.specularColor, diffuseColor.rgb, metalnessFactor );
	material.specularF90 = 1.0;
#endif
#ifdef USE_CLEARCOAT
	material.clearcoat = clearcoat;
	material.clearcoatRoughness = clearcoatRoughness;
	material.clearcoatF0 = vec3( 0.04 );
	material.clearcoatF90 = 1.0;
	#ifdef USE_CLEARCOATMAP
		material.clearcoat *= texture2D( clearcoatMap, vClearcoatMapUv ).x;
	#endif
	#ifdef USE_CLEARCOAT_ROUGHNESSMAP
		material.clearcoatRoughness *= texture2D( clearcoatRoughnessMap, vClearcoatRoughnessMapUv ).y;
	#endif
	material.clearcoat = saturate( material.clearcoat );	material.clearcoatRoughness = max( material.clearcoatRoughness, 0.045 );
	material.clearcoatRoughness += geometryRoughness;
	material.clearcoatRoughness = min( material.clearcoatRoughness, 1.0 );
#endif
#ifdef USE_DISPERSION
	material.dispersion = dispersion;
#endif
#ifdef USE_RETROREFLECTION
	material.retroreflectivity = retroreflectivity;
#endif
#ifdef USE_IRIDESCENCE
	material.iridescence = iridescence;
	material.iridescenceIOR = iridescenceIOR;
	#ifdef USE_IRIDESCENCEMAP
		material.iridescence *= texture2D( iridescenceMap, vIridescenceMapUv ).r;
	#endif
	#ifdef USE_IRIDESCENCE_THICKNESSMAP
		material.iridescenceThickness = (iridescenceThicknessMaximum - iridescenceThicknessMinimum) * texture2D( iridescenceThicknessMap, vIridescenceThicknessMapUv ).g + iridescenceThicknessMinimum;
	#else
		material.iridescenceThickness = iridescenceThicknessMaximum;
	#endif
#endif
#ifdef USE_SHEEN
	material.sheenColor = sheenColor;
	#ifdef USE_SHEEN_COLORMAP
		material.sheenColor *= texture2D( sheenColorMap, vSheenColorMapUv ).rgb;
	#endif
	material.sheenRoughness = clamp( sheenRoughness, 0.0001, 1.0 );
	#ifdef USE_SHEEN_ROUGHNESSMAP
		material.sheenRoughness *= texture2D( sheenRoughnessMap, vSheenRoughnessMapUv ).a;
	#endif
#endif
#ifdef USE_ANISOTROPY
	#ifdef USE_ANISOTROPYMAP
		mat2 anisotropyMat = mat2( anisotropyVector.x, anisotropyVector.y, - anisotropyVector.y, anisotropyVector.x );
		vec3 anisotropyPolar = texture2D( anisotropyMap, vAnisotropyMapUv ).rgb;
		vec2 anisotropyV = anisotropyMat * normalize( 2.0 * anisotropyPolar.rg - vec2( 1.0 ) ) * anisotropyPolar.b;
	#else
		vec2 anisotropyV = anisotropyVector;
	#endif
	material.anisotropy = length( anisotropyV );
	if( material.anisotropy == 0.0 ) {
		anisotropyV = vec2( 1.0, 0.0 );
	} else {
		anisotropyV /= material.anisotropy;
		material.anisotropy = saturate( material.anisotropy );
	}
	material.alphaT = mix( pow2( material.roughness ), 1.0, pow2( material.anisotropy ) );
	material.anisotropyT = tbn[ 0 ] * anisotropyV.x + tbn[ 1 ] * anisotropyV.y;
	material.anisotropyB = tbn[ 1 ] * anisotropyV.x - tbn[ 0 ] * anisotropyV.y;
#endif`,c0=`uniform sampler2D dfgLUT;
struct PhysicalMaterial {
	vec3 diffuseColor;
	vec3 diffuseContribution;
	vec3 specularColor;
	vec3 specularColorBlended;
	float roughness;
	float metalness;
	float specularF90;
	float dispersion;
	vec2 dfg;
	vec3 multiScatteringCompensation;
	#ifdef USE_DIFFUSE_ROUGHNESS
		float diffuseRoughness;
	#endif
	#ifdef USE_RETROREFLECTION
		float retroreflectivity;
	#endif
	#ifdef USE_CLEARCOAT
		float clearcoat;
		float clearcoatRoughness;
		vec3 clearcoatF0;
		float clearcoatF90;
	#endif
	#ifdef USE_IRIDESCENCE
		float iridescence;
		float iridescenceIOR;
		float iridescenceThickness;
		vec3 iridescenceFresnel;
		vec3 iridescenceF0Dielectric;
		vec3 iridescenceF0Metallic;
	#endif
	#ifdef USE_SHEEN
		vec3 sheenColor;
		float sheenRoughness;
	#endif
	#ifdef IOR
		float ior;
	#endif
	#ifdef USE_TRANSMISSION
		float transmission;
		float transmissionAlpha;
		float thickness;
		float attenuationDistance;
		vec3 attenuationColor;
	#endif
	#ifdef USE_ANISOTROPY
		float anisotropy;
		float alphaT;
		vec3 anisotropyT;
		vec3 anisotropyB;
	#endif
};
vec3 clearcoatSpecularDirect = vec3( 0.0 );
vec3 clearcoatSpecularIndirect = vec3( 0.0 );
vec3 sheenSpecularDirect = vec3( 0.0 );
vec3 sheenSpecularIndirect = vec3(0.0 );
vec3 Schlick_to_F0( const in vec3 f, const in float f90, const in float dotVH ) {
    float x = clamp( 1.0 - dotVH, 0.0, 1.0 );
    float x2 = x * x;
    float x5 = clamp( x * x2 * x2, 0.0, 0.9999 );
    return ( f - vec3( f90 ) * x5 ) / ( 1.0 - x5 );
}
#ifdef USE_DIFFUSE_ROUGHNESS
	const float EON_EPSILON = 1e-7;
	float FON_DirectionalAlbedo( const in float mu, const in float roughness, const in float A ) {
		float muComp = 1.0 - mu;
		float gOverPi = muComp * ( 0.0571085289 + muComp * ( 0.491881867 + muComp * ( - 0.332181442 + muComp * 0.0714429953 ) ) );
		return A * ( 1.0 + roughness * gOverPi );
	}
	vec3 BRDF_EON( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in vec3 diffuseColor, const in float roughness ) {
		vec3 rho = saturate( diffuseColor );
		if ( roughness <= EON_EPSILON ) return BRDF_Lambert( rho );
		float dotNL = saturate( dot( normal, lightDir ) );
		float dotNV = saturate( dot( normal, viewDir ) );
		float s = dot( lightDir, viewDir ) - dotNL * dotNV;
		float sOverT = ( s > 0.0 ) ? s / max( max( dotNL, dotNV ), EON_EPSILON ) : s;
		float A = 1.0 / ( 1.0 + ( 0.5 - 2.0 / ( 3.0 * PI ) ) * roughness );
		vec3 singleScatter = rho * RECIPROCAL_PI * A * ( 1.0 + roughness * sOverT );
		float averageAlbedo = A * ( 1.0 + ( 2.0 / 3.0 - 28.0 / ( 15.0 * PI ) ) * roughness );
		float albedoV = FON_DirectionalAlbedo( dotNV, roughness, A );
		float albedoL = FON_DirectionalAlbedo( dotNL, roughness, A );
		vec3 rhoMultiScatter = rho * rho * averageAlbedo / max( vec3( EON_EPSILON ), vec3( 1.0 ) - rho * ( 1.0 - averageAlbedo ) );
		vec3 multiScatter = rhoMultiScatter * RECIPROCAL_PI
			* max( EON_EPSILON, 1.0 - albedoV )
			* max( EON_EPSILON, 1.0 - albedoL )
			/ max( EON_EPSILON, 1.0 - averageAlbedo );
		return singleScatter + multiScatter;
	}
	vec3 EON_DirectionalAlbedo( const in vec3 diffuseColor, const in float roughness, const in float dotNV ) {
		vec3 rho = saturate( diffuseColor );
		if ( roughness <= EON_EPSILON ) return rho;
		float A = 1.0 / ( 1.0 + ( 0.5 - 2.0 / ( 3.0 * PI ) ) * roughness );
		float directionalAlbedo = FON_DirectionalAlbedo( dotNV, roughness, A );
		float averageAlbedo = A * ( 1.0 + ( 2.0 / 3.0 - 28.0 / ( 15.0 * PI ) ) * roughness );
		vec3 rhoMultiScatter = rho * rho * averageAlbedo / max( vec3( EON_EPSILON ), vec3( 1.0 ) - rho * ( 1.0 - averageAlbedo ) );
		return rho * directionalAlbedo + rhoMultiScatter * ( 1.0 - directionalAlbedo );
	}
#endif
float V_GGX_SmithCorrelated( const in float alpha, const in float dotNL, const in float dotNV ) {
	float a2 = pow2( alpha );
	float gv = dotNL * sqrt( a2 + ( 1.0 - a2 ) * pow2( dotNV ) );
	float gl = dotNV * sqrt( a2 + ( 1.0 - a2 ) * pow2( dotNL ) );
	return 0.5 / max( gv + gl, EPSILON );
}
float D_GGX( const in float alpha, const in float dotNH ) {
	float a2 = pow2( alpha );
	float denom = pow2( dotNH ) * ( a2 - 1.0 ) + 1.0;
	return RECIPROCAL_PI * a2 / pow2( denom );
}
#ifdef USE_ANISOTROPY
	float V_GGX_SmithCorrelated_Anisotropic( const in float alphaT, const in float alphaB, const in float dotTV, const in float dotBV, const in float dotTL, const in float dotBL, const in float dotNV, const in float dotNL ) {
		float gv = dotNL * length( vec3( alphaT * dotTV, alphaB * dotBV, dotNV ) );
		float gl = dotNV * length( vec3( alphaT * dotTL, alphaB * dotBL, dotNL ) );
		return 0.5 / max( gv + gl, EPSILON );
	}
	float D_GGX_Anisotropic( const in float alphaT, const in float alphaB, const in float dotNH, const in float dotTH, const in float dotBH ) {
		float a2 = alphaT * alphaB;
		highp vec3 v = vec3( alphaB * dotTH, alphaT * dotBH, a2 * dotNH );
		highp float v2 = dot( v, v );
		float w2 = a2 / v2;
		return RECIPROCAL_PI * a2 * pow2 ( w2 );
	}
#endif
#ifdef USE_CLEARCOAT
	vec3 BRDF_GGX_Clearcoat( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in PhysicalMaterial material) {
		vec3 f0 = material.clearcoatF0;
		float f90 = material.clearcoatF90;
		float roughness = max( material.clearcoatRoughness, 0.045 );
		float alpha = pow2( roughness );
		vec3 halfDir = normalize( lightDir + viewDir );
		float dotNL = saturate( dot( normal, lightDir ) );
		float dotNV = saturate( dot( normal, viewDir ) );
		float dotNH = saturate( dot( normal, halfDir ) );
		float dotVH = saturate( dot( viewDir, halfDir ) );
		vec3 F = F_Schlick( f0, f90, dotVH );
		float V = V_GGX_SmithCorrelated( alpha, dotNL, dotNV );
		float D = D_GGX( alpha, dotNH );
		return F * ( V * D );
	}
#endif
vec3 BRDF_GGX( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in PhysicalMaterial material ) {
	vec3 f0 = material.specularColorBlended;
	float f90 = material.specularF90;
	float roughness = max( material.roughness, 0.045 );
	float alpha = pow2( roughness );
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNL = saturate( dot( normal, lightDir ) );
	float dotNV = saturate( dot( normal, viewDir ) );
	float dotNH = saturate( dot( normal, halfDir ) );
	float dotVH = saturate( dot( viewDir, halfDir ) );
	vec3 F = F_Schlick( f0, f90, dotVH );
	#ifdef USE_IRIDESCENCE
		F = mix( F, material.iridescenceFresnel, material.iridescence );
	#endif
	#ifdef USE_ANISOTROPY
		float dotTL = dot( material.anisotropyT, lightDir );
		float dotTV = dot( material.anisotropyT, viewDir );
		float dotTH = dot( material.anisotropyT, halfDir );
		float dotBL = dot( material.anisotropyB, lightDir );
		float dotBV = dot( material.anisotropyB, viewDir );
		float dotBH = dot( material.anisotropyB, halfDir );
		float alphaT = max( material.alphaT, alpha );
		float V = V_GGX_SmithCorrelated_Anisotropic( alphaT, alpha, dotTV, dotBV, dotTL, dotBL, dotNV, dotNL );
		float D = D_GGX_Anisotropic( alphaT, alpha, dotNH, dotTH, dotBH );
	#else
		float V = V_GGX_SmithCorrelated( alpha, dotNL, dotNV );
		float D = D_GGX( alpha, dotNH );
	#endif
	return F * ( V * D );
}
vec2 LTC_Uv( const in vec3 N, const in vec3 V, const in float roughness ) {
	const float LUT_SIZE = 64.0;
	const float LUT_SCALE = ( LUT_SIZE - 1.0 ) / LUT_SIZE;
	const float LUT_BIAS = 0.5 / LUT_SIZE;
	float dotNV = saturate( dot( N, V ) );
	vec2 uv = vec2( roughness, sqrt( 1.0 - dotNV ) );
	uv = uv * LUT_SCALE + LUT_BIAS;
	return uv;
}
float LTC_ClippedSphereFormFactor( const in vec3 f ) {
	float l = length( f );
	return max( ( l * l + f.z ) / ( l + 1.0 ), 0.0 );
}
vec3 LTC_EdgeVectorFormFactor( const in vec3 v1, const in vec3 v2 ) {
	float x = dot( v1, v2 );
	float y = abs( x );
	float a = 0.8543985 + ( 0.4965155 + 0.0145206 * y ) * y;
	float b = 3.4175940 + ( 4.1616724 + y ) * y;
	float v = a / b;
	float theta_sintheta = ( x > 0.0 ) ? v : 0.5 * inversesqrt( max( 1.0 - x * x, 1e-7 ) ) - v;
	return cross( v1, v2 ) * theta_sintheta;
}
vec3 LTC_Evaluate( const in vec3 N, const in vec3 V, const in vec3 P, const in mat3 mInv, const in vec3 rectCoords[ 4 ] ) {
	vec3 v1 = rectCoords[ 1 ] - rectCoords[ 0 ];
	vec3 v2 = rectCoords[ 3 ] - rectCoords[ 0 ];
	vec3 lightNormal = cross( v1, v2 );
	if( dot( lightNormal, P - rectCoords[ 0 ] ) < 0.0 ) return vec3( 0.0 );
	vec3 T1, T2;
	T1 = normalize( V - N * dot( V, N ) );
	T2 = - cross( N, T1 );
	mat3 mat = mInv * transpose( mat3( T1, T2, N ) );
	vec3 coords[ 4 ];
	coords[ 0 ] = mat * ( rectCoords[ 0 ] - P );
	coords[ 1 ] = mat * ( rectCoords[ 1 ] - P );
	coords[ 2 ] = mat * ( rectCoords[ 2 ] - P );
	coords[ 3 ] = mat * ( rectCoords[ 3 ] - P );
	coords[ 0 ] = normalize( coords[ 0 ] );
	coords[ 1 ] = normalize( coords[ 1 ] );
	coords[ 2 ] = normalize( coords[ 2 ] );
	coords[ 3 ] = normalize( coords[ 3 ] );
	vec3 vectorFormFactor = vec3( 0.0 );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 0 ], coords[ 1 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 1 ], coords[ 2 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 2 ], coords[ 3 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 3 ], coords[ 0 ] );
	float result = LTC_ClippedSphereFormFactor( vectorFormFactor );
	return vec3( result );
}
#if defined( USE_SHEEN )
float D_Charlie( float roughness, float dotNH ) {
	float alpha = pow2( roughness );
	float invAlpha = 1.0 / alpha;
	float cos2h = dotNH * dotNH;
	float sin2h = max( 1.0 - cos2h, 0.0078125 );
	return ( 2.0 + invAlpha ) * pow( sin2h, invAlpha * 0.5 ) / ( 2.0 * PI );
}
float V_Neubelt( float dotNV, float dotNL ) {
	return saturate( 1.0 / ( 4.0 * ( dotNL + dotNV - dotNL * dotNV ) ) );
}
vec3 BRDF_Sheen( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, vec3 sheenColor, const in float sheenRoughness ) {
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNL = saturate( dot( normal, lightDir ) );
	float dotNV = saturate( dot( normal, viewDir ) );
	float dotNH = saturate( dot( normal, halfDir ) );
	float D = D_Charlie( sheenRoughness, dotNH );
	float V = V_Neubelt( dotNV, dotNL );
	return sheenColor * ( D * V );
}
#endif
float IBLSheenBRDF( const in vec3 normal, const in vec3 viewDir, const in float roughness ) {
	float dotNV = saturate( dot( normal, viewDir ) );
	float r2 = roughness * roughness;
	float rInv = 1.0 / ( roughness + 0.1 );
	float a = -1.9362 + 1.0678 * roughness + 0.4573 * r2 - 0.8469 * rInv;
	float b = -0.6014 + 0.5538 * roughness - 0.4670 * r2 - 0.1255 * rInv;
	float DG = exp( a * dotNV + b );
	return saturate( DG );
}
vec3 EnvironmentBRDF( const in vec3 normal, const in vec3 viewDir, const in vec3 specularColor, const in float specularF90, const in float roughness ) {
	float dotNV = saturate( dot( normal, viewDir ) );
	vec2 fab = texture2D( dfgLUT, vec2( roughness, dotNV ) ).rg;
	return specularColor * fab.x + specularF90 * fab.y;
}
#ifdef USE_IRIDESCENCE
void computeMultiscatteringIridescence( const in vec2 fab, const in vec3 specularColor, const in float specularF90, const in float iridescence, const in vec3 iridescenceF0, inout vec3 singleScatter, inout vec3 multiScatter ) {
#else
void computeMultiscattering( const in vec2 fab, const in vec3 specularColor, const in float specularF90, inout vec3 singleScatter, inout vec3 multiScatter ) {
#endif
	#ifdef USE_IRIDESCENCE
		vec3 Fr = mix( specularColor, iridescenceF0, iridescence );
	#else
		vec3 Fr = specularColor;
	#endif
	vec3 FssEss = Fr * fab.x + specularF90 * fab.y;
	float Ess = fab.x + fab.y;
	float Ems = 1.0 - Ess;
	vec3 Favg = Fr + ( 1.0 - Fr ) * 0.047619;	vec3 Fms = FssEss * Favg / ( 1.0 - Ems * Favg );
	singleScatter += FssEss;
	multiScatter += Fms * Ems;
}
#if NUM_RECT_AREA_LIGHTS > 0
	void RE_Direct_RectArea_Physical( const in RectAreaLight rectAreaLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
		vec3 normal = geometryNormal;
		vec3 viewDir = geometryViewDir;
		vec3 position = geometryPosition;
		vec3 lightPos = rectAreaLight.position;
		vec3 halfWidth = rectAreaLight.halfWidth;
		vec3 halfHeight = rectAreaLight.halfHeight;
		vec3 lightColor = rectAreaLight.color;
		float roughness = material.roughness;
		vec3 rectCoords[ 4 ];
		rectCoords[ 0 ] = lightPos + halfWidth - halfHeight;		rectCoords[ 1 ] = lightPos - halfWidth - halfHeight;
		rectCoords[ 2 ] = lightPos - halfWidth + halfHeight;
		rectCoords[ 3 ] = lightPos + halfWidth + halfHeight;
		vec2 uv = LTC_Uv( normal, viewDir, roughness );
		vec4 t1 = texture2D( ltc_1, uv );
		vec4 t2 = texture2D( ltc_2, uv );
		mat3 mInv = mat3(
			vec3( t1.x, 0, t1.y ),
			vec3(    0, 1,    0 ),
			vec3( t1.z, 0, t1.w )
		);
		vec3 fresnel = ( material.specularColorBlended * t2.x + ( material.specularF90 - material.specularColorBlended ) * t2.y );
		reflectedLight.directSpecular += lightColor * fresnel * LTC_Evaluate( normal, viewDir, position, mInv, rectCoords );
		reflectedLight.directDiffuse += lightColor * material.diffuseContribution * LTC_Evaluate( normal, viewDir, position, mat3( 1.0 ), rectCoords );
		#ifdef USE_CLEARCOAT
			vec3 Ncc = geometryClearcoatNormal;
			vec2 uvClearcoat = LTC_Uv( Ncc, viewDir, material.clearcoatRoughness );
			vec4 t1Clearcoat = texture2D( ltc_1, uvClearcoat );
			vec4 t2Clearcoat = texture2D( ltc_2, uvClearcoat );
			mat3 mInvClearcoat = mat3(
				vec3( t1Clearcoat.x, 0, t1Clearcoat.y ),
				vec3(             0, 1,             0 ),
				vec3( t1Clearcoat.z, 0, t1Clearcoat.w )
			);
			vec3 fresnelClearcoat = material.clearcoatF0 * t2Clearcoat.x + ( material.clearcoatF90 - material.clearcoatF0 ) * t2Clearcoat.y;
			clearcoatSpecularDirect += lightColor * fresnelClearcoat * LTC_Evaluate( Ncc, viewDir, position, mInvClearcoat, rectCoords );
		#endif
	}
#endif
void RE_Direct_Physical( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	#ifdef USE_CLEARCOAT
		float dotNLcc = saturate( dot( geometryClearcoatNormal, directLight.direction ) );
		vec3 ccIrradiance = dotNLcc * directLight.color;
		clearcoatSpecularDirect += ccIrradiance * BRDF_GGX_Clearcoat( directLight.direction, geometryViewDir, geometryClearcoatNormal, material );
	#endif
	#ifdef USE_SHEEN
 
 		sheenSpecularDirect += irradiance * BRDF_Sheen( directLight.direction, geometryViewDir, geometryNormal, material.sheenColor, material.sheenRoughness );
 
 		float sheenAlbedoV = IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness );
 		float sheenAlbedoL = IBLSheenBRDF( geometryNormal, directLight.direction, material.sheenRoughness );
 
 		float sheenEnergyComp = 1.0 - max3( material.sheenColor ) * max( sheenAlbedoV, sheenAlbedoL );
 
 		irradiance *= sheenEnergyComp;
 
 	#endif
	vec3 specularBRDF = BRDF_GGX( directLight.direction, geometryViewDir, geometryNormal, material );
	#ifdef USE_RETROREFLECTION
		vec3 retroViewDir = reflect( - geometryViewDir, geometryNormal );
		vec3 retroSpecularBRDF = BRDF_GGX( directLight.direction, retroViewDir, geometryNormal, material );
		specularBRDF = mix( specularBRDF, retroSpecularBRDF, saturate( material.retroreflectivity ) );
	#endif
	reflectedLight.directSpecular += irradiance * specularBRDF * material.multiScatteringCompensation;
	vec3 halfDir = normalize( directLight.direction + geometryViewDir );
	float dotVH = saturate( dot( geometryViewDir, halfDir ) );
	vec3 F = F_Schlick( material.specularColor, material.specularF90, dotVH );
	#ifdef USE_RETROREFLECTION
		vec3 retroHalfDir = normalize( directLight.direction + retroViewDir );
		float dotRetroVH = saturate( dot( retroViewDir, retroHalfDir ) );
		vec3 retroF = F_Schlick( material.specularColor, material.specularF90, dotRetroVH );
		F = mix( F, retroF, saturate( material.retroreflectivity ) );
	#endif
	#ifdef USE_DIFFUSE_ROUGHNESS
		vec3 diffuseBRDF = BRDF_EON( directLight.direction, geometryViewDir, geometryNormal, material.diffuseColor, material.diffuseRoughness ) * ( 1.0 - material.metalness );
	#else
		vec3 diffuseBRDF = BRDF_Lambert( material.diffuseContribution );
	#endif
	reflectedLight.directDiffuse += irradiance * diffuseBRDF * ( 1.0 - F );
}
void RE_IndirectDiffuse_Physical( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
	vec3 singleScattering = vec3( 0.0 );
	vec3 multiScattering = vec3( 0.0 );
	#ifdef USE_IRIDESCENCE
		computeMultiscatteringIridescence( material.dfg, material.specularColor, material.specularF90, material.iridescence, material.iridescenceF0Dielectric, singleScattering, multiScattering );
	#else
		computeMultiscattering( material.dfg, material.specularColor, material.specularF90, singleScattering, multiScattering );
	#endif
	#ifdef USE_DIFFUSE_ROUGHNESS
		float dotNV = saturate( dot( geometryNormal, geometryViewDir ) );
		vec3 diffuseAlbedo = EON_DirectionalAlbedo( material.diffuseColor, material.diffuseRoughness, dotNV ) * ( 1.0 - material.metalness );
		vec3 diffuse = irradiance * RECIPROCAL_PI * diffuseAlbedo * ( 1.0 - singleScattering - multiScattering );
	#else
		vec3 diffuse = irradiance * BRDF_Lambert( material.diffuseContribution ) * ( 1.0 - singleScattering - multiScattering );
	#endif
	#ifdef USE_SHEEN
		float sheenAlbedo = IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness );
		sheenSpecularIndirect += irradiance * material.sheenColor * sheenAlbedo * RECIPROCAL_PI;
		float sheenEnergyComp = 1.0 - max3( material.sheenColor ) * sheenAlbedo;
		diffuse *= sheenEnergyComp;
	#endif
	reflectedLight.indirectDiffuse += diffuse;
}
void RE_IndirectSpecular_Physical( const in vec3 radiance, const in vec3 irradiance, const in vec3 clearcoatRadiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight) {
	#ifdef USE_CLEARCOAT
		clearcoatSpecularIndirect += clearcoatRadiance * EnvironmentBRDF( geometryClearcoatNormal, geometryViewDir, material.clearcoatF0, material.clearcoatF90, material.clearcoatRoughness );
	#endif
	#ifdef USE_SHEEN
		sheenSpecularIndirect += irradiance * material.sheenColor * IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness ) * RECIPROCAL_PI;
 	#endif
	vec3 singleScatteringDielectric = vec3( 0.0 );
	vec3 multiScatteringDielectric = vec3( 0.0 );
	vec3 singleScatteringMetallic = vec3( 0.0 );
	vec3 multiScatteringMetallic = vec3( 0.0 );
	#ifdef USE_IRIDESCENCE
		computeMultiscatteringIridescence( material.dfg, material.specularColor, material.specularF90, material.iridescence, material.iridescenceF0Dielectric, singleScatteringDielectric, multiScatteringDielectric );
		computeMultiscatteringIridescence( material.dfg, material.diffuseColor, material.specularF90, material.iridescence, material.iridescenceF0Metallic, singleScatteringMetallic, multiScatteringMetallic );
	#else
		computeMultiscattering( material.dfg, material.specularColor, material.specularF90, singleScatteringDielectric, multiScatteringDielectric );
		computeMultiscattering( material.dfg, material.diffuseColor, material.specularF90, singleScatteringMetallic, multiScatteringMetallic );
	#endif
	vec3 singleScattering = mix( singleScatteringDielectric, singleScatteringMetallic, material.metalness );
	vec3 multiScattering = mix( multiScatteringDielectric, multiScatteringMetallic, material.metalness );
	vec3 totalScatteringDielectric = singleScatteringDielectric + multiScatteringDielectric;
	#ifdef USE_DIFFUSE_ROUGHNESS
		float dotNV = saturate( dot( geometryNormal, geometryViewDir ) );
		vec3 diffuse = EON_DirectionalAlbedo( material.diffuseColor, material.diffuseRoughness, dotNV ) * ( 1.0 - material.metalness ) * ( 1.0 - totalScatteringDielectric );
	#else
		vec3 diffuse = material.diffuseContribution * ( 1.0 - totalScatteringDielectric );
	#endif
	vec3 cosineWeightedIrradiance = irradiance * RECIPROCAL_PI;
	vec3 indirectSpecular = radiance * singleScattering;
	indirectSpecular += multiScattering * cosineWeightedIrradiance;
	vec3 indirectDiffuse = diffuse * cosineWeightedIrradiance;
	#ifdef USE_SHEEN
		float sheenAlbedo = IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness );
		float sheenEnergyComp = 1.0 - max3( material.sheenColor ) * sheenAlbedo;
		indirectSpecular *= sheenEnergyComp;
		indirectDiffuse *= sheenEnergyComp;
	#endif
	reflectedLight.indirectSpecular += indirectSpecular;
	reflectedLight.indirectDiffuse += indirectDiffuse;
}
#define RE_Direct				RE_Direct_Physical
#define RE_Direct_RectArea		RE_Direct_RectArea_Physical
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Physical
#define RE_IndirectSpecular		RE_IndirectSpecular_Physical
float computeSpecularOcclusion( const in float dotNV, const in float ambientOcclusion, const in float roughness ) {
	return saturate( pow( dotNV + ambientOcclusion, exp2( - 16.0 * roughness - 1.0 ) ) - 1.0 + ambientOcclusion );
}`,l0=`
vec3 geometryPosition = - vViewPosition;
vec3 geometryNormal = normal;
vec3 geometryViewDir = ( isOrthographic ) ? vec3( 0, 0, 1 ) : normalize( vViewPosition );
vec3 geometryClearcoatNormal = vec3( 0.0 );
#ifdef USE_CLEARCOAT
	geometryClearcoatNormal = clearcoatNormal;
#endif
#ifdef USE_IRIDESCENCE
	float dotNVi = saturate( dot( normal, geometryViewDir ) );
	if ( material.iridescenceThickness == 0.0 ) {
		material.iridescence = 0.0;
	} else {
		material.iridescence = saturate( material.iridescence );
	}
	if ( material.iridescence > 0.0 ) {
		vec3 iridescenceFresnelDielectric = evalIridescence( 1.0, material.iridescenceIOR, dotNVi, material.iridescenceThickness, material.specularColor );
		vec3 iridescenceFresnelMetallic = evalIridescence( 1.0, material.iridescenceIOR, dotNVi, material.iridescenceThickness, material.diffuseColor );
		material.iridescenceFresnel = mix( iridescenceFresnelDielectric, iridescenceFresnelMetallic, material.metalness );
		material.iridescenceF0Dielectric = Schlick_to_F0( iridescenceFresnelDielectric, 1.0, dotNVi );
		material.iridescenceF0Metallic = Schlick_to_F0( iridescenceFresnelMetallic, 1.0, dotNVi );
	}
#endif
#ifdef STANDARD
	float dotNVms = saturate( dot( geometryNormal, geometryViewDir ) );
	material.dfg = texture2D( dfgLUT, vec2( material.roughness, dotNVms ) ).rg;
	#if ( NUM_SUN_LIGHTS > 0 || NUM_DIR_LIGHTS > 0 || NUM_POINT_LIGHTS > 0 || NUM_SPOT_LIGHTS > 0 )
		float EssMs = material.dfg.x + material.dfg.y;
		material.multiScatteringCompensation = 1.0 + material.specularColorBlended * ( 1.0 / EssMs - 1.0 );
	#endif
#endif
IncidentLight directLight;
#if ( NUM_POINT_LIGHTS > 0 ) && defined( RE_Direct )
	PointLight pointLight;
	#if defined( USE_SHADOWMAP ) && NUM_POINT_LIGHT_SHADOWS > 0
	PointLightShadow pointLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_POINT_LIGHTS; i ++ ) {
		pointLight = pointLights[ i ];
		getPointLightInfo( pointLight, geometryPosition, directLight );
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_POINT_LIGHT_SHADOWS ) && ( defined( SHADOWMAP_TYPE_PCF ) || defined( SHADOWMAP_TYPE_BASIC ) )
		pointLightShadow = pointLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getPointShadow( pointShadowMap[ i ], pointLightShadow.shadowMapSize, pointLightShadow.shadowIntensity, pointLightShadow.shadowBias, pointLightShadow.shadowRadius, vPointShadowCoord[ i ], pointLightShadow.shadowCameraNear, pointLightShadow.shadowCameraFar ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_SPOT_LIGHTS > 0 ) && defined( RE_Direct )
	SpotLight spotLight;
	vec4 spotColor;
	vec3 spotLightCoord;
	bool inSpotLightMap;
	#if defined( USE_SHADOWMAP ) && NUM_SPOT_LIGHT_SHADOWS > 0
	SpotLightShadow spotLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHTS; i ++ ) {
		spotLight = spotLights[ i ];
		getSpotLightInfo( spotLight, geometryPosition, directLight );
		#if ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS )
		#define SPOT_LIGHT_MAP_INDEX UNROLLED_LOOP_INDEX
		#elif ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
		#define SPOT_LIGHT_MAP_INDEX NUM_SPOT_LIGHT_MAPS
		#else
		#define SPOT_LIGHT_MAP_INDEX ( UNROLLED_LOOP_INDEX - NUM_SPOT_LIGHT_SHADOWS + NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS )
		#endif
		#if ( SPOT_LIGHT_MAP_INDEX < NUM_SPOT_LIGHT_MAPS )
			spotLightCoord = vSpotLightCoord[ i ].xyz / vSpotLightCoord[ i ].w;
			inSpotLightMap = all( lessThan( abs( spotLightCoord * 2. - 1. ), vec3( 1.0 ) ) );
			spotColor = texture2D( spotLightMap[ SPOT_LIGHT_MAP_INDEX ], spotLightCoord.xy );
			directLight.color = inSpotLightMap ? directLight.color * spotColor.rgb : directLight.color;
		#endif
		#undef SPOT_LIGHT_MAP_INDEX
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
		spotLightShadow = spotLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getShadow( spotShadowMap[ i ], spotLightShadow.shadowMapSize, spotLightShadow.shadowIntensity, spotLightShadow.shadowBias, spotLightShadow.shadowRadius, vSpotLightCoord[ i ] ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_SUN_LIGHTS > 0 ) && defined( RE_Direct )
	SunLight sunLight;
	#if defined( USE_SHADOWMAP ) && NUM_SUN_LIGHT_SHADOWS > 0
	SunLightShadow sunLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SUN_LIGHTS; i ++ ) {
		sunLight = sunLights[ i ];
		getSunLightInfo( sunLight, directLight );
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_SUN_LIGHT_SHADOWS )
		sunLightShadow = sunLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getSunShadow( sunShadowMap[ i ], sunLightShadow, UNROLLED_LOOP_INDEX ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_DIR_LIGHTS > 0 ) && defined( RE_Direct )
	DirectionalLight directionalLight;
	#if defined( USE_SHADOWMAP ) && NUM_DIR_LIGHT_SHADOWS > 0
	DirectionalLightShadow directionalLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_DIR_LIGHTS; i ++ ) {
		directionalLight = directionalLights[ i ];
		getDirectionalLightInfo( directionalLight, directLight );
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_DIR_LIGHT_SHADOWS )
		directionalLightShadow = directionalLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getShadow( directionalShadowMap[ i ], directionalLightShadow.shadowMapSize, directionalLightShadow.shadowIntensity, directionalLightShadow.shadowBias, directionalLightShadow.shadowRadius, vDirectionalShadowCoord[ i ] ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_RECT_AREA_LIGHTS > 0 ) && defined( RE_Direct_RectArea )
	RectAreaLight rectAreaLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_RECT_AREA_LIGHTS; i ++ ) {
		rectAreaLight = rectAreaLights[ i ];
		RE_Direct_RectArea( rectAreaLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if defined( RE_IndirectDiffuse )
	vec3 iblIrradiance = vec3( 0.0 );
	vec3 irradiance = getAmbientLightIrradiance( ambientLightColor );
	#if defined( USE_LIGHT_PROBES )
		irradiance += getLightProbeIrradiance( lightProbe, geometryNormal );
	#endif
	#if ( NUM_HEMI_LIGHTS > 0 )
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_HEMI_LIGHTS; i ++ ) {
			irradiance += getHemisphereLightIrradiance( hemisphereLights[ i ], geometryNormal );
		}
		#pragma unroll_loop_end
	#endif
	#if NUM_LIGHT_PROBE_GRIDS > 0
		vec3 probeWorldPos = ( ( vec4( geometryPosition, 1.0 ) - viewMatrix[ 3 ] ) * viewMatrix ).xyz;
		vec3 probeWorldNormal = transformNormalByInverseViewMatrix( geometryNormal, viewMatrix );
		int probeGrid = - 1;
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_LIGHT_PROBE_GRIDS; i ++ ) {
			if ( isInsideLightProbeGrid( probeWorldPos, probeWorldNormal, probesMin[ i ], probesMax[ i ], probesResolution[ i ] ) ) probeGrid = UNROLLED_LOOP_INDEX;
		}
		#pragma unroll_loop_end
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_LIGHT_PROBE_GRIDS; i ++ ) {
			if ( probeGrid == UNROLLED_LOOP_INDEX ) irradiance += getLightProbeGridIrradiance( probesSH[ i ], probesMin[ i ], probesMax[ i ], probesResolution[ i ], probeWorldPos, probeWorldNormal );
		}
		#pragma unroll_loop_end
	#endif
#endif
#if defined( RE_IndirectSpecular )
	vec3 radiance = vec3( 0.0 );
	vec3 clearcoatRadiance = vec3( 0.0 );
#endif`,h0=`#if defined( RE_IndirectDiffuse )
	#ifdef USE_LIGHTMAP
		vec4 lightMapTexel = texture2D( lightMap, vLightMapUv );
		vec3 lightMapIrradiance = lightMapTexel.rgb * lightMapIntensity;
		irradiance += lightMapIrradiance;
	#endif
	#if defined( USE_ENVMAP ) && defined( ENVMAP_TYPE_PMREM )
		#if defined( STANDARD ) || defined( LAMBERT ) || defined( PHONG )
			iblIrradiance += getIBLIrradiance( geometryNormal );
		#endif
	#endif
#endif
#if defined( USE_ENVMAP ) && defined( RE_IndirectSpecular )
	#ifdef USE_ANISOTROPY
		vec3 iblRadiance = getIBLAnisotropyRadiance( geometryViewDir, geometryNormal, material.roughness, material.anisotropyB, material.anisotropy );
	#else
		vec3 iblRadiance = getIBLRadiance( geometryViewDir, geometryNormal, material.roughness );
	#endif
	#ifdef USE_RETROREFLECTION
		#ifdef USE_ANISOTROPY
			vec3 retroIBLRadiance = getIBLAnisotropyRetroRadiance( geometryViewDir, geometryNormal, material.roughness, material.anisotropyB, material.anisotropy );
		#else
			vec3 retroIBLRadiance = getIBLRetroRadiance( geometryViewDir, geometryNormal, material.roughness );
		#endif
		iblRadiance = mix( iblRadiance, retroIBLRadiance, saturate( material.retroreflectivity ) );
	#endif
	radiance += iblRadiance;
	#ifdef USE_CLEARCOAT
		clearcoatRadiance += getIBLRadiance( geometryViewDir, geometryClearcoatNormal, material.clearcoatRoughness );
	#endif
#endif`,u0=`#if defined( RE_IndirectDiffuse )
	#if defined( LAMBERT ) || defined( PHONG )
		irradiance += iblIrradiance;
	#endif
	RE_IndirectDiffuse( irradiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif
#if defined( RE_IndirectSpecular )
	RE_IndirectSpecular( radiance, iblIrradiance, clearcoatRadiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif`,d0=`#if NUM_LIGHT_PROBE_GRIDS > 0
uniform highp sampler3D probesSH[ NUM_LIGHT_PROBE_GRIDS ];
uniform vec3 probesMin[ NUM_LIGHT_PROBE_GRIDS ];
uniform vec3 probesMax[ NUM_LIGHT_PROBE_GRIDS ];
uniform vec3 probesResolution[ NUM_LIGHT_PROBE_GRIDS ];
bool isInsideLightProbeGrid( vec3 worldPos, vec3 worldNormal, vec3 probesMin, vec3 probesMax, vec3 probesResolution ) {
	vec3 spacing = ( probesMax - probesMin ) / probesResolution;
	vec3 samplePos = worldPos + worldNormal * spacing * 0.5;
	vec3 margin = spacing * 0.01;
	return all( greaterThanEqual( samplePos, probesMin - margin ) ) && all( lessThanEqual( samplePos, probesMax + margin ) );
}
vec3 getLightProbeGridIrradiance( highp sampler3D probesSH, vec3 probesMin, vec3 probesMax, vec3 probesResolution, vec3 worldPos, vec3 worldNormal ) {
	vec3 res = probesResolution;
	vec3 gridRange = probesMax - probesMin;
	vec3 probeSpacing = gridRange / res;
	vec3 samplePos = worldPos + worldNormal * probeSpacing * 0.5;
	vec3 uvw = clamp( ( samplePos - probesMin ) / gridRange, 0.5 / res, 1.0 - 0.5 / res );
	float nz          = res.z;
	float paddedSlices = nz + 2.0;
	float atlasDepth  = 7.0 * paddedSlices;
	float uvZBase     = uvw.z * nz + 1.0;
	vec4 s0 = texture( probesSH, vec3( uvw.xy, ( uvZBase                       ) / atlasDepth ) );
	vec4 s1 = texture( probesSH, vec3( uvw.xy, ( uvZBase +       paddedSlices   ) / atlasDepth ) );
	vec4 s2 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 2.0 * paddedSlices   ) / atlasDepth ) );
	vec4 s3 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 3.0 * paddedSlices   ) / atlasDepth ) );
	vec4 s4 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 4.0 * paddedSlices   ) / atlasDepth ) );
	vec4 s5 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 5.0 * paddedSlices   ) / atlasDepth ) );
	vec4 s6 = texture( probesSH, vec3( uvw.xy, ( uvZBase + 6.0 * paddedSlices   ) / atlasDepth ) );
	vec3 c0 = s0.xyz;
	vec3 c1 = vec3( s0.w, s1.xy );
	vec3 c2 = vec3( s1.zw, s2.x );
	vec3 c3 = s2.yzw;
	vec3 c4 = s3.xyz;
	vec3 c5 = vec3( s3.w, s4.xy );
	vec3 c6 = vec3( s4.zw, s5.x );
	vec3 c7 = s5.yzw;
	vec3 c8 = s6.xyz;
	float x = worldNormal.x, y = worldNormal.y, z = worldNormal.z;
	vec3 result = c0 * 0.886227;
	result += c1 * 2.0 * 0.511664 * y;
	result += c2 * 2.0 * 0.511664 * z;
	result += c3 * 2.0 * 0.511664 * x;
	result += c4 * 2.0 * 0.429043 * x * y;
	result += c5 * 2.0 * 0.429043 * y * z;
	result += c6 * ( 0.743125 * z * z - 0.247708 );
	result += c7 * 2.0 * 0.429043 * x * z;
	result += c8 * 0.429043 * ( x * x - y * y );
	return max( result, vec3( 0.0 ) );
}
#endif`,f0=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	gl_FragDepth = vIsPerspective == 0.0 ? gl_FragCoord.z : log2( vFragDepth ) * logDepthBufFC * 0.5;
#endif`,p0=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	uniform float logDepthBufFC;
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,m0=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,g0=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	vFragDepth = 1.0 + gl_Position.w;
	vIsPerspective = float( isPerspectiveMatrix( projectionMatrix ) );
#endif`,x0=`#ifdef USE_MAP
	vec4 sampledDiffuseColor = texture2D( map, vMapUv );
	#ifdef DECODE_VIDEO_TEXTURE
		sampledDiffuseColor = sRGBTransferEOTF( sampledDiffuseColor );
	#endif
	diffuseColor *= sampledDiffuseColor;
#endif`,_0=`#ifdef USE_MAP
	uniform sampler2D map;
#endif`,v0=`#if defined( USE_MAP ) || defined( USE_ALPHAMAP )
	#if defined( USE_POINTS_UV )
		vec2 uv = vUv;
	#else
		vec2 uv = ( uvTransform * vec3( gl_PointCoord.x, 1.0 - gl_PointCoord.y, 1 ) ).xy;
	#endif
#endif
#ifdef USE_MAP
	diffuseColor *= texture2D( map, uv );
#endif
#ifdef USE_ALPHAMAP
	diffuseColor.a *= texture2D( alphaMap, uv ).g;
#endif`,y0=`#if defined( USE_POINTS_UV )
	varying vec2 vUv;
#else
	#if defined( USE_MAP ) || defined( USE_ALPHAMAP )
		uniform mat3 uvTransform;
	#endif
#endif
#ifdef USE_MAP
	uniform sampler2D map;
#endif
#ifdef USE_ALPHAMAP
	uniform sampler2D alphaMap;
#endif`,M0=`float metalnessFactor = metalness;
#ifdef USE_METALNESSMAP
	vec4 texelMetalness = texture2D( metalnessMap, vMetalnessMapUv );
	metalnessFactor *= texelMetalness.b;
#endif`,S0=`#ifdef USE_METALNESSMAP
	uniform sampler2D metalnessMap;
#endif`,E0=`#ifdef USE_INSTANCING_MORPH
	float morphTargetInfluences[ MORPHTARGETS_COUNT ];
	float morphTargetBaseInfluence = texelFetch( morphTexture, ivec2( 0, gl_InstanceID ), 0 ).r;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		morphTargetInfluences[i] =  texelFetch( morphTexture, ivec2( i + 1, gl_InstanceID ), 0 ).r;
	}
#endif`,w0=`#if defined( USE_MORPHCOLORS )
	#if defined( USE_COLOR_ALPHA )
		vColor *= morphTargetBaseInfluence;
	#elif defined( USE_COLOR )
		vColor.rgb *= morphTargetBaseInfluence;
	#endif
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		#if defined( USE_COLOR_ALPHA )
			if ( morphTargetInfluences[ i ] != 0.0 ) vColor += getMorph( gl_VertexID, i, 2 ) * morphTargetInfluences[ i ];
		#elif defined( USE_COLOR )
			if ( morphTargetInfluences[ i ] != 0.0 ) vColor.rgb += getMorph( gl_VertexID, i, 2 ).rgb * morphTargetInfluences[ i ];
		#endif
	}
#endif`,b0=`#ifdef USE_MORPHNORMALS
	objectNormal *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) objectNormal += getMorph( gl_VertexID, i, 1 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,T0=`#ifdef USE_MORPHTARGETS
	#ifndef USE_INSTANCING_MORPH
		uniform float morphTargetBaseInfluence;
		uniform float morphTargetInfluences[ MORPHTARGETS_COUNT ];
	#endif
	uniform sampler2DArray morphTargetsTexture;
	uniform ivec2 morphTargetsTextureSize;
	vec4 getMorph( const in int vertexIndex, const in int morphTargetIndex, const in int offset ) {
		int texelIndex = vertexIndex * MORPHTARGETS_TEXTURE_STRIDE + offset;
		int y = texelIndex / morphTargetsTextureSize.x;
		int x = texelIndex - y * morphTargetsTextureSize.x;
		ivec3 morphUV = ivec3( x, y, morphTargetIndex );
		return texelFetch( morphTargetsTexture, morphUV, 0 );
	}
#endif`,A0=`#ifdef USE_MORPHTARGETS
	transformed *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) transformed += getMorph( gl_VertexID, i, 0 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,R0=`float faceDirection = gl_FrontFacing ? 1.0 : - 1.0;
#ifdef FLAT_SHADED
	vec3 fdx = dFdx( vViewPosition );
	vec3 fdy = dFdy( vViewPosition );
	vec3 normal = normalize( cross( fdx, fdy ) );
#else
	vec3 normal = normalize( vNormal );
	#ifdef DOUBLE_SIDED
		normal *= faceDirection;
	#endif
#endif
#if defined( USE_NORMALMAP_TANGENTSPACE ) || defined( USE_CLEARCOAT_NORMALMAP ) || defined( USE_ANISOTROPY )
	#ifdef USE_TANGENT
		mat3 tbn = mat3( normalize( vTangent ), normalize( vBitangent ), normal );
	#else
		mat3 tbn = getTangentFrame( - vViewPosition, normal,
		#if defined( USE_NORMALMAP )
			vNormalMapUv
		#elif defined( USE_CLEARCOAT_NORMALMAP )
			vClearcoatNormalMapUv
		#else
			vUv
		#endif
		);
	#endif
	#ifdef DOUBLE_SIDED
		tbn[0] *= faceDirection;
		tbn[1] *= faceDirection;
	#endif
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	#ifdef USE_TANGENT
		mat3 tbn2 = mat3( normalize( vTangent ), normalize( vBitangent ), normal );
	#else
		mat3 tbn2 = getTangentFrame( - vViewPosition, normal, vClearcoatNormalMapUv );
	#endif
	#ifdef DOUBLE_SIDED
		tbn2[0] *= faceDirection;
		tbn2[1] *= faceDirection;
	#endif
#endif
vec3 nonPerturbedNormal = normal;`,C0=`#ifdef USE_NORMALMAP_OBJECTSPACE
	normal = texture2D( normalMap, vNormalMapUv ).xyz * 2.0 - 1.0;
	#ifdef FLIP_SIDED
		normal = - normal;
	#endif
	#ifdef DOUBLE_SIDED
		normal = normal * faceDirection;
	#endif
	normal = normalize( normalMatrix * normal );
#elif defined( USE_NORMALMAP_TANGENTSPACE )
	vec3 mapN = texture2D( normalMap, vNormalMapUv ).xyz * 2.0 - 1.0;
	#if defined( USE_PACKED_NORMALMAP )
		mapN = vec3( mapN.xy, sqrt( saturate( 1.0 - dot( mapN.xy, mapN.xy ) ) ) );
	#endif
	mapN.xy *= normalScale;
	normal = normalize( tbn * mapN );
#elif defined( USE_BUMPMAP )
	normal = perturbNormalArb( - vViewPosition, normal, dHdxy_fwd(), faceDirection );
#endif`,P0=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,I0=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,L0=`#ifndef FLAT_SHADED
	vNormal = normalize( transformedNormal );
	#ifdef USE_TANGENT
		vTangent = normalize( transformedTangent );
		vBitangent = normalize( cross( vNormal, vTangent ) * tangent.w );
		#ifdef FLIP_SIDED
			vBitangent = - vBitangent;
		#endif
	#endif
#endif`,D0=`#ifdef USE_NORMALMAP
	uniform sampler2D normalMap;
	uniform vec2 normalScale;
#endif
#ifdef USE_NORMALMAP_OBJECTSPACE
	uniform mat3 normalMatrix;
#endif
#if ! defined ( USE_TANGENT ) && ( defined ( USE_NORMALMAP_TANGENTSPACE ) || defined ( USE_CLEARCOAT_NORMALMAP ) || defined( USE_ANISOTROPY ) )
	mat3 getTangentFrame( vec3 eye_pos, vec3 surf_norm, vec2 uv ) {
		vec3 q0 = dFdx( eye_pos.xyz );
		vec3 q1 = dFdy( eye_pos.xyz );
		vec2 st0 = dFdx( uv.st );
		vec2 st1 = dFdy( uv.st );
		vec3 N = surf_norm;
		vec3 q1perp = cross( q1, N );
		vec3 q0perp = cross( N, q0 );
		vec3 T = q1perp * st0.x + q0perp * st1.x;
		vec3 B = q1perp * st0.y + q0perp * st1.y;
		float det = max( dot( T, T ), dot( B, B ) );
		float scale = ( det == 0.0 ) ? 0.0 : inversesqrt( det );
		return mat3( T * scale, B * scale, N );
	}
#endif`,N0=`#ifdef USE_CLEARCOAT
	vec3 clearcoatNormal = nonPerturbedNormal;
#endif`,U0=`#ifdef USE_CLEARCOAT_NORMALMAP
	vec3 clearcoatMapN = texture2D( clearcoatNormalMap, vClearcoatNormalMapUv ).xyz * 2.0 - 1.0;
	clearcoatMapN.xy *= clearcoatNormalScale;
	clearcoatNormal = normalize( tbn2 * clearcoatMapN );
#endif`,F0=`#ifdef USE_CLEARCOATMAP
	uniform sampler2D clearcoatMap;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	uniform sampler2D clearcoatNormalMap;
	uniform vec2 clearcoatNormalScale;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	uniform sampler2D clearcoatRoughnessMap;
#endif`,O0=`#ifdef USE_IRIDESCENCEMAP
	uniform sampler2D iridescenceMap;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	uniform sampler2D iridescenceThicknessMap;
#endif`,B0=`#ifdef OPAQUE
diffuseColor.a = 1.0;
#endif
#ifdef USE_TRANSMISSION
diffuseColor.a *= material.transmissionAlpha;
#endif
gl_FragColor = vec4( outgoingLight, diffuseColor.a );`,z0=`vec3 packNormalToRGB( const in vec3 normal ) {
	return normalize( normal ) * 0.5 + 0.5;
}
vec3 unpackRGBToNormal( const in vec3 rgb ) {
	return 2.0 * rgb.xyz - 1.0;
}
const float PackUpscale = 256. / 255.;const float UnpackDownscale = 255. / 256.;const float ShiftRight8 = 1. / 256.;
const float Inv255 = 1. / 255.;
const vec4 PackFactors = vec4( 1.0, 256.0, 256.0 * 256.0, 256.0 * 256.0 * 256.0 );
const vec2 UnpackFactors2 = vec2( UnpackDownscale, 1.0 / PackFactors.g );
const vec3 UnpackFactors3 = vec3( UnpackDownscale / PackFactors.rg, 1.0 / PackFactors.b );
const vec4 UnpackFactors4 = vec4( UnpackDownscale / PackFactors.rgb, 1.0 / PackFactors.a );
vec4 packDepthToRGBA( const in float v ) {
	if( v <= 0.0 )
		return vec4( 0., 0., 0., 0. );
	if( v >= 1.0 )
		return vec4( 1., 1., 1., 1. );
	float vuf;
	float af = modf( v * PackFactors.a, vuf );
	float bf = modf( vuf * ShiftRight8, vuf );
	float gf = modf( vuf * ShiftRight8, vuf );
	return vec4( vuf * Inv255, gf * PackUpscale, bf * PackUpscale, af );
}
vec3 packDepthToRGB( const in float v ) {
	if( v <= 0.0 )
		return vec3( 0., 0., 0. );
	if( v >= 1.0 )
		return vec3( 1., 1., 1. );
	float vuf;
	float bf = modf( v * PackFactors.b, vuf );
	float gf = modf( vuf * ShiftRight8, vuf );
	return vec3( vuf * Inv255, gf * PackUpscale, bf );
}
vec2 packDepthToRG( const in float v ) {
	if( v <= 0.0 )
		return vec2( 0., 0. );
	if( v >= 1.0 )
		return vec2( 1., 1. );
	float vuf;
	float gf = modf( v * 256., vuf );
	return vec2( vuf * Inv255, gf );
}
float unpackRGBAToDepth( const in vec4 v ) {
	return dot( v, UnpackFactors4 );
}
float unpackRGBToDepth( const in vec3 v ) {
	return dot( v, UnpackFactors3 );
}
float unpackRGToDepth( const in vec2 v ) {
	return v.r * UnpackFactors2.r + v.g * UnpackFactors2.g;
}
vec4 pack2HalfToRGBA( const in vec2 v ) {
	vec4 r = vec4( v.x, fract( v.x * 255.0 ), v.y, fract( v.y * 255.0 ) );
	return vec4( r.x - r.y / 255.0, r.y, r.z - r.w / 255.0, r.w );
}
vec2 unpackRGBATo2Half( const in vec4 v ) {
	return vec2( v.x + ( v.y / 255.0 ), v.z + ( v.w / 255.0 ) );
}
float viewZToOrthographicDepth( const in float viewZ, const in float near, const in float far ) {
	return ( viewZ + near ) / ( near - far );
}
float orthographicDepthToViewZ( const in float depth, const in float near, const in float far ) {
	#ifdef USE_REVERSED_DEPTH_BUFFER
	
		return depth * ( far - near ) - far;
	#else
		return depth * ( near - far ) - near;
	#endif
}
float viewZToPerspectiveDepth( const in float viewZ, const in float near, const in float far ) {
	return ( ( near + viewZ ) * far ) / ( ( far - near ) * viewZ );
}
float perspectiveDepthToViewZ( const in float depth, const in float near, const in float far ) {
	
	#ifdef USE_REVERSED_DEPTH_BUFFER
		return ( near * far ) / ( ( near - far ) * depth - near );
	#else
		return ( near * far ) / ( ( far - near ) * depth - far );
	#endif
}`,H0=`#ifdef PREMULTIPLIED_ALPHA
	gl_FragColor.rgb *= gl_FragColor.a;
#endif`,k0=`vec4 mvPosition = vec4( transformed, 1.0 );
#ifdef USE_BATCHING
	mvPosition = batchingMatrix * mvPosition;
#endif
#ifdef USE_INSTANCING
	mvPosition = instanceMatrix * mvPosition;
#endif
mvPosition = modelViewMatrix * mvPosition;
gl_Position = projectionMatrix * mvPosition;`,G0=`#ifdef DITHERING
	gl_FragColor.rgb = dithering( gl_FragColor.rgb );
#endif`,V0=`#ifdef DITHERING
	vec3 dithering( vec3 color ) {
		float grid_position = rand( gl_FragCoord.xy );
		vec3 dither_shift_RGB = vec3( 0.25 / 255.0, -0.25 / 255.0, 0.25 / 255.0 );
		dither_shift_RGB = mix( 2.0 * dither_shift_RGB, -2.0 * dither_shift_RGB, grid_position );
		return color + dither_shift_RGB;
	}
#endif`,W0=`float roughnessFactor = roughness;
#ifdef USE_ROUGHNESSMAP
	vec4 texelRoughness = texture2D( roughnessMap, vRoughnessMapUv );
	roughnessFactor *= texelRoughness.g;
#endif`,X0=`#ifdef USE_ROUGHNESSMAP
	uniform sampler2D roughnessMap;
#endif`,q0=`#if NUM_SPOT_LIGHT_COORDS > 0
	varying vec4 vSpotLightCoord[ NUM_SPOT_LIGHT_COORDS ];
#endif
#if NUM_SPOT_LIGHT_MAPS > 0
	uniform sampler2D spotLightMap[ NUM_SPOT_LIGHT_MAPS ];
#endif
#ifdef USE_SHADOWMAP
	#if NUM_SUN_LIGHT_SHADOWS > 0
		#define SUN_LIGHT_CASCADES 2
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform sampler2DShadow sunShadowMap[ NUM_SUN_LIGHT_SHADOWS ];
		#else
			uniform sampler2D sunShadowMap[ NUM_SUN_LIGHT_SHADOWS ];
		#endif
		uniform mat4 sunShadowMatrix[ NUM_SUN_LIGHT_SHADOWS * SUN_LIGHT_CASCADES ];
		uniform vec4 sunShadowCascade[ NUM_SUN_LIGHT_SHADOWS * SUN_LIGHT_CASCADES ];
		varying vec4 vSunShadowWorldPosition;
		varying vec3 vSunShadowWorldNormal;
		struct SunLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform SunLightShadow sunLightShadows[ NUM_SUN_LIGHT_SHADOWS ];
	#endif
	#if NUM_DIR_LIGHT_SHADOWS > 0
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform sampler2DShadow directionalShadowMap[ NUM_DIR_LIGHT_SHADOWS ];
		#else
			uniform sampler2D directionalShadowMap[ NUM_DIR_LIGHT_SHADOWS ];
		#endif
		varying vec4 vDirectionalShadowCoord[ NUM_DIR_LIGHT_SHADOWS ];
		struct DirectionalLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform DirectionalLightShadow directionalLightShadows[ NUM_DIR_LIGHT_SHADOWS ];
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform sampler2DShadow spotShadowMap[ NUM_SPOT_LIGHT_SHADOWS ];
		#else
			uniform sampler2D spotShadowMap[ NUM_SPOT_LIGHT_SHADOWS ];
		#endif
		struct SpotLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform SpotLightShadow spotLightShadows[ NUM_SPOT_LIGHT_SHADOWS ];
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform samplerCubeShadow pointShadowMap[ NUM_POINT_LIGHT_SHADOWS ];
		#elif defined( SHADOWMAP_TYPE_BASIC )
			uniform samplerCube pointShadowMap[ NUM_POINT_LIGHT_SHADOWS ];
		#endif
		varying vec4 vPointShadowCoord[ NUM_POINT_LIGHT_SHADOWS ];
		struct PointLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
			float shadowCameraNear;
			float shadowCameraFar;
		};
		uniform PointLightShadow pointLightShadows[ NUM_POINT_LIGHT_SHADOWS ];
	#endif
	#if defined( SHADOWMAP_TYPE_PCF )
		float interleavedGradientNoise( vec2 position ) {
			return fract( 52.9829189 * fract( dot( position, vec2( 0.06711056, 0.00583715 ) ) ) );
		}
		vec2 vogelDiskSample( int sampleIndex, int samplesCount, float phi ) {
			const float goldenAngle = 2.399963229728653;
			float r = sqrt( ( float( sampleIndex ) + 0.5 ) / float( samplesCount ) );
			float theta = float( sampleIndex ) * goldenAngle + phi;
			return vec2( cos( theta ), sin( theta ) ) * r;
		}
	#endif
	#if defined( SHADOWMAP_TYPE_PCF )
		float getShadow( sampler2DShadow shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord ) {
			float shadow = 1.0;
			shadowCoord.xyz /= shadowCoord.w;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				shadowCoord.z -= shadowBias;
			#else
				shadowCoord.z += shadowBias;
			#endif
			bool inFrustum = shadowCoord.x >= 0.0 && shadowCoord.x <= 1.0 && shadowCoord.y >= 0.0 && shadowCoord.y <= 1.0;
			bool frustumTest = inFrustum && shadowCoord.z <= 1.0;
			if ( frustumTest ) {
				vec2 texelSize = vec2( 1.0 ) / shadowMapSize;
				vec2 radius = shadowRadius * texelSize;
				float phi = interleavedGradientNoise( gl_FragCoord.xy ) * PI2;
				shadow = (
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 0, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 1, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 2, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 3, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 4, 5, phi ) * radius, shadowCoord.z ) )
				) * 0.2;
			}
			return mix( 1.0, shadow, shadowIntensity );
		}
	#elif defined( SHADOWMAP_TYPE_VSM )
		float getShadow( sampler2D shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord ) {
			float shadow = 1.0;
			shadowCoord.xyz /= shadowCoord.w;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				shadowCoord.z -= shadowBias;
			#else
				shadowCoord.z += shadowBias;
			#endif
			bool inFrustum = shadowCoord.x >= 0.0 && shadowCoord.x <= 1.0 && shadowCoord.y >= 0.0 && shadowCoord.y <= 1.0;
			bool frustumTest = inFrustum && shadowCoord.z <= 1.0;
			if ( frustumTest ) {
				vec2 distribution = texture2D( shadowMap, shadowCoord.xy ).rg;
				float mean = distribution.x;
				float variance = distribution.y * distribution.y;
				#ifdef USE_REVERSED_DEPTH_BUFFER
					float hard_shadow = step( mean, shadowCoord.z );
				#else
					float hard_shadow = step( shadowCoord.z, mean );
				#endif
				
				if ( hard_shadow == 1.0 ) {
					shadow = 1.0;
				} else {
					variance = max( variance, 0.0000001 );
					float d = shadowCoord.z - mean;
					float p_max = variance / ( variance + d * d );
					p_max = clamp( ( p_max - 0.3 ) / 0.65, 0.0, 1.0 );
					shadow = max( hard_shadow, p_max );
				}
			}
			return mix( 1.0, shadow, shadowIntensity );
		}
	#else
		float getShadow( sampler2D shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord ) {
			float shadow = 1.0;
			shadowCoord.xyz /= shadowCoord.w;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				shadowCoord.z -= shadowBias;
			#else
				shadowCoord.z += shadowBias;
			#endif
			bool inFrustum = shadowCoord.x >= 0.0 && shadowCoord.x <= 1.0 && shadowCoord.y >= 0.0 && shadowCoord.y <= 1.0;
			bool frustumTest = inFrustum && shadowCoord.z <= 1.0;
			if ( frustumTest ) {
				float depth = texture2D( shadowMap, shadowCoord.xy ).r;
				#ifdef USE_REVERSED_DEPTH_BUFFER
					shadow = step( depth, shadowCoord.z );
				#else
					shadow = step( shadowCoord.z, depth );
				#endif
			}
			return mix( 1.0, shadow, shadowIntensity );
		}
	#endif
	#if NUM_SUN_LIGHT_SHADOWS > 0
		float getSunShadow(
			#if defined( SHADOWMAP_TYPE_PCF )
				sampler2DShadow shadowMap,
			#else
				sampler2D shadowMap,
			#endif
			SunLightShadow sunLightShadow,
			int shadowIndex
		) {
			vec4 shadowWorldPosition = vec4( vSunShadowWorldPosition.xyz + vSunShadowWorldNormal * sunLightShadow.shadowNormalBias, 1.0 );
			float viewDepth = vSunShadowWorldPosition.w;
			int cascadeOffset = shadowIndex * SUN_LIGHT_CASCADES;
			float shadow = 1.0;
			for ( int i = SUN_LIGHT_CASCADES - 1; i >= 0; i -- ) {
				vec4 cascade = sunShadowCascade[ cascadeOffset + i ];
				if ( viewDepth >= cascade.x && viewDepth < cascade.y ) {
					float cascadeShadow = getShadow(
						shadowMap,
						sunLightShadow.shadowMapSize,
						sunLightShadow.shadowIntensity,
						sunLightShadow.shadowBias,
						sunLightShadow.shadowRadius,
						sunShadowMatrix[ cascadeOffset + i ] * shadowWorldPosition
					);
					shadow = mix( cascadeShadow, shadow, smoothstep( cascade.z, cascade.y, viewDepth ) );
				}
			}
			return shadow;
		}
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
	#if defined( SHADOWMAP_TYPE_PCF )
	float getPointShadow( samplerCubeShadow shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord, float shadowCameraNear, float shadowCameraFar ) {
		float shadow = 1.0;
		vec3 lightToPosition = shadowCoord.xyz;
		vec3 bd3D = normalize( lightToPosition );
		vec3 absVec = abs( lightToPosition );
		float viewSpaceZ = max( max( absVec.x, absVec.y ), absVec.z );
		if ( viewSpaceZ - shadowCameraFar <= 0.0 && viewSpaceZ - shadowCameraNear >= 0.0 ) {
			float lightDistance = length( lightToPosition );
			float depthRange = shadowCameraFar - shadowCameraNear;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				float depthA = - shadowCameraNear / depthRange - shadowBias;
				float depthB = shadowCameraNear * shadowCameraFar / ( depthRange * lightDistance );
			#else
				float depthA = shadowCameraFar / depthRange + shadowBias;
				float depthB = - shadowCameraNear * shadowCameraFar / ( depthRange * lightDistance );
			#endif
			float texelSize = shadowRadius / shadowMapSize.x;
			vec3 absDir = abs( bd3D );
			vec3 tangent = absDir.x > absDir.z ? vec3( 0.0, 1.0, 0.0 ) : vec3( 1.0, 0.0, 0.0 );
			tangent = normalize( cross( bd3D, tangent ) );
			vec3 bitangent = cross( bd3D, tangent );
			float phi = interleavedGradientNoise( gl_FragCoord.xy ) * PI2;
			shadow = 0.0;
			for ( int i = 0; i < 5; i ++ ) {
				vec2 offset = vogelDiskSample( i, 5, phi );
				vec3 direction = bd3D + ( tangent * offset.x + bitangent * offset.y ) * texelSize;
				vec3 absDirection = abs( direction );
				float dp = depthA + depthB / max( max( absDirection.x, absDirection.y ), absDirection.z );
				shadow += texture( shadowMap, vec4( direction, dp ) );
			}
			shadow *= 0.2;
		}
		return mix( 1.0, shadow, shadowIntensity );
	}
	#elif defined( SHADOWMAP_TYPE_BASIC )
	float getPointShadow( samplerCube shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord, float shadowCameraNear, float shadowCameraFar ) {
		float shadow = 1.0;
		vec3 lightToPosition = shadowCoord.xyz;
		vec3 absVec = abs( lightToPosition );
		float viewSpaceZ = max( max( absVec.x, absVec.y ), absVec.z );
		if ( viewSpaceZ - shadowCameraFar <= 0.0 && viewSpaceZ - shadowCameraNear >= 0.0 ) {
			float dp = ( shadowCameraFar * ( viewSpaceZ - shadowCameraNear ) ) / ( viewSpaceZ * ( shadowCameraFar - shadowCameraNear ) );
			dp += shadowBias;
			vec3 bd3D = normalize( lightToPosition );
			float depth = textureCube( shadowMap, bd3D ).r;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				depth = 1.0 - depth;
			#endif
			shadow = step( dp, depth );
		}
		return mix( 1.0, shadow, shadowIntensity );
	}
	#endif
	#endif
#endif`,Y0=`#if NUM_SPOT_LIGHT_COORDS > 0
	uniform mat4 spotLightMatrix[ NUM_SPOT_LIGHT_COORDS ];
	varying vec4 vSpotLightCoord[ NUM_SPOT_LIGHT_COORDS ];
#endif
#ifdef USE_SHADOWMAP
	#if NUM_SUN_LIGHT_SHADOWS > 0
		varying vec4 vSunShadowWorldPosition;
		varying vec3 vSunShadowWorldNormal;
	#endif
	#if NUM_DIR_LIGHT_SHADOWS > 0
		uniform mat4 directionalShadowMatrix[ NUM_DIR_LIGHT_SHADOWS ];
		varying vec4 vDirectionalShadowCoord[ NUM_DIR_LIGHT_SHADOWS ];
		struct DirectionalLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform DirectionalLightShadow directionalLightShadows[ NUM_DIR_LIGHT_SHADOWS ];
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
		struct SpotLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform SpotLightShadow spotLightShadows[ NUM_SPOT_LIGHT_SHADOWS ];
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		uniform mat4 pointShadowMatrix[ NUM_POINT_LIGHT_SHADOWS ];
		varying vec4 vPointShadowCoord[ NUM_POINT_LIGHT_SHADOWS ];
		struct PointLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
			float shadowCameraNear;
			float shadowCameraFar;
		};
		uniform PointLightShadow pointLightShadows[ NUM_POINT_LIGHT_SHADOWS ];
	#endif
#endif`,Z0=`#if ( defined( USE_SHADOWMAP ) && ( NUM_DIR_LIGHT_SHADOWS > 0 || NUM_SUN_LIGHT_SHADOWS > 0 || NUM_POINT_LIGHT_SHADOWS > 0 ) ) || ( NUM_SPOT_LIGHT_COORDS > 0 )
	#ifdef HAS_NORMAL
		vec3 shadowWorldNormal = transformNormalByInverseViewMatrix( transformedNormal, viewMatrix );
	#else
		vec3 shadowWorldNormal = vec3( 0.0 );
	#endif
	vec4 shadowWorldPosition;
#endif
#if defined( USE_SHADOWMAP )
	#if NUM_SUN_LIGHT_SHADOWS > 0
		vSunShadowWorldPosition = vec4( worldPosition.xyz, - mvPosition.z );
		vSunShadowWorldNormal = shadowWorldNormal;
	#endif
	#if NUM_DIR_LIGHT_SHADOWS > 0
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_DIR_LIGHT_SHADOWS; i ++ ) {
			shadowWorldPosition = worldPosition + vec4( shadowWorldNormal * directionalLightShadows[ i ].shadowNormalBias, 0 );
			vDirectionalShadowCoord[ i ] = directionalShadowMatrix[ i ] * shadowWorldPosition;
		}
		#pragma unroll_loop_end
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_POINT_LIGHT_SHADOWS; i ++ ) {
			shadowWorldPosition = worldPosition + vec4( shadowWorldNormal * pointLightShadows[ i ].shadowNormalBias, 0 );
			vPointShadowCoord[ i ] = pointShadowMatrix[ i ] * shadowWorldPosition;
		}
		#pragma unroll_loop_end
	#endif
#endif
#if NUM_SPOT_LIGHT_COORDS > 0
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHT_COORDS; i ++ ) {
		shadowWorldPosition = worldPosition;
		#if ( defined( USE_SHADOWMAP ) && UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
			shadowWorldPosition.xyz += shadowWorldNormal * spotLightShadows[ i ].shadowNormalBias;
		#endif
		vSpotLightCoord[ i ] = spotLightMatrix[ i ] * shadowWorldPosition;
	}
	#pragma unroll_loop_end
#endif`,$0=`float getShadowMask() {
	float shadow = 1.0;
	#ifdef USE_SHADOWMAP
	#if NUM_SUN_LIGHT_SHADOWS > 0
	SunLightShadow sunLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SUN_LIGHT_SHADOWS; i ++ ) {
		sunLight = sunLightShadows[ i ];
		shadow *= receiveShadow ? getSunShadow( sunShadowMap[ i ], sunLight, UNROLLED_LOOP_INDEX ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#if NUM_DIR_LIGHT_SHADOWS > 0
	DirectionalLightShadow directionalLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_DIR_LIGHT_SHADOWS; i ++ ) {
		directionalLight = directionalLightShadows[ i ];
		shadow *= receiveShadow ? getShadow( directionalShadowMap[ i ], directionalLight.shadowMapSize, directionalLight.shadowIntensity, directionalLight.shadowBias, directionalLight.shadowRadius, vDirectionalShadowCoord[ i ] ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
	SpotLightShadow spotLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHT_SHADOWS; i ++ ) {
		spotLight = spotLightShadows[ i ];
		shadow *= receiveShadow ? getShadow( spotShadowMap[ i ], spotLight.shadowMapSize, spotLight.shadowIntensity, spotLight.shadowBias, spotLight.shadowRadius, vSpotLightCoord[ i ] ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0 && ( defined( SHADOWMAP_TYPE_PCF ) || defined( SHADOWMAP_TYPE_BASIC ) )
	PointLightShadow pointLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_POINT_LIGHT_SHADOWS; i ++ ) {
		pointLight = pointLightShadows[ i ];
		shadow *= receiveShadow ? getPointShadow( pointShadowMap[ i ], pointLight.shadowMapSize, pointLight.shadowIntensity, pointLight.shadowBias, pointLight.shadowRadius, vPointShadowCoord[ i ], pointLight.shadowCameraNear, pointLight.shadowCameraFar ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#endif
	return shadow;
}`,J0=`#ifdef USE_SKINNING
	mat4 boneMatX = getBoneMatrix( skinIndex.x );
	mat4 boneMatY = getBoneMatrix( skinIndex.y );
	mat4 boneMatZ = getBoneMatrix( skinIndex.z );
	mat4 boneMatW = getBoneMatrix( skinIndex.w );
#endif`,K0=`#ifdef USE_SKINNING
	uniform mat4 bindMatrix;
	uniform mat4 bindMatrixInverse;
	uniform highp sampler2D boneTexture;
	mat4 getBoneMatrix( const in float i ) {
		int size = textureSize( boneTexture, 0 ).x;
		int j = int( i ) * 4;
		int x = j % size;
		int y = j / size;
		vec4 v1 = texelFetch( boneTexture, ivec2( x, y ), 0 );
		vec4 v2 = texelFetch( boneTexture, ivec2( x + 1, y ), 0 );
		vec4 v3 = texelFetch( boneTexture, ivec2( x + 2, y ), 0 );
		vec4 v4 = texelFetch( boneTexture, ivec2( x + 3, y ), 0 );
		return mat4( v1, v2, v3, v4 );
	}
#endif`,j0=`#ifdef USE_SKINNING
	vec4 skinVertex = bindMatrix * vec4( transformed, 1.0 );
	vec4 skinned = vec4( 0.0 );
	skinned += boneMatX * skinVertex * skinWeight.x;
	skinned += boneMatY * skinVertex * skinWeight.y;
	skinned += boneMatZ * skinVertex * skinWeight.z;
	skinned += boneMatW * skinVertex * skinWeight.w;
	transformed = ( bindMatrixInverse * skinned ).xyz;
#endif`,Q0=`#ifdef USE_SKINNING
	mat4 skinMatrix = mat4( 0.0 );
	skinMatrix += skinWeight.x * boneMatX;
	skinMatrix += skinWeight.y * boneMatY;
	skinMatrix += skinWeight.z * boneMatZ;
	skinMatrix += skinWeight.w * boneMatW;
	skinMatrix = bindMatrixInverse * skinMatrix * bindMatrix;
	objectNormal = vec4( skinMatrix * vec4( objectNormal, 0.0 ) ).xyz;
	#ifdef USE_TANGENT
		objectTangent = vec4( skinMatrix * vec4( objectTangent, 0.0 ) ).xyz;
	#endif
#endif`,tm=`float specularStrength;
#ifdef USE_SPECULARMAP
	vec4 texelSpecular = texture2D( specularMap, vSpecularMapUv );
	specularStrength = texelSpecular.r;
#else
	specularStrength = 1.0;
#endif`,em=`#ifdef USE_SPECULARMAP
	uniform sampler2D specularMap;
#endif`,nm=`#if defined( TONE_MAPPING )
	gl_FragColor.rgb = toneMapping( gl_FragColor.rgb );
#endif`,im=`#ifndef saturate
#define saturate( a ) clamp( a, 0.0, 1.0 )
#endif
uniform float toneMappingExposure;
vec3 LinearToneMapping( vec3 color ) {
	return saturate( toneMappingExposure * color );
}
vec3 ReinhardToneMapping( vec3 color ) {
	color *= toneMappingExposure;
	return saturate( color / ( vec3( 1.0 ) + color ) );
}
vec3 CineonToneMapping( vec3 color ) {
	color *= toneMappingExposure;
	color = max( vec3( 0.0 ), color - 0.004 );
	return pow( ( color * ( 6.2 * color + 0.5 ) ) / ( color * ( 6.2 * color + 1.7 ) + 0.06 ), vec3( 2.2 ) );
}
vec3 RRTAndODTFit( vec3 v ) {
	vec3 a = v * ( v + 0.0245786 ) - 0.000090537;
	vec3 b = v * ( 0.983729 * v + 0.4329510 ) + 0.238081;
	return a / b;
}
vec3 ACESFilmicToneMapping( vec3 color ) {
	const mat3 ACESInputMat = mat3(
		vec3( 0.59719, 0.07600, 0.02840 ),		vec3( 0.35458, 0.90834, 0.13383 ),
		vec3( 0.04823, 0.01566, 0.83777 )
	);
	const mat3 ACESOutputMat = mat3(
		vec3(  1.60475, -0.10208, -0.00327 ),		vec3( -0.53108,  1.10813, -0.07276 ),
		vec3( -0.07367, -0.00605,  1.07602 )
	);
	color *= toneMappingExposure / 0.6;
	color = ACESInputMat * color;
	color = RRTAndODTFit( color );
	color = ACESOutputMat * color;
	return saturate( color );
}
const mat3 LINEAR_REC2020_TO_LINEAR_SRGB = mat3(
	vec3( 1.6605, - 0.1246, - 0.0182 ),
	vec3( - 0.5876, 1.1329, - 0.1006 ),
	vec3( - 0.0728, - 0.0083, 1.1187 )
);
const mat3 LINEAR_SRGB_TO_LINEAR_REC2020 = mat3(
	vec3( 0.6274, 0.0691, 0.0164 ),
	vec3( 0.3293, 0.9195, 0.0880 ),
	vec3( 0.0433, 0.0113, 0.8956 )
);
vec3 agxDefaultContrastApprox( vec3 x ) {
	vec3 x2 = x * x;
	vec3 x4 = x2 * x2;
	return + 15.5 * x4 * x2
		- 40.14 * x4 * x
		+ 31.96 * x4
		- 6.868 * x2 * x
		+ 0.4298 * x2
		+ 0.1191 * x
		- 0.00232;
}
vec3 AgXToneMapping( vec3 color ) {
	const mat3 AgXInsetMatrix = mat3(
		vec3( 0.856627153315983, 0.137318972929847, 0.11189821299995 ),
		vec3( 0.0951212405381588, 0.761241990602591, 0.0767994186031903 ),
		vec3( 0.0482516061458583, 0.101439036467562, 0.811302368396859 )
	);
	const mat3 AgXOutsetMatrix = mat3(
		vec3( 1.1271005818144368, - 0.1413297634984383, - 0.14132976349843826 ),
		vec3( - 0.11060664309660323, 1.157823702216272, - 0.11060664309660294 ),
		vec3( - 0.016493938717834573, - 0.016493938717834257, 1.2519364065950405 )
	);
	const float AgxMinEv = - 12.47393;	const float AgxMaxEv = 4.026069;
	color *= toneMappingExposure;
	color = LINEAR_SRGB_TO_LINEAR_REC2020 * color;
	color = AgXInsetMatrix * color;
	color = max( color, 1e-10 );	color = log2( color );
	color = ( color - AgxMinEv ) / ( AgxMaxEv - AgxMinEv );
	color = clamp( color, 0.0, 1.0 );
	color = agxDefaultContrastApprox( color );
	color = AgXOutsetMatrix * color;
	color = pow( max( vec3( 0.0 ), color ), vec3( 2.2 ) );
	color = LINEAR_REC2020_TO_LINEAR_SRGB * color;
	color = clamp( color, 0.0, 1.0 );
	return color;
}
vec3 NeutralToneMapping( vec3 color ) {
	const float StartCompression = 0.8 - 0.04;
	const float Desaturation = 0.15;
	color *= toneMappingExposure;
	float x = min( color.r, min( color.g, color.b ) );
	float offset = x < 0.08 ? x - 6.25 * x * x : 0.04;
	color -= offset;
	float peak = max( color.r, max( color.g, color.b ) );
	if ( peak < StartCompression ) return color;
	float d = 1. - StartCompression;
	float newPeak = 1. - d * d / ( peak + d - StartCompression );
	color *= newPeak / peak;
	float g = 1. - 1. / ( Desaturation * ( peak - newPeak ) + 1. );
	return mix( color, vec3( newPeak ), g );
}
vec3 CustomToneMapping( vec3 color ) { return color; }`,sm=`#ifdef USE_TRANSMISSION
	material.transmission = transmission;
	material.transmissionAlpha = 1.0;
	material.thickness = thickness;
	material.attenuationDistance = attenuationDistance;
	material.attenuationColor = attenuationColor;
	#ifdef USE_TRANSMISSIONMAP
		material.transmission *= texture2D( transmissionMap, vTransmissionMapUv ).r;
	#endif
	#ifdef USE_THICKNESSMAP
		material.thickness *= texture2D( thicknessMap, vThicknessMapUv ).g;
	#endif
	vec3 pos = vWorldPosition;
	vec3 v = normalize( cameraPosition - pos );
	vec3 n = transformNormalByInverseViewMatrix( normal, viewMatrix );
	vec4 transmitted = getIBLVolumeRefraction(
		n, v, material.roughness, material.diffuseContribution, material.specularColorBlended, material.specularF90,
		pos, modelMatrix, viewMatrix, projectionMatrix, material.dispersion, material.ior, material.thickness,
		material.attenuationColor, material.attenuationDistance );
	material.transmissionAlpha = mix( material.transmissionAlpha, transmitted.a, material.transmission );
	totalDiffuse = mix( totalDiffuse, transmitted.rgb, material.transmission );
#endif`,rm=`#ifdef USE_TRANSMISSION
	uniform float transmission;
	uniform float thickness;
	uniform float attenuationDistance;
	uniform vec3 attenuationColor;
	#ifdef USE_TRANSMISSIONMAP
		uniform sampler2D transmissionMap;
	#endif
	#ifdef USE_THICKNESSMAP
		uniform sampler2D thicknessMap;
	#endif
	uniform vec2 transmissionSamplerSize;
	uniform sampler2D transmissionSamplerMap;
	uniform mat4 modelMatrix;
	uniform mat4 projectionMatrix;
	varying vec3 vWorldPosition;
	float w0( float a ) {
		return ( 1.0 / 6.0 ) * ( a * ( a * ( - a + 3.0 ) - 3.0 ) + 1.0 );
	}
	float w1( float a ) {
		return ( 1.0 / 6.0 ) * ( a *  a * ( 3.0 * a - 6.0 ) + 4.0 );
	}
	float w2( float a ){
		return ( 1.0 / 6.0 ) * ( a * ( a * ( - 3.0 * a + 3.0 ) + 3.0 ) + 1.0 );
	}
	float w3( float a ) {
		return ( 1.0 / 6.0 ) * ( a * a * a );
	}
	float g0( float a ) {
		return w0( a ) + w1( a );
	}
	float g1( float a ) {
		return w2( a ) + w3( a );
	}
	float h0( float a ) {
		return - 1.0 + w1( a ) / ( w0( a ) + w1( a ) );
	}
	float h1( float a ) {
		return 1.0 + w3( a ) / ( w2( a ) + w3( a ) );
	}
	vec4 bicubic( sampler2D tex, vec2 uv, vec4 texelSize, float lod ) {
		uv = uv * texelSize.zw + 0.5;
		vec2 iuv = floor( uv );
		vec2 fuv = fract( uv );
		float g0x = g0( fuv.x );
		float g1x = g1( fuv.x );
		float h0x = h0( fuv.x );
		float h1x = h1( fuv.x );
		float h0y = h0( fuv.y );
		float h1y = h1( fuv.y );
		vec2 p0 = ( vec2( iuv.x + h0x, iuv.y + h0y ) - 0.5 ) * texelSize.xy;
		vec2 p1 = ( vec2( iuv.x + h1x, iuv.y + h0y ) - 0.5 ) * texelSize.xy;
		vec2 p2 = ( vec2( iuv.x + h0x, iuv.y + h1y ) - 0.5 ) * texelSize.xy;
		vec2 p3 = ( vec2( iuv.x + h1x, iuv.y + h1y ) - 0.5 ) * texelSize.xy;
		return g0( fuv.y ) * ( g0x * textureLod( tex, p0, lod ) + g1x * textureLod( tex, p1, lod ) ) +
			g1( fuv.y ) * ( g0x * textureLod( tex, p2, lod ) + g1x * textureLod( tex, p3, lod ) );
	}
	vec4 textureBicubic( sampler2D sampler, vec2 uv, float lod ) {
		vec2 fLodSize = vec2( textureSize( sampler, int( lod ) ) );
		vec2 cLodSize = vec2( textureSize( sampler, int( lod + 1.0 ) ) );
		vec2 fLodSizeInv = 1.0 / fLodSize;
		vec2 cLodSizeInv = 1.0 / cLodSize;
		vec4 fSample = bicubic( sampler, uv, vec4( fLodSizeInv, fLodSize ), floor( lod ) );
		vec4 cSample = bicubic( sampler, uv, vec4( cLodSizeInv, cLodSize ), ceil( lod ) );
		return mix( fSample, cSample, fract( lod ) );
	}
	vec3 getVolumeTransmissionRay( const in vec3 n, const in vec3 v, const in float thickness, const in float ior, const in mat4 modelMatrix ) {
		vec3 refractionVector = refract( - v, normalize( n ), 1.0 / ior );
		vec3 modelScale;
		modelScale.x = length( vec3( modelMatrix[ 0 ].xyz ) );
		modelScale.y = length( vec3( modelMatrix[ 1 ].xyz ) );
		modelScale.z = length( vec3( modelMatrix[ 2 ].xyz ) );
		return normalize( refractionVector ) * thickness * modelScale;
	}
	float applyIorToRoughness( const in float roughness, const in float ior ) {
		return roughness * clamp( ior * 2.0 - 2.0, 0.0, 1.0 );
	}
	vec4 getTransmissionSample( const in vec2 fragCoord, const in float roughness, const in float ior ) {
		float lod = log2( transmissionSamplerSize.x ) * applyIorToRoughness( roughness, ior );
		return textureBicubic( transmissionSamplerMap, fragCoord.xy, lod );
	}
	vec3 volumeAttenuation( const in float transmissionDistance, const in vec3 attenuationColor, const in float attenuationDistance ) {
		if ( isinf( attenuationDistance ) ) {
			return vec3( 1.0 );
		} else {
			vec3 attenuationCoefficient = -log( attenuationColor ) / attenuationDistance;
			vec3 transmittance = exp( - attenuationCoefficient * transmissionDistance );			return transmittance;
		}
	}
	vec4 getIBLVolumeRefraction( const in vec3 n, const in vec3 v, const in float roughness, const in vec3 diffuseColor,
		const in vec3 specularColor, const in float specularF90, const in vec3 position, const in mat4 modelMatrix,
		const in mat4 viewMatrix, const in mat4 projMatrix, const in float dispersion, const in float ior, const in float thickness,
		const in vec3 attenuationColor, const in float attenuationDistance ) {
		vec4 transmittedLight;
		vec3 transmittance;
		#ifdef USE_DISPERSION
			float halfSpread = ( ior - 1.0 ) * 0.025 * dispersion;
			vec3 iors = vec3( ior - halfSpread, ior, ior + halfSpread );
			for ( int i = 0; i < 3; i ++ ) {
				vec3 transmissionRay = getVolumeTransmissionRay( n, v, thickness, iors[ i ], modelMatrix );
				vec3 refractedRayExit = position + transmissionRay;
				vec4 ndcPos = projMatrix * viewMatrix * vec4( refractedRayExit, 1.0 );
				vec2 refractionCoords = ndcPos.xy / ndcPos.w;
				refractionCoords += 1.0;
				refractionCoords /= 2.0;
				vec4 transmissionSample = getTransmissionSample( refractionCoords, roughness, iors[ i ] );
				transmittedLight[ i ] = transmissionSample[ i ];
				transmittedLight.a += transmissionSample.a;
				transmittance[ i ] = diffuseColor[ i ] * volumeAttenuation( length( transmissionRay ), attenuationColor, attenuationDistance )[ i ];
			}
			transmittedLight.a /= 3.0;
		#else
			vec3 transmissionRay = getVolumeTransmissionRay( n, v, thickness, ior, modelMatrix );
			vec3 refractedRayExit = position + transmissionRay;
			vec4 ndcPos = projMatrix * viewMatrix * vec4( refractedRayExit, 1.0 );
			vec2 refractionCoords = ndcPos.xy / ndcPos.w;
			refractionCoords += 1.0;
			refractionCoords /= 2.0;
			transmittedLight = getTransmissionSample( refractionCoords, roughness, ior );
			transmittance = diffuseColor * volumeAttenuation( length( transmissionRay ), attenuationColor, attenuationDistance );
		#endif
		vec3 attenuatedColor = transmittance * transmittedLight.rgb;
		vec3 F = EnvironmentBRDF( n, v, specularColor, specularF90, roughness );
		float transmittanceFactor = ( transmittance.r + transmittance.g + transmittance.b ) / 3.0;
		return vec4( ( 1.0 - F ) * attenuatedColor, 1.0 - ( 1.0 - transmittedLight.a ) * transmittanceFactor );
	}
#endif`,am=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	varying vec2 vUv;
#endif
#ifdef USE_MAP
	varying vec2 vMapUv;
#endif
#ifdef USE_ALPHAMAP
	varying vec2 vAlphaMapUv;
#endif
#ifdef USE_LIGHTMAP
	varying vec2 vLightMapUv;
#endif
#ifdef USE_AOMAP
	varying vec2 vAoMapUv;
#endif
#ifdef USE_BUMPMAP
	varying vec2 vBumpMapUv;
#endif
#ifdef USE_NORMALMAP
	varying vec2 vNormalMapUv;
#endif
#ifdef USE_EMISSIVEMAP
	varying vec2 vEmissiveMapUv;
#endif
#ifdef USE_METALNESSMAP
	varying vec2 vMetalnessMapUv;
#endif
#ifdef USE_ROUGHNESSMAP
	varying vec2 vRoughnessMapUv;
#endif
#ifdef USE_DIFFUSE_ROUGHNESSMAP
	varying vec2 vDiffuseRoughnessMapUv;
#endif
#ifdef USE_ANISOTROPYMAP
	varying vec2 vAnisotropyMapUv;
#endif
#ifdef USE_CLEARCOATMAP
	varying vec2 vClearcoatMapUv;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	varying vec2 vClearcoatNormalMapUv;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	varying vec2 vClearcoatRoughnessMapUv;
#endif
#ifdef USE_IRIDESCENCEMAP
	varying vec2 vIridescenceMapUv;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	varying vec2 vIridescenceThicknessMapUv;
#endif
#ifdef USE_SHEEN_COLORMAP
	varying vec2 vSheenColorMapUv;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	varying vec2 vSheenRoughnessMapUv;
#endif
#ifdef USE_SPECULARMAP
	varying vec2 vSpecularMapUv;
#endif
#ifdef USE_SPECULAR_COLORMAP
	varying vec2 vSpecularColorMapUv;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	varying vec2 vSpecularIntensityMapUv;
#endif
#ifdef USE_TRANSMISSIONMAP
	uniform mat3 transmissionMapTransform;
	varying vec2 vTransmissionMapUv;
#endif
#ifdef USE_THICKNESSMAP
	uniform mat3 thicknessMapTransform;
	varying vec2 vThicknessMapUv;
#endif`,om=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	varying vec2 vUv;
#endif
#ifdef USE_MAP
	uniform mat3 mapTransform;
	varying vec2 vMapUv;
#endif
#ifdef USE_ALPHAMAP
	uniform mat3 alphaMapTransform;
	varying vec2 vAlphaMapUv;
#endif
#ifdef USE_LIGHTMAP
	uniform mat3 lightMapTransform;
	varying vec2 vLightMapUv;
#endif
#ifdef USE_AOMAP
	uniform mat3 aoMapTransform;
	varying vec2 vAoMapUv;
#endif
#ifdef USE_BUMPMAP
	uniform mat3 bumpMapTransform;
	varying vec2 vBumpMapUv;
#endif
#ifdef USE_NORMALMAP
	uniform mat3 normalMapTransform;
	varying vec2 vNormalMapUv;
#endif
#ifdef USE_DISPLACEMENTMAP
	uniform mat3 displacementMapTransform;
	varying vec2 vDisplacementMapUv;
#endif
#ifdef USE_EMISSIVEMAP
	uniform mat3 emissiveMapTransform;
	varying vec2 vEmissiveMapUv;
#endif
#ifdef USE_METALNESSMAP
	uniform mat3 metalnessMapTransform;
	varying vec2 vMetalnessMapUv;
#endif
#ifdef USE_ROUGHNESSMAP
	uniform mat3 roughnessMapTransform;
	varying vec2 vRoughnessMapUv;
#endif
#ifdef USE_DIFFUSE_ROUGHNESSMAP
	uniform mat3 diffuseRoughnessMapTransform;
	varying vec2 vDiffuseRoughnessMapUv;
#endif
#ifdef USE_ANISOTROPYMAP
	uniform mat3 anisotropyMapTransform;
	varying vec2 vAnisotropyMapUv;
#endif
#ifdef USE_CLEARCOATMAP
	uniform mat3 clearcoatMapTransform;
	varying vec2 vClearcoatMapUv;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	uniform mat3 clearcoatNormalMapTransform;
	varying vec2 vClearcoatNormalMapUv;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	uniform mat3 clearcoatRoughnessMapTransform;
	varying vec2 vClearcoatRoughnessMapUv;
#endif
#ifdef USE_SHEEN_COLORMAP
	uniform mat3 sheenColorMapTransform;
	varying vec2 vSheenColorMapUv;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	uniform mat3 sheenRoughnessMapTransform;
	varying vec2 vSheenRoughnessMapUv;
#endif
#ifdef USE_IRIDESCENCEMAP
	uniform mat3 iridescenceMapTransform;
	varying vec2 vIridescenceMapUv;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	uniform mat3 iridescenceThicknessMapTransform;
	varying vec2 vIridescenceThicknessMapUv;
#endif
#ifdef USE_SPECULARMAP
	uniform mat3 specularMapTransform;
	varying vec2 vSpecularMapUv;
#endif
#ifdef USE_SPECULAR_COLORMAP
	uniform mat3 specularColorMapTransform;
	varying vec2 vSpecularColorMapUv;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	uniform mat3 specularIntensityMapTransform;
	varying vec2 vSpecularIntensityMapUv;
#endif
#ifdef USE_TRANSMISSIONMAP
	uniform mat3 transmissionMapTransform;
	varying vec2 vTransmissionMapUv;
#endif
#ifdef USE_THICKNESSMAP
	uniform mat3 thicknessMapTransform;
	varying vec2 vThicknessMapUv;
#endif`,cm=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	vUv = vec3( uv, 1 ).xy;
#endif
#ifdef USE_MAP
	vMapUv = ( mapTransform * vec3( MAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ALPHAMAP
	vAlphaMapUv = ( alphaMapTransform * vec3( ALPHAMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_LIGHTMAP
	vLightMapUv = ( lightMapTransform * vec3( LIGHTMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_AOMAP
	vAoMapUv = ( aoMapTransform * vec3( AOMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_BUMPMAP
	vBumpMapUv = ( bumpMapTransform * vec3( BUMPMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_NORMALMAP
	vNormalMapUv = ( normalMapTransform * vec3( NORMALMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_DISPLACEMENTMAP
	vDisplacementMapUv = ( displacementMapTransform * vec3( DISPLACEMENTMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_EMISSIVEMAP
	vEmissiveMapUv = ( emissiveMapTransform * vec3( EMISSIVEMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_METALNESSMAP
	vMetalnessMapUv = ( metalnessMapTransform * vec3( METALNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ROUGHNESSMAP
	vRoughnessMapUv = ( roughnessMapTransform * vec3( ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_DIFFUSE_ROUGHNESSMAP
	vDiffuseRoughnessMapUv = ( diffuseRoughnessMapTransform * vec3( DIFFUSE_ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ANISOTROPYMAP
	vAnisotropyMapUv = ( anisotropyMapTransform * vec3( ANISOTROPYMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOATMAP
	vClearcoatMapUv = ( clearcoatMapTransform * vec3( CLEARCOATMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	vClearcoatNormalMapUv = ( clearcoatNormalMapTransform * vec3( CLEARCOAT_NORMALMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	vClearcoatRoughnessMapUv = ( clearcoatRoughnessMapTransform * vec3( CLEARCOAT_ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_IRIDESCENCEMAP
	vIridescenceMapUv = ( iridescenceMapTransform * vec3( IRIDESCENCEMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	vIridescenceThicknessMapUv = ( iridescenceThicknessMapTransform * vec3( IRIDESCENCE_THICKNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SHEEN_COLORMAP
	vSheenColorMapUv = ( sheenColorMapTransform * vec3( SHEEN_COLORMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	vSheenRoughnessMapUv = ( sheenRoughnessMapTransform * vec3( SHEEN_ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULARMAP
	vSpecularMapUv = ( specularMapTransform * vec3( SPECULARMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULAR_COLORMAP
	vSpecularColorMapUv = ( specularColorMapTransform * vec3( SPECULAR_COLORMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	vSpecularIntensityMapUv = ( specularIntensityMapTransform * vec3( SPECULAR_INTENSITYMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_TRANSMISSIONMAP
	vTransmissionMapUv = ( transmissionMapTransform * vec3( TRANSMISSIONMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_THICKNESSMAP
	vThicknessMapUv = ( thicknessMapTransform * vec3( THICKNESSMAP_UV, 1 ) ).xy;
#endif`,lm=`#if defined( USE_ENVMAP ) || defined( DISTANCE ) || defined ( USE_SHADOWMAP ) || defined ( USE_TRANSMISSION ) || NUM_SPOT_LIGHT_COORDS > 0
	vec4 worldPosition = vec4( transformed, 1.0 );
	#ifdef USE_BATCHING
		worldPosition = batchingMatrix * worldPosition;
	#endif
	#ifdef USE_INSTANCING
		worldPosition = instanceMatrix * worldPosition;
	#endif
	worldPosition = modelMatrix * worldPosition;
#endif`,hm=`varying vec2 vUv;
uniform mat3 uvTransform;
void main() {
	vUv = ( uvTransform * vec3( uv, 1 ) ).xy;
	gl_Position = vec4( position.xy, 1.0, 1.0 );
}`,um=`uniform sampler2D t2D;
uniform float backgroundIntensity;
varying vec2 vUv;
void main() {
	vec4 texColor = texture2D( t2D, vUv );
	#ifdef DECODE_VIDEO_TEXTURE
		texColor = vec4( mix( pow( texColor.rgb * 0.9478672986 + vec3( 0.0521327014 ), vec3( 2.4 ) ), texColor.rgb * 0.0773993808, vec3( lessThanEqual( texColor.rgb, vec3( 0.04045 ) ) ) ), texColor.w );
	#endif
	texColor.rgb *= backgroundIntensity;
	gl_FragColor = texColor;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,dm=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,fm=`uniform float backgroundBlurriness;
uniform float backgroundIntensity;
uniform mat3 backgroundRotation;
varying vec3 vWorldDirection;
#include <envmap_common_pars_fragment>
void main() {
	#ifdef ENVMAP_TYPE_PMREM
		vec4 texColor = textureLod( envMap, backgroundRotation * vWorldDirection, roughnessToMip( backgroundBlurriness ) );
	#else
		vec4 texColor = textureCube( envMap, backgroundRotation * vWorldDirection );
	#endif
	texColor.rgb *= backgroundIntensity;
	gl_FragColor = texColor;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,pm=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,mm=`uniform samplerCube tCube;
uniform float tFlip;
uniform float opacity;
varying vec3 vWorldDirection;
void main() {
	vec4 texColor = textureCube( tCube, vec3( tFlip * vWorldDirection.x, vWorldDirection.yz ) );
	gl_FragColor = texColor;
	gl_FragColor.a *= opacity;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,gm=`#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
varying vec2 vHighPrecisionZW;
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <skinbase_vertex>
	#include <morphinstance_vertex>
	#ifdef USE_DISPLACEMENTMAP
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vHighPrecisionZW = gl_Position.zw;
}`,xm=`#if DEPTH_PACKING == 3200
	uniform float opacity;
#endif
#include <common>
#include <packing>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
varying vec2 vHighPrecisionZW;
void main() {
	vec4 diffuseColor = vec4( 1.0 );
	#include <clipping_planes_fragment>
	#if DEPTH_PACKING == 3200
		diffuseColor.a = opacity;
	#endif
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <logdepthbuf_fragment>
	#ifdef USE_REVERSED_DEPTH_BUFFER
		float fragCoordZ = vHighPrecisionZW[ 0 ] / vHighPrecisionZW[ 1 ];
	#else
		float fragCoordZ = 0.5 * vHighPrecisionZW[ 0 ] / vHighPrecisionZW[ 1 ] + 0.5;
	#endif
	#if DEPTH_PACKING == 3200
		gl_FragColor = vec4( vec3( 1.0 - fragCoordZ ), opacity );
	#elif DEPTH_PACKING == 3201
		gl_FragColor = packDepthToRGBA( fragCoordZ );
	#elif DEPTH_PACKING == 3202
		gl_FragColor = vec4( packDepthToRGB( fragCoordZ ), 1.0 );
	#elif DEPTH_PACKING == 3203
		gl_FragColor = vec4( packDepthToRG( fragCoordZ ), 0.0, 1.0 );
	#endif
}`,_m=`#define DISTANCE
varying vec3 vWorldPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <skinbase_vertex>
	#include <morphinstance_vertex>
	#ifdef USE_DISPLACEMENTMAP
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <worldpos_vertex>
	#include <clipping_planes_vertex>
	vWorldPosition = worldPosition.xyz;
}`,vm=`#define DISTANCE
uniform vec3 referencePosition;
uniform float nearDistance;
uniform float farDistance;
varying vec3 vWorldPosition;
#include <common>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( 1.0 );
	#include <clipping_planes_fragment>
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	float dist = length( vWorldPosition - referencePosition );
	dist = ( dist - nearDistance ) / ( farDistance - nearDistance );
	dist = saturate( dist );
	gl_FragColor = vec4( dist, 0.0, 0.0, 1.0 );
}`,ym=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
}`,Mm=`uniform sampler2D tEquirect;
varying vec3 vWorldDirection;
#include <common>
void main() {
	vec3 direction = normalize( vWorldDirection );
	vec2 sampleUV = equirectUv( direction );
	gl_FragColor = texture2D( tEquirect, sampleUV );
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,Sm=`uniform float scale;
attribute float lineDistance;
varying float vLineDistance;
#include <common>
#include <uv_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	vLineDistance = scale * lineDistance;
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
}`,Em=`uniform vec3 diffuse;
uniform float opacity;
uniform float dashSize;
uniform float totalSize;
varying float vLineDistance;
#include <common>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	if ( mod( vLineDistance, totalSize ) > dashSize ) {
		discard;
	}
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,wm=`#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#if defined ( USE_ENVMAP ) || defined ( USE_SKINNING )
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinbase_vertex>
		#include <skinnormal_vertex>
		#include <defaultnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <fog_vertex>
}`,bm=`uniform vec3 diffuse;
uniform float opacity;
#ifndef FLAT_SHADED
	varying vec3 vNormal;
#endif
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <fog_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	#ifdef USE_LIGHTMAP
		vec4 lightMapTexel = texture2D( lightMap, vLightMapUv );
		reflectedLight.indirectDiffuse += lightMapTexel.rgb * lightMapIntensity * RECIPROCAL_PI;
	#else
		reflectedLight.indirectDiffuse += vec3( 1.0 );
	#endif
	#include <aomap_fragment>
	reflectedLight.indirectDiffuse *= diffuseColor.rgb;
	vec3 outgoingLight = reflectedLight.indirectDiffuse;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,Tm=`#define LAMBERT
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,Am=`#define LAMBERT
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float opacity;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <envmap_physical_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_lambert_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_lambert_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + totalEmissiveRadiance;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,Rm=`#define MATCAP
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <color_pars_vertex>
#include <displacementmap_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
	vViewPosition = - mvPosition.xyz;
}`,Cm=`#define MATCAP
uniform vec3 diffuse;
uniform float opacity;
uniform sampler2D matcap;
varying vec3 vViewPosition;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <normal_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	vec3 viewDir = normalize( vViewPosition );
	vec3 x = normalize( vec3( viewDir.z, 0.0, - viewDir.x ) );
	vec3 y = cross( viewDir, x );
	vec2 uv = vec2( dot( x, normal ), dot( y, normal ) ) * 0.495 + 0.5;
	#ifdef USE_MATCAP
		vec4 matcapColor = texture2D( matcap, uv );
	#else
		vec4 matcapColor = vec4( vec3( mix( 0.2, 0.8, uv.y ) ), 1.0 );
	#endif
	vec3 outgoingLight = diffuseColor.rgb * matcapColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,Pm=`#define NORMAL
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	varying vec3 vViewPosition;
#endif
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	vViewPosition = - mvPosition.xyz;
#endif
}`,Im=`#define NORMAL
uniform float opacity;
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	varying vec3 vViewPosition;
#endif
#include <uv_pars_fragment>
#include <normal_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( 0.0, 0.0, 0.0, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	gl_FragColor = vec4( normalize( normal ) * 0.5 + 0.5, diffuseColor.a );
	#ifdef OPAQUE
		gl_FragColor.a = 1.0;
	#endif
}`,Lm=`#define PHONG
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,Dm=`#define PHONG
uniform vec3 diffuse;
uniform vec3 emissive;
uniform vec3 specular;
uniform float shininess;
uniform float opacity;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <envmap_physical_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_phong_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_phong_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + reflectedLight.directSpecular + reflectedLight.indirectSpecular + totalEmissiveRadiance;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,Nm=`#define STANDARD
varying vec3 vViewPosition;
#ifdef USE_TRANSMISSION
	varying vec3 vWorldPosition;
#endif
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
#ifdef USE_TRANSMISSION
	vWorldPosition = worldPosition.xyz;
#endif
}`,Um=`#define STANDARD
#ifdef PHYSICAL
	#define IOR
	#define USE_SPECULAR
#endif
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float roughness;
uniform float metalness;
uniform float opacity;
#ifdef IOR
	uniform float ior;
#endif
#ifdef USE_SPECULAR
	uniform float specularIntensity;
	uniform vec3 specularColor;
	#ifdef USE_SPECULAR_COLORMAP
		uniform sampler2D specularColorMap;
	#endif
	#ifdef USE_SPECULAR_INTENSITYMAP
		uniform sampler2D specularIntensityMap;
	#endif
#endif
#ifdef USE_CLEARCOAT
	uniform float clearcoat;
	uniform float clearcoatRoughness;
#endif
#ifdef USE_DIFFUSE_ROUGHNESS
	uniform float diffuseRoughness;
	#ifdef USE_DIFFUSE_ROUGHNESSMAP
		uniform sampler2D diffuseRoughnessMap;
	#endif
#endif
#ifdef USE_DISPERSION
	uniform float dispersion;
#endif
#ifdef USE_RETROREFLECTION
	uniform float retroreflectivity;
#endif
#ifdef USE_IRIDESCENCE
	uniform float iridescence;
	uniform float iridescenceIOR;
	uniform float iridescenceThicknessMinimum;
	uniform float iridescenceThicknessMaximum;
#endif
#ifdef USE_SHEEN
	uniform vec3 sheenColor;
	uniform float sheenRoughness;
	#ifdef USE_SHEEN_COLORMAP
		uniform sampler2D sheenColorMap;
	#endif
	#ifdef USE_SHEEN_ROUGHNESSMAP
		uniform sampler2D sheenRoughnessMap;
	#endif
#endif
#ifdef USE_ANISOTROPY
	uniform vec2 anisotropyVector;
	#ifdef USE_ANISOTROPYMAP
		uniform sampler2D anisotropyMap;
	#endif
#endif
varying vec3 vViewPosition;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <iridescence_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_physical_pars_fragment>
#include <fog_pars_fragment>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_physical_pars_fragment>
#include <transmission_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <clearcoat_pars_fragment>
#include <iridescence_pars_fragment>
#include <roughnessmap_pars_fragment>
#include <metalnessmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <roughnessmap_fragment>
	#include <metalnessmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <clearcoat_normal_fragment_begin>
	#include <clearcoat_normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_physical_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 totalDiffuse = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse;
	vec3 totalSpecular = reflectedLight.directSpecular + reflectedLight.indirectSpecular;
	#include <transmission_fragment>
	vec3 outgoingLight = totalDiffuse + totalSpecular + totalEmissiveRadiance;
	#ifdef USE_SHEEN
 
		outgoingLight = outgoingLight + sheenSpecularDirect + sheenSpecularIndirect;
 
 	#endif
	#ifdef USE_CLEARCOAT
		float dotNVcc = saturate( dot( geometryClearcoatNormal, geometryViewDir ) );
		vec3 Fcc = F_Schlick( material.clearcoatF0, material.clearcoatF90, dotNVcc );
		outgoingLight = outgoingLight * ( 1.0 - material.clearcoat * Fcc ) + ( clearcoatSpecularDirect + clearcoatSpecularIndirect ) * material.clearcoat;
	#endif
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,Fm=`#define TOON
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,Om=`#define TOON
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float opacity;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <gradientmap_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_toon_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_toon_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + totalEmissiveRadiance;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,Bm=`uniform float size;
uniform float scale;
#include <common>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
#ifdef USE_POINTS_UV
	varying vec2 vUv;
	uniform mat3 uvTransform;
#endif
void main() {
	#ifdef USE_POINTS_UV
		vUv = ( uvTransform * vec3( uv, 1 ) ).xy;
	#endif
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <project_vertex>
	gl_PointSize = size;
	#ifdef USE_SIZEATTENUATION
		bool isPerspective = isPerspectiveMatrix( projectionMatrix );
		if ( isPerspective ) gl_PointSize *= ( scale / - mvPosition.z );
	#endif
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <worldpos_vertex>
	#include <fog_vertex>
}`,zm=`uniform vec3 diffuse;
uniform float opacity;
#include <common>
#include <color_pars_fragment>
#include <map_particle_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_particle_fragment>
	#include <color_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,Hm=`#include <common>
#include <batching_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <shadowmap_pars_vertex>
void main() {
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,km=`uniform vec3 color;
uniform float opacity;
#include <common>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <logdepthbuf_pars_fragment>
#include <shadowmap_pars_fragment>
#include <shadowmask_pars_fragment>
void main() {
	#include <logdepthbuf_fragment>
	gl_FragColor = vec4( color, opacity * ( 1.0 - getShadowMask() ) );
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,Gm=`uniform float rotation;
uniform vec2 center;
#include <common>
#include <uv_pars_vertex>
#include <fog_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	vec4 mvPosition = modelViewMatrix[ 3 ];
	vec2 scale = vec2( length( modelMatrix[ 0 ].xyz ), length( modelMatrix[ 1 ].xyz ) );
	#ifndef USE_SIZEATTENUATION
		bool isPerspective = isPerspectiveMatrix( projectionMatrix );
		if ( isPerspective ) scale *= - mvPosition.z;
	#endif
	vec2 alignedPosition = ( position.xy - ( center - vec2( 0.5 ) ) ) * scale;
	vec2 rotatedPosition;
	rotatedPosition.x = cos( rotation ) * alignedPosition.x - sin( rotation ) * alignedPosition.y;
	rotatedPosition.y = sin( rotation ) * alignedPosition.x + cos( rotation ) * alignedPosition.y;
	mvPosition.xy += rotatedPosition;
	gl_Position = projectionMatrix * mvPosition;
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
}`,Vm=`uniform vec3 diffuse;
uniform float opacity;
#include <common>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
}`,Qt={alphahash_fragment:up,alphahash_pars_fragment:dp,alphamap_fragment:fp,alphamap_pars_fragment:pp,alphatest_fragment:mp,alphatest_pars_fragment:gp,aomap_fragment:xp,aomap_pars_fragment:_p,batching_pars_vertex:vp,batching_vertex:yp,begin_vertex:Mp,beginnormal_vertex:Sp,bsdfs:Ep,iridescence_fragment:wp,bumpmap_pars_fragment:bp,clipping_planes_fragment:Tp,clipping_planes_pars_fragment:Ap,clipping_planes_pars_vertex:Rp,clipping_planes_vertex:Cp,color_fragment:Pp,color_pars_fragment:Ip,color_pars_vertex:Lp,color_vertex:Dp,common:Np,defaultnormal_vertex:Up,displacementmap_pars_vertex:Fp,displacementmap_vertex:Op,emissivemap_fragment:Bp,emissivemap_pars_fragment:zp,colorspace_fragment:Hp,colorspace_pars_fragment:kp,envmap_fragment:Gp,envmap_common_pars_fragment:Vp,envmap_pars_fragment:Wp,envmap_pars_vertex:Xp,envmap_physical_pars_fragment:n0,envmap_vertex:qp,fog_vertex:Yp,fog_pars_vertex:Zp,fog_fragment:$p,fog_pars_fragment:Jp,gradientmap_pars_fragment:Kp,lightmap_pars_fragment:jp,lights_lambert_fragment:Qp,lights_lambert_pars_fragment:t0,lights_pars_begin:e0,lights_toon_fragment:i0,lights_toon_pars_fragment:s0,lights_phong_fragment:r0,lights_phong_pars_fragment:a0,lights_physical_fragment:o0,lights_physical_pars_fragment:c0,lights_fragment_begin:l0,lights_fragment_maps:h0,lights_fragment_end:u0,lightprobes_pars_fragment:d0,logdepthbuf_fragment:f0,logdepthbuf_pars_fragment:p0,logdepthbuf_pars_vertex:m0,logdepthbuf_vertex:g0,map_fragment:x0,map_pars_fragment:_0,map_particle_fragment:v0,map_particle_pars_fragment:y0,metalnessmap_fragment:M0,metalnessmap_pars_fragment:S0,morphinstance_vertex:E0,morphcolor_vertex:w0,morphnormal_vertex:b0,morphtarget_pars_vertex:T0,morphtarget_vertex:A0,normal_fragment_begin:R0,normal_fragment_maps:C0,normal_pars_fragment:P0,normal_pars_vertex:I0,normal_vertex:L0,normalmap_pars_fragment:D0,clearcoat_normal_fragment_begin:N0,clearcoat_normal_fragment_maps:U0,clearcoat_pars_fragment:F0,iridescence_pars_fragment:O0,opaque_fragment:B0,packing:z0,premultiplied_alpha_fragment:H0,project_vertex:k0,dithering_fragment:G0,dithering_pars_fragment:V0,roughnessmap_fragment:W0,roughnessmap_pars_fragment:X0,shadowmap_pars_fragment:q0,shadowmap_pars_vertex:Y0,shadowmap_vertex:Z0,shadowmask_pars_fragment:$0,skinbase_vertex:J0,skinning_pars_vertex:K0,skinning_vertex:j0,skinnormal_vertex:Q0,specularmap_fragment:tm,specularmap_pars_fragment:em,tonemapping_fragment:nm,tonemapping_pars_fragment:im,transmission_fragment:sm,transmission_pars_fragment:rm,uv_pars_fragment:am,uv_pars_vertex:om,uv_vertex:cm,worldpos_vertex:lm,background_vert:hm,background_frag:um,backgroundCube_vert:dm,backgroundCube_frag:fm,cube_vert:pm,cube_frag:mm,depth_vert:gm,depth_frag:xm,distance_vert:_m,distance_frag:vm,equirect_vert:ym,equirect_frag:Mm,linedashed_vert:Sm,linedashed_frag:Em,meshbasic_vert:wm,meshbasic_frag:bm,meshlambert_vert:Tm,meshlambert_frag:Am,meshmatcap_vert:Rm,meshmatcap_frag:Cm,meshnormal_vert:Pm,meshnormal_frag:Im,meshphong_vert:Lm,meshphong_frag:Dm,meshphysical_vert:Nm,meshphysical_frag:Um,meshtoon_vert:Fm,meshtoon_frag:Om,points_vert:Bm,points_frag:zm,shadow_vert:Hm,shadow_frag:km,sprite_vert:Gm,sprite_frag:Vm},xt={common:{diffuse:{value:new Lt(16777215)},opacity:{value:1},map:{value:null},mapTransform:{value:new kt},alphaMap:{value:null},alphaMapTransform:{value:new kt},alphaTest:{value:0}},specularmap:{specularMap:{value:null},specularMapTransform:{value:new kt}},envmap:{envMap:{value:null},envMapRotation:{value:new kt},reflectivity:{value:1},ior:{value:1.5},refractionRatio:{value:.98},dfgLUT:{value:null}},aomap:{aoMap:{value:null},aoMapIntensity:{value:1},aoMapTransform:{value:new kt}},lightmap:{lightMap:{value:null},lightMapIntensity:{value:1},lightMapTransform:{value:new kt}},bumpmap:{bumpMap:{value:null},bumpMapTransform:{value:new kt},bumpScale:{value:1}},normalmap:{normalMap:{value:null},normalMapTransform:{value:new kt},normalScale:{value:new Ut(1,1)}},displacementmap:{displacementMap:{value:null},displacementMapTransform:{value:new kt},displacementScale:{value:1},displacementBias:{value:0}},emissivemap:{emissiveMap:{value:null},emissiveMapTransform:{value:new kt}},metalnessmap:{metalnessMap:{value:null},metalnessMapTransform:{value:new kt}},roughnessmap:{roughnessMap:{value:null},roughnessMapTransform:{value:new kt}},gradientmap:{gradientMap:{value:null}},fog:{fogDensity:{value:25e-5},fogNear:{value:1},fogFar:{value:2e3},fogColor:{value:new Lt(16777215)}},lights:{ambientLightColor:{value:[]},lightProbe:{value:[]},sunLights:{value:[],properties:{direction:{},color:{}}},sunLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},sunShadowMatrix:{value:[]},sunShadowCascade:{value:[]},directionalLights:{value:[],properties:{direction:{},color:{}}},directionalLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},directionalShadowMatrix:{value:[]},spotLights:{value:[],properties:{color:{},position:{},direction:{},distance:{},coneCos:{},penumbraCos:{},decay:{}}},spotLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},spotLightMap:{value:[]},spotLightMatrix:{value:[]},pointLights:{value:[],properties:{color:{},position:{},decay:{},distance:{}}},pointLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{},shadowCameraNear:{},shadowCameraFar:{}}},pointShadowMatrix:{value:[]},hemisphereLights:{value:[],properties:{direction:{},skyColor:{},groundColor:{}}},rectAreaLights:{value:[],properties:{color:{},position:{},width:{},height:{}}},ltc_1:{value:null},ltc_2:{value:null},probesSH:{value:[]},probesMin:{value:[]},probesMax:{value:[]},probesResolution:{value:[]}},points:{diffuse:{value:new Lt(16777215)},opacity:{value:1},size:{value:1},scale:{value:1},map:{value:null},alphaMap:{value:null},alphaMapTransform:{value:new kt},alphaTest:{value:0},uvTransform:{value:new kt}},sprite:{diffuse:{value:new Lt(16777215)},opacity:{value:1},center:{value:new Ut(.5,.5)},rotation:{value:0},map:{value:null},mapTransform:{value:new kt},alphaMap:{value:null},alphaMapTransform:{value:new kt},alphaTest:{value:0}}},hi={basic:{uniforms:rn([xt.common,xt.specularmap,xt.envmap,xt.aomap,xt.lightmap,xt.fog]),vertexShader:Qt.meshbasic_vert,fragmentShader:Qt.meshbasic_frag},lambert:{uniforms:rn([xt.common,xt.specularmap,xt.envmap,xt.aomap,xt.lightmap,xt.emissivemap,xt.bumpmap,xt.normalmap,xt.displacementmap,xt.fog,xt.lights,{emissive:{value:new Lt(0)},envMapIntensity:{value:1}}]),vertexShader:Qt.meshlambert_vert,fragmentShader:Qt.meshlambert_frag},phong:{uniforms:rn([xt.common,xt.specularmap,xt.envmap,xt.aomap,xt.lightmap,xt.emissivemap,xt.bumpmap,xt.normalmap,xt.displacementmap,xt.fog,xt.lights,{emissive:{value:new Lt(0)},specular:{value:new Lt(1118481)},shininess:{value:30},envMapIntensity:{value:1}}]),vertexShader:Qt.meshphong_vert,fragmentShader:Qt.meshphong_frag},standard:{uniforms:rn([xt.common,xt.envmap,xt.aomap,xt.lightmap,xt.emissivemap,xt.bumpmap,xt.normalmap,xt.displacementmap,xt.roughnessmap,xt.metalnessmap,xt.fog,xt.lights,{emissive:{value:new Lt(0)},roughness:{value:1},metalness:{value:0},envMapIntensity:{value:1}}]),vertexShader:Qt.meshphysical_vert,fragmentShader:Qt.meshphysical_frag},toon:{uniforms:rn([xt.common,xt.aomap,xt.lightmap,xt.emissivemap,xt.bumpmap,xt.normalmap,xt.displacementmap,xt.gradientmap,xt.fog,xt.lights,{emissive:{value:new Lt(0)}}]),vertexShader:Qt.meshtoon_vert,fragmentShader:Qt.meshtoon_frag},matcap:{uniforms:rn([xt.common,xt.bumpmap,xt.normalmap,xt.displacementmap,xt.fog,{matcap:{value:null}}]),vertexShader:Qt.meshmatcap_vert,fragmentShader:Qt.meshmatcap_frag},points:{uniforms:rn([xt.points,xt.fog]),vertexShader:Qt.points_vert,fragmentShader:Qt.points_frag},dashed:{uniforms:rn([xt.common,xt.fog,{scale:{value:1},dashSize:{value:1},totalSize:{value:2}}]),vertexShader:Qt.linedashed_vert,fragmentShader:Qt.linedashed_frag},depth:{uniforms:rn([xt.common,xt.displacementmap]),vertexShader:Qt.depth_vert,fragmentShader:Qt.depth_frag},normal:{uniforms:rn([xt.common,xt.bumpmap,xt.normalmap,xt.displacementmap,{opacity:{value:1}}]),vertexShader:Qt.meshnormal_vert,fragmentShader:Qt.meshnormal_frag},sprite:{uniforms:rn([xt.sprite,xt.fog]),vertexShader:Qt.sprite_vert,fragmentShader:Qt.sprite_frag},background:{uniforms:{uvTransform:{value:new kt},t2D:{value:null},backgroundIntensity:{value:1}},vertexShader:Qt.background_vert,fragmentShader:Qt.background_frag},backgroundCube:{uniforms:{envMap:{value:null},backgroundBlurriness:{value:0},backgroundIntensity:{value:1},backgroundRotation:{value:new kt}},vertexShader:Qt.backgroundCube_vert,fragmentShader:Qt.backgroundCube_frag},cube:{uniforms:{tCube:{value:null},tFlip:{value:-1},opacity:{value:1}},vertexShader:Qt.cube_vert,fragmentShader:Qt.cube_frag},equirect:{uniforms:{tEquirect:{value:null}},vertexShader:Qt.equirect_vert,fragmentShader:Qt.equirect_frag},distance:{uniforms:rn([xt.common,xt.displacementmap,{referencePosition:{value:new k},nearDistance:{value:1},farDistance:{value:1e3}}]),vertexShader:Qt.distance_vert,fragmentShader:Qt.distance_frag},shadow:{uniforms:rn([xt.lights,xt.fog,{color:{value:new Lt(0)},opacity:{value:1}}]),vertexShader:Qt.shadow_vert,fragmentShader:Qt.shadow_frag}};hi.physical={uniforms:rn([hi.standard.uniforms,{clearcoat:{value:0},clearcoatMap:{value:null},clearcoatMapTransform:{value:new kt},clearcoatNormalMap:{value:null},clearcoatNormalMapTransform:{value:new kt},clearcoatNormalScale:{value:new Ut(1,1)},clearcoatRoughness:{value:0},clearcoatRoughnessMap:{value:null},clearcoatRoughnessMapTransform:{value:new kt},diffuseRoughness:{value:0},diffuseRoughnessMap:{value:null},diffuseRoughnessMapTransform:{value:new kt},dispersion:{value:0},retroreflectivity:{value:0},iridescence:{value:0},iridescenceMap:{value:null},iridescenceMapTransform:{value:new kt},iridescenceIOR:{value:1.3},iridescenceThicknessMinimum:{value:100},iridescenceThicknessMaximum:{value:400},iridescenceThicknessMap:{value:null},iridescenceThicknessMapTransform:{value:new kt},sheen:{value:0},sheenColor:{value:new Lt(0)},sheenColorMap:{value:null},sheenColorMapTransform:{value:new kt},sheenRoughness:{value:1},sheenRoughnessMap:{value:null},sheenRoughnessMapTransform:{value:new kt},transmission:{value:0},transmissionMap:{value:null},transmissionMapTransform:{value:new kt},transmissionSamplerSize:{value:new Ut},transmissionSamplerMap:{value:null},thickness:{value:0},thicknessMap:{value:null},thicknessMapTransform:{value:new kt},attenuationDistance:{value:0},attenuationColor:{value:new Lt(0)},specularColor:{value:new Lt(1,1,1)},specularColorMap:{value:null},specularColorMapTransform:{value:new kt},specularIntensity:{value:1},specularIntensityMap:{value:null},specularIntensityMapTransform:{value:new kt},anisotropyVector:{value:new Ut},anisotropyMap:{value:null},anisotropyMapTransform:{value:new kt}}]),vertexShader:Qt.meshphysical_vert,fragmentShader:Qt.meshphysical_frag};var tc={r:0,b:0,g:0},Wm=new Vt,od=new kt;od.set(-1,0,0,0,1,0,0,0,1);function Xm(i,t,e,n,s,r){let a=new Lt(0),o=s===!0?0:1,c,l,h=null,d=0,f=null;function u(_){let E=_.isScene===!0?_.background:null;if(E&&E.isTexture){let M=_.backgroundBlurriness>0;E=t.get(E,M)}return E}function p(_){let E=!1,M=u(_);M===null?g(a,o):M&&M.isColor&&(g(M,1),E=!0);let w=i.xr.getEnvironmentBlendMode();w==="additive"?e.buffers.color.setClear(0,0,0,1,r):w==="alpha-blend"&&e.buffers.color.setClear(0,0,0,0,r),(i.autoClear||E)&&(e.buffers.depth.setTest(!0),e.buffers.depth.setMask(!0),e.buffers.color.setMask(!0),i.clear(i.autoClearColor,i.autoClearDepth,i.autoClearStencil))}function v(_,E){let M=u(E);M&&M.isCubeTexture?(l===void 0&&(l=new le(new Et(1,1,1),new Re({name:"BackgroundCubeMaterial",uniforms:ds(hi.backgroundCube.uniforms),vertexShader:hi.backgroundCube.vertexShader,fragmentShader:hi.backgroundCube.fragmentShader,side:$e,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),l.geometry.deleteAttribute("normal"),l.geometry.deleteAttribute("uv"),l.onBeforeRender=function(w,S,x){this.matrixWorld.copyPosition(x.matrixWorld)},Object.defineProperty(l.material,"envMap",{get:function(){return this.uniforms.envMap.value}}),n.update(l)),l.material.uniforms.envMap.value=M,l.material.uniforms.backgroundBlurriness.value=E.backgroundBlurriness,l.material.uniforms.backgroundIntensity.value=E.backgroundIntensity,l.material.uniforms.backgroundRotation.value.setFromMatrix4(Wm.makeRotationFromEuler(E.backgroundRotation)).transpose(),M.isRenderTargetTexture===!1&&l.material.uniforms.backgroundRotation.value.premultiply(od),l.material.toneMapped=re.getTransfer(M.colorSpace)!==ue,(h!==M||d!==M.version||f!==i.toneMapping)&&(l.material.needsUpdate=!0,h=M,d=M.version,f=i.toneMapping),l.layers.enableAll(),_.unshift(l,l.geometry,l.material,0,0,null)):M&&M.isTexture&&(c===void 0&&(c=new le(new zi(2,2),new Re({name:"BackgroundMaterial",uniforms:ds(hi.background.uniforms),vertexShader:hi.background.vertexShader,fragmentShader:hi.background.fragmentShader,side:Vi,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),c.geometry.deleteAttribute("normal"),Object.defineProperty(c.material,"map",{get:function(){return this.uniforms.t2D.value}}),n.update(c)),c.material.uniforms.t2D.value=M,c.material.uniforms.backgroundIntensity.value=E.backgroundIntensity,c.material.toneMapped=re.getTransfer(M.colorSpace)!==ue,M.matrixAutoUpdate===!0&&M.updateMatrix(),c.material.uniforms.uvTransform.value.copy(M.matrix),(h!==M||d!==M.version||f!==i.toneMapping)&&(c.material.needsUpdate=!0,h=M,d=M.version,f=i.toneMapping),c.layers.enableAll(),_.unshift(c,c.geometry,c.material,0,0,null))}function g(_,E){_.getRGB(tc,Rl(i)),e.buffers.color.setClear(tc.r,tc.g,tc.b,E,r)}function m(){l!==void 0&&(l.geometry.dispose(),l.material.dispose(),l=void 0),c!==void 0&&(c.geometry.dispose(),c.material.dispose(),c=void 0)}return{getClearColor:function(){return a},setClearColor:function(_,E=1){a.set(_),o=E,g(a,o)},getClearAlpha:function(){return o},setClearAlpha:function(_){o=_,g(a,o)},render:p,addToRenderList:v,dispose:m}}function qm(i,t){let e=i.getParameter(i.MAX_VERTEX_ATTRIBS),n={},s=f(null),r=s,a=!1;function o(R,L,F,I,B){let q=!1,X=d(R,I,F,L);r!==X&&(r=X,l(r.object)),q=u(R,I,F,B),q&&p(R,I,F,B),B!==null&&t.update(B,i.ELEMENT_ARRAY_BUFFER),(q||a)&&(a=!1,M(R,L,F,I),B!==null&&i.bindBuffer(i.ELEMENT_ARRAY_BUFFER,t.get(B).buffer))}function c(){return i.createVertexArray()}function l(R){return i.bindVertexArray(R)}function h(R){return i.deleteVertexArray(R)}function d(R,L,F,I){let B=I.wireframe===!0,q=n[L.id];q===void 0&&(q={},n[L.id]=q);let X=R.isInstancedMesh===!0?R.id:0,Z=q[X];Z===void 0&&(Z={},q[X]=Z);let D=Z[F.id];D===void 0&&(D={},Z[F.id]=D);let O=D[B];return O===void 0&&(O=f(c()),D[B]=O),O}function f(R){let L=[],F=[],I=[];for(let B=0;B<e;B++)L[B]=0,F[B]=0,I[B]=0;return{geometry:null,program:null,wireframe:!1,newAttributes:L,enabledAttributes:F,attributeDivisors:I,object:R,attributes:{},index:null}}function u(R,L,F,I){let B=r.attributes,q=L.attributes,X=0,Z=F.getAttributes();for(let D in Z)if(Z[D].location>=0){let U=B[D],$=q[D];if($===void 0&&(D==="instanceMatrix"&&R.instanceMatrix&&($=R.instanceMatrix),D==="instanceColor"&&R.instanceColor&&($=R.instanceColor)),U===void 0||U.attribute!==$||$&&U.data!==$.data)return!0;X++}return r.attributesNum!==X||r.index!==I}function p(R,L,F,I){let B={},q=L.attributes,X=0,Z=F.getAttributes();for(let D in Z)if(Z[D].location>=0){let U=q[D];U===void 0&&(D==="instanceMatrix"&&R.instanceMatrix&&(U=R.instanceMatrix),D==="instanceColor"&&R.instanceColor&&(U=R.instanceColor));let $={};$.attribute=U,U&&U.data&&($.data=U.data),B[D]=$,X++}r.attributes=B,r.attributesNum=X,r.index=I}function v(){let R=r.newAttributes;for(let L=0,F=R.length;L<F;L++)R[L]=0}function g(R){m(R,0)}function m(R,L){let F=r.newAttributes,I=r.enabledAttributes,B=r.attributeDivisors;F[R]=1,I[R]===0&&(i.enableVertexAttribArray(R),I[R]=1),B[R]!==L&&(i.vertexAttribDivisor(R,L),B[R]=L)}function _(){let R=r.newAttributes,L=r.enabledAttributes;for(let F=0,I=L.length;F<I;F++)L[F]!==R[F]&&(i.disableVertexAttribArray(F),L[F]=0)}function E(R,L,F,I,B,q,X){X===!0?i.vertexAttribIPointer(R,L,F,B,q):i.vertexAttribPointer(R,L,F,I,B,q)}function M(R,L,F,I){v();let B=I.attributes,q=F.getAttributes(),X=L.defaultAttributeValues;for(let Z in q){let D=q[Z];if(D.location>=0){let O=B[Z];if(O===void 0&&(Z==="instanceMatrix"&&R.instanceMatrix&&(O=R.instanceMatrix),Z==="instanceColor"&&R.instanceColor&&(O=R.instanceColor)),O!==void 0){let U=O.normalized,$=O.itemSize,H=t.get(O);if(H===void 0)continue;let P=H.buffer,V=H.type,Q=H.bytesPerElement,lt=V===i.INT||V===i.UNSIGNED_INT||O.gpuType===xo;if(O.isInterleavedBufferAttribute){let et=O.data,wt=et.isInterleavedBuffer===!0?et.stride:et.itemSize,Ot=O.offset;if(et.isInstancedInterleavedBuffer||et.isInstancedBufferAttribute){for(let Ct=0;Ct<D.locationSize;Ct++)m(D.location+Ct,et.meshPerAttribute);R.isInstancedMesh!==!0&&I._maxInstanceCount===void 0&&(I._maxInstanceCount=et.meshPerAttribute*et.count)}else for(let Ct=0;Ct<D.locationSize;Ct++)g(D.location+Ct);i.bindBuffer(i.ARRAY_BUFFER,P);for(let Ct=0;Ct<D.locationSize;Ct++)E(D.location+Ct,$/D.locationSize,V,U,wt*Q,(Ot+$/D.locationSize*Ct)*Q,lt)}else{if(O.isInstancedBufferAttribute){for(let et=0;et<D.locationSize;et++)m(D.location+et,O.meshPerAttribute);R.isInstancedMesh!==!0&&I._maxInstanceCount===void 0&&(I._maxInstanceCount=O.meshPerAttribute*O.count)}else for(let et=0;et<D.locationSize;et++)g(D.location+et);i.bindBuffer(i.ARRAY_BUFFER,P);for(let et=0;et<D.locationSize;et++)E(D.location+et,$/D.locationSize,V,U,$*Q,$/D.locationSize*et*Q,lt)}}else if(X!==void 0){let U=X[Z];if(U!==void 0)switch(U.length){case 2:i.vertexAttrib2fv(D.location,U);break;case 3:i.vertexAttrib3fv(D.location,U);break;case 4:i.vertexAttrib4fv(D.location,U);break;default:i.vertexAttrib1fv(D.location,U)}}}}_()}function w(){b();for(let R in n){let L=n[R];for(let F in L){let I=L[F];for(let B in I){let q=I[B];for(let X in q)h(q[X].object),delete q[X];delete I[B]}}delete n[R]}}function S(R){if(n[R.id]===void 0)return;let L=n[R.id];for(let F in L){let I=L[F];for(let B in I){let q=I[B];for(let X in q)h(q[X].object),delete q[X];delete I[B]}}delete n[R.id]}function x(R){for(let L in n){let F=n[L];for(let I in F){let B=F[I];if(B[R.id]===void 0)continue;let q=B[R.id];for(let X in q)h(q[X].object),delete q[X];delete B[R.id]}}}function y(R){for(let L in n){let F=n[L],I=R.isInstancedMesh===!0?R.id:0,B=F[I];if(B!==void 0){for(let q in B){let X=B[q];for(let Z in X)h(X[Z].object),delete X[Z];delete B[q]}delete F[I],Object.keys(F).length===0&&delete n[L]}}}function b(){T(),a=!0,r!==s&&(r=s,l(r.object))}function T(){s.geometry=null,s.program=null,s.wireframe=!1}return{setup:o,reset:b,resetDefaultState:T,dispose:w,releaseStatesOfGeometry:S,releaseStatesOfObject:y,releaseStatesOfProgram:x,initAttributes:v,enableAttribute:g,disableUnusedAttributes:_}}function Ym(i,t,e){let n;function s(c){n=c}function r(c,l){i.drawArrays(n,c,l),e.update(l,n,1)}function a(c,l,h){h!==0&&(i.drawArraysInstanced(n,c,l,h),e.update(l,n,h))}function o(c,l,h){if(h===0)return;t.get("WEBGL_multi_draw").multiDrawArraysWEBGL(n,c,0,l,0,h);let f=0;for(let u=0;u<h;u++)f+=l[u];e.update(f,n,1)}this.setMode=s,this.render=r,this.renderInstances=a,this.renderMultiDraw=o}function Zm(i,t,e,n){let s;function r(){if(s!==void 0)return s;if(t.has("EXT_texture_filter_anisotropic")===!0){let x=t.get("EXT_texture_filter_anisotropic");s=i.getParameter(x.MAX_TEXTURE_MAX_ANISOTROPY_EXT)}else s=0;return s}function a(x){return!(x!==Jn&&n.convert(x)!==i.getParameter(i.IMPLEMENTATION_COLOR_READ_FORMAT))}function o(x){let y=x===Sn&&(t.has("EXT_color_buffer_half_float")||t.has("EXT_color_buffer_float"));return!(x!==sn&&x!==Fn&&!y&&n.convert(x)!==i.getParameter(i.IMPLEMENTATION_COLOR_READ_TYPE))}function c(x){if(x==="highp"){if(i.getShaderPrecisionFormat(i.VERTEX_SHADER,i.HIGH_FLOAT).precision>0&&i.getShaderPrecisionFormat(i.FRAGMENT_SHADER,i.HIGH_FLOAT).precision>0)return"highp";x="mediump"}return x==="mediump"&&i.getShaderPrecisionFormat(i.VERTEX_SHADER,i.MEDIUM_FLOAT).precision>0&&i.getShaderPrecisionFormat(i.FRAGMENT_SHADER,i.MEDIUM_FLOAT).precision>0?"mediump":"lowp"}let l=e.precision!==void 0?e.precision:"highp",h=c(l);h!==l&&(zt("WebGLRenderer:",l,"not supported, using",h,"instead."),l=h);let d=e.reversedDepthBuffer===!0&&t.has("EXT_clip_control"),f=e.logarithmicDepthBuffer===!0&&d===!1;e.reversedDepthBuffer===!0&&d===!1&&zt("WebGLRenderer: Unable to use reversed depth buffer due to missing EXT_clip_control extension. Fallback to default depth buffer."),e.logarithmicDepthBuffer===!0&&d===!0&&zt("WebGLRenderer: Logarithmic depth buffer is ignored when reversed depth buffer is enabled.");let u=i.getParameter(i.MAX_TEXTURE_IMAGE_UNITS),p=i.getParameter(i.MAX_VERTEX_TEXTURE_IMAGE_UNITS),v=i.getParameter(i.MAX_TEXTURE_SIZE),g=i.getParameter(i.MAX_CUBE_MAP_TEXTURE_SIZE),m=i.getParameter(i.MAX_VERTEX_ATTRIBS),_=i.getParameter(i.MAX_VERTEX_UNIFORM_VECTORS),E=i.getParameter(i.MAX_VARYING_VECTORS),M=i.getParameter(i.MAX_FRAGMENT_UNIFORM_VECTORS),w=i.getParameter(i.MAX_SAMPLES),S=i.getParameter(i.SAMPLES);return{isWebGL2:!0,getMaxAnisotropy:r,getMaxPrecision:c,textureFormatReadable:a,textureTypeReadable:o,precision:l,logarithmicDepthBuffer:f,reversedDepthBuffer:d,maxTextures:u,maxVertexTextures:p,maxTextureSize:v,maxCubemapSize:g,maxAttributes:m,maxVertexUniforms:_,maxVaryings:E,maxFragmentUniforms:M,maxSamples:w,samples:S}}function $m(i){let t=this,e=null,n=0,s=!1,r=!1,a=new cn,o=new kt,c={value:null,needsUpdate:!1};this.uniform=c,this.numPlanes=0,this.numIntersection=0,this.init=function(d,f){let u=d.length!==0||f||n!==0||s;return s=f,n=d.length,u},this.beginShadows=function(){r=!0,h(null)},this.endShadows=function(){r=!1},this.setGlobalState=function(d,f){e=h(d,f,0)},this.setState=function(d,f,u){let p=d.clippingPlanes,v=d.clipIntersection,g=d.clipShadows,m=i.get(d);if(!s||p===null||p.length===0||r&&!g)r?h(null):l();else{let _=r?0:n,E=_*4,M=m.clippingState||null;c.value=M,M=h(p,f,E,u);for(let w=0;w!==E;++w)M[w]=e[w];m.clippingState=M,this.numIntersection=v?this.numPlanes:0,this.numPlanes+=_}};function l(){c.value!==e&&(c.value=e,c.needsUpdate=n>0),t.numPlanes=n,t.numIntersection=0}function h(d,f,u,p){let v=d!==null?d.length:0,g=null;if(v!==0){if(g=c.value,p!==!0||g===null){let m=u+v*4,_=f.matrixWorldInverse;o.getNormalMatrix(_),(g===null||g.length<m)&&(g=new Float32Array(m));for(let E=0,M=u;E!==v;++E,M+=4)a.copy(d[E]).applyMatrix4(_,o),a.normal.toArray(g,M),g[M+3]=a.constant}c.value=g,c.needsUpdate=!0}return t.numPlanes=v,t.numIntersection=0,g}}var Jr=class extends vn{constructor(t=1,e={}){super(t,t,e),this.isWebGLCubeRenderTarget=!0;let n={width:t,height:t,depth:1},s=[n,n,n,n,n,n];this.texture=new Ar(s),this._setTextureOptions(e),this.texture.isRenderTargetTexture=!0}fromEquirectangularTexture(t,e){this.texture.type=e.type,this.texture.colorSpace=e.colorSpace,this.texture.generateMipmaps=e.generateMipmaps,this.texture.minFilter=e.minFilter,this.texture.magFilter=e.magFilter;let n={uniforms:{tEquirect:{value:null}},vertexShader:`

				varying vec3 vWorldDirection;

				vec3 transformDirection( in vec3 dir, in mat4 matrix ) {

					return normalize( ( matrix * vec4( dir, 0.0 ) ).xyz );

				}

				void main() {

					vWorldDirection = transformDirection( position, modelMatrix );

					#include <begin_vertex>
					#include <project_vertex>

				}
			`,fragmentShader:`

				uniform sampler2D tEquirect;

				varying vec3 vWorldDirection;

				#include <common>

				void main() {

					vec3 direction = normalize( vWorldDirection );

					vec2 sampleUV = equirectUv( direction );

					gl_FragColor = texture2D( tEquirect, sampleUV );

				}
			`},s=new Et(5,5,5),r=new Re({name:"CubemapFromEquirect",uniforms:ds(n.uniforms),vertexShader:n.vertexShader,fragmentShader:n.fragmentShader,side:$e,blending:os});r.uniforms.tEquirect.value=e;let a=new le(s,r),o=e.minFilter;return e.minFilter===Zn&&(e.minFilter=Ue),new qs(1,10,this).update(t,a),e.minFilter=o,a.geometry.dispose(),a.material.dispose(),this}clear(t,e=!0,n=!0,s=!0){let r=t.getRenderTarget();for(let a=0;a<6;a++)t.setRenderTarget(this,a),t.clear(e,n,s);t.setRenderTarget(r)}},zu=256,Jm=3,Km=20,cd=256,ld=16,jm=3,Qm=new k,tg=new Lt,nc=class i{constructor(t){this._renderer=t,this._cubeSize=0,this._sourceTarget=null,this._cubeCamera=new qs(1,10,null),this._boxMesh=new le(new Et(5,5,5),null),this._cubemapMaterial=null,this._equirectMaterial=null,this._blurMaterial=null,this._ggxMaterial=null,this._integrationMaterial=null}fromScene(t,e=0,n=.1,s=100,r={}){let{size:a=256,position:o=Qm}=r,c=this._renderer;this._setSize(a);let l=this._allocateTarget(),h=this._getSourceTarget(!0);e>0&&(h.texture.mipmapsAutoUpdate=!1);let d=c.autoClear,f=c.autoClearColor,u=c.autoClearDepth,p=c.autoClearStencil,v=t.background;c.autoClear=!0,c.autoClearColor=!0,c.autoClearDepth=!0,c.autoClearStencil=!0,v===null&&(t.background=c.getClearColor(tg));let g=new qs(n,s,h);return g.position.copy(o),g.update(c,t),c.autoClear=d,c.autoClearColor=f,c.autoClearDepth=u,c.autoClearStencil=p,t.background=v,e>0&&(h.texture.mipmapsAutoUpdate=!0,this._blur(l,e)),this._applyPMREM(l),l}fromEquirectangular(t,e=null){return this._fromTexture(t,e)}fromCubemap(t,e=null){return this._fromTexture(t,e)}compileCubemapShader(){this._cubemapMaterial===null&&(this._cubemapMaterial=Gu(),this._compileMaterial(this._cubemapMaterial))}compileEquirectangularShader(){this._equirectMaterial===null&&(this._equirectMaterial=ku(),this._compileMaterial(this._equirectMaterial))}dispose(){this._sourceTarget!==null&&this._sourceTarget.dispose(),this._cubemapMaterial!==null&&this._cubemapMaterial.dispose(),this._equirectMaterial!==null&&this._equirectMaterial.dispose(),this._blurMaterial!==null&&this._blurMaterial.dispose(),this._ggxMaterial!==null&&this._ggxMaterial.dispose(),this._integrationMaterial!==null&&this._integrationMaterial.dispose(),this._boxMesh.geometry.dispose()}static lodToRoughness(t,e){return e>0?1-Math.sqrt(1-t/e):0}_setSize(t){this._cubeSize=Math.max(zu,Tl(t))}_fromTexture(t,e){t.mapping===hs||t.mapping===Zs?this._setSize(t.image.length===0?zu:t.image[0].width||t.image[0].image.width):this._setSize(t.image.width/4);let n=e||this._allocateTarget();return this._textureToCubemap(t),this._applyPMREM(n),n}_allocateTarget(){let t=this._cubeSize,e=Hu(t,!1,!1),n=Math.log2(t)-Jm;for(let s=0;s<=n;s++)e.texture.mipmaps.push({width:t>>s,height:t>>s});return e.texture.name="PMREM",e.texture.isPMREMTexture=!0,e}_getSourceTarget(t=!1){let e=this._cubeSize,n=this._sourceTarget;return(n===null||n.width!==e||t&&n.depthBuffer===!1)&&(n!==null&&n.dispose(),this._sourceTarget=Hu(e,!0,t)),this._sourceTarget}_compileMaterial(t){this._boxMesh.material=t,this._renderer.compile(this._boxMesh,this._cubeCamera.children[0])}_renderCube(t,e,n){let s=this._boxMesh,r=this._cubeCamera;s.material=n,r.renderTarget=t,r.activeMipmapLevel=e;let a=t.width>>e;t.viewport.set(0,0,a,a),r.update(this._renderer,s),t.viewport.set(0,0,t.width,t.height)}_textureToCubemap(t){let e;t.mapping===hs||t.mapping===Zs?(this._cubemapMaterial===null&&(this._cubemapMaterial=Gu()),e=this._cubemapMaterial,e.uniforms.flipEnvMap.value=t.isRenderTargetTexture===!1?-1:1):(this._equirectMaterial===null&&(this._equirectMaterial=ku()),e=this._equirectMaterial),e.uniforms.envMap.value=t,this._renderCube(this._getSourceTarget(),0,e)}_applyPMREM(t){this._ggxMaterial===null&&(this._ggxMaterial=eg(),this._integrationMaterial=ng());let e=this._cubeSize,n=t.texture.mipmaps.length-1,s=this._ggxMaterial.uniforms;s.envMap.value=this._sourceTarget.texture;let r=this._integrationMaterial.uniforms;r.envMap.value=this._sourceTarget.texture,r.sourceLod.value=Math.log2(e/ld);for(let a=0;a<=n;a++){let o=i.lodToRoughness(a,n);if(a>n-jm)r.roughness.value=o,this._renderCube(t,a,this._integrationMaterial);else{let c=o>0?Math.log2(e)+.5*Math.log2(6/(cd*Math.pow(o,4)))+.5:0;s.roughness.value=o,s.lodBias.value=c,this._renderCube(t,a,this._ggxMaterial)}}}_blur(t,e){this._blurMaterial===null&&(this._blurMaterial=ig());let n=this._blurMaterial,s=n.uniforms,r=this._sourceTarget;s.sigma.value=Math.min(e,Math.PI)/Math.SQRT2,s.envMap.value=r.texture,this._renderCube(t,0,n),s.envMap.value=t.texture,this._renderCube(r,0,n)}};function Hu(i,t,e){return new Jr(i,{minFilter:Zn,generateMipmaps:t,type:Sn,colorSpace:vr,depthBuffer:e})}function Kr(i,t,e){return new Re({name:i,uniforms:t,vertexShader:Qt.cube_vert,fragmentShader:e,side:$e,blending:os,depthTest:!1,depthWrite:!1})}function eg(){return Kr("PMREMGGXConvolution",{envMap:{value:null},roughness:{value:0},lodBias:{value:0}},`

		#define GGX_SAMPLES ${cd}u

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float roughness;
		uniform float lodBias;

		#include <common>

		// Van der Corput radical inverse
		float radicalInverse_VdC( uint bits ) {

			bits = ( bits << 16u ) | ( bits >> 16u );
			bits = ( ( bits & 0x55555555u ) << 1u ) | ( ( bits & 0xAAAAAAAAu ) >> 1u );
			bits = ( ( bits & 0x33333333u ) << 2u ) | ( ( bits & 0xCCCCCCCCu ) >> 2u );
			bits = ( ( bits & 0x0F0F0F0Fu ) << 4u ) | ( ( bits & 0xF0F0F0F0u ) >> 4u );
			bits = ( ( bits & 0x00FF00FFu ) << 8u ) | ( ( bits & 0xFF00FF00u ) >> 8u );
			return float( bits ) * 2.3283064365386963e-10; // / 0x100000000

		}

		// Hammersley sequence
		vec2 hammersley( uint i, uint N ) {

			return vec2( float( i ) / float( N ), radicalInverse_VdC( i ) );

		}

		void main() {

			vec3 N = normalize( vWorldDirection );

			// For very low roughness, just sample the environment directly
			if ( roughness < 0.001 ) {

				gl_FragColor = vec4( textureLod( envMap, N, 0.0 ).rgb, 1.0 );
				return;

			}

			float alpha = roughness * roughness;
			float alpha2 = alpha * alpha;

			// Tangent space basis for VNDF sampling
			vec3 up = abs( N.z ) < 0.999 ? vec3( 0.0, 0.0, 1.0 ) : vec3( 1.0, 0.0, 0.0 );
			vec3 tangent = normalize( cross( up, N ) );
			vec3 bitangent = cross( N, tangent );

			vec3 prefilteredColor = vec3( 0.0 );
			float totalWeight = 0.0;

			for ( uint i = 0u; i < GGX_SAMPLES; i ++ ) {

				vec2 Xi = hammersley( i, GGX_SAMPLES );

				// With V = N, sample the reflected direction directly.
				float invQ = 1.0 / ( 1.0 - Xi.x + alpha2 * Xi.x );
				float NdotL = ( 1.0 - Xi.x - alpha2 * Xi.x ) * invQ;

				if ( NdotL > 0.0 ) {

					float phi = 2.0 * PI * Xi.y;
					float sinTheta = 2.0 * alpha * sqrt( Xi.x * ( 1.0 - Xi.x ) ) * invQ;
					vec3 L = N * NdotL + ( tangent * cos( phi ) + bitangent * sin( phi ) ) * sinTheta;

					// Match the source mip to the sample's solid angle. The terms
					// independent of the sample are precomputed in lodBias.
					float d = alpha2 * invQ;
					float lod = max( log2( d ) + lodBias, 0.0 );

					// Weight by NdotL for the split-sum approximation
					prefilteredColor += textureLod( envMap, L, lod ).rgb * NdotL;
					totalWeight += NdotL;

				}

			}

			gl_FragColor = vec4( prefilteredColor / totalWeight, 1.0 );

		}
	`)}function ng(){return Kr("PMREMGGXIntegration",{envMap:{value:null},roughness:{value:0},sourceLod:{value:0},sourceSize:{value:ld}},`

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float roughness;
		uniform float sourceLod;
		uniform int sourceSize;

		void main() {

			vec3 N = normalize( vWorldDirection );

			float alpha = roughness * roughness;
			float alpha2 = alpha * alpha;

			float texelSize = 2.0 / float( sourceSize );

			vec3 prefilteredColor = vec3( 0.0 );
			float totalWeight = 0.0;

			// Pair opposite texels: only the one in N's hemisphere contributes.
			for ( int face = 0; face < 3; face ++ ) {

				for ( int y = 0; y < sourceSize; y ++ ) {

					for ( int x = 0; x < sourceSize; x ++ ) {

						vec2 uv = ( vec2( x, y ) + 0.5 ) * texelSize - 1.0;
						vec3 texelDirection = face == 0 ? vec3( 1.0, uv ) : ( face == 1 ? vec3( uv.x, 1.0, uv.y ) : vec3( uv, 1.0 ) );

						float invDistance = inversesqrt( 1.0 + dot( uv, uv ) );
						float NdotL = dot( N, texelDirection );
						texelDirection *= NdotL < 0.0 ? - 1.0 : 1.0;
						NdotL = abs( NdotL ) * invDistance;

						// With V = N, NdotH squared is ( 1 + NdotL ) / 2. Common factors
						// in the GGX distribution and texel solid angle cancel when normalized.
						float d = 1.0 + alpha2 + ( alpha2 - 1.0 ) * NdotL;
						float weight = NdotL * invDistance * invDistance * invDistance / ( d * d );

						prefilteredColor += textureLod( envMap, texelDirection, sourceLod ).rgb * weight;
						totalWeight += weight;

					}

				}

			}

			gl_FragColor = vec4( prefilteredColor / totalWeight, 1.0 );

		}
	`)}function ig(){return Kr("PMREMSphericalGaussianBlur",{envMap:{value:null},sigma:{value:0}},`

		#define SAMPLES ${Km}
		#define GOLDEN_ANGLE 2.39996322973

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float sigma;

		#include <common>

		void main() {

			vec3 outputDirection = normalize( vWorldDirection );

			vec3 up = abs( outputDirection.z ) < 0.999 ? vec3( 0.0, 0.0, 1.0 ) : vec3( 1.0, 0.0, 0.0 );
			vec3 tangent = normalize( cross( up, outputDirection ) );
			vec3 bitangent = cross( outputDirection, tangent );

			// Truncate the kernel at three standard deviations or at the antipode.
			float thetaMax = min( 3.0 * sigma, PI );
			float truncation = 1.0 - exp( - 0.5 * thetaMax * thetaMax / ( sigma * sigma ) );

			vec3 accumColor = vec3( 0.0 );
			float accumWeight = 0.0;

			for ( int i = 0; i < SAMPLES; i ++ ) {

				// Stratified inverse-CDF sampling of the Gaussian, placed on a golden-angle spiral.
				float stratum = ( float( i ) + 0.5 ) / float( SAMPLES );
				float theta = sigma * sqrt( - 2.0 * log( 1.0 - stratum * truncation ) );
				float phi = float( i ) * GOLDEN_ANGLE;

				vec3 offset = cos( phi ) * tangent + sin( phi ) * bitangent;
				vec3 sampleDirection = cos( theta ) * outputDirection + sin( theta ) * offset;

				// Correct the planar sample density to solid angle.
				float weight = sin( theta ) / theta;

				accumColor += weight * textureLod( envMap, sampleDirection, 0.0 ).rgb;
				accumWeight += weight;

			}

			gl_FragColor = vec4( accumColor / accumWeight, 1.0 );

		}
	`)}function ku(){return Kr("PMREMEquirectangularToCubemap",{envMap:{value:null}},`

		varying vec3 vWorldDirection;

		uniform sampler2D envMap;

		#include <common>

		void main() {

			// Average four subpixel samples to preserve small, bright features.
			vec3 direction = normalize( vWorldDirection );
			vec3 dx = dFdx( direction ) * 0.25;
			vec3 dy = dFdy( direction ) * 0.25;

			vec3 color = textureLod( envMap, equirectUv( normalize( direction - dx - dy ) ), 0.0 ).rgb;
			color += textureLod( envMap, equirectUv( normalize( direction + dx - dy ) ), 0.0 ).rgb;
			color += textureLod( envMap, equirectUv( normalize( direction - dx + dy ) ), 0.0 ).rgb;
			color += textureLod( envMap, equirectUv( normalize( direction + dx + dy ) ), 0.0 ).rgb;
			gl_FragColor = vec4( color * 0.25, 1.0 );

		}
	`)}function Gu(){return Kr("PMREMCubemapToCubemap",{envMap:{value:null},flipEnvMap:{value:-1}},`

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float flipEnvMap;

		void main() {

			gl_FragColor = vec4( textureCube( envMap, vec3( flipEnvMap * vWorldDirection.x, vWorldDirection.yz ) ).rgb, 1.0 );

		}
	`)}function sg(i){let t=new WeakMap,e=new WeakMap,n=null;function s(f,u=!1){return f==null?null:u?a(f):r(f)}function r(f){if(f&&f.isTexture){let u=f.mapping;if(u===po||u===mo)if(t.has(f)){let p=t.get(f).texture;return o(p,f.mapping)}else{let p=f.image;if(p&&p.height>0){let v=new Jr(p.height);return v.fromEquirectangularTexture(i,f),t.set(f,v),f.addEventListener("dispose",l),o(v.texture,f.mapping)}else return null}}return f}function a(f){if(f&&f.isTexture&&f.isPMREMTexture!==!0){let u=f.mapping,p=u===po||u===mo,v=u===hs||u===Zs;if(p||v){let g=e.get(f),m=g!==void 0?g.texture.pmremVersion:0;if(f.isRenderTargetTexture&&f.pmremVersion!==m)return n===null&&(n=new nc(i)),g=p?n.fromEquirectangular(f,g):n.fromCubemap(f,g),g.texture.pmremVersion=f.pmremVersion,e.set(f,g),g.texture;if(g!==void 0)return g.texture;{let _=f.image;return p&&_&&_.height>0||v&&_&&c(_)?(n===null&&(n=new nc(i)),g=p?n.fromEquirectangular(f):n.fromCubemap(f),g.texture.pmremVersion=f.pmremVersion,e.set(f,g),f.addEventListener("dispose",h),g.texture):null}}}return f}function o(f,u){return u===po?f.mapping=hs:u===mo&&(f.mapping=Zs),f}function c(f){let u=0,p=6;for(let v=0;v<p;v++)f[v]!==void 0&&u++;return u===p}function l(f){let u=f.target;u.removeEventListener("dispose",l);let p=t.get(u);p!==void 0&&(t.delete(u),p.dispose())}function h(f){let u=f.target;u.removeEventListener("dispose",h);let p=e.get(u);p!==void 0&&(e.delete(u),p.dispose())}function d(){t=new WeakMap,e=new WeakMap,n!==null&&(n.dispose(),n=null)}return{get:s,dispose:d}}function rg(i){let t={};function e(n){if(t[n]!==void 0)return t[n];let s=i.getExtension(n);return t[n]=s,s}return{has:function(n){return e(n)!==null},init:function(){e("EXT_color_buffer_float"),e("WEBGL_clip_cull_distance"),e("OES_texture_float_linear"),e("EXT_color_buffer_half_float"),e("WEBGL_multisampled_render_to_texture"),e("WEBGL_render_shared_exponent")},get:function(n){let s=e(n);return s===null&&mr("WebGLRenderer: "+n+" extension not supported."),s}}}function ag(i,t,e,n){let s={},r=new WeakMap,a=new FinalizationRegistry(p=>delete s[p]);function o(p){c(p.target)}function c(p){p.index!==null&&t.remove(p.index);for(let g in p.attributes)t.remove(p.attributes[g]);p.removeEventListener("dispose",o),delete s[p.id],a.unregister(p);let v=r.get(p);v&&(t.remove(v),r.delete(p)),n.releaseStatesOfGeometry(p),p.isInstancedBufferGeometry===!0&&delete p._maxInstanceCount,e.memory.geometries--}function l(p,v){return s[v.id]!==void 0||(v.addEventListener("dispose",o),s[v.id]=new WeakRef(v),a.register(v,v.id,v),e.memory.geometries++),v}function h(p){let v=p.attributes;for(let g in v)t.update(v[g],i.ARRAY_BUFFER)}function d(p){let v=p.index,g=p.attributes.position,m=0;if(g===void 0)return;let _=v!==null?v.array.length:g.array.length/3-1,E=g.count>=65535?is:ns,M=new E(Math.ceil(_/3)*6,1),w=M.array;if(v!==null){let x=v.array;m=v.version;for(let y=0,b=0;y<_;y+=3){let T=x[y+0],R=x[y+1],L=x[y+2];w[b++]=T,w[b++]=R,w[b++]=R,w[b++]=L,w[b++]=L,w[b++]=T}}else{m=g.version;for(let x=0,y=0;x<_;x+=3){let b=x+0,T=x+1,R=x+2;w[y++]=b,w[y++]=T,w[y++]=T,w[y++]=R,w[y++]=R,w[y++]=b}}M.version=m;let S=r.get(p);S&&t.remove(S),r.set(p,M)}function f(p){let v=r.get(p);if(v){let g=p.index;g!==null&&v.version<g.version&&d(p)}else d(p);return r.get(p)}function u(){for(let p in s){let v=s[p].deref();v!==void 0&&c(v)}}return{get:l,update:h,getWireframeAttribute:f,dispose:u}}function og(i,t,e){let n;function s(d){n=d}let r,a;function o(d){r=d.type,a=d.bytesPerElement}function c(d,f){i.drawElements(n,f,r,d*a),e.update(f,n,1)}function l(d,f,u){u!==0&&(i.drawElementsInstanced(n,f,r,d*a,u),e.update(f,n,u))}function h(d,f,u){if(u===0)return;t.get("WEBGL_multi_draw").multiDrawElementsWEBGL(n,f,0,r,d,0,u);let v=0;for(let g=0;g<u;g++)v+=f[g];e.update(v,n,1)}this.setMode=s,this.setIndex=o,this.render=c,this.renderInstances=l,this.renderMultiDraw=h}function cg(i){let t={geometries:0,textures:0},e={frame:0,calls:0,triangles:0,points:0,lines:0};function n(r,a,o){switch(e.calls++,a){case i.TRIANGLES:e.triangles+=o*(r/3);break;case i.LINES:e.lines+=o*(r/2);break;case i.LINE_STRIP:e.lines+=o*(r-1);break;case i.LINE_LOOP:e.lines+=o*r;break;case i.POINTS:e.points+=o*r;break;default:Wt("WebGLInfo: Unknown draw mode:",a);break}}function s(){e.calls=0,e.triangles=0,e.points=0,e.lines=0}return{memory:t,render:e,programs:null,autoReset:!0,reset:s,update:n}}function lg(i,t,e){let n=new WeakMap,s=new ve;function r(a,o,c){let l=a.morphTargetInfluences,h=o.morphAttributes.position||o.morphAttributes.normal||o.morphAttributes.color,d=h!==void 0?h.length:0,f=n.get(o);if(f===void 0||f.count!==d){let b=function(){x.dispose(),n.delete(o),o.removeEventListener("dispose",b)};f!==void 0&&f.texture.dispose();let u=o.morphAttributes.position!==void 0,p=o.morphAttributes.normal!==void 0,v=o.morphAttributes.color!==void 0,g=o.morphAttributes.position||[],m=o.morphAttributes.normal||[],_=o.morphAttributes.color||[],E=0;u===!0&&(E=1),p===!0&&(E=2),v===!0&&(E=3);let M=o.attributes.position.count*E,w=1;M>t.maxTextureSize&&(w=Math.ceil(M/t.maxTextureSize),M=t.maxTextureSize);let S=new Float32Array(M*w*4*d),x=new Mr(S,M,w,d);x.type=Fn,x.needsUpdate=!0;let y=E*4;for(let T=0;T<d;T++){let R=g[T],L=m[T],F=_[T],I=M*w*4*T;for(let B=0;B<R.count;B++){let q=B*y;u===!0&&(s.fromBufferAttribute(R,B),S[I+q+0]=s.x,S[I+q+1]=s.y,S[I+q+2]=s.z,S[I+q+3]=0),p===!0&&(s.fromBufferAttribute(L,B),S[I+q+4]=s.x,S[I+q+5]=s.y,S[I+q+6]=s.z,S[I+q+7]=0),v===!0&&(s.fromBufferAttribute(F,B),S[I+q+8]=s.x,S[I+q+9]=s.y,S[I+q+10]=s.z,S[I+q+11]=F.itemSize===4?s.w:1)}}f={count:d,texture:x,size:new Ut(M,w)},n.set(o,f),o.addEventListener("dispose",b)}if(a.isInstancedMesh===!0&&a.morphTexture!==null)c.getUniforms().setValue(i,"morphTexture",a.morphTexture,e);else{let u=0;for(let v=0;v<l.length;v++)u+=l[v];let p=o.morphTargetsRelative?1:1-u;c.getUniforms().setValue(i,"morphTargetBaseInfluence",p),c.getUniforms().setValue(i,"morphTargetInfluences",l)}c.getUniforms().setValue(i,"morphTargetsTexture",f.texture,e),c.getUniforms().setValue(i,"morphTargetsTextureSize",f.size)}return{update:r}}function hg(i,t,e,n,s){let r=new WeakMap;function a(l){let h=s.render.frame,d=l.geometry,f=t.get(l,d);if(r.get(f)!==h&&(t.update(f),r.set(f,h)),l.isInstancedMesh&&(l.hasEventListener("dispose",c)===!1&&l.addEventListener("dispose",c),r.get(l)!==h&&(e.update(l.instanceMatrix,i.ARRAY_BUFFER),l.instanceColor!==null&&e.update(l.instanceColor,i.ARRAY_BUFFER),r.set(l,h))),l.isSkinnedMesh){let u=l.skeleton;r.get(u)!==h&&(u.update(),r.set(u,h))}return f}function o(){r=new WeakMap}function c(l){let h=l.target;h.removeEventListener("dispose",c),n.releaseStatesOfObject(h),e.remove(h.instanceMatrix),h.instanceColor!==null&&e.remove(h.instanceColor)}return{update:a,dispose:o}}var ug={[ol]:"LINEAR_TONE_MAPPING",[cl]:"REINHARD_TONE_MAPPING",[ll]:"CINEON_TONE_MAPPING",[Hr]:"ACES_FILMIC_TONE_MAPPING",[ul]:"AGX_TONE_MAPPING",[dl]:"NEUTRAL_TONE_MAPPING",[hl]:"CUSTOM_TONE_MAPPING"};function dg(i,t,e,n,s,r){let a=new vn(t,e,{type:i,depthBuffer:s,stencilBuffer:r,samples:n?4:0,storeMultisampledDepthBuffer:!1,storeMultisampledStencilBuffer:!1,resolveDepthBuffer:!1,resolveStencilBuffer:!1}),o=null,c=null,l=null,h=new $t;h.setAttribute("position",new Mt([-1,3,0,-1,-1,0,3,-1,0],3)),h.setAttribute("uv",new Mt([0,2,0,0,2,0],2));let d=new Ka({uniforms:{tDiffuse:{value:null}},vertexShader:`
			precision highp float;

			uniform mat4 modelViewMatrix;
			uniform mat4 projectionMatrix;

			attribute vec3 position;
			attribute vec2 uv;

			varying vec2 vUv;

			void main() {
				vUv = uv;
				gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
			}`,fragmentShader:`
			precision highp float;

			uniform sampler2D tDiffuse;

			varying vec2 vUv;

			#include <tonemapping_pars_fragment>
			#include <colorspace_pars_fragment>

			void main() {
				gl_FragColor = texture2D( tDiffuse, vUv );

				#ifdef LINEAR_TONE_MAPPING
					gl_FragColor.rgb = LinearToneMapping( gl_FragColor.rgb );
				#elif defined( REINHARD_TONE_MAPPING )
					gl_FragColor.rgb = ReinhardToneMapping( gl_FragColor.rgb );
				#elif defined( CINEON_TONE_MAPPING )
					gl_FragColor.rgb = CineonToneMapping( gl_FragColor.rgb );
				#elif defined( ACES_FILMIC_TONE_MAPPING )
					gl_FragColor.rgb = ACESFilmicToneMapping( gl_FragColor.rgb );
				#elif defined( AGX_TONE_MAPPING )
					gl_FragColor.rgb = AgXToneMapping( gl_FragColor.rgb );
				#elif defined( NEUTRAL_TONE_MAPPING )
					gl_FragColor.rgb = NeutralToneMapping( gl_FragColor.rgb );
				#elif defined( CUSTOM_TONE_MAPPING )
					gl_FragColor.rgb = CustomToneMapping( gl_FragColor.rgb );
				#endif

				#ifdef SRGB_TRANSFER
					gl_FragColor = sRGBTransferOETF( gl_FragColor );
				#endif
			}`,depthTest:!1,depthWrite:!1}),f=new le(h,d),u=new Or(-1,1,1,-1,0,1),p=null,v=null,g=!1,m,_=null,E=[],M=!1;this.setSize=function(w,S){a.setSize(w,S),o!==null&&o.setSize(w,S),c!==null&&c.setSize(w,S);for(let x=0;x<E.length;x++){let y=E[x];y.setSize&&y.setSize(w,S)}},this.setEffects=function(w){E=w,M=E.length>0&&E[0].isRenderPass===!0;let S=a.width,x=a.height;E.length>0&&o===null&&(o=new vn(S,x,{type:Sn,depthBuffer:!1,stencilBuffer:!1}),c=new vn(S,x,{type:Sn,depthBuffer:!1,stencilBuffer:!1}));let y=s===!0&&E.some(b=>b.needsDepthTexture===!0);y!==(a.depthTexture!==null)&&(y===!0&&l===null&&(l=new wi(S,x),r===!0&&(l.format=bi,l.type=us)),a.dispose(),a.depthTexture=y?l:null,a.resolveDepthBuffer=y,a.storeMultisampledDepthBuffer=y);for(let b=0;b<E.length;b++){let T=E[b];T.setSize&&T.setSize(S,x),y&&T.needsDepthTexture===!0&&T.setDepthTexture&&T.setDepthTexture(l)}},this.begin=function(w,S){if(g||w.toneMapping===oi&&E.length===0)return!1;if(_=S,S!==null){let x=S.width,y=S.height;(a.width!==x||a.height!==y)&&this.setSize(x,y)}return M===!1&&w.setRenderTarget(a),m=w.toneMapping,w.toneMapping=oi,!0},this.hasRenderPass=function(){return M},this.end=function(w,S){w.toneMapping=m,g=!0;let x=a,y=o;for(let b=0;b<E.length;b++){let T=E[b];T.enabled!==!1&&(T.render(w,y,x,S),T.needsSwap!==!1&&(x=y,y=y===o?c:o))}if(p!==w.outputColorSpace||v!==w.toneMapping){p=w.outputColorSpace,v=w.toneMapping,d.defines={},re.getTransfer(p)===ue&&(d.defines.SRGB_TRANSFER="");let b=ug[v];b&&(d.defines[b]=""),d.needsUpdate=!0}d.uniforms.tDiffuse.value=x.texture,w.setRenderTarget(_),w.render(f,u),_=null,g=!1},this.isCompositing=function(){return g},this.dispose=function(){a.dispose(),o!==null&&o.dispose(),c!==null&&c.dispose(),h.dispose(),d.dispose()}}var hd=new en,ud=new wi(1,1),dd=new Rr(1),fd=new Mr,pd=new qa,md=new Ar,Vu=[],Wu=[],Xu=new Float32Array(16),qu=new Float32Array(9),Yu=new Float32Array(4);function js(i,t,e){let n=i[0];if(n<=0||n>0)return i;let s=t*e,r=Vu[s];if(r===void 0&&(r=new Float32Array(s),Vu[s]=r),t!==0){n.toArray(r,0);for(let a=1,o=0;a!==t;++a)o+=e,i[a].toArray(r,o)}return r}function He(i,t){if(i.length!==t.length)return!1;for(let e=0,n=i.length;e<n;e++)if(i[e]!==t[e])return!1;return!0}function ke(i,t){for(let e=0,n=t.length;e<n;e++)i[e]=t[e]}function sc(i,t){let e=Wu[t];e===void 0&&(e=new Int32Array(t),Wu[t]=e);for(let n=0;n!==t;++n)e[n]=i.allocateTextureUnit();return e}function fg(i,t){let e=this.cache;e[0]!==t&&(i.uniform1f(this.addr,t),e[0]=t)}function pg(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y)&&(i.uniform2f(this.addr,t.x,t.y),e[0]=t.x,e[1]=t.y);else{if(He(e,t))return;i.uniform2fv(this.addr,t),ke(e,t)}}function mg(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y||e[2]!==t.z)&&(i.uniform3f(this.addr,t.x,t.y,t.z),e[0]=t.x,e[1]=t.y,e[2]=t.z);else if(t.r!==void 0)(e[0]!==t.r||e[1]!==t.g||e[2]!==t.b)&&(i.uniform3f(this.addr,t.r,t.g,t.b),e[0]=t.r,e[1]=t.g,e[2]=t.b);else{if(He(e,t))return;i.uniform3fv(this.addr,t),ke(e,t)}}function gg(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y||e[2]!==t.z||e[3]!==t.w)&&(i.uniform4f(this.addr,t.x,t.y,t.z,t.w),e[0]=t.x,e[1]=t.y,e[2]=t.z,e[3]=t.w);else{if(He(e,t))return;i.uniform4fv(this.addr,t),ke(e,t)}}function xg(i,t){let e=this.cache,n=t.elements;if(n===void 0){if(He(e,t))return;i.uniformMatrix2fv(this.addr,!1,t),ke(e,t)}else{if(He(e,n))return;Yu.set(n),i.uniformMatrix2fv(this.addr,!1,Yu),ke(e,n)}}function _g(i,t){let e=this.cache,n=t.elements;if(n===void 0){if(He(e,t))return;i.uniformMatrix3fv(this.addr,!1,t),ke(e,t)}else{if(He(e,n))return;qu.set(n),i.uniformMatrix3fv(this.addr,!1,qu),ke(e,n)}}function vg(i,t){let e=this.cache,n=t.elements;if(n===void 0){if(He(e,t))return;i.uniformMatrix4fv(this.addr,!1,t),ke(e,t)}else{if(He(e,n))return;Xu.set(n),i.uniformMatrix4fv(this.addr,!1,Xu),ke(e,n)}}function yg(i,t){let e=this.cache;e[0]!==t&&(i.uniform1i(this.addr,t),e[0]=t)}function Mg(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y)&&(i.uniform2i(this.addr,t.x,t.y),e[0]=t.x,e[1]=t.y);else{if(He(e,t))return;i.uniform2iv(this.addr,t),ke(e,t)}}function Sg(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y||e[2]!==t.z)&&(i.uniform3i(this.addr,t.x,t.y,t.z),e[0]=t.x,e[1]=t.y,e[2]=t.z);else{if(He(e,t))return;i.uniform3iv(this.addr,t),ke(e,t)}}function Eg(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y||e[2]!==t.z||e[3]!==t.w)&&(i.uniform4i(this.addr,t.x,t.y,t.z,t.w),e[0]=t.x,e[1]=t.y,e[2]=t.z,e[3]=t.w);else{if(He(e,t))return;i.uniform4iv(this.addr,t),ke(e,t)}}function wg(i,t){let e=this.cache;e[0]!==t&&(i.uniform1ui(this.addr,t),e[0]=t)}function bg(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y)&&(i.uniform2ui(this.addr,t.x,t.y),e[0]=t.x,e[1]=t.y);else{if(He(e,t))return;i.uniform2uiv(this.addr,t),ke(e,t)}}function Tg(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y||e[2]!==t.z)&&(i.uniform3ui(this.addr,t.x,t.y,t.z),e[0]=t.x,e[1]=t.y,e[2]=t.z);else{if(He(e,t))return;i.uniform3uiv(this.addr,t),ke(e,t)}}function Ag(i,t){let e=this.cache;if(t.x!==void 0)(e[0]!==t.x||e[1]!==t.y||e[2]!==t.z||e[3]!==t.w)&&(i.uniform4ui(this.addr,t.x,t.y,t.z,t.w),e[0]=t.x,e[1]=t.y,e[2]=t.z,e[3]=t.w);else{if(He(e,t))return;i.uniform4uiv(this.addr,t),ke(e,t)}}function rc(i){return i.version===0&&(i.compareFunction=Sl,i.needsUpdate=!0),i}function Rg(i,t,e){let n=this.cache,s=e.allocateTextureUnit();n[0]!==s&&(i.uniform1i(this.addr,s),n[0]=s);let r;this.type===i.SAMPLER_2D_SHADOW?r=rc(ud):r=hd,e.setTexture2D(t||r,s)}function Cg(i,t,e){let n=this.cache,s=e.allocateTextureUnit();n[0]!==s&&(i.uniform1i(this.addr,s),n[0]=s),e.setTexture3D(t||pd,s)}function Pg(i,t,e){let n=this.cache,s=e.allocateTextureUnit();n[0]!==s&&(i.uniform1i(this.addr,s),n[0]=s);let r;this.type===i.SAMPLER_CUBE_SHADOW?r=rc(dd):r=md,e.setTextureCube(t||r,s)}function Ig(i,t,e){let n=this.cache,s=e.allocateTextureUnit();n[0]!==s&&(i.uniform1i(this.addr,s),n[0]=s),e.setTexture2DArray(t||fd,s)}function Lg(i){switch(i){case 5126:return fg;case 35664:return pg;case 35665:return mg;case 35666:return gg;case 35674:return xg;case 35675:return _g;case 35676:return vg;case 5124:case 35670:return yg;case 35667:case 35671:return Mg;case 35668:case 35672:return Sg;case 35669:case 35673:return Eg;case 5125:return wg;case 36294:return bg;case 36295:return Tg;case 36296:return Ag;case 35678:case 36198:case 36298:case 36306:case 35682:return Rg;case 35679:case 36299:case 36307:return Cg;case 35680:case 36300:case 36308:case 36293:return Pg;case 36289:case 36303:case 36311:case 36292:return Ig}}function Dg(i,t){i.uniform1fv(this.addr,t)}function Ng(i,t){let e=js(t,this.size,2);i.uniform2fv(this.addr,e)}function Ug(i,t){let e=js(t,this.size,3);i.uniform3fv(this.addr,e)}function Fg(i,t){let e=js(t,this.size,4);i.uniform4fv(this.addr,e)}function Og(i,t){let e=js(t,this.size,4);i.uniformMatrix2fv(this.addr,!1,e)}function Bg(i,t){let e=js(t,this.size,9);i.uniformMatrix3fv(this.addr,!1,e)}function zg(i,t){let e=js(t,this.size,16);i.uniformMatrix4fv(this.addr,!1,e)}function Hg(i,t){i.uniform1iv(this.addr,t)}function kg(i,t){i.uniform2iv(this.addr,t)}function Gg(i,t){i.uniform3iv(this.addr,t)}function Vg(i,t){i.uniform4iv(this.addr,t)}function Wg(i,t){i.uniform1uiv(this.addr,t)}function Xg(i,t){i.uniform2uiv(this.addr,t)}function qg(i,t){i.uniform3uiv(this.addr,t)}function Yg(i,t){i.uniform4uiv(this.addr,t)}function Zg(i,t,e){let n=this.cache,s=t.length,r=sc(e,s);He(n,r)||(i.uniform1iv(this.addr,r),ke(n,r));let a;this.type===i.SAMPLER_2D_SHADOW?a=rc(ud):a=hd;for(let o=0;o!==s;++o)e.setTexture2D(t[o]||a,r[o])}function $g(i,t,e){let n=this.cache,s=t.length,r=sc(e,s);He(n,r)||(i.uniform1iv(this.addr,r),ke(n,r));for(let a=0;a!==s;++a)e.setTexture3D(t[a]||pd,r[a])}function Jg(i,t,e){let n=this.cache,s=t.length,r=sc(e,s);He(n,r)||(i.uniform1iv(this.addr,r),ke(n,r));let a;this.type===i.SAMPLER_CUBE_SHADOW?a=rc(dd):a=md;for(let o=0;o!==s;++o)e.setTextureCube(t[o]||a,r[o])}function Kg(i,t,e){let n=this.cache,s=t.length,r=sc(e,s);He(n,r)||(i.uniform1iv(this.addr,r),ke(n,r));for(let a=0;a!==s;++a)e.setTexture2DArray(t[a]||fd,r[a])}function jg(i){switch(i){case 5126:return Dg;case 35664:return Ng;case 35665:return Ug;case 35666:return Fg;case 35674:return Og;case 35675:return Bg;case 35676:return zg;case 5124:case 35670:return Hg;case 35667:case 35671:return kg;case 35668:case 35672:return Gg;case 35669:case 35673:return Vg;case 5125:return Wg;case 36294:return Xg;case 36295:return qg;case 36296:return Yg;case 35678:case 36198:case 36298:case 36306:case 35682:return Zg;case 35679:case 36299:case 36307:return $g;case 35680:case 36300:case 36308:case 36293:return Jg;case 36289:case 36303:case 36311:case 36292:return Kg}}var Nl=class{constructor(t,e,n){this.id=t,this.addr=n,this.cache=[],this.type=e.type,this.setValue=Lg(e.type)}},Ul=class{constructor(t,e,n){this.id=t,this.addr=n,this.cache=[],this.type=e.type,this.size=e.size,this.setValue=jg(e.type)}},Fl=class{constructor(t){this.id=t,this.seq=[],this.map={}}setValue(t,e,n){let s=this.seq;for(let r=0,a=s.length;r!==a;++r){let o=s[r];o.setValue(t,e[o.id],n)}}},Ll=/(\w+)(\])?(\[|\.)?/g;function Zu(i,t){i.seq.push(t),i.map[t.id]=t}function Qg(i,t,e){let n=i.name,s=n.length;for(Ll.lastIndex=0;;){let r=Ll.exec(n),a=Ll.lastIndex,o=r[1],c=r[2]==="]",l=r[3];if(c&&(o=o|0),l===void 0||l==="["&&a+2===s){Zu(e,l===void 0?new Nl(o,i,t):new Ul(o,i,t));break}else{let d=e.map[o];d===void 0&&(d=new Fl(o),Zu(e,d)),e=d}}}var Ks=class{constructor(t,e){this.seq=[],this.map={};let n=t.getProgramParameter(e,t.ACTIVE_UNIFORMS);for(let a=0;a<n;++a){let o=t.getActiveUniform(e,a),c=t.getUniformLocation(e,o.name);Qg(o,c,this)}let s=[],r=[];for(let a of this.seq)a.type===t.SAMPLER_2D_SHADOW||a.type===t.SAMPLER_CUBE_SHADOW||a.type===t.SAMPLER_2D_ARRAY_SHADOW?s.push(a):r.push(a);s.length>0&&(this.seq=s.concat(r))}setValue(t,e,n,s){let r=this.map[e];r!==void 0&&r.setValue(t,n,s)}setOptional(t,e,n){let s=e[n];s!==void 0&&this.setValue(t,n,s)}static upload(t,e,n,s){for(let r=0,a=e.length;r!==a;++r){let o=e[r],c=n[o.id];c.needsUpdate!==!1&&o.setValue(t,c.value,s)}}static seqWithValue(t,e){let n=[];for(let s=0,r=t.length;s!==r;++s){let a=t[s];a.id in e&&n.push(a)}return n}};function $u(i,t,e){let n=i.createShader(t);return i.shaderSource(n,e),i.compileShader(n),n}var tx=37297,ex=0;function nx(i,t){let e=i.split(`
`),n=[],s=Math.max(t-6,0),r=Math.min(t+6,e.length);for(let a=s;a<r;a++){let o=a+1;n.push(`${o===t?">":" "} ${o}: ${e[a]}`)}return n.join(`
`)}var Ju=new kt;function ix(i){re._getMatrix(Ju,re.workingColorSpace,i);let t=`mat3( ${Ju.elements.map(e=>e.toFixed(4))} )`;switch(re.getTransfer(i)){case yr:return[t,"LinearTransferOETF"];case ue:return[t,"sRGBTransferOETF"];default:return zt("WebGLProgram: Unsupported color space: ",i),[t,"LinearTransferOETF"]}}function Ku(i,t,e){let n=i.getShaderParameter(t,i.COMPILE_STATUS),r=(i.getShaderInfoLog(t)||"").trim();if(n&&r==="")return"";let a=/ERROR: 0:(\d+)/.exec(r);if(a){let o=parseInt(a[1]);return e.toUpperCase()+`

`+r+`

`+nx(i.getShaderSource(t),o)}else return r}function sx(i,t){let e=ix(t);return[`vec4 ${i}( vec4 value ) {`,`	return ${e[1]}( vec4( ${e[0]} * value.rgb, value.a ) );`,"}"].join(`
`)}var rx={[ol]:"Linear",[cl]:"Reinhard",[ll]:"Cineon",[Hr]:"ACESFilmic",[ul]:"AgX",[dl]:"Neutral",[hl]:"Custom"};function ax(i,t){let e=rx[t];return e===void 0?(zt("WebGLProgram: Unsupported toneMapping:",t),"vec3 "+i+"( vec3 color ) { return LinearToneMapping( color ); }"):"vec3 "+i+"( vec3 color ) { return "+e+"ToneMapping( color ); }"}var ec=new k;function ox(){re.getLuminanceCoefficients(ec);let i=ec.x.toFixed(4),t=ec.y.toFixed(4),e=ec.z.toFixed(4);return["float luminance( const in vec3 rgb ) {",`	const vec3 weights = vec3( ${i}, ${t}, ${e} );`,"	return dot( weights, rgb );","}"].join(`
`)}function cx(i){return[i.extensionClipCullDistance?"#extension GL_ANGLE_clip_cull_distance : require":"",i.extensionMultiDraw?"#extension GL_ANGLE_multi_draw : require":""].filter($r).join(`
`)}function lx(i){let t=[];for(let e in i){let n=i[e];n!==!1&&t.push("#define "+e+" "+n)}return t.join(`
`)}function hx(i,t){let e={},n=i.getProgramParameter(t,i.ACTIVE_ATTRIBUTES);for(let s=0;s<n;s++){let r=i.getActiveAttrib(t,s),a=r.name,o=1;r.type===i.FLOAT_MAT2&&(o=2),r.type===i.FLOAT_MAT3&&(o=3),r.type===i.FLOAT_MAT4&&(o=4),e[a]={type:r.type,location:i.getAttribLocation(t,a),locationSize:o}}return e}function $r(i){return i!==""}function ju(i,t){let e=t.numSpotLightShadows+t.numSpotLightMaps-t.numSpotLightShadowsWithMaps;return i.replace(/NUM_SUN_LIGHTS/g,t.numSunLights).replace(/NUM_DIR_LIGHTS/g,t.numDirLights).replace(/NUM_SPOT_LIGHTS/g,t.numSpotLights).replace(/NUM_SPOT_LIGHT_MAPS/g,t.numSpotLightMaps).replace(/NUM_SPOT_LIGHT_COORDS/g,e).replace(/NUM_RECT_AREA_LIGHTS/g,t.numRectAreaLights).replace(/NUM_POINT_LIGHTS/g,t.numPointLights).replace(/NUM_HEMI_LIGHTS/g,t.numHemiLights).replace(/NUM_SUN_LIGHT_SHADOWS/g,t.numSunLightShadows).replace(/NUM_DIR_LIGHT_SHADOWS/g,t.numDirLightShadows).replace(/NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS/g,t.numSpotLightShadowsWithMaps).replace(/NUM_SPOT_LIGHT_SHADOWS/g,t.numSpotLightShadows).replace(/NUM_POINT_LIGHT_SHADOWS/g,t.numPointLightShadows).replace(/NUM_LIGHT_PROBE_GRIDS/g,t.numLightProbeGrids)}function Qu(i,t){return i.replace(/NUM_CLIPPING_PLANES/g,t.numClippingPlanes).replace(/UNION_CLIPPING_PLANES/g,t.numClippingPlanes-t.numClipIntersection)}var ux=/^[ \t]*#include +<([\w\d./]+)>/gm;function Ol(i){return i.replace(ux,dx)}function dx(i,t){let e=Qt[t];if(e===void 0)throw new Error("THREE.WebGLProgram: Can not resolve #include <"+t+">");return Ol(e)}var fx=/#pragma unroll_loop_start\s+for\s*\(\s*int\s+i\s*=\s*(\d+)\s*;\s*i\s*<\s*(\d+)\s*;\s*i\s*\+\+\s*\)\s*{([\s\S]+?)}\s+#pragma unroll_loop_end/g;function td(i){return i.replace(fx,px)}function px(i,t,e,n){let s="";for(let r=parseInt(t);r<parseInt(e);r++)s+=n.replace(/\[\s*i\s*\]/g,"[ "+r+" ]").replace(/UNROLLED_LOOP_INDEX/g,r);return s}function ed(i){let t=`precision ${i.precision} float;
	precision ${i.precision} int;
	precision ${i.precision} sampler2D;
	precision ${i.precision} samplerCube;
	precision ${i.precision} sampler3D;
	precision ${i.precision} sampler2DArray;
	precision ${i.precision} sampler2DShadow;
	precision ${i.precision} samplerCubeShadow;
	precision ${i.precision} sampler2DArrayShadow;
	precision ${i.precision} isampler2D;
	precision ${i.precision} isampler3D;
	precision ${i.precision} isamplerCube;
	precision ${i.precision} isampler2DArray;
	precision ${i.precision} usampler2D;
	precision ${i.precision} usampler3D;
	precision ${i.precision} usamplerCube;
	precision ${i.precision} usampler2DArray;
	`;return i.precision==="highp"?t+=`
#define HIGH_PRECISION`:i.precision==="mediump"?t+=`
#define MEDIUM_PRECISION`:i.precision==="lowp"&&(t+=`
#define LOW_PRECISION`),t}var mx={[as]:"SHADOWMAP_TYPE_PCF",[Ys]:"SHADOWMAP_TYPE_VSM"};function gx(i){return mx[i.shadowMapType]||"SHADOWMAP_TYPE_BASIC"}var xx={[Zs]:"ENVMAP_MODE_REFRACTION"};function _x(i){return i.envMap===!1?"ENVMAP_MODE_REFLECTION":xx[i.envMapMode]||"ENVMAP_MODE_REFLECTION"}var vx={[fo]:"ENVMAP_BLENDING_MULTIPLY",[_u]:"ENVMAP_BLENDING_MIX",[vu]:"ENVMAP_BLENDING_ADD"};function yx(i){return i.envMap===!1?"ENVMAP_BLENDING_NONE":vx[i.combine]||"ENVMAP_BLENDING_NONE"}function Mx(i,t,e,n){let s=i.getContext(),r=e.defines,a=e.vertexShader,o=e.fragmentShader,c=gx(e),l=e.envMapPMREM===!0?"ENVMAP_TYPE_PMREM":"ENVMAP_TYPE_CUBE",h=_x(e),d=yx(e),f=cx(e),u=lx(r),p=s.createProgram(),v,g,m=e.glslVersion?"#version "+e.glslVersion+`
`:"";e.isRawShaderMaterial?(v=["#define SHADER_TYPE "+e.shaderType,"#define SHADER_NAME "+e.shaderName,u].filter($r).join(`
`),v.length>0&&(v+=`
`),g=["#define SHADER_TYPE "+e.shaderType,"#define SHADER_NAME "+e.shaderName,u].filter($r).join(`
`),g.length>0&&(g+=`
`)):(v=[ed(e),"#define SHADER_TYPE "+e.shaderType,"#define SHADER_NAME "+e.shaderName,u,e.extensionClipCullDistance?"#define USE_CLIP_DISTANCE":"",e.batching?"#define USE_BATCHING":"",e.batchingColor?"#define USE_BATCHING_COLOR":"",e.instancing?"#define USE_INSTANCING":"",e.instancingColor?"#define USE_INSTANCING_COLOR":"",e.instancingMorph?"#define USE_INSTANCING_MORPH":"",e.useFog&&e.fog?"#define USE_FOG":"",e.useFog&&e.fogExp2?"#define FOG_EXP2":"",e.map?"#define USE_MAP":"",e.envMap?"#define USE_ENVMAP":"",e.envMap?"#define "+h:"",e.lightMap?"#define USE_LIGHTMAP":"",e.aoMap?"#define USE_AOMAP":"",e.bumpMap?"#define USE_BUMPMAP":"",e.normalMap?"#define USE_NORMALMAP":"",e.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",e.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",e.displacementMap?"#define USE_DISPLACEMENTMAP":"",e.emissiveMap?"#define USE_EMISSIVEMAP":"",e.anisotropy?"#define USE_ANISOTROPY":"",e.anisotropyMap?"#define USE_ANISOTROPYMAP":"",e.clearcoatMap?"#define USE_CLEARCOATMAP":"",e.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",e.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",e.diffuseRoughnessMap?"#define USE_DIFFUSE_ROUGHNESSMAP":"",e.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",e.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",e.specularMap?"#define USE_SPECULARMAP":"",e.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",e.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",e.roughnessMap?"#define USE_ROUGHNESSMAP":"",e.metalnessMap?"#define USE_METALNESSMAP":"",e.alphaMap?"#define USE_ALPHAMAP":"",e.alphaHash?"#define USE_ALPHAHASH":"",e.transmission?"#define USE_TRANSMISSION":"",e.transmissionMap?"#define USE_TRANSMISSIONMAP":"",e.thicknessMap?"#define USE_THICKNESSMAP":"",e.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",e.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",e.mapUv?"#define MAP_UV "+e.mapUv:"",e.alphaMapUv?"#define ALPHAMAP_UV "+e.alphaMapUv:"",e.lightMapUv?"#define LIGHTMAP_UV "+e.lightMapUv:"",e.aoMapUv?"#define AOMAP_UV "+e.aoMapUv:"",e.emissiveMapUv?"#define EMISSIVEMAP_UV "+e.emissiveMapUv:"",e.bumpMapUv?"#define BUMPMAP_UV "+e.bumpMapUv:"",e.normalMapUv?"#define NORMALMAP_UV "+e.normalMapUv:"",e.displacementMapUv?"#define DISPLACEMENTMAP_UV "+e.displacementMapUv:"",e.metalnessMapUv?"#define METALNESSMAP_UV "+e.metalnessMapUv:"",e.roughnessMapUv?"#define ROUGHNESSMAP_UV "+e.roughnessMapUv:"",e.anisotropyMapUv?"#define ANISOTROPYMAP_UV "+e.anisotropyMapUv:"",e.clearcoatMapUv?"#define CLEARCOATMAP_UV "+e.clearcoatMapUv:"",e.clearcoatNormalMapUv?"#define CLEARCOAT_NORMALMAP_UV "+e.clearcoatNormalMapUv:"",e.clearcoatRoughnessMapUv?"#define CLEARCOAT_ROUGHNESSMAP_UV "+e.clearcoatRoughnessMapUv:"",e.diffuseRoughnessMapUv?"#define DIFFUSE_ROUGHNESSMAP_UV "+e.diffuseRoughnessMapUv:"",e.iridescenceMapUv?"#define IRIDESCENCEMAP_UV "+e.iridescenceMapUv:"",e.iridescenceThicknessMapUv?"#define IRIDESCENCE_THICKNESSMAP_UV "+e.iridescenceThicknessMapUv:"",e.sheenColorMapUv?"#define SHEEN_COLORMAP_UV "+e.sheenColorMapUv:"",e.sheenRoughnessMapUv?"#define SHEEN_ROUGHNESSMAP_UV "+e.sheenRoughnessMapUv:"",e.specularMapUv?"#define SPECULARMAP_UV "+e.specularMapUv:"",e.specularColorMapUv?"#define SPECULAR_COLORMAP_UV "+e.specularColorMapUv:"",e.specularIntensityMapUv?"#define SPECULAR_INTENSITYMAP_UV "+e.specularIntensityMapUv:"",e.transmissionMapUv?"#define TRANSMISSIONMAP_UV "+e.transmissionMapUv:"",e.thicknessMapUv?"#define THICKNESSMAP_UV "+e.thicknessMapUv:"",e.vertexTangents&&e.flatShading===!1?"#define USE_TANGENT":"",e.vertexNormals?"#define HAS_NORMAL":"",e.vertexColors?"#define USE_COLOR":"",e.vertexAlphas?"#define USE_COLOR_ALPHA":"",e.vertexUv1s?"#define USE_UV1":"",e.vertexUv2s?"#define USE_UV2":"",e.vertexUv3s?"#define USE_UV3":"",e.pointsUvs?"#define USE_POINTS_UV":"",e.flatShading?"#define FLAT_SHADED":"",e.skinning?"#define USE_SKINNING":"",e.morphTargets?"#define USE_MORPHTARGETS":"",e.morphNormals&&e.flatShading===!1?"#define USE_MORPHNORMALS":"",e.morphColors?"#define USE_MORPHCOLORS":"",e.morphTargetsCount>0?"#define MORPHTARGETS_TEXTURE_STRIDE "+e.morphTextureStride:"",e.morphTargetsCount>0?"#define MORPHTARGETS_COUNT "+e.morphTargetsCount:"",e.doubleSided?"#define DOUBLE_SIDED":"",e.flipSided?"#define FLIP_SIDED":"",e.shadowMapEnabled?"#define USE_SHADOWMAP":"",e.shadowMapEnabled?"#define "+c:"",e.sizeAttenuation?"#define USE_SIZEATTENUATION":"",e.numLightProbes>0?"#define USE_LIGHT_PROBES":"",e.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",e.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 modelMatrix;","uniform mat4 modelViewMatrix;","uniform mat4 projectionMatrix;","uniform mat4 viewMatrix;","uniform mat3 normalMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;","#ifdef USE_INSTANCING","	attribute mat4 instanceMatrix;","#endif","#ifdef USE_INSTANCING_COLOR","	attribute vec3 instanceColor;","#endif","#ifdef USE_INSTANCING_MORPH","	uniform sampler2D morphTexture;","#endif","attribute vec3 position;","attribute vec3 normal;","attribute vec2 uv;","#ifdef USE_UV1","	attribute vec2 uv1;","#endif","#ifdef USE_UV2","	attribute vec2 uv2;","#endif","#ifdef USE_UV3","	attribute vec2 uv3;","#endif","#ifdef USE_TANGENT","	attribute vec4 tangent;","#endif","#if defined( USE_COLOR_ALPHA )","	attribute vec4 color;","#elif defined( USE_COLOR )","	attribute vec3 color;","#endif","#ifdef USE_SKINNING","	attribute vec4 skinIndex;","	attribute vec4 skinWeight;","#endif",`
`].filter($r).join(`
`),g=[ed(e),"#define SHADER_TYPE "+e.shaderType,"#define SHADER_NAME "+e.shaderName,u,e.useFog&&e.fog?"#define USE_FOG":"",e.useFog&&e.fogExp2?"#define FOG_EXP2":"",e.alphaToCoverage?"#define ALPHA_TO_COVERAGE":"",e.map?"#define USE_MAP":"",e.matcap?"#define USE_MATCAP":"",e.envMap?"#define USE_ENVMAP":"",e.envMap?"#define "+l:"",e.envMap?"#define "+h:"",e.envMap?"#define "+d:"",e.envMapPMREM?"#define ENVMAP_MAX_LOD "+e.envMapMaxLod+".0":"",e.envMapPMREM?"#define ENVMAP_SIZE "+e.envMapSize+".0":"",e.lightMap?"#define USE_LIGHTMAP":"",e.aoMap?"#define USE_AOMAP":"",e.bumpMap?"#define USE_BUMPMAP":"",e.normalMap?"#define USE_NORMALMAP":"",e.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",e.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",e.packedNormalMap?"#define USE_PACKED_NORMALMAP":"",e.emissiveMap?"#define USE_EMISSIVEMAP":"",e.anisotropy?"#define USE_ANISOTROPY":"",e.anisotropyMap?"#define USE_ANISOTROPYMAP":"",e.clearcoat?"#define USE_CLEARCOAT":"",e.clearcoatMap?"#define USE_CLEARCOATMAP":"",e.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",e.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",e.diffuseRoughness?"#define USE_DIFFUSE_ROUGHNESS":"",e.diffuseRoughnessMap?"#define USE_DIFFUSE_ROUGHNESSMAP":"",e.dispersion?"#define USE_DISPERSION":"",e.retroreflection?"#define USE_RETROREFLECTION":"",e.iridescence?"#define USE_IRIDESCENCE":"",e.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",e.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",e.specularMap?"#define USE_SPECULARMAP":"",e.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",e.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",e.roughnessMap?"#define USE_ROUGHNESSMAP":"",e.metalnessMap?"#define USE_METALNESSMAP":"",e.alphaMap?"#define USE_ALPHAMAP":"",e.alphaTest?"#define USE_ALPHATEST":"",e.alphaHash?"#define USE_ALPHAHASH":"",e.sheen?"#define USE_SHEEN":"",e.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",e.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",e.transmission?"#define USE_TRANSMISSION":"",e.transmissionMap?"#define USE_TRANSMISSIONMAP":"",e.thicknessMap?"#define USE_THICKNESSMAP":"",e.vertexTangents&&e.flatShading===!1?"#define USE_TANGENT":"",e.vertexColors||e.instancingColor?"#define USE_COLOR":"",e.vertexAlphas||e.batchingColor?"#define USE_COLOR_ALPHA":"",e.vertexUv1s?"#define USE_UV1":"",e.vertexUv2s?"#define USE_UV2":"",e.vertexUv3s?"#define USE_UV3":"",e.pointsUvs?"#define USE_POINTS_UV":"",e.gradientMap?"#define USE_GRADIENTMAP":"",e.flatShading?"#define FLAT_SHADED":"",e.doubleSided?"#define DOUBLE_SIDED":"",e.flipSided?"#define FLIP_SIDED":"",e.shadowMapEnabled?"#define USE_SHADOWMAP":"",e.shadowMapEnabled?"#define "+c:"",e.premultipliedAlpha?"#define PREMULTIPLIED_ALPHA":"",e.numLightProbes>0?"#define USE_LIGHT_PROBES":"",e.decodeVideoTexture?"#define DECODE_VIDEO_TEXTURE":"",e.decodeVideoTextureEmissive?"#define DECODE_VIDEO_TEXTURE_EMISSIVE":"",e.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",e.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 viewMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;",e.toneMapping!==oi?"#define TONE_MAPPING":"",e.toneMapping!==oi?Qt.tonemapping_pars_fragment:"",e.toneMapping!==oi?ax("toneMapping",e.toneMapping):"",e.dithering?"#define DITHERING":"",e.opaque?"#define OPAQUE":"",Qt.colorspace_pars_fragment,sx("linearToOutputTexel",e.outputColorSpace),ox(),e.useDepthPacking?"#define DEPTH_PACKING "+e.depthPacking:"",`
`].filter($r).join(`
`)),a=Ol(a),a=ju(a,e),a=Qu(a,e),o=Ol(o),o=ju(o,e),o=Qu(o,e),a=td(a),o=td(o),e.isRawShaderMaterial!==!0&&(m=`#version 300 es
`,v=[f,"#define attribute in","#define varying out","#define texture2D texture"].join(`
`)+`
`+v,g=["#define varying in",e.glslVersion===El?"":"layout(location = 0) out highp vec4 pc_fragColor;",e.glslVersion===El?"":"#define gl_FragColor pc_fragColor","#define gl_FragDepthEXT gl_FragDepth","#define texture2D texture","#define textureCube texture","#define texture2DProj textureProj","#define texture2DLodEXT textureLod","#define texture2DProjLodEXT textureProjLod","#define textureCubeLodEXT textureLod","#define texture2DGradEXT textureGrad","#define texture2DProjGradEXT textureProjGrad","#define textureCubeGradEXT textureGrad"].join(`
`)+`
`+g);let _=m+v+a,E=m+g+o,M=$u(s,s.VERTEX_SHADER,_),w=$u(s,s.FRAGMENT_SHADER,E);s.attachShader(p,M),s.attachShader(p,w),e.index0AttributeName!==void 0?s.bindAttribLocation(p,0,e.index0AttributeName):e.hasPositionAttribute===!0&&s.bindAttribLocation(p,0,"position"),s.linkProgram(p);function S(T){if(i.debug.checkShaderErrors){let R=s.getProgramInfoLog(p)||"",L=s.getShaderInfoLog(M)||"",F=s.getShaderInfoLog(w)||"",I=R.trim(),B=L.trim(),q=F.trim(),X=!0,Z=!0;if(s.getProgramParameter(p,s.LINK_STATUS)===!1)if(X=!1,typeof i.debug.onShaderError=="function")i.debug.onShaderError(s,p,M,w);else{let D=Ku(s,M,"vertex"),O=Ku(s,w,"fragment");Wt("WebGLProgram: Shader Error "+s.getError()+" - VALIDATE_STATUS "+s.getProgramParameter(p,s.VALIDATE_STATUS)+`

Material Name: `+T.name+`
Material Type: `+T.type+`

Program Info Log: `+I+`
`+D+`
`+O)}else I!==""?zt("WebGLProgram: Program Info Log:",I):(B===""||q==="")&&(Z=!1);Z&&(T.diagnostics={runnable:X,programLog:I,vertexShader:{log:B,prefix:v},fragmentShader:{log:q,prefix:g}})}s.deleteShader(M),s.deleteShader(w),x=new Ks(s,p),y=hx(s,p)}let x;this.getUniforms=function(){return x===void 0&&S(this),x};let y;this.getAttributes=function(){return y===void 0&&S(this),y};let b=e.rendererExtensionParallelShaderCompile===!1;return this.isReady=function(){return b===!1&&(b=s.getProgramParameter(p,tx)),b},this.destroy=function(){n.releaseStatesOfProgram(this),s.deleteProgram(p),this.program=void 0},this.type=e.shaderType,this.name=e.shaderName,this.id=ex++,this.cacheKey=t,this.usedTimes=1,this.program=p,this.vertexShader=M,this.fragmentShader=w,this}var Sx=0,Bl=class{constructor(){this.shaderCache=new Map,this.materialCache=new Map}update(t,e,n){let s=this._getShaderCacheForMaterial(t);return s.has(e)===!1&&(s.add(e),e.usedTimes++),s.has(n)===!1&&(s.add(n),n.usedTimes++),this}remove(t){let e=this.materialCache.get(t);for(let n of e)n.usedTimes--,n.usedTimes===0&&this.shaderCache.delete(n.code);return this.materialCache.delete(t),this}getVertexShaderStage(t){return this._getShaderStage(t.vertexShader)}getFragmentShaderStage(t){return this._getShaderStage(t.fragmentShader)}dispose(){this.shaderCache.clear(),this.materialCache.clear()}_getShaderCacheForMaterial(t){let e=this.materialCache,n=e.get(t);return n===void 0&&(n=new Set,e.set(t,n)),n}_getShaderStage(t){let e=this.shaderCache,n=e.get(t);return n===void 0&&(n=new zl(t),e.set(t,n)),n}},zl=class{constructor(t){this.id=Sx++,this.code=t,this.usedTimes=0}};function Ex(i){return i===Xi||i===qr||i===Yr}function wx(i,t,e,n,s,r){let a=new Hs,o=new Bl,c=new Set,l=[],h=new Map,d=n.logarithmicDepthBuffer,f={MeshDepthMaterial:"depth",MeshDistanceMaterial:"distance",MeshNormalMaterial:"normal",MeshBasicMaterial:"basic",MeshLambertMaterial:"lambert",MeshPhongMaterial:"phong",MeshToonMaterial:"toon",MeshStandardMaterial:"physical",MeshPhysicalMaterial:"physical",MeshMatcapMaterial:"matcap",LineBasicMaterial:"basic",LineDashedMaterial:"dashed",PointsMaterial:"points",ShadowMaterial:"shadow",SpriteMaterial:"sprite"};function u(x){return c.add(x),x===0?"uv":`uv${x}`}function p(x,y,b,T,R,L){let F=T.fog,I=R.geometry,B=x.isMeshStandardMaterial||x.isMeshLambertMaterial||x.isMeshPhongMaterial?T.environment:null,q=x.isMeshStandardMaterial||x.isMeshLambertMaterial&&!x.envMap||x.isMeshPhongMaterial&&!x.envMap,X=t.get(x.envMap||B,q),Z=f[x.type],D=n.precision;x.precision!==null&&(D=n.getMaxPrecision(x.precision),D!==x.precision&&zt("WebGLProgram.getParameters:",x.precision,"not supported, using",D,"instead."));let O=I.morphAttributes.position||I.morphAttributes.normal||I.morphAttributes.color,U=O!==void 0?O.length:0,$=0;I.morphAttributes.position!==void 0&&($=1),I.morphAttributes.normal!==void 0&&($=2),I.morphAttributes.color!==void 0&&($=3);let H,P,V,Q;if(Z){let bt=hi[Z];H=bt.vertexShader,P=bt.fragmentShader}else{H=x.vertexShader,P=x.fragmentShader;let bt=o.getVertexShaderStage(x),de=o.getFragmentShaderStage(x);o.update(x,bt,de),V=bt.id,Q=de.id}let lt=i.getRenderTarget(),et=i.state.buffers.depth.getReversed(),wt=R.isInstancedMesh===!0,Ot=R.isBatchedMesh===!0,Ct=!!x.map,Xt=!!x.matcap,ee=!!X,Ht=ee&&X.isPMREMTexture===!0,Ce=!!x.aoMap,fe=!!x.lightMap,Je=!!x.bumpMap&&x.wireframe===!1,xe=!!x.normalMap,mn=!!x.displacementMap,Ie=!!x.emissiveMap,An=!!x.metalnessMap,Rn=!!x.roughnessMap,Cn=x.anisotropy>0,Y=x.clearcoat>0,Pn=x.diffuseRoughness>0,Se=x.dispersion>0,Ee=x.retroreflectivity>0,St=x.iridescence>0,Fe=x.sheen>0,Gt=x.transmission>0,Yt=Cn&&!!x.anisotropyMap,N=Y&&!!x.clearcoatMap,A=Y&&!!x.clearcoatNormalMap,K=Y&&!!x.clearcoatRoughnessMap,ht=Pn&&!!x.diffuseRoughnessMap,ct=St&&!!x.iridescenceMap,ft=St&&!!x.iridescenceThicknessMap,vt=Fe&&!!x.sheenColorMap,st=Fe&&!!x.sheenRoughnessMap,at=!!x.specularMap,mt=!!x.specularColorMap,G=!!x.specularIntensityMap,ot=Gt&&!!x.transmissionMap,it=Gt&&!!x.thicknessMap,gt=!!x.gradientMap,dt=!!x.alphaMap,pt=x.alphaTest>0,Nt=!!x.alphaHash,jt=!!x.extensions,ut=oi;x.toneMapped&&(lt===null||lt.isXRRenderTarget===!0)&&(ut=i.toneMapping);let Bt=Ht?X.isCompressedCubeTexture?X.image[0].mipmaps:X.mipmaps:null,Jt={shaderID:Z,shaderType:x.type,shaderName:x.name,vertexShader:H,fragmentShader:P,defines:x.defines,customVertexShaderID:V,customFragmentShaderID:Q,isRawShaderMaterial:x.isRawShaderMaterial===!0,glslVersion:x.glslVersion,precision:D,batching:Ot,batchingColor:Ot&&R._colorsTexture!==null,instancing:wt,instancingColor:wt&&R.instanceColor!==null,instancingMorph:wt&&R.morphTexture!==null,outputColorSpace:lt===null?i.outputColorSpace:lt.isXRRenderTarget===!0?lt.texture.colorSpace:re.workingColorSpace,alphaToCoverage:!!x.alphaToCoverage,map:Ct,matcap:Xt,envMap:ee,envMapMode:ee&&X.mapping,envMapPMREM:Ht,envMapMaxLod:Ht?Bt.length-1:null,envMapSize:Ht?Bt[0].width:null,aoMap:Ce,lightMap:fe,bumpMap:Je,normalMap:xe,displacementMap:mn,emissiveMap:Ie,normalMapObjectSpace:xe&&x.normalMapType===Su,normalMapTangentSpace:xe&&x.normalMapType===Qo,packedNormalMap:xe&&x.normalMapType===Qo&&Ex(x.normalMap.format),metalnessMap:An,roughnessMap:Rn,anisotropy:Cn,anisotropyMap:Yt,clearcoat:Y,clearcoatMap:N,clearcoatNormalMap:A,clearcoatRoughnessMap:K,diffuseRoughness:Pn,diffuseRoughnessMap:ht,dispersion:Se,retroreflection:Ee,iridescence:St,iridescenceMap:ct,iridescenceThicknessMap:ft,sheen:Fe,sheenColorMap:vt,sheenRoughnessMap:st,specularMap:at,specularColorMap:mt,specularIntensityMap:G,transmission:Gt,transmissionMap:ot,thicknessMap:it,gradientMap:gt,opaque:x.transparent===!1&&x.blending===Un&&x.alphaToCoverage===!1,alphaMap:dt,alphaTest:pt,alphaHash:Nt,combine:x.combine,mapUv:Ct&&u(x.map.channel),aoMapUv:Ce&&u(x.aoMap.channel),lightMapUv:fe&&u(x.lightMap.channel),bumpMapUv:Je&&u(x.bumpMap.channel),normalMapUv:xe&&u(x.normalMap.channel),displacementMapUv:mn&&u(x.displacementMap.channel),emissiveMapUv:Ie&&u(x.emissiveMap.channel),metalnessMapUv:An&&u(x.metalnessMap.channel),roughnessMapUv:Rn&&u(x.roughnessMap.channel),anisotropyMapUv:Yt&&u(x.anisotropyMap.channel),clearcoatMapUv:N&&u(x.clearcoatMap.channel),clearcoatNormalMapUv:A&&u(x.clearcoatNormalMap.channel),clearcoatRoughnessMapUv:K&&u(x.clearcoatRoughnessMap.channel),diffuseRoughnessMapUv:ht&&u(x.diffuseRoughnessMap.channel),iridescenceMapUv:ct&&u(x.iridescenceMap.channel),iridescenceThicknessMapUv:ft&&u(x.iridescenceThicknessMap.channel),sheenColorMapUv:vt&&u(x.sheenColorMap.channel),sheenRoughnessMapUv:st&&u(x.sheenRoughnessMap.channel),specularMapUv:at&&u(x.specularMap.channel),specularColorMapUv:mt&&u(x.specularColorMap.channel),specularIntensityMapUv:G&&u(x.specularIntensityMap.channel),transmissionMapUv:ot&&u(x.transmissionMap.channel),thicknessMapUv:it&&u(x.thicknessMap.channel),alphaMapUv:dt&&u(x.alphaMap.channel),vertexTangents:!!I.attributes.tangent&&(xe||Cn),vertexNormals:!!I.attributes.normal,vertexColors:x.vertexColors,vertexAlphas:x.vertexColors===!0&&!!I.attributes.color&&I.attributes.color.itemSize===4,pointsUvs:R.isPoints===!0&&!!I.attributes.uv&&(Ct||dt),fog:!!F,useFog:x.fog===!0,fogExp2:!!F&&F.isFogExp2,flatShading:x.wireframe===!1&&(x.flatShading===!0||I.attributes.normal===void 0&&xe===!1&&(x.isMeshLambertMaterial||x.isMeshPhongMaterial||x.isMeshStandardMaterial||x.isMeshPhysicalMaterial)),sizeAttenuation:x.sizeAttenuation===!0,logarithmicDepthBuffer:d,reversedDepthBuffer:et,skinning:R.isSkinnedMesh===!0,hasPositionAttribute:I.attributes.position!==void 0,morphTargets:I.morphAttributes.position!==void 0,morphNormals:I.morphAttributes.normal!==void 0,morphColors:I.morphAttributes.color!==void 0,morphTargetsCount:U,morphTextureStride:$,numSunLights:y.sun.length,numDirLights:y.directional.length,numPointLights:y.point.length,numSpotLights:y.spot.length,numSpotLightMaps:y.spotLightMap.length,numRectAreaLights:y.rectArea.length,numHemiLights:y.hemi.length,numSunLightShadows:y.sunShadowMap.length,numDirLightShadows:y.directionalShadowMap.length,numPointLightShadows:y.pointShadowMap.length,numSpotLightShadows:y.spotShadowMap.length,numSpotLightShadowsWithMaps:y.numSpotLightShadowsWithMaps,numLightProbes:y.numLightProbes,numLightProbeGrids:L.filter(bt=>bt.texture!==null).length,numClippingPlanes:r.numPlanes,numClipIntersection:r.numIntersection,dithering:x.dithering,shadowMapEnabled:i.shadowMap.enabled&&b.length>0,shadowMapType:i.shadowMap.type,toneMapping:ut,decodeVideoTexture:Ct&&x.map.isVideoTexture===!0&&re.getTransfer(x.map.colorSpace)===ue,decodeVideoTextureEmissive:Ie&&x.emissiveMap.isVideoTexture===!0&&re.getTransfer(x.emissiveMap.colorSpace)===ue,premultipliedAlpha:x.premultipliedAlpha,doubleSided:x.side===ze,flipSided:x.side===$e,useDepthPacking:x.depthPacking>=0,depthPacking:x.depthPacking||0,index0AttributeName:x.index0AttributeName,extensionClipCullDistance:jt&&x.extensions.clipCullDistance===!0&&e.has("WEBGL_clip_cull_distance"),extensionMultiDraw:(jt&&x.extensions.multiDraw===!0||Ot)&&e.has("WEBGL_multi_draw"),rendererExtensionParallelShaderCompile:e.has("KHR_parallel_shader_compile"),customProgramCacheKey:x.customProgramCacheKey()};return Jt.vertexUv1s=c.has(1),Jt.vertexUv2s=c.has(2),Jt.vertexUv3s=c.has(3),c.clear(),Jt}function v(x){let y=[];if(x.shaderID?y.push(x.shaderID):(y.push(x.customVertexShaderID),y.push(x.customFragmentShaderID)),x.defines!==void 0)for(let b in x.defines)y.push(b),y.push(x.defines[b]);return x.isRawShaderMaterial===!1&&(g(y,x),m(y,x),y.push(i.outputColorSpace)),y.push(x.customProgramCacheKey),y.join()}function g(x,y){x.push(y.precision),x.push(y.outputColorSpace),x.push(y.envMapMode),x.push(y.envMapPMREM),x.push(y.envMapMaxLod),x.push(y.envMapSize),x.push(y.mapUv),x.push(y.alphaMapUv),x.push(y.lightMapUv),x.push(y.aoMapUv),x.push(y.bumpMapUv),x.push(y.normalMapUv),x.push(y.displacementMapUv),x.push(y.emissiveMapUv),x.push(y.metalnessMapUv),x.push(y.roughnessMapUv),x.push(y.anisotropyMapUv),x.push(y.clearcoatMapUv),x.push(y.clearcoatNormalMapUv),x.push(y.clearcoatRoughnessMapUv),x.push(y.diffuseRoughnessMapUv),x.push(y.iridescenceMapUv),x.push(y.iridescenceThicknessMapUv),x.push(y.sheenColorMapUv),x.push(y.sheenRoughnessMapUv),x.push(y.specularMapUv),x.push(y.specularColorMapUv),x.push(y.specularIntensityMapUv),x.push(y.transmissionMapUv),x.push(y.thicknessMapUv),x.push(y.combine),x.push(y.fogExp2),x.push(y.sizeAttenuation),x.push(y.morphTargetsCount),x.push(y.numSunLights),x.push(y.numDirLights),x.push(y.numPointLights),x.push(y.numSpotLights),x.push(y.numSpotLightMaps),x.push(y.numHemiLights),x.push(y.numRectAreaLights),x.push(y.numSunLightShadows),x.push(y.numDirLightShadows),x.push(y.numPointLightShadows),x.push(y.numSpotLightShadows),x.push(y.numSpotLightShadowsWithMaps),x.push(y.numLightProbes),x.push(y.numLightProbeGrids),x.push(y.shadowMapType),x.push(y.toneMapping),x.push(y.numClippingPlanes),x.push(y.numClipIntersection),x.push(y.depthPacking)}function m(x,y){a.disableAll(),y.instancing&&a.enable(0),y.instancingColor&&a.enable(1),y.instancingMorph&&a.enable(2),y.matcap&&a.enable(3),y.envMap&&a.enable(4),y.normalMapObjectSpace&&a.enable(5),y.normalMapTangentSpace&&a.enable(6),y.clearcoat&&a.enable(7),y.iridescence&&a.enable(8),y.alphaTest&&a.enable(9),y.vertexColors&&a.enable(10),y.vertexAlphas&&a.enable(11),y.vertexUv1s&&a.enable(12),y.vertexUv2s&&a.enable(13),y.vertexUv3s&&a.enable(14),y.vertexTangents&&a.enable(15),y.anisotropy&&a.enable(16),y.alphaHash&&a.enable(17),y.batching&&a.enable(18),y.dispersion&&a.enable(19),y.retroreflection&&a.enable(24),y.diffuseRoughness&&a.enable(25),y.batchingColor&&a.enable(20),y.gradientMap&&a.enable(21),y.packedNormalMap&&a.enable(22),y.vertexNormals&&a.enable(23),x.push(a.mask),a.disableAll(),y.fog&&a.enable(0),y.useFog&&a.enable(1),y.flatShading&&a.enable(2),y.logarithmicDepthBuffer&&a.enable(3),y.reversedDepthBuffer&&a.enable(4),y.skinning&&a.enable(5),y.morphTargets&&a.enable(6),y.morphNormals&&a.enable(7),y.morphColors&&a.enable(8),y.premultipliedAlpha&&a.enable(9),y.shadowMapEnabled&&a.enable(10),y.doubleSided&&a.enable(11),y.flipSided&&a.enable(12),y.useDepthPacking&&a.enable(13),y.dithering&&a.enable(14),y.transmission&&a.enable(15),y.sheen&&a.enable(16),y.opaque&&a.enable(17),y.pointsUvs&&a.enable(18),y.decodeVideoTexture&&a.enable(19),y.decodeVideoTextureEmissive&&a.enable(20),y.alphaToCoverage&&a.enable(21),y.numLightProbeGrids>0&&a.enable(22),y.hasPositionAttribute&&a.enable(23),x.push(a.mask)}function _(x){let y=f[x.type],b;if(y){let T=hi[y];b=ci.clone(T.uniforms)}else b=x.uniforms;return b}function E(x,y){let b=h.get(y);return b!==void 0?++b.usedTimes:(b=new Mx(i,y,x,s),l.push(b),h.set(y,b)),b}function M(x){if(--x.usedTimes===0){let y=l.indexOf(x);l[y]=l[l.length-1],l.pop(),h.delete(x.cacheKey),x.destroy()}}function w(x){o.remove(x)}function S(){o.dispose()}return{getParameters:p,getProgramCacheKey:v,getUniforms:_,acquireProgram:E,releaseProgram:M,releaseShaderCache:w,programs:l,dispose:S}}function bx(){let i=new WeakMap;function t(a){return i.has(a)}function e(a){let o=i.get(a);return o===void 0&&(o={},i.set(a,o)),o}function n(a){i.delete(a)}function s(a,o,c){i.get(a)[o]=c}function r(){i=new WeakMap}return{has:t,get:e,remove:n,update:s,dispose:r}}function Tx(i,t){return i.groupOrder!==t.groupOrder?i.groupOrder-t.groupOrder:i.renderOrder!==t.renderOrder?i.renderOrder-t.renderOrder:i.material.id!==t.material.id?i.material.id-t.material.id:i.materialVariant!==t.materialVariant?i.materialVariant-t.materialVariant:i.z!==t.z?i.z-t.z:i.id-t.id}function nd(i,t){return i.groupOrder!==t.groupOrder?i.groupOrder-t.groupOrder:i.renderOrder!==t.renderOrder?i.renderOrder-t.renderOrder:i.z!==t.z?t.z-i.z:i.id-t.id}function id(){let i=[],t=0,e=[],n=[],s=[];function r(){t=0,e.length=0,n.length=0,s.length=0}function a(f){let u=0;return f.isInstancedMesh&&(u+=2),f.isSkinnedMesh&&(u+=1),u}function o(f,u,p,v,g,m){let _=i[t];return _===void 0?(_={id:f.id,object:f,geometry:u,material:p,materialVariant:a(f),groupOrder:v,renderOrder:f.renderOrder,z:g,group:m},i[t]=_):(_.id=f.id,_.object=f,_.geometry=u,_.material=p,_.materialVariant=a(f),_.groupOrder=v,_.renderOrder=f.renderOrder,_.z=g,_.group=m),t++,_}function c(f,u,p,v,g,m,_){_.reversedDepth===!0&&(g=-g);let E=o(f,u,p,v,g,m);p.transmission>0?n.push(E):p.transparent===!0?s.push(E):e.push(E)}function l(f,u,p,v,g,m){let _=o(f,u,p,v,g,m);p.transmission>0?n.unshift(_):p.transparent===!0?s.unshift(_):e.unshift(_)}function h(f,u){e.length>1&&e.sort(f||Tx),n.length>1&&n.sort(u||nd),s.length>1&&s.sort(u||nd)}function d(){for(let f=t,u=i.length;f<u;f++){let p=i[f];if(p.id===null)break;p.id=null,p.object=null,p.geometry=null,p.material=null,p.group=null}}return{opaque:e,transmissive:n,transparent:s,init:r,push:c,unshift:l,finish:d,sort:h}}function Ax(){let i=new WeakMap;function t(n,s){let r=i.get(n),a;return r===void 0?(a=new id,i.set(n,[a])):s>=r.length?(a=new id,r.push(a)):a=r[s],a}function e(){i=new WeakMap}return{get:t,dispose:e}}function Rx(){let i={};return{get:function(t){if(i[t.id]!==void 0)return i[t.id];let e;switch(t.type){case"SunLight":case"DirectionalLight":e={direction:new k,color:new Lt};break;case"SpotLight":e={position:new k,direction:new k,color:new Lt,distance:0,coneCos:0,penumbraCos:0,decay:0};break;case"PointLight":e={position:new k,color:new Lt,distance:0,decay:0};break;case"HemisphereLight":e={direction:new k,skyColor:new Lt,groundColor:new Lt};break;case"RectAreaLight":e={color:new Lt,position:new k,halfWidth:new k,halfHeight:new k};break}return i[t.id]=e,e}}}function Cx(){let i={};return{get:function(t){if(i[t.id]!==void 0)return i[t.id];let e;switch(t.type){case"SunLight":case"DirectionalLight":e={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Ut};break;case"SpotLight":e={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Ut};break;case"PointLight":e={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Ut,shadowCameraNear:1,shadowCameraFar:1e3};break}return i[t.id]=e,e}}}var Px=0;function Ix(i,t){return(t.castShadow?2:0)-(i.castShadow?2:0)+(t.map?1:0)-(i.map?1:0)}function Lx(i){let t=new Rx,e=Cx(),n={version:0,hash:{sunLength:-1,directionalLength:-1,pointLength:-1,spotLength:-1,rectAreaLength:-1,hemiLength:-1,numSunShadows:-1,numDirectionalShadows:-1,numPointShadows:-1,numSpotShadows:-1,numSpotMaps:-1,numLightProbes:-1},ambient:[0,0,0],probe:[],sun:[],sunShadow:[],sunShadowMap:[],sunShadowMatrix:[],sunShadowCascade:[],directional:[],directionalShadow:[],directionalShadowMap:[],directionalShadowMatrix:[],spot:[],spotLightMap:[],spotShadow:[],spotShadowMap:[],spotLightMatrix:[],rectArea:[],rectAreaLTC1:null,rectAreaLTC2:null,point:[],pointShadow:[],pointShadowMap:[],pointShadowMatrix:[],hemi:[],numSpotLightShadowsWithMaps:0,numLightProbes:0};for(let l=0;l<9;l++)n.probe.push(new k);let s=new k,r=new Vt,a=new Vt;function o(l){let h=0,d=0,f=0;for(let L=0;L<9;L++)n.probe[L].set(0,0,0);let u=0,p=0,v=0,g=0,m=0,_=0,E=0,M=0,w=0,S=0,x=0,y=0,b=0,T=0;l.sort(Ix);for(let L=0,F=l.length;L<F;L++){let I=l[L],B=I.color,q=I.intensity,X=I.distance,Z=null;if(I.shadow&&I.shadow.map&&(I.shadow.map.texture.format===Xi?Z=I.shadow.map.texture:Z=I.shadow.map.depthTexture||I.shadow.map.texture),I.isAmbientLight)h+=B.r*q,d+=B.g*q,f+=B.b*q;else if(I.isLightProbe){for(let D=0;D<9;D++)n.probe[D].addScaledVector(I.sh.coefficients[D],q);T++}else if(I.isSunLight){let D=t.get(I);if(D.color.copy(I.color).multiplyScalar(I.intensity),I.castShadow){let O=I.shadow,U=e.get(I);U.shadowIntensity=O.intensity,U.shadowBias=O.bias,U.shadowNormalBias=O.normalBias,U.shadowRadius=O.radius,U.shadowMapSize.copy(O.mapSize).multiply(O.getFrameExtents()),n.sunShadow[p]=U,n.sunShadowMap[p]=Z;let $=O.getViewportCount();for(let H=0;H<$;H++)n.sunShadowMatrix[v+H]=O.getMatrix(H),n.sunShadowCascade[v+H]=O._cascadeData[H];v+=$,p++}n.sun[u]=D,u++}else if(I.isDirectionalLight){let D=t.get(I);if(D.color.copy(I.color).multiplyScalar(I.intensity),I.castShadow){let O=I.shadow,U=e.get(I);U.shadowIntensity=O.intensity,U.shadowBias=O.bias,U.shadowNormalBias=O.normalBias,U.shadowRadius=O.radius,U.shadowMapSize=O.mapSize,n.directionalShadow[g]=U,n.directionalShadowMap[g]=Z,n.directionalShadowMatrix[g]=I.shadow.matrix,w++}n.directional[g]=D,g++}else if(I.isSpotLight){let D=t.get(I);D.position.setFromMatrixPosition(I.matrixWorld),D.color.copy(B).multiplyScalar(q),D.distance=X,D.coneCos=Math.cos(I.angle),D.penumbraCos=Math.cos(I.angle*(1-I.penumbra)),D.decay=I.decay,n.spot[_]=D;let O=I.shadow;if(I.map&&(n.spotLightMap[y]=I.map,y++,O.updateMatrices(I),I.castShadow&&b++),n.spotLightMatrix[_]=O.matrix,I.castShadow){let U=e.get(I);U.shadowIntensity=O.intensity,U.shadowBias=O.bias,U.shadowNormalBias=O.normalBias,U.shadowRadius=O.radius,U.shadowMapSize=O.mapSize,n.spotShadow[_]=U,n.spotShadowMap[_]=Z,x++}_++}else if(I.isRectAreaLight){let D=t.get(I);D.color.copy(B).multiplyScalar(q),D.halfWidth.set(I.width*.5,0,0),D.halfHeight.set(0,I.height*.5,0),n.rectArea[E]=D,E++}else if(I.isPointLight){let D=t.get(I);if(D.color.copy(I.color).multiplyScalar(I.intensity),D.distance=I.distance,D.decay=I.decay,I.castShadow){let O=I.shadow,U=e.get(I);U.shadowIntensity=O.intensity,U.shadowBias=O.bias,U.shadowNormalBias=O.normalBias,U.shadowRadius=O.radius,U.shadowMapSize=O.mapSize,U.shadowCameraNear=O.camera.near,U.shadowCameraFar=O.camera.far,n.pointShadow[m]=U,n.pointShadowMap[m]=Z,n.pointShadowMatrix[m]=I.shadow.matrix,S++}n.point[m]=D,m++}else if(I.isHemisphereLight){let D=t.get(I);D.skyColor.copy(I.color).multiplyScalar(q),D.groundColor.copy(I.groundColor).multiplyScalar(q),n.hemi[M]=D,M++}}E>0&&(i.has("OES_texture_float_linear")===!0?(n.rectAreaLTC1=xt.LTC_FLOAT_1,n.rectAreaLTC2=xt.LTC_FLOAT_2):(n.rectAreaLTC1=xt.LTC_HALF_1,n.rectAreaLTC2=xt.LTC_HALF_2)),n.ambient[0]=h,n.ambient[1]=d,n.ambient[2]=f;let R=n.hash;(R.sunLength!==u||R.directionalLength!==g||R.pointLength!==m||R.spotLength!==_||R.rectAreaLength!==E||R.hemiLength!==M||R.numSunShadows!==p||R.numDirectionalShadows!==w||R.numPointShadows!==S||R.numSpotShadows!==x||R.numSpotMaps!==y||R.numLightProbes!==T)&&(n.sun.length=u,n.directional.length=g,n.spot.length=_,n.rectArea.length=E,n.point.length=m,n.hemi.length=M,n.sunShadow.length=p,n.sunShadowMap.length=p,n.sunShadowMatrix.length=v,n.sunShadowCascade.length=v,n.directionalShadow.length=w,n.directionalShadowMap.length=w,n.directionalShadowMatrix.length=w,n.pointShadow.length=S,n.pointShadowMap.length=S,n.pointShadowMatrix.length=S,n.spotShadow.length=x,n.spotShadowMap.length=x,n.spotLightMatrix.length=x+y-b,n.spotLightMap.length=y,n.numSpotLightShadowsWithMaps=b,n.numLightProbes=T,R.sunLength=u,R.directionalLength=g,R.pointLength=m,R.spotLength=_,R.rectAreaLength=E,R.hemiLength=M,R.numSunShadows=p,R.numDirectionalShadows=w,R.numPointShadows=S,R.numSpotShadows=x,R.numSpotMaps=y,R.numLightProbes=T,n.version=Px++)}function c(l,h){let d=0,f=0,u=0,p=0,v=0,g=0,m=h.matrixWorldInverse;for(let _=0,E=l.length;_<E;_++){let M=l[_];if(M.isSunLight){let w=n.sun[d];w.direction.setFromMatrixPosition(M.matrixWorld),w.direction.transformDirection(m),d++}else if(M.isDirectionalLight){let w=n.directional[f];w.direction.setFromMatrixPosition(M.matrixWorld),s.setFromMatrixPosition(M.target.matrixWorld),w.direction.sub(s),w.direction.transformDirection(m),f++}else if(M.isSpotLight){let w=n.spot[p];w.position.setFromMatrixPosition(M.matrixWorld),w.position.applyMatrix4(m),w.direction.setFromMatrixPosition(M.matrixWorld),s.setFromMatrixPosition(M.target.matrixWorld),w.direction.sub(s),w.direction.transformDirection(m),p++}else if(M.isRectAreaLight){let w=n.rectArea[v];w.position.setFromMatrixPosition(M.matrixWorld),w.position.applyMatrix4(m),a.identity(),r.copy(M.matrixWorld),r.premultiply(m),a.extractRotation(r),w.halfWidth.set(M.width*.5,0,0),w.halfHeight.set(0,M.height*.5,0),w.halfWidth.applyMatrix4(a),w.halfHeight.applyMatrix4(a),v++}else if(M.isPointLight){let w=n.point[u];w.position.setFromMatrixPosition(M.matrixWorld),w.position.applyMatrix4(m),u++}else if(M.isHemisphereLight){let w=n.hemi[g];w.direction.setFromMatrixPosition(M.matrixWorld),w.direction.transformDirection(m),g++}}}return{setup:o,setupView:c,state:n}}function sd(i){let t=new Lx(i),e=[],n=[],s=[];function r(d){h.camera=d,e.length=0,n.length=0,s.length=0}function a(d){d.isLightProbeGrid?s.push(d):e.push(d)}function o(d){n.push(d)}function c(){t.setup(e),s.sort((d,f)=>d.priority-f.priority||d.id-f.id)}function l(d){t.setupView(e,d)}let h={lightsArray:e,shadowsArray:n,lightProbeGridArray:s,camera:null,lights:t,transmissionRenderTarget:{},textureUnits:0};return{init:r,state:h,setupLights:c,setupLightsView:l,pushLight:a,pushShadow:o}}function Dx(i){let t=new WeakMap;function e(s,r=0){let a=t.get(s),o;return a===void 0?(o=new sd(i),t.set(s,[o])):r>=a.length?(o=new sd(i),a.push(o)):o=a[r],o}function n(){t=new WeakMap}return{get:e,dispose:n}}var Nx=`void main() {
	gl_Position = vec4( position, 1.0 );
}`,Ux=`uniform sampler2D shadow_pass;
uniform vec2 resolution;
uniform float radius;
void main() {
	const float samples = float( VSM_SAMPLES );
	float mean = 0.0;
	float squared_mean = 0.0;
	float uvStride = samples <= 1.0 ? 0.0 : 2.0 / ( samples - 1.0 );
	float uvStart = samples <= 1.0 ? 0.0 : - 1.0;
	for ( float i = 0.0; i < samples; i ++ ) {
		float uvOffset = uvStart + i * uvStride;
		#ifdef HORIZONTAL_PASS
			vec2 distribution = texture2D( shadow_pass, ( gl_FragCoord.xy + vec2( uvOffset, 0.0 ) * radius ) / resolution ).rg;
			mean += distribution.x;
			squared_mean += distribution.y * distribution.y + distribution.x * distribution.x;
		#else
			float depth = texture2D( shadow_pass, ( gl_FragCoord.xy + vec2( 0.0, uvOffset ) * radius ) / resolution ).r;
			mean += depth;
			squared_mean += depth * depth;
		#endif
	}
	mean = mean / samples;
	squared_mean = squared_mean / samples;
	float std_dev = sqrt( max( 0.0, squared_mean - mean * mean ) );
	gl_FragColor = vec4( mean, std_dev, 0.0, 1.0 );
}`,Fx=[new k(1,0,0),new k(-1,0,0),new k(0,1,0),new k(0,-1,0),new k(0,0,1),new k(0,0,-1)],Ox=[new k(0,-1,0),new k(0,-1,0),new k(0,0,1),new k(0,0,-1),new k(0,-1,0),new k(0,-1,0)],rd=new Vt,Zr=new k,Dl=new k;function Bx(i,t,e){let n=new ri,s=new Ut,r=new Ut,a=new ve,o=new ja,c=new Qa,l={},h=e.maxTextureSize,d={[Vi]:$e,[$e]:Vi,[ze]:ze},f=new Re({defines:{VSM_SAMPLES:8},uniforms:{shadow_pass:{value:null},resolution:{value:new Ut},radius:{value:4}},vertexShader:Nx,fragmentShader:Ux}),u=f.clone();u.defines.HORIZONTAL_PASS=1;let p=new $t;p.setAttribute("position",new hn(new Float32Array([-1,-1,.5,3,-1,.5,-1,3,.5]),3));let v=new le(p,f),g=this;this.enabled=!1,this.autoUpdate=!0,this.needsUpdate=!1,this.type=as;let m=this.type;this.render=function(S,x,y){if(g.enabled===!1||g.autoUpdate===!1&&g.needsUpdate===!1||S.length===0)return;this.type===Qh&&(zt("WebGLShadowMap: PCFSoftShadowMap has been removed. Using PCFShadowMap instead."),this.type=as);let b=i.getRenderTarget(),T=i.getActiveCubeFace(),R=i.getActiveMipmapLevel(),L=i.state;L.setBlending(os),L.buffers.depth.getReversed()===!0?L.buffers.color.setClear(0,0,0,0):L.buffers.color.setClear(1,1,1,1),L.buffers.depth.setTest(!0),L.setScissorTest(!1);let F=m!==this.type;F&&x.traverse(function(I){I.material&&(Array.isArray(I.material)?I.material.forEach(B=>B.needsUpdate=!0):I.material.needsUpdate=!0)});for(let I=0,B=S.length;I<B;I++){let q=S[I],X=q.shadow;if(X===void 0){zt("WebGLShadowMap:",q,"has no shadow.");continue}if(X.autoUpdate===!1&&X.needsUpdate===!1)continue;s.copy(X.mapSize);let Z=X.getFrameExtents();s.multiply(Z),r.copy(X.mapSize),(s.x>h||s.y>h)&&(s.x>h&&(r.x=Math.floor(h/Z.x),s.x=r.x*Z.x,X.mapSize.x=r.x),s.y>h&&(r.y=Math.floor(h/Z.y),s.y=r.y*Z.y,X.mapSize.y=r.y));let D=i.state.buffers.depth.getReversed();if(X.camera._reversedDepth=D,X.map===null||F===!0){if(X.map!==null&&(X.map.depthTexture!==null&&(X.map.depthTexture.dispose(),X.map.depthTexture=null),X.map.dispose()),this.type===Ys){if(q.isPointLight){zt("WebGLShadowMap: VSM shadow maps are not supported for PointLights. Use PCF or BasicShadowMap instead.");continue}X.map=new vn(s.x,s.y,{format:Xi,type:Sn,minFilter:Ue,magFilter:Ue,generateMipmaps:!1}),X.map.texture.name=q.name+".shadowMap",X.map.depthTexture=new wi(s.x,s.y,Fn),X.map.depthTexture.name=q.name+".shadowMapDepth",X.map.depthTexture.format=Si,X.map.depthTexture.compareFunction=null,X.map.depthTexture.minFilter=Xe,X.map.depthTexture.magFilter=Xe}else q.isPointLight?(X.map=new Jr(s.x),X.map.depthTexture=new Rr(s.x,$n)):(X.map=new vn(s.x,s.y),X.map.depthTexture=new wi(s.x,s.y,$n)),X.map.depthTexture.name=q.name+".shadowMap",X.map.depthTexture.format=Si,this.type===as?(X.map.depthTexture.compareFunction=D?Ml:yl,X.map.depthTexture.minFilter=Ue,X.map.depthTexture.magFilter=Ue):(X.map.depthTexture.compareFunction=null,X.map.depthTexture.minFilter=Xe,X.map.depthTexture.magFilter=Xe);X.camera.updateProjectionMatrix()}X.map.isWebGLCubeRenderTarget!==!0&&(X.map.width!==s.x||X.map.height!==s.y)&&X.map.setSize(s.x,s.y);let O=X.map.isWebGLCubeRenderTarget?6:X.getViewportCount();q.isPointLight!==!0&&X.updateMatrices(q,y);let U=(X.camera.layers.mask&4294967294)!==0?X.camera.layers:y.layers;for(let $=0;$<O;$++){let H=X.getCamera($);if(q.isPointLight){let P=X.camera,V=X.matrix,Q=q.distance||P.far;Q!==P.far&&(P.far=Q,P.updateProjectionMatrix()),Zr.setFromMatrixPosition(q.matrixWorld),P.position.copy(Zr),Dl.copy(P.position),Dl.add(Fx[$]),P.up.copy(Ox[$]),P.lookAt(Dl),P.updateMatrixWorld(),V.makeTranslation(-Zr.x,-Zr.y,-Zr.z),rd.multiplyMatrices(P.projectionMatrix,P.matrixWorldInverse),X._frustum.setFromProjectionMatrix(rd,P.coordinateSystem,P.reversedDepth)}if(X.map.isWebGLCubeRenderTarget)i.setRenderTarget(X.map,$),i.clear();else{$===0&&(i.setRenderTarget(X.map),i.clear());let P=X.getViewport($);a.set(r.x*P.x,r.y*P.y,r.x*P.z,r.y*P.w),L.viewport(a)}n=X.getFrustum($),M(x,y,H,q,U,this.type)}X.isPointLightShadow!==!0&&this.type===Ys&&_(X,y),X.needsUpdate=!1}m=this.type,g.needsUpdate=!1,i.setRenderTarget(b,T,R)};function _(S,x){let y=t.update(v);f.defines.VSM_SAMPLES!==S.blurSamples&&(f.defines.VSM_SAMPLES=S.blurSamples,u.defines.VSM_SAMPLES=S.blurSamples,f.needsUpdate=!0,u.needsUpdate=!0),S.mapPass===null?S.mapPass=new vn(s.x,s.y,{format:Xi,type:Sn}):(S.mapPass.width!==S.map.width||S.mapPass.height!==S.map.height)&&S.mapPass.setSize(S.map.width,S.map.height),f.uniforms.shadow_pass.value=S.map.depthTexture,f.uniforms.resolution.value.set(S.map.width,S.map.height),f.uniforms.radius.value=S.radius,i.setRenderTarget(S.mapPass),i.clear(),i.renderBufferDirect(x,null,y,f,v,null),u.uniforms.shadow_pass.value=S.mapPass.texture,u.uniforms.resolution.value.set(S.map.width,S.map.height),u.uniforms.radius.value=S.radius,i.setRenderTarget(S.map),i.clear(),i.renderBufferDirect(x,null,y,u,v,null)}function E(S,x,y,b){let T=null,R=y.isPointLight===!0?S.customDistanceMaterial:S.customDepthMaterial;if(R!==void 0)T=R;else if(T=y.isPointLight===!0?c:o,i.localClippingEnabled&&x.clipShadows===!0&&Array.isArray(x.clippingPlanes)&&x.clippingPlanes.length!==0||x.displacementMap&&x.displacementScale!==0||x.alphaMap&&x.alphaTest>0||x.map&&x.alphaTest>0||x.alphaToCoverage===!0){let L=T.uuid,F=x.uuid,I=l[L];I===void 0&&(I={},l[L]=I);let B=I[F];B===void 0&&(B=T.clone(),I[F]=B,x.addEventListener("dispose",w)),T=B}if(T.visible=x.visible,T.wireframe=x.wireframe,b===Ys?T.side=x.shadowSide!==null?x.shadowSide:x.side:T.side=x.shadowSide!==null?x.shadowSide:d[x.side],T.alphaMap=x.alphaMap,T.alphaTest=x.alphaToCoverage===!0?.5:x.alphaTest,T.map=x.map,T.clipShadows=x.clipShadows,T.clippingPlanes=x.clippingPlanes,T.clipIntersection=x.clipIntersection,T.displacementMap=x.displacementMap,T.displacementScale=x.displacementScale,T.displacementBias=x.displacementBias,T.wireframeLinewidth=x.wireframeLinewidth,T.linewidth=x.linewidth,y.isPointLight===!0&&T.isMeshDistanceMaterial===!0){let L=i.properties.get(T);L.light=y}return T}function M(S,x,y,b,T,R){if(S.visible===!1)return;if(S.layers.test(T)&&(S.isMesh||S.isLine||S.isPoints)&&(S.castShadow||S.receiveShadow&&R===Ys)&&(!S.frustumCulled||S.intersectsFrustum(n))){S.modelViewMatrix.multiplyMatrices(y.matrixWorldInverse,S.matrixWorld);let I=t.update(S),B=S.material;if(Array.isArray(B)){let q=I.groups;for(let X=0,Z=q.length;X<Z;X++){let D=q[X],O=B[D.materialIndex];if(O&&O.visible){let U=E(S,O,b,R);S.onBeforeShadow(i,S,x,y,I,U,D),i.renderBufferDirect(y,null,I,U,S,D),S.onAfterShadow(i,S,x,y,I,U,D)}}}else if(B.visible){let q=E(S,B,b,R);S.onBeforeShadow(i,S,x,y,I,q,null),i.renderBufferDirect(y,null,I,q,S,null),S.onAfterShadow(i,S,x,y,I,q,null)}}let F=S.children;for(let I=0,B=F.length;I<B;I++)M(F[I],x,y,b,T,R)}function w(S){S.target.removeEventListener("dispose",w);for(let y in l){let b=l[y],T=S.target.uuid;T in b&&(b[T].dispose(),delete b[T])}}}function zx(i,t){function e(){let G=!1,ot=new ve,it=null,gt=new ve(0,0,0,0);return{setMask:function(dt){it!==dt&&!G&&(i.colorMask(dt,dt,dt,dt),it=dt)},setLocked:function(dt){G=dt},setClear:function(dt,pt,Nt,jt,ut){ut===!0&&(dt*=jt,pt*=jt,Nt*=jt),ot.set(dt,pt,Nt,jt),gt.equals(ot)===!1&&(i.clearColor(dt,pt,Nt,jt),gt.copy(ot))},reset:function(){G=!1,it=null,gt.set(-1,0,0,0)}}}function n(){let G=!1,ot=!1,it=null,gt=null,dt=null;return{setReversed:function(pt){if(ot!==pt){let Nt=t.get("EXT_clip_control");pt?Nt.clipControlEXT(Nt.LOWER_LEFT_EXT,Nt.ZERO_TO_ONE_EXT):Nt.clipControlEXT(Nt.LOWER_LEFT_EXT,Nt.NEGATIVE_ONE_TO_ONE_EXT),ot=pt;let jt=dt;dt=null,this.setClear(jt)}},getReversed:function(){return ot},setTest:function(pt){pt?et(i.DEPTH_TEST):wt(i.DEPTH_TEST)},setMask:function(pt){it!==pt&&!G&&(i.depthMask(pt),it=pt)},setFunc:function(pt){if(ot&&(pt=Du[pt]),gt!==pt){switch(pt){case Na:i.depthFunc(i.NEVER);break;case Ua:i.depthFunc(i.ALWAYS);break;case Fa:i.depthFunc(i.LESS);break;case Ns:i.depthFunc(i.LEQUAL);break;case Oa:i.depthFunc(i.EQUAL);break;case Ba:i.depthFunc(i.GEQUAL);break;case za:i.depthFunc(i.GREATER);break;case Ha:i.depthFunc(i.NOTEQUAL);break;default:i.depthFunc(i.LEQUAL)}gt=pt}},setLocked:function(pt){G=pt},setClear:function(pt){dt!==pt&&(dt=pt,ot&&(pt=1-pt),i.clearDepth(pt))},reset:function(){G=!1,it=null,gt=null,dt=null,ot=!1}}}function s(){let G=!1,ot=null,it=null,gt=null,dt=null,pt=null,Nt=null,jt=null,ut=null;return{setTest:function(Bt){G||(Bt?et(i.STENCIL_TEST):wt(i.STENCIL_TEST))},setMask:function(Bt){ot!==Bt&&!G&&(i.stencilMask(Bt),ot=Bt)},setFunc:function(Bt,Jt,bt){(it!==Bt||gt!==Jt||dt!==bt)&&(i.stencilFunc(Bt,Jt,bt),it=Bt,gt=Jt,dt=bt)},setOp:function(Bt,Jt,bt){(pt!==Bt||Nt!==Jt||jt!==bt)&&(i.stencilOp(Bt,Jt,bt),pt=Bt,Nt=Jt,jt=bt)},setLocked:function(Bt){G=Bt},setClear:function(Bt){ut!==Bt&&(i.clearStencil(Bt),ut=Bt)},reset:function(){G=!1,ot=null,it=null,gt=null,dt=null,pt=null,Nt=null,jt=null,ut=null}}}let r=new e,a=new n,o=new s,c={},l=new WeakMap,h={},d={},f={},u=new WeakMap,p=[],v=null,g=!1,m=null,_=null,E=null,M=null,w=null,S=null,x=null,y=new Lt(0,0,0),b=0,T=!1,R=null,L=null,F=null,I=null,B=null,q=i.getParameter(i.MAX_COMBINED_TEXTURE_IMAGE_UNITS),X=!1,Z=0,D=i.getParameter(i.VERSION);D.indexOf("WebGL")!==-1?(Z=parseFloat(/^WebGL (\d)/.exec(D)[1]),X=Z>=1):D.indexOf("OpenGL ES")!==-1&&(Z=parseFloat(/^OpenGL ES (\d)/.exec(D)[1]),X=Z>=2);let O=null,U={},$=i.getParameter(i.SCISSOR_BOX),H=i.getParameter(i.VIEWPORT),P=new ve().fromArray($),V=new ve().fromArray(H);function Q(G,ot,it,gt){let dt=new Uint8Array(4),pt=i.createTexture();i.bindTexture(G,pt),i.texParameteri(G,i.TEXTURE_MIN_FILTER,i.NEAREST),i.texParameteri(G,i.TEXTURE_MAG_FILTER,i.NEAREST);for(let Nt=0;Nt<it;Nt++)G===i.TEXTURE_3D||G===i.TEXTURE_2D_ARRAY?i.texImage3D(ot,0,i.RGBA,1,1,gt,0,i.RGBA,i.UNSIGNED_BYTE,dt):i.texImage2D(ot+Nt,0,i.RGBA,1,1,0,i.RGBA,i.UNSIGNED_BYTE,dt);return pt}let lt={};lt[i.TEXTURE_2D]=Q(i.TEXTURE_2D,i.TEXTURE_2D,1),lt[i.TEXTURE_CUBE_MAP]=Q(i.TEXTURE_CUBE_MAP,i.TEXTURE_CUBE_MAP_POSITIVE_X,6),lt[i.TEXTURE_2D_ARRAY]=Q(i.TEXTURE_2D_ARRAY,i.TEXTURE_2D_ARRAY,1,1),lt[i.TEXTURE_3D]=Q(i.TEXTURE_3D,i.TEXTURE_3D,1,1),r.setClear(0,0,0,1),a.setClear(1),o.setClear(0),et(i.DEPTH_TEST),a.setFunc(Ns),Je(!1),xe(nl),et(i.CULL_FACE),Ce(os);function et(G){h[G]!==!0&&(i.enable(G),h[G]=!0)}function wt(G){h[G]!==!1&&(i.disable(G),h[G]=!1)}function Ot(G,ot){return f[G]!==ot?(i.bindFramebuffer(G,ot),f[G]=ot,G===i.DRAW_FRAMEBUFFER&&(f[i.FRAMEBUFFER]=ot),G===i.FRAMEBUFFER&&(f[i.DRAW_FRAMEBUFFER]=ot),!0):!1}function Ct(G,ot){let it=p,gt=!1;if(G){it=u.get(ot),it===void 0&&(it=[],u.set(ot,it));let dt=G.textures;if(it.length!==dt.length||it[0]!==i.COLOR_ATTACHMENT0){for(let pt=0,Nt=dt.length;pt<Nt;pt++)it[pt]=i.COLOR_ATTACHMENT0+pt;it.length=dt.length,gt=!0}}else it[0]!==i.BACK&&(it[0]=i.BACK,gt=!0);gt&&i.drawBuffers(it)}function Xt(G){return v!==G?(i.useProgram(G),v=G,!0):!1}let ee={[ls]:i.FUNC_ADD,[eu]:i.FUNC_SUBTRACT,[nu]:i.FUNC_REVERSE_SUBTRACT};ee[iu]=i.MIN,ee[su]=i.MAX;let Ht={[ru]:i.ZERO,[au]:i.ONE,[ou]:i.SRC_COLOR,[rl]:i.SRC_ALPHA,[fu]:i.SRC_ALPHA_SATURATE,[uu]:i.DST_COLOR,[lu]:i.DST_ALPHA,[cu]:i.ONE_MINUS_SRC_COLOR,[al]:i.ONE_MINUS_SRC_ALPHA,[du]:i.ONE_MINUS_DST_COLOR,[hu]:i.ONE_MINUS_DST_ALPHA,[pu]:i.CONSTANT_COLOR,[mu]:i.ONE_MINUS_CONSTANT_COLOR,[gu]:i.CONSTANT_ALPHA,[xu]:i.ONE_MINUS_CONSTANT_ALPHA};function Ce(G,ot,it,gt,dt,pt,Nt,jt,ut,Bt){if(G===os){g===!0&&(wt(i.BLEND),g=!1);return}if(g===!1&&(et(i.BLEND),g=!0),G!==tu){if(G!==m||Bt!==T){if((_!==ls||w!==ls)&&(i.blendEquation(i.FUNC_ADD),_=ls,w=ls),Bt)switch(G){case Un:i.blendFuncSeparate(i.ONE,i.ONE_MINUS_SRC_ALPHA,i.ONE,i.ONE_MINUS_SRC_ALPHA);break;case cs:i.blendFunc(i.ONE,i.ONE);break;case il:i.blendFuncSeparate(i.ZERO,i.ONE_MINUS_SRC_COLOR,i.ZERO,i.ONE);break;case sl:i.blendFuncSeparate(i.DST_COLOR,i.ONE_MINUS_SRC_ALPHA,i.ZERO,i.ONE);break;default:Wt("WebGLState: Invalid blending: ",G);break}else switch(G){case Un:i.blendFuncSeparate(i.SRC_ALPHA,i.ONE_MINUS_SRC_ALPHA,i.ONE,i.ONE_MINUS_SRC_ALPHA);break;case cs:i.blendFuncSeparate(i.SRC_ALPHA,i.ONE,i.ONE,i.ONE);break;case il:Wt("WebGLState: SubtractiveBlending requires material.premultipliedAlpha = true");break;case sl:Wt("WebGLState: MultiplyBlending requires material.premultipliedAlpha = true");break;default:Wt("WebGLState: Invalid blending: ",G);break}E=null,M=null,S=null,x=null,y.set(0,0,0),b=0,m=G,T=Bt}return}dt=dt||ot,pt=pt||it,Nt=Nt||gt,(ot!==_||dt!==w)&&(i.blendEquationSeparate(ee[ot],ee[dt]),_=ot,w=dt),(it!==E||gt!==M||pt!==S||Nt!==x)&&(i.blendFuncSeparate(Ht[it],Ht[gt],Ht[pt],Ht[Nt]),E=it,M=gt,S=pt,x=Nt),(jt.equals(y)===!1||ut!==b)&&(i.blendColor(jt.r,jt.g,jt.b,ut),y.copy(jt),b=ut),m=G,T=!1}function fe(G,ot){G.side===ze?wt(i.CULL_FACE):et(i.CULL_FACE);let it=G.side===$e;ot&&(it=!it),Je(it),G.blending===Un&&G.transparent===!1?Ce(os):Ce(G.blending,G.blendEquation,G.blendSrc,G.blendDst,G.blendEquationAlpha,G.blendSrcAlpha,G.blendDstAlpha,G.blendColor,G.blendAlpha,G.premultipliedAlpha),a.setFunc(G.depthFunc),a.setTest(G.depthTest),a.setMask(G.depthWrite),r.setMask(G.colorWrite);let gt=G.stencilWrite;o.setTest(gt),gt&&(o.setMask(G.stencilWriteMask),o.setFunc(G.stencilFunc,G.stencilRef,G.stencilFuncMask),o.setOp(G.stencilFail,G.stencilZFail,G.stencilZPass)),Ie(G.polygonOffset,G.polygonOffsetFactor,G.polygonOffsetUnits),G.alphaToCoverage===!0?et(i.SAMPLE_ALPHA_TO_COVERAGE):wt(i.SAMPLE_ALPHA_TO_COVERAGE)}function Je(G){R!==G&&(G?i.frontFace(i.CW):i.frontFace(i.CCW),R=G)}function xe(G){G!==Kh?(et(i.CULL_FACE),G!==L&&(G===nl?i.cullFace(i.BACK):G===jh?i.cullFace(i.FRONT):i.cullFace(i.FRONT_AND_BACK))):wt(i.CULL_FACE),L=G}function mn(G){G!==F&&(X&&i.lineWidth(G),F=G)}function Ie(G,ot,it){G?(et(i.POLYGON_OFFSET_FILL),(I!==ot||B!==it)&&(I=ot,B=it,a.getReversed()&&(ot=-ot,it=-it),i.polygonOffset(ot,it))):wt(i.POLYGON_OFFSET_FILL)}function An(G){G?et(i.SCISSOR_TEST):wt(i.SCISSOR_TEST)}function Rn(G){G===void 0&&(G=i.TEXTURE0+q-1),O!==G&&(i.activeTexture(G),O=G)}function Cn(G,ot,it){it===void 0&&(O===null?it=i.TEXTURE0+q-1:it=O);let gt=U[it];gt===void 0&&(gt={type:void 0,texture:void 0},U[it]=gt),(gt.type!==G||gt.texture!==ot)&&(O!==it&&(i.activeTexture(it),O=it),i.bindTexture(G,ot||lt[G]),gt.type=G,gt.texture=ot)}function Y(){let G=U[O];G!==void 0&&G.type!==void 0&&(i.bindTexture(G.type,null),G.type=void 0,G.texture=void 0)}function Pn(){try{i.compressedTexImage2D(...arguments)}catch(G){Wt("WebGLState:",G)}}function Se(){try{i.compressedTexImage3D(...arguments)}catch(G){Wt("WebGLState:",G)}}function Ee(){try{i.texSubImage2D(...arguments)}catch(G){Wt("WebGLState:",G)}}function St(){try{i.texSubImage3D(...arguments)}catch(G){Wt("WebGLState:",G)}}function Fe(){try{i.compressedTexSubImage2D(...arguments)}catch(G){Wt("WebGLState:",G)}}function Gt(){try{i.compressedTexSubImage3D(...arguments)}catch(G){Wt("WebGLState:",G)}}function Yt(){try{i.texStorage2D(...arguments)}catch(G){Wt("WebGLState:",G)}}function N(){try{i.texStorage3D(...arguments)}catch(G){Wt("WebGLState:",G)}}function A(){try{i.texImage2D(...arguments)}catch(G){Wt("WebGLState:",G)}}function K(){try{i.texImage3D(...arguments)}catch(G){Wt("WebGLState:",G)}}function ht(G){return d[G]!==void 0?d[G]:i.getParameter(G)}function ct(G,ot){d[G]!==ot&&(i.pixelStorei(G,ot),d[G]=ot)}function ft(G){P.equals(G)===!1&&(i.scissor(G.x,G.y,G.z,G.w),P.copy(G))}function vt(G){V.equals(G)===!1&&(i.viewport(G.x,G.y,G.z,G.w),V.copy(G))}function st(G,ot){let it=l.get(ot);it===void 0&&(it=new WeakMap,l.set(ot,it));let gt=it.get(G);gt===void 0&&(gt=i.getUniformBlockIndex(ot,G.name),i.uniformBlockBinding(ot,gt,gt),it.set(G,gt))}function at(G,ot,it){let dt=l.get(ot).get(G);c[dt]!==it&&(i.bindBufferBase(i.UNIFORM_BUFFER,dt,it),c[dt]=it)}function mt(){i.disable(i.BLEND),i.disable(i.CULL_FACE),i.disable(i.DEPTH_TEST),i.disable(i.POLYGON_OFFSET_FILL),i.disable(i.SCISSOR_TEST),i.disable(i.STENCIL_TEST),i.disable(i.SAMPLE_ALPHA_TO_COVERAGE),i.blendEquation(i.FUNC_ADD),i.blendFunc(i.ONE,i.ZERO),i.blendFuncSeparate(i.ONE,i.ZERO,i.ONE,i.ZERO),i.blendColor(0,0,0,0),i.colorMask(!0,!0,!0,!0),i.clearColor(0,0,0,0),i.depthMask(!0),i.depthFunc(i.LESS),a.setReversed(!1),i.clearDepth(1),i.stencilMask(4294967295),i.stencilFunc(i.ALWAYS,0,4294967295),i.stencilOp(i.KEEP,i.KEEP,i.KEEP),i.clearStencil(0),i.cullFace(i.BACK),i.frontFace(i.CCW),i.polygonOffset(0,0),i.activeTexture(i.TEXTURE0),i.bindFramebuffer(i.FRAMEBUFFER,null),i.bindFramebuffer(i.DRAW_FRAMEBUFFER,null),i.bindFramebuffer(i.READ_FRAMEBUFFER,null),i.useProgram(null),i.lineWidth(1),i.scissor(0,0,i.canvas.width,i.canvas.height),i.viewport(0,0,i.canvas.width,i.canvas.height),i.pixelStorei(i.PACK_ALIGNMENT,4),i.pixelStorei(i.UNPACK_ALIGNMENT,4),i.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,!1),i.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,!1),i.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,i.BROWSER_DEFAULT_WEBGL),i.pixelStorei(i.PACK_ROW_LENGTH,0),i.pixelStorei(i.PACK_SKIP_PIXELS,0),i.pixelStorei(i.PACK_SKIP_ROWS,0),i.pixelStorei(i.UNPACK_ROW_LENGTH,0),i.pixelStorei(i.UNPACK_IMAGE_HEIGHT,0),i.pixelStorei(i.UNPACK_SKIP_PIXELS,0),i.pixelStorei(i.UNPACK_SKIP_ROWS,0),i.pixelStorei(i.UNPACK_SKIP_IMAGES,0),h={},d={},O=null,U={},f={},c={},u=new WeakMap,p=[],v=null,g=!1,m=null,_=null,E=null,M=null,w=null,S=null,x=null,y=new Lt(0,0,0),b=0,T=!1,R=null,L=null,F=null,I=null,B=null,P.set(0,0,i.canvas.width,i.canvas.height),V.set(0,0,i.canvas.width,i.canvas.height),r.reset(),a.reset(),o.reset()}return{buffers:{color:r,depth:a,stencil:o},enable:et,disable:wt,bindFramebuffer:Ot,drawBuffers:Ct,useProgram:Xt,setBlending:Ce,setMaterial:fe,setFlipSided:Je,setCullFace:xe,setLineWidth:mn,setPolygonOffset:Ie,setScissorTest:An,activeTexture:Rn,bindTexture:Cn,unbindTexture:Y,compressedTexImage2D:Pn,compressedTexImage3D:Se,texImage2D:A,texImage3D:K,pixelStorei:ct,getParameter:ht,updateUBOMapping:st,uniformBlockBinding:at,texStorage2D:Yt,texStorage3D:N,texSubImage2D:Ee,texSubImage3D:St,compressedTexSubImage2D:Fe,compressedTexSubImage3D:Gt,scissor:ft,viewport:vt,reset:mt}}function Hx(i,t,e,n,s,r,a){let o=t.has("WEBGL_multisampled_render_to_texture")?t.get("WEBGL_multisampled_render_to_texture"):null,c=typeof navigator>"u"?!1:/OculusBrowser/g.test(navigator.userAgent),l=new Ut,h=new WeakMap,d=new Set,f,u=new WeakMap,p=new Set,v=new FinalizationRegistry(N=>p.delete(N)),g=!1;try{g=typeof OffscreenCanvas<"u"&&new OffscreenCanvas(1,1).getContext("2d")!==null}catch{}function m(N,A){return g?new OffscreenCanvas(N,A):Fs("canvas")}function _(N,A,K){let ht=1,ct=Yt(N);if((ct.width>K||ct.height>K)&&(ht=K/Math.max(ct.width,ct.height)),ht<1)if(typeof HTMLImageElement<"u"&&N instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&N instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&N instanceof ImageBitmap||typeof VideoFrame<"u"&&N instanceof VideoFrame){let ft=Math.floor(ht*ct.width),vt=Math.floor(ht*ct.height);f===void 0&&(f=m(ft,vt));let st=A?m(ft,vt):f;return st.width=ft,st.height=vt,st.getContext("2d").drawImage(N,0,0,ft,vt),zt("WebGLRenderer: Texture has been resized from ("+ct.width+"x"+ct.height+") to ("+ft+"x"+vt+")."),st}else return"data"in N&&zt("WebGLRenderer: Image in DataTexture is too big ("+ct.width+"x"+ct.height+")."),N;return N}function E(N){return N.generateMipmaps}function M(N){i.generateMipmap(N)}function w(N){return N.isWebGLCubeRenderTarget?i.TEXTURE_CUBE_MAP:N.isWebGL3DRenderTarget?i.TEXTURE_3D:N.isWebGLArrayRenderTarget||N.isCompressedArrayTexture?i.TEXTURE_2D_ARRAY:i.TEXTURE_2D}function S(N,A,K,ht,ct,ft=!1){if(N!==null){if(i[N]!==void 0)return i[N];zt("WebGLRenderer: Attempt to use non-existing WebGL internal format '"+N+"'")}let vt;ht&&(vt=t.get("EXT_texture_norm16"),vt||zt("WebGLRenderer: Unable to use normalized textures without EXT_texture_norm16 extension"));let st=A;if(A===i.RED&&(K===i.FLOAT&&(st=i.R32F),K===i.HALF_FLOAT&&(st=i.R16F),K===i.UNSIGNED_BYTE&&(st=i.R8),K===i.UNSIGNED_SHORT&&vt&&(st=vt.R16_EXT),K===i.SHORT&&vt&&(st=vt.R16_SNORM_EXT)),A===i.RED_INTEGER&&(K===i.UNSIGNED_BYTE&&(st=i.R8UI),K===i.UNSIGNED_SHORT&&(st=i.R16UI),K===i.UNSIGNED_INT&&(st=i.R32UI),K===i.BYTE&&(st=i.R8I),K===i.SHORT&&(st=i.R16I),K===i.INT&&(st=i.R32I)),A===i.RG&&(K===i.FLOAT&&(st=i.RG32F),K===i.HALF_FLOAT&&(st=i.RG16F),K===i.UNSIGNED_BYTE&&(st=i.RG8),K===i.UNSIGNED_SHORT&&vt&&(st=vt.RG16_EXT),K===i.SHORT&&vt&&(st=vt.RG16_SNORM_EXT)),A===i.RG_INTEGER&&(K===i.UNSIGNED_BYTE&&(st=i.RG8UI),K===i.UNSIGNED_SHORT&&(st=i.RG16UI),K===i.UNSIGNED_INT&&(st=i.RG32UI),K===i.BYTE&&(st=i.RG8I),K===i.SHORT&&(st=i.RG16I),K===i.INT&&(st=i.RG32I)),A===i.RGB_INTEGER&&(K===i.UNSIGNED_BYTE&&(st=i.RGB8UI),K===i.UNSIGNED_SHORT&&(st=i.RGB16UI),K===i.UNSIGNED_INT&&(st=i.RGB32UI),K===i.BYTE&&(st=i.RGB8I),K===i.SHORT&&(st=i.RGB16I),K===i.INT&&(st=i.RGB32I)),A===i.RGBA_INTEGER&&(K===i.UNSIGNED_BYTE&&(st=i.RGBA8UI),K===i.UNSIGNED_SHORT&&(st=i.RGBA16UI),K===i.UNSIGNED_INT&&(st=i.RGBA32UI),K===i.BYTE&&(st=i.RGBA8I),K===i.SHORT&&(st=i.RGBA16I),K===i.INT&&(st=i.RGBA32I)),A===i.RGB&&(K===i.UNSIGNED_SHORT&&vt&&(st=vt.RGB16_EXT),K===i.SHORT&&vt&&(st=vt.RGB16_SNORM_EXT),K===i.UNSIGNED_INT_5_9_9_9_REV&&(st=i.RGB9_E5),K===i.UNSIGNED_INT_10F_11F_11F_REV&&(st=i.R11F_G11F_B10F)),A===i.RGBA){let at=ft?yr:re.getTransfer(ct);K===i.FLOAT&&(st=i.RGBA32F),K===i.HALF_FLOAT&&(st=i.RGBA16F),K===i.UNSIGNED_BYTE&&(st=at===ue?i.SRGB8_ALPHA8:i.RGBA8),K===i.UNSIGNED_SHORT&&vt&&(st=vt.RGBA16_EXT),K===i.SHORT&&vt&&(st=vt.RGBA16_SNORM_EXT),K===i.UNSIGNED_SHORT_4_4_4_4&&(st=i.RGBA4),K===i.UNSIGNED_SHORT_5_5_5_1&&(st=i.RGB5_A1)}return(st===i.R16F||st===i.R32F||st===i.RG16F||st===i.RG32F||st===i.RGBA16F||st===i.RGBA32F)&&t.get("EXT_color_buffer_float"),st}function x(N,A){let K;return N?A===null||A===$n||A===us?K=i.DEPTH24_STENCIL8:A===Fn?K=i.DEPTH32F_STENCIL8:A===$s&&(K=i.DEPTH24_STENCIL8,zt("DepthTexture: 16 bit depth attachment is not supported with stencil. Using 24-bit attachment.")):A===null||A===$n||A===us?K=i.DEPTH_COMPONENT24:A===Fn?K=i.DEPTH_COMPONENT32F:A===$s&&(K=i.DEPTH_COMPONENT16),K}function y(N,A){return E(N)===!0||N.isFramebufferTexture&&N.minFilter!==Xe&&N.minFilter!==Ue?Math.log2(Math.max(A.width,A.height))+1:N.mipmaps.length>0?N.mipmaps.length:N.isCompressedTexture&&Array.isArray(N.image)?A.mipmaps.length:1}function b(N){let A=new WeakRef(N);n.get(N).__ref=A,p.add(A),v.register(N,A,A)}function T(N){let A=n.get(N).__ref;A!==void 0&&(p.delete(A),v.unregister(A))}function R(N){F(N.target)}function L(N){I(N.target)}function F(N){N.removeEventListener("dispose",R),T(N),q(N),N.isVideoTexture&&h.delete(N),N.isHTMLTexture&&d.delete(N)}function I(N){N.removeEventListener("dispose",L),T(N),Z(N)}function B(){for(let N of p){let A=N.deref();A!==void 0&&(A.isRenderTarget===!0?I(A):F(A))}p.clear(),d.clear()}function q(N){let A=n.get(N);if(A.__webglInit===void 0)return;let K=N.source,ht=u.get(K);if(ht){let ct=ht[A.__cacheKey];ct.usedTimes--,ct.usedTimes===0&&X(N),Object.keys(ht).length===0&&u.delete(K)}n.remove(N)}function X(N){let A=n.get(N);i.deleteTexture(A.__webglTexture);let K=N.source,ht=u.get(K);delete ht[A.__cacheKey],a.memory.textures--}function Z(N){let A=n.get(N);A.__depthDisposeCallback&&A.__depthDisposeCallback();let K=N.depthTexture;if(K&&K.renderTarget===N&&F(K),N.isWebGLCubeRenderTarget)for(let ct=0;ct<6;ct++){if(Array.isArray(A.__webglFramebuffer[ct]))for(let ft=0;ft<A.__webglFramebuffer[ct].length;ft++)i.deleteFramebuffer(A.__webglFramebuffer[ct][ft]);else i.deleteFramebuffer(A.__webglFramebuffer[ct]);A.__webglDepthbuffer&&i.deleteRenderbuffer(A.__webglDepthbuffer[ct])}else{if(Array.isArray(A.__webglFramebuffer))for(let ct=0;ct<A.__webglFramebuffer.length;ct++)i.deleteFramebuffer(A.__webglFramebuffer[ct]);else i.deleteFramebuffer(A.__webglFramebuffer);if(A.__webglDepthbuffer&&i.deleteRenderbuffer(A.__webglDepthbuffer),A.__webglMultisampledFramebuffer&&i.deleteFramebuffer(A.__webglMultisampledFramebuffer),A.__webglColorRenderbuffer)for(let ct=0;ct<A.__webglColorRenderbuffer.length;ct++)A.__webglColorRenderbuffer[ct]&&i.deleteRenderbuffer(A.__webglColorRenderbuffer[ct]);A.__webglDepthRenderbuffer&&i.deleteRenderbuffer(A.__webglDepthRenderbuffer)}let ht=N.textures;for(let ct=0,ft=ht.length;ct<ft;ct++){let vt=n.get(ht[ct]);vt.__webglTexture&&(i.deleteTexture(vt.__webglTexture),a.memory.textures--),n.remove(ht[ct])}n.remove(N)}let D=0;function O(){D=0}function U(){return D}function $(N){D=N}function H(){let N=D;return N>=s.maxTextures&&zt("WebGLTextures: Trying to use "+(N+1)+" texture units while this GPU supports only "+s.maxTextures),D+=1,N}function P(N){let A=[];return A.push(N.wrapS),A.push(N.wrapT),A.push(N.wrapR||0),A.push(N.magFilter),A.push(N.minFilter),A.push(N.anisotropy),A.push(N.internalFormat),A.push(N.format),A.push(N.type),A.push(N.generateMipmaps),A.push(N.mipmapsAutoUpdate),A.push(N.premultiplyAlpha),A.push(N.flipY),A.push(N.unpackAlignment),A.push(N.colorSpace),A.join()}function V(N,A){let K=n.get(N);if(N.isVideoTexture&&Fe(N),N.isRenderTargetTexture===!1&&N.isExternalTexture!==!0&&N.version>0&&K.__version!==N.version){let ht=N.image;if(ht===null)zt("WebGLRenderer: Texture marked for update but no image data found.");else if(ht.complete===!1)zt("WebGLRenderer: Texture marked for update but image is incomplete");else{fe(K,N,A);return}}else N.isExternalTexture&&(K.__webglTexture=N.sourceTexture?N.sourceTexture:null);e.bindTexture(i.TEXTURE_2D,K.__webglTexture,i.TEXTURE0+A)}function Q(N,A){let K=n.get(N);if(N.isRenderTargetTexture===!1&&N.version>0&&K.__version!==N.version){fe(K,N,A);return}else N.isExternalTexture&&(K.__webglTexture=N.sourceTexture?N.sourceTexture:null);e.bindTexture(i.TEXTURE_2D_ARRAY,K.__webglTexture,i.TEXTURE0+A)}function lt(N,A){let K=n.get(N);if(N.isRenderTargetTexture===!1&&N.version>0&&K.__version!==N.version){fe(K,N,A);return}e.bindTexture(i.TEXTURE_3D,K.__webglTexture,i.TEXTURE0+A)}function et(N,A){let K=n.get(N);if(N.version>0&&K.__version!==N.version){Je(K,N,A);return}e.bindTexture(i.TEXTURE_CUBE_MAP,K.__webglTexture,i.TEXTURE0+A)}let wt={[ka]:i.REPEAT,[Ln]:i.CLAMP_TO_EDGE,[Ga]:i.MIRRORED_REPEAT},Ot={[Xe]:i.NEAREST,[yu]:i.NEAREST_MIPMAP_NEAREST,[kr]:i.NEAREST_MIPMAP_LINEAR,[Ue]:i.LINEAR,[go]:i.LINEAR_MIPMAP_NEAREST,[Zn]:i.LINEAR_MIPMAP_LINEAR},Ct={[wu]:i.NEVER,[Sl]:i.ALWAYS,[bu]:i.LESS,[yl]:i.LEQUAL,[Tu]:i.EQUAL,[Ml]:i.GEQUAL,[Au]:i.GREATER,[Ru]:i.NOTEQUAL};function Xt(N,A){if(A.type===Fn&&t.has("OES_texture_float_linear")===!1&&(A.magFilter===Ue||A.magFilter===go||A.magFilter===kr||A.magFilter===Zn||A.minFilter===Ue||A.minFilter===go||A.minFilter===kr||A.minFilter===Zn)&&zt("WebGLRenderer: Unable to use linear filtering with floating point textures. OES_texture_float_linear not supported on this device."),i.texParameteri(N,i.TEXTURE_WRAP_S,wt[A.wrapS]),i.texParameteri(N,i.TEXTURE_WRAP_T,wt[A.wrapT]),(N===i.TEXTURE_3D||N===i.TEXTURE_2D_ARRAY)&&i.texParameteri(N,i.TEXTURE_WRAP_R,wt[A.wrapR]),i.texParameteri(N,i.TEXTURE_MAG_FILTER,Ot[A.magFilter]),i.texParameteri(N,i.TEXTURE_MIN_FILTER,Ot[A.minFilter]),A.compareFunction&&(i.texParameteri(N,i.TEXTURE_COMPARE_MODE,i.COMPARE_REF_TO_TEXTURE),i.texParameteri(N,i.TEXTURE_COMPARE_FUNC,Ct[A.compareFunction])),t.has("EXT_texture_filter_anisotropic")===!0){if(A.magFilter===Xe||A.minFilter!==kr&&A.minFilter!==Zn||A.type===Fn&&t.has("OES_texture_float_linear")===!1)return;if(A.anisotropy>1||n.get(A).__currentAnisotropy){let K=t.get("EXT_texture_filter_anisotropic");i.texParameterf(N,K.TEXTURE_MAX_ANISOTROPY_EXT,Math.min(A.anisotropy,s.getMaxAnisotropy())),n.get(A).__currentAnisotropy=A.anisotropy}}}function ee(N,A){let K=!1;N.__webglInit===void 0&&(N.__webglInit=!0,A.addEventListener("dispose",R),b(A));let ht=A.source,ct=u.get(ht);ct===void 0&&(ct={},u.set(ht,ct));let ft=P(A);if(ft!==N.__cacheKey){ct[ft]===void 0&&(ct[ft]={texture:i.createTexture(),usedTimes:0},a.memory.textures++,K=!0),ct[ft].usedTimes++;let vt=ct[N.__cacheKey];vt!==void 0&&(ct[N.__cacheKey].usedTimes--,vt.usedTimes===0&&X(A)),N.__cacheKey=ft,N.__webglTexture=ct[ft].texture}return K}function Ht(N,A,K){return Math.floor(Math.floor(N/K)/A)}function Ce(N,A,K,ht){let ft=N.updateRanges;if(ft.length===0)e.texSubImage2D(i.TEXTURE_2D,0,0,0,A.width,A.height,K,ht,A.data);else{ft.sort((G,ot)=>G.start-ot.start);let vt=0;for(let G=1;G<ft.length;G++){let ot=ft[vt],it=ft[G],gt=ot.start+ot.count,dt=Ht(it.start,A.width,4),pt=Ht(ot.start,A.width,4);it.start<=gt+1&&dt===pt&&Ht(it.start+it.count-1,A.width,4)===dt?ot.count=Math.max(ot.count,it.start+it.count-ot.start):(++vt,ft[vt]=it)}ft.length=vt+1;let st=e.getParameter(i.UNPACK_ROW_LENGTH),at=e.getParameter(i.UNPACK_SKIP_PIXELS),mt=e.getParameter(i.UNPACK_SKIP_ROWS);e.pixelStorei(i.UNPACK_ROW_LENGTH,A.width);for(let G=0,ot=ft.length;G<ot;G++){let it=ft[G],gt=Math.floor(it.start/4),dt=Math.ceil(it.count/4),pt=gt%A.width,Nt=Math.floor(gt/A.width),jt=dt,ut=1;e.pixelStorei(i.UNPACK_SKIP_PIXELS,pt),e.pixelStorei(i.UNPACK_SKIP_ROWS,Nt),e.texSubImage2D(i.TEXTURE_2D,0,pt,Nt,jt,ut,K,ht,A.data)}N.clearUpdateRanges(),e.pixelStorei(i.UNPACK_ROW_LENGTH,st),e.pixelStorei(i.UNPACK_SKIP_PIXELS,at),e.pixelStorei(i.UNPACK_SKIP_ROWS,mt)}}function fe(N,A,K){let ht=i.TEXTURE_2D;(A.isDataArrayTexture||A.isCompressedArrayTexture)&&(ht=i.TEXTURE_2D_ARRAY),A.isData3DTexture&&(ht=i.TEXTURE_3D);let ct=ee(N,A),ft=A.source;e.bindTexture(ht,N.__webglTexture,i.TEXTURE0+K);let vt=n.get(ft);if(ft.version!==vt.__version||ct===!0){if(e.activeTexture(i.TEXTURE0+K),(typeof ImageBitmap<"u"&&A.image instanceof ImageBitmap)===!1){let ut=re.getPrimaries(re.workingColorSpace),Bt=A.colorSpace===Ti?null:re.getPrimaries(A.colorSpace),Jt=A.colorSpace===Ti||ut===Bt?i.NONE:i.BROWSER_DEFAULT_WEBGL;e.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,A.flipY),e.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,A.premultiplyAlpha),e.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,Jt)}e.pixelStorei(i.UNPACK_ALIGNMENT,A.unpackAlignment);let at=_(A.image,!1,s.maxTextureSize);at=Gt(A,at);let mt=r.convert(A.format,A.colorSpace),G=r.convert(A.type),ot=S(A.internalFormat,mt,G,A.normalized,A.colorSpace,A.isVideoTexture);Xt(ht,A);let it,gt=A.mipmaps,dt=A.isVideoTexture!==!0,pt=vt.__version===void 0||ct===!0,Nt=ft.dataReady,jt=y(A,at);if(A.isDepthTexture)ot=x(A.format===bi,A.type),pt&&(dt?e.texStorage2D(i.TEXTURE_2D,1,ot,at.width,at.height):e.texImage2D(i.TEXTURE_2D,0,ot,at.width,at.height,0,mt,G,null));else if(A.isDataTexture)if(gt.length>0){dt&&pt&&e.texStorage2D(i.TEXTURE_2D,jt,ot,gt[0].width,gt[0].height);for(let ut=0,Bt=gt.length;ut<Bt;ut++)it=gt[ut],dt?Nt&&e.texSubImage2D(i.TEXTURE_2D,ut,0,0,it.width,it.height,mt,G,it.data):e.texImage2D(i.TEXTURE_2D,ut,ot,it.width,it.height,0,mt,G,it.data);A.generateMipmaps=!1}else dt?(pt&&e.texStorage2D(i.TEXTURE_2D,jt,ot,at.width,at.height),Nt&&Ce(A,at,mt,G)):e.texImage2D(i.TEXTURE_2D,0,ot,at.width,at.height,0,mt,G,at.data);else if(A.isCompressedTexture)if(A.isCompressedArrayTexture){dt&&pt&&e.texStorage3D(i.TEXTURE_2D_ARRAY,jt,ot,gt[0].width,gt[0].height,at.depth);for(let ut=0,Bt=gt.length;ut<Bt;ut++)if(it=gt[ut],A.format!==Jn)if(mt!==null)if(dt){if(Nt)if(A.layerUpdates.size>0){let Jt=Il(it.width,it.height,A.format,A.type);for(let bt of A.layerUpdates){let de=it.data.subarray(bt*Jt/it.data.BYTES_PER_ELEMENT,(bt+1)*Jt/it.data.BYTES_PER_ELEMENT);e.compressedTexSubImage3D(i.TEXTURE_2D_ARRAY,ut,0,0,bt,it.width,it.height,1,mt,de)}}else e.compressedTexSubImage3D(i.TEXTURE_2D_ARRAY,ut,0,0,0,it.width,it.height,at.depth,mt,it.data)}else e.compressedTexImage3D(i.TEXTURE_2D_ARRAY,ut,ot,it.width,it.height,at.depth,0,it.data,0,0);else zt("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()");else dt?Nt&&e.texSubImage3D(i.TEXTURE_2D_ARRAY,ut,0,0,0,it.width,it.height,at.depth,mt,G,it.data):e.texImage3D(i.TEXTURE_2D_ARRAY,ut,ot,it.width,it.height,at.depth,0,mt,G,it.data);A.layerUpdates.size>0&&A.clearLayerUpdates()}else{dt&&pt&&e.texStorage2D(i.TEXTURE_2D,jt,ot,gt[0].width,gt[0].height);for(let ut=0,Bt=gt.length;ut<Bt;ut++)it=gt[ut],A.format!==Jn?mt!==null?dt?Nt&&e.compressedTexSubImage2D(i.TEXTURE_2D,ut,0,0,it.width,it.height,mt,it.data):e.compressedTexImage2D(i.TEXTURE_2D,ut,ot,it.width,it.height,0,it.data):zt("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()"):dt?Nt&&e.texSubImage2D(i.TEXTURE_2D,ut,0,0,it.width,it.height,mt,G,it.data):e.texImage2D(i.TEXTURE_2D,ut,ot,it.width,it.height,0,mt,G,it.data)}else if(A.isDataArrayTexture)if(dt){if(pt&&e.texStorage3D(i.TEXTURE_2D_ARRAY,jt,ot,at.width,at.height,at.depth),Nt)if(A.layerUpdates.size>0){let ut=Il(at.width,at.height,A.format,A.type);for(let Bt of A.layerUpdates){let Jt=at.data.subarray(Bt*ut/at.data.BYTES_PER_ELEMENT,(Bt+1)*ut/at.data.BYTES_PER_ELEMENT);e.texSubImage3D(i.TEXTURE_2D_ARRAY,0,0,0,Bt,at.width,at.height,1,mt,G,Jt)}A.clearLayerUpdates()}else e.texSubImage3D(i.TEXTURE_2D_ARRAY,0,0,0,0,at.width,at.height,at.depth,mt,G,at.data)}else e.texImage3D(i.TEXTURE_2D_ARRAY,0,ot,at.width,at.height,at.depth,0,mt,G,at.data);else if(A.isData3DTexture)dt?(pt&&e.texStorage3D(i.TEXTURE_3D,jt,ot,at.width,at.height,at.depth),Nt&&e.texSubImage3D(i.TEXTURE_3D,0,0,0,0,at.width,at.height,at.depth,mt,G,at.data)):e.texImage3D(i.TEXTURE_3D,0,ot,at.width,at.height,at.depth,0,mt,G,at.data);else if(A.isFramebufferTexture){if(pt)if(dt)e.texStorage2D(i.TEXTURE_2D,jt,ot,at.width,at.height);else{let ut=at.width,Bt=at.height;for(let Jt=0;Jt<jt;Jt++)e.texImage2D(i.TEXTURE_2D,Jt,ot,ut,Bt,0,mt,G,null),ut>>=1,Bt>>=1}}else if(A.isHTMLTexture){if("texElementImage2D"in i){let ut=i.canvas;if(ut.hasAttribute("layoutsubtree")||ut.setAttribute("layoutsubtree","true"),at.parentNode!==ut){ut.appendChild(at),d.add(A),ut.onpaint=Bt=>{let Jt=Bt.changedElements;for(let bt of d)Jt.includes(bt.image)&&(bt.needsUpdate=!0)},ut.requestPaint();return}if(i.texElementImage2D.length===3)i.texElementImage2D(i.TEXTURE_2D,i.RGBA8,at);else{let Jt=i.RGBA,bt=i.RGBA,de=i.UNSIGNED_BYTE;i.texElementImage2D(i.TEXTURE_2D,0,Jt,bt,de,at)}i.texParameteri(i.TEXTURE_2D,i.TEXTURE_MIN_FILTER,i.LINEAR),i.texParameteri(i.TEXTURE_2D,i.TEXTURE_WRAP_S,i.CLAMP_TO_EDGE),i.texParameteri(i.TEXTURE_2D,i.TEXTURE_WRAP_T,i.CLAMP_TO_EDGE)}}else if(gt.length>0){if(dt&&pt){let ut=Yt(gt[0]);e.texStorage2D(i.TEXTURE_2D,jt,ot,ut.width,ut.height)}for(let ut=0,Bt=gt.length;ut<Bt;ut++)it=gt[ut],dt?Nt&&e.texSubImage2D(i.TEXTURE_2D,ut,0,0,mt,G,it):e.texImage2D(i.TEXTURE_2D,ut,ot,mt,G,it);A.generateMipmaps=!1}else if(dt){if(pt){let ut=Yt(at);e.texStorage2D(i.TEXTURE_2D,jt,ot,ut.width,ut.height)}Nt&&e.texSubImage2D(i.TEXTURE_2D,0,0,0,mt,G,at)}else e.texImage2D(i.TEXTURE_2D,0,ot,mt,G,at);E(A)&&A.mipmapsAutoUpdate===!0&&M(ht),vt.__version=ft.version,A.onUpdate&&A.onUpdate(A)}N.__version=A.version}function Je(N,A,K){if(A.image.length!==6)return;let ht=ee(N,A),ct=A.source;e.bindTexture(i.TEXTURE_CUBE_MAP,N.__webglTexture,i.TEXTURE0+K);let ft=n.get(ct);if(ct.version!==ft.__version||ht===!0){e.activeTexture(i.TEXTURE0+K);let vt=re.getPrimaries(re.workingColorSpace),st=A.colorSpace===Ti?null:re.getPrimaries(A.colorSpace),at=A.colorSpace===Ti||vt===st?i.NONE:i.BROWSER_DEFAULT_WEBGL;e.pixelStorei(i.UNPACK_FLIP_Y_WEBGL,A.flipY),e.pixelStorei(i.UNPACK_PREMULTIPLY_ALPHA_WEBGL,A.premultiplyAlpha),e.pixelStorei(i.UNPACK_ALIGNMENT,A.unpackAlignment),e.pixelStorei(i.UNPACK_COLORSPACE_CONVERSION_WEBGL,at);let mt=A.isCompressedTexture||A.image[0].isCompressedTexture,G=A.image[0]&&A.image[0].isDataTexture,ot=[];for(let bt=0;bt<6;bt++)!mt&&!G?ot[bt]=_(A.image[bt],!0,s.maxCubemapSize):ot[bt]=G?A.image[bt].image:A.image[bt],ot[bt]=Gt(A,ot[bt]);let it=ot[0],gt=r.convert(A.format,A.colorSpace),dt=r.convert(A.type),pt=S(A.internalFormat,gt,dt,A.normalized,A.colorSpace),Nt=A.isVideoTexture!==!0,jt=ft.__version===void 0||ht===!0,ut=ct.dataReady,Bt=y(A,it);Xt(i.TEXTURE_CUBE_MAP,A);let Jt;if(A.isDepthTexture){if(pt=x(A.format===bi,A.type),jt)if(Nt)e.texStorage2D(i.TEXTURE_CUBE_MAP,1,pt,it.width,it.height);else for(let bt=0;bt<6;bt++)e.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,0,pt,it.width,it.height,0,gt,dt,null)}else if(mt){Nt&&jt&&e.texStorage2D(i.TEXTURE_CUBE_MAP,Bt,pt,it.width,it.height);for(let bt=0;bt<6;bt++){Jt=ot[bt].mipmaps;for(let de=0;de<Jt.length;de++){let Ge=Jt[de];A.format!==Jn?gt!==null?Nt?ut&&e.compressedTexSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de,0,0,Ge.width,Ge.height,gt,Ge.data):e.compressedTexImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de,pt,Ge.width,Ge.height,0,Ge.data):zt("WebGLRenderer: Attempt to load unsupported compressed texture format in .setTextureCube()"):Nt?ut&&e.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de,0,0,Ge.width,Ge.height,gt,dt,Ge.data):e.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de,pt,Ge.width,Ge.height,0,gt,dt,Ge.data)}}}else{if(Jt=A.mipmaps,Nt&&jt){Jt.length>0&&Bt++;let bt=Yt(ot[0]);e.texStorage2D(i.TEXTURE_CUBE_MAP,Bt,pt,bt.width,bt.height)}for(let bt=0;bt<6;bt++)if(G){Nt?ut&&e.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,0,0,0,ot[bt].width,ot[bt].height,gt,dt,ot[bt].data):e.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,0,pt,ot[bt].width,ot[bt].height,0,gt,dt,ot[bt].data);for(let de=0;de<Jt.length;de++){let Ii=Jt[de].image[bt].image;Nt?ut&&e.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de+1,0,0,Ii.width,Ii.height,gt,dt,Ii.data):e.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de+1,pt,Ii.width,Ii.height,0,gt,dt,Ii.data)}}else{Nt?ut&&e.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,0,0,0,gt,dt,ot[bt]):e.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,0,pt,gt,dt,ot[bt]);for(let de=0;de<Jt.length;de++){let Ge=Jt[de];Nt?ut&&e.texSubImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de+1,0,0,gt,dt,Ge.image[bt]):e.texImage2D(i.TEXTURE_CUBE_MAP_POSITIVE_X+bt,de+1,pt,gt,dt,Ge.image[bt])}}}E(A)&&A.mipmapsAutoUpdate===!0&&M(i.TEXTURE_CUBE_MAP),ft.__version=ct.version,A.onUpdate&&A.onUpdate(A)}N.__version=A.version}function xe(N,A,K,ht,ct,ft){let vt=r.convert(K.format,K.colorSpace),st=r.convert(K.type),at=S(K.internalFormat,vt,st,K.normalized,K.colorSpace),mt=n.get(A),G=n.get(K);if(G.__renderTarget=A,!mt.__hasExternalTextures){let ot=Math.max(1,A.width>>ft),it=Math.max(1,A.height>>ft);ct===i.TEXTURE_3D||ct===i.TEXTURE_2D_ARRAY?e.texImage3D(ct,ft,at,ot,it,A.depth,0,vt,st,null):e.texImage2D(ct,ft,at,ot,it,0,vt,st,null)}e.bindFramebuffer(i.FRAMEBUFFER,N),St(A)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,ht,ct,G.__webglTexture,0,Ee(A)):(ct===i.TEXTURE_2D||ct>=i.TEXTURE_CUBE_MAP_POSITIVE_X&&ct<=i.TEXTURE_CUBE_MAP_NEGATIVE_Z)&&i.framebufferTexture2D(i.FRAMEBUFFER,ht,ct,G.__webglTexture,ft),e.bindFramebuffer(i.FRAMEBUFFER,null)}function mn(N,A,K){if(i.bindRenderbuffer(i.RENDERBUFFER,N),A.depthBuffer){let ht=A.depthTexture,ct=ht&&ht.isDepthTexture?ht.type:null,ft=x(A.stencilBuffer,ct),vt=A.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT;St(A)?o.renderbufferStorageMultisampleEXT(i.RENDERBUFFER,Ee(A),ft,A.width,A.height):K?i.renderbufferStorageMultisample(i.RENDERBUFFER,Ee(A),ft,A.width,A.height):i.renderbufferStorage(i.RENDERBUFFER,ft,A.width,A.height),i.framebufferRenderbuffer(i.FRAMEBUFFER,vt,i.RENDERBUFFER,N)}else{let ht=A.textures;for(let ct=0;ct<ht.length;ct++){let ft=ht[ct],vt=r.convert(ft.format,ft.colorSpace),st=r.convert(ft.type),at=S(ft.internalFormat,vt,st,ft.normalized,ft.colorSpace);St(A)?o.renderbufferStorageMultisampleEXT(i.RENDERBUFFER,Ee(A),at,A.width,A.height):K?i.renderbufferStorageMultisample(i.RENDERBUFFER,Ee(A),at,A.width,A.height):i.renderbufferStorage(i.RENDERBUFFER,at,A.width,A.height)}}i.bindRenderbuffer(i.RENDERBUFFER,null)}function Ie(N,A,K){let ht=A.isWebGLCubeRenderTarget===!0;if(e.bindFramebuffer(i.FRAMEBUFFER,N),!(A.depthTexture&&A.depthTexture.isDepthTexture))throw new Error("THREE.WebGLTextures: renderTarget.depthTexture must be an instance of THREE.DepthTexture.");let ct=n.get(A.depthTexture);ct.__renderTarget=A;let ft=ht?A.depthTexture.image[0]:A.depthTexture.image;(!ct.__webglTexture||ft.width!==A.width||ft.height!==A.height)&&(ft.width=A.width,ft.height=A.height,A.depthTexture.needsUpdate=!0),ht?et(A.depthTexture,0):V(A.depthTexture,0);let vt=ct.__webglTexture,st=Ee(A),at=ht?i.TEXTURE_CUBE_MAP_POSITIVE_X+K:i.TEXTURE_2D,mt=A.depthTexture.format===bi?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT;if(A.depthTexture.format===Si)St(A)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,mt,at,vt,0,st):i.framebufferTexture2D(i.FRAMEBUFFER,mt,at,vt,0);else if(A.depthTexture.format===bi)St(A)?o.framebufferTexture2DMultisampleEXT(i.FRAMEBUFFER,mt,at,vt,0,st):i.framebufferTexture2D(i.FRAMEBUFFER,mt,at,vt,0);else throw new Error("THREE.WebGLTextures: Unknown depthTexture format.")}function An(N){let A=n.get(N),K=N.isWebGLCubeRenderTarget===!0;if(A.__boundDepthTexture!==N.depthTexture){let ht=N.depthTexture;if(A.__depthDisposeCallback&&A.__depthDisposeCallback(),ht){let ct=()=>{delete A.__boundDepthTexture,delete A.__depthDisposeCallback,ht.removeEventListener("dispose",ct)};ht.addEventListener("dispose",ct),A.__depthDisposeCallback=ct}A.__boundDepthTexture=ht}if(N.depthTexture&&!A.__autoAllocateDepthBuffer)if(K)for(let ht=0;ht<6;ht++)Ie(A.__webglFramebuffer[ht],N,ht);else N.texture.mipmaps.length>0?Ie(A.__webglFramebuffer[0],N,0):Ie(A.__webglFramebuffer,N,0);else if(K){A.__webglDepthbuffer=[];for(let ht=0;ht<6;ht++)if(e.bindFramebuffer(i.FRAMEBUFFER,A.__webglFramebuffer[ht]),A.__webglDepthbuffer[ht]===void 0)A.__webglDepthbuffer[ht]=i.createRenderbuffer(),mn(A.__webglDepthbuffer[ht],N,!1);else{let ct=N.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,ft=A.__webglDepthbuffer[ht];i.bindRenderbuffer(i.RENDERBUFFER,ft),i.framebufferRenderbuffer(i.FRAMEBUFFER,ct,i.RENDERBUFFER,ft)}}else if(N.texture.mipmaps.length>0?e.bindFramebuffer(i.FRAMEBUFFER,A.__webglFramebuffer[0]):e.bindFramebuffer(i.FRAMEBUFFER,A.__webglFramebuffer),A.__webglDepthbuffer===void 0)A.__webglDepthbuffer=i.createRenderbuffer(),mn(A.__webglDepthbuffer,N,!1);else{let ct=N.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,ft=A.__webglDepthbuffer;i.bindRenderbuffer(i.RENDERBUFFER,ft),i.framebufferRenderbuffer(i.FRAMEBUFFER,ct,i.RENDERBUFFER,ft)}e.bindFramebuffer(i.FRAMEBUFFER,null)}function Rn(N,A,K){let ht=n.get(N);A!==void 0&&xe(ht.__webglFramebuffer,N,N.texture,i.COLOR_ATTACHMENT0,i.TEXTURE_2D,0),K!==void 0&&An(N)}function Cn(N){let A=N.texture,K=n.get(N),ht=n.get(A);N.addEventListener("dispose",L),b(N);let ct=N.textures,ft=N.isWebGLCubeRenderTarget===!0,vt=ct.length>1;if(vt||(ht.__webglTexture===void 0&&(ht.__webglTexture=i.createTexture()),ht.__version=A.version,a.memory.textures++),ft){K.__webglFramebuffer=[];for(let st=0;st<6;st++)if(A.mipmaps.length>0){K.__webglFramebuffer[st]=[];for(let at=0;at<A.mipmaps.length;at++)K.__webglFramebuffer[st][at]=i.createFramebuffer()}else K.__webglFramebuffer[st]=i.createFramebuffer()}else{if(A.mipmaps.length>0){K.__webglFramebuffer=[];for(let st=0;st<A.mipmaps.length;st++)K.__webglFramebuffer[st]=i.createFramebuffer()}else K.__webglFramebuffer=i.createFramebuffer();if(vt)for(let st=0,at=ct.length;st<at;st++){let mt=n.get(ct[st]);mt.__webglTexture===void 0&&(mt.__webglTexture=i.createTexture(),a.memory.textures++)}if(N.samples>0&&St(N)===!1){K.__webglMultisampledFramebuffer=i.createFramebuffer(),K.__webglColorRenderbuffer=[],e.bindFramebuffer(i.FRAMEBUFFER,K.__webglMultisampledFramebuffer);for(let st=0;st<ct.length;st++){let at=ct[st];K.__webglColorRenderbuffer[st]=i.createRenderbuffer(),i.bindRenderbuffer(i.RENDERBUFFER,K.__webglColorRenderbuffer[st]);let mt=r.convert(at.format,at.colorSpace),G=r.convert(at.type),ot=S(at.internalFormat,mt,G,at.normalized,at.colorSpace,N.isXRRenderTarget===!0),it=Ee(N);i.renderbufferStorageMultisample(i.RENDERBUFFER,it,ot,N.width,N.height),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+st,i.RENDERBUFFER,K.__webglColorRenderbuffer[st])}i.bindRenderbuffer(i.RENDERBUFFER,null),N.depthBuffer&&(K.__webglDepthRenderbuffer=i.createRenderbuffer(),mn(K.__webglDepthRenderbuffer,N,!0)),e.bindFramebuffer(i.FRAMEBUFFER,null)}}if(ft){e.bindTexture(i.TEXTURE_CUBE_MAP,ht.__webglTexture),Xt(i.TEXTURE_CUBE_MAP,A);for(let st=0;st<6;st++)if(A.mipmaps.length>0)for(let at=0;at<A.mipmaps.length;at++)xe(K.__webglFramebuffer[st][at],N,A,i.COLOR_ATTACHMENT0,i.TEXTURE_CUBE_MAP_POSITIVE_X+st,at);else xe(K.__webglFramebuffer[st],N,A,i.COLOR_ATTACHMENT0,i.TEXTURE_CUBE_MAP_POSITIVE_X+st,0);E(A)?M(i.TEXTURE_CUBE_MAP):A.mipmaps.length>0&&i.texParameteri(i.TEXTURE_CUBE_MAP,i.TEXTURE_MAX_LEVEL,A.mipmaps.length-1),e.unbindTexture()}else if(vt){for(let st=0,at=ct.length;st<at;st++){let mt=ct[st],G=n.get(mt),ot=i.TEXTURE_2D;(N.isWebGL3DRenderTarget||N.isWebGLArrayRenderTarget)&&(ot=N.isWebGL3DRenderTarget?i.TEXTURE_3D:i.TEXTURE_2D_ARRAY),e.bindTexture(ot,G.__webglTexture),Xt(ot,mt),xe(K.__webglFramebuffer,N,mt,i.COLOR_ATTACHMENT0+st,ot,0),E(mt)&&M(ot)}e.unbindTexture()}else{let st=i.TEXTURE_2D;if((N.isWebGL3DRenderTarget||N.isWebGLArrayRenderTarget)&&(st=N.isWebGL3DRenderTarget?i.TEXTURE_3D:i.TEXTURE_2D_ARRAY),e.bindTexture(st,ht.__webglTexture),Xt(st,A),A.mipmaps.length>0)for(let at=0;at<A.mipmaps.length;at++)xe(K.__webglFramebuffer[at],N,A,i.COLOR_ATTACHMENT0,st,at);else xe(K.__webglFramebuffer,N,A,i.COLOR_ATTACHMENT0,st,0);E(A)?M(st):A.mipmaps.length>0&&i.texParameteri(st,i.TEXTURE_MAX_LEVEL,A.mipmaps.length-1),e.unbindTexture()}N.depthBuffer&&An(N)}function Y(N){let A=N.textures;for(let K=0,ht=A.length;K<ht;K++){let ct=A[K];if(E(ct)&&ct.mipmapsAutoUpdate===!0){let ft=w(N),vt=n.get(ct).__webglTexture;e.bindTexture(ft,vt),M(ft),e.unbindTexture()}}}let Pn=[];function Se(N){if(N.samples>0){if(St(N)===!1){let A=N.textures,K=N.width,ht=N.height,ct=i.COLOR_BUFFER_BIT,ft=N.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT,vt=n.get(N),st=A.length>1;if(st)for(let mt=0;mt<A.length;mt++)e.bindFramebuffer(i.FRAMEBUFFER,vt.__webglMultisampledFramebuffer),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+mt,i.RENDERBUFFER,null),e.bindFramebuffer(i.FRAMEBUFFER,vt.__webglFramebuffer),i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0+mt,i.TEXTURE_2D,null,0);e.bindFramebuffer(i.READ_FRAMEBUFFER,vt.__webglMultisampledFramebuffer),N.texture.mipmaps.length>0?e.bindFramebuffer(i.DRAW_FRAMEBUFFER,vt.__webglFramebuffer[0]):e.bindFramebuffer(i.DRAW_FRAMEBUFFER,vt.__webglFramebuffer);for(let mt=0;mt<A.length;mt++){if(N.resolveDepthBuffer&&(N.depthBuffer&&(ct|=i.DEPTH_BUFFER_BIT),N.stencilBuffer&&N.resolveStencilBuffer&&(ct|=i.STENCIL_BUFFER_BIT)),st){i.framebufferRenderbuffer(i.READ_FRAMEBUFFER,i.COLOR_ATTACHMENT0,i.RENDERBUFFER,vt.__webglColorRenderbuffer[mt]);let G=n.get(A[mt]).__webglTexture;i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0,i.TEXTURE_2D,G,0)}i.blitFramebuffer(0,0,K,ht,0,0,K,ht,ct,i.NEAREST),c===!0&&(Pn.length=0,Pn.push(i.COLOR_ATTACHMENT0+mt),N.depthBuffer&&N.storeMultisampledDepthBuffer===!1&&Pn.push(ft),i.invalidateFramebuffer(i.READ_FRAMEBUFFER,Pn))}if(e.bindFramebuffer(i.READ_FRAMEBUFFER,null),e.bindFramebuffer(i.DRAW_FRAMEBUFFER,null),st)for(let mt=0;mt<A.length;mt++){e.bindFramebuffer(i.FRAMEBUFFER,vt.__webglMultisampledFramebuffer),i.framebufferRenderbuffer(i.FRAMEBUFFER,i.COLOR_ATTACHMENT0+mt,i.RENDERBUFFER,vt.__webglColorRenderbuffer[mt]);let G=n.get(A[mt]).__webglTexture;e.bindFramebuffer(i.FRAMEBUFFER,vt.__webglFramebuffer),i.framebufferTexture2D(i.DRAW_FRAMEBUFFER,i.COLOR_ATTACHMENT0+mt,i.TEXTURE_2D,G,0)}e.bindFramebuffer(i.DRAW_FRAMEBUFFER,vt.__webglMultisampledFramebuffer)}else if(N.depthBuffer&&N.storeMultisampledDepthBuffer===!1&&c){let A=N.stencilBuffer?i.DEPTH_STENCIL_ATTACHMENT:i.DEPTH_ATTACHMENT;i.invalidateFramebuffer(i.DRAW_FRAMEBUFFER,[A])}}}function Ee(N){return Math.min(s.maxSamples,N.samples)}function St(N){let A=n.get(N);return N.samples>0&&t.has("WEBGL_multisampled_render_to_texture")===!0&&A.__useRenderToTexture!==!1}function Fe(N){let A=a.render.frame;h.get(N)!==A&&(h.set(N,A),N.update())}function Gt(N,A){let K=N.colorSpace,ht=N.format,ct=N.type;return N.isCompressedTexture===!0||N.isVideoTexture===!0||K!==vr&&K!==Ti&&(re.getTransfer(K)===ue?(ht!==Jn||ct!==sn)&&zt("WebGLTextures: sRGB encoded textures have to use RGBAFormat and UnsignedByteType."):Wt("WebGLTextures: Unsupported texture color space:",K)),A}function Yt(N){return typeof HTMLImageElement<"u"&&N instanceof HTMLImageElement?(l.width=N.naturalWidth||N.width,l.height=N.naturalHeight||N.height):typeof VideoFrame<"u"&&N instanceof VideoFrame?(l.width=N.displayWidth,l.height=N.displayHeight):(l.width=N.width,l.height=N.height),l}this.allocateTextureUnit=H,this.resetTextureUnits=O,this.getTextureUnits=U,this.setTextureUnits=$,this.setTexture2D=V,this.setTexture2DArray=Q,this.setTexture3D=lt,this.setTextureCube=et,this.rebindTextures=Rn,this.setupRenderTarget=Cn,this.updateRenderTargetMipmap=Y,this.updateMultisampleRenderTarget=Se,this.setupDepthRenderbuffer=An,this.setupFrameBufferTexture=xe,this.useMultisampledRTT=St,this.dispose=B}function kx(i,t){function e(n,s=Ti){let r,a=re.getTransfer(s);if(n===sn)return i.UNSIGNED_BYTE;if(n===_o)return i.UNSIGNED_SHORT_4_4_4_4;if(n===vo)return i.UNSIGNED_SHORT_5_5_5_1;if(n===gl)return i.UNSIGNED_INT_5_9_9_9_REV;if(n===xl)return i.UNSIGNED_INT_10F_11F_11F_REV;if(n===pl)return i.BYTE;if(n===ml)return i.SHORT;if(n===$s)return i.UNSIGNED_SHORT;if(n===xo)return i.INT;if(n===$n)return i.UNSIGNED_INT;if(n===Fn)return i.FLOAT;if(n===Sn)return i.HALF_FLOAT;if(n===_l)return i.ALPHA;if(n===vl)return i.RGB;if(n===Jn)return i.RGBA;if(n===Si)return i.DEPTH_COMPONENT;if(n===bi)return i.DEPTH_STENCIL;if(n===Wi)return i.RED;if(n===yo)return i.RED_INTEGER;if(n===Xi)return i.RG;if(n===Mo)return i.RG_INTEGER;if(n===So)return i.RGBA_INTEGER;if(n===Gr||n===Vr||n===Wr||n===Xr)if(a===ue)if(r=t.get("WEBGL_compressed_texture_s3tc_srgb"),r!==null){if(n===Gr)return r.COMPRESSED_SRGB_S3TC_DXT1_EXT;if(n===Vr)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT1_EXT;if(n===Wr)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT3_EXT;if(n===Xr)return r.COMPRESSED_SRGB_ALPHA_S3TC_DXT5_EXT}else return null;else if(r=t.get("WEBGL_compressed_texture_s3tc"),r!==null){if(n===Gr)return r.COMPRESSED_RGB_S3TC_DXT1_EXT;if(n===Vr)return r.COMPRESSED_RGBA_S3TC_DXT1_EXT;if(n===Wr)return r.COMPRESSED_RGBA_S3TC_DXT3_EXT;if(n===Xr)return r.COMPRESSED_RGBA_S3TC_DXT5_EXT}else return null;if(n===Eo||n===wo||n===bo||n===To)if(r=t.get("WEBGL_compressed_texture_pvrtc"),r!==null){if(n===Eo)return r.COMPRESSED_RGB_PVRTC_4BPPV1_IMG;if(n===wo)return r.COMPRESSED_RGB_PVRTC_2BPPV1_IMG;if(n===bo)return r.COMPRESSED_RGBA_PVRTC_4BPPV1_IMG;if(n===To)return r.COMPRESSED_RGBA_PVRTC_2BPPV1_IMG}else return null;if(n===Ao||n===Ro||n===Co||n===Po||n===Io||n===qr||n===Lo)if(r=t.get("WEBGL_compressed_texture_etc"),r!==null){if(n===Ao||n===Ro)return a===ue?r.COMPRESSED_SRGB8_ETC2:r.COMPRESSED_RGB8_ETC2;if(n===Co)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ETC2_EAC:r.COMPRESSED_RGBA8_ETC2_EAC;if(n===Po)return r.COMPRESSED_R11_EAC;if(n===Io)return r.COMPRESSED_SIGNED_R11_EAC;if(n===qr)return r.COMPRESSED_RG11_EAC;if(n===Lo)return r.COMPRESSED_SIGNED_RG11_EAC}else return null;if(n===Do||n===No||n===Uo||n===Fo||n===Oo||n===Bo||n===zo||n===Ho||n===ko||n===Go||n===Vo||n===Wo||n===Xo||n===qo)if(r=t.get("WEBGL_compressed_texture_astc"),r!==null){if(n===Do)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_4x4_KHR:r.COMPRESSED_RGBA_ASTC_4x4_KHR;if(n===No)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_5x4_KHR:r.COMPRESSED_RGBA_ASTC_5x4_KHR;if(n===Uo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_5x5_KHR:r.COMPRESSED_RGBA_ASTC_5x5_KHR;if(n===Fo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_6x5_KHR:r.COMPRESSED_RGBA_ASTC_6x5_KHR;if(n===Oo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_6x6_KHR:r.COMPRESSED_RGBA_ASTC_6x6_KHR;if(n===Bo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x5_KHR:r.COMPRESSED_RGBA_ASTC_8x5_KHR;if(n===zo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x6_KHR:r.COMPRESSED_RGBA_ASTC_8x6_KHR;if(n===Ho)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_8x8_KHR:r.COMPRESSED_RGBA_ASTC_8x8_KHR;if(n===ko)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x5_KHR:r.COMPRESSED_RGBA_ASTC_10x5_KHR;if(n===Go)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x6_KHR:r.COMPRESSED_RGBA_ASTC_10x6_KHR;if(n===Vo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x8_KHR:r.COMPRESSED_RGBA_ASTC_10x8_KHR;if(n===Wo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_10x10_KHR:r.COMPRESSED_RGBA_ASTC_10x10_KHR;if(n===Xo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_12x10_KHR:r.COMPRESSED_RGBA_ASTC_12x10_KHR;if(n===qo)return a===ue?r.COMPRESSED_SRGB8_ALPHA8_ASTC_12x12_KHR:r.COMPRESSED_RGBA_ASTC_12x12_KHR}else return null;if(n===Yo||n===Zo||n===$o)if(r=t.get("EXT_texture_compression_bptc"),r!==null){if(n===Yo)return a===ue?r.COMPRESSED_SRGB_ALPHA_BPTC_UNORM_EXT:r.COMPRESSED_RGBA_BPTC_UNORM_EXT;if(n===Zo)return r.COMPRESSED_RGB_BPTC_SIGNED_FLOAT_EXT;if(n===$o)return r.COMPRESSED_RGB_BPTC_UNSIGNED_FLOAT_EXT}else return null;if(n===Jo||n===Ko||n===Yr||n===jo)if(r=t.get("EXT_texture_compression_rgtc"),r!==null){if(n===Jo)return r.COMPRESSED_RED_RGTC1_EXT;if(n===Ko)return r.COMPRESSED_SIGNED_RED_RGTC1_EXT;if(n===Yr)return r.COMPRESSED_RED_GREEN_RGTC2_EXT;if(n===jo)return r.COMPRESSED_SIGNED_RED_GREEN_RGTC2_EXT}else return null;return n===us?i.UNSIGNED_INT_24_8:i[n]!==void 0?i[n]:null}return{convert:e}}var Gx=`
void main() {

	gl_Position = vec4( position, 1.0 );

}`,Vx=`
uniform sampler2DArray depthColor;
uniform float depthWidth;
uniform float depthHeight;

void main() {

	vec2 coord = vec2( gl_FragCoord.x / depthWidth, gl_FragCoord.y / depthHeight );

	if ( coord.x >= 1.0 ) {

		gl_FragDepth = texture( depthColor, vec3( coord.x - 1.0, coord.y, 1 ) ).r;

	} else {

		gl_FragDepth = texture( depthColor, vec3( coord.x, coord.y, 0 ) ).r;

	}

}`,Hl=class{constructor(){this.texture=null,this.mesh=null,this.depthNear=0,this.depthFar=0}init(t,e){if(this.texture===null){let n=new Cr(t.texture);(t.depthNear!==e.depthNear||t.depthFar!==e.depthFar)&&(this.depthNear=t.depthNear,this.depthFar=t.depthFar),this.texture=n}}getMesh(t){if(this.texture!==null&&this.mesh===null){let e=t.cameras[0].viewport,n=new Re({vertexShader:Gx,fragmentShader:Vx,uniforms:{depthColor:{value:this.texture},depthWidth:{value:e.z},depthHeight:{value:e.w}}});this.mesh=new le(new zi(20,20),n)}return this.mesh}reset(){this.texture=null,this.mesh=null}getDepthTexture(){return this.texture}},kl=class extends ei{constructor(t,e){super();let n=this,s=null,r=1,a=null,o="local-floor",c=1,l=null,h=null,d=null,f=null,u=null,p=null,v=typeof XRWebGLBinding<"u",g=new Hl,m={},_=e.getContextAttributes(),E=null,M=null,w=[],S=[],x=new Ut,y=null,b=null,T=new ln;T.viewport=new ve;let R=new ln;R.viewport=new ve;let L=[T,R],F=new uo,I=null,B=null;this.cameraAutoUpdate=!0,this.enabled=!1,this.isPresenting=!1,this.getController=function(P){let V=w[P];return V===void 0&&(V=new ks,w[P]=V),V.getTargetRaySpace()},this.getControllerGrip=function(P){let V=w[P];return V===void 0&&(V=new ks,w[P]=V),V.getGripSpace()},this.getHand=function(P){let V=w[P];return V===void 0&&(V=new ks,w[P]=V),V.getHandSpace()};function q(P){let V=S.indexOf(P.inputSource);if(V===-1)return;let Q=w[V];Q!==void 0&&(Q.update(P.inputSource,P.frame,l||a),Q.dispatchEvent({type:P.type,data:P.inputSource}))}function X(){s.removeEventListener("select",q),s.removeEventListener("selectstart",q),s.removeEventListener("selectend",q),s.removeEventListener("squeeze",q),s.removeEventListener("squeezestart",q),s.removeEventListener("squeezeend",q),s.removeEventListener("end",X),s.removeEventListener("inputsourceschange",Z);for(let P=0;P<w.length;P++){let V=S[P];V!==null&&(S[P]=null,w[P].disconnect(V))}I=null,B=null,g.reset();for(let P in m)delete m[P];if(t.setRenderTarget(E),u=null,f=null,d=null,s=null,M=null,H.stop(),n.isPresenting=!1,t.setPixelRatio(y),t.setSize(x.width,x.height,!1),b!==null){let P=b.camera;P.fov=b.fov,P.zoom=b.zoom,P.updateProjectionMatrix(),b=null}n.dispatchEvent({type:"sessionend"})}this.setFramebufferScaleFactor=function(P){r=P,n.isPresenting===!0&&zt("WebXRManager: Cannot change framebuffer scale while presenting.")},this.setReferenceSpaceType=function(P){o=P,n.isPresenting===!0&&zt("WebXRManager: Cannot change reference space type while presenting.")},this.getReferenceSpace=function(){return l||a},this.setReferenceSpace=function(P){l=P},this.getBaseLayer=function(){return f!==null?f:u},this.getBinding=function(){return d===null&&v&&(d=new XRWebGLBinding(s,e)),d},this.getFrame=function(){return p},this.getSession=function(){return s},this.setSession=async function(P){if(s=P,s!==null){if(E=t.getRenderTarget(),s.addEventListener("select",q),s.addEventListener("selectstart",q),s.addEventListener("selectend",q),s.addEventListener("squeeze",q),s.addEventListener("squeezestart",q),s.addEventListener("squeezeend",q),s.addEventListener("end",X),s.addEventListener("inputsourceschange",Z),_.xrCompatible!==!0&&await e.makeXRCompatible(),y=t.getPixelRatio(),t.getSize(x),v&&"createProjectionLayer"in XRWebGLBinding.prototype){let Q=null,lt=null,et=null;_.depth&&(et=_.stencil?e.DEPTH24_STENCIL8:e.DEPTH_COMPONENT24,Q=_.stencil?bi:Si,lt=_.stencil?us:$n);let wt={colorFormat:e.RGBA8,depthFormat:et,scaleFactor:r};d=this.getBinding(),f=d.createProjectionLayer(wt),s.updateRenderState({layers:[f]}),t.setPixelRatio(1),t.setSize(f.textureWidth,f.textureHeight,!1),M=new vn(f.textureWidth,f.textureHeight,{format:Jn,type:sn,depthTexture:new wi(f.textureWidth,f.textureHeight,lt,void 0,void 0,void 0,void 0,void 0,void 0,Q),stencilBuffer:_.stencil,colorSpace:t.outputColorSpace,samples:_.antialias?4:0,resolveDepthBuffer:f.ignoreDepthValues===!1,resolveStencilBuffer:f.ignoreDepthValues===!1,storeMultisampledDepthBuffer:f.ignoreDepthValues===!1,storeMultisampledStencilBuffer:f.ignoreDepthValues===!1})}else{let Q={antialias:_.antialias,alpha:!0,depth:_.depth,stencil:_.stencil,framebufferScaleFactor:r};u=new XRWebGLLayer(s,e,Q),s.updateRenderState({baseLayer:u}),t.setPixelRatio(1),t.setSize(u.framebufferWidth,u.framebufferHeight,!1),M=new vn(u.framebufferWidth,u.framebufferHeight,{format:Jn,type:sn,colorSpace:t.outputColorSpace,stencilBuffer:_.stencil,resolveDepthBuffer:u.ignoreDepthValues===!1,resolveStencilBuffer:u.ignoreDepthValues===!1,storeMultisampledDepthBuffer:u.ignoreDepthValues===!1,storeMultisampledStencilBuffer:u.ignoreDepthValues===!1})}M.isXRRenderTarget=!0,this.setFoveation(c),l=null,a=await s.requestReferenceSpace(o),H.setContext(s),H.start(),n.isPresenting=!0,n.dispatchEvent({type:"sessionstart"})}},this.getEnvironmentBlendMode=function(){if(s!==null)return s.environmentBlendMode},this.getDepthTexture=function(){return g.getDepthTexture()};function Z(P){for(let V=0;V<P.removed.length;V++){let Q=P.removed[V],lt=S.indexOf(Q);lt>=0&&(S[lt]=null,w[lt].disconnect(Q))}for(let V=0;V<P.added.length;V++){let Q=P.added[V],lt=S.indexOf(Q);if(lt===-1){for(let wt=0;wt<w.length;wt++)if(wt>=S.length){S.push(Q),lt=wt;break}else if(S[wt]===null){S[wt]=Q,lt=wt;break}if(lt===-1)break}let et=w[lt];et&&et.connect(Q)}}function D(P,V){V===null?P.matrixWorld.copy(P.matrix):P.matrixWorld.multiplyMatrices(V.matrixWorld,P.matrix),P.matrixWorldInverse.copy(P.matrixWorld).invert()}this.updateCamera=function(P){if(s===null)return;let V=P.near,Q=P.far;g.texture!==null&&(g.depthNear>0&&(V=g.depthNear),g.depthFar>0&&(Q=g.depthFar)),F.near=R.near=T.near=V,F.far=R.far=T.far=Q,(I!==F.near||B!==F.far)&&(s.updateRenderState({depthNear:F.near,depthFar:F.far}),I=F.near,B=F.far),F.layers.mask=P.layers.mask|6,T.layers.mask=F.layers.mask&-5,R.layers.mask=F.layers.mask&-3;let lt=P.parent,et=F.cameras;D(F,lt);for(let wt=0;wt<et.length;wt++)D(et[wt],lt);F.projectionMatrix.copy(T.projectionMatrix),F.projectionMatrixInverse.copy(T.projectionMatrixInverse),b===null&&P.isPerspectiveCamera&&(b={camera:P,fov:P.fov,zoom:P.zoom}),O(P,F,lt)};function O(P,V,Q){Q===null?P.matrix.copy(V.matrixWorld):(P.matrix.copy(Q.matrixWorld),P.matrix.invert(),P.matrix.multiply(V.matrixWorld)),P.matrix.decompose(P.position,P.quaternion,P.scale),P.updateMatrixWorld(!0),P.projectionMatrix.copy(V.projectionMatrix),P.projectionMatrixInverse.copy(V.projectionMatrixInverse),P.isPerspectiveCamera&&(P.fov=Bs*2*Math.atan(1/P.projectionMatrix.elements[5]),P.zoom=1)}this.getCamera=function(){return F},this.getFoveation=function(){if(!(f===null&&u===null))return c},this.setFoveation=function(P){c=P,f!==null&&(f.fixedFoveation=P),u!==null&&u.fixedFoveation!==void 0&&(u.fixedFoveation=P)},this.hasDepthSensing=function(){return g.texture!==null},this.getDepthSensingMesh=function(){return g.getMesh(F)},this.getCameraTexture=function(P){return m[P]};let U=null;function $(P,V){if(h=V.getViewerPose(l||a),p=V,h!==null){let Q=h.views;u!==null&&(t.setRenderTargetFramebuffer(M,u.framebuffer),t.setRenderTarget(M));let lt=!1;Q.length!==F.cameras.length&&(F.cameras.length=0,lt=!0);for(let Ct=0;Ct<Q.length;Ct++){let Xt=Q[Ct],ee=null;if(u!==null)ee=u.getViewport(Xt);else{let Ce=d.getViewSubImage(f,Xt);ee=Ce.viewport,Ct===0&&(t.setRenderTargetTextures(M,Ce.colorTexture,Ce.depthStencilTexture),t.setRenderTarget(M))}let Ht=L[Ct];Ht===void 0&&(Ht=new ln,Ht.layers.enable(Ct),Ht.viewport=new ve,L[Ct]=Ht),Ht.matrix.fromArray(Xt.transform.matrix),Ht.matrix.decompose(Ht.position,Ht.quaternion,Ht.scale),Ht.projectionMatrix.fromArray(Xt.projectionMatrix),Ht.projectionMatrixInverse.copy(Ht.projectionMatrix).invert(),Ht.viewport.set(ee.x,ee.y,ee.width,ee.height),Ct===0&&(F.matrix.copy(Ht.matrix),F.matrix.decompose(F.position,F.quaternion,F.scale)),lt===!0&&F.cameras.push(Ht)}let et=s.enabledFeatures;if(et&&et.includes("depth-sensing")&&s.depthUsage=="gpu-optimized"&&v){d=n.getBinding();let Ct=d.getDepthInformation(Q[0]);Ct&&Ct.isValid&&Ct.texture&&g.init(Ct,s.renderState)}if(et&&et.includes("camera-access")&&v){t.state.unbindTexture(),d=n.getBinding();for(let Ct=0;Ct<Q.length;Ct++){let Xt=Q[Ct].camera;if(Xt){let ee=m[Xt];ee||(ee=new Cr,m[Xt]=ee);let Ht=d.getCameraImage(Xt);ee.sourceTexture=Ht}}}}for(let Q=0;Q<w.length;Q++){let lt=S[Q],et=w[Q];lt!==null&&et!==void 0&&et.update(lt,V,l||a)}U&&U(P,V),V.detectedPlanes&&n.dispatchEvent({type:"planesdetected",data:V}),p=null}let H=new ad;H.setAnimationLoop($),this.setAnimationLoop=function(P){U=P},this.dispose=function(){}}},Wx=new Vt,gd=new kt;gd.set(-1,0,0,0,1,0,0,0,1);function Xx(i,t){function e(g,m){g.matrixAutoUpdate===!0&&g.updateMatrix(),m.value.copy(g.matrix)}function n(g,m){m.color.getRGB(g.fogColor.value,Rl(i)),m.isFog?(g.fogNear.value=m.near,g.fogFar.value=m.far):m.isFogExp2&&(g.fogDensity.value=m.density)}function s(g,m,_,E,M){m.isNodeMaterial?m.uniformsNeedUpdate=!1:m.isMeshBasicMaterial?r(g,m):m.isMeshLambertMaterial?(r(g,m),m.envMap&&(g.envMapIntensity.value=m.envMapIntensity)):m.isMeshToonMaterial?(r(g,m),d(g,m)):m.isMeshPhongMaterial?(r(g,m),h(g,m),m.envMap&&(g.envMapIntensity.value=m.envMapIntensity)):m.isMeshStandardMaterial?(r(g,m),f(g,m),m.isMeshPhysicalMaterial&&u(g,m,M)):m.isMeshMatcapMaterial?(r(g,m),p(g,m)):m.isMeshDepthMaterial?r(g,m):m.isMeshDistanceMaterial?(r(g,m),v(g,m)):m.isMeshNormalMaterial?r(g,m):m.isLineBasicMaterial?(a(g,m),m.isLineDashedMaterial&&o(g,m)):m.isPointsMaterial?c(g,m,_,E):m.isSpriteMaterial?l(g,m):m.isShadowMaterial?(g.color.value.copy(m.color),g.opacity.value=m.opacity):m.isShaderMaterial&&(m.uniformsNeedUpdate=!1)}function r(g,m){g.opacity.value=m.opacity,m.color&&g.diffuse.value.copy(m.color),m.emissive&&g.emissive.value.copy(m.emissive).multiplyScalar(m.emissiveIntensity),m.map&&(g.map.value=m.map,e(m.map,g.mapTransform)),m.alphaMap&&(g.alphaMap.value=m.alphaMap,e(m.alphaMap,g.alphaMapTransform)),m.bumpMap&&(g.bumpMap.value=m.bumpMap,e(m.bumpMap,g.bumpMapTransform),g.bumpScale.value=m.bumpScale,m.side===$e&&(g.bumpScale.value*=-1)),m.normalMap&&(g.normalMap.value=m.normalMap,e(m.normalMap,g.normalMapTransform),g.normalScale.value.copy(m.normalScale),m.side===$e&&g.normalScale.value.negate()),m.displacementMap&&(g.displacementMap.value=m.displacementMap,e(m.displacementMap,g.displacementMapTransform),g.displacementScale.value=m.displacementScale,g.displacementBias.value=m.displacementBias),m.emissiveMap&&(g.emissiveMap.value=m.emissiveMap,e(m.emissiveMap,g.emissiveMapTransform)),m.specularMap&&(g.specularMap.value=m.specularMap,e(m.specularMap,g.specularMapTransform)),m.alphaTest>0&&(g.alphaTest.value=m.alphaTest);let _=t.get(m),E=_.envMap,M=_.envMapRotation;E&&(g.envMap.value=E,g.envMapRotation.value.setFromMatrix4(Wx.makeRotationFromEuler(M)).transpose(),E.isCubeTexture&&E.isRenderTargetTexture===!1&&g.envMapRotation.value.premultiply(gd),g.reflectivity.value=m.reflectivity,g.ior.value=m.ior,g.refractionRatio.value=m.refractionRatio),m.lightMap&&(g.lightMap.value=m.lightMap,g.lightMapIntensity.value=m.lightMapIntensity,e(m.lightMap,g.lightMapTransform)),m.aoMap&&(g.aoMap.value=m.aoMap,g.aoMapIntensity.value=m.aoMapIntensity,e(m.aoMap,g.aoMapTransform))}function a(g,m){g.diffuse.value.copy(m.color),g.opacity.value=m.opacity,m.map&&(g.map.value=m.map,e(m.map,g.mapTransform))}function o(g,m){g.dashSize.value=m.dashSize,g.totalSize.value=m.dashSize+m.gapSize,g.scale.value=m.scale}function c(g,m,_,E){g.diffuse.value.copy(m.color),g.opacity.value=m.opacity,g.size.value=m.size*_,g.scale.value=E*.5,m.map&&(g.map.value=m.map,e(m.map,g.uvTransform)),m.alphaMap&&(g.alphaMap.value=m.alphaMap,e(m.alphaMap,g.alphaMapTransform)),m.alphaTest>0&&(g.alphaTest.value=m.alphaTest)}function l(g,m){g.diffuse.value.copy(m.color),g.opacity.value=m.opacity,g.rotation.value=m.rotation,m.map&&(g.map.value=m.map,e(m.map,g.mapTransform)),m.alphaMap&&(g.alphaMap.value=m.alphaMap,e(m.alphaMap,g.alphaMapTransform)),m.alphaTest>0&&(g.alphaTest.value=m.alphaTest)}function h(g,m){g.specular.value.copy(m.specular),g.shininess.value=Math.max(m.shininess,1e-4)}function d(g,m){m.gradientMap&&(g.gradientMap.value=m.gradientMap)}function f(g,m){g.metalness.value=m.metalness,m.metalnessMap&&(g.metalnessMap.value=m.metalnessMap,e(m.metalnessMap,g.metalnessMapTransform)),g.roughness.value=m.roughness,m.roughnessMap&&(g.roughnessMap.value=m.roughnessMap,e(m.roughnessMap,g.roughnessMapTransform)),m.envMap&&(g.envMapIntensity.value=m.envMapIntensity)}function u(g,m,_){g.ior.value=m.ior,m.diffuseRoughness>0&&(g.diffuseRoughness.value=m.diffuseRoughness,m.diffuseRoughnessMap&&(g.diffuseRoughnessMap.value=m.diffuseRoughnessMap,e(m.diffuseRoughnessMap,g.diffuseRoughnessMapTransform))),m.sheen>0&&(g.sheenColor.value.copy(m.sheenColor).multiplyScalar(m.sheen),g.sheenRoughness.value=m.sheenRoughness,m.sheenColorMap&&(g.sheenColorMap.value=m.sheenColorMap,e(m.sheenColorMap,g.sheenColorMapTransform)),m.sheenRoughnessMap&&(g.sheenRoughnessMap.value=m.sheenRoughnessMap,e(m.sheenRoughnessMap,g.sheenRoughnessMapTransform))),m.clearcoat>0&&(g.clearcoat.value=m.clearcoat,g.clearcoatRoughness.value=m.clearcoatRoughness,m.clearcoatMap&&(g.clearcoatMap.value=m.clearcoatMap,e(m.clearcoatMap,g.clearcoatMapTransform)),m.clearcoatRoughnessMap&&(g.clearcoatRoughnessMap.value=m.clearcoatRoughnessMap,e(m.clearcoatRoughnessMap,g.clearcoatRoughnessMapTransform)),m.clearcoatNormalMap&&(g.clearcoatNormalMap.value=m.clearcoatNormalMap,e(m.clearcoatNormalMap,g.clearcoatNormalMapTransform),g.clearcoatNormalScale.value.copy(m.clearcoatNormalScale),m.side===$e&&g.clearcoatNormalScale.value.negate())),m.dispersion>0&&(g.dispersion.value=m.dispersion),m.retroreflectivity>0&&(g.retroreflectivity.value=m.retroreflectivity),m.iridescence>0&&(g.iridescence.value=m.iridescence,g.iridescenceIOR.value=m.iridescenceIOR,g.iridescenceThicknessMinimum.value=m.iridescenceThicknessMinimum,g.iridescenceThicknessMaximum.value=m.iridescenceThicknessMaximum,m.iridescenceMap&&(g.iridescenceMap.value=m.iridescenceMap,e(m.iridescenceMap,g.iridescenceMapTransform)),m.iridescenceThicknessMap&&(g.iridescenceThicknessMap.value=m.iridescenceThicknessMap,e(m.iridescenceThicknessMap,g.iridescenceThicknessMapTransform))),m.transmission>0&&(g.transmission.value=m.transmission,g.transmissionSamplerMap.value=_.texture,g.transmissionSamplerSize.value.set(_.width,_.height),m.transmissionMap&&(g.transmissionMap.value=m.transmissionMap,e(m.transmissionMap,g.transmissionMapTransform)),g.thickness.value=m.thickness,m.thicknessMap&&(g.thicknessMap.value=m.thicknessMap,e(m.thicknessMap,g.thicknessMapTransform)),g.attenuationDistance.value=m.attenuationDistance,g.attenuationColor.value.copy(m.attenuationColor)),m.anisotropy>0&&(g.anisotropyVector.value.set(m.anisotropy*Math.cos(m.anisotropyRotation),m.anisotropy*Math.sin(m.anisotropyRotation)),m.anisotropyMap&&(g.anisotropyMap.value=m.anisotropyMap,e(m.anisotropyMap,g.anisotropyMapTransform))),g.specularIntensity.value=m.specularIntensity,g.specularColor.value.copy(m.specularColor),m.specularColorMap&&(g.specularColorMap.value=m.specularColorMap,e(m.specularColorMap,g.specularColorMapTransform)),m.specularIntensityMap&&(g.specularIntensityMap.value=m.specularIntensityMap,e(m.specularIntensityMap,g.specularIntensityMapTransform))}function p(g,m){m.matcap&&(g.matcap.value=m.matcap)}function v(g,m){let _=t.get(m).light;g.referencePosition.value.setFromMatrixPosition(_.matrixWorld),g.nearDistance.value=_.shadow.camera.near,g.farDistance.value=_.shadow.camera.far}return{refreshFogUniforms:n,refreshMaterialUniforms:s}}function qx(i,t,e,n){let s={},r={};function a(_,E){let M=E.program;n.uniformBlockBinding(_,M,s[_.id])}function o(_,E){let M=s[_.id];M===void 0&&(p(_),M=c(_),s[_.id]=M,_.addEventListener("dispose",g));let w=E.program;n.updateUBOMapping(_,w);let S=t.render.frame;r[_.id]!==S&&(l(_),r[_.id]=S)}function c(_){let E=i.createBuffer(),M=_.__size,w=_.usage;return i.bindBuffer(i.UNIFORM_BUFFER,E),i.bufferData(i.UNIFORM_BUFFER,M,w),i.bindBuffer(i.UNIFORM_BUFFER,null),E}function l(_){let E=s[_.id],M=_.uniforms,w=_.__cache;i.bindBuffer(i.UNIFORM_BUFFER,E);for(let S=0,x=M.length;S<x;S++){let y=M[S];if(Array.isArray(y))for(let b=0,T=y.length;b<T;b++)h(y[b],S,b,w);else h(y,S,0,w)}i.bindBuffer(i.UNIFORM_BUFFER,null)}function h(_,E,M,w){if(f(_,E,M,w)===!0){let S=_.__offset,x=_.value;if(Array.isArray(x)){let y=0;for(let b=0;b<x.length;b++){let T=x[b],R=v(T,!0);d(T,_.__data,y),y+=R.storage/Float32Array.BYTES_PER_ELEMENT}}else d(x,_.__data,0);i.bufferSubData(i.UNIFORM_BUFFER,S,_.__data)}}function d(_,E,M){typeof _=="number"||typeof _=="boolean"?E[M]=_:_.isMatrix3?(E[M]=_.elements[0],E[M+1]=_.elements[1],E[M+2]=_.elements[2],E[M+3]=0,E[M+4]=_.elements[3],E[M+5]=_.elements[4],E[M+6]=_.elements[5],E[M+7]=0,E[M+8]=_.elements[6],E[M+9]=_.elements[7],E[M+10]=_.elements[8],E[M+11]=0):ArrayBuffer.isView(_)?E.set(_.subarray(0,E.length-M),M):_.toArray(E,M)}function f(_,E,M,w){let S=_.value,x=E+"_"+M;if(Array.isArray(S)){w[x]===void 0&&(w[x]=[]);let y=w[x],b=!1;for(let T=0;T<S.length;T++)u(S[T],y,T)===!0&&(b=!0);return b}return u(S,w,x)}function u(_,E,M){if(E[M]===void 0)return typeof _=="number"||typeof _=="boolean"?E[M]=_:ArrayBuffer.isView(_)?E[M]=_.slice():E[M]=_.clone(),!0;{let w=E[M];if(typeof _=="number"||typeof _=="boolean"){if(w!==_)return E[M]=_,!0}else{if(ArrayBuffer.isView(_))return!0;if(w.equals(_)===!1)return w.copy(_),!0}}return!1}function p(_){let E=_.uniforms,M=0,w=16;for(let x=0,y=E.length;x<y;x++){let b=Array.isArray(E[x])?E[x]:[E[x]];for(let T=0,R=b.length;T<R;T++){let L=b[T],F=Array.isArray(L.value)?L.value:[L.value],I=Array.isArray(E[x])||Array.isArray(L.value),B=M;for(let X=0,Z=F.length;X<Z;X++){let D=F[X],O=v(D,I),U=M%w,$=U%O.boundary,H=U+$;M+=$,H!==0&&w-H<O.storage&&(M+=w-H),X===0&&(B=M),M+=O.storage}let q=L.type==="int"?Int32Array:L.type==="uint"?Uint32Array:Float32Array;L.__data=new q((M-B)/Float32Array.BYTES_PER_ELEMENT),L.__offset=B}}let S=M%w;return S>0&&(M+=w-S),_.__size=M,_.__cache={},this}function v(_,E){let M={boundary:0,storage:0};return typeof _=="number"||typeof _=="boolean"?(M.boundary=4,M.storage=4):_.isVector2?(M.boundary=8,M.storage=8):_.isVector3||_.isColor?(M.boundary=16,M.storage=12):_.isVector4?(M.boundary=16,M.storage=16):_.isMatrix3?(M.boundary=16,M.storage=48):_.isMatrix4?(M.boundary=16,M.storage=64):_.isTexture?zt("WebGLRenderer: Texture samplers can not be part of an uniforms group."):ArrayBuffer.isView(_)?(M.boundary=16,M.storage=_.byteLength):zt("WebGLRenderer: Unsupported uniform value type.",_),E===!0&&(M.boundary=16,M.storage=Math.ceil(M.storage/16)*16),M}function g(_){let E=_.target;E.removeEventListener("dispose",g),i.deleteBuffer(s[E.id]),delete s[E.id],delete r[E.id]}function m(){for(let _ in s)i.deleteBuffer(s[_]);s={},r={}}return{bind:a,update:o,dispose:m}}var Yx=new Uint16Array([12469,15057,12620,14925,13266,14620,13807,14376,14323,13990,14545,13625,14713,13328,14840,12882,14931,12528,14996,12233,15039,11829,15066,11525,15080,11295,15085,10976,15082,10705,15073,10495,13880,14564,13898,14542,13977,14430,14158,14124,14393,13732,14556,13410,14702,12996,14814,12596,14891,12291,14937,11834,14957,11489,14958,11194,14943,10803,14921,10506,14893,10278,14858,9960,14484,14039,14487,14025,14499,13941,14524,13740,14574,13468,14654,13106,14743,12678,14818,12344,14867,11893,14889,11509,14893,11180,14881,10751,14852,10428,14812,10128,14765,9754,14712,9466,14764,13480,14764,13475,14766,13440,14766,13347,14769,13070,14786,12713,14816,12387,14844,11957,14860,11549,14868,11215,14855,10751,14825,10403,14782,10044,14729,9651,14666,9352,14599,9029,14967,12835,14966,12831,14963,12804,14954,12723,14936,12564,14917,12347,14900,11958,14886,11569,14878,11247,14859,10765,14828,10401,14784,10011,14727,9600,14660,9289,14586,8893,14508,8533,15111,12234,15110,12234,15104,12216,15092,12156,15067,12010,15028,11776,14981,11500,14942,11205,14902,10752,14861,10393,14812,9991,14752,9570,14682,9252,14603,8808,14519,8445,14431,8145,15209,11449,15208,11451,15202,11451,15190,11438,15163,11384,15117,11274,15055,10979,14994,10648,14932,10343,14871,9936,14803,9532,14729,9218,14645,8742,14556,8381,14461,8020,14365,7603,15273,10603,15272,10607,15267,10619,15256,10631,15231,10614,15182,10535,15118,10389,15042,10167,14963,9787,14883,9447,14800,9115,14710,8665,14615,8318,14514,7911,14411,7507,14279,7198,15314,9675,15313,9683,15309,9712,15298,9759,15277,9797,15229,9773,15166,9668,15084,9487,14995,9274,14898,8910,14800,8539,14697,8234,14590,7790,14479,7409,14367,7067,14178,6621,15337,8619,15337,8631,15333,8677,15325,8769,15305,8871,15264,8940,15202,8909,15119,8775,15022,8565,14916,8328,14804,8009,14688,7614,14569,7287,14448,6888,14321,6483,14088,6171,15350,7402,15350,7419,15347,7480,15340,7613,15322,7804,15287,7973,15229,8057,15148,8012,15046,7846,14933,7611,14810,7357,14682,7069,14552,6656,14421,6316,14251,5948,14007,5528,15356,5942,15356,5977,15353,6119,15348,6294,15332,6551,15302,6824,15249,7044,15171,7122,15070,7050,14949,6861,14818,6611,14679,6349,14538,6067,14398,5651,14189,5311,13935,4958,15359,4123,15359,4153,15356,4296,15353,4646,15338,5160,15311,5508,15263,5829,15188,6042,15088,6094,14966,6001,14826,5796,14678,5543,14527,5287,14377,4985,14133,4586,13869,4257,15360,1563,15360,1642,15358,2076,15354,2636,15341,3350,15317,4019,15273,4429,15203,4732,15105,4911,14981,4932,14836,4818,14679,4621,14517,4386,14359,4156,14083,3795,13808,3437,15360,122,15360,137,15358,285,15355,636,15344,1274,15322,2177,15281,2765,15215,3223,15120,3451,14995,3569,14846,3567,14681,3466,14511,3305,14344,3121,14037,2800,13753,2467,15360,0,15360,1,15359,21,15355,89,15346,253,15325,479,15287,796,15225,1148,15133,1492,15008,1749,14856,1882,14685,1886,14506,1783,14324,1608,13996,1398,13702,1183]),li=null;function Zx(){return li===null&&(li=new Ei(Yx,16,16,Xi,Sn),li.name="DFG_LUT",li.minFilter=Ue,li.magFilter=Ue,li.wrapS=Ln,li.wrapT=Ln,li.generateMipmaps=!1,li.needsUpdate=!0),li}var ic=class{constructor(t={}){let{canvas:e=Pu(),context:n=null,depth:s=!0,stencil:r=!1,alpha:a=!1,antialias:o=!1,premultipliedAlpha:c=!0,preserveDrawingBuffer:l=!1,powerPreference:h="default",failIfMajorPerformanceCaveat:d=!1,reversedDepthBuffer:f=!1,outputBufferType:u=sn}=t;this.isWebGLRenderer=!0;let p;if(n!==null){if(typeof WebGLRenderingContext<"u"&&n instanceof WebGLRenderingContext)throw new Error("THREE.WebGLRenderer: WebGL 1 is not supported since r163.");p=n.getContextAttributes().alpha}else p=a;let v=u,g=new Set([So,Mo,yo]),m=new Set([sn,$n,$s,us,_o,vo]),_=new Uint32Array(4),E=new Int32Array(4),M={textures:[],min:[],max:[],resolution:[]},w=null,S=null,x=[],y=[],b=null;this.domElement=e,this.debug={checkShaderErrors:!0,diagnostics:{keywords:!1},onShaderError:null},this.autoClear=!0,this.autoClearColor=!0,this.autoClearDepth=!0,this.autoClearStencil=!0,this.sortObjects=!0,this.clippingPlanes=[],this.localClippingEnabled=!1,this.toneMapping=oi,this.toneMappingExposure=1,this.transmissionResolutionScale=1;let T=this,R=!1,L=null,F=null,I=null,B=null;this._outputColorSpace=Oe;let q=0,X=0,Z=null,D=-1,O=null,U=new ve,$=new ve,H=null,P=new Lt(0),V=0,Q=e.width,lt=e.height,et=1,wt=null,Ot=null,Ct=new ve(0,0,Q,lt),Xt=new ve(0,0,Q,lt),ee=!1,Ht=new ri,Ce=new Ya,fe=!1,Je=!1,xe=new Vt,mn=new k,Ie=new ve,An={background:null,fog:null,environment:null,overrideMaterial:null,isScene:!0},Rn=!1;function Cn(){return Z===null?et:1}let Y=n;function Pn(C,W){return e.getContext(C,W)}let Se,Ee,St,Fe,Gt,Yt,N,A,K,ht,ct,ft,vt,st,at,mt,G,ot,it,gt,dt,pt,Nt;try{let C={alpha:!0,depth:s,stencil:r,antialias:o,premultipliedAlpha:c,preserveDrawingBuffer:l,powerPreference:h,failIfMajorPerformanceCaveat:d};if("setAttribute"in e&&e.setAttribute("data-engine",`three.js r${"187"}`),e.addEventListener("webglcontextlost",Bt,!1),e.addEventListener("webglcontextrestored",Jt,!1),e.addEventListener("webglcontextcreationerror",bt,!1),Y===null){let W="webgl2";if(Y=Pn(W,C),Y===null)throw Pn(W)?new Error("THREE.WebGLRenderer: Error creating WebGL context with your selected attributes."):new Error("THREE.WebGLRenderer: Error creating WebGL context.")}jt()}catch(C){throw e.removeEventListener("webglcontextlost",Bt,!1),e.removeEventListener("webglcontextrestored",Jt,!1),e.removeEventListener("webglcontextcreationerror",bt,!1),Wt("WebGLRenderer: "+C.message),C}function jt(){Se=new rg(Y),Se.init(),dt=new kx(Y,Se),Ee=new Zm(Y,Se,t,dt),St=new zx(Y,Se),Ee.reversedDepthBuffer&&f&&St.buffers.depth.setReversed(!0),F=Y.createFramebuffer(),I=Y.createFramebuffer(),B=Y.createFramebuffer(),Fe=new cg(Y),Gt=new bx,Yt=new Hx(Y,Se,St,Gt,Ee,dt,Fe),N=new sg(T),A=new hp(Y),pt=new qm(Y,A),K=new ag(Y,A,Fe,pt),ht=new hg(Y,K,A,pt,Fe),ot=new lg(Y,Ee,Yt),at=new $m(Gt),ct=new wx(T,N,Se,Ee,pt,at),ft=new Xx(T,Gt),vt=new Ax,st=new Dx(Se),G=new Xm(T,N,St,ht,p,c),mt=new Bx(T,ht,Ee),Nt=new qx(Y,Fe,Ee,St),it=new Ym(Y,Se,Fe),gt=new og(Y,Se,Fe),Fe.programs=ct.programs,T.capabilities=Ee,T.extensions=Se,T.properties=Gt,T.renderLists=vt,T.shadowMap=mt,T.state=St,T.info=Fe}v!==sn&&(b=new dg(v,e.width,e.height,o,s,r));let ut=new kl(T,Y);this.xr=ut,this.getContext=function(){return Y},this.getContextAttributes=function(){return Y.getContextAttributes()},this.forceContextLoss=function(){let C=Se.get("WEBGL_lose_context");C&&C.loseContext()},this.forceContextRestore=function(){let C=Se.get("WEBGL_lose_context");C&&C.restoreContext()},this.getPixelRatio=function(){return et},this.setPixelRatio=function(C){C!==void 0&&(et=C,this.setSize(Q,lt,!1))},this.getSize=function(C){return C.set(Q,lt)},this.setSize=function(C,W,tt=!0){if(ut.isPresenting){zt("WebGLRenderer: Can't change size while VR device is presenting.");return}Q=C,lt=W,e.width=Math.floor(C*et),e.height=Math.floor(W*et),tt===!0&&(e.style.width=C+"px",e.style.height=W+"px"),b!==null&&b.setSize(e.width,e.height),this.setViewport(0,0,C,W)},this.getDrawingBufferSize=function(C){return C.set(Q*et,lt*et).floor()},this.setDrawingBufferSize=function(C,W,tt){Q=C,lt=W,et=tt,e.width=Math.floor(C*tt),e.height=Math.floor(W*tt),this.setViewport(0,0,C,W)},this.setEffects=function(C){if(v===sn){Wt("WebGLRenderer: setEffects() requires outputBufferType set to HalfFloatType or FloatType.");return}if(C){for(let W=0;W<C.length;W++)if(C[W].isOutputPass===!0){zt("WebGLRenderer: OutputPass is not needed in setEffects(). Tone mapping and color space conversion are applied automatically.");break}}b.setEffects(C||[])},this.getCurrentViewport=function(C){return C.copy(U)},this.getViewport=function(C){return C.copy(Ct)},this.setViewport=function(C,W,tt,J){C.isVector4?Ct.set(C.x,C.y,C.z,C.w):Ct.set(C,W,tt,J),St.viewport(U.copy(Ct).multiplyScalar(Cn()).round())},this.getScissor=function(C){return C.copy(Xt)},this.setScissor=function(C,W,tt,J){C.isVector4?Xt.set(C.x,C.y,C.z,C.w):Xt.set(C,W,tt,J),St.scissor($.copy(Xt).multiplyScalar(Cn()).round())},this.getScissorTest=function(){return ee},this.setScissorTest=function(C){St.setScissorTest(ee=C)},this.setOpaqueSort=function(C){wt=C},this.setTransparentSort=function(C){Ot=C},this.getClearColor=function(C){return C.copy(G.getClearColor())},this.setClearColor=function(){G.setClearColor(...arguments)},this.getClearAlpha=function(){return G.getClearAlpha()},this.setClearAlpha=function(){G.setClearAlpha(...arguments)},this.clear=function(C=!0,W=!0,tt=!0){let J=0;if(C){let j=!1;if(Z!==null){let yt=Z.texture.format;j=g.has(yt)}if(j){let yt=Z.texture.type,Rt=m.has(yt),_t=G.getClearColor(),Tt=G.getClearAlpha(),Dt=_t.r,Zt=_t.g,ie=_t.b;Rt?(_[0]=Dt,_[1]=Zt,_[2]=ie,_[3]=Tt,Y.clearBufferuiv(Y.COLOR,0,_)):(E[0]=Dt,E[1]=Zt,E[2]=ie,E[3]=Tt,Y.clearBufferiv(Y.COLOR,0,E))}else J|=Y.COLOR_BUFFER_BIT}W&&(J|=Y.DEPTH_BUFFER_BIT,this.state.buffers.depth.setMask(!0)),tt&&(J|=Y.STENCIL_BUFFER_BIT,this.state.buffers.stencil.setMask(4294967295)),J!==0&&Y.clear(J)},this.clearColor=function(){this.clear(!0,!1,!1)},this.clearDepth=function(){this.clear(!1,!0,!1)},this.clearStencil=function(){this.clear(!1,!1,!0)},this.setNodesHandler=function(C){C.setRenderer(this),L=C},this.dispose=function(){e.removeEventListener("webglcontextlost",Bt,!1),e.removeEventListener("webglcontextrestored",Jt,!1),e.removeEventListener("webglcontextcreationerror",bt,!1),G.dispose(),vt.dispose(),st.dispose(),Yt.dispose(),Gt.dispose(),N.dispose(),ht.dispose(),K.dispose(),pt.dispose(),Nt.dispose(),ct.dispose(),ut.dispose(),ut.removeEventListener("sessionstart",ch),ut.removeEventListener("sessionend",lh),$i.stop()};function Bt(C){C.preventDefault(),wl("WebGLRenderer: Context Lost."),R=!0}function Jt(){wl("WebGLRenderer: Context Restored."),R=!1;let C=Fe.autoReset,W=mt.enabled,tt=mt.autoUpdate,J=mt.needsUpdate,j=mt.type;jt(),Fe.autoReset=C,mt.enabled=W,mt.autoUpdate=tt,mt.needsUpdate=J,mt.type=j}function bt(C){Wt("WebGLRenderer: A WebGL context could not be created. Reason: ",C.statusMessage)}function de(C){let W=C.target;W.removeEventListener("dispose",de),Ge(W)}function Ge(C){Ii(C),Gt.remove(C)}function Ii(C){let W=Gt.get(C).programs;W!==void 0&&(W.forEach(function(tt){ct.releaseProgram(tt)}),C.isShaderMaterial&&ct.releaseShaderCache(C))}this.renderBufferDirect=function(C,W,tt,J,j,yt){W===null&&(W=An);let Rt=j.isMesh&&j.matrixWorld.determinantAffine()<0,_t=of(C,W,tt,J,j);St.setMaterial(J,Rt);let Tt=tt.index,Dt=1;if(J.wireframe===!0){if(Tt=K.getWireframeAttribute(tt),Tt===void 0)return;Dt=2}let Zt=tt.drawRange,ie=tt.attributes.position,Pt=Zt.start*Dt,se=(Zt.start+Zt.count)*Dt;yt!==null&&(Pt=Math.max(Pt,yt.start*Dt),se=Math.min(se,(yt.start+yt.count)*Dt)),Tt!==null?(Pt=Math.max(Pt,0),se=Math.min(se,Tt.count)):ie!=null&&(Pt=Math.max(Pt,0),se=Math.min(se,ie.count));let De=se-Pt;if(De<0||De===1/0)return;pt.setup(j,J,_t,tt,Tt);let _e,pe=it;if(Tt!==null&&(_e=A.get(Tt),pe=gt,pe.setIndex(_e)),j.isMesh)J.wireframe===!0?(St.setLineWidth(J.wireframeLinewidth*Cn()),pe.setMode(Y.LINES)):pe.setMode(Y.TRIANGLES);else if(j.isLine){let Ke=J.linewidth;Ke===void 0&&(Ke=1),St.setLineWidth(Ke*Cn()),j.isLineSegments?pe.setMode(Y.LINES):j.isLineLoop?pe.setMode(Y.LINE_LOOP):pe.setMode(Y.LINE_STRIP)}else j.isPoints?pe.setMode(Y.POINTS):j.isSprite&&pe.setMode(Y.TRIANGLES);if(j.isBatchedMesh)if(Se.get("WEBGL_multi_draw"))pe.renderMultiDraw(j._multiDrawStarts,j._multiDrawCounts,j._multiDrawCount);else{let Ke=j._multiDrawStarts,It=j._multiDrawCounts,on=j._multiDrawCount,ce=Tt?A.get(Tt).bytesPerElement:1,Ji=Gt.get(J).currentProgram.getUniforms();for(let je=0;je<on;je++)Ji.setValue(Y,"_gl_DrawID",je),pe.render(Ke[je]/ce,It[je])}else if(j.isInstancedMesh)pe.renderInstances(Pt,De,j.count);else if(tt.isInstancedBufferGeometry){let Ke=tt._maxInstanceCount!==void 0?tt._maxInstanceCount:1/0,It=Math.min(tt.instanceCount,Ke);pe.renderInstances(Pt,De,It)}else pe.render(Pt,De)};function oh(C,W,tt,J){L!==null&&C.isNodeMaterial&&L.setObject(J,C),fe===!0&&at.setState(C,tt,!1),C.transparent===!0&&C.side===ze&&C.forceSinglePass===!1?(C.side=$e,C.needsUpdate=!0,or(C,W,J),C.side=Vi,C.needsUpdate=!0,or(C,W,J),C.side=ze):or(C,W,J)}this.compile=function(C,W,tt=null){tt===null&&(tt=C),L!==null&&L.renderStart(C,W,tt),S=st.get(tt),S.init(W),y.push(S),tt.traverseVisible(function(j){j.isLight&&j.layers.test(W.layers)&&(S.pushLight(j),j.castShadow&&S.pushShadow(j))}),C!==tt&&C.traverseVisible(function(j){j.isLight&&j.layers.test(W.layers)&&(S.pushLight(j),j.castShadow&&S.pushShadow(j))}),S.setupLights(),L!==null&&L.updateLights(S.state.lightsArray),Je=this.localClippingEnabled,fe=at.init(this.clippingPlanes,Je),fe===!0&&at.setGlobalState(this.clippingPlanes,W),L!==null&&mt.render(S.state.shadowsArray,tt,W);let J=new Set;return C.traverse(function(j){if(!(j.isMesh||j.isPoints||j.isLine||j.isSprite))return;let yt=j.material;if(yt)if(Array.isArray(yt))for(let Rt=0;Rt<yt.length;Rt++){let _t=yt[Rt];oh(_t,tt,W,j),J.add(_t)}else oh(yt,tt,W,j),J.add(yt)}),S=y.pop(),L!==null&&L.renderEnd(),J},this.compileAsync=function(C,W,tt=null){let J=this.compile(C,W,tt);return new Promise(j=>{function yt(){if(J.forEach(function(Rt){let Tt=Gt.get(Rt).currentProgram;(Tt===void 0||Tt.isReady())&&J.delete(Rt)}),J.size===0){j(C);return}setTimeout(yt,10)}Se.get("KHR_parallel_shader_compile")!==null?yt():setTimeout(yt,10)})};let wc=null;function rf(C){wc&&wc(C)}function ch(){$i.stop()}function lh(){$i.start()}let $i=new ad;$i.setAnimationLoop(rf),typeof self<"u"&&$i.setContext(self),this.setAnimationLoop=function(C){wc=C,ut.setAnimationLoop(C),C===null?$i.stop():$i.start()},ut.addEventListener("sessionstart",ch),ut.addEventListener("sessionend",lh),this.render=function(C,W){if(W!==void 0&&W.isCamera!==!0){Wt("WebGLRenderer.render: camera is not an instance of THREE.Camera.");return}if(R===!0)return;L!==null&&L.renderStart(C,W);let tt=ut.enabled===!0&&ut.isPresenting===!0,J=b!==null&&(Z===null||tt)&&b.begin(T,Z);if(C.matrixWorldAutoUpdate===!0&&C.updateMatrixWorld(),W.parent===null&&W.matrixWorldAutoUpdate===!0&&W.updateMatrixWorld(),ut.enabled===!0&&ut.isPresenting===!0&&(b===null||b.isCompositing()===!1)&&(ut.cameraAutoUpdate===!0&&ut.updateCamera(W),W=ut.getCamera()),C.isScene===!0&&C.onBeforeRender(T,C,W,Z),S=st.get(C,y.length),S.init(W),S.state.textureUnits=Yt.getTextureUnits(),y.push(S),xe.multiplyMatrices(W.projectionMatrix,W.matrixWorldInverse),W.isArrayCamera?Ce.setFromArrayCamera(W):Ht.setFromProjectionMatrix(xe,Dn,W.reversedDepth),Je=this.localClippingEnabled,fe=at.init(this.clippingPlanes,Je),w=vt.get(C,x.length),w.init(),x.push(w),this.info.render.frame++,ut.enabled===!0&&ut.isPresenting===!0){let Rt=T.xr.getDepthSensingMesh();Rt!==null&&bc(Rt,W,-1/0,T.sortObjects)}bc(C,W,0,T.sortObjects),w.finish(),L!==null&&L.updateLights(S.state.lightsArray),T.sortObjects===!0&&w.sort(wt,Ot),Rn=ut.enabled===!1||ut.isPresenting===!1||ut.hasDepthSensing()===!1,Rn&&G.addToRenderList(w,C),this.info.autoReset===!0&&this.info.reset(),fe===!0&&at.beginShadows();let j=S.state.shadowsArray;if(mt.render(j,C,W),fe===!0&&at.endShadows(),(J&&b.hasRenderPass())===!1){let Rt=w.opaque,_t=w.transmissive;if(S.setupLights(),W.isArrayCamera){let Tt=W.cameras;if(_t.length>0)for(let Dt=0,Zt=Tt.length;Dt<Zt;Dt++){let ie=Tt[Dt];uh(Rt,_t,C,ie)}Rn&&G.render(C);for(let Dt=0,Zt=Tt.length;Dt<Zt;Dt++){let ie=Tt[Dt];hh(w,C,ie,ie.viewport)}}else _t.length>0&&uh(Rt,_t,C,W),Rn&&G.render(C),hh(w,C,W)}Z!==null&&X===0&&(Yt.updateMultisampleRenderTarget(Z),Yt.updateRenderTargetMipmap(Z)),J&&b.end(T),C.isScene===!0&&C.onAfterRender(T,C,W),pt.resetDefaultState(),D=-1,O=null,y.pop(),y.length>0?(S=y[y.length-1],Yt.setTextureUnits(S.state.textureUnits),fe===!0&&at.setGlobalState(T.clippingPlanes,S.state.camera)):S=null,x.pop(),x.length>0?w=x[x.length-1]:w=null,L!==null&&L.renderEnd()};function bc(C,W,tt,J){if(C.visible===!1)return;if(C.layers.test(W.layers)){if(C.isGroup)tt=C.renderOrder;else if(C.isLOD)C.autoUpdate===!0&&C.update(W);else if(C.isLight)S.pushLight(C),C.castShadow&&S.pushShadow(C);else if(C.isSprite){let Rt=W.isArrayCamera?Ce:Ht;if(!C.frustumCulled||C.intersectsFrustum(Rt)){J&&Ie.setFromMatrixPosition(C.matrixWorld).applyMatrix4(xe);let _t=ht.update(C),Tt=C.material;Tt.visible&&w.push(C,_t,Tt,tt,Ie.z,null,W)}}else if(C.isMesh||C.isLine||C.isPoints){let Rt=W.isArrayCamera?Ce:Ht;if(!C.frustumCulled||C.intersectsFrustum(Rt)){let _t=ht.update(C),Tt=C.material;if(J&&(C.boundingSphere!==void 0?(C.boundingSphere===null&&C.computeBoundingSphere(),Ie.copy(C.boundingSphere.center)):(_t.boundingSphere===null&&_t.computeBoundingSphere(),Ie.copy(_t.boundingSphere.center)),Ie.applyMatrix4(C.matrixWorld).applyMatrix4(xe)),Array.isArray(Tt)){let Dt=_t.groups;for(let Zt=0,ie=Dt.length;Zt<ie;Zt++){let Pt=Dt[Zt],se=Tt[Pt.materialIndex];se&&se.visible&&w.push(C,_t,se,tt,Ie.z,Pt,W)}}else Tt.visible&&w.push(C,_t,Tt,tt,Ie.z,null,W)}}}let yt=C.children;for(let Rt=0,_t=yt.length;Rt<_t;Rt++)bc(yt[Rt],W,tt,J)}function hh(C,W,tt,J){let{opaque:j,transmissive:yt,transparent:Rt}=C;S.setupLightsView(tt),fe===!0&&at.setGlobalState(T.clippingPlanes,tt),J&&St.viewport(U.copy(J)),j.length>0&&sa(j,W,tt),yt.length>0&&sa(yt,W,tt),Rt.length>0&&sa(Rt,W,tt),St.buffers.depth.setTest(!0),St.buffers.depth.setMask(!0),St.buffers.color.setMask(!0),St.setPolygonOffset(!1)}function uh(C,W,tt,J){if((tt.isScene===!0?tt.overrideMaterial:null)!==null)return;if(S.state.transmissionRenderTarget[J.id]===void 0){let Pt=Se.has("EXT_color_buffer_half_float")||Se.has("EXT_color_buffer_float");S.state.transmissionRenderTarget[J.id]=new vn(1,1,{generateMipmaps:!0,type:Pt?Sn:sn,minFilter:Zn,samples:Math.max(4,Ee.samples),stencilBuffer:r,resolveDepthBuffer:!1,resolveStencilBuffer:!1,storeMultisampledDepthBuffer:!1,storeMultisampledStencilBuffer:!1,colorSpace:re.workingColorSpace})}let yt=S.state.transmissionRenderTarget[J.id],Rt=J.viewport||U;yt.setSize(Rt.z*T.transmissionResolutionScale,Rt.w*T.transmissionResolutionScale);let _t=T.getRenderTarget(),Tt=T.getActiveCubeFace(),Dt=T.getActiveMipmapLevel();T.setRenderTarget(yt),T.getClearColor(P),V=T.getClearAlpha(),V<1&&T.setClearColor(16777215,.5),T.clear(),Rn&&G.render(tt);let Zt=T.toneMapping;T.toneMapping=oi;let ie=J.viewport;if(J.viewport!==void 0&&(J.viewport=void 0),S.setupLightsView(J),fe===!0&&at.setGlobalState(T.clippingPlanes,J),sa(C,tt,J),Yt.updateMultisampleRenderTarget(yt),Yt.updateRenderTargetMipmap(yt),Se.has("WEBGL_multisampled_render_to_texture")===!1){let Pt=!1;for(let se=0,De=W.length;se<De;se++){let _e=W[se],{object:pe,geometry:Ke,material:It,group:on}=_e;if(It.side===ze&&pe.layers.test(J.layers)){let ce=It.side;It.side=$e,It.needsUpdate=!0,dh(pe,tt,J,Ke,It,on),It.side=ce,It.needsUpdate=!0,Pt=!0}}Pt===!0&&(Yt.updateMultisampleRenderTarget(yt),Yt.updateRenderTargetMipmap(yt))}T.setRenderTarget(_t,Tt,Dt),T.setClearColor(P,V),ie!==void 0&&(J.viewport=ie),T.toneMapping=Zt}function sa(C,W,tt){let J=W.isScene===!0?W.overrideMaterial:null;for(let j=0,yt=C.length;j<yt;j++){let Rt=C[j],{object:_t,geometry:Tt,group:Dt}=Rt,Zt=Rt.material;Zt.allowOverride===!0&&J!==null&&(Zt=J),_t.layers.test(tt.layers)&&dh(_t,W,tt,Tt,Zt,Dt)}}function dh(C,W,tt,J,j,yt){L!==null&&j.isNodeMaterial&&L.setObject(C,j),C.onBeforeRender(T,W,tt,J,j,yt),C.modelViewMatrix.multiplyMatrices(tt.matrixWorldInverse,C.matrixWorld),C.normalMatrix.getNormalMatrix(C.modelViewMatrix),j.onBeforeRender(T,W,tt,J,C,yt),j.transparent===!0&&j.side===ze&&j.forceSinglePass===!1?(j.side=$e,j.needsUpdate=!0,T.renderBufferDirect(tt,W,J,j,C,yt),j.side=Vi,j.needsUpdate=!0,T.renderBufferDirect(tt,W,J,j,C,yt),j.side=ze):T.renderBufferDirect(tt,W,J,j,C,yt),C.onAfterRender(T,W,tt,J,j,yt)}function fh(C){let W=0;for(let tt of C)tt.texture!==null&&W++;return W}function or(C,W,tt){W.isScene!==!0&&(W=An);let J=Gt.get(C),j=S.state.lights,yt=S.state.shadowsArray,Rt=j.state.version,_t=ct.getParameters(C,j.state,yt,W,tt,S.state.lightProbeGridArray),Tt=ct.getProgramCacheKey(_t),Dt=J.programs;J.environment=C.isMeshStandardMaterial||C.isMeshLambertMaterial||C.isMeshPhongMaterial?W.environment:null,J.fog=W.fog;let Zt=C.isMeshStandardMaterial||C.isMeshLambertMaterial&&!C.envMap||C.isMeshPhongMaterial&&!C.envMap;J.envMap=N.get(C.envMap||J.environment,Zt),J.envMapRotation=J.environment!==null&&C.envMap===null?W.environmentRotation:C.envMapRotation,Dt===void 0&&(C.addEventListener("dispose",de),Dt=new Map,J.programs=Dt,J.programVariants=new Map);let ie=Dt.get(Tt);if(ie!==void 0){if(J.currentProgram===ie&&J.lightsStateVersion===Rt)return mh(C,_t),ie}else _t.uniforms=ct.getUniforms(C),L!==null&&C.isNodeMaterial&&L.build(C,tt,_t),C.onBeforeCompile(_t,T),ie=ct.acquireProgram(_t,Tt),Dt.set(Tt,ie),J.uniforms=_t.uniforms;let Pt=J.uniforms;return(!C.isShaderMaterial&&!C.isRawShaderMaterial||C.clipping===!0)&&(Pt.clippingPlanes=at.uniform),mh(C,_t),J.needsLights=lf(C),J.lightsStateVersion=Rt,J.needsLights&&(Pt.ambientLightColor.value=j.state.ambient,Pt.lightProbe.value=j.state.probe,Pt.sunLights.value=j.state.sun,Pt.sunLightShadows.value=j.state.sunShadow,Pt.directionalLights.value=j.state.directional,Pt.directionalLightShadows.value=j.state.directionalShadow,Pt.spotLights.value=j.state.spot,Pt.spotLightShadows.value=j.state.spotShadow,Pt.rectAreaLights.value=j.state.rectArea,Pt.ltc_1.value=j.state.rectAreaLTC1,Pt.ltc_2.value=j.state.rectAreaLTC2,Pt.pointLights.value=j.state.point,Pt.pointLightShadows.value=j.state.pointShadow,Pt.hemisphereLights.value=j.state.hemi,Pt.sunShadowMatrix.value=j.state.sunShadowMatrix,Pt.sunShadowCascade.value=j.state.sunShadowCascade,Pt.directionalShadowMatrix.value=j.state.directionalShadowMatrix,Pt.spotLightMatrix.value=j.state.spotLightMatrix,Pt.spotLightMap.value=j.state.spotLightMap,Pt.pointShadowMatrix.value=j.state.pointShadowMatrix),J.numLightProbeGrids=fh(S.state.lightProbeGridArray),J.currentProgram=ie,J.uniformsList=null,ie}function af(C,W,tt,J,j){let yt=Gt.get(C),Rt=yt.currentProgram.id+","+J+","+j,_t=yt.programVariants.get(Rt);return _t===void 0?(_t=or(C,W,tt),yt.programVariants.set(Rt,_t)):(yt.currentProgram=_t,yt.uniformsList=null,yt.outputColorSpace=J,yt.toneMapping=j),_t}function ph(C){if(C.uniformsList===null){let W=C.currentProgram.getUniforms();C.uniformsList=Ks.seqWithValue(W.seq,C.uniforms)}return C.uniformsList}function mh(C,W){let tt=Gt.get(C);tt.outputColorSpace=W.outputColorSpace,tt.batching=W.batching,tt.batchingColor=W.batchingColor,tt.instancing=W.instancing,tt.instancingColor=W.instancingColor,tt.instancingMorph=W.instancingMorph,tt.skinning=W.skinning,tt.morphTargets=W.morphTargets,tt.morphNormals=W.morphNormals,tt.morphColors=W.morphColors,tt.morphTargetsCount=W.morphTargetsCount,tt.numClippingPlanes=W.numClippingPlanes,tt.numIntersection=W.numClipIntersection,tt.vertexAlphas=W.vertexAlphas,tt.vertexTangents=W.vertexTangents,tt.toneMapping=W.toneMapping}function of(C,W,tt,J,j){W.isScene!==!0&&(W=An),Yt.resetTextureUnits();let yt=W.fog,Rt=J.isMeshStandardMaterial||J.isMeshLambertMaterial||J.isMeshPhongMaterial?W.environment:null,_t=Z===null?T.outputColorSpace:Z.isXRRenderTarget===!0?Z.texture.colorSpace:re.workingColorSpace,Tt=J.isMeshStandardMaterial||J.isMeshLambertMaterial&&!J.envMap||J.isMeshPhongMaterial&&!J.envMap,Dt=N.get(J.envMap||Rt,Tt),Zt=J.vertexColors===!0&&!!tt.attributes.color&&tt.attributes.color.itemSize===4,ie=!!tt.attributes.tangent&&(!!J.normalMap||J.anisotropy>0),Pt=!!tt.morphAttributes.position,se=!!tt.morphAttributes.normal,De=!!tt.morphAttributes.color,_e=oi;J.toneMapped&&(Z===null||Z.isXRRenderTarget===!0)&&(_e=T.toneMapping);let pe=tt.morphAttributes.position||tt.morphAttributes.normal||tt.morphAttributes.color,Ke=pe!==void 0?pe.length:0,It=Gt.get(J),on=S.state.lights;if(fe===!0&&(Je===!0||C!==O)){let Ae=C===O&&J.id===D;at.setState(J,C,Ae)}let ce=!1,Ji=!1;J.version===It.__version?It.needsLights&&It.lightsStateVersion!==on.state.version||j.isBatchedMesh&&It.batching===!1||!j.isBatchedMesh&&It.batching===!0||j.isBatchedMesh&&It.batchingColor===!0&&j._colorsTexture===null||j.isBatchedMesh&&It.batchingColor===!1&&j._colorsTexture!==null||j.isInstancedMesh&&It.instancing===!1||!j.isInstancedMesh&&It.instancing===!0||j.isSkinnedMesh&&It.skinning===!1||!j.isSkinnedMesh&&It.skinning===!0||j.isInstancedMesh&&It.instancingColor===!0&&j.instanceColor===null||j.isInstancedMesh&&It.instancingColor===!1&&j.instanceColor!==null||j.isInstancedMesh&&It.instancingMorph===!0&&j.morphTexture===null||j.isInstancedMesh&&It.instancingMorph===!1&&j.morphTexture!==null||It.envMap!==Dt||J.fog===!0&&It.fog!==yt||It.numClippingPlanes!==void 0&&(It.numClippingPlanes!==at.numPlanes||It.numIntersection!==at.numIntersection)||It.vertexAlphas!==Zt||It.vertexTangents!==ie||It.morphTargets!==Pt||It.morphNormals!==se||It.morphColors!==De||It.morphTargetsCount!==Ke||It.numLightProbeGrids!==fh(S.state.lightProbeGridArray)?ce=!0:(It.outputColorSpace!==_t||It.toneMapping!==_e)&&(Ji=!0):(ce=!0,It.__version=J.version);let je=It.currentProgram;(ce===!0||Ji===!0)&&(je=Ji===!0?af(J,W,j,_t,_e):or(J,W,j),L&&J.isNodeMaterial&&L.onUpdateProgram(J,je,It));let ra=!1,Li=!1,Ki=!1,oe=je.getUniforms(),Ze=It.uniforms;if(St.useProgram(je.program)&&(ra=!0,Li=!0,Ki=!0),J.id!==D&&(D=J.id,Li=!0),ra||O!==C){St.buffers.depth.getReversed()&&C.reversedDepth!==!0&&(C._reversedDepth=!0,C.updateProjectionMatrix()),oe.setValue(Y,"projectionMatrix",C.projectionMatrix),oe.setValue(Y,"viewMatrix",C.matrixWorldInverse);let Ve=oe.map.cameraPosition;Ve!==void 0&&Ve.setValue(Y,mn.setFromMatrixPosition(C.matrixWorld)),Ee.logarithmicDepthBuffer&&oe.setValue(Y,"logDepthBufFC",2/(Math.log(C.far+1)/Math.LN2)),(J.isMeshPhongMaterial||J.isMeshToonMaterial||J.isMeshLambertMaterial||J.isMeshBasicMaterial||J.isMeshStandardMaterial||J.isShaderMaterial)&&oe.setValue(Y,"isOrthographic",C.isOrthographicCamera===!0),O!==C&&(O=C,Li=!0,Ki=!0)}if(It.needsLights&&(on.state.sunShadowMap.length>0&&oe.setValue(Y,"sunShadowMap",on.state.sunShadowMap,Yt),on.state.directionalShadowMap.length>0&&oe.setValue(Y,"directionalShadowMap",on.state.directionalShadowMap,Yt),on.state.spotShadowMap.length>0&&oe.setValue(Y,"spotShadowMap",on.state.spotShadowMap,Yt),on.state.pointShadowMap.length>0&&oe.setValue(Y,"pointShadowMap",on.state.pointShadowMap,Yt)),j.isSkinnedMesh){oe.setOptional(Y,j,"bindMatrix"),oe.setOptional(Y,j,"bindMatrixInverse");let Ae=j.skeleton;Ae&&(Ae.boneTexture===null&&Ae.computeBoneTexture(),oe.setValue(Y,"boneTexture",Ae.boneTexture,Yt))}j.isBatchedMesh&&(oe.setOptional(Y,j,"batchingTexture"),oe.setValue(Y,"batchingTexture",j._matricesTexture,Yt),oe.setOptional(Y,j,"batchingIdTexture"),oe.setValue(Y,"batchingIdTexture",j._indirectTexture,Yt),oe.setOptional(Y,j,"batchingColorTexture"),j._colorsTexture!==null&&oe.setValue(Y,"batchingColorTexture",j._colorsTexture,Yt));let kn=tt.morphAttributes;if((kn.position!==void 0||kn.normal!==void 0||kn.color!==void 0)&&ot.update(j,tt,je),(Li||It.receiveShadow!==j.receiveShadow)&&(It.receiveShadow=j.receiveShadow,oe.setValue(Y,"receiveShadow",j.receiveShadow)),(J.isMeshStandardMaterial||J.isMeshLambertMaterial||J.isMeshPhongMaterial)&&J.envMap===null&&W.environment!==null&&(Ze.envMapIntensity.value=W.environmentIntensity),Ze.dfgLUT!==void 0&&(Ze.dfgLUT.value=Zx()),Li){if(oe.setValue(Y,"toneMappingExposure",T.toneMappingExposure),It.needsLights&&cf(Ze,Ki),yt&&J.fog===!0&&ft.refreshFogUniforms(Ze,yt),ft.refreshMaterialUniforms(Ze,J,et,lt,S.state.transmissionRenderTarget[C.id]),It.needsLights&&It.numLightProbeGrids>0){let Ae=M,Ve=0;for(let pi of S.state.lightProbeGridArray)pi.texture!==null&&(Ae.textures[Ve]=pi.texture,Ae.min[Ve]=pi.boundingBox.min,Ae.max[Ve]=pi.boundingBox.max,Ae.resolution[Ve]=pi.resolution,Ve++);for(let pi in Ae)Ae[pi].length=Ve;Ze.probesSH.value=Ae.textures,Ze.probesMin.value=Ae.min,Ze.probesMax.value=Ae.max,Ze.probesResolution.value=Ae.resolution}Ks.upload(Y,ph(It),Ze,Yt)}if(J.isShaderMaterial&&J.uniformsNeedUpdate===!0&&(Ks.upload(Y,ph(It),Ze,Yt),J.uniformsNeedUpdate=!1),J.isSpriteMaterial&&oe.setValue(Y,"center",j.center),oe.setValue(Y,"modelViewMatrix",j.modelViewMatrix),oe.setValue(Y,"normalMatrix",j.normalMatrix),oe.setValue(Y,"modelMatrix",j.matrixWorld),J.uniformsGroups!==void 0){let Ae=J.uniformsGroups;for(let Ve=0,pi=Ae.length;Ve<pi;Ve++){let xh=Ae[Ve];Nt.update(xh,je),Nt.bind(xh,je)}}return je}function cf(C,W){C.ambientLightColor.needsUpdate=W,C.lightProbe.needsUpdate=W,C.sunLights.needsUpdate=W,C.sunLightShadows.needsUpdate=W,C.directionalLights.needsUpdate=W,C.directionalLightShadows.needsUpdate=W,C.pointLights.needsUpdate=W,C.pointLightShadows.needsUpdate=W,C.spotLights.needsUpdate=W,C.spotLightShadows.needsUpdate=W,C.rectAreaLights.needsUpdate=W,C.hemisphereLights.needsUpdate=W}function lf(C){return C.isMeshLambertMaterial||C.isMeshToonMaterial||C.isMeshPhongMaterial||C.isMeshStandardMaterial||C.isShadowMaterial||C.isShaderMaterial&&C.lights===!0}this.getActiveCubeFace=function(){return q},this.getActiveMipmapLevel=function(){return X},this.getRenderTarget=function(){return Z},this.setRenderTargetTextures=function(C,W,tt){let J=Gt.get(C);J.__autoAllocateDepthBuffer=C.resolveDepthBuffer===!1,J.__autoAllocateDepthBuffer===!1&&(J.__useRenderToTexture=!1),Gt.get(C.texture).__webglTexture=W,Gt.get(C.depthTexture).__webglTexture=J.__autoAllocateDepthBuffer?void 0:tt,J.__hasExternalTextures=!0},this.setRenderTargetFramebuffer=function(C,W){let tt=Gt.get(C);tt.__webglFramebuffer=W,tt.__useDefaultFramebuffer=W===void 0},this.setRenderTarget=function(C,W=0,tt=0){Z=C,q=W,X=tt;let J=null,j=!1,yt=!1;if(C){let _t=Gt.get(C);if(_t.__useDefaultFramebuffer!==void 0){St.bindFramebuffer(Y.FRAMEBUFFER,_t.__webglFramebuffer),U.copy(C.viewport),$.copy(C.scissor),H=C.scissorTest,St.viewport(U),St.scissor($),St.setScissorTest(H),D=-1;return}else if(_t.__webglFramebuffer===void 0)Yt.setupRenderTarget(C);else if(_t.__hasExternalTextures)Yt.rebindTextures(C,Gt.get(C.texture).__webglTexture,Gt.get(C.depthTexture).__webglTexture);else if(C.depthBuffer){let Zt=C.depthTexture;if(_t.__boundDepthTexture!==Zt){if(Zt!==null&&Gt.has(Zt)&&(C.width!==Zt.image.width||C.height!==Zt.image.height))throw new Error("THREE.WebGLRenderer: Attached DepthTexture is initialized to the incorrect size.");Yt.setupDepthRenderbuffer(C)}}let Tt=C.texture;(Tt.isData3DTexture||Tt.isDataArrayTexture||Tt.isCompressedArrayTexture)&&(yt=!0);let Dt=Gt.get(C).__webglFramebuffer;C.isWebGLCubeRenderTarget?(Array.isArray(Dt[W])?J=Dt[W][tt]:J=Dt[W],j=!0):C.samples>0&&Yt.useMultisampledRTT(C)===!1?J=Gt.get(C).__webglMultisampledFramebuffer:Array.isArray(Dt)?J=Dt[tt]:J=Dt,U.copy(C.viewport),$.copy(C.scissor),H=C.scissorTest}else U.copy(Ct).multiplyScalar(et).floor(),$.copy(Xt).multiplyScalar(et).floor(),H=ee;if(tt!==0&&(J=F),St.bindFramebuffer(Y.FRAMEBUFFER,J)&&St.drawBuffers(C,J),St.viewport(U),St.scissor($),St.setScissorTest(H),j){let _t=Gt.get(C.texture);Y.framebufferTexture2D(Y.FRAMEBUFFER,Y.COLOR_ATTACHMENT0,Y.TEXTURE_CUBE_MAP_POSITIVE_X+W,_t.__webglTexture,tt)}else if(yt){let _t=W;for(let Tt=0;Tt<C.textures.length;Tt++){let Dt=Gt.get(C.textures[Tt]);Y.framebufferTextureLayer(Y.FRAMEBUFFER,Y.COLOR_ATTACHMENT0+Tt,Dt.__webglTexture,tt,_t)}}else if(C!==null&&tt!==0){let _t=Gt.get(C.texture);Y.framebufferTexture2D(Y.FRAMEBUFFER,Y.COLOR_ATTACHMENT0,Y.TEXTURE_2D,_t.__webglTexture,tt)}D=-1};function gh(C){let W=Gt.get(C);return(W.__readFormat!==C.format||W.__readType!==C.type)&&(W.__readFormat=C.format,W.__readType=C.type,W.__formatReadable=Ee.textureFormatReadable(C.format),W.__typeReadable=Ee.textureTypeReadable(C.type)),W}this.readRenderTargetPixels=function(C,W,tt,J,j,yt,Rt,_t=0){if(!(C&&C.isWebGLRenderTarget)){Wt("WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");return}let Tt=Gt.get(C).__webglFramebuffer;if(C.isWebGLCubeRenderTarget&&Rt!==void 0&&(Tt=Tt[Rt],Array.isArray(Tt)&&(Tt=Tt[0])),Tt){St.bindFramebuffer(Y.FRAMEBUFFER,Tt);try{let Dt=C.textures[_t],Zt=Dt.format,ie=Dt.type;C.textures.length>1&&Y.readBuffer(Y.COLOR_ATTACHMENT0+_t);let Pt=gh(Dt);if(Pt.__formatReadable===!1){Wt("WebGLRenderer.readRenderTargetPixels: renderTarget is not in RGBA or implementation defined format.");return}if(Pt.__typeReadable===!1){Wt("WebGLRenderer.readRenderTargetPixels: renderTarget is not in UnsignedByteType or implementation defined type.");return}W>=0&&W<=C.width-J&&tt>=0&&tt<=C.height-j&&Y.readPixels(W,tt,J,j,dt.convert(Zt),dt.convert(ie),yt)}finally{let Dt=Z!==null?Gt.get(Z).__webglFramebuffer:null;St.bindFramebuffer(Y.FRAMEBUFFER,Dt)}}},this.readRenderTargetPixelsAsync=async function(C,W,tt,J,j,yt,Rt,_t=0){if(!(C&&C.isWebGLRenderTarget))throw new Error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let Tt=Gt.get(C).__webglFramebuffer;if(C.isWebGLCubeRenderTarget&&Rt!==void 0&&(Tt=Tt[Rt],Array.isArray(Tt)&&(Tt=Tt[0])),Tt)if(W>=0&&W<=C.width-J&&tt>=0&&tt<=C.height-j){St.bindFramebuffer(Y.FRAMEBUFFER,Tt);let Dt=C.textures[_t],Zt=Dt.format,ie=Dt.type;C.textures.length>1&&Y.readBuffer(Y.COLOR_ATTACHMENT0+_t);let Pt=gh(Dt);if(Pt.__formatReadable===!1)throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in RGBA or implementation defined format.");if(Pt.__typeReadable===!1)throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in UnsignedByteType or implementation defined type.");let se=Y.createBuffer();Y.bindBuffer(Y.PIXEL_PACK_BUFFER,se),Y.bufferData(Y.PIXEL_PACK_BUFFER,yt.byteLength,Y.STREAM_READ),Y.readPixels(W,tt,J,j,dt.convert(Zt),dt.convert(ie),0),Y.bindBuffer(Y.PIXEL_PACK_BUFFER,null);let De=Z!==null?Gt.get(Z).__webglFramebuffer:null;St.bindFramebuffer(Y.FRAMEBUFFER,De);let _e=Y.fenceSync(Y.SYNC_GPU_COMMANDS_COMPLETE,0);return Y.flush(),await Lu(Y,_e,4),Y.bindBuffer(Y.PIXEL_PACK_BUFFER,se),Y.getBufferSubData(Y.PIXEL_PACK_BUFFER,0,yt),Y.bindBuffer(Y.PIXEL_PACK_BUFFER,null),Y.deleteBuffer(se),Y.deleteSync(_e),yt}else throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: requested read bounds are out of range.")},this.copyFramebufferToTexture=function(C,W=null,tt=0){let J=Math.pow(2,-tt),j=Math.floor(C.image.width*J),yt=Math.floor(C.image.height*J),Rt=W!==null?W.x:0,_t=W!==null?W.y:0;Yt.setTexture2D(C,0),Y.copyTexSubImage2D(Y.TEXTURE_2D,tt,0,0,Rt,_t,j,yt),St.unbindTexture()},this.copyTextureToTexture=function(C,W,tt=null,J=null,j=0,yt=0){let Rt,_t,Tt,Dt,Zt,ie,Pt,se,De,_e=C.isCompressedTexture?C.mipmaps[yt]:C.image;if(tt!==null)Rt=tt.max.x-tt.min.x,_t=tt.max.y-tt.min.y,Tt=tt.isBox3?tt.max.z-tt.min.z:1,Dt=tt.min.x,Zt=tt.min.y,ie=tt.isBox3?tt.min.z:0;else{let oe=Math.pow(2,-j);Rt=Math.floor(_e.width*oe),_t=Math.floor(_e.height*oe),C.isDataArrayTexture?Tt=_e.depth:C.isData3DTexture?Tt=Math.floor(_e.depth*oe):Tt=1,Dt=0,Zt=0,ie=0}J!==null?(Pt=J.x,se=J.y,De=J.z):(Pt=0,se=0,De=0);let pe=dt.convert(W.format),Ke=dt.convert(W.type),It;W.isData3DTexture?(Yt.setTexture3D(W,0),It=Y.TEXTURE_3D):W.isDataArrayTexture||W.isCompressedArrayTexture?(Yt.setTexture2DArray(W,0),It=Y.TEXTURE_2D_ARRAY):(Yt.setTexture2D(W,0),It=Y.TEXTURE_2D),St.activeTexture(Y.TEXTURE0),St.pixelStorei(Y.UNPACK_FLIP_Y_WEBGL,W.flipY),St.pixelStorei(Y.UNPACK_PREMULTIPLY_ALPHA_WEBGL,W.premultiplyAlpha),St.pixelStorei(Y.UNPACK_ALIGNMENT,W.unpackAlignment);let on=St.getParameter(Y.UNPACK_ROW_LENGTH),ce=St.getParameter(Y.UNPACK_IMAGE_HEIGHT),Ji=St.getParameter(Y.UNPACK_SKIP_PIXELS),je=St.getParameter(Y.UNPACK_SKIP_ROWS),ra=St.getParameter(Y.UNPACK_SKIP_IMAGES);St.pixelStorei(Y.UNPACK_ROW_LENGTH,_e.width),St.pixelStorei(Y.UNPACK_IMAGE_HEIGHT,_e.height),St.pixelStorei(Y.UNPACK_SKIP_PIXELS,Dt),St.pixelStorei(Y.UNPACK_SKIP_ROWS,Zt),St.pixelStorei(Y.UNPACK_SKIP_IMAGES,ie);let Li=C.isDataArrayTexture||C.isData3DTexture,Ki=W.isDataArrayTexture||W.isData3DTexture;if(C.isDepthTexture){let oe=Gt.get(C),Ze=Gt.get(W),kn=Gt.get(oe.__renderTarget),Ae=Gt.get(Ze.__renderTarget);St.bindFramebuffer(Y.READ_FRAMEBUFFER,kn.__webglFramebuffer),St.bindFramebuffer(Y.DRAW_FRAMEBUFFER,Ae.__webglFramebuffer);for(let Ve=0;Ve<Tt;Ve++)Li&&(Y.framebufferTextureLayer(Y.READ_FRAMEBUFFER,Y.COLOR_ATTACHMENT0,Gt.get(C).__webglTexture,j,ie+Ve),Y.framebufferTextureLayer(Y.DRAW_FRAMEBUFFER,Y.COLOR_ATTACHMENT0,Gt.get(W).__webglTexture,yt,De+Ve)),Y.blitFramebuffer(Dt,Zt,Dt+Rt,Zt+_t,Pt,se,Pt+Rt,se+_t,Y.DEPTH_BUFFER_BIT,Y.NEAREST);St.bindFramebuffer(Y.READ_FRAMEBUFFER,null),St.bindFramebuffer(Y.DRAW_FRAMEBUFFER,null)}else if(j!==0||C.isRenderTargetTexture||Gt.has(C)){let oe=Gt.get(C),Ze=Gt.get(W);St.bindFramebuffer(Y.READ_FRAMEBUFFER,I),St.bindFramebuffer(Y.DRAW_FRAMEBUFFER,B);for(let kn=0;kn<Tt;kn++)Li?Y.framebufferTextureLayer(Y.READ_FRAMEBUFFER,Y.COLOR_ATTACHMENT0,oe.__webglTexture,j,ie+kn):Y.framebufferTexture2D(Y.READ_FRAMEBUFFER,Y.COLOR_ATTACHMENT0,Y.TEXTURE_2D,oe.__webglTexture,j),Ki?Y.framebufferTextureLayer(Y.DRAW_FRAMEBUFFER,Y.COLOR_ATTACHMENT0,Ze.__webglTexture,yt,De+kn):Y.framebufferTexture2D(Y.DRAW_FRAMEBUFFER,Y.COLOR_ATTACHMENT0,Y.TEXTURE_2D,Ze.__webglTexture,yt),j!==0?Y.blitFramebuffer(Dt,Zt,Dt+Rt,Zt+_t,Pt,se,Pt+Rt,se+_t,Y.COLOR_BUFFER_BIT,Y.NEAREST):Ki?Y.copyTexSubImage3D(It,yt,Pt,se,De+kn,Dt,Zt,Rt,_t):Y.copyTexSubImage2D(It,yt,Pt,se,Dt,Zt,Rt,_t);St.bindFramebuffer(Y.READ_FRAMEBUFFER,null),St.bindFramebuffer(Y.DRAW_FRAMEBUFFER,null)}else Ki?C.isDataTexture||C.isData3DTexture?Y.texSubImage3D(It,yt,Pt,se,De,Rt,_t,Tt,pe,Ke,_e.data):W.isCompressedArrayTexture?Y.compressedTexSubImage3D(It,yt,Pt,se,De,Rt,_t,Tt,pe,_e.data):Y.texSubImage3D(It,yt,Pt,se,De,Rt,_t,Tt,pe,Ke,_e):C.isDataTexture?Y.texSubImage2D(Y.TEXTURE_2D,yt,Pt,se,Rt,_t,pe,Ke,_e.data):C.isCompressedTexture?Y.compressedTexSubImage2D(Y.TEXTURE_2D,yt,Pt,se,_e.width,_e.height,pe,_e.data):Y.texSubImage2D(Y.TEXTURE_2D,yt,Pt,se,Rt,_t,pe,Ke,_e);St.pixelStorei(Y.UNPACK_ROW_LENGTH,on),St.pixelStorei(Y.UNPACK_IMAGE_HEIGHT,ce),St.pixelStorei(Y.UNPACK_SKIP_PIXELS,Ji),St.pixelStorei(Y.UNPACK_SKIP_ROWS,je),St.pixelStorei(Y.UNPACK_SKIP_IMAGES,ra),yt===0&&W.generateMipmaps===!0&&W.mipmapsAutoUpdate===!0&&Y.generateMipmap(It),St.unbindTexture()},this.initRenderTarget=function(C){Gt.get(C).__webglFramebuffer===void 0&&Yt.setupRenderTarget(C)},this.initTexture=function(C){C.isCubeTexture?Yt.setTextureCube(C,0):C.isData3DTexture?Yt.setTexture3D(C,0):C.isDataArrayTexture||C.isCompressedArrayTexture?Yt.setTexture2DArray(C,0):Yt.setTexture2D(C,0),St.unbindTexture()},this.resetState=function(){q=0,X=0,Z=null,St.reset(),pt.reset()},typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}get coordinateSystem(){return Dn}get outputColorSpace(){return this._outputColorSpace}set outputColorSpace(t){this._outputColorSpace=t;let e=this.getContext();e.drawingBufferColorSpace=re._getDrawingBufferColorSpace(t),e.unpackColorSpace=re._getUnpackColorSpace()}};var z={};function $x(i){return new Promise((t,e)=>{let n=new Image;n.onload=()=>t(n),n.onerror=e,n.src=i})}async function Jx(i){let t=await(await fetch(i)).blob();try{return await createImageBitmap(t,{colorSpaceConversion:"none",premultiplyAlpha:"none"})}catch{return $x(URL.createObjectURL(t))}}function Kx(i){let t=document.createElement("canvas");t.width=i.width,t.height=i.height;let e=t.getContext("2d",{willReadFrequently:!0});return e.drawImage(i,0,0),e.getImageData(0,0,i.width,i.height).data}async function jx(i,t,e){if(typeof DecompressionStream>"u")return null;let n=new Uint8Array(i),s=new DataView(i),r=8,a=0,o=0,c=0,l=0,h=[];for(;r<n.length;){let m=s.getUint32(r),_=String.fromCharCode(n[r+4],n[r+5],n[r+6],n[r+7]);if(_==="IHDR"){if(a=s.getUint32(r+8),o=s.getUint32(r+12),l=n[r+16],c=n[r+17],n[r+20])return null}else if(_==="IDAT")h.push(n.subarray(r+8,r+8+m));else if(_==="IEND")break;r+=12+m}if(l!==8||c!==0&&c!==2&&c!==6||t&&(a!==t||o!==e))return null;let d=c===6?4:c===2?3:1,f=a*d,u=new Uint8Array(await new Response(new Blob(h).stream().pipeThrough(new DecompressionStream("deflate"))).arrayBuffer());if(u.length<(f+1)*o)return null;let p=new Uint8Array(a*o*4),v=new Uint8Array(f),g=new Uint8Array(f);for(let m=0;m<o;m++){let _=u[m*(f+1)],E=u.subarray(m*(f+1)+1,(m+1)*(f+1));for(let w=0;w<f;w++){let S=w>=d?g[w-d]:0,x=v[w],y=w>=d?v[w-d]:0,b=E[w];if(_===1)b+=S;else if(_===2)b+=x;else if(_===3)b+=S+x>>1;else if(_===4){let T=S+x-y,R=Math.abs(T-S),L=Math.abs(T-x),F=Math.abs(T-y);b+=R<=L&&R<=F?S:L<=F?x:y}g[w]=b&255}if(d===1)for(let w=0;w<a;w++){let S=(m*a+w)*4;p[S]=p[S+1]=p[S+2]=g[w],p[S+3]=255}else for(let w=0;w<a;w++){let S=(m*a+w)*4;p[S]=g[w*d],p[S+1]=g[w*d+1],p[S+2]=g[w*d+2],p[S+3]=255}let M=v;v=g,g=M}return p.width=a,p.height=o,p}async function ac(i,t,e){try{Gl||(Gl=fetch(Vl+"maps.json"+Wl).then(o=>o.json()));let s=atob((await Gl)[i]),r=new Uint8Array(s.length);for(let o=0;o<s.length;o++)r[o]=s.charCodeAt(o);let a=await jx(r.buffer,t,e);if(a)return{w:a.width,h:a.height,d:a,exact:!0}}catch{}let n=await Jx(Vl+i+".png"+Wl);return{w:n.width,h:n.height,d:Kx(n),exact:!1}}var Vl="",Wl="",Gl=null;function Qx(i,t,e,n){let s=256/n,r=Float32Array.from(i),a=new Float32Array(8);for(let o=1;o<e-1;o++)for(let c=1;c<t-1;c++){let l=0;for(let u=-1;u<=1;u++)for(let p=-1;p<=1;p++)(p||u)&&(a[l++]=r[(o+u)*t+c+p]);a.sort();let h=(a[3]+a[4])/2,d=o*t+c,f=r[d]-h;h<3&&Math.abs(f)>s*.6&&(i[d]=r[d]-Math.round(f/s)*s)}}async function xd(i,t,e=""){let n=await(await fetch(i+"world.json"+e)).json();t(.1),Object.assign(z,n),Vl=i,Wl=e;let s=await ac("height",n.HW,n.HH),r=s.d;t(.3);let a=new Float32Array(n.HW*n.HH);for(let u=0;u<a.length;u++)a[u]=((r[u*4]<<8|r[u*4+1])-32768)/n.hscale;Qx(a,n.HW,n.HH,n.hscale);let o=u=>u<=3?u:3+(u-3)*.06;for(let u=0;u<a.length;u++)a[u]=o(a[u]);for(let u of n.lakes)u.level=o(u.level);{let u=n.HW,p=n.HH,v=(n.X1-n.X0)/(u-1),g=(n.Y1-n.Y0)/(p-1),m=300,_=-90,E=(w,S)=>Math.sin(w*.011+S)*.5+Math.sin(w*.029+S*2.3)*.3+Math.sin(w*.071+S*4.1)*.2,M=w=>w*w*(3-2*w);for(let w=0;w<p;w++)for(let S=0;S<u;S++){let x=S*v,y=w*g,b=Math.min(x+E(y,1)*50,(u-1-S)*v+E(y,2)*50,y+E(x,3)*50,(p-1-w)*g+E(x,4)*50);if(b>=m)continue;let T=w*u+S,R=M(Math.max(0,b/m));a[T]>_&&(a[T]=_+(a[T]-_)*R)}}z.H=a,[z.ids,z.veg,z.lakesData]=await Promise.all([ac("ids"),ac("veg"),ac("lakes")]);let c=new Uint8Array(z.lakesData.w*z.lakesData.h);{let u=z.lakesData,p={};for(let v of n.lakes)p[v.id]=v;for(let v=0;v<u.w*u.h;v++){let g=u.d[v*4];g&&p[g]&&u.w===n.HW&&u.h===n.HH&&(a[v]=Math.max(a[v],p[g].level,2)),g&&(c[v]=1),u.d[v*4]=0}}{let u=n.HW,p=n.HH,v=u*p,g=new Uint8Array(v),m=new Int32Array(v),_=new Int32Array(v);for(let S=0;S<v;S++)g[S]=a[S]>=.3?1:0;for(let S=0;S<v;S++){if(!g[S]||m[S])continue;let x=0,y=0;for(_[y++]=S,m[S]=-1;x<y;){let b=_[x++],T=b%u;for(let R of[T>0?b-1:-1,T<u-1?b+1:-1,b-u,b+u])R>=0&&R<v&&g[R]&&!m[R]&&(m[R]=-1,_[y++]=R)}for(let b=0;b<y;b++)m[_[b]]=y}let E=new Uint8Array(v).fill(255),M=0,w=0;for(let S=0;S<v;S++)g[S]&&m[S]>=40&&(E[S]=0,_[w++]=S);for(;M<w;){let S=_[M++],x=S%u,y=S/u|0,b=E[S]+1;if(!(b>4))for(let T=-1;T<=1;T++)for(let R=-1;R<=1;R++){let L=x+R,F=y+T;if(L<0||F<0||L>=u||F>=p)continue;let I=F*u+L;E[I]>b&&(E[I]=b,_[w++]=I)}}for(let S=0;S<v;S++)E[S]<3||(!g[S]||m[S]<6)&&(a[S]=Math.min(a[S],-12))}t(.4);let l=new Dr,h=u=>new Promise((p,v)=>l.load(u,p,void 0,v));[z.colorTex,z.terrTex]=await Promise.all([h(i+"color.jpg"+e),h(i+"terr.png"+e)]),z.colorTex.colorSpace=Oe;{let u=z.colorTex.image,p=u.width,v=u.height,g=z.lakesData.w,m=z.lakesData.h,_=document.createElement("canvas");_.width=p,_.height=v;let E=_.getContext("2d",{willReadFrequently:!0});E.drawImage(u,0,0);let M=E.getImageData(0,0,p,v),w=M.data,S=new Uint8Array(p*v),x=[];for(let y=0;y<v;y++)for(let b=0;b<p;b++){let T=Math.round(b/(p-1)*(g-1)),R=Math.round(y/(v-1)*(m-1)),L=0;for(let F=-2;F<=2&&!L;F++)for(let I=-2;I<=2;I++){let B=T+I,q=R+F;if(B>=0&&q>=0&&B<g&&q<m&&c[q*g+B]){L=1;break}}L&&(S[y*p+b]=1,x.push(y*p+b))}for(let y=0;y<400&&x.length;y++){let b=[],T=[];for(let R of x){let L=R%p,F=R/p|0,I=0,B=0,q=0,X=0;for(let[Z,D]of[[1,0],[-1,0],[0,1],[0,-1],[1,1],[-1,-1],[1,-1],[-1,1]]){let O=L+Z,U=F+D;if(O<0||U<0||O>=p||U>=v)continue;let $=U*p+O;S[$]||(I+=w[$*4],B+=w[$*4+1],q+=w[$*4+2],X++)}X?(w[R*4]=I/X,w[R*4+1]=B/X,w[R*4+2]=q/X,T.push(R)):b.push(R)}for(let R of T)S[R]=0;x=b}E.putImageData(M,0,0),z.colorTex.image=_,z.colorTex.needsUpdate=!0}{let u=z.colorTex.image,p=1024,v=601,g=document.createElement("canvas");g.width=p,g.height=v;let m=g.getContext("2d",{willReadFrequently:!0});m.drawImage(u,0,0,p,v),z.col={w:p,h:v,d:m.getImageData(0,0,p,v).data}}z.terrTex.colorSpace=Oe;for(let u of[z.colorTex,z.terrTex])u.anisotropy=4,u.generateMipmaps=!0,u.minFilter=Zn;t(.55);let d=new Uint16Array(a.length);for(let u=0;u<a.length;u++)d[u]=wr.toHalfFloat(a[u]);let f=new Ei(d,n.HW,n.HH,Wi,Sn);f.minFilter=f.magFilter=Ue,f.needsUpdate=!0,z.heightTex=f,z.lakeById={};for(let u of n.lakes)z.lakeById[u.id]=u;{let u=n.HW,p=n.HH,v=u*p,g=new Uint8Array(v),m=new Int32Array(v),_=new Uint8Array(v);for(let M=0;M<v;M++)g[M]=a[M]>=.3?1:0;let E=new Int32Array(v);for(let M=0;M<v;M++){if(!g[M]||m[M])continue;let w=0,S=0;for(E[S++]=M,m[M]=-1;w<S;){let x=E[w++],y=x%u;for(let b of[y>0?x-1:-1,y<u-1?x+1:-1,x-u,x+u])b>=0&&b<v&&g[b]&&!m[b]&&(m[b]=-1,E[S++]=b)}for(let x=0;x<S;x++)m[E[x]]=S}for(let M=0;M<p;M++)for(let w=0;w<u;w++){let S=M*u+w;if(!g[S]||m[S]<40)continue;let x=1;for(let y=-2;y<=2&&x;y++)for(let b=-2;b<=2;b++){let T=w+b,R=M+y;if(T<0||R<0||T>=u||R>=p||!g[R*u+T]){x=0;break}}_[S]=x}z.solid=_}return z.cell=(n.X1-n.X0)/(n.HW-1),z.cellZ=(n.Y1-n.Y0)/(n.HH-1),z}function Ft(i,t){let e=Math.min(Math.max((i-z.X0)/z.cell,0),z.HW-1.001),n=Math.min(Math.max((t-z.Y0)/z.cellZ,0),z.HH-1.001),s=e|0,r=n|0,a=e-s,o=n-r,c=z.HW,l=z.H,h=l[r*c+s],d=l[r*c+s+1],f=l[(r+1)*c+s],u=l[(r+1)*c+s+1];return(h*(1-a)+d*a)*(1-o)+(f*(1-a)+u*a)*o}function t_(i,t){let e=z.lakesData,n=Math.round((i-z.X0)/z.cell),s=Math.round((t-z.Y0)/z.cellZ);if(n>=0&&s>=0&&n<e.w&&s<e.h){let r=e.d[(s*e.w+n)*4];if(r){let a=z.lakeById[r];if(a)return a.level}}return Ft(i,t)<.3?0:null}function Ai(i,t){return t_(i,t)===null}function En(i,t){let e=Math.round((i-z.X0)/z.cell),n=Math.round((t-z.Y0)/z.cellZ);return e<0||n<0||e>=z.HW||n>=z.HH?!1:z.solid[n*z.HW+e]===1}function oc(i,t){let e=z.veg,n=Math.round((i-z.X0)/(z.X1-z.X0)*(e.w-1)),s=Math.round((t-z.Y0)/(z.Y1-z.Y0)*(e.h-1));if(n<0||s<0||n>=e.w||s>=e.h)return[0,0,0];let r=(s*e.w+n)*4;return[e.d[r]/255,e.d[r+1]/255,e.d[r+2]/255]}function Qs(i,t){let e=z.col,n=Math.round((i-z.X0)/(z.X1-z.X0)*(e.w-1)),s=Math.round((t-z.Y0)/(z.Y1-z.Y0)*(e.h-1));if(!e||n<0||s<0||n>=e.w||s>=e.h)return[.4,.5,.3];let r=(s*e.w+n)*4;return[e.d[r]/255,e.d[r+1]/255,e.d[r+2]/255]}function cc(i,t){let e=z.ids,n=Math.round((i-z.X0)/(z.X1-z.X0)*e.w-.5),s=Math.round((t-z.Y0)/(z.Y1-z.Y0)*e.h-.5);return n<0||s<0||n>=e.w||s>=e.h?-1:e.d[(s*e.w+n)*4]-1}function an(i){let t=i>>>0||1;return()=>(t^=t<<13,t>>>=0,t^=t>>>17,t^=t<<5,t>>>=0,t/4294967296)}var lc=`
float hash12(vec2 p){ vec3 p3 = fract(vec3(p.xyx) * .1031); p3 += dot(p3, p3.yzx + 33.33); return fract((p3.x + p3.y) * p3.z); }
float vnoise(vec2 p){ vec2 i = floor(p), f = fract(p); vec2 u = f*f*(3.0-2.0*f);
  return mix(mix(hash12(i), hash12(i+vec2(1,0)), u.x), mix(hash12(i+vec2(0,1)), hash12(i+vec2(1,1)), u.x), u.y); }
float fbm3(vec2 p){ return vnoise(p)*0.55 + vnoise(p*2.03+7.1)*0.3 + vnoise(p*4.1+3.7)*0.15; }
`;var hc=64,te={uTime:{value:0},uBorder:{value:1},uCloud:{value:0},uNight:{value:0},uOwn:{value:null},uWin:{value:0},uAut:{value:0},uSpr:{value:0},uTerr:{value:null},uHeight:{value:null},uSun:{value:new k(1,1,1)}},fs;function e_(){let{HW:i,HH:t,H:e}=z,n=z.cell,s=z.cellZ;fs=new Float32Array(i*t*3);for(let r=0;r<t;r++)for(let a=0;a<i;a++){let o=e[r*i+Math.max(a-1,0)],c=e[r*i+Math.min(a+1,i-1)],l=e[Math.max(r-1,0)*i+a],h=e[Math.min(r+1,t-1)*i+a],d=(o-c)/(2*n),f=(l-h)/(2*s),u=1,p=Math.hypot(d,u,f),v=(r*i+a)*3;fs[v]=d/p,fs[v+1]=u/p,fs[v+2]=f/p}}function _d(i,t,e){let n=[];for(let s=i;s<t;s+=e)n.push(s);return n.push(t),n}function n_(i,t,e,n,s){let{HW:r,H:a,X0:o,Y0:c,X1:l,Y1:h}=z,d=z.cell,f=z.cellZ,u=_d(i,t,s),p=_d(e,n,s),v=u.length,g=p.length,m=v*g+2*(v+g),_=new Float32Array(m*3),E=new Float32Array(m*3),M=new Float32Array(m*2),w=0,S=(R,L,F)=>{let I=L*r+R;return _[w*3]=o+R*d,_[w*3+1]=a[I]-F,_[w*3+2]=c+L*f,E[w*3]=fs[I*3],E[w*3+1]=fs[I*3+1],E[w*3+2]=fs[I*3+2],M[w*2]=(_[w*3]-o)/(l-o),M[w*2+1]=1-(_[w*3+2]-c)/(h-c),w++};for(let R of p)for(let L of u)S(L,R,0);let x=[];for(let R=0;R<g-1;R++)for(let L=0;L<v-1;L++){let F=R*v+L,I=F+1,B=F+v,q=B+1;x.push(F,B,I,I,B,q)}let y=6+s*6,b=(R,L)=>{let F=w;R.forEach(([I,B])=>S(I,B,y));for(let I=0;I<R.length-1;I++){let B=L(I),q=L(I+1),X=F+I,Z=F+I+1;x.push(B,X,q,q,X,Z,B,q,X,q,Z,X)}};b(u.map(R=>[R,p[0]]),R=>R),b(u.map(R=>[R,p[g-1]]),R=>(g-1)*v+R),b(p.map(R=>[u[0],R]),R=>R*v),b(p.map(R=>[u[v-1],R]),R=>R*v+v-1);let T=new $t;return T.setAttribute("position",new hn(_.subarray(0,w*3),3)),T.setAttribute("normal",new hn(E.subarray(0,w*3),3)),T.setAttribute("uv",new hn(M.subarray(0,w*2),2)),T.setIndex(w>65535?new is(x,1):new ns(x,1)),T.computeBoundingSphere(),T.computeBoundingBox(),T}function i_(){let i=new Be({map:z.colorTex});return te.uTerr.value=z.terrTex,te.uHeight.value=z.heightTex,i.onBeforeCompile=t=>{Object.assign(t.uniforms,te),t.vertexShader=t.vertexShader.replace("#include <common>",`#include <common>
varying vec3 vWPos; varying vec3 vWN;`).replace("#include <project_vertex>",`#include <project_vertex>
vWPos = (modelMatrix * vec4(transformed,1.0)).xyz; vWN = normalize(mat3(modelMatrix) * objectNormal);`),t.fragmentShader=t.fragmentShader.replace("#include <common>",`#include <common>
varying vec3 vWPos; varying vec3 vWN;
uniform float uTime, uBorder, uCloud, uNight, uWin, uAut, uSpr; uniform sampler2D uTerr; uniform sampler2D uOwn;
${lc}
vec3 lin(vec3 c){ return pow(c, vec3(2.2)); }
float bh(vec2 p){ return vnoise(p*0.2) + vnoise(p*0.62)*0.45 + vnoise(p*1.9)*0.15; }
// \u0442\u04E9\u0440\u043B\u04E9\u04E9\u0441 \u0445\u0430\u043C\u0430\u0430\u0440\u0441\u0430\u043D \u0436\u0438\u0436\u0438\u0433 \u0433\u0430\u0434\u0430\u0440\u0433\u044B\u043D \u04E9\u043D\u0434\u04E9\u0440 (\u04E9\u0432\u0441, \u044D\u043B\u0441\u043D\u0438\u0439 \u0434\u043E\u043B\u0433\u0438\u043E\u043D, \u0445\u0430\u0434, \u0446\u0430\u0441)
float hgt(vec2 p, float gk, float sk, float rk, float sn, float dk){
  float h = 0.0;
  if (gk + dk > 0.02) h += (gk*0.7 + dk*0.5) * bh(p);
  if (sk > 0.02) h += sk * (0.32*sin(dot(p, vec2(0.85,0.52))*1.6 + vnoise(p*0.085)*9.0) + 3.0*sin(dot(p, vec2(0.28,0.96))*0.045 + vnoise(p*0.011)*7.0));
  if (rk > 0.02) h += rk * ((1.0 - abs(2.0*vnoise(p*0.22) - 1.0))*1.8 + vnoise(p*0.9)*0.5);
  if (sn > 0.02) h += sn * vnoise(p*0.3)*0.5;
  return h;
}`).replace("#include <map_fragment>",`#include <map_fragment>
vec3 P = vWPos; vec3 N0 = normalize(vWN);
float camD = length(P - cameraPosition);
float detail = 1.0 - smoothstep(500.0, 3200.0, camD);
float near = 1.0 - smoothstep(60.0, 420.0, camD);
float n1 = fbm3(P.xz*0.011);
float n2 = vnoise(P.xz*0.085);
float n3 = vnoise(P.xz*0.43);
float n4 = detail > 0.01 ? vnoise(P.xz*1.9) : 0.5;
vec3 b0 = diffuseColor.rgb;
float land = smoothstep(0.25, 1.4, P.y);
// \u0433\u0430\u0437\u0440\u044B\u043D \u0442\u04E9\u0440\u04E9\u043B: \u04E9\u0432\u0441, \u044D\u043B\u0441, \u0445\u0443\u0443\u0440\u0430\u0439 \u0442\u0430\u043B, \u0445\u0430\u0434, \u0446\u0430\u0441
float gK = smoothstep(0.012, 0.1, b0.g - b0.r) * land;
float sK = smoothstep(0.03, 0.13, b0.r - b0.g) * land;
float dK = (1.0 - gK) * (1.0 - sK) * land;
float rK = smoothstep(11.5, 14.5, P.y + (n1 - 0.5)*3.0) * land;
float snK = max(smoothstep(17.6, 19.8, P.y + (n1 - 0.5)*6.0 + (n3 - 0.5)*1.5),
  smoothstep(-1150.0, -1450.0, P.z + (n1 - 0.5)*260.0)) * land; // \u0445\u043E\u0439\u0434 \u043D\u0443\u0442\u0430\u0433 \u0431\u04AF\u0445\u044D\u043B\u0434\u044D\u044D \u0446\u0430\u0441\u0442\u0430\u0439
vec3 c = b0 * (0.86 + 0.28*fbm3(P.xz*0.0035));
// \u04E9\u0432\u0441: \u04E9\u043D\u0433\u04E9\u043D\u0438\u0439 \u0442\u043E\u043B\u0431\u043E, \u0448\u0438\u0440\u0445\u044D\u0433, \u0445\u0443\u0443\u0440\u0430\u0439 \u0445\u044D\u0441\u044D\u0433, \u0446\u044D\u0446\u044D\u0433
vec3 grassC = mix(c*vec3(0.8, 0.96, 0.76), c*vec3(1.16, 1.08, 0.8), smoothstep(0.28, 0.76, fbm3(P.xz*0.045)));
grassC *= mix(1.0, 0.72 + 0.56*n4, detail*0.9);
grassC = mix(grassC, c*vec3(1.3, 1.08, 0.66), smoothstep(0.7, 0.9, n2)*0.38);
float fh = hash12(floor(P.xz*2.2)), fl = step(0.991 - 0.02*uSpr, fh) * near * gK; // \u0445\u0430\u0432\u0430\u0440 \u0446\u044D\u0446\u044D\u0433 \u043E\u043B\u043E\u043D
grassC = mix(grassC, mix(vec3(0.95, 0.85, 0.25), vec3(0.9, 0.3, 0.5), fract(fh*97.0)), fl*0.85);
// \u0442\u043E\u0434 \u0448\u0430\u0440 \u043D\u043E\u0433\u043E\u043E\u043D \u0437\u04AF\u043B\u044D\u0433 (\u0448\u0438\u043D\u044D \u0445\u044D\u0432 \u043C\u0430\u044F\u0433)
{ float gl = dot(grassC, vec3(0.3, 0.55, 0.15));
  vec3 vivid = mix(lin(vec3(0.36, 0.62, 0.14)), lin(vec3(0.55, 0.74, 0.2)), smoothstep(0.25, 0.8, fbm3(P.xz*0.006 + 3.0)));
  vivid *= 0.82 + 0.36*n2*mix(1.0, n4 + 0.5, detail*0.6);
  grassC = mix(grassC, vivid * clamp(0.35 + 0.75*gl/0.12, 0.45, 1.05), 0.55);
  grassC = mix(vec3(dot(grassC, vec3(0.3, 0.55, 0.15))), grassC, 1.1); }
// \u044D\u043B\u0441: \u043C\u0430\u043D\u0445\u0430\u043D, \u0441\u0430\u043B\u0445\u0438\u043D\u044B \u0434\u043E\u043B\u0433\u0438\u043E\u043D
float dune = sin(dot(P.xz, vec2(0.28, 0.96))*0.045 + n1*7.0);
float rip = sin(dot(P.xz, vec2(0.85, 0.52))*1.6 + n2*9.0 + n3*3.0);
vec3 sandC = c * (0.93 + 0.09*dune + 0.07*rip*detail);
sandC = mix(sandC, sandC*vec3(1.1, 1.0, 0.86), n3*0.5);
sandC = mix(sandC, lin(vec3(0.9, 0.74, 0.46)) * (0.88 + 0.12*dune + 0.08*rip*detail), 0.45); // \u0442\u043E\u0434 \u0430\u043B\u0442\u0430\u043D \u044D\u043B\u0441
// \u0445\u0443\u0443\u0440\u0430\u0439 \u0442\u0430\u043B
vec3 dryC = c * (0.84 + 0.32*mix(n2, n4, detail*0.6));
// \u0445\u0430\u0434: \u0430\u043D \u0446\u0430\u0432
float cr = 1.0 - abs(2.0*vnoise(P.xz*0.22) - 1.0), cr2 = 1.0 - abs(2.0*vnoise(P.xz*0.9 + 5.0) - 1.0);
vec3 rockC = mix(lin(vec3(0.44, 0.41, 0.37)), lin(vec3(0.62, 0.58, 0.52)), n3*0.6 + n1*0.4);
rockC *= (1.0 - 0.45*smoothstep(0.9, 1.0, cr)) * (1.0 - 0.3*smoothstep(0.9, 1.0, cr2)*detail);
// \u0446\u0430\u0441: \u0433\u044F\u043B\u0431\u0430\u0430
vec3 snowC = vec3(0.9, 0.93, 0.99) * (0.9 + 0.1*n3) + step(0.986, hash12(floor(P.xz*4.0))) * near * 0.6;
snowC = mix(snowC, vec3(0.62, 0.8, 0.95), smoothstep(0.55, 0.75, fbm3(P.xz*0.02 + 7.0))*0.55); // \u0445\u04E9\u0445 \u043C\u04E9\u0441\u04E9\u043D \u0442\u043E\u043B\u0431\u043E
vec3 lc = grassC*gK + sandC*sK + dryC*dK;
lc = mix(lc, rockC, rK*0.85);
lc = mix(lc, snowC, snK);
// \u0443\u043B\u0438\u0440\u0430\u043B: \u043D\u0430\u043C\u0430\u0440 \u0448\u0430\u0440\u0433\u0430\u043B, \u04E9\u0432\u04E9\u043B \u0446\u0430\u0441 (\u0445\u043E\u0439\u0434 \u043D\u0443\u0442\u0430\u0433\u0442 \u0438\u0445), \u0445\u0430\u0432\u0430\u0440 \u0448\u0438\u043D\u044D \u043D\u043E\u0433\u043E\u043E\u043D; \u04E9\u043C\u043D\u04E9\u0434 \u0445\u0430\u043B\u0443\u0443\u043D \u0431\u04AF\u0441, \u0446\u04E9\u043B\u0434 \u0431\u0430\u0433\u0430
{ float lat = smoothstep(4600.0, 3000.0, P.z + (n1 - 0.5)*500.0);
  vec3 autC = mix(lin(vec3(0.78, 0.68, 0.3)), lin(vec3(0.76, 0.54, 0.24)), smoothstep(0.3, 0.8, n1));
  autC *= (0.9 + 0.2*n3) * mix(1.0, 0.85 + 0.3*n4, detail*0.5);
  lc = mix(lc, autC, uAut * gK * (0.3 + 0.32*lat));
  lc = mix(lc, lc*vec3(0.9, 1.1, 0.86), uSpr * gK * lat);
  float wc = clamp(uWin*1.7 - (1.0 - lat)*1.3 - (n1 - 0.5)*0.9 - (n3 - 0.5)*0.12 - 0.2, 0.0, 1.0) * (1.0 - 0.9*sK) * (1.0 - snK);
  lc = mix(lc, vec3(0.86, 0.9, 0.96) * (0.92 + 0.08*n3), wc); }
c = mix(c, lc, land);
float wet = (1.0 - smoothstep(0.0, 2.2, P.y)) * step(-0.3, P.y);
c *= 1.0 - 0.22*wet;
vec4 tr = texture2D(uTerr, vMapUv);
float edge = smoothstep(0.6, 0.95, tr.a);
float fill = step(0.02, tr.a) * (0.03 + 0.17*smoothstep(250.0, 2400.0, camD));
c = mix(c, tr.rgb, uBorder * fill * (1.0 - edge));
c = mix(c, mix(tr.rgb, vec3(1.0, 0.92, 0.7), 0.3) * 1.2, uBorder * edge * (0.45 + 0.4*smoothstep(150.0, 1200.0, camD)) * step(0.5, P.y));
// \u044D\u0437\u044D\u043B\u0441\u044D\u043D \u043D\u0443\u0442\u0430\u0433: \u0442\u0430\u043D\u044B (\u0430\u043B\u0442\u0430\u043D) \u04E9\u043D\u0433\u04E9\u04E9\u0440 \u0431\u0443\u0434\u043D\u0430, \u0445\u0438\u043B \u043D\u044C \u0442\u043E\u0434
{ float om = texture2D(uOwn, vMapUv).r, oL = step(0.3, P.y);
  float far = smoothstep(200.0, 2400.0, camD);
  float own = smoothstep(0.42, 0.58, om) * oL;
  vec3 oc = lin(vec3(1.0, 0.8, 0.3));
  float strp = step(0.55, fract((P.x + P.z) * 0.0075)) * smoothstep(700.0, 1600.0, camD); // \u043E\u0439\u0440\u043E\u043E\u0441 \u0437\u0443\u0440\u0430\u0430\u0441\u0433\u04AF\u0439 (\u0442\u0430\u0440\u0438\u0430\u043D \u0442\u0430\u043B\u0431\u0430\u0439 \u0448\u0438\u0433 \u0445\u0430\u0440\u0430\u0433\u0434\u0430\u0445\u0433\u04AF\u0439)
  c = mix(c, oc * (0.95 + 0.2*strp), own * (0.3 + 0.3*far + 0.12*strp));
  float oe = (1.0 - smoothstep(0.0, 0.12 + 0.25*far, abs(om - 0.5))) * oL;
  c = mix(c, lin(vec3(1.0, 0.86, 0.35)) * 1.3, oe); }
diffuseColor.rgb = c;`).replace("#include <normal_fragment_maps>",`#include <normal_fragment_maps>
if (detail > 0.01) {
  float e = 0.6, h0 = hgt(P.xz, gK, sK, rK, snK, dK);
  vec2 gr = vec2(hgt(P.xz + vec2(e, 0.0), gK, sK, rK, snK, dK) - h0, hgt(P.xz + vec2(0.0, e), gK, sK, rK, snK, dK) - h0) / e;
  vec3 nW = normalize(N0 - vec3(gr.x, 0.0, gr.y) * detail * 0.9);
  normal = normalize((viewMatrix * vec4(nW, 0.0)).xyz);
}`)},i.customProgramCacheKey=()=>"terrain5",i}var uc=class{constructor(t){e_(),this.mat=i_(),this.depthMat=null,this.chunks=[];let{HW:e,HH:n}=z;for(let s=0;s<n-1;s+=hc)for(let r=0;r<e-1;r+=hc){let a=Math.min(r+hc,e-1),o=Math.min(s+hc,n-1),c=new _n,l={i0:r,i1:a,j0:s,j1:o,grp:c,lods:{},cur:-1,center:new k},h=this.lod(l,8);h.computeBoundingBox();let d=h.boundingBox;d.getCenter(l.center),l.box=d.clone(),l.box.min.y-=60,t.add(c),this.chunks.push(l)}this.frustum=new ri,this.m4=new Vt}lod(t,e){if(!t.lods[e]){let n=n_(t.i0,t.i1,t.j0,t.j1,e),s=new le(n,this.mat);s.receiveShadow=!0,s.castShadow=e<=2,s.visible=!1,s.matrixAutoUpdate=!1,s.frustumCulled=!1,t.grp.add(s),t.lods[e]=s}return t.lods[e].geometry}update(t,e){this.m4.multiplyMatrices(t.projectionMatrix,t.matrixWorldInverse),this.frustum.setFromProjectionMatrix(this.m4);let n=t.position,s=e<1?.6:1;for(let r of this.chunks){let a=this.frustum.intersectsBox(r.box);if(r.grp.visible=a,!a)continue;let o=r.box.distanceToPoint(n),c=o<900*s?1:o<2600*s?2:o<6500*s?4:8;if(c!==r.cur){this.lod(r,c);for(let l in r.lods)r.lods[l].visible=+l===c;r.cur=c}}}};var On={uSunDir:{value:new k(.5,.6,.4).normalize()},uSunCol:{value:new Lt(1,.95,.85)},uSkyCol:{value:new Lt(.6,.75,.9)},uDeep:{value:new Lt(735843)},uShallow:{value:new Lt(3123120)},uAmb:{value:1}},yd=`
uniform float uTime, uNight, uAmb, uLake; uniform sampler2D uHeight; uniform vec4 uBounds;
uniform vec3 uSunDir, uSunCol, uSkyCol, uDeep, uShallow;
varying vec3 vWPos;
${lc}
float wv(vec2 p, float t){
  return vnoise(p*0.045 + t*vec2(0.045,0.028))*1.0 + vnoise(p*0.12 - t*vec2(0.035,0.065))*0.55
       + vnoise(p*0.33 + t*vec2(0.11,-0.05))*0.28 + vnoise(p*0.9 - t*vec2(0.2,0.13))*0.12;
}
vec3 shade(vec3 base, vec3 n, vec3 V, float foam, float specK){
  vec3 L = normalize(uSunDir);
  float fr = 0.02 + 0.98*pow(1.0 - max(dot(n, V), 0.0), 5.0);
  vec3 col = base * (0.35*uAmb + 0.65*max(dot(n, L), 0.0)*uSunCol);
  col = mix(col, uSkyCol, fr*0.55);
  vec3 R = reflect(-V, n);
  col += uSunCol * pow(max(dot(R, L), 0.0), 140.0) * 2.2 * specK;
  col += uSunCol * pow(max(dot(R, L), 0.0), 18.0) * 0.12 * specK;
  col = mix(col, vec3(0.95,0.97,1.0)*(0.45 + 0.55*uSunCol), foam);
  return col;
}`;function vd(){return new Re({uniforms:ci.merge([xt.fog,{}]),vertexShader:`
varying vec3 vWPos; attribute float bed; varying float vBed;
#include <fog_pars_vertex>
void main(){ vBed = bed; vec4 wp = modelMatrix * vec4(position,1.0); vWPos = wp.xyz; vec4 mvPosition = viewMatrix * wp; gl_Position = projectionMatrix * mvPosition;
#include <fog_vertex>
}`,fragmentShader:`
${yd}
#include <fog_pars_fragment>
// \u0447\u0438\u0433\u043B\u044D\u043B\u0442\u044D\u0439 \u0434\u043E\u043B\u0433\u0438\u043E\u043D (Gerstner \u043C\u0430\u044F\u0433\u0438\u0439\u043D): \u04E9\u043D\u0434\u04E9\u0440
float sw(vec2 p, float t){
  return sin(dot(p, vec2(0.016, 0.009)) - t*0.9)*1.0 + sin(dot(p, vec2(-0.011, 0.019)) - t*0.75)*0.8
       + sin(dot(p, vec2(0.031, -0.006)) - t*1.3)*0.45 + sin(dot(p, vec2(0.007, 0.034)) - t*1.1)*0.4;
}
varying float vBed;
void main(){
  vec2 uv = (vWPos.xz - uBounds.xy) / uBounds.zw;
  float inside = step(0.0, uv.x)*step(uv.x, 1.0)*step(0.0, uv.y)*step(uv.y, 1.0);
  float th = vBed; // \u0451\u0440\u043E\u043E\u043B\u044B\u043D \u04E9\u043D\u0434\u04E9\u0440 \u0442\u043E\u0440\u044B\u043D \u043E\u0440\u043E\u0439\u0433\u043E\u043E\u0441 (CPU): \u0442\u0435\u043A\u0441\u0442\u0443\u0440\u0430\u0430\u0441 \u0445\u0430\u043C\u0430\u0430\u0440\u0430\u0445\u0433\u04AF\u0439, \u0443\u0442\u0441\u0430\u043D \u0434\u044D\u044D\u0440 \u0430\u043B\u0434\u0430\u0430 \u0433\u0430\u0440\u0430\u0445\u0433\u04AF\u0439
  float depth = uLake > 0.5 ? 12.0 : vWPos.y - th;
  vec3 V = normalize(cameraPosition - vWPos);
  float camD = length(cameraPosition - vWPos);
  float det = 1.0 - smoothstep(800.0, 6000.0, camD);
  float near = 1.0 - smoothstep(80.0, 700.0, camD);
  vec2 p = vWPos.xz; float t = uTime;
  // \u0442\u043E\u043C \u0434\u043E\u043B\u0433\u0438\u043E\u043D + \u0436\u0438\u0436\u0438\u0433 \u0434\u043E\u043B\u0433\u0438\u043E\u043D
  float e = 1.2, w0 = wv(p, t), s0 = sw(p, t);
  float sx = sw(p + vec2(e, 0.0), t) - s0, sz = sw(p + vec2(0.0, e), t) - s0;
  float swK = 0.9 * smoothstep(0.0, 12.0, depth) * (0.4 + 0.6*det);
  vec3 n = normalize(vec3(-((wv(p + vec2(e,0.0), t) - w0)*2.2*det + sx*swK*1.6)/e, 1.0, -((wv(p + vec2(0.0,e), t) - w0)*2.2*det + sz*swK*1.6)/e));
  if (near > 0.01) { // \u043E\u0439\u0440\u043E\u043E\u0441: \u043D\u0430\u0440\u0438\u0439\u043D \u0434\u043E\u043B\u0433\u0438\u043E\u043D\u0442 \u0433\u0430\u0434\u0430\u0440\u0433\u0430
    float q0 = vnoise(p*1.3 + t*vec2(0.5, 0.3)), qx = vnoise((p + vec2(0.3, 0.0))*1.3 + t*vec2(0.5, 0.3)), qz = vnoise((p + vec2(0.0, 0.3))*1.3 + t*vec2(0.5, 0.3));
    n = normalize(n + vec3(q0 - qx, 0.0, q0 - qz) * 1.4 * near);
  }
  // \u0433\u04AF\u043D\u0438\u0439 \u04E9\u043D\u0433\u04E9: \u044D\u0440\u044D\u0433 \u043E\u0439\u0440 \u043D\u043E\u0433\u043E\u043E\u0432\u0442\u043E\u0440 \u0446\u044D\u043D\u0445\u044D\u0440, \u0433\u04AF\u043D \u0445\u0430\u0440 \u0445\u04E9\u0445
  vec3 base = mix(uShallow*1.2, mix(uShallow*0.75, uDeep, 0.55), smoothstep(0.5, 14.0, depth));
  base = mix(base, uDeep, smoothstep(14.0, 60.0, depth));
  base = mix(base, uShallow*1.35 + vec3(0.04, 0.05, 0.02), (1.0 - smoothstep(0.0, 3.5, depth))*0.65);
  // \u0434\u043E\u043B\u0433\u0438\u043E\u043D\u044B \u043E\u0440\u043E\u0439\u0434 \u0433\u044D\u0440\u044D\u043B \u043D\u044D\u0432\u0442\u0440\u044D\u0445
  base += uShallow * 0.25 * smoothstep(0.6, 2.0, s0) * smoothstep(4.0, 20.0, depth);
  // \u044D\u0440\u0433\u0438\u0439\u043D \u0445\u04E9\u04E9\u0441: \u044D\u0440\u044D\u0433 \u0440\u04AF\u04AF \u0438\u0440\u044D\u0445 \u0434\u043E\u043B\u0433\u0438\u043E\u043D\u044B \u0437\u0443\u0440\u0430\u0430\u0441
  float sh = 1.0 - smoothstep(0.0, 5.0, depth);
  float bn = vnoise(p*0.15 + t*0.05);
  float band1 = smoothstep(0.82, 0.97, fract(depth*0.45 - t*0.22 + bn*0.8)) * (1.0 - smoothstep(0.0, 4.5, depth));
  float band2 = smoothstep(0.86, 0.98, fract(depth*0.3 - t*0.15 + bn*1.3 + 0.5)) * (1.0 - smoothstep(0.0, 3.0, depth));
  float edgeF = 1.0 - smoothstep(0.0, 0.7, depth + (bn - 0.5)*0.4);
  float foam = max(max(band1, band2*0.8) * smoothstep(0.2, 0.6, vnoise(p*0.45 + t*0.25)), edgeF*0.9) * (1.0 - smoothstep(350.0, 800.0, camD)); // \u044D\u0440\u0433\u0438\u0439\u043D \u0445\u04E9\u04E9\u0441 \u0437\u04E9\u0432\u0445\u04E9\u043D \u043E\u0439\u0440\u043E\u043E\u0441
  foam *= 0.5 + 0.5*sh;
  // \u0434\u0430\u043B\u0430\u0439\u043D \u0446\u0430\u0433\u0430\u0430\u043D \u0434\u0430\u043B
  float cap = smoothstep(1.7, 2.4, s0 + (vnoise(p*0.2 - t*0.3) - 0.5)*1.4) * smoothstep(0.3, 0.7, vnoise(p*0.6 + t*0.4)) * near * smoothstep(10.0, 30.0, depth);
  foam = clamp(foam + cap*0.55, 0.0, 1.0); // \u0434\u0430\u043B\u0430\u0439\u043D \u0446\u0430\u0433\u0430\u0430\u043D \u0442\u043E\u043B\u0431\u044B\u0433 \u0445\u0430\u0441\u0441\u0430\u043D
  // \u0442\u044D\u043D\u0433\u044D\u0440\u0438\u0439\u043D \u043E\u0439\u043B\u0442 + \u043D\u0430\u0440\u043D\u044B \u0433\u044F\u043B\u0431\u0430\u0430
  vec3 L = normalize(uSunDir);
  vec3 R = reflect(-V, n);
  float fr = 0.02 + 0.98*pow(1.0 - max(dot(n, V), 0.0), 5.0);
  vec3 sky = mix(uSkyCol*1.18, uSkyCol*0.72, pow(clamp(R.y, 0.0, 1.0), 0.6));
  vec3 col = base * (0.35*uAmb + 0.65*max(dot(n, L), 0.0)*uSunCol);
  col = mix(col, sky, clamp(fr*0.85 + 0.06, 0.0, 1.0));
  float sp = max(dot(R, L), 0.0);
  col += uSunCol * (pow(sp, 220.0)*3.0 + pow(sp, 22.0)*0.16) * (1.0 - uNight*0.5);
  float gl = step(0.93, hash12(floor(p*2.5 + t*1.5))) * pow(sp, 6.0) * near;
  col += uSunCol * gl * 1.6;
  col = mix(col, vec3(0.95, 0.97, 1.0)*(0.45 + 0.55*uSunCol), foam);
  float a = mix(0.32, 0.96, smoothstep(0.0, 8.0, depth)) * smoothstep(0.0, 0.6, depth); // \u0433\u0430\u0437\u0440\u044B\u043D \u0434\u044D\u044D\u0433\u04AF\u04AF\u0440 \u0433\u04AF\u0435\u0445\u044D\u043D \u0443\u0441 \u0445\u0430\u0440\u0430\u0433\u0434\u0430\u0445\u0433\u04AF\u0439
  if (uLake > 0.5) a *= smoothstep(0.0, 1.5, vWPos.y - th); // \u043D\u0443\u0443\u0440\u044B\u043D \u044D\u0440\u044D\u0433 \u0437\u04E9\u04E9\u043B\u04E9\u043D
  a = max(a, foam*0.92);
  gl_FragColor = vec4(col, a);
  #include <tonemapping_fragment>
  #include <colorspace_fragment>
  #include <fog_fragment>
}`,transparent:!0,depthWrite:!1,fog:!0})}function s_(){return new Re({uniforms:ci.merge([xt.fog,{}]),vertexShader:`
varying vec3 vWPos; varying vec2 vUv;
#include <fog_pars_vertex>
void main(){ vUv = uv; vec4 wp = modelMatrix * vec4(position,1.0); vWPos = wp.xyz; vec4 mvPosition = viewMatrix * wp; gl_Position = projectionMatrix * mvPosition;
#include <fog_vertex>
}`,fragmentShader:`
${yd}
varying vec2 vUv;
#include <fog_pars_fragment>
void main(){
  vec3 V = normalize(cameraPosition - vWPos);
  float t = uTime;
  float fl = vnoise(vec2(vUv.x*0.25 - t*1.6, vUv.y*4.0)) * 0.6 + vnoise(vec2(vUv.x*0.9 - t*2.6, vUv.y*9.0))*0.4;
  vec3 n = normalize(vec3((fl - 0.5)*0.5, 1.0, (vnoise(vec2(vUv.x*0.5 - t*2.0, vUv.y*6.0)) - 0.5)*0.5));
  float edge = smoothstep(0.0, 0.3, vUv.y) * smoothstep(1.0, 0.7, vUv.y);
  vec3 base = mix(uShallow*1.1, uDeep*1.4, edge*0.7);
  float foam = smoothstep(0.75, 0.95, fl) * 0.25;
  vec3 col = shade(base, n, V, foam, 0.8);
  gl_FragColor = vec4(col, 0.92*smoothstep(0.0, 0.18, vUv.y)*smoothstep(1.0, 0.82, vUv.y));
  #include <tonemapping_fragment>
  #include <colorspace_fragment>
  #include <fog_fragment>
}`,transparent:!0,depthWrite:!1,fog:!0,polygonOffset:!0,polygonOffsetFactor:-2,polygonOffsetUnits:-2})}function Xl(i,t){return Object.assign(i.uniforms,{uLake:{value:t?1:0},uTime:te.uTime,uNight:te.uNight,uHeight:te.uHeight},On,{uBounds:{value:new ve(z.X0,z.Y0,z.X1-z.X0,z.Y1-z.Y0)}}),i}function Md(i){let t=[],e=[],n=[],s=(x,y,b,T,R=-60)=>{let L=t.length/3;t.push(x,0,y,b,0,y,x,0,T,b,0,T),n.push(R,R,R,R),e.push(L,L+2,L+1,L+1,L+2,L+3)};{let y=z.HW,b=z.HH,T=z.H,R=new Map,L=(I,B)=>{let q=B*y+I,X=R.get(q);return X===void 0&&(X=t.length/3,t.push(z.X0+I*z.cell,0,z.Y0+B*z.cellZ),n.push(Math.max(T[q],-60)),R.set(q,X)),X};for(let I=0;I<b-1;I+=4)for(let B=0;B<y-1;B+=4){let q=1e9,X=-1e9;for(let O=Math.max(I-1,0);O<=Math.min(I+4+1,b-1);O++)for(let U=Math.max(B-1,0);U<=Math.min(B+4+1,y-1);U++){let $=T[O*y+U];q=Math.min(q,$),X=Math.max(X,$)}if(q>=1)continue;let Z=Math.min(B+4,y-1),D=Math.min(I+4,b-1);if(X<-8){let O=t.length/3,U=($,H)=>Math.max(-60,Math.min(-8,T[H*y+$]));t.push(z.X0+B*z.cell,0,z.Y0+I*z.cellZ,z.X0+Z*z.cell,0,z.Y0+I*z.cellZ,z.X0+B*z.cell,0,z.Y0+D*z.cellZ,z.X0+Z*z.cell,0,z.Y0+D*z.cellZ),n.push(U(B,I),U(Z,I),U(B,D),U(Z,D)),e.push(O,O+2,O+1,O+1,O+2,O+3);continue}for(let O=I;O<D;O++)for(let U=B;U<Z;U++){let $=L(U,O),H=L(U+1,O),P=L(U,O+1),V=L(U+1,O+1);e.push($,P,H,H,P,V)}}let F=15e3;s(z.X0-F,z.Y0-F,z.X1+F,z.Y0),s(z.X0-F,z.Y1,z.X1+F,z.Y1+F),s(z.X0-F,z.Y0,z.X0,z.Y1),s(z.X1,z.Y0,z.X1+F,z.Y1)}let r=new $t;r.setAttribute("position",new Mt(t,3)),r.setAttribute("bed",new Mt(n,1)),r.setIndex(e);let a=new le(r,Xl(vd()));a.renderOrder=2,i.add(a);let o=[],c=[],l=z.lakesData,h=l.w,d=l.h,f=l.d,u=(x,y)=>x<0||y<0||x>=h||y>=d?0:f[(y*h+x)*4],p=new Map,v=(x,y,b)=>{let T=y*h+x,R=p.get(T);return R===void 0&&(R=o.length/3,o.push(z.X0+x*z.cell,b,z.Y0+y*z.cellZ),p.set(T,R)),R};for(let x=0;x<d-1;x++)for(let y=0;y<h-1;y++){let b=u(y,x)||u(y+1,x)||u(y,x+1)||u(y+1,x+1);if(!b)continue;let T=z.lakeById[b]?z.lakeById[b].level:1,R=v(y,x,T),L=v(y+1,x,T),F=v(y,x+1,T),I=v(y+1,x+1,T);c.push(R,F,L,L,F,I)}let g=new $t;g.setAttribute("position",new Mt(o,3)),g.setAttribute("bed",new Mt(new Float32Array(o.length/3),1)),g.setIndex(c);let m=new le(g,Xl(vd(),!0));m.renderOrder=2,i.add(m);let _=[],E=[],M=[];for(let x of z.rivers){let y=x.p,b=[];for(let B=0;B<y.length;B+=2)b.push(new Ut(y[B],y[B+1]));let T=b.length;for(let B=2;B<b.length;B++)if(Ft(b[B].x,b[B].y)<-.5){T=B+1;break}let R=b.slice(0,T);if(R.length<2)continue;let L=2.2+x.w*1.9,F=0,I=_.length/3;for(let B=0;B<R.length;B++){let q=R[Math.max(B-1,0)],X=R[Math.min(B+1,R.length-1)],Z=X.x-q.x,D=X.y-q.y,O=Math.hypot(Z,D)||1,U=-D/O,$=Z/O,H=R[B].x,P=R[B].y;B&&(F+=R[B].distanceTo(R[B-1]));let V=Math.max(Ft(H,P),Ft(H+U*L,P+$*L),Ft(H-U*L,P-$*L),Ft(H+Z/O*6,P+D/O*6),Ft(H-Z/O*6,P-D/O*6))+.5;if(V=Math.max(V,.35),_.push(H+U*L,V,P+$*L,H-U*L,V,P-$*L),E.push(F,0,F,1),B){let Q=I+B*2;M.push(Q-2,Q-1,Q,Q,Q-1,Q+1)}}}let w=new $t;w.setAttribute("position",new Mt(_,3)),w.setAttribute("uv",new Mt(E,2)),w.setIndex(M);let S=new le(w,Xl(s_()));return S.renderOrder=1,i.add(S),{sea:a,lakes:m,rivers:S}}var ae=(i,t,e)=>new Lt(i,t,e),dc=[{name:"\u04E8\u0434\u04E9\u0440",el:40,az:215,sun:ae(1,.95,.84),si:3.5,hs:ae(.62,.74,.98),hg:ae(.44,.42,.3),hi:.85,fog:ae(.74,.83,.93),top:ae(.28,.5,.86),hor:ae(.8,.87,.95),deep:ae(.04,.23,.42),sh:ae(.16,.6,.65),night:0,exp:1.06},{name:"\u04AE\u0434\u044D\u0448",el:9,az:250,sun:ae(1,.6,.32),si:2.6,hs:ae(.55,.55,.78),hg:ae(.38,.26,.2),hi:.95,fog:ae(.96,.7,.52),top:ae(.22,.3,.6),hor:ae(1,.64,.4),deep:ae(.05,.16,.32),sh:ae(.22,.45,.5),night:.15,exp:1.05},{name:"\u0428\u04E9\u043D\u04E9",el:40,az:140,sun:ae(.55,.65,.95),si:.75,hs:ae(.16,.22,.4),hg:ae(.05,.05,.08),hi:.55,fog:ae(.05,.07,.14),top:ae(.008,.015,.05),hor:ae(.07,.1,.2),deep:ae(.01,.04,.09),sh:ae(.03,.12,.16),night:1,exp:1.1},{name:"\u04E8\u0433\u043B\u04E9\u04E9",el:14,az:110,sun:ae(1,.82,.66),si:2.3,hs:ae(.6,.68,.9),hg:ae(.42,.38,.32),hi:1,fog:ae(.88,.86,.9),top:ae(.35,.55,.88),hor:ae(.98,.86,.78),deep:ae(.05,.22,.38),sh:ae(.2,.55,.6),night:0,exp:1}],fc=class{constructor(t,e){this.renderer=e,this.sun=new Br(16777215,2.5),this.sun.castShadow=!0;let n=this.sun.shadow;n.mapSize.set(2048,2048),n.bias=-6e-4,n.normalBias=.6,n.radius=1.5,n.camera.near=10,n.camera.far=6e3,t.add(this.sun,this.sun.target),this.hemi=new Ur(16777215,4473924,1),t.add(this.hemi),t.fog=new Sr(16777215,1e3,2e4),this.su={uTop:{value:ae(0,0,0)},uHor:{value:ae(0,0,0)},uSunDir:On.uSunDir,uSunCol:On.uSunCol,uNight:te.uNight,uTime:te.uTime},this.dome=new le(new yn(1,32,16),new Re({uniforms:this.su,side:$e,depthWrite:!1,depthTest:!1,fog:!1,vertexShader:"varying vec3 vD; void main(){ vD = normalize(position); vec4 p = projectionMatrix * modelViewMatrix * vec4(position,1.0); gl_Position = p.xyww; }",fragmentShader:`uniform vec3 uTop, uHor, uSunDir, uSunCol; uniform float uNight, uTime; varying vec3 vD;
        float h(vec3 p){ return fract(sin(dot(p, vec3(12.9898,78.233,45.164)))*43758.5453); }
        void main(){ vec3 d = normalize(vD); float y = max(d.y, 0.0);
          vec3 c = mix(uHor, uTop, pow(y, 0.55));
          float s = max(dot(d, normalize(uSunDir)), 0.0);
          c += uSunCol * (pow(s, 600.0)*3.0 + pow(s, 12.0)*0.25*(1.0 - uNight*0.7));
          if (uNight > 0.01) { vec3 q = floor(d*420.0); float st = step(0.9975, h(q)) * smoothstep(0.02, 0.25, y);
            c += vec3(st) * uNight * (0.6 + 0.4*sin(uTime*2.0 + h(q)*30.0)); }
          gl_FragColor = vec4(c, 1.0);
          #include <tonemapping_fragment>
          #include <colorspace_fragment>
        }`})),this.dome.renderOrder=-10,this.dome.frustumCulled=!1,t.add(this.dome),this.cur=this.lerpable(dc[0]),this.idx=0,this.from=null,this.t=1,this.apply(this.cur)}lerpable(t){return{...t,sun:t.sun.clone(),hs:t.hs.clone(),hg:t.hg.clone(),fog:t.fog.clone(),top:t.top.clone(),hor:t.hor.clone(),deep:t.deep.clone(),sh:t.sh.clone()}}next(){return this.idx=(this.idx+1)%dc.length,this.from=this.lerpable(this.cur),this.t=0,dc[this.idx].name}apply(t){let e=he.degToRad(t.el),n=he.degToRad(t.az);On.uSunDir.value.set(Math.sin(n)*Math.cos(e),Math.sin(e),-Math.cos(n)*Math.cos(e)).normalize(),this.sun.color.copy(t.sun),this.sun.intensity=t.si,this.hemi.color.copy(t.hs),this.hemi.groundColor.copy(t.hg),this.hemi.intensity=t.hi,this.su.uTop.value.copy(t.top),this.su.uHor.value.copy(t.hor),On.uSunCol.value.copy(t.sun).multiplyScalar(Math.min(t.si/2.6,1)),On.uSkyCol.value.copy(t.hor).lerp(t.top,.4),On.uDeep.value.copy(t.deep),On.uShallow.value.copy(t.sh),On.uAmb.value=t.hi,te.uNight.value=t.night,this.renderer.toneMappingExposure=t.exp,this.fogCol=t.fog}update(t,e,n,s,r){if(this.t<1){this.t=Math.min(1,this.t+t/2.2);let l=this.t*this.t*(3-2*this.t),h=this.from,d=dc[this.idx],f=this.cur;for(let p of["el","si","hi","night","exp"])f[p]=h[p]+(d[p]-h[p])*l;let u=(d.az-h.az+540)%360-180;f.az=h.az+u*l;for(let p of["sun","hs","hg","fog","top","hor","deep","sh"])f[p].copy(h[p]).lerp(d[p],l);this.apply(f)}this.dome.position.copy(e.position),this.dome.scale.setScalar(e.far*.9),r.fog.color.copy(this.fogCol),r.fog.near=s*1.2+400,r.fog.far=s*4.5+6e3;let a=he.clamp(s*.9,160,1600),o=this.sun.shadow.camera;o.left=-a,o.right=a,o.top=a,o.bottom=-a,o.updateProjectionMatrix();let c=On.uSunDir.value;this.sun.target.position.copy(n),this.sun.position.copy(n).addScaledVector(c,2500),this.sun.shadow.intensity=s<2600?he.smoothstep(2600-s,0,600)*(1-this.cur.night*.6):0,this.renderer.shadowMap.autoUpdate=this.sun.shadow.intensity>.01}};var Kt={rot:!1,w:0,h:0};function ps(i,t){return Kt.rot?{x:t,y:innerWidth-i}:{x:i,y:t}}var Sd=Math.PI/180,pc=class{constructor(t,e){this.cam=t,this.el=e,this.t=new k(1500,0,2700),this.dist=2600,this.yaw=0,this.tilt=0,this.vel=new Ut,this.anim=null,this.onTap=null,this.onMove=null,this.minD=55,this.maxD=3400,this.ray=new ai,this.bind()}pitch(){return 58*Sd}update(t){if(this.anim){let r=this.anim;r.t=Math.min(1,r.t+t/r.dur);let a=r.t<.5?4*r.t**3:1-(-2*r.t+2)**3/2;this.t.lerpVectors(r.t0,r.t1,a),this.dist=Math.exp(Math.log(r.d0)+(Math.log(r.d1)-Math.log(r.d0))*a+Math.sin(Math.PI*a)*r.hop),this.yaw=r.y0+(r.y1-r.y0)*a,this.tilt=r.tl0+(r.tl1-r.tl0)*a,r.t>=1&&(this.anim=null)}else this.vel.lengthSq()>.01&&!this.down&&(this.panPx(this.vel.x*t*60,this.vel.y*t*60),this.vel.multiplyScalar(Math.pow(.04,t)));this.yaw=0,this.tilt=0,this.clamp(),this.t.y=Math.max(Ft(this.t.x,this.t.z),0);let e=this.pitch(),n=this.cam;n.position.set(this.t.x+Math.sin(this.yaw)*Math.cos(e)*this.dist,this.t.y+Math.sin(e)*this.dist,this.t.z+Math.cos(this.yaw)*Math.cos(e)*this.dist);let s=Math.max(Ft(n.position.x,n.position.z),0)+6+this.dist*.04;n.position.y<s&&(n.position.y=s),n.lookAt(this.t),n.near=Math.max(.8,this.dist*.015),n.far=this.dist*6+26e3,n.updateProjectionMatrix()}clamp(){let t=Math.min(this.dist,this.maxD),e=250+t*.85,n=200+t*.65,s=150+t*.45,r=z.reach||{x0:-9200,x1:5050,z0:-300,z1:6600};this.t.x=he.clamp(this.t.x,Math.min(z.X0+e,r.x0),Math.max(z.X1-e,r.x1)),this.t.z=he.clamp(this.t.z,Math.min(z.Y0+n,r.z0),Math.max(z.Y1-s,r.z1)),this.dist=he.clamp(this.dist,this.minD,this.maxD)}scale(){return this.dist*2*Math.tan(this.cam.fov*Sd/2)/Kt.h}panPx(t,e){let n=this.scale(),s=this.pitch(),r=Math.cos(this.yaw),a=Math.sin(this.yaw),o=Math.min(1/Math.sin(s),2.2);this.t.x+=(-t*r-e*a*o)*n,this.t.z+=(t*a-e*r*o)*n,this.onMove&&this.onMove()}groundAt(t,e){let n=new Ut(t/Kt.w*2-1,-(e/Kt.h)*2+1);this.ray.setFromCamera(n,this.cam);let s=new cn(new k(0,1,0),-this.t.y),r=new k;return this.ray.ray.intersectPlane(s,r)?r:null}zoomAt(t,e,n){let s=he.clamp(this.dist*t,this.minD,this.maxD),r=s/this.dist;if(e!=null){let a=this.groundAt(e,n);a&&this.t.lerp(new k(a.x,this.t.y,a.z),1-r)}this.dist=s}flyTo(t,e,n,s={}){let r=new k(t,0,e),a=s.yaw??this.yaw,o=(a-this.yaw+Math.PI*3)%(Math.PI*2)-Math.PI;a=this.yaw+o;let c=this.t.distanceTo(r);this.anim={t:0,dur:s.dur||he.clamp(.7+c/3500,.8,2.2),t0:this.t.clone(),t1:r,d0:this.dist,d1:n,y0:this.yaw,y1:a,tl0:this.tilt,tl1:s.tilt??this.tilt,hop:s.hop??Math.min(c/2500,1.4)}}bind(){let t=this.el,e=new Map,n=0,s=null,r=0,a=0,o=()=>{let[l,h]=[...e.values()];return{a:l,b:h,d:Math.hypot(l.x-h.x,l.y-h.y),ang:Math.atan2(h.y-l.y,h.x-l.x),mx:(l.x+h.x)/2,my:(l.y+h.y)/2}};t.addEventListener("pointerdown",l=>{t.setPointerCapture(l.pointerId),e.set(l.pointerId,ps(l.clientX,l.clientY)),this.down=!0,this.anim=null,this.vel.set(0,0),e.size===1&&(n=0),e.size===2&&(s=o())}),t.addEventListener("pointermove",l=>{if(!e.has(l.pointerId))return;let h=ps(l.clientX,l.clientY),d=e.get(l.pointerId);if(e.set(l.pointerId,h),e.size===1){let f=h.x-d.x,u=h.y-d.y;n+=Math.abs(f)+Math.abs(u),this.panPx(f,u);let p=performance.now(),v=Math.max(p-r,8);r=p,this.vel.set(f*16/v,u*16/v)}else if(e.size===2&&s){let f=o();n=99,this.zoomAt(s.d/Math.max(f.d,1),f.mx,f.my),this.panPx(f.mx-s.mx,f.my-s.my),s=f}});let c=l=>{let h=e.get(l.pointerId);e.delete(l.pointerId),e.size<2&&(s=null),e.size===1&&this.vel.set(0,0),e.size===0&&(this.down=!1,h&&n<8&&(a=performance.now(),this.onTap&&this.onTap(h.x,h.y),this.vel.set(0,0)),performance.now()-r>80&&this.vel.set(0,0))};t.addEventListener("pointerup",c),t.addEventListener("pointercancel",c),t.addEventListener("wheel",l=>{l.preventDefault();let h=ps(l.clientX,l.clientY);this.anim=null,this.zoomAt(l.deltaY<0?1/1.15:1.15,h.x,h.y)},{passive:!1}),t.addEventListener("gesturestart",l=>l.preventDefault())}};var ql=[{n:"\u041A\u0430\u0441\u0442\u0438\u043B\u044C",x:-8666,y:3162,p:17e3,ty:"heavy",c:"#c0392b",kg:"s1"},{n:"\u0410\u0440\u0430\u0433\u043E\u043D",x:-8221,y:2979,p:14e3,ty:"archer",c:"#e67e22",kg:"a"},{n:"\u0424\u0440\u0430\u043D\u0446",x:-7987,y:1987,p:26e3,ty:"heavy",c:"#2e86c1",kg:"d"},{n:"\u0410\u043D\u0433\u043B\u0438",x:-8365,y:1614,p:2e4,ty:"archer",c:"#c0392b",kg:"s5"},{n:"\u0410\u0440\u0438\u0443\u043D \u0420\u043E\u043C\u044B\u043D",x:-7245,y:1913,p:28e3,ty:"heavy",c:"#7f8c8d",kg:"s3"},{n:"\u0421\u0438\u0446\u0438\u043B\u0438",x:-6751,y:3173,p:18e3,ty:"heavy",c:"#16a085",kg:"s6"},{n:"\u041F\u0430\u043F\u044B\u043D \u0443\u043B\u0441",x:-7047,y:2885,p:13e3,ty:"heavy",c:"#f1c40f",kg:"s5"},{n:"\u0414\u0430\u043D\u0438",x:-7345,y:948,p:13e3,ty:"heavy",c:"#c0392b",kg:"c"},{n:"\u041D\u043E\u0440\u0432\u0435\u0433",x:-7358,y:-167,p:11e3,ty:"heavy",c:"#2e86c1",kg:"s1"},{n:"\u0428\u0432\u0435\u0434",x:-6733,y:275,p:1e4,ty:"heavy",c:"#f1c40f",kg:"a"},{n:"\u041F\u043E\u043B\u044C\u0448",x:-6399,y:1690,p:15e3,ty:"heavy",c:"#c0392b",kg:"a"},{n:"\u0423\u043D\u0433\u0430\u0440",x:-6326,y:2346,p:22e3,ty:"cav",c:"#16a085",kg:"c"},{n:"\u0411\u043E\u043B\u0433\u0430\u0440",x:-5817,y:2895,p:12e3,ty:"cav",c:"#27ae60",kg:"s6"},{n:"\u041B\u0438\u0442\u0432\u0430",x:-5928,y:1301,p:12e3,ty:"cav",c:"#8e44ad",kg:"s5"},{n:"\u041B\u0438\u0432\u043E\u043D",x:-6031,y:903,p:13e3,ty:"heavy",c:"#ecf0f1",kg:"s3"},{n:"\u041D\u043E\u0432\u0433\u043E\u0440\u043E\u0434",x:-5298,y:482,p:14e3,ty:"heavy",c:"#2e86c1",kg:"s4"},{n:"\u0412\u043B\u0430\u0434\u0438\u043C\u0438\u0440-\u0421\u0443\u0437\u0434\u0430\u043B\u044C",x:-4432,y:939,p:16e3,ty:"heavy",c:"#c0392b",kg:"b"},{n:"\u0420\u044F\u0437\u0430\u043D\u044C",x:-4488,y:1269,p:1e4,ty:"heavy",c:"#d68910",kg:"b"},{n:"\u041A\u0438\u0435\u0432",x:-5445,y:1886,p:14e3,ty:"heavy",c:"#f1c40f",kg:"s4"},{n:"\u0413\u0430\u043B\u0438\u0447-\u0412\u043E\u043B\u044B\u043D\u044C",x:-5909,y:2029,p:12500,ty:"heavy",c:"#8e44ad",kg:"b"},{n:"\u0412\u043E\u043B\u0433\u0438\u0439\u043D \u0411\u0443\u043B\u0433\u0430\u0440",x:-3723,y:1114,p:11500,ty:"archer",c:"#16a085",kg:"e"},{n:"\u0411\u0430\u0440\u0443\u0443\u043D \u041A\u0438\u043F\u0447\u0430\u043A",x:-4808,y:2302,p:15e3,ty:"cav",c:"#d68910",kg:"e"},{n:"\u0414\u043E\u0440\u043D\u043E\u0434 \u041A\u0438\u043F\u0447\u0430\u043A",x:-3058,y:2129,p:14e3,ty:"cav",c:"#e67e22",kg:"e"},{n:"\u0413\u04AF\u0440\u0436",x:-4018,y:3012,p:15e3,ty:"cav",c:"#c0392b",kg:"s6"},{n:"\u0410\u0437\u0435\u0440\u0431\u0430\u0439\u0436\u0430\u043D",x:-3881,y:3454,p:14e3,ty:"cav",c:"#2e86c1",kg:"e"},{n:"\u041A\u0438\u043B\u0438\u043A\u0438\u0439\u043D \u0410\u0440\u043C\u0435\u043D",x:-4826,y:3596,p:8500,ty:"archer",c:"#8e44ad",kg:"s6"},{n:"\u0422\u0440\u0430\u043F\u0435\u0437\u0443\u043D\u0434",x:-4642,y:3217,p:9e3,ty:"heavy",c:"#d68910",kg:"s6"},{n:"\u041D\u0438\u043A\u0435\u0439 (\u0412\u0438\u0437\u0430\u043D\u0442\u0438)",x:-5316,y:3224,p:16e3,ty:"heavy",c:"#8e44ad",kg:"s6"},{n:"\u0421\u044D\u043B\u0436\u04AF\u043A \u0420\u0443\u043C",x:-5175,y:3503,p:17e3,ty:"cav",c:"#16a085",kg:"e"},{n:"\u0410\u0431\u0431\u0430\u0441\u0438\u0434",x:-3954,y:3981,p:16e3,ty:"cav",c:"#1c1c1c",kg:"e"},{n:"\u0410\u044E\u0431\u0438\u0434 (\u0415\u0433\u0438\u043F\u0435\u0442)",x:-5399,y:4456,p:24e3,ty:"cav",c:"#27ae60",kg:"e"},{n:"\u0410\u044E\u0431\u0438\u0434 (\u0421\u0438\u0440\u0438)",x:-4818,y:4013,p:18e3,ty:"cav",c:"#27ae60",kg:"e"},{n:"\u0425\u0438\u0436\u0430\u0437",x:-4470,y:5280,p:8500,ty:"cav",c:"#f1c40f",kg:"e"},{n:"\u0419\u0435\u043C\u0435\u043D",x:-4074,y:5896,p:8e3,ty:"archer",c:"#c0392b",kg:"e"},{n:"\u0410\u043B\u0430\u043C\u0443\u0442",x:-3490,y:3701,p:13e3,ty:"archer",c:"#7f8c8d",kg:"e"},{n:"\u0425\u043E\u0440\u0435\u0437\u043C",x:-2613,y:3094,p:3e4,ty:"cav",c:"#2e86c1",kg:"e"},{n:"\u041C\u0430\u0432\u0435\u0440\u0430\u043D\u043D\u0430\u0445\u0440",x:-1938,y:3286,p:19e3,ty:"cav",c:"#16a085",kg:"e"},{n:"\u0425\u043E\u0440\u0430\u0441\u0430\u043D",x:-2700,y:3704,p:17e3,ty:"cav",c:"#d68910",kg:"e"},{n:"\u0424\u0430\u0440\u0441",x:-3293,y:4444,p:12e3,ty:"archer",c:"#8e44ad",kg:"e"},{n:"\u0413\u0435\u0440\u0430\u0442",x:-2380,y:3923,p:13e3,ty:"cav",c:"#c0392b",kg:"e"},{n:"\u0413\u0430\u0437\u043D\u0438",x:-1797,y:4013,p:12e3,ty:"cav",c:"#27ae60",kg:"e"},{n:"\u0425\u0430\u0440 \u0425\u044F\u0442\u0430\u043D",x:-1176,y:2898,p:16e3,ty:"archer",c:"#2e86c1",kg:"j"},{n:"\u0410\u043B\u044C\u043C\u043E\u0445\u0430\u0434",x:-8986,y:4225,p:2e4,ty:"cav",c:"#16a085",kg:"e"},{n:"\u0422\u043B\u0435\u043C\u0441\u0435\u043D",x:-8318,y:3875,p:1e4,ty:"cav",c:"#d68910",kg:"e"},{n:"\u0425\u0430\u0444\u0441\u0438\u0434",x:-7318,y:3728,p:12e3,ty:"cav",c:"#f1c40f",kg:"e"},{n:"\u041D\u0443\u0431\u0438",x:-5465,y:5576,p:8e3,ty:"archer",c:"#8e44ad",kg:"e"},{n:"\u042D\u0444\u0438\u043E\u043F",x:-4564,y:6225,p:1e4,ty:"heavy",c:"#27ae60",kg:"s6"},{n:"\u041C\u0430\u043B\u0438",x:-9e3,y:6365,p:11e3,ty:"archer",c:"#f1c40f",kg:"e"},{n:"\u041A\u0430\u043D\u0435\u043C",x:-6893,y:6065,p:8500,ty:"cav",c:"#c0392b",kg:"e"},{n:"\u0414\u0435\u043B\u0438",x:-979,y:4562,p:22e3,ty:"cav",c:"#27ae60",kg:"f"},{n:"\u0411\u0435\u043D\u0433\u0430\u043B",x:124,y:4830,p:11e3,ty:"archer",c:"#e67e22",kg:"f"},{n:"\u0413\u0443\u0434\u0436\u0430\u0440\u0430\u0442",x:-1402,y:5056,p:1e4,ty:"heavy",c:"#c0392b",kg:"f"},{n:"\u042F\u0434\u0430\u0432\u0430",x:-1126,y:5393,p:12e3,ty:"cav",c:"#d68910",kg:"f"},{n:"\u041F\u0430\u043D\u0434\u044C\u044F",x:-884,y:6426,p:12500,ty:"heavy",c:"#8e44ad",kg:"f"},{n:"\u0422\u04E9\u0432\u0434 (\u0421\u0430\u043A\u044C\u044F)",x:-67,y:4603,p:12e3,ty:"heavy",c:"#c0392b",kg:"j"},{n:"\u041F\u0430\u0433\u0430\u043D",x:613,y:5404,p:11e3,ty:"heavy",c:"#f1c40f",kg:"g"},{n:"\u041A\u0445\u043C\u0435\u0440",x:1520,y:6075,p:14e3,ty:"heavy",c:"#16a085",kg:"g"},{n:"\u0414\u0430\u0439 \u0412\u044C\u0435\u0442",x:1657,y:5441,p:12500,ty:"archer",c:"#2e86c1",kg:"j"},{n:"\u0414\u0430\u043B\u0438",x:1054,y:4816,p:10500,ty:"cav",c:"#8e44ad",kg:"j"},{n:"\u0427\u0430\u043C\u043F\u0430",x:1979,y:6059,p:8500,ty:"archer",c:"#d68910",kg:"g"},{n:"\u041A\u043E\u0440\u0451",x:3695,y:3471,p:15e3,ty:"archer",c:"#2e86c1",kg:"i"},{n:"\u042F\u043F\u043E\u043D (\u041A\u0430\u043C\u0430\u043A\u0443\u0440\u0430)",x:4867,y:3759,p:16e3,ty:"heavy",c:"#c0392b",kg:"h"},{n:"\u042E\u0433\u0440\u0430",x:-1819,y:142,p:8500,ty:"archer",c:"#27ae60",kg:"e"},{n:"\u0422\u0430\u0442\u0430\u0440",x:2150,y:2650,p:150,ty:"cav",c:"#d4a017",kg:"mn",mn:1},{n:"\u0422\u0430\u0439\u0447\u0443\u0443\u0434",x:1950,y:2250,p:300,ty:"archer",c:"#d4a017",kg:"mn",mn:1},{n:"\u041C\u044D\u0440\u0433\u0438\u0434",x:1450,y:2050,p:500,ty:"heavy",c:"#d4a017",kg:"mn",mn:1},{n:"\u0425\u044D\u0440\u044D\u0439\u0434",x:1100,y:2350,p:800,ty:"cav",c:"#d4a017",kg:"mn",mn:1},{n:"\u041D\u0430\u0439\u043C\u0430\u043D",x:300,y:2400,p:1200,ty:"archer",c:"#d4a017",kg:"mn",mn:1},{n:"\u0416\u0430\u043B\u0430\u0439\u0440",x:2900,y:2100,p:1700,ty:"heavy",c:"#d4a017",kg:"mn",mn:1},{n:"\u0425\u043E\u043D\u0433\u0438\u0440\u0430\u0434",x:3e3,y:2600,p:2300,ty:"cav",c:"#d4a017",kg:"mn",mn:1},{n:"\u041C\u0430\u043D\u0433\u0443\u0434",x:2300,y:3350,p:3e3,ty:"archer",c:"#d4a017",kg:"mn",mn:1},{n:"\u0423\u0439\u0433\u0443\u0440",x:250,y:3400,p:4e3,ty:"heavy",c:"#d4a017",kg:"j"},{n:"\u0422\u0430\u043D\u0433\u0443\u0434",x:1200,y:3200,p:5200,ty:"cav",c:"#d4a017",kg:"j"},{n:"\u0410\u043B\u0442\u0430\u043D \u0443\u043B\u0441",x:3e3,y:3500,p:6800,ty:"archer",c:"#d4a017",kg:"j"},{n:"\u041A\u0438\u043F\u0447\u0430\u043A",x:250,y:1600,p:9e3,ty:"heavy",c:"#d4a017",kg:"e"}];var wn={n:"\u041C\u0438\u043D\u0438\u0439 \u043D\u0443\u0442\u0430\u0433",x:1500,y:2700,p:0,ty:"cav",c:"#ffd770",kg:"mn",home:1},Yl={heavy:"\u0425\u04AF\u043D\u0434 \u044F\u0432\u0433\u0430\u043D",cav:"\u041C\u043E\u0440\u044C\u0442",archer:"\u0425\u0430\u0440\u0432\u0430\u0430\u0447",foot:"\u042F\u0432\u0433\u0430\u043D"},Bn=i=>String(Math.round(i)).replace(/\B(?=(\d{3})+(?!\d))/g,","),r_={euro:["\u041A\u0430\u0441\u0442\u0438\u043B\u044C","\u0410\u0440\u0430\u0433\u043E\u043D","\u0424\u0440\u0430\u043D\u0446","\u0410\u043D\u0433\u043B\u0438","\u0410\u0440\u0438\u0443\u043D \u0420\u043E\u043C\u044B\u043D","\u0421\u0438\u0446\u0438\u043B\u0438","\u041F\u0430\u043F\u044B\u043D \u0443\u043B\u0441","\u041F\u043E\u043B\u044C\u0448","\u0423\u043D\u0433\u0430\u0440","\u041B\u0438\u0442\u0432\u0430","\u041B\u0438\u0432\u043E\u043D"],nordic:["\u0414\u0430\u043D\u0438","\u041D\u043E\u0440\u0432\u0435\u0433","\u0428\u0432\u0435\u0434"],rus:["\u041D\u043E\u0432\u0433\u043E\u0440\u043E\u0434","\u0412\u043B\u0430\u0434\u0438\u043C\u0438\u0440-\u0421\u0443\u0437\u0434\u0430\u043B\u044C","\u0420\u044F\u0437\u0430\u043D\u044C","\u041A\u0438\u0435\u0432","\u0413\u0430\u043B\u0438\u0447-\u0412\u043E\u043B\u044B\u043D\u044C"],byz:["\u0411\u043E\u043B\u0433\u0430\u0440","\u0413\u04AF\u0440\u0436","\u041A\u0438\u043B\u0438\u043A\u0438\u0439\u043D \u0410\u0440\u043C\u0435\u043D","\u0422\u0440\u0430\u043F\u0435\u0437\u0443\u043D\u0434","\u041D\u0438\u043A\u0435\u0439 (\u0412\u0438\u0437\u0430\u043D\u0442\u0438)","\u042D\u0444\u0438\u043E\u043F"],islam:["\u0412\u043E\u043B\u0433\u0438\u0439\u043D \u0411\u0443\u043B\u0433\u0430\u0440","\u0410\u0437\u0435\u0440\u0431\u0430\u0439\u0436\u0430\u043D","\u0421\u044D\u043B\u0436\u04AF\u043A \u0420\u0443\u043C","\u0410\u0431\u0431\u0430\u0441\u0438\u0434","\u0410\u044E\u0431\u0438\u0434 (\u0415\u0433\u0438\u043F\u0435\u0442)","\u0410\u044E\u0431\u0438\u0434 (\u0421\u0438\u0440\u0438)","\u0425\u0438\u0436\u0430\u0437","\u0419\u0435\u043C\u0435\u043D","\u0425\u043E\u0440\u0435\u0437\u043C","\u041C\u0430\u0432\u0435\u0440\u0430\u043D\u043D\u0430\u0445\u0440","\u0425\u043E\u0440\u0430\u0441\u0430\u043D","\u0424\u0430\u0440\u0441","\u0413\u0435\u0440\u0430\u0442","\u0413\u0430\u0437\u043D\u0438","\u0410\u043B\u044C\u043C\u043E\u0445\u0430\u0434","\u0422\u043B\u0435\u043C\u0441\u0435\u043D","\u0425\u0430\u0444\u0441\u0438\u0434","\u0414\u0435\u043B\u0438"],alamut:["\u0410\u043B\u0430\u043C\u0443\u0442"],sahel:["\u041C\u0430\u043B\u0438","\u041A\u0430\u043D\u0435\u043C","\u041D\u0443\u0431\u0438"],india:["\u0411\u0435\u043D\u0433\u0430\u043B","\u0413\u0443\u0434\u0436\u0430\u0440\u0430\u0442","\u042F\u0434\u0430\u0432\u0430","\u041F\u0430\u043D\u0434\u044C\u044F"],tibet:["\u0422\u04E9\u0432\u0434 (\u0421\u0430\u043A\u044C\u044F)"],seasia:["\u041F\u0430\u0433\u0430\u043D","\u041A\u0445\u043C\u0435\u0440","\u0427\u0430\u043C\u043F\u0430"],china:["\u0414\u0430\u0439 \u0412\u044C\u0435\u0442","\u0414\u0430\u043B\u0438","\u0422\u0430\u043D\u0433\u0443\u0434","\u0410\u043B\u0442\u0430\u043D \u0443\u043B\u0441","\u041A\u043E\u0440\u0451"],japan:["\u042F\u043F\u043E\u043D (\u041A\u0430\u043C\u0430\u043A\u0443\u0440\u0430)"],oasis:["\u0423\u0439\u0433\u0443\u0440"],khitan:["\u0425\u0430\u0440 \u0425\u044F\u0442\u0430\u043D"],forest:["\u042E\u0433\u0440\u0430"]},Zl={};for(let[i,t]of Object.entries(r_))for(let e of t)Zl[e]=i;var dn=ql.map((i,t)=>({...i,id:t,style:Zl[i.n]||"steppe"}));dn.push({...wn,id:ql.length,style:"home"});var jr={euro:"cross",nordic:"cross",rus:"cross",byz:"cross",islam:"crescent",alamut:"crescent",sahel:"crescent",india:"wheel",tibet:"wheel",seasia:"wheel",china:"sun",japan:"sun",oasis:"sun",khitan:"sun",forest:"tree",steppe:"flame",home:"flame",homeDf:"flame"},a_=[{n:"\u0425\u044D\u043D\u0442\u0438\u0439",c:"#e0b030",x:1600,y:2700},{n:"\u041E\u043D\u043E\u043D",c:"#d9534f",x:2400,y:2150},{n:"\u0425\u044D\u0440\u043B\u044D\u043D",c:"#e67e22",x:2700,y:2950},{n:"\u0425\u0430\u043D\u0433\u0430\u0439",c:"#2e86c1",x:1500,y:1500},{n:"\u0410\u043B\u0442\u0430\u0439",c:"#8e44ad",x:700,y:1900},{n:"\u0413\u043E\u0432\u044C",c:"#16a085",x:700,y:3e3},{n:"\u0422\u0443\u0443\u043B",c:"#95a5a6",x:1700,y:3700},{n:"\u0425\u04E9\u0432\u0441\u0433\u04E9\u043B",c:"#27ae60",x:500,y:900},{n:"\u0421\u044D\u043B\u044D\u043D\u0433\u044D",c:"#c0392b",x:2500,y:3800},{n:"\u041E\u0440\u0445\u043E\u043D",c:"#5dade2",x:2600,y:900}],o_={\u0425\u044D\u043D\u0442\u0438\u0439:[1680,2640]},c_=[{x:1939,y:332,lv:5,p:1762},{x:921,y:2704,lv:2,p:257},{x:833,y:3577,lv:3,p:603},{x:1478,y:921,lv:5,p:1762},{x:1894,y:1401,lv:4,p:1103},{x:945,y:1870,lv:3,p:603},{x:1963,y:1680,lv:3,p:603},{x:1950,y:4086,lv:4,p:1103},{x:1208,y:3796,lv:3,p:603},{x:2844,y:202,lv:5,p:1762},{x:1457,y:3273,lv:2,p:257},{x:516,y:741,lv:5,p:1762},{x:1727,y:851,lv:4,p:1103},{x:2392,y:579,lv:5,p:1762},{x:2696,y:583,lv:5,p:1762},{x:2565,y:3035,lv:3,p:603},{x:2065,y:3242,lv:2,p:257},{x:1979,y:544,lv:5,p:1762},{x:2370,y:1127,lv:5,p:1762},{x:1280,y:2776,lv:1,p:60}],$l=dn.length,qi=a_.map(i=>{let t=o_[i.n];return{...i,zx:i.x,zy:i.y,x:t?t[0]:i.x,y:t?t[1]:i.y,kind:"clan",style:"clan",id:$l++}}),mc=c_.map(i=>({...i,n:"\u0414\u044D\u044D\u0440\u044D\u043C\u0447\u0434\u0438\u0439\u043D \u0431\u0430\u0430\u0437",c:"#1c1814",kind:"camp",style:"camp",id:$l++})),l_=[{n:"\u0411\u0430\u0442-\u042D\u0440\u0434\u044D\u043D\u044D",l:3,cl:"\u041E\u043D\u043E\u043D"},{n:"\u0421\u0430\u0440\u043D\u0430\u0439",l:7,cl:"\u0425\u044D\u0440\u043B\u044D\u043D"},{n:"\u0413\u0430\u043D\u0437\u043E\u0440\u0438\u0433",l:12,cl:"\u0425\u0430\u043D\u0433\u0430\u0439"},{n:"\u041D\u043E\u043C\u0438\u043D",l:19,cl:"\u0422\u0443\u0443\u043B"},{n:"\u0422\u04E9\u043C\u04E9\u0440-\u041E\u0447\u0438\u0440",l:28,cl:"\u0410\u043B\u0442\u0430\u0439"},{n:"\u0425\u0443\u043B\u0430\u043D",l:45,cl:"\u0421\u044D\u043B\u044D\u043D\u0433\u044D"}],Ed=i=>i>=25?3:i>=10?2:1,wd={1:"\u0413\u044D\u0440 \u0445\u043E\u0440\u043E\u043E",2:"\u0425\u044D\u0440\u044D\u043C\u0442 \u0445\u043E\u0442",3:"\u0418\u0445 \u043E\u0440\u0434\u043E\u043D"},bd=l_.map((i,t)=>{let e=qi.find(s=>s.n===i.cl)||qi[0],n=t*2.4+.7;return{...i,lv:i.l,p:Math.round(400+i.l*i.l*55),c:e.c,x:e.x+Math.cos(n)*190,y:e.y+Math.sin(n)*190,kind:"player",style:"player",id:$l++}}),fn=dn.concat(qi,mc,bd);jr.clan="flame";jr.camp="skull";jr.player="flame";function Td(i){let t=dn.find(s=>s.home);t.x=wn.x=i.C.x,t.y=wn.y=i.C.y,t.gid="city",t.df=i.me&&i.me.df||[0,0,0],t.style="homeDf";let e=new Set;for(let s of i.ents){if(s.t!=="kingdom")continue;let r=dn.find(a=>!a.home&&a.gid==null&&a.n===s.n&&Math.hypot(a.x-s.x,a.y-s.y)<160);r&&(r.gid=s.id,r.p=s.p,s.ty&&(r.ty=s.ty),e.add(s.id))}for(let s of dn)!s.home&&s.gid==null&&(s.skip=1);for(let s of i.ents)s.t!=="kingdom"||e.has(s.id)||dn.push({n:s.n,x:s.x,y:s.y,p:s.p,ty:s.ty,c:s.c||"#c0392b",kg:"a",id:dn.length,style:Zl[s.n]||"steppe",gid:s.id});let n=dn.length;qi.length=0;for(let s of i.clans)qi.push({n:s.n,c:s.c,zx:s.x,zy:s.y,x:s.hx,y:s.hy,kind:"clan",style:"clan",ci:s.i,my:!!s.my,id:n++});mc.length=0;for(let s of i.ents)s.t==="camp"&&!s.hq&&mc.push({x:s.x,y:s.y,lv:s.lv||1,p:s.p,n:"\u0414\u044D\u044D\u0440\u044D\u043C\u0447\u0434\u0438\u0439\u043D \u0431\u0430\u0430\u0437",c:"#1c1814",kind:"camp",style:"camp",gid:s.id,id:n++});bd.length=0,fn.length=0,fn.push(...dn.filter(s=>!s.skip),...qi,...mc)}var xc=i=>new Lt(i),gs=i=>(i=i.index?i.toNonIndexed():i,i.computeVertexNormals(),i),nt=gs(new Et(1,1,1).translate(0,.5,0)),Ad={},Rd={},At=i=>Ad[i]||(Ad[i]=gs(new ye(1,1,1,i,1).translate(0,.5,0))),qt=i=>Rd[i]||(Rd[i]=gs(new we(1,1,i,1).translate(0,.5,0))),Cd={},tr=(i,t)=>Cd[i+"_"+t]||(Cd[i+"_"+t]=gs(new ye(i,1,1,t,1).translate(0,.5,0))),ms=gs(new yn(1,10,5,0,Math.PI*2,0,Math.PI/2)),ta=(i,t)=>gs(new Pr(i.map(([e,n])=>new Ut(e,n)),t)),h_=ta([[0,0],[.75,.05],[1,.35],[.85,.7],[.4,1],[.12,1.25],[.05,1.55],[0,1.6]],8),u_=ta([[0,0],[1,0],[1,.12],[.85,.2],[.8,.55],[.6,.85],[.3,1],[.18,1.08],[.18,1.3],[.1,1.9],[0,2.3]],10),Jl=ta([[0,0],[1,0],[1,.25],[.95,.55],[.8,.85],[.55,1.1],[.3,1.25],[.38,1.3],[.2,1.38],[0,1.5]],8),Pd=ta([[0,0],[1,0],[1,.3],[.85,.35],[.85,.6],[.7,.65],[.7,.85],[.5,.9],[.45,1.1],[.25,1.2],[0,1.5]],8),ui=ta([[1.25,-.05],[1.05,.08],[.78,.3],[.45,.62],[.06,1],[0,1]],4).rotateY(Math.PI/4),Ri=(()=>{let i=new $t,t=[-.5,0,-.5,.5,0,-.5,0,1,-.5,-.5,0,.5,0,1,.5,.5,0,.5,-.5,0,-.5,0,1,-.5,0,1,.5,-.5,0,-.5,0,1,.5,-.5,0,.5,.5,0,-.5,.5,0,.5,0,1,.5,.5,0,-.5,0,1,.5,0,1,-.5];return i.setAttribute("position",new Mt(t,3)),gs(i)})(),Kl=new Vt,Id=new me,Ld=new Pe,d_=new k,f_=new k,Dd=new kt,jn=new k,gc=class{constructor(t){this.M=t,this.P=[],this.N=[],this.C=[],this.G=[],this.A=[],this.top=0,this.flags=[],this.smoke=[],this.lights=[],this.k=0,this.ty=t.elements[13],this.sc=Math.hypot(t.elements[0],t.elements[1],t.elements[2])}add(t,e,n,s,r,a,o,c,l=0,h=0,d=0,f=0){Ld.set(d,l,f),Id.setFromEuler(Ld),Kl.compose(f_.set(n,s,r),Id,d_.set(a,o,c)).premultiply(this.M),Dd.getNormalMatrix(Kl);let u=t.attributes.position.array,p=t.attributes.normal.array,v=e.isColor?e:xc(e),g=Math.sin(++this.k*12.9898+this.ty)*43758.5453,m=.92+.16*(g-Math.floor(g)),_=h?v:{r:v.r*m,g:v.g*m,b:v.b*m};for(let E=0;E<u.length;E+=3)jn.set(u[E],u[E+1],u[E+2]).applyMatrix4(Kl),this.P.push(jn.x,jn.y,jn.z),jn.y>this.top&&(this.top=jn.y),this.A.push((jn.y-this.ty)/this.sc),jn.set(p[E],p[E+1],p[E+2]).applyMatrix3(Dd).normalize(),this.N.push(jn.x,jn.y,jn.z),this.C.push(_.r,_.g,_.b),this.G.push(h)}wp(t,e,n){return new k(t,e,n).applyMatrix4(this.M)}flag(t,e,n,s=7,r="#5a4632"){this.add(At(5),r,t,e,n,.35,s,.35),this.flags.push(this.wp(t,e+s-.2,n))}win(t,e,n,s=0,r=1,a=1.4){this.add(nt,"#3a2a18",t,e,n,r,a,.25,s,1),this.lights.push(this.wp(t,e+a/2,n))}geom(){let t=new $t;return t.setAttribute("position",new Mt(this.P,3)),t.setAttribute("normal",new Mt(this.N,3)),t.setAttribute("color",new Mt(this.C,3)),t.setAttribute("glow",new Mt(this.G,1)),t.setAttribute("ao",new Mt(this.A,1)),t.computeBoundingSphere(),t}};function Yi(i,t,e,n,s,r,a=Math.PI/2){let o=[];for(let c=0;c<e;c++){let l=c/e*Math.PI*2+Math.PI/e;o.push([Math.cos(l)*t,Math.sin(l)*t])}for(let c=0;c<e;c++){let[l,h]=o[c],[d,f]=o[(c+1)%e],u=(l+d)/2,p=(h+f)/2,v=Math.hypot(d-l,f-h),g=-Math.atan2(f-h,d-l),m=Math.atan2(p,u);if(Math.abs((m-a+Math.PI*3)%(Math.PI*2)-Math.PI)<Math.PI/e*.9){let M=(d-l)/v,w=(f-h)/v,S=(v-7)/2;i.add(nt,s,l+M*S/2,0,h+w*S/2,S,n,2.2,g),i.add(nt,s,d-M*S/2,0,f-w*S/2,S,n,2.2,g),i.add(nt,s,u,n*.75,p,7.5,n*.55,3,g),i.add(nt,"#2a1e14",u,0,p,4,n*.7,3.2,g)}else i.add(nt,s,u,0,p,v,n,2.2,g);let E=Math.floor(v/3.2);for(let M=0;M<E;M++){let w=(M+.5)/E;i.add(nt,s,l+(d-l)*w,n,h+(f-h)*w,1.4,1.1,2.4,g)}}return o.forEach(([c,l])=>r(c,l)),o}function be(i,t,e,n,s=[]){let r=[],a=0;for(;r.length<t&&a++<t*30;){let o=i()*Math.PI*2,c=e+Math.sqrt(i())*(n-e),l=Math.cos(o)*c,h=Math.sin(o)*c;s.some(([d,f,u])=>Math.hypot(l-d,h-f)<u)||r.some(([d,f])=>Math.hypot(l-d,h-f)<5.2)||r.push([l,h,i()*Math.PI])}return r}function Ql(i,t,e,n,s,r,a,o=4+t()*2.5,c=3.5+t()*2,l=3+t()*2.2,h=2.2){let d=Math.sin(s),f=Math.cos(s),u=(v,g)=>e+f*v+d*g,p=(v,g)=>n-d*v+f*g;if(i.add(nt,di("#8a8174",1),e,0,n,o+.3,.6,c+.3,s),i.add(nt,r,e,.5,n,o,l-.5,c,s),i.add(Ri,a,e,l,n,c+.8,h,o+.8,s+Math.PI/2),i.add(nt,di("#5a3e28",1),e,l-.25,n,o+.2,.3,c+.2,s),i.add(nt,"#4a3322",u(-o*.2,c/2+.05),.5,p(-o*.2,c/2+.05),1,1.9,.2,s),t()<.75&&i.win(u(o*.22,c/2+.1),l*.42,p(o*.22,c/2+.1),s,.8,.9),t()<.5&&i.win(u(0,-c/2-.1),l*.42,p(0,-c/2-.1),s,.8,.9),t()<.55){let v=o*(t()-.5)*.6;i.add(nt,"#6e6458",u(v,-c*.15),l+h*.35,p(v,-c*.15),.7,h*.9,.7,s)}}function nr(i,t,e,n,s,r,a=4+t()*3,o=4+t()*3,c=2.8+t()*2.5){let l=Math.sin(s),h=Math.cos(s),d=(u,p)=>e+h*u+l*p,f=(u,p)=>n-l*u+h*p;i.add(nt,"#3a2a1c",d(0,o/2+.05),0,f(0,o/2+.05),1,1.9,.2,s);for(let u of[-a/2+.3,a/2-.3])i.add(nt,di(r,.85),d(u,0),c+.4,f(u,0),.4,.6,o+.3,s);t()<.35&&i.add(At(6),"#a0623a",d(a*.25,-o*.2),c+.45,f(a*.25,-o*.2),.45,.9,.45),i.add(nt,di(r,.9),e,c,n,a+.3,.45,o+.3,s),t()<.6&&i.win(e+Math.sin(s)*(o/2+.1),c*.35,n+Math.cos(s)*(o/2+.1),s,.9,1.3)}function di(i,t){let e=xc(i);return e.multiplyScalar(t),e}function zn(i,t,e,n=1,s="#f1ece0",r="#f4efe4",a="#c0502a"){i.add(At(10),r,t,0,e,3*n,2.3*n,3*n),i.add(qt(10),s,t,2.3*n,e,3.25*n,1.6*n,3.25*n),i.add(nt,a,t,0,e+2.95*n,1.1*n,1.7*n,.25,0,1),i.add(At(6),"#8a6a42",t,3.7*n,e,.5*n,.3*n,.5*n),i.smoke.push(i.wp(t,4.2*n,e)),i.lights.push(i.wp(t,1.2*n,e+3*n))}function _c(i,t,e,n){let s=7+t()*4;i.add(tr(.7,5),"#7a5c3a",e,0,n,.45,s,.45,0,0,(t()-.5)*.2);for(let r=0;r<6;r++)i.add(qt(3),"#3f7a2c",e,s-.6,n,.9,4.2,.5,r*1.05,0,1.25,0)}function p_(i,t,e,n){let s=8+t()*5;i.add(At(5),"#6a4e30",e,0,n,.35,2,.35),i.add(qt(6),t()<.5?"#4f7a32":"#5e8a3a",e,1.6,n,1.3,s,1.3)}function th(i,t,e,n,s,r,a){let o=0;for(let c=0;c<n;c++){let l=1-c*.12;i.add(At(8),r,t,o,e,2.6*s*l,3.2*s,2.6*s*l,Math.PI/8),i.add(ui,a,t,o+3*s,e,3.6*s*l,1.5*s,3.6*s*l),o+=3.7*s}i.add(At(5),"#c9a227",t,o,e,.25*s,3.5*s,.25*s)}function Qr(i,t,e,n,s,r,a,o,c="#d8d2c4",l=0,h=!1){i.add(nt,c,t,0,e,n+4,1.6,s+4,l),i.add(nt,a,t,1.6,e,n,r,s,l),i.add(ui,o,t,1.6+r-.3,e,n*.78,r*.75,s*.78,l,0,0,0),h&&(i.add(nt,a,t,1.6+r*1.5,e,n*.6,r*.55,s*.6,l),i.add(ui,o,t,1.6+r*2,e,n*.5,r*.55,s*.5,l));for(let d=-1;d<=1;d++)i.win(t+d*n*.28,2.2,e+s/2+.1,l,1.1,1.6)}function Nd(i,t,e,n,s,r="#d9c9a3"){i.add(At(8),s,t,0,e,1.1,n,1.1),i.add(At(8),di(s,.85),t,n*.72,e,1.6,.6,1.6),i.add(At(8),s,t,n,e,.8,2,.8),i.add(qt(8),r,t,n+2,e,.9,2.4,.9),i.lights.push(i.wp(t,n*.75,e))}function er(i,t,e,n,s,r="#d4a533"){i.add(At(10),s,t,0,e,2.6*n,1.2*n,2.6*n),i.add(u_,s,t,1.2*n,e,2*n,2.2*n,2*n),i.add(qt(6),r,t,5.8*n,e,.35*n,2.4*n,.35*n)}var Te={};Te.euro=(i,t,e)=>{let n=["#bdb5a5","#c9bfa8","#a9a291"][Math.floor(t()*3)],s=t()<.5?"#4b5b78":"#9e4630";Yi(i,40,8,10,n,(a,o)=>{i.add(At(8),n,a,0,o,3.2,15,3.2),i.add(qt(8),s,a,15,o,3.8,7,3.8),i.lights.push(i.wp(a,9,o))}),i.add(nt,di(n,.95),-6,0,-8,16,24,15);for(let[a,o]of[[-8,-8],[8,-8],[-8,7],[8,7]])i.add(At(8),n,-6+a,0,-8+o,2.6,30,2.6),i.add(qt(8),s,-6+a,30,-8+o,3.1,8,3.1);for(let a=0;a<5;a++)i.add(nt,n,-13+a*3.5,24,-.6,1.4,1.2,1.4);for(let a=-1;a<=1;a++)i.win(-6+a*4.5,14,-.4,0,1.2,2.2),i.win(-6+a*4.5,7,-.4,0,1.2,2.2);i.flag(-6,24,-8,12),i.add(nt,"#d8cfbd",16,0,6,8,11,20),i.add(Ri,s,16,11,6,8.6,5,20.4),i.add(nt,"#d8cfbd",16,0,18,6,22,6),i.add(qt(4),s,16,22,18,4.6,12,4.6,Math.PI/4),i.win(16,4,21.1,0,1.6,3.5);for(let[a,o,c]of be(t,26,10,36,[[-6,-8,16],[16,10,13]]))Ql(i,t,a,o,c,t()<.5?"#efe4cc":"#e6d6b4",t()<.7?"#a6492f":"#5e4636")};Te.nordic=(i,t,e)=>{let n="#6e4e30",s="#5f7d3c";Yi(i,38,9,6.5,"#7a5a38",(o,c)=>{i.add(nt,n,o,0,c,5,12,5),i.add(qt(4),"#3e3328",o,12,c,4.2,6,4.2,Math.PI/4)});let a=0;for(let o=0;o<4;o++){let c=1-o*.2;i.add(nt,"#5a3c22",0,a,-6,10*c,5,10*c),i.add(qt(4),"#2e241c",0,a+5,-6,8.5*c,4,8.5*c,Math.PI/4),a+=6}i.add(qt(4),"#2e241c",0,a,-6,1.8,6,1.8,Math.PI/4),i.flag(0,a+5,-6,6),i.win(0,2,-.9,0,1.4,2.4);for(let[o,c,l]of be(t,14,12,34,[[0,-6,12]])){let h=12+t()*6;i.add(nt,"#7a5634",o,0,c,5,3.2,h,l),i.add(Ri,t()<.6?s:"#4a3a2a",o,3.2,c,6,3.4,h+.6,l),i.smoke.push(i.wp(o,6.2,c)),i.lights.push(i.wp(o,1.5,c))}};Te.rus=(i,t,e)=>{let n="#8a5f36",s="#3f6e52";Yi(i,41,7,8,n,(o,c)=>{i.add(nt,n,o,0,c,5.5,14,5.5,Math.PI/4),i.add(qt(4),s,o,14,c,4.6,9,4.6),i.add(qt(4),"#d7b14a",o,22.5,c,.5,2,.5)}),i.add(nt,"#f2eee4",0,0,-6,16,14,16),i.add(nt,"#f2eee4",0,0,-6,22,9,8),i.add(nt,"#f2eee4",0,0,-6,8,9,22);let a=(o,c,l,h)=>{i.add(At(10),"#f2eee4",o,14,c,2.4*l,5*l,2.4*l),i.add(h_,h,o,14+5*l,c,2.6*l,4.2*l,2.6*l),i.add(At(4),"#d7b14a",o,14+5*l+6.6*l,c,.2,2.5,.2)};a(0,-6,1.5,"#e0b545");for(let[o,c]of[[-5,-5],[5,-5],[-5,5],[5,5]])a(o,-6+c,.85,e.c.toLowerCase()==="#f1c40f"?"#3a7bc8":"#3d7a58");for(let o=-1;o<=1;o++)i.win(o*4,4,2.2,0,1.2,3);i.flag(9,0,-16,18);for(let[o,c,l]of be(t,24,14,37,[[0,-6,16]]))Ql(i,t,o,c,l,"#9a6a3c","#5a4430",4+t()*2,4+t(),3.5,2.6),i.smoke.push(i.wp(o,6.5,c))};Te.byz=(i,t,e)=>{let n="#cdb68b",s="#a85a3a";Yi(i,41,8,10,n,(a,o)=>{i.add(nt,n,a,0,o,6,15,6);for(let[c,l]of[[-2,-2],[2,-2],[-2,2],[2,2]])i.add(nt,n,a+c,15,o+l,1.4,1.3,1.4)}),i.add(nt,"#e2d3b2",0,0,-6,24,10,9),i.add(nt,"#e2d3b2",0,0,-6,9,10,24),i.add(Ri,s,0,10,-6,9.4,3,24.6,Math.PI/2),i.add(Ri,s,0,10,-6,9.4,3,24.6),i.add(At(12),"#e2d3b2",0,10,-6,5,6,5),i.add(ms,"#8c9aa0",0,16,-6,5.2,5,5.2),i.add(At(4),"#d7b14a",0,21,-6,.25,3,.25);for(let[a,o]of[[-7,-7],[7,-7],[-7,5],[7,5]])i.add(At(8),"#e2d3b2",a,10,-6+o,2,3,2),i.add(ms,"#8c9aa0",a,13,-6+o,2.1,2,2.1);i.win(0,3,6.1,0,1.6,3.2),i.flag(-14,0,-18,17);for(let[a,o,c]of be(t,26,14,37,[[0,-6,15]])){let l=4+t()*2.5,h=4+t()*2,d=3+t()*2.5;i.add(nt,t()<.5?"#ead9b8":"#dcc49a",a,0,o,l,d,h,c),i.add(qt(4),s,a,d,o,Math.max(l,h)*.78,1.6,Math.max(l,h)*.78,c+Math.PI/4),t()<.5&&i.win(a+Math.sin(c)*(h/2+.1),1,o+Math.cos(c)*(h/2+.1),c)}};Te.islam=(i,t,e)=>{let n=["#d6b27e","#dcc095","#c9a46e"][Math.floor(t()*3)],s=t()<.6?"#2f9fa3":"#3f78b0";Yi(i,42,8,9,n,(a,o)=>{i.add(At(10),n,a,0,o,3.6,13,3.6);for(let c=0;c<8;c++){let l=c/8*Math.PI*2;i.add(nt,n,a+Math.cos(l)*3,13,o+Math.sin(l)*3,1.2,1.1,1.2,l)}}),i.add(nt,"#efe3c8",0,0,-6,24,10,20),i.add(At(14),"#efe3c8",0,10,-6,6.5,3,6.5),i.add(ms,s,0,13,-6,7,8.5,7),i.add(At(4),"#d4a533",0,21.4,-6,.25,3,.25),i.add(nt,di(s,.7),0,0,4.1,8,9,.5,0,1),i.add(nt,"#efe3c8",0,8.5,4,10,3,.8),Nd(i,-14,2,26,"#e8d8b6",s),Nd(i,14,2,26,"#e8d8b6",s);for(let[a,o]of[[-8,-13],[8,-13]])i.add(At(10),"#efe3c8",a,10,o,3,2,3),i.add(ms,s,a,12,o,3.2,3.5,3.2);i.flag(0,10,-15,8);for(let[a,o,c]of be(t,30,14,39,[[0,-6,16],[-14,2,4],[14,2,4]]))nr(i,t,a,o,c,t()<.5?"#e6d2ac":n),t()<.12&&i.add(ms,"#e6d2ac",a,5,o,1.8,1.8,1.8);for(let[a,o]of be(t,6,42,52))_c(i,t,a,o)};Te.alamut=(i,t,e)=>{let n="#b7a98d";i.add(nt,n,0,0,-2,26,8,14),i.add(nt,n,0,0,-2,12,16,10);for(let[r,a]of[[-13,-9],[13,-9],[-13,5],[13,5]]){i.add(At(8),n,r,0,-2+a,2.6,12,2.6);for(let o=0;o<6;o++){let c=o/6*6.28;i.add(nt,n,r+Math.cos(c)*2.2,12,-2+a+Math.sin(c)*2.2,1,1,1)}}for(let r=-1;r<=1;r++)i.win(r*4,3,5.1,0,1,1.8);i.flag(0,16,-2,8);for(let[r,a,o]of be(t,10,30,44))nr(i,t,r,a,o,"#cdb58e")};Te.sahel=(i,t,e)=>{let n=e.n==="\u041D\u0443\u0431\u0438"?"#b9875a":"#a8703f";i.add(tr(.88,4),n,0,0,-6,17,11,17,Math.PI/4);for(let[s,r]of[[-7,5],[0,5.5],[7,5]]){i.add(tr(.6,4),n,s,0,-6+r,3,17,3,Math.PI/4),i.add(qt(4),n,s,17,-6+r,1.6,2.5,1.6,Math.PI/4);for(let a=0;a<4;a++)i.add(nt,"#d8c2a0",s,3+a*3.5,-6+r+2.2,.3,.3,2.4)}for(let s=0;s<12;s++)i.add(nt,"#d8c2a0",-8+s*1.45,6+s%2*2,-6+8.6,.3,.3,2);e.n==="\u041D\u0443\u0431\u0438"&&(i.add(nt,"#d9c3a0",16,0,-12,8,8,12),i.add(ms,"#d9c3a0",16,8,-12,3.5,3,3.5),i.add(nt,"#6b4a2e",16,11,-12,.5,4,.5),i.add(nt,"#6b4a2e",16,13,-12,2.5,.5,.5)),i.flag(-12,0,-14,14);for(let[s,r]of be(t,34,15,44,[[0,-6,14],[16,-12,8]])){let a=.9+t()*.5;i.add(At(8),n,s,0,r,2.5*a,2.6*a,2.5*a),i.add(qt(8),"#c9a460",s,2.6*a,r,3*a,2.8*a,3*a),t()<.3&&(i.smoke.push(i.wp(s,5.5*a,r)),i.lights.push(i.wp(s,1.3,r+2.5)))}for(let s=0;s<20;s++){let r=s/20*Math.PI*2;i.add(nt,n,Math.cos(r)*46,0,Math.sin(r)*46,15,4,1.5,-r+Math.PI/2)}for(let[s,r]of be(t,5,48,56))_c(i,t,s,r)};Te.india=(i,t,e)=>{let n="#c98b58",s="#b5603d";Yi(i,42,8,9,s,(a,o)=>{i.add(nt,s,a,0,o,6,13,6,Math.PI/4),i.add(At(8),s,a,13,o,2.6,2.5,2.6),i.add(ms,"#d2a070",a,15.5,o,2.7,2.4,2.7)}),i.add(nt,"#d8a774",0,0,-8,22,3,22),i.add(Jl,n,0,3,-10,7,26,7,Math.PI/8),i.add(At(10),"#d4a533",0,41,-10,1.5,1,1.5),i.add(Jl,n,0,3,-1,5,13,5,Math.PI/8);for(let[a,o]of[[-8,-16],[8,-16],[-8,-3],[8,-3]])i.add(Jl,"#d39a66",a,3,o,2.6,10,2.6,Math.PI/8);i.win(0,4,4.5,0,1.6,3),i.add(nt,"#2f8fa0",18,.15,14,12,.3,12),i.add(nt,"#d8a774",18,0,14,14,.25,14),i.flag(-16,0,-16,16);for(let[a,o,c]of be(t,26,14,39,[[0,-8,15],[18,14,9]]))nr(i,t,a,o,c,t()<.5?"#f0e4cc":"#e3b98a");for(let[a,o]of be(t,8,44,56))_c(i,t,a,o)};Te.tibet=(i,t,e)=>{i.add(tr(.9,4),"#f2efe8",0,0,-10,18,14,13,Math.PI/4),i.add(nt,"#8b2424",0,14,-10,20,2.2,14),i.add(nt,"#f2efe8",0,0+16.2,-10,10,6,8),i.add(nt,"#8b2424",0,22,-10,11,1.5,9),i.add(ui,"#d4a533",0,0+23.5,-10,5,3,4);for(let s=-2;s<=2;s++)i.win(s*3,6,-.9+0,0,.9,1.6);i.flag(8,16,-12,8),er(i,18,14,1.4,"#f4f1ea"),er(i,-18,16,1.1,"#f4f1ea");for(let[s,r,a]of be(t,18,18,42,[[0,-8,22],[18,14,6],[-18,16,5]]))nr(i,t,s,r,a,"#efe9dc",4,4,3.5),i.add(nt,"#8b2424",s,3.6,r,4.4,.6,4.4,a)};Te.seasia=(i,t,e)=>{if(e.n==="\u041F\u0430\u0433\u0430\u043D"){for(let[n,s]of be(t,14,0,44))er(i,n,s,.8+t()*.9,t()<.7?"#b0603e":"#efe6d4","#d4a533");er(i,0,-6,3,"#e9dfc6","#d4a533"),i.flag(10,0,-14,14)}else{let n=e.n==="\u0427\u0430\u043C\u043F\u0430"?"#a8553a":"#9e8f72",s=0;for(let r=0;r<3;r++){let a=1-r*.22;i.add(nt,n,0,s,-8,34*a,4.5,34*a),s+=4.5}i.add(Pd,di(n,1.08),0,s,-8,5,22,5,Math.PI/8);for(let[r,a]of[[-9,-9],[9,-9],[-9,9],[9,9]])i.add(Pd,n,r,s-4.5,-8+a,3.2,15,3.2,Math.PI/8);i.add(nt,"#2f8fa0",0,.12,22,40,.3,7),i.add(nt,n,0,0,16,5,1.2,14),i.flag(22,0,-20,15)}for(let[n,s,r]of be(t,20,26,48,[[0,-8,22]]))i.add(nt,"#6a4a2c",n,0,s,4,1.6,4,r),i.add(nt,"#9c7448",n,1.6,s,4.5,2.4,4.5,r),i.add(Ri,"#c9a460",n,4,s,5.2,3,5.4,r),t()<.4&&i.smoke.push(i.wp(n,7,s));for(let[n,s]of be(t,10,40,58))_c(i,t,n,s)};Te.china=(i,t,e)=>{let n=e.n==="\u0410\u043B\u0442\u0430\u043D \u0443\u043B\u0441",s=e.n==="\u041A\u043E\u0440\u0451",r="#8c867c",a=n?"#d8a42a":s?"#3f6f73":"#3d4654",o=s?"#7c3a2a":"#a8322a",c=42;for(let[l,h,d,f]of[[0,-c,2*c,2.4],[0,c,2*c,2.4],[-c,0,2.4,2*c],[c,0,2.4,2*c]])i.add(nt,r,l,0,h,d,10,f);for(let[l,h,d]of[[0,c,0],[0,-c,0],[c,0,Math.PI/2],[-c,0,Math.PI/2]])i.add(nt,o,l,10,h,10,4.5,4.5,d),i.add(ui,a,l,14.3,h,8,3.5,4.5,d),i.add(nt,"#2a1e14",l,0,h,4.5,7,3,d);for(let[l,h]of[[-c,-c],[c,-c],[-c,c],[c,c]])i.add(nt,r,l,0,h,6,13,6),i.add(ui,a,l,13,h,5,3,5);Qr(i,0,-14,22,12,8,o,a,"#e4dfd2",0,!0),Qr(i,0,4,14,8,6,o,a,"#e4dfd2"),th(i,26,-24,n?9:7,1,"#d9cdb5",a),i.flag(-12,1.6,-4,14);for(let[l,h,d]of be(t,26,14,39,[[0,-14,16],[0,4,10],[26,-24,7]])){let f=Math.round(d/(Math.PI/2))*Math.PI/2,u=5+t()*2.5,p=4+t()*2,v=3+t()*1.5;i.add(nt,t()<.5?"#d8d0c0":"#c4b8a2",l,0,h,u,v,p,f),i.add(ui,a,l,v-.2,h,u*.72,2.2,p*.75,f),t()<.5&&i.win(l+Math.sin(f)*(p/2+.1),1,h+Math.cos(f)*(p/2+.1),f),t()<.25&&i.smoke.push(i.wp(l,v+2.5,h))}};Te.japan=(i,t,e)=>{i.add(tr(.8,4),"#8e8a80",0,0,-8,16,8,16,Math.PI/4);let n=8;for(let s=0;s<3;s++){let r=1-s*.24;i.add(nt,"#f4f2ec",0,n,-8,15*r,6,12*r),i.add(ui,"#3a3f48",0,n+5.6,-8,13*r,3.2,10.5*r),n+=7.5}for(let s=-1;s<=1;s++)i.win(s*3.5,10,-1.9,0,1,1.6);i.flag(0,n,-8,6),th(i,24,-18,5,1.05,"#c9472d","#3a3f48"),Qr(i,-22,-12,16,11,6,"#9a5a34","#3a3f48","#d8d2c4"),i.add(nt,"#c9372d",-4,0,30,1,10,1),i.add(nt,"#c9372d",4,0,30,1,10,1),i.add(nt,"#c9372d",0,9.2,30,12,1,1.2),i.add(nt,"#2a2a2a",0,10.2,30,13.5,.8,1.4),i.add(nt,"#c9372d",0,7.4,30,9,.6,.8);for(let[s,r,a]of be(t,24,16,42,[[0,-8,13],[24,-18,6],[-22,-12,12],[0,30,7]])){let o=Math.round(a/(Math.PI/2))*Math.PI/2,c=4.5+t()*2,l=4+t()*2;i.add(nt,"#8a6040",s,0,r,c,3.4,l,o),i.add(ui,"#3a3f48",s,3.2,r,c*.72,2,l*.75,o),t()<.3&&i.smoke.push(i.wp(s,5.5,r))}};Te.oasis=(i,t,e)=>{let n="#c8a77a";for(let s=0;s<4;s++){let r=s*Math.PI/2;i.add(nt,n,Math.cos(r)*38,0,Math.sin(r)*38,76,8,3,-r+Math.PI/2)}for(let[s,r]of[[-38,-38],[38,-38],[-38,38],[38,38]])i.add(tr(.75,4),n,s,0,r,5,12,5,Math.PI/4);er(i,0,-8,2.4,"#e0cba6"),er(i,-16,-18,1.3,"#d9c09a"),i.add(nt,"#b9935f",14,0,-16,14,8,10),i.add(ui,"#7a5a3a",14,7.8,-16,11,3,8),i.flag(14,8,-16,8);for(let[s,r,a]of be(t,22,14,34,[[0,-8,10],[14,-16,10],[-16,-18,5]]))nr(i,t,s,r,a,t()<.5?"#dcc39b":n);for(let[s,r]of be(t,16,42,58))p_(i,t,s,r)};Te.khitan=(i,t,e)=>{Qr(i,0,-12,18,11,7,"#9a3a2a","#3d4654","#d8d2c4",0,!0),th(i,18,-22,7,.95,"#d8cfbf","#3d4654"),i.flag(-10,1.6,-4,14);for(let n=0;n<18;n++){let s=n/18*Math.PI*2+.2,r=24+n%3*7;zn(i,Math.cos(s)*r,Math.sin(s)*r+4,1+n%2*.2)}for(let n=0;n<26;n++){let s=n/26*Math.PI*2;i.add(nt,"#7a5a38",Math.cos(s)*46,0,Math.sin(s)*46,11,3,1,-s+Math.PI/2)}};Te.forest=(i,t,e)=>{for(let[n,s]of be(t,16,4,34)){let r=.9+t()*.4;i.add(qt(8),"#8c6a48",n,0,s,3.2*r,7*r,3.2*r),i.add(qt(8),"#4a3626",n,6*r,s,.8,2.2,.8),i.smoke.push(i.wp(n,7.5*r,s)),i.lights.push(i.wp(n,1.2,s+2.5))}for(let[n,s,r]of be(t,5,10,30)){for(let[a,o]of[[-1.5,-1.5],[1.5,-1.5],[-1.5,1.5],[1.5,1.5]])i.add(nt,"#5a3e26",n+a,0,s+o,.5,3,.5);i.add(nt,"#7a5634",n,3,s,4,2.6,4,r),i.add(Ri,"#4a3a2a",n,5.6,s,4.6,2,4.6,r)}i.flag(0,0,0,13,"#4a3626")};Te.steppe=(i,t,e)=>{let n=14+Math.round(Math.min(e.p||2e3,16e3)/1600),s=e.mn?.85:1;zn(i,0,-6,2*s,"#f4f0e6","#f6f2e8","#b8902a"),i.flag(-7,0,-12,13);for(let a=0;a<5;a++){let o=-12+a*6;i.add(At(5),"#5a4632",o,0,8,.3,6,.3),i.add(qt(6),a%2?"#222":"#f2efe6",o,5,8,.8,2.6,.8,Math.PI)}let r=be(t,n,14,40*s,[[0,-6,10]]);for(let[a,o]of r)zn(i,a,o,.9+t()*.3);for(let a=0;a<16;a++){let o=a/16*Math.PI*2,c=47*s;i.add(nt,"#7a5a38",Math.cos(o)*c,.8,Math.sin(o)*c,.35,.35,18.5*s,-o),i.add(nt,"#6a4e30",Math.cos(o)*c,0,Math.sin(o)*c,.4,1.6,.4)}for(let a=0;a<4;a++){let o=22*s+a*4,c=26*s;i.add(nt,"#7a5634",o,1.2,c,2.6,1.4,4),i.add(At(8),"#4a3626",o-1.4,0,c,1.1,.3,1.1,0,0,0,Math.PI/2),i.add(At(8),"#4a3626",o+1.4,0,c,1.1,.3,1.1,0,0,0,Math.PI/2)}};Te.home=(i,t,e)=>{i.add(nt,"#6a4a2c",0,0,-8,30,2.4,24);for(let n of[-13,-5,5,13])for(let s of[-12,4])i.add(At(10),"#3a2a1a",n,1.2,-8+s,1.6,.8,1.6,0,0,0,Math.PI/2);i.add(At(16),"#f6f1e4",0,2.4,-8,11,7,11),i.add(qt(16),"#e3b33a",0,9.4,-8,12,7,12),i.add(At(10),"#c9902a",0,16,-8,1.6,1.2,1.6);for(let n=0;n<16;n++){let s=n/16*Math.PI*2;i.add(nt,"#c9372d",Math.cos(s)*11.05,2.4,-8+Math.sin(s)*11.05,.6,7,.4,-s)}i.add(nt,"#b8902a",0,2.4,3.05,3.2,5,.4,0,1),i.lights.push(i.wp(0,5,4)),i.smoke.push(i.wp(0,17.5,-8));for(let n=0;n<9;n++){let s=Math.PI*(.15+n*.0875),r=Math.cos(s)*26,a=8+Math.sin(s)*10;i.add(At(5),"#e8e2d2",r,0,a,.35,10,.35),i.add(qt(8),"#f8f6f0",r,8.2,a,1.2,3.6,1.2,Math.PI),i.add(qt(6),"#d4a533",r,10,a,.4,1.8,.4)}i.flag(-20,0,-20,18),i.flag(20,0,-20,18);for(let n=0;n<3;n++){let s=34+n*12,r=16+n*6;for(let a=0;a<r;a++){let o=a/r*Math.PI*2+n*.3;Math.sin(o)>.55&&n===0||zn(i,Math.cos(o)*s,Math.sin(o)*s-4,.95+a%3*.12)}}for(let n=0;n<32;n++){let s=n/32*Math.PI*2,r=74;i.add(nt,"#7a5a38",Math.cos(s)*r,.8,Math.sin(s)*r,.35,.35,14.6,-s),i.add(nt,"#6a4e30",Math.cos(s)*r,0,Math.sin(s)*r,.4,1.6,.4)}};Te.clan=(i,t,e)=>{let n=e.c;i.add(At(14),"#f6f2e8",0,0,0,7,4.6,7),i.add(qt(14),"#f1ece0",0,4.6,0,7.6,3.4,7.6),i.add(At(14),n,0,3.2,0,7.08,.8,7.08),i.add(At(14),n,0,5.4,0,6.3,.5,6.3),i.add(nt,"#b8902a",0,0,6.95,2,3.2,.3,0,1),i.lights.push(i.wp(0,2,7.4)),i.smoke.push(i.wp(0,8.4,0)),i.flag(0,0,-14,20);for(let r=0;r<7;r++){let a=Math.PI*(.2+r*.1),o=Math.cos(a)*15,c=13+Math.sin(a)*4;i.add(At(5),"#e8e2d2",o,0,c,.3,8.5,.3),i.add(qt(8),n,o,7,c,1,3,1,Math.PI),i.add(qt(6),"#d4a533",o,8.5,c,.35,1.5,.35)}let s=12;for(let r=0;r<s;r++){let a=r/s*Math.PI*2+.2;if(Math.sin(a)>.75)continue;let o=25+r%2*6;zn(i,Math.cos(a)*o,Math.sin(a)*o,.9+r%3*.1,r%3?"#f1ece0":n)}for(let r=0;r<3;r++){let a=-8+r*8;i.add(At(5),"#5a4632",a-3,0,22,.25,2,.25),i.add(At(5),"#5a4632",a+3,0,22,.25,2,.25),i.add(nt,"#7a5a38",a,1.7,22,6.2,.3,.3)}for(let r=0;r<20;r++){let a=r/20*Math.PI*2,o=40;i.add(nt,"#7a5a38",Math.cos(a)*o,.8,Math.sin(a)*o,.35,.35,12.6,-a),i.add(nt,"#6a4e30",Math.cos(a)*o,0,Math.sin(a)*o,.4,1.6,.4)}};Te.camp=(i,t,e)=>{let n=e.lv||1,s=15+n*2.2,r=Math.round(s*2.2);for(let o=0;o<r;o++){let c=o/r*Math.PI*2;if(Math.abs(c-Math.PI/2)<.22)continue;let l=3.6+t()*1.2,h=Math.cos(c)*s,d=Math.sin(c)*s,f=.18;i.add(At(5),"#5e4630",h,0,d,.45,l,.45,0,0,Math.sin(c)*f,-Math.cos(c)*f),i.add(qt(5),"#7a5c3c",h+Math.cos(c)*f*l,l,d+Math.sin(c)*f*l,.45,1.1,.45,0,0,Math.sin(c)*f,-Math.cos(c)*f)}for(let o of[-1,1])i.add(At(5),"#4a3626",o*3.2,0,s,.55,6.5,.55),i.add(qt(6),"#e8e0cc",o*3.2,6.5,s,.6,1,.6);i.add(nt,"#4a3626",0,5.6,s,7.2,.5,.5);let a=3+n;for(let o=0;o<a;o++){let c=o/a*Math.PI*2+.6+t()*.3,l=s*.58;if(Math.abs(c%(Math.PI*2)-Math.PI/2)<.35)continue;let h=Math.cos(c)*l,d=Math.sin(c)*l,f=.85+t()*.35,u=["#4e4032","#3e3328","#5a4a36","#6a5038"][o%4];i.add(qt(6),u,h,0,d,3.4*f,4.6*f,3.4*f,t()*3),i.add(At(4),"#2a1e14",h,4.2*f,d,.15,1.6*f,.15),i.add(nt,"#7a2a1e",h+Math.cos(c)*-2.4*f,0,d+Math.sin(c)*-2.4*f,1.2*f,1.5*f,.2,-c+Math.PI/2)}for(let o=0;o<8;o++){let c=o/8*Math.PI*2;i.add(nt,"#6b6660",Math.cos(c)*2,0,Math.sin(c)*2,.9,.6,.9,c)}i.add(At(5),"#3a2a1a",0,.3,0,.25,2.6,.25,0,0,1.1),i.add(At(5),"#3a2a1a",0,.3,0,.25,2.6,.25,0,0,-1.1),i.add(qt(6),"#ff8a2a",0,.2,0,1.1,2.4,1.1,0,1),i.add(qt(5),"#ffd24a",0,.2,0,.6,1.6,.6,.5,1),i.smoke.push(i.wp(0,3.5,0)),i.lights.push(i.wp(0,1.5,0)),i.lights.push(i.wp(0,1.2,1.5)),i.add(nt,"#5a4028",-5,1.6,5,4,.3,.3);for(let o=0;o<4;o++)i.add(At(4),"#8a8a8a",-6.5+o,0,5.2,.1,3.2,.1,0,0,.15);if(i.add(nt,"#6a4a28",5,0,4,2,1.3,1.3,.4),i.add(nt,"#c9a030",5,1.3,4,2.1,.2,1.4,.4,1),n>=3){let o=-s*.55,c=-s*.55;for(let[l,h]of[[-1.4,-1.4],[1.4,-1.4],[-1.4,1.4],[1.4,1.4]])i.add(At(4),"#4a3626",o+l,0,c+h,.25,9,.25);i.add(nt,"#6a4e30",o,9,c,4.2,.5,4.2),i.add(nt,"#5a4028",o,9.5,c,4.2,1.1,.3),i.add(qt(4),"#3e3328",o,10.8,c,3.3,2.6,3.3,Math.PI/4)}i.flag(s*.45,0,-s*.4,10+n*1.5,"#2a1e14")};Te.player=(i,t,e)=>{let n=e.lv||1,s=n>=25?3:n>=10?2:1,r=(h,d,f=6)=>{i.add(At(5),"#5a4632",h,0,d,.25,f,.25)};if(s===1){zn(i,0,-2,1.25+n*.03,"#f4f0e6","#f6f2e8","#c0502a"),i.flag(-5,0,-7,8+n*.4);let h=2+Math.floor(n*.7);for(let d=0;d<h;d++){let f=d/h*Math.PI*2+.6,u=11+d%2*4;zn(i,Math.cos(f)*u,Math.sin(f)*u-1,.8+t()*.2)}for(let d=0;d<3;d++)r(-3+d*2.2,7,2.2);if(n>=5)for(let d=0;d<10;d++){let f=d/10*Math.PI*2,u=22;i.add(nt,"#7a5a38",Math.cos(f)*u,.7,Math.sin(f)*u,.3,.3,13.6,-f),i.add(nt,"#6a4e30",Math.cos(f)*u,0,Math.sin(f)*u,.35,1.4,.35)}i.smoke.push(i.wp(0,3.6+n*.08,-2));return}if(s===2){let h=n>=18,d=26+(n-10)*.7,f=h?"#b9ad95":"#7a5634";Yi(i,d,h?8:7,h?7:5.5,f,h?(g,m)=>{i.add(At(8),f,g,0,m,2.6,11,2.6),i.add(qt(8),"#9e4630",g,11,m,3.1,5,3.1),i.lights.push(i.wp(g,7,m))}:(g,m)=>{for(let[_,E]of[[-1.2,-1.2],[1.2,-1.2],[-1.2,1.2],[1.2,1.2]])i.add(At(4),"#4a3626",g+_,0,m+E,.25,8,.25);i.add(nt,"#6a4e30",g,8,m,3.8,.5,3.8),i.add(qt(4),"#3e3328",g,9.6,m,3,2.4,3,Math.PI/4)}),i.add(nt,"#8a6a44",0,0,-4,16,1.2,14),zn(i,0,-4,1.7+(n-10)*.03,"#f4f0e6","#f6f2e8","#b8902a"),i.flag(-8,1.2,-9,12+(n-10)*.3),i.flag(8,1.2,-9,12+(n-10)*.3);let v=6+Math.floor((n-10)*.6);for(let[g,m]of be(t,v,11,d-6,[[0,-4,11]]))zn(i,g,m,.85+t()*.25);h&&(i.add(nt,"#d8cfbd",13,0,8,7,6,9),i.add(Ri,"#9e4630",13,6,8,7.6,3,9.4),i.win(13,2.5,12.6,0,1.2,2)),i.smoke.push(i.wp(0,8,-4));return}let a=46+Math.min(n-25,25)*.6,o=n>=40;Yi(i,a,10,10,"#c9bfa8",(h,d)=>{i.add(At(8),"#c9bfa8",h,0,d,3.6,16,3.6),i.add(qt(8),"#c9902a",h,16,d,4.2,7,4.2),i.lights.push(i.wp(h,10,d)),i.flag(h,23,d,4)}),i.add(nt,"#b9ad95",0,0,-8,34,2.2,28),i.add(nt,"#a79b82",0,2.2,-8,26,1.6,22),i.add(At(16),"#f6f1e4",0,3.8,-8,10,7,10),i.add(qt(16),"#e3b33a",0,10.8,-8,11,7,11),i.add(At(10),"#c9902a",0,17.6,-8,1.5,1.2,1.5);for(let h=0;h<16;h++){let d=h/16*Math.PI*2;i.add(nt,"#c9372d",Math.cos(d)*10.05,3.8,-8+Math.sin(d)*10.05,.6,7,.4,-d)}i.add(nt,"#b8902a",0,3.8,2.05,3,5,.4,0,1),i.lights.push(i.wp(0,6.5,3)),i.smoke.push(i.wp(0,19,-8));for(let h of[-1,1])Qr(i,h*22,-6,10,16,7,"#d8cfbd","#9e4630");i.flag(-12,2.2,6,16),i.flag(12,2.2,6,16);for(let h=0;h<9;h++){let d=-12+h*3,f=12;i.add(At(5),"#e8e2d2",d,0,f,.3,8,.3),i.add(qt(8),"#f8f6f0",d,6.6,f,1,3,1,Math.PI)}let l=14+Math.floor((n-25)*.8);for(let[h,d]of be(t,l,24,a-7,[[0,-8,26],[-22,-6,12],[22,-6,12],[0,12,10]]))zn(i,h,d,.9+t()*.25);if(o)for(let h=0;h<18;h++){let d=h/18*Math.PI*2+.17;Math.sin(d)>.8||zn(i,Math.cos(d)*(a+12),Math.sin(d)*(a+12),.9+h%3*.1)}};function m_(){let n=Math.ceil(fn.length/8),s=document.createElement("canvas");s.width=1024,s.height=80*n;let r=s.getContext("2d");fn.forEach((o,c)=>{let l=c%8*128,h=Math.floor(c/8)*80,d=o.c||"#d4a017";r.fillStyle=d,r.fillRect(l,h,128,80),r.fillStyle="rgba(0,0,0,.18)",r.fillRect(l,h+80-10,128,10),r.strokeStyle="#e9c46a",r.lineWidth=4,r.strokeRect(l+3,h+3,122,74);let f=jr[o.style],u=l+128*.45,p=h+80/2,v=d.toLowerCase()==="#ecf0f1"||d.toLowerCase()==="#f1c40f";if(r.fillStyle=v?"#8b1e1e":"#fff6dc",r.strokeStyle=r.fillStyle,r.lineWidth=9,f==="cross")r.fillRect(u-5,h+10,10,60),r.fillRect(l+14,p-5,94,10);else if(f==="crescent")r.beginPath(),r.arc(u,p,22,0,7),r.fill(),r.fillStyle=d,r.beginPath(),r.arc(u+9,p-4,19,0,7),r.fill();else if(f==="wheel"){r.lineWidth=5,r.beginPath(),r.arc(u,p,20,0,7),r.stroke();for(let g=0;g<8;g++){let m=g*Math.PI/4;r.beginPath(),r.moveTo(u,p),r.lineTo(u+Math.cos(m)*20,p+Math.sin(m)*20),r.stroke()}}else if(f==="sun")r.beginPath(),r.arc(u,p,18,0,7),r.fill(),r.lineWidth=3,r.beginPath(),r.arc(u,p,26,0,7),r.stroke();else if(f==="skull"){r.fillStyle="#efe6d0",r.beginPath(),r.arc(u,p-6,17,0,7),r.fill(),r.fillRect(u-10,p+4,20,12),r.fillStyle=d,r.beginPath(),r.arc(u-7,p-6,5,0,7),r.arc(u+7,p-6,5,0,7),r.fill();for(let g=-1;g<=1;g++)r.fillRect(u+g*6-1,p+8,2,8);r.strokeStyle="#efe6d0",r.lineWidth=5,r.beginPath(),r.moveTo(u-30,p-26),r.lineTo(u+30,p+26),r.moveTo(u+30,p-26),r.lineTo(u-30,p+26),r.stroke(),r.fillStyle="#efe6d0",r.beginPath(),r.arc(u,p-6,17,0,7),r.fill(),r.fillStyle=d,r.beginPath(),r.arc(u-7,p-6,5,0,7),r.arc(u+7,p-6,5,0,7),r.fill()}else if(f==="tree")r.beginPath(),r.moveTo(u,h+10),r.lineTo(u+18,p+22),r.lineTo(u-18,p+22),r.fill();else{r.beginPath(),r.arc(u,p+10,11,0,7),r.fill(),r.beginPath(),r.arc(u,p-6,9,Math.PI,0),r.fill();for(let g=-1;g<=1;g++)r.beginPath(),r.moveTo(u+g*8-5,p-16),r.lineTo(u+g*8,p-32+Math.abs(g)*4),r.lineTo(u+g*8+5,p-16),r.fill()}});let a=new Vs(s);return a.colorSpace=Oe,a.anisotropy=4,{tex:a,cols:8,rows:n}}function g_(){let i=new Be({vertexColors:!0});return i.onBeforeCompile=t=>{t.uniforms.uNight=te.uNight,t.uniforms.uTime=te.uTime,t.uniforms.uWin=te.uWin,t.vertexShader=t.vertexShader.replace("#include <common>",`#include <common>
attribute float glow; attribute float ao; varying float vGlow; varying float vAo; varying float vUp; varying float vZ;`).replace("#include <begin_vertex>",`#include <begin_vertex>
vGlow = glow; vAo = ao; vUp = objectNormal.y; vZ = position.z;`),t.fragmentShader=t.fragmentShader.replace("#include <common>",`#include <common>
varying float vGlow; varying float vAo; varying float vUp; varying float vZ; uniform float uNight, uTime, uWin;`).replace("#include <color_fragment>",`#include <color_fragment>
 diffuseColor.rgb *= mix(0.58, 1.0, smoothstep(0.0, 2.6, vAo)) * (0.96 + 0.04*smoothstep(4.0, 20.0, vAo)); // \u0433\u0430\u0437\u0430\u0440\u0442\u0430\u0439 \u043E\u0439\u0440 \u0445\u044D\u0441\u044D\u0433 \u0431\u0430\u0440\u0430\u0430\u043D (AO)
 diffuseColor.rgb = mix(diffuseColor.rgb, vec3(0.86, 0.9, 0.95), uWin * smoothstep(4600.0, 3000.0, vZ) * smoothstep(0.35, 0.8, vUp) * (1.0 - vGlow) * 0.85); // \u04E9\u0432\u04E9\u043B: \u0434\u044D\u044D\u0432\u044D\u0440 \u0446\u0430\u0441\u0442\u0430\u0439`).replace("#include <emissivemap_fragment>",`#include <emissivemap_fragment>
totalEmissiveRadiance += vGlow * uNight * vec3(1.0, 0.62, 0.25) * (2.4 + 0.4*sin(uTime*7.0 + gl_FragCoord.x*0.05));`)},i.customProgramCacheKey=()=>"city3",i}function x_(i,t){let e=new zi(1,1,10,4).translate(.5,0,0),n=new Be({map:t.tex,side:ze});n.onBeforeCompile=h=>{h.uniforms.uTime=te.uTime,h.uniforms.uCell={value:new Ut(1/t.cols,1/t.rows)},h.vertexShader=h.vertexShader.replace("#include <common>",`#include <common>
uniform float uTime; uniform vec2 uCell; attribute vec2 aCell; attribute float aPh;`).replace("#include <uv_vertex>",`#include <uv_vertex>
vMapUv = (aCell + uv) * uCell; vMapUv.y = 1.0 - (aCell.y + 1.0 - uv.y) * uCell.y;`).replace("#include <begin_vertex>",`#include <begin_vertex>
float ph = uTime*5.0 + aPh; float wx = position.x;
transformed.z += sin(wx*5.5 - ph) * 0.12 * wx + sin(wx*11.0 - ph*1.7)*0.03*wx;
<<<<<<< Updated upstream
transformed.y -= wx*wx*0.06;`)};let s=new nn(e,n,i.length),r=new Float32Array(i.length*2),a=new Float32Array(i.length),o=new Vt,c=new me,l=new k;return i.forEach((h,d)=>{c.setFromEuler(new Pe(0,.35+Math.sin(d*3.1)*.3,0)),l.set(9*h.s,5.6*h.s,9*h.s),o.compose(h.p.clone().add(new k(0,-2.8*h.s,0)),c,l),s.setMatrixAt(d,o),r[d*2]=h.id%t.cols,r[d*2+1]=Math.floor(h.id/t.cols),a[d]=d*1.7}),e.setAttribute("aCell",new un(r,2)),e.setAttribute("aPh",new un(a,1)),s.castShadow=!0,s.frustumCulled=!1,s}function __(i){let t=[],e=[],n=[],s=new Set,r=xc("#b08a55");for(let c of i){let l=i.filter(h=>h!==c).map(h=>[h,Math.hypot(h.x-c.x,h.y-c.y)]).sort((h,d)=>h[1]-d[1]).slice(0,2);for(let[h,d]of l){let f=Math.min(c.id,h.id)+"_"+Math.max(c.id,h.id);if(s.has(f)||d>1100)continue;let u=Math.ceil(d/12),p=[],v=!0,g=-(h.y-c.y)/d,m=(h.x-c.x)/d;for(let E=0;E<=u;E++){let M=E/u,w=Math.sin(M*Math.PI)*d*.06*Math.sin(c.id+h.id),S=c.x+(h.x-c.x)*M+g*w,x=c.y+(h.y-c.y)*M+m*w;if(!Ai(S,x)||Ft(S,x)>160){v=!1;break}p.push([S,x])}if(!v)continue;s.add(f);let _=t.length/3;p.forEach(([E,M],w)=>{let S=p[Math.max(w-1,0)],x=p[Math.min(w+1,p.length-1)],y=x[0]-S[0],b=x[1]-S[1],T=Math.hypot(y,b)||1,R=-b/T*1.7,L=y/T*1.7;if(t.push(E+R,Ft(E+R,M+L)+.45,M+L,E-R,Ft(E-R,M-L)+.45,M-L),n.push(r.r,r.g,r.b,r.r,r.g,r.b),w){let F=_+w*2;e.push(F-2,F-1,F,F,F-1,F+1)}})}}let a=new $t;a.setAttribute("position",new Mt(t,3)),a.setAttribute("color",new Mt(n,3)),a.setIndex(e),a.computeVertexNormals();let o=new le(a,new Be({vertexColors:!0,polygonOffset:!0,polygonOffsetFactor:-1,polygonOffsetUnits:-1}));return o.receiveShadow=!0,o}function v_(i){let t=[],e=[],n=[],s=[];for(let h of i){if(h.my)continue;let d=xc(h.c),f=t.length/3;t.push(h.zx,Math.max(Ft(h.zx,h.zy),0)+.6,h.zy),e.push(d.r,d.g,d.b),n.push(.12);for(let v=0;v<=96;v++){let g=v/96*Math.PI*2;for(let[m,_]of[[209,.14],[230,.35],[235,1],[239,1],[244,0]]){let E=h.zx+Math.cos(g)*m,M=h.zy+Math.sin(g)*m;t.push(E,Math.max(Ft(E,M),0)+.7,M),e.push(d.r,d.g,d.b),n.push(_)}}let u=5,p=(v,g)=>f+1+v*u+g;for(let v=0;v<96;v++){s.push(f,p(v,0),p(v+1,0));for(let g=0;g<u-1;g++)s.push(p(v,g),p(v,g+1),p(v+1,g+1),p(v,g),p(v+1,g+1),p(v+1,g))}}let o=new $t;o.setAttribute("position",new Mt(t,3)),o.setAttribute("color",new Mt(e,3)),o.setAttribute("aA",new Mt(n,1)),o.setIndex(s);let c=new Re({transparent:!0,depthWrite:!1,side:ze,polygonOffset:!0,polygonOffsetFactor:-2,polygonOffsetUnits:-2,uniforms:{opacity:{value:.8}},vertexShader:"attribute vec3 color; attribute float aA; varying vec3 vC; varying float vA; void main(){ vC = color; vA = aA; gl_Position = projectionMatrix * modelViewMatrix * vec4(position,1.0); }",fragmentShader:"uniform float opacity; varying vec3 vC; varying float vA; void main(){ gl_FragColor = vec4(vC, vA*opacity); }"}),l=new le(o,c);return l.renderOrder=2,l.frustumCulled=!1,l}var y_={euro:["p",["#efe4cc","#e6d6b4","#d9cbb0"],["#a6492f","#5e4636","#8d3e2a"]],nordic:["p",["#8a5a3a","#7a4e32","#9a6a48"],["#4a5a3a","#5a4a3a"]],rus:["p",["#8a6a48","#9a7a52"],["#6a5a48","#4e6a5a"]],forest:["p",["#7a5a3c","#8a6646"],["#4e5a3a","#5e4a36"]],china:["p",["#d8cfbd","#c9bba3"],["#3d4654","#4a3c34"]],japan:["p",["#d8cfbd","#9a5a34"],["#3a3f48","#4a4038"]],khitan:["p",["#c9bba3","#9a6a48"],["#3d4654"]],seasia:["p",["#b08a5a","#a07a4a"],["#8a6a3a","#6a5a3a"]],byz:["f",["#e6dccb","#d9ccb2"]],islam:["f",["#d8c29a","#e0cfaa","#cdb48a"]],alamut:["f",["#b9a07a","#a8916c"]],sahel:["f",["#b8875a","#a8784c"]],india:["f",["#e0c9a0","#d9b88a","#e8d6b4"]],oasis:["f",["#d0b488","#c4a67a"]],tibet:["f",["#f0ebe0","#e4dccb"]]},Ud=["#b8402c","#d6a12a","#3a6aa8","#e8e0cc","#5a8a3a","#8a3a6a"];function M_(i,t,e){let n=y_[e.style];if(!n)return;let s=9+Math.floor(t()*7);for(let o=0;o<s;o++){let c=t()*Math.PI*2,l=47+t()*12,h=Math.cos(c)*l,d=Math.sin(c)*l,f=-c+Math.PI/2+(t()-.5)*.4;if(Math.abs(c-Math.PI/2)<.35)continue;let u=n[1][Math.floor(t()*n[1].length)];if(n[0]==="p"?Ql(i,t,h,d,f,u,n[2][Math.floor(t()*n[2].length)],3.5+t()*2,3+t()*1.5,2.6+t()*1.2):(i.add(nt,u,h,0,d,4+t()*2,2.6+t()*1.6,4+t()*2,f),nr(i,t,h,d,f,u,4.5,4.5,3)),t()<.5){let p=h+Math.cos(c)*6,v=d+Math.sin(c)*6;i.add(At(8),"#c9a85a",p,0,v,1.4,1.4,1.4),i.add(qt(8),"#d4b466",p,1.4,v,1.5,1.4,1.5)}}for(let o=0;o<6;o++){let c=(o-2.5)*4.2+(t()-.5),l=48+o%2*5,h=Ud[Math.floor(t()*Ud.length)];i.add(nt,"#7a5a3a",c,0,l,2.8,1,2),i.add(nt,"#6a4a2e",c,0,l-.9,.2,2.4,.2),i.add(nt,"#6a4a2e",c,0,l+.9,.2,2.4,.2),i.add(nt,h,c,2.3,l,3.2,.18,2.6,0,0,0,.18),i.add(nt,["#c9a14a","#8a3a2a","#6a8a3a"][o%3],c,1,l,2.2,.35,1.4)}i.add(At(8),"#8a8174",12,0,56,1.4,1.1,1.4),i.add(nt,"#5a3e28",12,1.1,56,.25,2.2,.25),i.add(Ri,"#6a4a2e",12,3.2,56,2.2,.9,2.6);let r=-14,a=55;i.add(nt,"#7a5a3a",r,.9,a,2,.9,3.2,.4),i.add(At(8),"#4a3322",r+1.1,.9,a-.6,.9,.25,.9,.4,0,0,Math.PI/2),i.add(At(8),"#4a3322",r-1.1,.9,a+.2,.9,.25,.9,.4,0,0,Math.PI/2)}var S_={euro:["#6f6c68","#4a4f5c","cone","#3c4a6a"],nordic:["#6a6660","#5a4030","cone","#4a2e22"],rus:["#8a8378","#6a7a5a","cone","#2f6a4a"],byz:["#b8aa8c","#8a7f6a","cren"],islam:["#c4a676","#a8885a","cren"],india:["#b0634a","#8a4a38","cren"],china:["#7a746a","#5a5048","roof","#3a4a5a"],japan:["#d8d2c4","#5a5550","roof","#3a3a40"],seasia:["#a89878","#7a6a50","cone","#8a5a3a"],sahel:["#b8875a","#9a6c44","cren"]};function E_(i,t,e){let n=S_[e.style];if(!n)return;let[s,r,a,o]=n,c=74,l=14,h=11,d=Math.PI/2,f=(p,v)=>{let g=i.wp(p,0,v);return Ft(g.x,g.z)>.6},u=[];for(let p=0;p<l;p++){let v=p/l*Math.PI*2+Math.PI/l;u.push([Math.cos(v)*c,Math.sin(v)*c])}for(let p=0;p<l;p++){let[v,g]=u[p],[m,_]=u[(p+1)%l],E=(v+m)/2,M=(g+_)/2,w=Math.hypot(m-v,_-g),S=-Math.atan2(_-g,m-v);if(!f(v,g)||!f(m,_)||!f(E,M))continue;let x=Math.atan2(M,E),y=Math.abs((x-d+Math.PI*3)%(Math.PI*2)-Math.PI)<Math.PI/l*.9,b=(m-v)/w,T=(_-g)/w;if(y){let L=(w-12)/2;i.add(nt,s,v+b*L/2,0,g+T*L/2,L,h,3.2,S),i.add(nt,s,m-b*L/2,0,_-T*L/2,L,h,3.2,S);for(let F of[-1,1]){let I=E+b*F*6.5,B=M+T*F*6.5;i.add(nt,r,I,0,B,5,h+5,5.5,S),i.add(nt,r,I,h+5,B,5.6,1.2,6.1,S)}i.add(nt,s,E,h*.62,M,8.5,h*.55,4,S),i.add(nt,"#2a1e14",E,0,M,6,h*.62,4.2,S),i.flag(E+b*6.5,h+6.2,M+T*6.5,5)}else i.add(nt,s,E,0,M,w,h,3.2,S);i.add(nt,di(s,.82),E,h-.2,M,w,.5,3.6,S);let R=Math.floor(w/4.2);for(let L=0;L<R;L++){let F=(L+.5)/R;y&&Math.abs(F-.5)<.3||i.add(nt,s,v+(m-v)*F,h+.3,g+(_-g)*F,1.8,1.4,3.6,S)}}for(let[p,v]of u){if(!f(p,v))continue;let g=h+6+t()*3;if(i.add(At(10),r,p,0,v,5,g,5),i.add(At(10),di(r,.85),p,g-.3,v,5.6,.8,5.6),a==="cone")i.add(qt(10),o,p,g+.5,v,5.8,7+t()*2,5.8);else if(a==="roof")i.add(qt(4),o,p,g+.5,v,6.2,3.2,6.2,Math.PI/4),i.add(qt(4),o,p,g+3.4,v,4,2.6,4,Math.PI/4);else for(let m=0;m<8;m++){let _=m/8*Math.PI*2;i.add(nt,r,p+Math.cos(_)*4.8,g+.5,v+Math.sin(_)*4.8,1.6,1.5,1.6,-_)}i.win(p+5.05,g*.62,v,Math.PI/2,.9,1.6)}}function w_(i,t,e,n){let s=e>=3,r=e>=1&&e<=2,a=e===0?1.7:e<=2?4.2:e===3?5.5:e===4?6.5:8,o=s?e>=5?3.2:2.4:r?1.1:.7,c=s?e>=5?"#b0aa9c":"#a39d90":r?"#6a4a2c":"#7a5a38",l=5,h=(p,v,g,m)=>{let _=(p+g)/2,E=(v+m)/2,M=Math.hypot(g-p,m-v),w=-Math.atan2(m-v,g-p);i.add(nt,c,_,0,E,M,a,o,w);let S=Math.max(1,Math.floor(M/3.2));for(let x=0;x<S;x++){let y=(x+.5)/S,b=p+(g-p)*y,T=v+(m-v)*y;s?i.add(nt,c,b,a,T,1.4,1.1,o+.3,w):r?i.add(qt(5),"#5a3e22",b,a,T,1.1,1.8,1.1):i.add(nt,"#6a4e30",b,0,T,.45,2.3,.45)}};h(-t,-t,t,-t),h(-t,-t,-t,t),h(t,-t,t,t),h(-t,t,-l,t),h(l,t,t,t);let d=Math.max(a,3.4);i.add(nt,"#3a2a18",-l,0,t,.9,d+.6,.9),i.add(nt,"#3a2a18",l,0,t,.9,d+.6,.9),i.add(nt,"#3a2a18",0,d,t,2*l+.9,.7,.9);let f=[[-t,-t],[t,-t],[-t,t],[t,t]],u=Math.min(4,n);for(let p=0;p<u;p++){let[v,g]=f[p],m=7+n*2.2,_=e>=3||n>=3;i.add(At(10),_?"#a39d90":"#8a6a42",v,0,g,3.4,m,3.4),i.add(At(10),_?"#8d877b":"#6a4a2c",v,m,g,4.2,.8,4.2),i.add(qt(10),"#9c3b2a",v,m+.8,g,4.4,3.6,4.4)}}Te.homeDf=(i,t,e)=>{let n=e.c||"#d4a533",s=e.df||[0,0,0],r=s[0]|0,a=s[1]|0,o=s[2]|0;i.add(At(14),"#f6f2e8",0,0,0,7,4.6,7),i.add(qt(14),"#f1ece0",0,4.6,0,7.6,3.4,7.6),i.add(At(14),n,0,3.2,0,7.08,.8,7.08),i.add(At(14),n,0,5.4,0,6.3,.5,6.3),i.add(nt,"#b8902a",0,0,6.95,2,3.2,.3,0,1),i.lights.push(i.wp(0,2,7.4)),i.smoke.push(i.wp(0,8.4,0)),i.flag(0,0,-14,20);for(let l=0;l<7;l++){let h=Math.PI*(.2+l*.1),d=Math.cos(h)*15,f=13+Math.sin(h)*4;i.add(At(5),"#e8e2d2",d,0,f,.3,8.5,.3),i.add(qt(8),n,d,7,f,1,3,1,Math.PI),i.add(qt(6),"#d4a533",d,8.5,f,.35,1.5,.35)}let c=12;for(let l=0;l<c;l++){let h=l/c*Math.PI*2+.2;if(Math.sin(h)>.75)continue;let d=25+l%2*6;zn(i,Math.cos(h)*d,Math.sin(h)*d,.9+l%3*.1,l%3?"#f1ece0":n)}for(let l=0;l<3;l++){let h=-8+l*8;i.add(At(5),"#5a4632",h-3,0,22,.25,2,.25),i.add(At(5),"#5a4632",h+3,0,22,.25,2,.25),i.add(nt,"#7a5a38",h,1.7,22,6.2,.3,.3)}if(o>=1){let l=9+o*1.2,h=7+o*3.2,d=-29;i.add(nt,"#b5ae9f",0,0,d,l,h,l),i.add(nt,"#a39d90",0,h,d,l+1.6,1.2,l+1.6);for(let f=0;f<4;f++){let u=f%2?1:-1,p=f<2?1:-1;i.add(nt,"#a39d90",u*(l/2+.2),h+1.2,d+p*(l/2+.2),1.6,1.4,1.6)}o>=3&&i.add(qt(4),"#9c3b2a",0,h+1.2,d,l*.8,4+o,l*.8,Math.PI/4),i.add(nt,"#3a2a18",0,0,d+l/2,2.6,4,.3,0,1)}w_(i,42,a,r)};var jl=null;function Fd(i,t,e,n,s,r){if(!jl||Ft(t,e)<.6)return null;let a=7;for(let u=0;u<s.length;u++)a=a*31+s.charCodeAt(u)>>>0;r=Math.max(1,r|0);let o=an(a),c=Math.max(Ft(t,e),.5)-.3,l=.8+Math.min(r,50)*.005,h=new Vt().compose(new k(t,c,e),new me().setFromEuler(new Pe(0,(o()-.5)*.5,0)),new k(l,l,l)),d=new gc(h);Te.player(d,o,{c:n,lv:r});let f=new le(d.geom(),jl);return f.castShadow=!0,f.receiveShadow=!0,f.matrixAutoUpdate=!1,i.add(f),f}function b_(){let i=fn.filter(t=>t.kind!=="player");for(let t of fn){if(t.kind!=="player"||t._placed)continue;let e=t.x,n=t.y,s=75+t.lv*1.6;for(let r=0;r<400;r++){let a=r*2.39996,o=Math.sqrt(r)*22,c=e+Math.cos(a)*o,l=n+Math.sin(a)*o;if(!Ai(c,l)||Ft(c,l)<1||!En(c,l))continue;if(i.every(d=>Math.hypot(d.x-c,d.y-l)>s+(d.home?100:d.kind?45:95))&&fn.every(d=>d===t||d.kind!=="player"||!d._placed||Math.hypot(d.x-c,d.y-l)>s+120)){t.x=c,t.y=l;break}}t._placed=!0}}function Od(i){let t=g_(),e={},n=[],s=[],r=[],a=[];jl=t,b_();for(let d of fn){let f=an(d.id*9973+17),u=d.kind==="player"?.8+Math.min(d.lv,50)*.005:d.kind==="clan"?.95:d.kind==="camp"?.8+(d.lv||1)*.06:d.home?d.style==="homeDf"?.6:1.15:d.mn?.78:he.clamp(.8+Math.sqrt((d.p||8e3)/28e3)*.4,.82,1.2),p=Math.max(Ft(d.x,d.y),.5)-.3,v=(f()-.5)*.5,g=new Vt().compose(new k(d.x,p,d.y),new me().setFromEuler(new Pe(0,v,0)),new k(u,u,u)),m=new gc(g);(Te[d.style]||Te.steppe)(m,f,d),!d.kind&&!d.mn&&d.style!=="homeDf"&&M_(m,f,d),!d.kind&&!d.mn&&d.style!=="homeDf"&&E_(m,f,d);let _=new le(m.geom(),t);_.castShadow=!0,_.receiveShadow=!0,_.matrixAutoUpdate=!1,i.add(_),m.flags.forEach(E=>n.push({p:E,id:d.id,s:u*(d.home?1.3:1)})),s.push(...m.smoke),r.push(...m.lights),e[d.id]={c:d,mesh:_,top:m.top,view:d.kind==="camp"?95:d.kind==="clan"?140:d.kind==="player"?90+d.lv*2:150*u+(d.style==="alamut"||d.style==="tibet"?40:0),sc:u},a.push(e[d.id])}let o=m_();i.add(x_(n,o));let c=new _n,l=__(dn.filter(d=>!d.home&&!d.skip));i.add(l);let h=v_(qi);return i.add(h),{byId:e,list:a,smoke:s,lights:r,update(d,f,u){l.visible=u<2600,c.visible=u<3500,h.material.uniforms.opacity.value=he.clamp((u-150)/500,.25,.85)}}}var T_={wood:["\u{1F332}","\u041C\u043E\u0434\u043D\u044B \u0445\u0430\u0448"],meat:["\u{1F98C}","\u0410\u043D \u0430\u0433\u043D\u0443\u0443\u0440"],gold:["\u{1FA99}","\u0410\u043B\u0442\u043D\u044B \u0443\u0443\u0440\u0445\u0430\u0439"],grain:["\u{1F33E}","\u0422\u0430\u0440\u0438\u0430\u043D \u0442\u0430\u043B\u0431\u0430\u0439"]};function A_(i){let t=[],e=[],n=[],s=new k,r=new kt;for(let[o,c,l]of i){let h=o.index?o.toNonIndexed():o;h.computeVertexNormals();let d=h.attributes.position.array,f=h.attributes.normal.array,u=new Lt(c);r.getNormalMatrix(l);for(let p=0;p<d.length;p+=3)s.set(d[p],d[p+1],d[p+2]).applyMatrix4(l),t.push(s.x,s.y,s.z),s.set(f[p],f[p+1],f[p+2]).applyMatrix3(r).normalize(),e.push(s.x,s.y,s.z),n.push(u.r,u.g,u.b)}let a=new $t;return a.setAttribute("position",new Mt(t,3)),a.setAttribute("normal",new Mt(e,3)),a.setAttribute("color",new Mt(n,3)),a}var fi=(i=0,t=0,e=0,n=1,s=1,r=1,a=0)=>new Vt().compose(new k(i,t,e),new me().setFromEuler(new Pe(0,0,a)),new k(n,s,r));function Bd(i,t){let e=(s,r,a)=>new Et(s,r,a),n="#5b3c22";return A_([[e(2.6,1.1,.9),n,fi(0,1.75)],[e(.5,1.2,.45),n,fi(1.45,2.4,0,1,1,1,-.55)],[e(.9,.45,.42),n,fi(2,2.8,0,1,1,1,-.3)],...[[-1,-.3],[-1,.3],[1,-.3],[1,.3]].map(([s,r])=>[e(.25,1.3,.25),n,fi(s,.65,r)]),[e(.2,1,.2),"#202020",fi(-1.45,1.6,0,1,1,1,.35)],[e(.8,1.3,.8),i,fi(0,3)],[e(.55,.55,.55),"#e8c9a0",fi(0,4)],[e(.7,.3,.7),"#3a3a3a",fi(0,4.4)],[e(.12,4.2,.12),"#7a5a38",fi(.9,4,.5)],[e(1.3,.8,.1),t,fi(.9,5.9,.5)]])}var vc=null,R_=2*Math.tan(21*Math.PI/180),zd=i=>(i=Math.max(0,Math.round(i)),Math.floor(i/60)+":"+String(i%60).padStart(2,"0"));function Hd({B:i,G:t,camera:e,ctl:n,cities:s,scene:r,groundAt:a,owned:o}){let c=document.getElementById("labels"),l=new Map,h=new Map,d={};for(let D of s.list){let O=D.c;O.kind==="clan"?d["clan:"+O.ci]=D:O.gid!=null&&(d[O.gid]=D)}let f=new k,u=null,p={x:t.C.x,y:t.C.y};function v(D){let O=document.createElement("div");O.className="lb",O.style.display="none";let U=document.createElement("div");U.className="n";let $=document.createElement("span"),H=document.createElement("span");U.append($,H);let P=document.createElement("div");P.className="p",O.append(U,P),c.appendChild(O);let V={key:D,d:O,ic:$,tx:H,p:P,pos:new k,vis:!1,t0:null,t1:null,t2:null,cls:null,col:null,pri:0,far:1e9};return l.set(D,V),V}function g(D,O,U,$,H,P){D.t0!==O&&(D.ic.textContent=O?O+" ":"",D.t0=O),D.col!==P&&(D.ic.style.color=P||"",D.col=P),D.t1!==U&&(D.tx.textContent=U,D.t1=U),D.t2!==$&&(D.p.textContent=$,D.p.style.display=$?"":"none",D.t2=$),D.cls!==H&&(D.d.className="lb "+H,D.cls=H)}let m=(D,O,U)=>Math.max(Ft(D,O),0)+U,_=new _n;r.add(_);let E=new Map,M=new Vt,w=new k,S=new me,x=new k(0,1,0),y=new k;function b(D){let O=E.get(D.id);if(!O){let P=new $t().setFromPoints([new k,new k]),V=D.k!=="gather"&&D.k!=="visit",Q=new Tr(P,new Ir({color:V?16738880:16766832,dashSize:26,gapSize:16,transparent:!0,opacity:.9,depthTest:!1}));Q.renderOrder=6,Q.frustumCulled=!1,_.add(Q),vc||(vc={atk:Bd("#b8372b","#d9402e"),res:Bd("#c99a2b","#ffd770")});let lt=Math.max(1,Math.min(40,D.n||10)),et=new Be({vertexColors:!0}),wt=new nn(V?vc.atk:vc.res,et,lt);wt.frustumCulled=!1,wt.castShadow=!0,_.add(wt),O={line:Q,lb:v("m:"+D.id),atk:V,im:wt,n:lt},E.set(D.id,O)}O.m=D;let U=new k(D.fx,m(D.fx,D.fy,10),D.fy),$=new k(D.tx,m(D.tx,D.ty,10),D.ty);O.line.geometry.setFromPoints([U,$]),O.line.computeLineDistances();let H=D.k==="gather"?2*D.d+20-(Date.now()-D.t0)/1e3:D.d-(Date.now()-D.t0)/1e3;g(O.lb,O.atk?"\u2694":"\u{1F40E}","",H>0?zd(H):"","march",""),O.lb.pri=2e9,O.lb.far=1e9,O.lb.kind="march"}function T(){let D=Date.now();for(let O of E.values()){let U=O.m,$=(D-U.t0)/1e3,H;U.k==="gather"&&$>U.d+20?H=1-Math.min(1,($-U.d-20)/U.d):H=Math.min(1,$/Math.max(1,U.d));let P=U.fx+(U.tx-U.fx)*H,V=U.fy+(U.ty-U.fy)*H;O.lb.pos.set(P,m(P,V,14),V);{let Q=Math.hypot(U.tx-U.fx,U.ty-U.fy)||1,lt=(U.tx-U.fx)/Q,et=(U.ty-U.fy)/Q,wt=U.k==="gather"&&$>U.d+20,Ot=wt?-lt:lt,Ct=wt?-et:et,Xt=-Math.atan2(Ct,Ot),ee=D/1e3;for(let Ht=0;Ht<O.n;Ht++){let Ce=Math.floor(Ht/3),fe=(Ht%3-1)*10,Je=H*Q-Ce*13,xe=Math.max(0,Math.min(Q,Je)),mn=U.fx+lt*xe-et*fe,Ie=U.fy+et*xe+lt*fe;M.compose(w.set(mn,m(mn,Ie,.2)+Math.abs(Math.sin(ee*7+Ht*1.7))*.35,Ie),S.setFromAxisAngle(x,Xt),y.set(3.4,3.4,3.4)),O.im.setMatrixAt(Ht,M)}O.im.instanceMatrix.needsUpdate=!0,O.im.visible=H>.002&&H<.998||U.k==="gather"}}}function R(D){if(Math.hypot(D.C.x-p.x,D.C.y-p.y)>60){location.reload();return}let O=new Set;u=D.sel;for(let H of D.clans){let P="clan:"+H.i;O.add(P);let V=l.get(P)||v(P),Q=d[P];V.kind="clan",V.ci=H.i,V.ex=H.hx,V.ey=H.hy,V.pri=4e3,V.far=5200,V.pos.set(H.hx,(Q?Q.top:m(H.hx,H.hy,30))+6,H.hy),g(V,"\u2691",H.n,H.my?"\u041C\u0438\u043D\u0438\u0439 \u043A\u043B\u0430\u043D":"\u041A\u043B\u0430\u043D","clan",H.c)}for(let H of D.ents){let P="e:"+H.id;O.add(P);let V=l.get(P)||v(P),Q=d[H.id];V.kind=H.t,V.gid=H.id,V.ex=H.x,V.ey=H.y;let lt=H.t==="node"||H.t==="chest"||H.t==="yam";V.pos.set(H.x,(Q?Q.top:m(H.x,H.y,lt?10:26))+6,H.y);let et=H.cd?" \xB7 \u23F3"+zd(H.cd):"",wt="",Ot="",Ct="",Xt="",ee="";if(H.t==="city")wt="\u{1F3E0}",Ot="\u041C\u0438\u043D\u0438\u0439 \u043D\u0443\u0442\u0430\u0433",Xt="home",V.pri=1e9,V.far=1e9;else if(H.t==="kingdom")Ot=H.n,Ct="\u2694 "+Bn(H.p)+et,V.pri=H.p,V.far=1e9;else if(H.t==="camp")wt="\u2620",Ot=H.hq&&H.n?H.n:"\u0414\u044D\u044D\u0440\u044D\u043C\u0447\u0438\u0434",Ct="Lv "+H.lv+" \xB7 \u2694 "+Bn(H.p)+et,Xt="camp",V.pri=H.hq?5e5:H.lv,V.far=H.hq?1e9:2300;else if(H.t==="node"){let Ht=T_[H.rt]||["\u26CF","\u041D\u04E9\u04E9\u0446"];wt=Ht[0],Ot=Ht[1],Ct="Lv "+H.lv+et,Xt="node",V.pri=H.lv*.01,V.far=1500}else H.t==="chest"?(wt="\u{1F48E}",Ot=H.nm||"\u042D\u0440\u0434\u044D\u043D\u044D\u0441",Xt="chest",V.pri=.5,V.far=2600):H.t==="yam"?(wt="\u{1F40E}",Ot=H.n||"\u042F\u043C",Xt="yam",V.pri=.3,V.far=1800):(wt=H.nf?"\u26FA":"\u2694",Ot=H.n||"\u0414\u0430\u0439\u0441\u0430\u043D",Ct=H.p?"\u2694 "+Bn(H.p)+et:"",Xt="foe",ee=H.c,V.pri=3e3,V.far=H.cwb?1e9:3200);u!=null&&String(u)===String(H.id)&&(Xt+=" sel"),g(V,wt,Ot,Ct,Xt,ee)}if(o){let H=[];for(let P of D.ents)P.t==="kingdom"&&P.w>0&&d[P.id]&&H.push(d[P.id].c.id);o.setAll(H)}let U=new Set;for(let H of D.pls||[]){let P="p:"+H.id;O.add(P),U.add(P);let V=l.get(P)||v(P),Q=Math.max(1,H.l|0),lt=String(Q),et=h.get(P);(!et||et.sig!==lt)&&(et&&et.m&&(r.remove(et.m),et.m.geometry.dispose()),h.set(P,{m:Fd(r,H.x,H.y,H.c,H.id,Q),sig:lt})),V.kind="pl",V.gid=null,V.pid=H.id,V.pn=H.n,V.ex=H.x,V.ey=H.y,V.pri=H.p*.001,V.far=2400,V.pos.set(H.x,m(H.x,H.y,18+(Q>=25?22:Q>=10?10:0))+6,H.y),g(V,"",H.n,"Lv "+Q+" \xB7 \u2694 "+Bn(H.p),"pl",H.c)}for(let[H,P]of h)U.has(H)||(P&&P.m&&(r.remove(P.m),P.m.geometry.dispose()),h.delete(H));let $=new Set;for(let H of D.marches||[])$.add(H.id),O.add("m:"+H.id),b(H);for(let[H,P]of E)$.has(H)||(_.remove(P.line),P.line.geometry.dispose(),P.line.material.dispose(),_.remove(P.im),P.im.material.dispose(),P.im.dispose(),E.delete(H));for(let[H,P]of l)O.has(H)||(P.d.remove(),l.delete(H))}function L(){try{R(i.data())}catch(D){console.error("w3d sync",D)}}function F(){T();let D=[],O=[...l.values()].sort((U,$)=>$.pri-U.pri);for(let U of O){f.copy(U.pos).project(e);let $=e.position.distanceTo(U.pos),H=U.cls&&U.cls.includes(" sel"),P=f.z<1&&Math.abs(f.x)<1.1&&Math.abs(f.y)<1.15;P&&!H&&$>U.far&&(P=!1);let V=(f.x*.5+.5)*Kt.w,Q=(-f.y*.5+.5)*Kt.h,lt=he.clamp(1400/$,.62,1.2)*(U.kind==="city"?1.1:U.kind==="node"||U.kind==="yam"||U.kind==="chest"?.85:1);if(P&&U.kind!=="march"){let et=(U.kind==="node"?90:120)*lt,wt=32*lt;for(let Ot of D)if(Math.abs(Ot.x-V)<(Ot.w+et)/2&&Math.abs(Ot.y-Q)<(Ot.h+wt)/2){P=H||U.kind==="city";break}P&&D.push({x:V,y:Q,w:et,h:wt})}P!==U.vis&&(U.d.style.display=P?"block":"none",U.vis=P),P&&(U.d.style.transform=`translate(${V.toFixed(1)}px,${Q.toFixed(1)}px) translate(-50%,-100%) scale(${lt.toFixed(3)})`)}}let I=null,B=D=>he.clamp(Kt.h/(D*R_),n.minD,n.maxD);function q(D,O){let U=D.x+D.cw/D.z/2,$=D.y+D.ch/D.z/2,H=B(D.z);O&&(Math.hypot(U-n.t.x,$-n.t.z)>600||Math.abs(Math.log(H/n.dist))>.7)?n.flyTo(U,$,H,{dur:.9}):(n.anim=null,n.vel.set(0,0),n.t.x=U,n.t.z=$,n.dist=H)}function X(){let D=i.view();!D||!D.cw||!D.z||(I?(Math.abs(D.x-I.x)>.5||Math.abs(D.y-I.y)>.5||Math.abs(D.z/I.z-1)>.001)&&q(D,!0):q(D,!1),I=i.setView(n.t.x,n.t.z,1/n.scale())||null)}function Z(D,O){let U=null,$=1e9;for(let H of l.values()){if(!H.vis||H.kind==="march")continue;f.copy(H.pos).project(e);let P=(f.x*.5+.5)*Kt.w,V=(-f.y*.5+.5)*Kt.h,Q=Math.hypot(P-D,V-(O-10));Q<$&&($=Q,U=H)}try{if(U&&$<50)U.kind==="pl"?i.tapPl(U.pid,U.pn):U.kind==="clan"?i.tapClan(U.ci):i.tapEnt(U.gid),U.kind!=="clan"&&U.kind!=="pl"&&n.flyTo(U.ex,U.ey+20,n.dist,{dur:.7});else{let H=a(D,O);i.tapGround(H?H.x:1e7,H?H.z:1e7)}}catch(H){console.error("w3d tap",H)}setTimeout(L,60)}return L(),setInterval(L,1e3),{onTap:Z,update(){X(),F()}}}var C_=i=>new Lt(i);function ge(i){let t=[],e=[],n=[],s=new k,r=new kt;for(let[o,c,l]of i){let h=o.index?o.toNonIndexed():o;h.computeVertexNormals();let d=h.attributes.position.array,f=h.attributes.normal.array,u=C_(c);r.getNormalMatrix(l);for(let p=0;p<d.length;p+=3)s.set(d[p],d[p+1],d[p+2]).applyMatrix4(l),t.push(s.x,s.y,s.z),s.set(f[p],f[p+1],f[p+2]).applyMatrix3(r).normalize(),e.push(s.x,s.y,s.z),n.push(u.r,u.g,u.b)}let a=new $t;return a.setAttribute("position",new Mt(t,3)),a.setAttribute("normal",new Mt(e,3)),a.setAttribute("color",new Mt(n,3)),a}var rt=(i=0,t=0,e=0,n=1,s=1,r=1,a=0,o=0,c=0)=>new Vt().compose(new k(i,t,e),new me().setFromEuler(new Pe(a,o,c)),new k(n,s,r)),P_=i=>(i.computeBoundingSphere(),i);function I_(i,t){let e=new Be({vertexColors:!0});return e.onBeforeCompile=n=>{n.uniforms.uTime=te.uTime,n.uniforms.uWin=te.uWin,n.uniforms.uAut=te.uAut,n.fragmentShader=n.fragmentShader.replace("#include <common>",`#include <common>
uniform float uWin, uAut; varying float vSz;`).replace("#include <color_fragment>",`#include <color_fragment>
{ float leaf = smoothstep(0.015, 0.08, diffuseColor.g - diffuseColor.r), lat = smoothstep(4600.0, 3000.0, vSz);
  vec3 au = mix(vec3(0.55, 0.3, 0.05), vec3(0.62, 0.12, 0.04), fract(vSz*0.013)) ;
  diffuseColor.rgb = mix(diffuseColor.rgb, au, uAut * leaf * (0.35 + 0.5*lat));
  diffuseColor.rgb = mix(diffuseColor.rgb, vec3(0.8, 0.85, 0.9), uWin * lat * (0.25 + 0.45*leaf)); } // \u04E9\u0432\u04E9\u043B: \u043C\u043E\u0434 \u0446\u0430\u0441\u0442\u0430\u0439`),n.vertexShader=n.vertexShader.replace("#include <common>",`#include <common>
uniform float uTime; varying float vSz;`).replace("#include <begin_vertex>",`#include <begin_vertex>
vSz = modelMatrix[3].z;
=======
transformed.y -= wx*wx*0.06;`)};let s=new vn(e,n,i.length),r=new Float32Array(i.length*2),a=new Float32Array(i.length),o=new zt,l=new ye,c=new D;return i.forEach((h,u)=>{l.setFromEuler(new Re(0,.35+Math.sin(u*3.1)*.3,0)),c.set(9*h.s,5.6*h.s,9*h.s),o.compose(h.p.clone().add(new D(0,-2.8*h.s,0)),l,c),s.setMatrixAt(u,o),r[u*2]=h.id%t.cols,r[u*2+1]=Math.floor(h.id/t.cols),a[u]=u*1.7}),e.setAttribute("aCell",new _n(r,2)),e.setAttribute("aPh",new _n(a,1)),s.castShadow=!0,s.frustumCulled=!1,s}var wx={euro:["#c9b25a","#8aa04a","#a3763f","#b9a65e","#77964a"],rus:["#b9a65e","#8aa04a","#94693e"],byz:["#c9b25a","#a89a50","#8f6a3c"],islam:["#8aa04a","#a7b45a","#9c7a4a"],india:["#8aa04a","#b8b35c","#6f9a48"],china:["#5f9a6a","#7fae5a","#b8b35c"],seasia:["#6f9a4a","#88a850","#7a9a58"],japan:["#5f9a6a","#7fae5a"],nordic:["#8aa04a","#9c8a4a"],oasis:["#7fa64e","#b8b35c"],sahel:["#b8a560","#9c8a4a"]};function Ax(i){let t=[],e=[],n=[];for(let a of i){let o=wx[a.style];if(!o)continue;let l=Wn(a.id*77+5),c=l()*.8;for(let h=0;h<46;h++){let u=l()*Math.PI*2,d=62+l()*75,f=a.x+Math.cos(u)*d,p=a.y+Math.sin(u)*d;if(!wi(f,p))continue;let v=jt(f,p);if(Math.abs(jt(f+8,p)-v)>4||Math.abs(jt(f,p+8)-v)>4)continue;let m=10+l()*12,g=8+l()*10,_=Math.round(u/(Math.PI/2))*Math.PI/2+c,T=Math.cos(_),y=Math.sin(_),w=Dr(o[Math.floor(l()*o.length)]),S=4,x=[];for(let E=0;E<=S;E++)for(let L=0;L<=S;L++){let R=(L/S-.5)*m,I=(E/S-.5)*g,C=f+R*T-I*y,U=p+R*y+I*T;x.push([C,jt(C,U)+.35,U])}for(let E=0;E<S;E++)for(let L=0;L<S;L++){let R=x[E*(S+1)+L],I=x[E*(S+1)+L+1],C=x[(E+1)*(S+1)+L],U=x[(E+1)*(S+1)+L+1],P=(L%2?.86:1)*.72;for(let V of[R,C,I,I,C,U])t.push(...V),n.push(0,1,0),e.push(w.r*P,w.g*P,w.b*P)}}}let s=new ee;s.setAttribute("position",new Pt(t,3)),s.setAttribute("normal",new Pt(n,3)),s.setAttribute("color",new Pt(e,3)),s.computeVertexNormals();let r=new ce(s,new We({vertexColors:!0,polygonOffset:!0,polygonOffsetFactor:-1,polygonOffsetUnits:-1}));return r.receiveShadow=!0,r}function Rx(i){let t=[],e=[],n=[],s=new Set,r=Dr("#7d6a4e");for(let l of i){let c=i.filter(h=>h!==l).map(h=>[h,Math.hypot(h.x-l.x,h.y-l.y)]).sort((h,u)=>h[1]-u[1]).slice(0,2);for(let[h,u]of c){let d=Math.min(l.id,h.id)+"_"+Math.max(l.id,h.id);if(s.has(d)||u>1100)continue;let f=Math.ceil(u/12),p=[],v=!0,m=-(h.y-l.y)/u,g=(h.x-l.x)/u;for(let T=0;T<=f;T++){let y=T/f,w=Math.sin(y*Math.PI)*u*.06*Math.sin(l.id+h.id),S=l.x+(h.x-l.x)*y+m*w,x=l.y+(h.y-l.y)*y+g*w;if(!wi(S,x)||jt(S,x)>160){v=!1;break}p.push([S,x])}if(!v)continue;s.add(d);let _=t.length/3;p.forEach(([T,y],w)=>{let S=p[Math.max(w-1,0)],x=p[Math.min(w+1,p.length-1)],E=x[0]-S[0],L=x[1]-S[1],R=Math.hypot(E,L)||1,I=-L/R*1.05,C=E/R*1.05;if(t.push(T+I,jt(T+I,y+C)+.45,y+C,T-I,jt(T-I,y-C)+.45,y-C),n.push(r.r,r.g,r.b,r.r,r.g,r.b),w){let U=_+w*2;e.push(U-2,U-1,U,U,U-1,U+1)}})}}let a=new ee;a.setAttribute("position",new Pt(t,3)),a.setAttribute("color",new Pt(n,3)),a.setIndex(e),a.computeVertexNormals();let o=new ce(a,new We({vertexColors:!0,polygonOffset:!0,polygonOffsetFactor:-1,polygonOffsetUnits:-1}));return o.receiveShadow=!0,o}function Cx(i){let t=[],e=[],n=[],s=[];for(let h of i){let u=Dr(h.c),d=t.length/3;t.push(h.zx,Math.max(jt(h.zx,h.zy),0)+.6,h.zy),e.push(u.r,u.g,u.b),n.push(.12);for(let v=0;v<=128;v++){let m=v/128*Math.PI*2;for(let[g,_]of[[414,.14],[435,.35],[440,1],[444,1],[449,0]]){let T=h.zx+Math.cos(m)*g,y=h.zy+Math.sin(m)*g;t.push(T,Math.max(jt(T,y),0)+.7,y),e.push(u.r,u.g,u.b),n.push(_)}}let f=5,p=(v,m)=>d+1+v*f+m;for(let v=0;v<128;v++){s.push(d,p(v,0),p(v+1,0));for(let m=0;m<f-1;m++)s.push(p(v,m),p(v,m+1),p(v+1,m+1),p(v,m),p(v+1,m+1),p(v+1,m))}}let o=new ee;o.setAttribute("position",new Pt(t,3)),o.setAttribute("color",new Pt(e,3)),o.setAttribute("aA",new Pt(n,1)),o.setIndex(s);let l=new Ce({transparent:!0,depthWrite:!1,side:nn,polygonOffset:!0,polygonOffsetFactor:-2,polygonOffsetUnits:-2,uniforms:{opacity:{value:.8}},vertexShader:"attribute vec3 color; attribute float aA; varying vec3 vC; varying float vA; void main(){ vC = color; vA = aA; gl_Position = projectionMatrix * modelViewMatrix * vec4(position,1.0); }",fragmentShader:"uniform float opacity; varying vec3 vC; varying float vA; void main(){ gl_FragColor = vec4(vC, vA*opacity); }"}),c=new ce(o,l);return c.renderOrder=2,c.frustumCulled=!1,c}var Ac=null;xe.home=(i,t,e)=>xe.player(i,t,e);function Px(i,t,e,n){let s=e>=3,r=e>=1&&e<=2,a=e===0?1.7:e<=2?4.2:e===3?5.5:e===4?6.5:8,o=s?e>=5?3.2:2.4:r?1.1:.7,l=s?e>=5?"#b0aa9c":"#a39d90":r?"#6a4a2c":"#7a5a38",c=5,h=(p,v,m,g)=>{let _=(p+m)/2,T=(v+g)/2,y=Math.hypot(m-p,g-v),w=-Math.atan2(g-v,m-p);i.add(nt,l,_,0,T,y,a,o,w);let S=Math.max(1,Math.floor(y/3.2));for(let x=0;x<S;x++){let E=(x+.5)/S,L=p+(m-p)*E,R=v+(g-v)*E;s?i.add(nt,l,L,a,R,1.4,1.1,o+.3,w):r?i.add(Jt(5),"#5a3e22",L,a,R,1.1,1.8,1.1):i.add(nt,"#6a4e30",L,0,R,.45,2.3,.45)}};h(-t,-t,t,-t),h(-t,-t,-t,t),h(t,-t,t,t),h(-t,t,-c,t),h(c,t,t,t);let u=Math.max(a,3.4);i.add(nt,"#3a2a18",-c,0,t,.9,u+.6,.9),i.add(nt,"#3a2a18",c,0,t,.9,u+.6,.9),i.add(nt,"#3a2a18",0,u,t,2*c+.9,.7,.9);let d=[[-t,-t],[t,-t],[-t,t],[t,t]],f=Math.min(4,n);for(let p=0;p<f;p++){let[v,m]=d[p],g=7+n*2.2,_=e>=3||n>=3;i.add(Ut(10),_?"#a39d90":"#8a6a42",v,0,m,3.4,g,3.4),i.add(Ut(10),_?"#8d877b":"#6a4a2c",v,g,m,4.2,.8,4.2),i.add(Jt(10),"#9c3b2a",v,g+.8,m,4.4,3.6,4.4)}}xe.player=(i,t,e)=>{let n=e.c||"#d4a533",s=e.df||[0,0,0],r=s[0]|0,a=s[1]|0,o=s[2]|0;i.add(Ut(14),"#f6f2e8",0,0,0,7,4.6,7),i.add(Jt(14),"#f1ece0",0,4.6,0,7.6,3.4,7.6),i.add(Ut(14),n,0,3.2,0,7.08,.8,7.08),i.add(Ut(14),n,0,5.4,0,6.3,.5,6.3),i.add(nt,"#b8902a",0,0,6.95,2,3.2,.3,0,1),i.lights.push(i.wp(0,2,7.4)),i.smoke.push(i.wp(0,8.4,0)),i.flag(0,0,-14,20);for(let c=0;c<7;c++){let h=Math.PI*(.2+c*.1),u=Math.cos(h)*15,d=13+Math.sin(h)*4;i.add(Ut(5),"#e8e2d2",u,0,d,.3,8.5,.3),i.add(Jt(8),n,u,7,d,1,3,1,Math.PI),i.add(Jt(6),"#d4a533",u,8.5,d,.35,1.5,.35)}let l=12;for(let c=0;c<l;c++){let h=c/l*Math.PI*2+.2;if(Math.sin(h)>.75)continue;let u=25+c%2*6;Os(i,Math.cos(h)*u,Math.sin(h)*u,.9+c%3*.1,c%3?"#f1ece0":n)}for(let c=0;c<3;c++){let h=-8+c*8;i.add(Ut(5),"#5a4632",h-3,0,22,.25,2,.25),i.add(Ut(5),"#5a4632",h+3,0,22,.25,2,.25),i.add(nt,"#7a5a38",h,1.7,22,6.2,.3,.3)}if(o>=1){let c=9+o*1.2,h=7+o*3.2,u=-29;i.add(nt,"#b5ae9f",0,0,u,c,h,c),i.add(nt,"#a39d90",0,h,u,c+1.6,1.2,c+1.6);for(let d=0;d<4;d++){let f=d%2?1:-1,p=d<2?1:-1;i.add(nt,"#a39d90",f*(c/2+.2),h+1.2,u+p*(c/2+.2),1.6,1.4,1.6)}o>=3&&i.add(Jt(4),"#9c3b2a",0,h+1.2,u,c*.8,4+o,c*.8,Math.PI/4),i.add(nt,"#3a2a18",0,0,u+c/2,2.6,4,.3,0,1)}Px(i,42,a,r)};function cd(i,t,e,n,s,r){if(!Ac||jt(t,e)<.6)return null;let a=7;for(let f=0;f<s.length;f++)a=a*31+s.charCodeAt(f)>>>0;let o=Wn(a),l=Math.max(jt(t,e),.5)-.3,c=.6,h=new zt().compose(new D(t,l,e),new ye().setFromEuler(new Re(0,(o()-.5)*1.2,0)),new D(c,c,c)),u=new Qo(h);xe.player(u,o,{c:n,df:r});let d=new ce(u.geom(),Ac);return d.receiveShadow=!0,d.matrixAutoUpdate=!1,i.add(d),d}function hd(i){let t=bx(),e={},n=[],s=[],r=[],a=[];Ac=t;for(let u of Xn){let d=Wn(u.id*9973+17),f=u.kind==="clan"?.95:u.kind==="camp"?.8+(u.lv||1)*.06:u.home?.6:u.mn?.78:Se.clamp(.8+Math.sqrt((u.p||8e3)/28e3)*.4,.82,1.2),p=Math.max(jt(u.x,u.y),.5)-.3,v=(d()-.5)*.5,m=new zt().compose(new D(u.x,p,u.y),new ye().setFromEuler(new Re(0,v,0)),new D(f,f,f)),g=new Qo(m);(xe[u.style]||xe.steppe)(g,d,u);let _=new ce(g.geom(),t);_.castShadow=!0,_.receiveShadow=!0,_.matrixAutoUpdate=!1,i.add(_),g.flags.forEach(T=>n.push({p:T,id:u.id,s:f*(u.home?1.3:1)})),s.push(...g.smoke),r.push(...g.lights),e[u.id]={c:u,mesh:_,top:g.top,view:u.kind==="camp"?95:u.kind==="clan"?140:150*f+(u.style==="alamut"||u.style==="tibet"?40:0),sc:f},a.push(e[u.id])}let o=Ex();i.add(Tx(n,o));let l=Ax(Qe.filter(u=>!u.skip)),c=Rx(Qe.filter(u=>!u.home&&!u.skip));i.add(l),i.add(c);let h=Cx(Us);return i.add(h),{byId:e,list:a,smoke:s,lights:r,update(u,d,f){c.visible=f<2600,l.visible=f<3500,h.material.uniforms.opacity.value=Se.clamp((f-150)/500,.25,.85)}}}var Ix={wood:["\u{1F332}","\u041C\u043E\u0434\u043D\u044B \u0445\u0430\u0448"],meat:["\u{1F98C}","\u0410\u043D \u0430\u0433\u043D\u0443\u0443\u0440"],gold:["\u{1FA99}","\u0410\u043B\u0442\u043D\u044B \u0443\u0443\u0440\u0445\u0430\u0439"],grain:["\u{1F33E}","\u0422\u0430\u0440\u0438\u0430\u043D \u0442\u0430\u043B\u0431\u0430\u0439"]};function Lx(i){let t=[],e=[],n=[],s=new D,r=new Ft;for(let[o,l,c]of i){let h=o.index?o.toNonIndexed():o;h.computeVertexNormals();let u=h.attributes.position.array,d=h.attributes.normal.array,f=new It(l);r.getNormalMatrix(c);for(let p=0;p<u.length;p+=3)s.set(u[p],u[p+1],u[p+2]).applyMatrix4(c),t.push(s.x,s.y,s.z),s.set(d[p],d[p+1],d[p+2]).applyMatrix3(r).normalize(),e.push(s.x,s.y,s.z),n.push(f.r,f.g,f.b)}let a=new ee;return a.setAttribute("position",new Pt(t,3)),a.setAttribute("normal",new Pt(e,3)),a.setAttribute("color",new Pt(n,3)),a}var Jn=(i=0,t=0,e=0,n=1,s=1,r=1,a=0)=>new zt().compose(new D(i,t,e),new ye().setFromEuler(new Re(0,0,a)),new D(n,s,r));function ud(i,t){let e=(s,r,a)=>new ue(s,r,a),n="#5b3c22";return Lx([[e(2.6,1.1,.9),n,Jn(0,1.75)],[e(.5,1.2,.45),n,Jn(1.45,2.4,0,1,1,1,-.55)],[e(.9,.45,.42),n,Jn(2,2.8,0,1,1,1,-.3)],...[[-1,-.3],[-1,.3],[1,-.3],[1,.3]].map(([s,r])=>[e(.25,1.3,.25),n,Jn(s,.65,r)]),[e(.2,1,.2),"#202020",Jn(-1.45,1.6,0,1,1,1,.35)],[e(.8,1.3,.8),i,Jn(0,3)],[e(.55,.55,.55),"#e8c9a0",Jn(0,4)],[e(.7,.3,.7),"#3a3a3a",Jn(0,4.4)],[e(.12,4.2,.12),"#7a5a38",Jn(.9,4,.5)],[e(1.3,.8,.1),t,Jn(.9,5.9,.5)]])}var el=null,Nx=2*Math.tan(21*Math.PI/180),dd=i=>(i=Math.max(0,Math.round(i)),Math.floor(i/60)+":"+String(i%60).padStart(2,"0"));function fd({B:i,G:t,camera:e,ctl:n,cities:s,scene:r,groundAt:a}){let o=document.getElementById("labels"),l=new Map,c=new Map,h={};for(let F of s.list){let z=F.c;z.kind==="clan"?h["clan:"+z.ci]=F:z.gid!=null&&(h[z.gid]=F)}let u=new D,d=null,f={x:t.C.x,y:t.C.y};function p(F){let z=document.createElement("div");z.className="lb",z.style.display="none";let B=document.createElement("div");B.className="n";let $=document.createElement("span"),k=document.createElement("span");B.append($,k);let it=document.createElement("div");it.className="p",z.append(B,it),o.appendChild(z);let G={key:F,d:z,ic:$,tx:k,p:it,pos:new D,vis:!1,t0:null,t1:null,t2:null,cls:null,col:null,pri:0,far:1e9};return l.set(F,G),G}function v(F,z,B,$,k,it){F.t0!==z&&(F.ic.textContent=z?z+" ":"",F.t0=z),F.col!==it&&(F.ic.style.color=it||"",F.col=it),F.t1!==B&&(F.tx.textContent=B,F.t1=B),F.t2!==$&&(F.p.textContent=$,F.p.style.display=$?"":"none",F.t2=$),F.cls!==k&&(F.d.className="lb "+k,F.cls=k)}let m=(F,z,B)=>Math.max(jt(F,z),0)+B,g=new wn;r.add(g);let _=new Map,T=new zt,y=new D,w=new ye,S=new D(0,1,0),x=new D;function E(F){let z=_.get(F.id);if(!z){let it=new ee().setFromPoints([new D,new D]),G=F.k!=="gather"&&F.k!=="visit",rt=new rr(it,new ur({color:G?16738880:16766832,dashSize:26,gapSize:16,transparent:!0,opacity:.9,depthTest:!1}));rt.renderOrder=6,rt.frustumCulled=!1,g.add(rt),el||(el={atk:ud("#b8372b","#d9402e"),res:ud("#c99a2b","#ffd770")});let ht=Math.max(1,Math.min(40,F.n||10)),St=new We({vertexColors:!0}),ot=new vn(G?el.atk:el.res,St,ht);ot.frustumCulled=!1,ot.castShadow=!0,g.add(ot),z={line:rt,lb:p("m:"+F.id),atk:G,im:ot,n:ht},_.set(F.id,z)}z.m=F;let B=new D(F.fx,m(F.fx,F.fy,10),F.fy),$=new D(F.tx,m(F.tx,F.ty,10),F.ty);z.line.geometry.setFromPoints([B,$]),z.line.computeLineDistances();let k=F.k==="gather"?2*F.d+20-(Date.now()-F.t0)/1e3:F.d-(Date.now()-F.t0)/1e3;v(z.lb,z.atk?"\u2694":"\u{1F40E}","",k>0?dd(k):"","march",""),z.lb.pri=2e9,z.lb.far=1e9,z.lb.kind="march"}function L(){let F=Date.now();for(let z of _.values()){let B=z.m,$=(F-B.t0)/1e3,k;B.k==="gather"&&$>B.d+20?k=1-Math.min(1,($-B.d-20)/B.d):k=Math.min(1,$/Math.max(1,B.d));let it=B.fx+(B.tx-B.fx)*k,G=B.fy+(B.ty-B.fy)*k;z.lb.pos.set(it,m(it,G,14),G);{let rt=Math.hypot(B.tx-B.fx,B.ty-B.fy)||1,ht=(B.tx-B.fx)/rt,St=(B.ty-B.fy)/rt,ot=B.k==="gather"&&$>B.d+20,Rt=ot?-ht:ht,le=ot?-St:St,wt=-Math.atan2(le,Rt),te=F/1e3;for(let Yt=0;Yt<z.n;Yt++){let Xt=Math.floor(Yt/3),Te=(Yt%3-1)*10,be=k*rt-Xt*13,He=Math.max(0,Math.min(rt,be)),fe=B.fx+ht*He-St*Te,rn=B.fy+St*He+ht*Te;T.compose(y.set(fe,m(fe,rn,.2)+Math.abs(Math.sin(te*7+Yt*1.7))*.35,rn),w.setFromAxisAngle(S,wt),x.set(3.4,3.4,3.4)),z.im.setMatrixAt(Yt,T)}z.im.instanceMatrix.needsUpdate=!0,z.im.visible=k>.002&&k<.998||B.k==="gather"}}}function R(F){if(Math.hypot(F.C.x-f.x,F.C.y-f.y)>60){location.reload();return}let z=new Set;d=F.sel;for(let k of F.clans){let it="clan:"+k.i;z.add(it);let G=l.get(it)||p(it),rt=h[it];G.kind="clan",G.ci=k.i,G.ex=k.hx,G.ey=k.hy,G.pri=4e3,G.far=5200,G.pos.set(k.hx,(rt?rt.top:m(k.hx,k.hy,30))+6,k.hy),v(G,"\u2691",k.n,k.my?"\u041C\u0438\u043D\u0438\u0439 \u043A\u043B\u0430\u043D":"\u041A\u043B\u0430\u043D","clan",k.c)}for(let k of F.ents){let it="e:"+k.id;z.add(it);let G=l.get(it)||p(it),rt=h[k.id];G.kind=k.t,G.gid=k.id,G.ex=k.x,G.ey=k.y;let ht=k.t==="node"||k.t==="chest"||k.t==="yam";G.pos.set(k.x,(rt?rt.top:m(k.x,k.y,ht?10:26))+6,k.y);let St=k.cd?" \xB7 \u23F3"+dd(k.cd):"",ot="",Rt="",le="",wt="",te="";if(k.t==="city")ot="\u{1F3E0}",Rt="\u041C\u0438\u043D\u0438\u0439 \u043D\u0443\u0442\u0430\u0433",wt="home",G.pri=1e9,G.far=1e9;else if(k.t==="kingdom")Rt=k.n,le="\u2694 "+qn(k.p)+St,G.pri=k.p,G.far=1e9;else if(k.t==="camp")ot="\u2620",Rt=k.hq&&k.n?k.n:"\u0414\u044D\u044D\u0440\u044D\u043C\u0447\u0438\u0434",le="Lv "+k.lv+" \xB7 \u2694 "+qn(k.p)+St,wt="camp",G.pri=k.hq?5e5:k.lv,G.far=k.hq?1e9:2300;else if(k.t==="node"){let Yt=Ix[k.rt]||["\u26CF","\u041D\u04E9\u04E9\u0446"];ot=Yt[0],Rt=Yt[1],le="Lv "+k.lv+St,wt="node",G.pri=k.lv*.01,G.far=1500}else k.t==="chest"?(ot="\u{1F48E}",Rt=k.nm||"\u042D\u0440\u0434\u044D\u043D\u044D\u0441",wt="chest",G.pri=.5,G.far=2600):k.t==="yam"?(ot="\u{1F40E}",Rt=k.n||"\u042F\u043C",wt="yam",G.pri=.3,G.far=1800):(ot=k.nf?"\u26FA":"\u2694",Rt=k.n||"\u0414\u0430\u0439\u0441\u0430\u043D",le=k.p?"\u2694 "+qn(k.p)+St:"",wt="foe",te=k.c,G.pri=3e3,G.far=k.cwb?1e9:3200);d!=null&&String(d)===String(k.id)&&(wt+=" sel"),v(G,ot,Rt,le,wt,te)}let B=new Set;for(let k of F.pls||[]){let it="p:"+k.id;z.add(it),B.add(it);let G=l.get(it)||p(it),rt=(k.df||[]).join("."),ht=c.get(it);(!ht||ht.sig!==rt)&&(ht&&ht.m&&(r.remove(ht.m),ht.m.geometry.dispose()),c.set(it,{m:cd(r,k.x,k.y,k.c,k.id,k.df),sig:rt})),G.kind="pl",G.gid=null,G.pid=k.id,G.pn=k.n,G.ex=k.x,G.ey=k.y,G.pri=k.p*.001,G.far=2400,G.pos.set(k.x,m(k.x,k.y,18)+6,k.y),v(G,"",k.n,"\u2694 "+qn(k.p),"pl",k.c)}for(let[k,it]of c)B.has(k)||(it&&it.m&&(r.remove(it.m),it.m.geometry.dispose()),c.delete(k));let $=new Set;for(let k of F.marches||[])$.add(k.id),z.add("m:"+k.id),E(k);for(let[k,it]of _)$.has(k)||(g.remove(it.line),it.line.geometry.dispose(),it.line.material.dispose(),g.remove(it.im),it.im.material.dispose(),it.im.dispose(),_.delete(k));for(let[k,it]of l)z.has(k)||(it.d.remove(),l.delete(k))}function I(){try{R(i.data())}catch(F){console.error("w3d sync",F)}}function C(){L();let F=[],z=[...l.values()].sort((B,$)=>$.pri-B.pri);for(let B of z){u.copy(B.pos).project(e);let $=e.position.distanceTo(B.pos),k=B.cls&&B.cls.includes(" sel"),it=u.z<1&&Math.abs(u.x)<1.1&&Math.abs(u.y)<1.15;it&&!k&&$>B.far&&(it=!1);let G=(u.x*.5+.5)*Zt.w,rt=(-u.y*.5+.5)*Zt.h,ht=Se.clamp(1400/$,.62,1.2)*(B.kind==="city"?1.1:B.kind==="node"||B.kind==="yam"||B.kind==="chest"?.85:1);if(it&&B.kind!=="march"){let St=(B.kind==="node"?90:120)*ht,ot=32*ht;for(let Rt of F)if(Math.abs(Rt.x-G)<(Rt.w+St)/2&&Math.abs(Rt.y-rt)<(Rt.h+ot)/2){it=k||B.kind==="city";break}it&&F.push({x:G,y:rt,w:St,h:ot})}it!==B.vis&&(B.d.style.display=it?"block":"none",B.vis=it),it&&(B.d.style.transform=`translate(${G.toFixed(1)}px,${rt.toFixed(1)}px) translate(-50%,-100%) scale(${ht.toFixed(3)})`)}}let U=null,P=F=>Se.clamp(Zt.h/(F*Nx),n.minD,n.maxD);function V(F,z){let B=F.x+F.cw/F.z/2,$=F.y+F.ch/F.z/2,k=P(F.z);z&&(Math.hypot(B-n.t.x,$-n.t.z)>600||Math.abs(Math.log(k/n.dist))>.7)?n.flyTo(B,$,k,{dur:.9}):(n.anim=null,n.vel.set(0,0),n.t.x=B,n.t.z=$,n.dist=k)}function W(){let F=i.view();!F||!F.cw||!F.z||(U?(Math.abs(F.x-U.x)>.5||Math.abs(F.y-U.y)>.5||Math.abs(F.z/U.z-1)>.001)&&V(F,!0):V(F,!1),U=i.setView(n.t.x,n.t.z,1/n.scale())||null)}function q(F,z){let B=null,$=1e9;for(let k of l.values()){if(!k.vis||k.kind==="march")continue;u.copy(k.pos).project(e);let it=(u.x*.5+.5)*Zt.w,G=(-u.y*.5+.5)*Zt.h,rt=Math.hypot(it-F,G-(z-10));rt<$&&($=rt,B=k)}try{if(B&&$<50)B.kind==="pl"?i.tapPl(B.pid,B.pn):B.kind==="clan"?i.tapClan(B.ci):i.tapEnt(B.gid),B.kind!=="clan"&&B.kind!=="pl"&&n.flyTo(B.ex,B.ey+20,n.dist,{dur:.7});else{let k=a(F,z);i.tapGround(k?k.x:1e7,k?k.z:1e7)}}catch(k){console.error("w3d tap",k)}setTimeout(I,60)}return I(),setInterval(I,1e3),{onTap:q,update(){W(),C()}}}var Dx=i=>new It(i);function Qi(i){let t=[],e=[],n=[],s=new D,r=new Ft;for(let[o,l,c]of i){let h=o.index?o.toNonIndexed():o;h.computeVertexNormals();let u=h.attributes.position.array,d=h.attributes.normal.array,f=Dx(l);r.getNormalMatrix(c);for(let p=0;p<u.length;p+=3)s.set(u[p],u[p+1],u[p+2]).applyMatrix4(c),t.push(s.x,s.y,s.z),s.set(d[p],d[p+1],d[p+2]).applyMatrix3(r).normalize(),e.push(s.x,s.y,s.z),n.push(f.r,f.g,f.b)}let a=new ee;return a.setAttribute("position",new Pt(t,3)),a.setAttribute("normal",new Pt(e,3)),a.setAttribute("color",new Pt(n,3)),a}var oe=(i=0,t=0,e=0,n=1,s=1,r=1,a=0,o=0,l=0)=>new zt().compose(new D(i,t,e),new ye().setFromEuler(new Re(a,o,l)),new D(n,s,r)),Ux=i=>(i.computeBoundingSphere(),i);function Fx(i,t){let e=new We({vertexColors:!0});return e.onBeforeCompile=n=>{n.uniforms.uTime=de.uTime,n.vertexShader=n.vertexShader.replace("#include <common>",`#include <common>
uniform float uTime;`).replace("#include <begin_vertex>",`#include <begin_vertex>
>>>>>>> Stashed changes
#ifdef USE_INSTANCING
 vSz = instanceMatrix[3].z;
 float ph = instanceMatrix[3].x*0.07 + instanceMatrix[3].z*0.05;
 float k = max(position.y, 0.0); k *= k * ${i.toFixed(4)};
 transformed.x += sin(uTime*1.7 + ph) * k; transformed.z += cos(uTime*1.3 + ph*1.3) * k*0.6;
#endif`)},e.customProgramCacheKey=()=>t+"s",e}function L_(){let i=c=>new ye(.22,.32,1,4,1,!0).translate(0,.5,0),t=ge([[i(),"#5b4330",rt(0,0,0,1,2.2,1)],[new we(1.9,4.2,6,1,!0).translate(0,2.1,0),"#2f5a34",rt(0,1.6)],[new we(1.25,3.6,6,1,!0).translate(0,1.8,0),"#3a6b3e",rt(0,4)]]),e=ge([[i(),"#6a4e34",rt(0,0,0,1.1,2.6,1.1)],[new Nn(1.9,0),"#4f7d37",rt(0,4,0,1.15,1,1.15)],[new Yn(1.3,0),"#5c8a3d",rt(.9,4.8,.4)]]),n=[[new ye(.2,.3,1,5).translate(0,.5,0),"#7a5c3a",rt(0,0,0,1,7,1,0,0,.12)]];for(let c=0;c<5;c++)n.push([new we(.45,3.8,3).translate(0,1.9,0),c%2?"#3f7a2c":"#4c8a34",rt(.84,6.9,0,1,1,.5,0,c*1.26,-1.25)]);let s=ge(n),r=ge([[new Nn(1,0),"#ffffff",rt(0,.7,0,1.3,.85,1.2)],[new Nn(.8,0),"#e8eee0",rt(.9,.55,.3,1,.8,1)],[new Nn(.7,0),"#f4f8ee",rt(-.6,.5,.7,1,.8,1)]]),a=[];for(let c=0;c<6;c++){let l=new $t;l.setAttribute("position",new Mt([-.09,0,0,.09,0,0,0,1,.12],3)),a.push([l,c%2?"#ffffff":"#dfe8cf",rt(Math.cos(c*2.1)*.25,0,Math.sin(c*2.1)*.25,1,.7+c%3*.25,1,(c%3-1)*.35,c*1.05,(c%2-.5)*.5)])}let o=ge(a);{let c=o.attributes.normal.array;for(let l=0;l<c.length;l+=3)c[l]*=.3,c[l+1]=1,c[l+2]*=.3}for(let c of[t,e,s,r,o])P_(c);return{con:t,dec:e,palm:s,bush:r,tuft:o}}var eh=class{constructor(t,e){let n=L_();this.T=360,this.cache=new Map,this.key="",this.caps=[12e3,12e3,6e3,12e3,16e3],this.meshes=["con","dec","palm","bush","tuft"].map((s,r)=>{let a=this.caps[r],o=I_([.003,.003,.0016,.004,.05][r],"tree"+r);r===4&&(o.side=ze);let c=new nn(n[s],o,a);return c.count=0,c.castShadow=r<4,c.receiveShadow=!0,c.frustumCulled=!1,c.instanceColor=new un(new Float32Array(a*3),3),t.add(c),c}),this.avoid=e.list.map(s=>[s.c.x,s.c.y,(["steppe","home","forest","khitan","alamut","tibet"].includes(s.c.style)?70:145)*s.sc])}tile(t,e){let n=t+"_"+e;if(this.cache.has(n))return this.cache.get(n);let s=an(t*7919+e*104729+3),r=this.T,a=6.2,o=[[],[],[],[],[]],c=this.avoid.filter(([h,d,f])=>h>t*r-f&&h<(t+1)*r+f&&d>e*r-f&&d<(e+1)*r+f);for(let h=0;h<r;h+=a)for(let d=0;d<r;d+=a){let f=t*r+h+s()*a,u=e*r+d+s()*a;if(f<z.X0||f>z.X1||u<z.Y0||u>z.Y1)continue;let p=oc(f,u),v=p[0]+p[1]+p[2],g=.55+.45*Math.sin(f*.021+Math.sin(u*.017)*2)*Math.sin(u*.019+f*.004);if(s()>v*1.15*g){let w=Qs(f,u),S=w[1]-w[0],x=w[0]-w[1],y=S>.04?.09:x>.06?.012:.05,b=S>.04?.5:x>.06?.03:.3,T=s();if(T>y+b)continue;let R=Ft(f,u);if(R<1.4||!Ai(f,u)||!En(f,u)||c.some(([I,B,q])=>(f-I)**2+(u-B)**2<q*q))continue;let L=T<y?3:4,F=L===4?2+Math.floor(s()*3):1;for(let I=0;I<F;I++)o[L].push(f+(s()-.5)*5,R-.1,u+(s()-.5)*5,L===3?.9+s()*1:1.7+s()*1.4,s()*6.28,s());continue}let m=Ft(f,u);if(m<1.2||m>215||u<-1150&&s()<Math.min((-1150-u)/300,1)*.8||Math.abs(Ft(f+5,u)-m)>3.6||Math.abs(Ft(f,u+5)-m)>3.6||!Ai(f,u)||!En(f,u)||c.some(([w,S,x])=>(f-w)**2+(u-S)**2<x*x))continue;let _=s()*v,E=0;_>p[0]&&(E=_>p[0]+p[1]?2:1);let M=(E===2?1:.85)+s()*.6;o[E].push(f,m-.2,u,M,s()*6.28,s())}let l=o.map(h=>new Float32Array(h));return this.cache.set(n,l),this.cache.size>260&&this.cache.delete(this.cache.keys().next().value),l}update(t){let e=t.dist<1250;if(this.meshes.forEach((m,_)=>{m.visible=e&&(_<3||t.dist<(_===4?420:800)),m.castShadow=_<4&&t.dist<760}),!e)return;let n=this.T,s=Math.min(t.dist*.95+260,1400),r=t.t.x,a=t.t.z,o=Math.round(r/(n/2))+","+Math.round(a/(n/2))+","+Math.round(s/250);if(o===this.key)return;this.key=o;let c=[];for(let m=Math.floor((r-s)/n);m<=Math.floor((r+s)/n);m++)for(let _=Math.floor((a-s)/n);_<=Math.floor((a+s)/n);_++){let E=Math.hypot((m+.5)*n-r,(_+.5)*n-a);E<s+n*.7&&c.push([E,m,_])}c.sort((m,_)=>m[0]-_[0]);let l=new Vt,h=new me,d=new k,f=new k,u=new k(0,1,0),p=new Lt,v=[0,0,0,0,0],g=[["#2b4f2f","#3d6b3c","#2f5e3e","#24452a"],["#4c7a34","#6f8f3a","#8f9a3c","#a98a3a","#5f8a40","#3f6e2e"],["#4c8a34","#5e9a3c"],["#4a6e2e","#5d7d34","#6b7a3a","#3f6430","#7a7440"],["#6f9440","#87a24a","#9aa451","#7d9a3e","#a8a058"]];for(let[m,_,E]of c){let M=this.tile(_,E),w=m<450?1:m<800?2:4;for(let S=0;S<5;S++){if(S===4&&m>330||S===3&&m>700)continue;let x=M[S],y=this.meshes[S];for(let b=0;b<x.length&&!(v[S]>=this.caps[S]);b+=6*w){h.setFromAxisAngle(u,x[b+4]);let T=x[b+3]*(w>1?1+(w-1)*.25:1);l.compose(f.set(x[b],x[b+1],x[b+2]),h,d.set(T,T*(.9+x[b+5]*.3),T)),y.setMatrixAt(v[S],l);let R=g[S];p.set(R[Math.floor(x[b+5]*R.length)%R.length]),p.multiplyScalar(1.6+x[b+5]*.5),y.instanceColor.setXYZ(v[S],p.r,p.g,p.b),v[S]++}}}this.meshes.forEach((m,_)=>{m.count=v[_],m.instanceMatrix.needsUpdate=!0,m.instanceColor.needsUpdate=!0})}};function D_(i,t){let e=an(5),n=new $t;n.setAttribute("position",new Mt([0,0,.9,0,0,-.7,1.6,0,-.2,0,0,.9,-1.6,0,-.2,0,0,-.7,0,0,.9,0,-.15,-.7,0,.12,-.1],3)),n.setAttribute("aTip",new Mt([0,0,1,0,1,0,0,0,0],1));let s=new rs;s.attributes.position=n.attributes.position,s.setAttribute("aTip",n.attributes.aTip);let r=[],a=[],o=[];t.list.forEach((h,d)=>{d%2===0&&o.push([h.c.x+(e()-.5)*200,h.c.y+(e()-.5)*200])});for(let h of z.lakes.slice(0,20));for(let h=0;h<40;h++){let d=z.X0+e()*(z.X1-z.X0),f=z.Y0+e()*(z.Y1-z.Y0);Ai(d,f)&&o.push([d,f])}for(let[h,d]of o){let f=Math.max(Ft(h,d),0)+45+e()*50,u=e()<.25,p=u?1+Math.floor(e()*2):8+Math.floor(e()*10),v=u?60+e()*50:40+e()*60,g=(u?.12:.3)*(e()<.5?1:-1),m=e()*6.28;for(let _=0;_<p;_++)r.push(h,f+(e()-.5)*10,d),a.push(v+(e()-.5)*14,g,m+(u?_*3:(e()-.5)*.35),u?3.2:1.1+e()*.3)}s.setAttribute("aC",new un(new Float32Array(r),3)),s.setAttribute("aP",new un(new Float32Array(a),4)),s.instanceCount=r.length/3;let c=new Re({side:ze,fog:!0,uniforms:ci.merge([xt.fog,{}]),vertexShader:`#include <common>
#include <fog_pars_vertex>
attribute vec3 aC; attribute vec4 aP; attribute float aTip; uniform float uTime;
void main(){
  float a = aP.z + uTime*aP.y; float big = step(2.0, aP.w);
  vec3 c = aC + vec3(cos(a)*aP.x, sin(uTime*0.7 + aP.z*3.0)*4.0, sin(a)*aP.x);
  vec3 fw = normalize(vec3(-sin(a), 0.0, cos(a)) * sign(aP.y));
  vec3 rt = normalize(cross(fw, vec3(0,1,0)));
  vec3 p = position * aP.w;
  float fl = sin(uTime*(big > 0.5 ? 2.0 : 11.0) + aP.z*13.0) * (big > 0.5 ? 0.25 : 1.0);
  p.y += aTip * fl * 1.1 * aP.w;
  vec3 w = c + rt*p.x + vec3(0,1,0)*p.y + fw*p.z + vec3(0, -0.25*abs(p.x)*big, 0);
  vec4 mvPosition = viewMatrix * vec4(w,1.0); gl_Position = projectionMatrix * mvPosition;
  #include <fog_vertex>
}`,fragmentShader:`#include <common>
#include <fog_pars_fragment>
uniform float uNight;
void main(){ gl_FragColor = vec4(mix(vec3(0.13,0.11,0.1), vec3(0.02), uNight), 1.0);
#include <fog_fragment>
}`});c.uniforms.uTime=te.uTime,c.uniforms.uNight=te.uNight;let l=new le(s,c);return l.frustumCulled=!1,i.add(l),l}var N_={value:500};function xs(i,t,e){let n=new Re({transparent:!0,depthWrite:!1,blending:e,fog:!0,uniforms:ci.merge([xt.fog,{uScale:{value:500}}]),vertexShader:`#include <common>
#include <fog_pars_vertex>
attribute vec4 aD; uniform float uTime, uScale, uNight; varying float vA; varying float vT;
void main(){ ${t}
  vec4 mvPosition = viewMatrix * vec4(w,1.0); gl_Position = projectionMatrix * mvPosition;
  gl_PointSize = clamp(size * uScale / -mvPosition.z, 0.0, 120.0);
  #include <fog_vertex>
}`,fragmentShader:`#include <common>
#include <fog_pars_fragment>
uniform float uNight; varying float vA; varying float vT;
void main(){ vec2 q = gl_PointCoord*2.0-1.0; float d = dot(q,q); if (d > 1.0) discard; ${i}
#include <fog_fragment>
}`});return n.uniforms.uTime=te.uTime,n.uniforms.uNight=te.uNight,n.uniforms.uScale=N_,n}function U_(i,t){let e=[],n=[],s=an(9),r=6;for(let l of t)for(let h=0;h<r;h++)e.push(l.x,l.y,l.z),n.push(h/r,.8+s()*.4,s()*6.28,s());let a=new $t;a.setAttribute("position",new Mt(e,3)),a.setAttribute("aD",new Mt(n,4));let o=xs("float a = (1.0 - d) * vA; gl_FragColor = vec4(mix(vec3(0.78,0.77,0.75), vec3(0.25,0.26,0.3), uNight*0.8), a*0.42);",`float t = fract(aD.x + uTime*0.06*aD.y); vT = t;
  vec3 w = position + vec3(t*t*16.0 + sin(t*6.0+aD.z)*1.5, t*22.0, t*t*6.0 + cos(t*5.0+aD.z)*1.5);
  float size = 2.0 + t*9.0; vA = smoothstep(0.0, 0.12, t) * (1.0 - t);`,Un),c=new Xn(a,o);return c.frustumCulled=!1,c.renderOrder=8,i.add(c),c}function F_(i,t){let e=[],n=[],s=an(4);for(let c of t)e.push(c.x,c.y,c.z),n.push(s(),.7+s()*.6,s()*6.28,0);let r=new $t;r.setAttribute("position",new Mt(e,3)),r.setAttribute("aD",new Mt(n,4));let a=xs("float a = exp(-d*4.0) * vA; gl_FragColor = vec4(vec3(1.0,0.7,0.35)*a*1.6, a);","vec3 w = position; float size = 7.0*aD.y; vA = uNight * (0.75 + 0.25*sin(uTime*(3.0+aD.x*4.0) + aD.z));",cs),o=new Xn(r,a);return o.frustumCulled=!1,o.renderOrder=9,i.add(o),o}function O_(i,t){let e=ge([[new Et(2.6,1.1,.9),"#ffffff",rt(0,1.75)],[new Et(.5,1.2,.45),"#ffffff",rt(1.45,2.4,0,1,1,1,0,0,-.55)],[new Et(.9,.45,.42),"#ffffff",rt(2,2.8,0,1,1,1,0,0,-.3)],...[[-1,-.3],[-1,.3],[1,-.3],[1,.3]].map(([c,l])=>[new Et(.25,1.3,.25),"#ffffff",rt(c,.65,l)]),[new Et(.2,1,.2),"#202020",rt(-1.45,1.6,0,1,1,1,0,0,.35)]]),n=ge([[new Yn(.8,0),"#ffffff",rt(0,1,0,1.3,.85,.9)],[new Et(.5,.45,.4),"#3a3028",rt(1,1.15)],...[[-.5,-.3],[-.5,.3],[.5,-.3],[.5,.3]].map(([c,l])=>[new Et(.16,.6,.16),"#3a3028",rt(c,.3,l)])]),s=an(21),r=[],a=[];for(let c of t.list){let l=c.c.style;if(!["steppe","home","khitan","oasis","tibet","forest","rus","nordic","islam"].includes(l))continue;let h=l==="steppe"||l==="home"||l==="khitan",d=h?3:1;for(let f=0;f<d;f++){let u=s()*6.28,p=(l==="home"?105:62)+s()*45,v=c.c.x+Math.cos(u)*p,g=c.c.y+Math.sin(u)*p;if(!Ai(v,g)||!En(v,g))continue;let m=s()<.45,_=(h?10:5)+Math.floor(s()*10);for(let E=0;E<_;E++){let M=v+(s()-.5)*30,w=g+(s()-.5)*30;!Ai(M,w)||!En(M,w)||(m?a:r).push([M,Ft(M,w),w,s()*6.28,s()])}}}let o=(c,l,h,d)=>{let f=new Be({vertexColors:!0});f.onBeforeCompile=_=>{_.uniforms.uTime=te.uTime,_.vertexShader=_.vertexShader.replace("#include <common>",`#include <common>
uniform float uTime;`).replace("#include <begin_vertex>",`#include <begin_vertex>
float ph = instanceMatrix[3].x*0.31 + instanceMatrix[3].z*0.17;
transformed.y -= max(position.x - 0.6, 0.0) * (0.5 + 0.5*sin(uTime*0.9 + ph)) * 0.9;`)},f.customProgramCacheKey=()=>"herd";let u=new nn(c,f,Math.max(l.length,1));u.count=l.length;let p=new Vt,v=new me,g=new k(0,1,0),m=new Lt;return l.forEach(([_,E,M,w,S],x)=>{v.setFromAxisAngle(g,w),p.compose(new k(_,E-.1,M),v,new k(d,d,d)),u.setMatrixAt(x,p),m.set(h[Math.floor(S*h.length)]),u.setColorAt(x,m)}),u.castShadow=!0,u.receiveShadow=!0,u.frustumCulled=!1,i.add(u),u};return[o(e,r,["#6b4426","#3a2a1c","#8a5a30","#d8d0c0","#2a2220","#a0703c"],.95),o(n,a,["#f1ece0","#e8e0cc","#f6f2e8","#3a3028"],.95)]}var yc=class{constructor(t){this.p=[];for(let s=0;s<t.length;s+=2)this.p.push([t[s],t[s+1]]);let e=this.p[0],n=this.p[this.p.length-1];this.loop=Math.hypot(e[0]-n[0],e[1]-n[1])<700,this.loop&&this.p.push([e[0],e[1]]),this.c=[0];for(let s=1;s<this.p.length;s++)this.c.push(this.c[s-1]+Math.hypot(this.p[s][0]-this.p[s-1][0],this.p[s][1]-this.p[s-1][1]));this.L=this.c[this.c.length-1]}at(t){let e=this.loop?(t%this.L+this.L)%this.L:(t%(2*this.L)+2*this.L)%(2*this.L),n=!1;!this.loop&&e>this.L&&(e=2*this.L-e,n=!0);let s=1;for(;s<this.c.length-1&&this.c[s]<e;)s++;let r=this.p[s-1],a=this.p[s],o=(e-this.c[s-1])/Math.max(this.c[s]-this.c[s-1],1e-6),c=r[0]+(a[0]-r[0])*o,l=r[1]+(a[1]-r[1])*o,h=a[0]-r[0],d=a[1]-r[1];return n&&(h=-h,d=-d),[c,l,Math.atan2(-d,h)]}};function B_(i){let t=ge([[new Et(9,1.6,3),"#5a3c22",rt(0,.4)],[new we(1.5,3.2,4),"#5a3c22",rt(5.6,.4,0,1,1,1,0,Math.PI/4,-Math.PI/2)],[new Et(2.4,1.4,2.8),"#6e4a2a",rt(-3.6,1.6)],[new ye(.16,.2,9,5),"#3e2a18",rt(.6,5.2)],[new Et(.15,5.4,5.2),"#efe6d0",rt(.9,5.8,0,1,1,1,0,.25,0)],[new Et(.15,.9,1.4),"#b03a2e",rt(.6,10,.7)]]),e=(z.sea||[]).map(h=>new yc(h)),n=[];e.forEach((h,d)=>{let f=Math.max(1,Math.round(h.L/2200));for(let u=0;u<f;u++)n.push([h,h.L*u/f+d*371,14+d%3*3])});let s=new nn(t,new Be({vertexColors:!0}),Math.max(n.length,1));s.castShadow=!0,s.frustumCulled=!1,i.add(s);let r=new Vt,a=new me,o=new Pe,c=new k,l=new k(1.4,1.4,1.4);return{im:s,update(h){n.forEach(([d,f,u],p)=>{let[v,g,m]=d.at(f+h*u);o.set(Math.sin(h*1.3+p)*.05,m,Math.sin(h*.9+p*2)*.03),a.setFromEuler(o),r.compose(c.set(v,Math.sin(h*1.6+p)*.25,g),a,l),s.setMatrixAt(p,r)}),s.instanceMatrix.needsUpdate=!0}}}function z_(i){let t=ge([[new Et(2.6,1.2,1),"#c9a36a",rt(0,2.3)],[new Nn(.6,0),"#b8925a",rt(-.4,3,0,1,.9,.9)],[new Nn(.55,0),"#b8925a",rt(.6,3,0,1,.9,.9)],[new Et(.4,1.6,.4),"#c9a36a",rt(1.5,3,0,1,1,1,0,0,-.5)],[new Et(.9,.4,.4),"#c9a36a",rt(2.1,3.7)],...[[-1,-.3],[-1,.3],[1,-.3],[1,.3]].map(([h,d])=>[new Et(.25,1.8,.25),"#b8925a",rt(h,.9,d)]),[new Et(1,.7,1.5),"#8a3a2a",rt(-.4,3.3)]]),e=(z.caravan||[]).map(h=>new yc(h)),n=[];e.forEach((h,d)=>{for(let f=0;f<3;f++)for(let u=0;u<7;u++)n.push([h,h.L*f/3+d*900-u*5.5])});let s=new nn(t,new Be({vertexColors:!0}),Math.max(n.length,1));s.castShadow=!0,s.frustumCulled=!1,i.add(s);let r=new Vt,a=new me,o=new Pe,c=new k,l=new k(1.1,1.1,1.1);return{im:s,update(h){n.forEach(([d,f],u)=>{let[p,v,g]=d.at(f+h*5);o.set(0,g,Math.sin(h*3+u)*.03),a.setFromEuler(o),r.compose(c.set(p,Math.max(Ft(p,v),.4)+Math.abs(Math.sin(h*3+u))*.15,v),a,l),s.setMatrixAt(u,r)}),s.instanceMatrix.needsUpdate=!0}}}function H_(i,t){let e=(p,v,g,m,_,E,M)=>[new we(v,p,5).translate(0,p/2,0),M,rt(g,0,m,1,1,1,_,0,E)],n=ge([e(6.5,1.3,0,0,.05,-.08,"#bfe6ff"),e(4.2,1,1.4,.6,.35,-.3,"#8fd0ff"),e(3.6,.9,-1.2,.8,-.3,.25,"#d8f2ff"),e(2.8,.8,.3,-1.3,.3,.35,"#7cc4f4"),[new qn(1.6,0),"#e8f4fa",rt(0,.4,0,1.4,.5,1.2)]]),s=an(77),r=[],a=t.list.map(p=>[p.c.x,p.c.y,150*p.sc]);for(let p=0;p<26e3&&r.length<2600;p++){let v=z.X0+s()*(z.X1-z.X0),g=z.Y0+s()*900,m=(g-z.Y0)/900;if(s()<m*m*1.4-.25||!En(v,g)||Ft(v,g)<1.4||a.some(([E,M,w])=>(v-E)**2+(g-M)**2<w*w))continue;let _=1+Math.floor(s()*3);for(let E=0;E<_;E++){let M=v+(s()-.5)*18,w=g+(s()-.5)*18;En(M,w)&&r.push([M,Ft(M,w)-.3,w,1.2+s()*1.3,s()*6.28])}}let o=new Be({vertexColors:!0,emissive:new Lt(1455176)}),c=new nn(n,o,Math.max(r.length,1));c.count=r.length;let l=new Vt,h=new me,d=new k(0,1,0),f=new k,u=new k;return r.forEach(([p,v,g,m,_],E)=>{h.setFromAxisAngle(d,_),l.compose(f.set(p,v,g),h,u.set(m,m*(.8+E%5*.12),m)),c.setMatrixAt(E,l)}),c.castShadow=!0,c.receiveShadow=!0,i.add(c),c.computeBoundingSphere(),c}function kd(i,t){let e=new eh(i,t),n=D_(i,t),s=U_(i,t.smoke),r=F_(i,t.lights),a=O_(i,t),o=B_(i),c=z_(i),l=H_(i,t),h=0;return{trees:e,update(d,f,u){h+=d;let p=u.dist;e.update(u);let v=document.querySelector("canvas"),g=(v?v.height:innerHeight)/(2*Math.tan(he.degToRad(f.fov)/2));s.material.uniforms.uScale.value=g,r.material.uniforms.uScale.value=g,s.visible=p<1500,l.visible=p<1600,n.visible=p<1400,a.forEach(_=>_.visible=p<900),r.visible=te.uNight.value>.05;let m=p<4500;o.im.visible=m,c.im.visible=p<2500,m&&o.update(h),p<2500&&c.update(h)}}}var pn=Math.PI*2,Ye={},bn=(i={})=>new Be({vertexColors:!0,...i}),nh=null,sh=null;function rh(){if(nh)return;let i=z.HW,t=z.HH,e=i*t,n=z.H,s=r=>{let a=new Uint8Array(e).fill(255),o=new Int32Array(e),c=0,l=0;for(let h=0;h<e;h++)r(n[h])&&(a[h]=0,o[l++]=h);for(;c<l;){let h=o[c++],d=h%i,f=h/i|0,u=a[h]+1;if(!(u>60))for(let p=-1;p<=1;p++)for(let v=-1;v<=1;v++){let g=d+v,m=f+p;if(g<0||m<0||g>=i||m>=t)continue;let _=m*i+g;a[_]>u&&(a[_]=u,o[l++]=_)}}return a};nh=s(r=>r>=.3),sh=s(r=>r<.3)}var Wd=(i,t)=>{let e=Math.round((i-z.X0)/z.cell),n=Math.round((t-z.Y0)/z.cellZ);return e<0||n<0||e>=z.HW||n>=z.HH?-1:n*z.HW+e},Mc=(i,t)=>{let e=Wd(i,t);return e<0?0:nh[e]},k_=(i,t)=>{let e=Wd(i,t);return e<0?0:sh[e]},Zi=i=>[z.X0+150+i()*(z.X1-z.X0-300),z.Y0+150+i()*(z.Y1-z.Y0-300)];function Xd(i,t){let e=Math.ceil(z.HW/i),n=Math.ceil(z.HH/i),s=e*n,r=new Uint8Array(s),a=new Float32Array(s);for(let l=0;l<n;l++)for(let h=0;h<e;h++){let d=Math.min(l*i,z.HH-1)*z.HW+Math.min(h*i,z.HW-1),f=l*e+h;r[f]=z.H[d]>=.6?1:0;let u=sh[d];a[f]=r[f]?1+(u<2?5:u<4?1.2:0):5}let o=z.cell*i,c=z.cellZ*i;for(let[l,h,d]of t||[]){let f=Math.round((l-z.X0)/o),u=Math.round((h-z.Y0)/c),p=Math.ceil(d/o);for(let v=u-p;v<=u+p;v++)for(let g=f-p;g<=f+p;g++)g>=0&&v>=0&&g<e&&v<n&&Math.hypot(g-f,v-u)<=d/o&&(a[v*e+g]+=4)}return{f:i,gw:e,gh:n,n:s,land:r,cost:a,cs:o,csz:c,g:new Float32Array(s),from:new Int32Array(s),seen:new Uint32Array(s),stamp:0,heap:new Int32Array(s*8),hf:new Float32Array(s*8)}}function qd(i,t,e,n,s,r){let{gw:a,gh:o,land:c,cost:l,cs:h,csz:d,g:f,from:u,seen:p}=i,v=(D,O)=>[he.clamp(Math.round((D-z.X0)/h),0,a-1),he.clamp(Math.round((O-z.Y0)/d),0,o-1)],g=(D,O)=>{if(c[O*a+D])return O*a+D;for(let U=1;U<6;U++)for(let $=-U;$<=U;$++)for(let H=-U;H<=U;H++){let P=D+H,V=O+$;if(P>=0&&V>=0&&P<a&&V<o&&c[V*a+P])return V*a+P}return O*a+D},[m,_]=v(t,e),[E,M]=v(n,s),w=g(m,_),S=g(E,M),x=S%a,y=S/a|0,b=++i.stamp,T=i.heap,R=i.hf,L=0,F=(D,O)=>{let U=L++;for(;U>0;){let $=U-1>>1;if(R[$]<=O)break;T[U]=T[$],R[U]=R[$],U=$}T[U]=D,R[U]=O},I=()=>{let D=T[0],O=T[--L],U=R[L],$=0;for(;;){let H=2*$+1;if(H>=L||(H+1<L&&R[H+1]<R[H]&&H++,R[H]>=U))break;T[$]=T[H],R[$]=R[H],$=H}return T[$]=O,R[$]=U,D},B=D=>Math.hypot(D%a-x,(D/a|0)-y);p[w]=b,f[w]=0,u[w]=-1,F(w,B(w));let q=!1,X=0;for(;L>0&&X++<i.n*3;){let D=I();if(D===S){q=!0;break}let O=D%a,U=D/a|0;for(let $=-1;$<=1;$++)for(let H=-1;H<=1;H++){if(!H&&!$)continue;let P=O+H,V=U+$;if(P<0||V<0||P>=a||V>=o)continue;let Q=V*a+P;if(!c[Q]&&!r)continue;let lt=f[D]+(H&&$?1.414:1)*(l[Q]+l[D])*.5;(p[Q]!==b||lt<f[Q]-1e-4)&&(p[Q]=b,f[Q]=lt,u[Q]=D,F(Q,lt+B(Q)))}}if(!q)return null;let Z=[];for(let D=S;D>=0;D=u[D])Z.push([z.X0+D%a*h,z.Y0+(D/a|0)*d]);return Z.reverse(),Z[0]=[t,e],Z[Z.length-1]=[n,s],Z}function Yd(i,t=2){let e=i;for(let n=0;n<t;n++){let s=[e[0]];for(let r=0;r<e.length-1;r++){let a=e[r],o=e[r+1];s.push([a[0]*.75+o[0]*.25,a[1]*.75+o[1]*.25],[a[0]*.25+o[0]*.75,a[1]*.25+o[1]*.75])}s.push(e[e.length-1]),e=s}return e}function Zd(i,t){let e=[i[0]],n=0;for(let r=1;r<i.length;r++){let a=i[r-1],o=i[r],c=Math.hypot(o[0]-a[0],o[1]-a[1]),l=t-n;for(;l<=c;){let h=l/c;e.push([a[0]+(o[0]-a[0])*h,a[1]+(o[1]-a[1])*h]),l+=t}n=c-(l-t)}let s=i[i.length-1];return Math.hypot(e[e.length-1][0]-s[0],e[e.length-1][1]-s[1])>t*.3&&e.push(s),e}var G_=i=>{let t=0;for(let e=1;e<i.length;e++)t+=Math.hypot(i[e][0]-i[e-1][0],i[e][1]-i[e-1][1]);return t};function $d(i,t,e){let n=i[0],s=i[i.length-1];return i.filter(r=>Math.hypot(r[0]-n[0],r[1]-n[1])>t&&Math.hypot(r[0]-s[0],r[1]-s[1])>e)}var na=class{constructor(t){this.p=t,this.c=[0];for(let e=1;e<t.length;e++)this.c.push(this.c[e-1]+Math.hypot(t[e][0]-t[e-1][0],t[e][1]-t[e-1][1]));this.L=this.c[this.c.length-1]}at(t){t=he.clamp(t,0,this.L);let e=1,n=this.c.length-1;for(;e<n;){let o=e+n>>1;this.c[o]<t?e=o+1:n=o}let s=this.p[e-1],r=this.p[e],a=(t-this.c[e-1])/Math.max(this.c[e]-this.c[e-1],1e-6);return[s[0]+(r[0]-s[0])*a,s[1]+(r[1]-s[1])*a,Math.atan2(-(r[1]-s[1]),r[0]-s[0])]}},ea=(i="#6b4426",t="#2a1c12")=>[[new Et(2.6,1.1,.9),i,rt(0,1.75)],[new Et(.5,1.2,.45),i,rt(1.45,2.4,0,1,1,1,0,0,-.55)],[new Et(.9,.45,.42),i,rt(2,2.8,0,1,1,1,0,0,-.3)],...[[-1,-.3],[-1,.3],[1,-.3],[1,.3]].map(([e,n])=>[new Et(.25,1.3,.25),i,rt(e,.65,n)]),[new Et(.2,1,.2),t,rt(-1.45,1.6,0,1,1,1,0,0,.35)]],ih=(i="#2c5aa0",t="#8a1f1f")=>[[new Et(.75,1.3,.7),i,rt(0,2.95)],[new Et(.3,.9,.95),i,rt(0,2.2)],[new Nn(.33,0),"#d9a77c",rt(.05,3.85)],[new we(.42,.55,6),t,rt(.05,4.2)]];function V_(i="#efe6d0"){return ge([[new Et(9,1.6,3),"#5a3c22",rt(0,.4)],[new we(1.5,3.2,4),"#5a3c22",rt(5.6,.4,0,1,1,1,0,Math.PI/4,-Math.PI/2)],[new ye(.16,.2,9,5),"#3e2a18",rt(.6,5.2)],[new Et(.15,5.4,5.2),i,rt(.9,5.8,0,1,1,1,0,.25,0)]])}function Qn(i,t,e,n,s=!0){let r=new nn(i,t,Math.max(e,1));return r.count=e,r.frustumCulled=!1,r.castShadow=s,r.receiveShadow=s,n.add(r),r}var sr=new Vt,Sc=new me,Gd=new Pe(0,0,0,"YXZ"),Jd=new k,Kd=new k,Ci=(i,t,e,n,s,r,a,o=0,c=0)=>{Gd.set(c,r,o,"YZX"),Sc.setFromEuler(Gd),sr.compose(Jd.set(e,n,s),Sc,Kd.set(a,a,a)),i.setMatrixAt(t,sr)},ir=(i,t)=>{sr.makeScale(0,0,0),i.setMatrixAt(t,sr)};function Vd(i,t,e){let n=new $t;e==="fish"?(n.setAttribute("position",new Mt([.9,0,0,-.5,0,.32,-.5,0,-.32,-.45,0,0,-1.1,0,.35,-1.1,0,-.35],3)),n.setAttribute("aTip",new Mt([0,0,0,0,1,1],1))):(n.setAttribute("position",new Mt([0,0,.9,0,0,-.7,1.6,0,-.2,0,0,.9,-1.6,0,-.2,0,0,-.7,0,0,.9,0,-.15,-.7,0,.12,-.1],3)),n.setAttribute("aTip",new Mt([0,0,1,0,1,0,0,0,0],1)));let s=new rs;s.attributes.position=n.attributes.position,s.setAttribute("aTip",n.attributes.aTip);let r=[],a=[];for(let[h,d,f,u,p,v,g]of t)r.push(h,d,f),a.push(u,p,v,g);s.setAttribute("aC",new un(new Float32Array(r),3)),s.setAttribute("aP",new un(new Float32Array(a),4)),s.instanceCount=t.length;let o=e==="fish",c=new Re({side:ze,fog:!0,uniforms:ci.merge([xt.fog,{}]),vertexShader:`#include <common>
#include <fog_pars_vertex>
attribute vec3 aC; attribute vec4 aP; attribute float aTip; uniform float uTime;
void main(){
  float a = aP.z + uTime*aP.y;
  float rr = aP.x * (${o?"0.65 + 0.35*sin(uTime*0.6 + aP.z*5.0)":"1.0"});
  vec3 c = aC + vec3(cos(a)*rr, ${o?"0.0":"sin(uTime*0.8 + aP.z*3.0)*2.5"}, sin(a)*rr);
  vec3 fw = normalize(vec3(-sin(a), 0.0, cos(a)) * sign(aP.y));
  vec3 rt = normalize(cross(fw, vec3(0,1,0)));
  vec3 p = position * aP.w;
  ${o?"p.z += aTip * sin(uTime*9.0 + aP.z*7.0) * 0.25 * aP.w; vec3 w = c + fw*p.x - rt*p.z;":"p.y += aTip * sin(uTime*7.0 + aP.z*13.0) * 1.0 * aP.w; vec3 w = c + rt*p.x + vec3(0,1,0)*p.y + fw*p.z;"}
  vec4 mvPosition = viewMatrix * vec4(w,1.0); gl_Position = projectionMatrix * mvPosition;
  #include <fog_vertex>
}`,fragmentShader:`#include <common>
#include <fog_pars_fragment>
uniform float uNight;
void main(){ gl_FragColor = vec4(mix(${o?"vec3(0.16,0.24,0.28)":"vec3(0.96,0.96,0.94)"}, vec3(0.12,0.14,0.18), uNight*0.7), 1.0);
#include <fog_fragment>
}`});c.uniforms.uTime=te.uTime,c.uniforms.uNight=te.uNight;let l=new le(s,c);return l.frustumCulled=!1,i.add(l),l}function W_(i){rh();let t=an(303),e=(g,m,_,E)=>{for(let M=0;M<10;M++){let w=M/10*pn;if(Ft(g+Math.cos(w)*_,m+Math.sin(w)*_)>E)return!1}return Ft(g,m)<E},n=[];for(let g=0;g<3e4&&n.length<44;g++){let[m,_]=Zi(t);Mc(m,_)<16||Ft(m,_)>-15||!e(m,_,110,-10)||n.some(E=>Math.hypot(E.x-m,E.z-_)<650)||n.push({x:m,z:_,R:50+t()*40,a0:t()*pn,w:(t()<.5?1:-1)*(.05+t()*.03),off:t(),per:18+t()*6,sc:2.2+t()*.6})}let s=ge([[new yn(1,10,7),"#34465a",rt(0,0,0,6.5,1.9,2.3)],[new yn(1,10,7),"#a9b4bc",rt(.6,-.7,0,5.4,1.1,1.8)],[new we(1.5,5,6),"#34465a",rt(-7.6,.1,0,1,1,.7,0,0,Math.PI/2)],[new Et(1.4,.25,6.4),"#2b3a4c",rt(-10.2,.2)],[new we(.5,1.4,4),"#2b3a4c",rt(-2.5,1.9,0,1,1,.4,0,0,.5)],[new Et(2.2,.2,1),"#2b3a4c",rt(1.8,-.9,1.9,1,1,1,.5,.3,0)],[new Et(2.2,.2,1),"#2b3a4c",rt(1.8,-.9,-1.9,1,1,1,-.5,-.3,0)]]);Ye.whales=n.slice(0,4).map(g=>[Math.round(g.x),Math.round(g.z)]),Ye.nw=n.length;let r=Qn(s,bn(),n.length,i),a=Qn(new we(1.1,7,8,1,!0).rotateX(Math.PI).translate(0,3.5,0),new Gs({color:16054527,transparent:!0,opacity:.6,depthWrite:!1}),n.length,i,!1);a.renderOrder=4;let o=[];for(let g=0;g<4e4&&o.length<36;g++){let[m,_]=Zi(t),E=Mc(m,_);E<3||E>12||Ft(m,_)>-3||!e(m,_,46,-1.2)||o.some(M=>Math.hypot(M.x-m,M.z-_)<500)||o.push({x:m,z:_,R:34+t()*10,a0:t()*pn,w:(t()<.5?1:-1)*(.22+t()*.1),off:t(),n:4+Math.floor(t()*3)})}let c=[];o.forEach(g=>{for(let m=0;m<g.n;m++)c.push([g,m,(t()-.5)*7,t()])});let l=ge([[new yn(1,9,6),"#6f8393",rt(0,0,0,2.3,.62,.66)],[new yn(1,9,6),"#d3dde3",rt(.2,-.22,0,1.9,.42,.5)],[new we(.24,.9,5),"#6f8393",rt(2.55,-.05,0,1,1,1,0,0,-Math.PI/2)],[new we(.4,.9,4),"#5c6f7e",rt(-.2,.75,0,1,1,.3,0,0,.6)],[new Et(.5,.12,1.6),"#5c6f7e",rt(-2.4,.05)]]);Ye.pods=o.slice(0,4).map(g=>[Math.round(g.x),Math.round(g.z)]),Ye.np=o.length;let h=Qn(l,bn(),c.length,i),d=[];for(let g=0;g<4e4&&d.length<840;g++){let[m,_]=Zi(t),E=Ft(m,_),M=Mc(m,_);if(M<1||M>4||E>-1.2||E<-7||!e(m,_,14,-.8)||d.length&&d.some((x,y)=>y%12===0&&Math.hypot(x[0]-m,x[2]-_)<220))continue;let w=(t()<.5?1:-1)*(.5+t()*.3),S=t()*pn;for(let x=0;x<12;x++)d.push([m+(t()-.5)*5,-Math.min(.7,-E*.3),_+(t()-.5)*5,9+t()*6,w*(.9+t()*.2),S+(t()-.5)*.9,1.9+t()*.6])}Ye.fish=[0,12,24].filter(g=>d[g]).map(g=>[Math.round(d[g][0]),Math.round(d[g][2])]),Ye.nf=d.length/12;let f=Vd(i,d,"fish"),u=[];for(let g=0;g<3e4&&u.length<200;g++){let[m,_]=Zi(t),E=Mc(m,_);if(E<1||E>5||u.length&&u.some((y,b)=>b%4===0&&Math.hypot(y[0]-m,y[2]-_)<350))continue;let M=(t()<.5?1:-1)*(.35+t()*.15),w=t()*pn,S=16+t()*14,x=22+t()*20;for(let y=0;y<4;y++)u.push([m,S+(t()-.5)*5,_,x+(t()-.5)*8,M,w+y*.5+t()*.3,1.5+t()*.3])}let p=Vd(i,u,"bird"),v=(g,m,_)=>{let E=he.clamp((_-g)/(m-g),0,1);return E*E*(3-2*E)};return{update(g,m){let _=m<2600;r.visible=a.visible=h.visible=_,f.visible=m<1300,p.visible=m<1500,_&&(n.forEach((E,M)=>{let w=E.a0+g*E.w,S=E.x+Math.cos(w)*E.R,x=E.z+Math.sin(w)*E.R,y=Math.atan2(-Math.cos(w)*Math.sign(E.w),-Math.sin(w)*Math.sign(E.w)),b=((g/E.per+E.off)%1+1)%1,T=b<.6?0:b<.74?v(.6,.74,b):b<.9?1:1-v(.9,1,b),R=b>.6&&b<.74?-Math.sin(Math.PI*(b-.6)/.14)*.75:b>.9?Math.sin(Math.PI*(b-.9)/.1)*.25:0,L=-.45*E.sc-T*12+Math.sin(g*.8+M)*.2;Ci(r,M,S,L,x,y,E.sc,R),M===0&&(Ye.w0=[S,L,x,b]);let F=(b>.04&&b<.2?Math.sin(Math.PI*(b-.04)/.16):0)+(b>.3&&b<.44?Math.sin(Math.PI*(b-.3)/.14):0);if(F>.02){let I=S+Math.cos(y)*4.5*E.sc,B=x-Math.sin(y)*4.5*E.sc;Sc.identity(),sr.compose(Jd.set(I,.6,B),Sc,Kd.set((.6+F*.6)*E.sc*.8,F*1.4*E.sc,(.6+F*.6)*E.sc*.8)),a.setMatrixAt(M,sr)}else ir(a,M)}),r.instanceMatrix.needsUpdate=!0,a.instanceMatrix.needsUpdate=!0,c.forEach(([E,M,w,S],x)=>{let y=E.a0+g*E.w-M*.09,b=E.R+w,T=E.x+Math.cos(y)*b,R=E.z+Math.sin(y)*b,L=Math.atan2(-Math.cos(y)*Math.sign(E.w),-Math.sin(y)*Math.sign(E.w)),F=((g*.42+E.off+M*.11+S*.05)%1+1)%1,I=-.25,B=Math.sin(g*2+M)*.08;if(F<.3){let q=F/.3;I=Math.sin(Math.PI*q)*3.4-.5,B=Math.cos(Math.PI*q)*.85}Ci(h,x,T,I*1.6,R,L,2.1,B),x===0&&(Ye.d0=[T,I,R])}),h.instanceMatrix.needsUpdate=!0)}}}function X_(i,t,e){rh();let n=t.list.filter(x=>!x.c.kind),s=Xd(4,n.map(x=>[x.c.x,x.c.y,90])),r=new Set,a=[];for(let x of n){let y=n.filter(b=>b!==x).map(b=>[b,Math.hypot(b.c.x-x.c.x,b.c.y-x.c.y)]).filter(([,b])=>b<2700).sort((b,T)=>b[1]-T[1]).slice(0,2);for(let[b,T]of y){let R=x.c.id<b.c.id?x.c.id+"_"+b.c.id:b.c.id+"_"+x.c.id;if(r.has(R))continue;r.add(R);let L=qd(s,x.c.x,x.c.y,b.c.x,b.c.y,!1);if(!L)continue;let F=Zd(Yd(L,3),9);G_(F)>T*1.9||(F=$d(F,70*x.sc,70*b.sc),!(F.length<8)&&(F.some(I=>Ft(I[0],I[1])<.35)||a.push(F)))}}let o=[],c=[],l=[],h=new Lt("#9c7446"),d=new Lt("#c49a62"),f=2;for(let x of a){let y=o.length/3;x.forEach((b,T)=>{let R=x[Math.max(T-1,0)],L=x[Math.min(T+1,x.length-1)],F=L[0]-R[0],I=L[1]-R[1],B=Math.hypot(F,I)||1,q=-I/B,X=F/B;for(let Z of[-1,-.4,.4,1]){let D=b[0]+q*f*Z,O=b[1]+X*f*Z;o.push(D,Math.max(Ft(D,O),.4)+.22,O);let U=Math.abs(Z)>.5?h:d;c.push(U.r,U.g,U.b)}if(T){let Z=y+T*4;for(let D=0;D<3;D++){let O=Z-4+D,U=Z+D;l.push(O,O+1,U,O+1,U+1,U)}}})}let u=new $t;u.setAttribute("position",new Mt(o,3)),u.setAttribute("color",new Mt(c,3)),u.setIndex(l),u.computeVertexNormals();let p=new le(u,bn({polygonOffset:!0,polygonOffsetFactor:-3,polygonOffsetUnits:-3}));p.receiveShadow=!0,i.add(p);let v=ge([[new ye(3,3,2.4,10),"#f2ece0",rt(0,1.2)],[new we(3.3,1.7,10),"#e2d6bd",rt(0,3.25)],[new ye(.45,.45,.4,8),"#8a5a3a",rt(0,4.2)],[new Et(.15,1.6,.9),"#8a3a2a",rt(2.95,.8)],[new ye(.15,.15,1.6,5),"#5a3c22",rt(-1,.8,5)],[new ye(.15,.15,1.6,5),"#5a3c22",rt(4,.8,5)],[new Et(5.2,.18,.18),"#5a3c22",rt(1.5,1.4,5)],...ea("#7a4a26").map(([x,y,b])=>[x,y,new Vt().multiplyMatrices(rt(.5,0,6.4,.9,.9,.9,0,.2,0),b)]),[new ye(.12,.12,9,5),"#5a3c22",rt(-3.6,4.5,-2)],[new Et(2.4,1.5,.08),"#2f6fd6",rt(-2.35,8.1,-2)]]),g=[];for(let x of e?[]:a){let y=new na(x);for(let b=320;b<y.L-250;b+=680){let[T,R,L]=y.at(b),F=Math.sin(L),I=Math.cos(L),B=T+F*11,q=R+I*11;En(B,q)&&g.push([B,Ft(B,q)-.1,q,L])}}Ye.rp=a.slice(0,3).map(x=>x[x.length>>1].map(Math.round)),Ye.roads=a.length,Ye.yam=g.slice(0,3).map(x=>[Math.round(x[0]),Math.round(x[2])]),Ye.ny=g.length;let m=Qn(v,bn(),g.length,i);g.forEach(([x,y,b,T],R)=>Ci(m,R,x,y,b,T,1.25));let _=ge([...ea("#5a3a20"),...ih("#7a5a2a","#3a2a1a")]),E=ge([...ea("#8a6038"),[new Et(1.4,.8,1.5),"#c8b089",rt(-.2,2.6)],[new Et(1,.5,1.1),"#8a3a2a",rt(-.2,3.2)]]),M=a.map((x,y)=>({tr:new na(x),sp:6+y%4,off:y*977.3})),w=Qn(_,bn(),M.length,i),S=Qn(E,bn(),M.length*2,i);return{roads:a,update(x,y){p.visible=y<6e3,m.visible=y<2600;let b=y<2200;w.visible=S.visible=b,b&&(M.forEach(({tr:T,sp:R,off:L},F)=>{let I=((L+x*R)%(2*T.L)+2*T.L)%(2*T.L),B=I>T.L,q=B?2*T.L-I:I,X=B?-1:1;for(let Z=0;Z<3;Z++){let[D,O,U]=T.at(q-X*Z*5.5),$=B?U+Math.PI:U,H=Math.abs(Math.sin(x*4+Z+F))*.15,P=Math.max(Ft(D,O),.4)+H;Z===0?Ci(w,F,D,P,O,$,1.15):Ci(S,F*2+Z-1,D,P,O,$,1.05)}}),w.instanceMatrix.needsUpdate=!0,S.instanceMatrix.needsUpdate=!0)}}}function q_(i,t,e,n,s=[]){let r=an(808),a=t.list.map(x=>[x.c.x,x.c.y,x.c.kind?120:200*x.sc]).concat(s),o=new Set;for(let x of e)for(let y of x)o.add(Math.floor(y[0]/40)+","+Math.floor(y[1]/40));let c=(x,y)=>{let b=Math.floor(x/40),T=Math.floor(y/40);for(let R=-1;R<=1;R++)for(let L=-1;L<=1;L++)if(o.has(b+L+","+(T+R)))return!0;return!1},l=(x,y,b)=>En(x,y)&&Ft(x,y)>1.2&&k_(x,y)>4&&!a.some(([T,R,L])=>(x-T)**2+(y-R)**2<(L+b)**2)&&!c(x,y),h=(x,y)=>{let b=Qs(x,y);return b[0]>.55&&b[0]-b[2]>.17&&b[1]<b[0]},d={wood:[],stone:[],gold:[],food:[]},f=[],u=[];for(let x=0;x<4e4&&u.length<(n?0:170);x++){let[y,b]=Zi(r);if(!l(y,b,30)||u.some(([F,I])=>(F-y)**2+(I-b)**2<260*260))continue;let T=h(y,b),R=b<z.Y0+900,L=T?r()<.6?"gold":"stone":R?r()<.5?"stone":"wood":["wood","food","stone","gold","wood","food"][Math.floor(r()*6)];u.push([y,b]),d[L].push([y,Ft(y,b)-.15,b,r()*pn,2.2+r()*.5])}for(let x=0;x<4e4&&f.length<(n?0:48);x++){let[y,b]=Zi(r);!l(y,b,20)||u.some(([T,R])=>(T-y)**2+(R-b)**2<4e4)||(u.push([y,b]),f.push([y,Ft(y,b)-.05,b,r()*pn,3]))}let p=(x,y,b,T,R=5)=>[new ye(.55,.55,R,7),"#7a5230",rt(x,y,b,1,1,1,Math.PI/2,T,0)],v={wood:ge([p(0,.55,-1.1,0),p(0,.55,0,0),p(0,.55,1.1,0),p(0,1.45,-.55,0),p(0,1.45,.55,0),p(0,2.3,0,0),[new ye(.9,1,1,8),"#8a6038",rt(4.2,.5,1.5)],[new ye(.85,.85,.06,8),"#d6b27a",rt(4.2,1.02,1.5)],[new Et(.12,1.6,.12),"#4a3220",rt(4.2,1.6,1.5,1,1,1,0,0,.4)],[new Et(.6,.4,.08),"#9aa0a6",rt(3.9,2.3,1.5)]]),stone:ge([[new qn(1.6,0),"#8d8f93",rt(0,1,0,1.2,.9,1)],[new qn(1.2,0),"#7c7e83",rt(2,.7,1.2)],[new qn(1,0),"#9a9b9e",rt(-1.8,.6,1)],[new Et(1.4,.9,.9),"#b5b3ab",rt(1.4,.45,-1.8)],[new Et(1.4,.9,.9),"#aaa79e",rt(-.4,.45,-2.2,1,1,1,0,.4,0)],[new Et(1.4,.9,.9),"#b5b3ab",rt(.6,1.35,-2,1,1,1,0,.2,0)]]),gold:ge([[new qn(1.8,0),"#5b5247",rt(0,1.1,0,1.3,1,1.1)],[new qn(1.1,0),"#6a6055",rt(2.2,.7,.8)],...[[.6,2.4,.9],[-.9,2,-.6],[1.9,1.5,.1],[.2,1.8,-1.4],[2.6,.5,1.9],[-1.6,.4,1.6]].map(([x,y,b])=>[new Yn(.7,0),"#ffd23a",rt(x,y,b)]),[new Et(1.6,.6,1),"#6e4a2a",rt(-2.4,.5,1)],[new Yn(.3,0),"#f2c230",rt(-2.4,.95,1)],[new Yn(.3,0),"#f2c230",rt(-2,.95,.8)]]),food:ge([[new ye(1.6,1.8,1.6,9),"#d9b54a",rt(0,.8)],[new we(1.7,1.8,9),"#e2c25a",rt(0,2.5)],[new ye(1.2,1.4,1.2,9),"#cfaa40",rt(3.4,.6,1)],[new we(1.3,1.4,9),"#ddbc52",rt(3.4,1.9,1)],...[-2.5,-1,.5,2,3.5].map(x=>[new Et(.15,1.1,.15),"#6e4a2a",rt(x,.55,-2.6)]),[new Et(6.2,.12,.12),"#6e4a2a",rt(.5,.85,-2.6)]])},g=Object.keys(d).map(x=>{let y=Qn(v[x],bn(x==="gold"?{emissive:new Lt(3811328)}:{}),d[x].length,i);return d[x].forEach(([b,T,R,L,F],I)=>Ci(y,I,b,T,R,L,F)),y}),m=ge([[new Et(2.6,1.3,1.7),"#7a4a22",rt(0,.65)],[new Et(2.7,.18,1.8),"#e8b830",rt(0,1.25)],[new Et(.2,1.32,1.76),"#e8b830",rt(-.9,.65)],[new Et(.2,1.32,1.76),"#e8b830",rt(.9,.65)],[new yn(1,8,5),"#ffd34a",rt(0,1.3,0,1.15,.45,.7)],[new Et(2.6,.35,1.7),"#8a5428",rt(0,1.9,-1.15,1,1,1,-1.1,0,0)],[new Et(2.7,.1,.25),"#e8b830",rt(0,2.5,-1.35,1,1,1,-1.1,0,0)],[new Et(.3,.35,.1),"#e8b830",rt(0,.95,.88)]]);Ye.chests=f.slice(0,3).map(x=>[Math.round(x[0]),Math.round(x[2])]),Ye.res=Object.fromEntries(Object.entries(d).map(([x,y])=>[x,y.slice(0,2).map(b=>[Math.round(b[0]),Math.round(b[2])])]));let _=Qn(m,bn({emissive:new Lt(1708032)}),f.length,i);f.forEach(([x,y,b,T,R],L)=>Ci(_,L,x,y,b,T,R));let E=[],M=[];f.forEach(([x,y,b])=>{for(let T=0;T<5;T++)E.push(x+(r()-.5)*8,y+4.5+r()*5,b+(r()-.5)*6),M.push(r(),.8+r()*.6,r()*pn,0)});let w=new $t;w.setAttribute("position",new Mt(E,3)),w.setAttribute("aD",new Mt(M,4));let S=new Xn(w,xs("float a = exp(-d*5.0) * vA; gl_FragColor = vec4(vec3(1.0,0.85,0.35)*a*1.8, a);","vec3 w = position + vec3(0.0, sin(uTime*1.3 + aD.z)*0.6, 0.0); float tw = max(sin(uTime*(2.0+aD.x*3.0) + aD.z), 0.0); float size = 6.5*aD.y*(0.3 + tw); vA = tw;",cs));return S.frustumCulled=!1,S.renderOrder=9,i.add(S),{free:l,used:u,isSand:h,update(x,y){let b=y<2e3;g.forEach(T=>T.visible=b),_.visible=b,S.visible=y<1400}}}function Y_(i){let t=an(515),e=2600,n=new k(1500,220,1500),s=[],r=[];for(let m=0;m<e;m++)r.push(0,0,0),s.push(t(),t(),t(),t());let a=new $t;a.setAttribute("position",new Mt(r,3)),a.setAttribute("aD",new Mt(s,4));let o=xs("float a = (1.0 - d) * vA; gl_FragColor = vec4(vec3(0.98,0.99,1.0), a);",`vec3 B = vec3(${n.x.toFixed(1)}, ${n.y.toFixed(1)}, ${n.z.toFixed(1)});
  vec3 q = aD.xyz * B + vec3(uTime*4.0 + sin(uTime*0.6 + aD.w*20.0)*5.0, -uTime*(7.0 + aD.w*6.0), uTime*1.5);
  vec3 lo = uC - B*0.5; lo.y = 0.0;
  vec3 w = lo + mod(q - lo, B);
  float north = smoothstep(${(z.Y0+1050).toFixed(1)}, ${(z.Y0+750).toFixed(1)}, w.z);
  float size = 4.0 + aD.w*3.0; vA = north * smoothstep(0.0, 25.0, w.y) * smoothstep(B.y, B.y - 40.0, w.y);`,Un);o.uniforms.uC={value:new k},o.vertexShader=o.vertexShader.replace("uniform float uTime,","uniform vec3 uC; uniform float uTime,");let c=new Xn(a,o);c.frustumCulled=!1,c.renderOrder=10,i.add(c);let l=(m,_)=>{let E=Qs(m,_);return E[0]>.6&&E[0]-E[2]>.2&&E[1]<E[0]*.95},h=[];for(let m=0;m<2e4&&h.length<7;m++){let[_,E]=Zi(t);if(!En(_,E)||!l(_,E)||E<z.Y0+1100)continue;let M=0;for(let w=0;w<12;w++){let S=w/12*pn;l(_+Math.cos(S)*250,E+Math.sin(S)*250)&&M++}M<10||h.some(([w,S])=>Math.hypot(w-_,S-E)<1600)||h.push([_,E,t()*pn])}Ye.storms=h.map(m=>[Math.round(m[0]),Math.round(m[1])]);let d=[],f=[],u=[];for(let[m,_,E]of h)for(let M=0;M<360;M++)d.push(0,0,0),u.push(m,_,E,t()),f.push(Math.sqrt(t()),t(),t(),t());let p=new $t;p.setAttribute("position",new Mt(d,3)),p.setAttribute("aD",new Mt(f,4)),p.setAttribute("aS",new Mt(u,4));let v=xs("float a = (1.0 - d) * (1.0 - d) * vA; gl_FragColor = vec4(mix(vec3(0.80,0.63,0.40), vec3(0.22,0.18,0.14), uNight*0.8), a*0.42);",`vec2 wd = vec2(cos(aS.z), sin(aS.z));
  vec2 c = aS.xy + wd * sin(uTime*0.03 + aS.w*6.28) * 420.0;
  float ang = aD.y*6.2832 + uTime*(0.35 - aD.x*0.2);
  float rr = aD.x * 300.0;
  vec3 w = vec3(c.x + cos(ang)*rr + wd.x*aD.z*60.0, 3.0 + aD.z*55.0*(1.1 - aD.x*0.7) + sin(uTime + aD.w*9.0)*2.0, c.y + sin(ang)*rr*0.8 + wd.y*aD.z*60.0);
  float size = 80.0 + aD.w*90.0; vA = 0.55 + 0.45*sin(uTime*0.5 + aD.w*12.0);`,Un);v.vertexShader=v.vertexShader.replace("attribute vec4 aD;","attribute vec4 aD; attribute vec4 aS;");let g=new Xn(p,v);return g.frustumCulled=!1,g.renderOrder=10,i.add(g),{update(m,_,E){o.uniforms.uC.value.set(E.t.x,0,E.t.z),c.visible=_<2400&&E.t.z<z.Y0+1500,g.visible=_<4800&&h.length>0}}}function jd(i){rh();let t=null,e=24,n=3,s=ge([...ea("#5e3a1e"),...ih("#2c5aa0","#8a1f1f"),[new ye(.07,.07,6,4),"#5a3c22",rt(.5,4.2,.45,1,1,1,0,0,-.25)],[new we(.16,.6,4),"#c9ccd0",rt(1.25,7.1,.45,1,1,1,0,0,-.25)]]),r=ge([...ea("#d8d0c0"),...ih("#2c5aa0","#8a1f1f"),[new ye(.1,.1,9,5),"#5a3c22",rt(-.2,7.2,.5)],[new Et(2.8,1.9,.08),"#c8102e",rt(-1.65,10.6,.5)],[new Et(.5,.9,.09),"#ffd770",rt(-.75,10.6,.5)]]),a=Qn(s,bn(),e,i),o=Qn(r,bn(),1,i),c=Qn(V_("#c8102e"),bn(),3,i),l=new Re({side:ze,transparent:!0,depthWrite:!1,depthTest:!1,uniforms:{uTime:te.uTime,uW:{value:2},uProg:{value:0}},vertexShader:`attribute float aS; attribute float side; attribute vec2 aN; uniform float uW; varying float vS;
void main(){ vS = aS; vec3 p = position + vec3(aN.x, 0.0, aN.y) * side * uW; gl_Position = projectionMatrix * viewMatrix * vec4(p, 1.0); }`,fragmentShader:`uniform float uTime, uW, uProg; varying float vS;
void main(){ if (vS < uProg) discard; float k = fract(vS/(uW*7.0) - uTime*0.8); if (k > 0.55) discard; gl_FragColor = vec4(0.92,0.22,0.16,0.92); }`}),h=new le(new $t,l);h.frustumCulled=!1,h.renderOrder=6,h.visible=!1,i.add(h);let d=[],f=[],u=an(61);for(let M=0;M<60;M++)d.push(0,0,0),f.push(u(),.8+u()*.5,u()*pn,u());let p=new $t;p.setAttribute("position",new Mt(d,3)),p.setAttribute("aD",new Mt(f,4));let v=xs("float a = (1.0 - d) * vA; gl_FragColor = vec4(0.72,0.62,0.48, a*0.5);","float t = fract(aD.x + uTime*0.25*aD.y); vec3 w = uC + vec3(cos(aD.z)*(8.0 + t*22.0), 1.0 + t*14.0, sin(aD.z)*(8.0 + t*22.0)); float size = 6.0 + t*18.0; vA = uOn * smoothstep(0.0, 0.1, t) * (1.0 - t);",Un);v.uniforms.uC={value:new k},v.uniforms.uOn={value:0},v.vertexShader=v.vertexShader.replace("uniform float uTime,","uniform vec3 uC; uniform float uOn; uniform float uTime,");let g=new Xn(p,v);g.frustumCulled=!1,g.renderOrder=9,g.visible=!1,i.add(g);let m=()=>{for(let M=0;M<e;M++)ir(a,M);ir(o,0);for(let M=0;M<3;M++)ir(c,M);a.instanceMatrix.needsUpdate=o.instanceMatrix.needsUpdate=c.instanceMatrix.needsUpdate=!0};m();let _=null,E={active:()=>!!_,head:new k,start(M,w,S,x){t||(t=Xd(2));let y=qd(t,M,w,S.x,S.y,!0);if(!y)return!1;let b=Zd(Yd(y,3),6);b=$d(b,60,55*x),b.length<3&&(b=[[M,w],[S.x,S.y]]);let T=new na(b),R=he.clamp(T.L/110,10,32),L=[],F=[],I=[],B=[],q=[];b.forEach((Z,D)=>{let O=b[Math.max(D-1,0)],U=b[Math.min(D+1,b.length-1)],$=U[0]-O[0],H=U[1]-O[1],P=Math.hypot($,H)||1,V=Math.max(Ft(Z[0],Z[1]),0)+.9;for(let Q of[-1,1])L.push(Z[0],V,Z[1]),F.push(-H/P,$/P),I.push(Q),B.push(T.c[D]);if(D){let Q=D*2;q.push(Q-2,Q,Q-1,Q-1,Q,Q+1)}});let X=new $t;return X.setAttribute("position",new Mt(L,3)),X.setAttribute("aN",new Mt(F,2)),X.setAttribute("side",new Mt(I,1)),X.setAttribute("aS",new Mt(B,1)),X.setIndex(q),h.geometry.dispose(),h.geometry=X,h.visible=!0,_={tr:T,dur:R,t:0,target:S,done:!1,end:0},!0},update(M,w){if(l.uniforms.uW.value=he.clamp(w*.0055,2.2,30),!_)return null;_.t+=M;let{tr:S}=_,x=S.L/_.dur,y=Math.min(_.t*x,S.L);l.uniforms.uProg.value=y;let b=null,T=_.done?he.clamp(1-(_.t-_.end-5)/1.5,0,1):1,R=[];for(let I=0;I<=e;I++){let B=Math.floor((I+n-1)/n),q=I===0?1:(I-1)%n,X=Math.max(y-B*9,0),[Z,D,O]=S.at(X),U=Math.sin(O),$=Math.cos(O),H=(q-1)*4.8;if(Z+=U*H,D+=$*H,_.done){let wt=I*2.39996;Z+=Math.cos(wt)*(6+I%5*4.5),D+=Math.sin(wt)*(6+I%5*4.5)}let P=Ft(Z,D),V=P<.3,Q=_.done?Math.abs(Math.sin(_.t*9+I))*.4:Math.abs(Math.sin(_.t*11+I*1.7))*.35,lt=I===0?o:a,et=I===0?0:I-1;V||T<=0?(ir(lt,et),V&&T>0&&B%3===0&&R.length<3&&R.push([Z-U*H,D-$*H,O])):Ci(lt,et,Z,Math.max(P,.4)+Q,D,O,2*T)}for(let I=0;I<3;I++)if(I<R.length){let[B,q,X]=R[I];Ci(c,I,B,Math.sin(_.t*1.6+I)*.25,q,X,2.2)}else ir(c,I);a.instanceMatrix.needsUpdate=o.instanceMatrix.needsUpdate=c.instanceMatrix.needsUpdate=!0;let[L,F]=S.at(y);return E.head.set(L,Math.max(Ft(L,F),0),F),!_.done&&y>=S.L-.01&&(_.done=!0,_.end=_.t,b="arrive",g.visible=!0,v.uniforms.uC.value.copy(E.head),h.visible=!1),v.uniforms.uOn.value=_.done?he.clamp(1-(_.t-_.end-4)/2,0,1):0,_.done&&_.t-_.end>7&&(_=null,g.visible=!1,m(),b="end"),b}};return E}function Z_(i,t){let e=an(4711),n=[],s=[],r=(x,y)=>[[0,0],[30,0],[-30,0],[0,30],[0,-30]].every(([b,T])=>{let R=oc(x+b,y+T);return R[0]+R[1]+R[2]<.1}),a=(x,y)=>{let b=Qs(x,y);return b[1]>b[0]+.01&&b[1]>b[2]&&!t.isSand(x,y)&&r(x,y)},o=(x,y)=>t.free(x,y,45)&&a(x,y)&&y>z.Y0+700&&!s.some(([b,T])=>(b-x)**2+(T-y)**2<28900)&&!t.used.some(([b,T])=>(b-x)**2+(T-y)**2<3600);for(let x=0;x<3e4&&s.length<46;x++){let y=-600+e()*4600,b=400+e()*3600;o(y,b)&&s.push([y,b])}for(let x=0;x<3e4&&s.length<70;x++){let[y,b]=Zi(e);o(y,b)&&s.push([y,b])}let c=[],l=[],h=[];for(let[x,y]of s){let b=e()<.55?"h":"s",T=(b==="h"?7:10)+Math.floor(e()*8),R=Math.max(Ft(x,y),.5)-.1,L={x,z:y,y:R,ph:e()*pn,list:[],rider:-1,kind:b};for(let F=0;F<T;F++){let I=e()*pn,B=Math.sqrt(e())*(b==="h"?13:10),q=b==="h"?c:l;L.list.push([q,q.length,Math.cos(I)*B,Math.sin(I)*B,e()*pn,.08+e()*.1,2+e()*3]),q.push(e())}e()<.65&&(L.rider=h.length,h.push(e())),n.push(L)}let d=ge([[new Et(2.6,1.1,.9),"#ffffff",rt(0,1.75)],[new Et(.5,1.2,.45),"#ffffff",rt(1.45,2.4,0,1,1,1,0,0,-.55)],[new Et(.9,.45,.42),"#ffffff",rt(2,2.8,0,1,1,1,0,0,-.3)],...[[-1,-.3],[-1,.3],[1,-.3],[1,.3]].map(([x,y])=>[new Et(.25,1.3,.25),"#ffffff",rt(x,.65,y)]),[new Et(.2,1,.2),"#202020",rt(-1.45,1.6,0,1,1,1,0,0,.35)]]),f=ge([[new Yn(.8,0),"#ffffff",rt(0,1,0,1.3,.85,.9)],[new Et(.5,.45,.4),"#3a3028",rt(1,1.15)],...[[-.5,-.3],[-.5,.3],[.5,-.3],[.5,.3]].map(([x,y])=>[new Et(.16,.6,.16),"#3a3028",rt(x,.3,y)])]),u=ge([[new Et(2.6,1.1,.9),"#6b4426",rt(0,1.75)],[new Et(.5,1.2,.45),"#6b4426",rt(1.45,2.4,0,1,1,1,0,0,-.55)],[new Et(.9,.45,.42),"#6b4426",rt(2,2.8,0,1,1,1,0,0,-.3)],...[[-1,-.3],[-1,.3],[1,-.3],[1,.3]].map(([x,y])=>[new Et(.25,1.3,.25),"#5a381e",rt(x,.65,y)]),[new Et(.2,1,.2),"#202020",rt(-1.45,1.6,0,1,1,1,0,0,.35)],[new Et(.75,1.3,.7),"#2f5d9c",rt(-.1,2.9)],[new Et(.45,.45,.45),"#d9a77a",rt(-.1,3.8)],[new we(.42,.55,6),"#c9372d",rt(-.1,4.25)],[new ye(.05,.05,3.2,4),"#5a4632",rt(.5,3.6,.45,1,1,1,0,0,-.5)]]),p=()=>{let x=bn();return x.onBeforeCompile=y=>{y.uniforms.uTime=te.uTime,y.vertexShader=y.vertexShader.replace("#include <common>",`#include <common>
uniform float uTime;`).replace("#include <begin_vertex>",`#include <begin_vertex>
float ph = instanceMatrix[3].y*7.0 + float(gl_InstanceID)*1.7;
transformed.y -= max(position.x - 0.6, 0.0) * (0.5 + 0.5*sin(uTime*0.9 + ph)) * 0.9;`)},x.customProgramCacheKey=()=>"herd2",x},v=(x,y,b,T,R)=>{let L=new nn(x,R,Math.max(y.length,1));L.count=y.length;let F=new Lt;return y.forEach((I,B)=>{F.set(b[Math.floor(I*b.length)]),L.setColorAt(B,F)}),L.castShadow=!0,L.receiveShadow=!0,L.frustumCulled=!1,L.userData.sc=T,i.add(L),L},g=v(d,c,["#6b4426","#3a2a1c","#8a5a30","#d8d0c0","#2a2220","#a0703c","#b08a5a"],1,p()),m=v(f,l,["#f1ece0","#e8e0cc","#f6f2e8","#f1ece0","#3a3028","#8a6a4a"],1,p()),_=v(u,h,["#ffffff"],1.05,bn()),E=new Vt,M=new k,w=(x,y,b,T,R,L)=>{let F=x.userData.sc;E.makeRotationY(L),E.scale(M.set(F,F,F)),E.setPosition(b,T,R),x.setMatrixAt(y,E)},S=(x,y)=>{let b=x.x+Math.sin(y*.021+x.ph)*28,T=x.z+Math.cos(y*.017+x.ph*1.3)*28;for(let[R,L,F,I,B,q,X]of x.list){let Z=y*q+B,D=b+F+Math.sin(Z)*X,O=T+I+Math.cos(Z*.8)*X*.8,U=Math.cos(Z)*X*q+Math.cos(y*.021+x.ph)*28*.021,$=-Math.sin(Z*.8)*X*.64*q-Math.sin(y*.017+x.ph*1.3)*28*.017;w(R===c?g:m,L,D,x.y,O,-Math.atan2($,U))}if(x.rider>=0){let R=y*.045+x.ph,L=x.kind==="h"?21:17;w(_,x.rider,b+Math.cos(R)*L,x.y,T+Math.sin(R)*L,-Math.atan2(Math.cos(R),-Math.sin(R)))}};return n.forEach(x=>S(x,0)),[g,m,_].forEach(x=>x.instanceMatrix.needsUpdate=!0),Ye.herds=n.length,Ye.herd0=s.slice(0,6),{sites:s,update(x,y,b){let T=y<1300;if(g.visible=m.visible=_.visible=T,!T)return;let R=(y*1.6+250)**2;for(let L of n)(L.x-b.t.x)**2+(L.z-b.t.z)**2<R&&S(L,x);g.instanceMatrix.needsUpdate=!0,m.instanceMatrix.needsUpdate=!0,_.instanceMatrix.needsUpdate=!0}}}function Qd(i,t,e=!1,n=[]){let s=performance.now(),r=W_(i),a=performance.now(),o=X_(i,t,e),c=performance.now(),l=q_(i,t,o.roads,e,n),h=performance.now(),d=Z_(i,l),f=Y_(i),u=performance.now();window.__ext={ms:[a-s,c-a,h-c,u-h].map(v=>Math.round(v)),dbg:Ye};let p=0;return{update(v,g,m){p+=v;let _=m.dist;r.update(p,_),o.update(p,_),l.update(p,_),f.update(p,_,m),d.update(p,_,m)}}}function tf(i){let t=z.ids,e=t.w,n=t.h,s=new Uint8Array(e*n),r=new Ei(s,e,n,Wi,sn);r.magFilter=Ue,r.minFilter=Ue,r.generateMipmaps=!1,r.wrapS=r.wrapT=Ln,te.uOwn.value=r;let a=new Set(i),o=[];function c(){for(let l=0;l<n;l++){let h=(n-1-l)*e;for(let d=0;d<e;d++)s[h+d]=a.has(t.d[(l*e+d)*4]-1)?255:0}r.needsUpdate=!0,o.forEach(l=>l())}return c(),{has:l=>a.has(l),list:()=>[...a],add(l){return l<0||a.has(l)?!1:(a.add(l),c(),!0)},setAll(l){let h=new Set(l);h.size===a.size&&[...h].every(d=>a.has(d))||(a.clear(),h.forEach(d=>a.add(d)),c())},onChange(l){o.push(l)}}}function ef(i,t,e,n,s,r,a,o=!1){let c=o?132:168,l=Math.round(c*(z.Y1-z.Y0)/(z.X1-z.X0)),h=2,d=document.createElement("style");d.textContent=(o?"#mini{position:absolute;right:8px;top:8px;":`#top{left:188px !important}
#mini{position:absolute;left:10px;top:8px;`)+`width:${c}px;height:${l}px;border-radius:10px;border:1.5px solid rgba(255,215,112,.75);
background:#1b2a3a;box-shadow:0 3px 12px #0008;z-index:5;overflow:hidden;touch-action:none}
#mini canvas{display:block;width:100%;height:100%}`,document.head.appendChild(d);let f=document.createElement("div");f.id="mini";let u=document.createElement("canvas");u.width=c*h,u.height=l*h,f.appendChild(u),i.appendChild(f);let p=u.getContext("2d"),v=document.createElement("canvas");v.width=u.width,v.height=u.height;let g=v.getContext("2d"),m=(Z,D)=>[z.X0+Z/u.width*(z.X1-z.X0),z.Y0+D/u.height*(z.Y1-z.Y0)],_=(Z,D)=>[(Z-z.X0)/(z.X1-z.X0)*u.width,(D-z.Y0)/(z.Y1-z.Y0)*u.height],E=u.width*u.height,M=new Int16Array(E),w=new Uint8Array(E),S=new Uint8ClampedArray(E*3);for(let Z=0;Z<u.height;Z++)for(let D=0;D<u.width;D++){let O=Z*u.width+D,[U,$]=m(D+.5,Z+.5),H=Ft(U,$);if(M[O]=cc(U,$),w[O]=H<.3?1:0,w[O]){let P=Math.min(1,-H/40);S[O*3]=70-30*P,S[O*3+1]=150-50*P,S[O*3+2]=190-40*P}else{let P=Math.min(z.col.w-1,Math.max(0,Math.round((U-z.X0)/(z.X1-z.X0)*(z.col.w-1)))),V=Math.min(z.col.h-1,Math.max(0,Math.round(($-z.Y0)/(z.Y1-z.Y0)*(z.col.h-1)))),Q=(V*z.col.w+P)*4;S[O*3]=z.col.d[Q]*1.08,S[O*3+1]=z.col.d[Q+1]*1.1,S[O*3+2]=z.col.d[Q+2]*.95}}function x(){let Z=g.createImageData(u.width,u.height),D=Z.data;for(let O=0;O<u.height;O++)for(let U=0;U<u.width;U++){let $=O*u.width+U,H=S[$*3],P=S[$*3+1],V=S[$*3+2];w[$]||(M[$]>=0&&n.has(M[$])&&(H=H*.35+255*.65,P=P*.35+200*.65,V=V*.35+60*.65),(U+1<u.width&&M[$+1]!==M[$]&&!w[$+1]||O+1<u.height&&M[$+u.width]!==M[$]&&!w[$+u.width])&&(H*=.62,P*=.58,V*=.55)),D[$*4]=H,D[$*4+1]=P,D[$*4+2]=V,D[$*4+3]=255}g.putImageData(Z,0,0)}x(),n.onChange(x);let y=new ai,b=new cn(new k(0,1,0),0),T=new k,R=new Ut;function L(Z,D){return R.set(Z,D),y.setFromCamera(R,e),y.ray.intersectPlane(b,T)||y.ray.at(t.dist*6,T),_(T.x,T.z)}let F=1;function I(Z){if(F+=Z,F<.1)return;F=0,p.drawImage(v,0,0);let D=[L(-1,-1),L(1,-1),L(1,1),L(-1,1)];p.beginPath(),D.forEach(([H,P],V)=>V?p.lineTo(H,P):p.moveTo(H,P)),p.closePath(),p.fillStyle="rgba(255,255,255,.16)",p.fill(),p.lineWidth=2*h,p.strokeStyle="#fff6d8",p.stroke();let[O,U]=_(s.x,s.y);p.beginPath(),p.arc(O,U,3.2*h,0,Math.PI*2),p.fillStyle="#ffd770",p.fill(),p.lineWidth=1.2*h,p.strokeStyle="#3a2412",p.stroke();let $=r();if($){let[H,P]=_($.x,$.z);p.beginPath(),p.arc(H,P,2.6*h,0,Math.PI*2),p.fillStyle="#e8372a",p.fill(),p.strokeStyle="#fff",p.lineWidth=h,p.stroke()}}let B=!1,q=(Z,D)=>{let O=ps(Z.clientX,Z.clientY),U=f.getBoundingClientRect(),$=ps(U.left,U.top),H=ps(U.right,U.bottom),P=Math.min($.x,H.x),V=Math.min($.y,H.y),Q=(O.x-P)/c,lt=(O.y-V)/l;a(z.X0+Q*(z.X1-z.X0),z.Y0+lt*(z.Y1-z.Y0),D)};f.addEventListener("pointerdown",Z=>{Z.stopPropagation(),Z.preventDefault(),B=!0,f.setPointerCapture?.(Z.pointerId),q(Z,!0)}),f.addEventListener("pointermove",Z=>{B&&(Z.stopPropagation(),q(Z,!1))});let X=Z=>{B=!1,Z.stopPropagation()};return f.addEventListener("pointerup",X),f.addEventListener("pointercancel",X),{update:I,el:f}}var rr=[{n:"\u0417\u0443\u043D",ic:"\u{1F33F}",v:[0,0,0]},{n:"\u041D\u0430\u043C\u0430\u0440",ic:"\u{1F342}",v:[1,0,0]},{n:"\u04E8\u0432\u04E9\u043B",ic:"\u2744\uFE0F",v:[.2,1,0]},{n:"\u0425\u0430\u0432\u0430\u0440",ic:"\u{1F338}",v:[0,0,1]}];function nf(i,t,e=45){let n=i,s=0,r=rr[n].v.slice(),a=()=>{te.uAut.value=r[0],te.uWin.value=r[1],te.uSpr.value=r[2]};return a(),{get idx(){return n},next(){n=(n+1)%4,s=0,t(rr[n])},update(o){s+=o,s>e&&this.next();let c=rr[n].v,l=Math.min(1,o/7);for(let h=0;h<3;h++)r[h]+=Math.sign(c[h]-r[h])*Math.min(Math.abs(c[h]-r[h]),l);a()}}}var Le=i=>document.getElementById(i),Ec=Le("stage"),Hn=new URLSearchParams(location.search),$_=Le("bar").firstElementChild,ia=i=>{$_.style.width=Math.round(i*100)+"%"},ar=()=>new Promise(i=>requestAnimationFrame(()=>i())),Tn=Hn.has("game"),Pi=Tn?(()=>{try{return window.parent!==window?window.parent.W3D:null}catch{return null}})():null;Tn&&document.body.classList.add("game");function sf(){let i=innerWidth,t=innerHeight;Kt.rot=!Tn&&t>i&&!Hn.has("portrait"),Kt.w=Kt.rot?t:i,Kt.h=Kt.rot?i:t,Object.assign(Ec.style,Kt.rot?{width:Kt.w+"px",height:Kt.h+"px",left:i+"px",top:"0px",transformOrigin:"0 0",transform:"rotate(90deg)"}:{width:i+"px",height:t+"px",left:"0px",top:"0px",transform:"none"})}var ah=1;async function J_(){if(Tn&&!Pi)throw new Error("\u0442\u043E\u0433\u043B\u043E\u043E\u043C\u0442\u043E\u0439 \u0445\u043E\u043B\u0431\u043E\u0433\u0434\u0441\u043E\u043D\u0433\u04AF\u0439");sf();let i=new ic({antialias:!0,powerPreference:"high-performance"}),t=Math.min(devicePixelRatio||1,2),e=Hn.has("pr")?+Hn.get("pr"):t;i.setPixelRatio(e),i.setSize(Kt.w,Kt.h),i.toneMapping=Hr,i.toneMappingExposure=1,i.shadowMap.enabled=!0,i.shadowMap.type=as,Ec.insertBefore(i.domElement,Ec.firstChild),i.domElement.addEventListener("webglcontextlost",P=>{P.preventDefault(),Pi&&Pi.fail("webgl context lost")});let n=new Er,s=()=>!Tn&&Kt.h>Kt.w*1.2?58:42,r=new ln(s(),Kt.w/Kt.h,1,4e4);await xd("data/",P=>ia(P*.6),Tn?"?v="+encodeURIComponent(Hn.get("v")||"1"):""),await ar();let a=new fc(n,i),o=new uc(n);ia(.68),await ar(),Md(n),ia(.74),await ar();let c=null;Tn&&(c=Pi.data(),Td(c));let l=Od(n);ia(.88),await ar();let h=kd(n,l);ia(.97),await ar();let d=Qd(n,l,Tn,c?c.ents.map(P=>[P.x,P.y,70]):[]);await ar();let f=Tn?null:jd(n),u=tf(Tn?[]:[66,65]);{let P=fn.concat(c?c.ents:[]),V=P.map(et=>et.x),Q=P.map(et=>et.y),lt=90;z.reach={x0:Math.min(...V)-lt,x1:Math.max(...V)+lt,z0:Math.min(...Q)-lt,z1:Math.max(...Q)+lt}}let p=new pc(r,i.domElement);if(p.t.set(wn.x,0,wn.y),p.dist=2600,Hn.has("cam")){let[P,V,Q,lt,et]=Hn.get("cam").split(",").map(Number);p.t.set(P,0,V),p.dist=Q,p.yaw=(lt||0)*Math.PI/180,p.tilt=et||0}if(Hn.has("tod"))for(let P=0;P<+Hn.get("tod");P++)a.next(),a.t=.9999;let v=Le("labels"),g=Tn?[]:fn.map(P=>{let V=document.createElement("div");V.className="lb"+(P.home?" home":"")+(P.kind?" "+P.kind:""),V.style.display="none",P.kind==="clan"?V.innerHTML=`<div class="n"><span style="color:${P.c}">\u2691</span> ${P.n}</div><div class="p">\u041A\u043B\u0430\u043D</div>`:P.kind==="player"?V.innerHTML=`<div class="n"><span style="color:${P.c}">\u2691</span> ${P.n}</div><div class="p">Lv ${P.lv} \xB7 \u2694 ${Bn(P.p)}</div>`:P.kind==="camp"?V.innerHTML=`<div class="n">\u2620 \u0414\u044D\u044D\u0440\u044D\u043C\u0447\u0438\u0434</div><div class="p">Lv ${P.lv} \xB7 \u2694 ${Bn(P.p)}</div>`:V.innerHTML=`<div class="n">${P.home?"\u{1F3E0} ":""}${P.n}</div>`+(P.home?"":`<div class="p">\u2694 ${Bn(P.p)}</div>`),v.appendChild(V);let Q=l.byId[P.id];return{c:P,d:V,pos:new k(P.x,(Q?Q.top:Ft(P.x,P.y)+40)+6,P.y),vis:!1,w:0,h:0}}),m=new k,_=-1;function E(){let P=[{x:95,y:44,w:200,h:70}],V=p.dist,Q=et=>et.home?1e9:et.kind==="clan"?4e3:et.kind==="player"?3e3+et.lv:et.kind==="camp"?et.lv:et.p,lt=g.slice().sort((et,wt)=>Q(wt.c)-Q(et.c));for(let et of lt){m.copy(et.pos).project(r);let wt=r.position.distanceTo(et.pos),Ot=m.z<1&&Math.abs(m.x)<1.1&&Math.abs(m.y)<1.15;Ot&&!et.c.home&&(m.x*.5+.5)*Kt.w>Kt.w-70&&(Ot=!1),Ot&&et.c.id!==_&&(et.c.kind==="camp"&&wt>2300||et.c.kind==="player"&&wt>3200||et.c.kind==="clan"&&wt>5200)&&(Ot=!1);let Ct=(m.x*.5+.5)*Kt.w,Xt=(-m.y*.5+.5)*Kt.h,ee=he.clamp(1400/wt,.62,1.25)*(et.c.home?1.1:1);if(Ot){let Ht=120*ee,Ce=34*ee;for(let fe of P)if(Math.abs(fe.x-Ct)<(fe.w+Ht)/2&&Math.abs(fe.y-Xt)<(fe.h+Ce)/2){Ot=et.c.id===_||et.c.home;break}Ot&&P.push({x:Ct,y:Xt,w:Ht,h:Ce})}if(Ot!==et.vis&&(et.d.style.display=Ot?"block":"none",et.vis=Ot),Ot){et.d.style.transform=`translate(${Ct.toFixed(1)}px,${Xt.toFixed(1)}px) translate(-50%,-100%) scale(${ee.toFixed(3)})`;let Ht=et.d.children[1];Ht&&(Ht.style.display=V<6e3||et.c.id===_?"block":"none")}}}let M=P=>{let V=Le("toast");V.textContent=P,V.style.opacity=1,clearTimeout(V._h),V._h=setTimeout(()=>V.style.opacity=0,1400)};Le("zi").onclick=()=>{p.anim=null,p.zoomAt(1/1.6)},Le("zo").onclick=()=>{p.anim=null,p.zoomAt(1.6)},Le("home").onclick=()=>{F(),p.flyTo(wn.x,wn.y,420,{yaw:.35,tilt:0})},Le("north").onclick=()=>p.flyTo(p.t.x,p.t.z,p.dist,{yaw:0,tilt:0,dur:.8}),Le("bord").onclick=()=>{let P=te.uBorder.value<.5;te.uBorder.value=P?1:0,Le("bord").classList.toggle("off",!P),M(P?"\u0425\u0438\u043B: \u0445\u0430\u0440\u0443\u0443\u043B\u043D\u0430":"\u0425\u0438\u043B: \u043D\u0443\u0443\u0441\u0430\u043D")},Le("tod").onclick=()=>{let P=a.next();Le("tod").textContent={\u04E8\u0434\u04E9\u0440:"\u2600\uFE0F",\u04AE\u0434\u044D\u0448:"\u{1F307}",\u0428\u04E9\u043D\u04E9:"\u{1F319}",\u04E8\u0433\u043B\u04E9\u04E9:"\u{1F305}"}[P],M(P)};let w=document.createElement("button");w.id="season",w.setAttribute("aria-label","\u0423\u043B\u0438\u0440\u0430\u043B"),Le("tod").after(w);let S=Hn.get("season"),x=Math.max(0,rr.findIndex((P,V)=>String(V)===S||P.n===S)),y=nf(x,P=>{w.textContent=P.ic,M(P.ic+" "+P.n)});w.textContent=rr[x].ic,w.onclick=()=>y.next();function b(P){_=P.id,g.forEach(lt=>lt.d.classList.toggle("sel",lt.c.id===_));let V=Le("pop");if(P.kind==="clan")V.innerHTML=`<div class="hd"><div class="ic" style="background:${P.c}">\u2691</div><div><h3>${P.n} \u043A\u043B\u0430\u043D</h3>
        <div class="r">\u041A\u043B\u0430\u043D\u044B \u043D\u0443\u0442\u0430\u0433</div><div class="r">\u0414\u043E\u043B\u043E\u043E \u0445\u043E\u043D\u043E\u0433 \u0431\u04AF\u0440 \u04E9\u04E9\u0440 \u043A\u043B\u0430\u043D\u0442\u0430\u0439 \u0434\u0430\u0439\u0442\u043D\u0430</div></div></div>
        <div class="bt"><button class="g" id="pc">\u0425\u0430\u0430\u0445</button></div>`;else if(P.kind==="player"){let lt=Ed(P.lv);V.innerHTML=`<div class="hd"><div class="ic" style="background:${P.c}">\u2691</div><div><h3>${P.n} \xB7 Lv ${P.lv}</h3>
        <div class="r">\u0422\u043E\u0433\u043B\u043E\u0433\u0447 \xB7 ${P.cl} \u043A\u043B\u0430\u043D</div><div class="r">\u0425\u043E\u0442: <b>${wd[lt]}</b> \xB7 \u0425\u04AF\u0447: <b>${Bn(P.p)}</b></div>
        <div class="r" style="opacity:.8;font-size:12px">\u0422\u04AF\u0432\u0448\u0438\u043D \u0430\u0445\u0438\u0445 \u0442\u0443\u0441\u0430\u043C \u0445\u043E\u0442 \u043D\u044C \u0442\u043E\u043C\u043E\u0440\u043D\u043E</div></div></div>
        <div class="bt"><button id="atk">\u2694 \u0414\u0430\u0439\u0440\u0430\u0445</button><button class="g" id="pc">\u0425\u0430\u0430\u0445</button></div>`}else P.kind==="camp"?V.innerHTML=`<div class="hd"><div class="ic" style="background:#2a1e14">\u2620</div><div><h3>\u0414\u044D\u044D\u0440\u044D\u043C\u0447\u0434\u0438\u0439\u043D \u0431\u0430\u0430\u0437 \xB7 Lv ${P.lv}</h3>
        <div class="r">\u0414\u0430\u0439\u0441\u043D\u044B \u0445\u04AF\u0447: <b>${Bn(P.p)}</b></div></div></div>
        <div class="bt"><button id="atk">\u2694 \u0414\u0430\u0439\u0440\u0430\u0445</button><button class="g" id="pc">\u0425\u0430\u0430\u0445</button></div>`:P.home?V.innerHTML=`<div class="hd"><img src="data/kg/mn.webp" alt=""><div><h3>\u{1F3E0} \u041C\u0438\u043D\u0438\u0439 \u043D\u0443\u0442\u0430\u0433</h3><div class="r">\u041C\u043E\u043D\u0433\u043E\u043B \u043D\u0443\u0442\u0433\u0438\u0439\u043D \u0442\u04E9\u0432</div></div></div>
        <div class="bt"><button class="g" id="pc">\u0425\u0430\u0430\u0445</button></div>`:u.has(P.id)?V.innerHTML=`<div class="hd"><img src="data/kg/${P.kg}.webp" alt=""><div><h3>${P.n}</h3>
        <div class="r" style="color:#ffd770"><b style="color:#ffd770">\u{1F3F3} \u0422\u0430\u043D\u044B \u044D\u0437\u044D\u043B\u0441\u044D\u043D \u043D\u0443\u0442\u0430\u0433</b></div><div class="r">\u0413\u043E\u043B\u043B\u043E\u0445 \u0446\u044D\u0440\u044D\u0433: <b>${Yl[P.ty]||P.ty}</b></div></div></div>
        <div class="bt"><button class="g" id="pc">\u0425\u0430\u0430\u0445</button></div>`:V.innerHTML=`<div class="hd"><img src="data/kg/${P.kg}.webp" alt=""><div><h3>${P.n}</h3>
        <div class="r">\u0425\u04AF\u0447: <b>${Bn(P.p)}</b></div><div class="r">\u0413\u043E\u043B\u043B\u043E\u0445 \u0446\u044D\u0440\u044D\u0433: <b>${Yl[P.ty]||P.ty}</b></div></div></div>
        <div class="bt"><button id="atk">\u2694 \u0414\u0430\u0439\u0440\u0430\u0445</button><button class="g" id="pc">\u0425\u0430\u0430\u0445</button></div>`;V.style.display="block",Le("pc").onclick=F,Le("atk")&&(Le("atk").onclick=()=>L(P));let Q=l.byId[P.id];p.flyTo(P.x,P.y+20,p.dist,{tilt:0})}let T=!1,R=document.createElement("div");R.className="lb home",R.style.display="none",R.innerHTML='<div class="n">\u2694 \u041C\u0438\u043D\u0438\u0439 \u0446\u044D\u0440\u044D\u0433</div>',v.appendChild(R);function L(P){let V=l.byId[P.id];if(!f.start(wn.x,wn.y,P,V?V.sc:1)){M("\u0417\u0430\u043C \u043E\u043B\u0434\u0441\u043E\u043D\u0433\u04AF\u0439");return}F(),M("\u2694 \u0426\u044D\u0440\u044D\u0433 "+(P.kind==="camp"?"\u0434\u044D\u044D\u0440\u044D\u043C\u0447\u0434\u0438\u0439\u043D \u0431\u0430\u0430\u0437":P.n)+" \u0440\u0443\u0443 \u0445\u04E9\u0434\u04E9\u043B\u043B\u04E9\u04E9"),p.flyTo(wn.x,wn.y,p.dist,{tilt:0}),T=!0,f.targetName=P.kind==="camp"?"\u0414\u044D\u044D\u0440\u044D\u043C\u0447\u0434\u0438\u0439\u043D \u0431\u0430\u0430\u0437":P.n,f.targetId=P.kind?-1:P.id}i.domElement.addEventListener("pointerdown",()=>{T=!1});function F(){Le("pop").style.display="none",_=-1,g.forEach(P=>P.d.classList.remove("sel"))}let I=Tn?Hd({B:Pi,G:c,camera:r,ctl:p,cities:l,scene:n,owned:u,groundAt:(P,V)=>{let Q=new ai;return Q.setFromCamera(new Ut(P/Kt.w*2-1,-(V/Kt.h)*2+1),r),B(Q.ray)}}):null;I?p.onTap=I.onTap:p.onTap=(P,V)=>{let Q=null,lt=1e9;for(let Ot of g){if(!Ot.vis)continue;m.copy(Ot.pos).project(r);let Ct=(m.x*.5+.5)*Kt.w,Xt=(-m.y*.5+.5)*Kt.h,ee=Math.hypot(Ct-P,Xt-(V-10));ee<lt&&(lt=ee,Q=Ot.c)}if(Q&&lt<55)return b(Q);let et=new ai;et.setFromCamera(new Ut(P/Kt.w*2-1,-(V/Kt.h)*2+1),r);let wt=B(et.ray);if(wt){let Ot=cc(wt.x,wt.z);if(Ot>=0)return b(dn[Ot])}F()};function B(P){let V=new k,Q=Math.max(p.dist*.004,2);for(let lt=0;lt<p.dist*4;lt+=Q){P.at(lt,V);let et=Math.max(Ft(V.x,V.z),0);if(V.y<=et)return V}return null}let q=ef(Ec,p,r,u,wn,()=>f&&f.active()?f.head:null,(P,V,Q)=>{T=!1,Q?p.flyTo(P,V,p.dist,{tilt:0,dur:.45,hop:0}):(p.anim=null,p.t.set(P,0,V))},Tn);addEventListener("resize",()=>{sf(),i.setSize(Kt.w,Kt.h),r.aspect=Kt.w/Kt.h,r.fov=s(),r.updateProjectionMatrix()});let X=0,Z=0,D=performance.now(),O=0,U=Le("fps");Hn.has("fps")&&(U.style.display="block"),Le("load").style.display="none";let $=new zr;function H(){let P=Math.min($.getDelta(),.1);if(te.uTime.value+=P,p.update(P),a.update(P,r,p.t,p.dist,n),o.update(r,ah),l.update(P,r,p.dist),h.update(P,r,p),d.update(P,r,p),(f?f.update(P,p.dist):null)==="arrive"&&(T=!1,f.targetId>=0&&u.add(f.targetId)?M("\u{1F3F3} "+f.targetName+" \u0442\u0430\u043D\u044B \u043D\u0443\u0442\u0430\u0433 \u0431\u043E\u043B\u043B\u043E\u043E!"):M("\u2694 \u0426\u044D\u0440\u044D\u0433 "+f.targetName+"-\u0434 \u0445\u04AF\u0440\u043B\u044D\u044D!")),q.update(P),y.update(P),f&&f.active()){if(T&&!p.anim){let et=1-Math.exp(-P*2.5);p.t.x+=(f.head.x-p.t.x)*et,p.t.z+=(f.head.z-p.t.z)*et}m.copy(f.head),m.y+=16,m.project(r);let lt=m.z<1&&Math.abs(m.x)<1.05&&Math.abs(m.y)<1.05;R.style.display=lt?"block":"none",lt&&(R.style.transform=`translate(${((m.x*.5+.5)*Kt.w).toFixed(1)}px,${((-m.y*.5+.5)*Kt.h).toFixed(1)}px) translate(-50%,-100%)`)}else R.style.display="none";I?I.update():E(),i.render(n,r);let Q=performance.now();if(X+=Q-D,D=Q,Z++,X>1500){let lt=X/Z;U.textContent=(1e3/lt).toFixed(0)+" fps  pr "+e.toFixed(2)+" tris "+(i.info.render.triangles/1e3).toFixed(0)+"k",!Hn.has("pr")&&Q-O>3e3&&(lt>24&&e>1?(e=Math.max(1,e-.25),i.setPixelRatio(e),O=Q):lt>30&&ah>.5?(ah=.5,O=Q):lt<13&&e<t&&(e=Math.min(t,e+.25),i.setPixelRatio(e),O=Q)),X=0,Z=0}requestAnimationFrame(H)}Pi&&Pi.ready_(),window.__dbg={game:I,G:c,seasons:y,owned:u,mini:q,cities:l,ctl:p,sky:a,camera:r,renderer:i,scene:n,showPop:b,ALL:dn,ALLX:fn,attack:P=>L(fn.find(V=>V.id===P))},requestAnimationFrame(H)}J_().catch(i=>{console.error(i),Le("err").textContent="\u0410\u043B\u0434\u0430\u0430: "+(i.message||i);try{Pi&&Pi.fail(String(i&&i.message||i))}catch{}});
/*! Bundled license information:

three/build/three.core.js:
three/build/three.module.js:
  (**
   * @license
   * Copyright 2010-2026 Three.js Authors
   * SPDX-License-Identifier: MIT
   *)
*/

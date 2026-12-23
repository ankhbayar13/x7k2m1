// demo heroes for the test village (same everywhere: old pictures, hero.json, Godot)
module.exports=`(function(){
 S.bld.ger=12; S.bld.hureo=8; S.bld.temple=3; S.bld.healer=4; S.bld.school=5; S.pl=18; S.met=true; S.prof=S.prof||{}; S.prof.name='Тоглогч';
 S.heroes={chinggis:3,subeedei:2,khubilai:4,mukhulai:3,borte:2,khasar:4,boorchu:5,oelun:3,belgutei:6,jochi:2,khukhchu:7,arav:7,harvaach:5,hulan:2,haiyun:3,jelme:1};
 S.hl={chinggis:18,subeedei:12,khubilai:14,mukhulai:15,borte:9,khasar:16,boorchu:20,oelun:10,belgutei:21,jochi:6,khukhchu:11,arav:10,harvaach:4,hulan:3,haiyun:5,jelme:1};
 S.sh={chinggis:9,subeedei:2,khubilai:5,mukhulai:3,khasar:1,boorchu:12,belgutei:6,jochi:4,zev:3,ogodei:6,jelme:0,hulan:1,yesukhei:4};
 S.sl={chinggis:[4,3,2,1],khasar:[3,2,2,1],khubilai:[3,2,1,1],mukhulai:[2,2,1,1],boorchu:[5,4,2,1],belgutei:[4,3,3,1],subeedei:[2,1,1,1]};
 S.hw={chinggis:{sw:5,bw:3,sd:4},khasar:{sw:1,bw:6,sd:2},boorchu:{sw:3,bw:1,sd:2},mukhulai:{sw:2,bw:0,sd:1}};
 S.relics={seal:1,banner2:1,shield:2,horse:1,goldsword:2,drum:1,feather:3,jade:2,dagger:1,pouch:4,horseshoe:2,eagle:1}; S.heq={chinggis:['seal','shield'],khasar:['eagle','feather'],boorchu:['goldsword']};
 S.stn=186; S.res.gold=49160; S.res.alt=2365; S.fsum=2; S.sp=23; S.newH={jelme:1}; S.fsGot=1; S.nt=S.nt||{}; S.nt.f=S.nt.f||{}; S.nt.f.h_end=1;
 S.bal=S.bal||{}; S.bal.hg2={it:[],eq:{},nx:1,nh:{},mig:1,g5:1,ml5:1}; var g=__g2, A=[['sword',4,3],['shield',3,2],['helm',4,1],['armor',5,2],['boots',3,1],['sword',3,2],['armor',3,1],['helm',2,1],['sword',2,1],['sword',2,1],['sword',1,1],['sword',1,1],['shield',1,1],['shield',1,1],['shield',2,1],['helm',1,1],['helm',1,1],['armor',1,1],['armor',2,2],['boots',1,1],['boots',1,1],['boots',2,1],['boots',2,1],['armor',4,1],['shield',4,1],['helm',3,1],['sword',5,1]];
 A.forEach(function(x){ g.New(x[0],x[1],x[2]); }); g.S().eq={chinggis:{sword:1,shield:2,helm:3,armor:4},khasar:{sword:6,armor:7},boorchu:{boots:5}}; g.S().it[0].h='chinggis';
 return 'ok'; })()`;

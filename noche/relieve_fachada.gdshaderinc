// Recrea el paño que quedaba detrás de las barandillas dibujadas originales.
// Sólo se altera la pintura de la barandilla, zócalo de balcón o mirador;
// el cristal, dintel y resto de la fachada conservan su UV original.
uniform bool relieve_arq=true;
vec2 relieve_patch(float panel, vec2 q){
 vec2 p=vec2(125.,37.);
 if(panel==0.)p=vec2(122.,45.);
 if(panel==1.)p=vec2(127.,25.);
 if(panel==2.)p=vec2(4.,39.);
 if(panel==3.)p=vec2(127.,42.);
 if(panel==4.)p=vec2(125.,70.);
 if(panel==7.)p=vec2(101.,78.);
 return p+mod(q*vec2(.71,.81),vec2(13.,29.));
}
vec2 quitar_relieve(vec2 uv_in, out bool sustituido, out bool vidrio_repuesto){
 sustituido=false;
 vidrio_repuesto=false;
 if(!relieve_arq)return uv_in;
 vec2 px=uv_in*vec2(1536.,1024.);
 vec2 q=mod(px,vec2(384.,512.));
 float panel=floor(px.x/384.)+4.*floor(px.y/512.);
 vec2 start=floor(px/vec2(384.,512.))*vec2(384.,512.);
 // Las coordenadas coinciden con la geometría de balcones_3d.gd.
 float top=-1.,bottom=-1.,glass_top=0.,glass_floor=0.;
 if(panel==0.){
  if(q.y>=87. && q.y<=158.){top=87.;bottom=158.;glass_top=48.;glass_floor=83.;}
  else if(q.y>=223. && q.y<=298.){top=223.;bottom=298.;glass_top=185.;glass_floor=219.;}
 }else if(panel==1.){
  if(q.y>=67. && q.y<=127.){top=67.;bottom=127.;glass_top=32.;glass_floor=66.;}
  else if(q.y>=181. && q.y<=243.){top=181.;bottom=243.;glass_top=144.;glass_floor=180.;}
  else if(q.y>=299. && q.y<=360.){top=299.;bottom=360.;glass_top=259.;glass_floor=296.;}
 }else if(panel==2.){
  if(q.y>=73. && q.y<=129.){top=73.;bottom=129.;glass_top=41.;glass_floor=71.;}
  else if(q.y>=187. && q.y<=244.){top=187.;bottom=244.;glass_top=155.;glass_floor=185.;}
  else if(q.y>=301. && q.y<=359.){top=301.;bottom=359.;glass_top=269.;glass_floor=299.;}
 }else if(panel==3.){
  if(q.y>=74. && q.y<=137.){top=74.;bottom=137.;glass_top=44.;glass_floor=72.;}
  else if(q.y>=189. && q.y<=251.){top=189.;bottom=251.;glass_top=157.;glass_floor=187.;}
  else if(q.y>=302. && q.y<=367.){top=302.;bottom=367.;glass_top=270.;glass_floor=300.;}
 }else if(panel==4.){
  if(q.y>=252. && q.y<=337.){top=252.;bottom=337.;glass_top=202.;glass_floor=250.;}
 }else if(panel==7.){
  if(q.x>116. && q.x<273. && q.y>3. && q.y<340.){
   sustituido=true;return (start+relieve_patch(panel,q))/vec2(1536.,1024.);
  }
  if(q.y>=123. && q.y<=179.){top=123.;bottom=179.;glass_top=83.;glass_floor=121.;}
  else if(q.y>=256. && q.y<=321.){top=256.;bottom=321.;glass_top=216.;glass_floor=254.;}
 }
 if(top<0.)return uv_in;
 // Rejillas corridas y barandillas independientes.
 bool rail=false;
 bool inside_window=false;
 if(panel==2. || panel==4.){
  rail=q.x>17. && q.x<367.;
  inside_window=(q.x>48. && q.x<114.) || (q.x>157. && q.x<224.) || (q.x>264. && q.x<335.);
 }else if(panel==7.){
  rail=(q.x>15. && q.x<106.) || (q.x>279. && q.x<371.);
  inside_window=(q.x>42. && q.x<91.) || (q.x>298. && q.x<350.);
 }else{
  rail=(q.x>26. && q.x<123.) || (q.x>146. && q.x<239.) || (q.x>260. && q.x<357.);
  inside_window=(q.x>48. && q.x<104.) || (q.x>165. && q.x<219.) || (q.x>281. && q.x<334.);
 }
 if(!rail)return uv_in;
 sustituido=true;
 if(inside_window && q.y<bottom-19.){
  vidrio_repuesto=true;
  return (start+vec2(q.x,mix(glass_top,glass_floor,smoothstep(top,bottom-19.,q.y))))/vec2(1536.,1024.);
 }
 return (start+relieve_patch(panel,q))/vec2(1536.,1024.);
}

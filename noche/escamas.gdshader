shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D skin : filter_nearest, repeat_enable;
uniform sampler2D palate : filter_nearest, repeat_enable;
uniform sampler2D ivory : filter_nearest, repeat_disable;
uniform sampler2D gloss : filter_nearest, repeat_disable;
uniform vec2 fork_motion;
uniform float flash = 0.0;
varying vec3 world_n;
varying vec3 local_p;
void vertex(){
	if(UV2.x>5.5){
		float tip=UV.y*UV.y;
		VERTEX.z-=fork_motion.x*(VERTEX.z-1.56)*.71;
		VERTEX.y+=tip*fork_motion.y*.28-.17*fork_motion.x*UV.y;
		VERTEX.x*=1.-fork_motion.x*.6+tip*fork_motion.y*.14;
	}
	world_n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	local_p = VERTEX;
}

float noise_at(vec2 p){
	return fract(52.982 * fract(dot(floor(p),vec2(.06711,.005837))));
}

// Preserve the highlights and membranes from the photograph, shift the
// tissue to dried blood colours, and pick out the wet edges of the folds.
vec3 flesh(vec2 p){
	vec3 photo=texture(palate,p).rgb;
	float value=clamp((dot(photo,vec3(.39,.5,.11))-.54)*2.57,0.,1.);
	vec3 tissue=mix(vec3(.070,.009,.027),vec3(.66,.09,.126),value*value);
	return tissue+smoothstep(.85,1.,value)*vec3(.27,.34,.26);
}

// Two reflections from the same cool sky and warm fire as the rim light.
vec3 film(vec3 normal,vec3 eye,float mask,float grain){
	float c=max(0.,dot(normal,normalize(eye+vec3(.76,.44,.49))));
	float w=max(0.,dot(normal,normalize(eye+vec3(-.84,.18,.51))));
	vec3 sheen=vec3(.56,.81,.94)*(.20*pow(c,18.)+.83*pow(c,136.));
	sheen+=vec3(1.,.69,.42)*(.14*pow(w,22.)+.67*pow(w,122.));
	return floor(sheen*mask*(.56+.72*grain)*24.)/24.;
}

// Pixel-sized beads sit in the same UV space as the plates, never in screen space.
vec3 beads(vec2 pixel,vec3 n,vec3 eye){
	vec2 cell=floor(pixel/9.);
	float seed=noise_at(cell);
	vec2 d=mod(pixel,9.)-vec2(2.+floor(seed*5.),2.+floor(noise_at(cell.yx+2.)*5.));
	d.x-=eye.x*.46;
	float r=dot(d,d);
	float a=smoothstep(.71,.91,seed)*(.45+.55*abs(dot(n,eye)));
	return vec3(.55,.78,.85)*a*((1.-step(.5,r))*.92+(1.-step(2.,r))*.17);
}

vec3 water_film(vec3 n,vec3 eye,vec2 pixel,float rib,float v,float grain){
	float across=(pixel.x-120.)/30.;
	float fold=clamp((rib-.12)/.88,0.,1.);
	float row=noise_at(vec2(7.,floor((pixel.y+floor(3.*across*across))/15.)));
	float roll=mix(-.51,.49,fold)+.27*(v-.4)+.09*(grain-.5)+.28*(row-.5);
	vec3 normal=normalize(n+vec3(.16*(row-.5),roll,0.));
	float wet=smoothstep(.12,.22,rib)*(1.-.33*across*across)*(.48+.99*row);
	return film(normal,eye,wet,grain)+beads(pixel,n,eye)*smoothstep(.07,.22,rib);
}

void fragment(){
	vec3 n=world_n;
	float light=.53+.69*max(dot(n,normalize(vec3(-.5,.75,.48))),0.);
	vec3 base=COLOR.rgb;
	vec3 rim=vec3(.095,.35,.37)*max(0.,n.x)+vec3(.79,.18,.04)*max(0.,-n.x);
	float fresnel=pow(1.-abs(dot(normalize(NORMAL),VIEW)),2.);
	vec3 color=base*light+rim*(.065+.935*fresnel);
	vec3 p=floor(local_p*21.)/21.;
	float material=UV2.x;
	if(material>5.5){
		vec2 uv=vec2(abs(UV.x*2.-1.),UV.y);
		vec3 wet=texture(gloss,uv).rgb;
		float wetness=smoothstep(.28,.65,wet.g);
		color=mix(wet*vec3(.85,.48,.72),vec3(.40,.041,.117),smoothstep(.57,1.,uv.y));
		color*=.63+.5*abs(n.y);
		color+=vec3(.83,.47,.45)*wetness;
		color+=vec3(.32,.13,.15)*step(.89,uv.x)*smoothstep(.03,.38,uv.y);
		color+=vec3(.37,.13,.16)*step(.965,abs(n.y))*(1.-uv.y);
	}else if(material>4.5){
		vec2 q=(floor(UV*22.)+.5)/22.;
		float r=length(q);
		float grain=noise_at(q*22.);
		float spokes=noise_at(vec2(57.*atan(q.y,q.x),3.*r));
		float pupil=length(q*vec2(4.05,1.04));
		float lid_shadow=1.-smoothstep(.19,.57,q.y-.27*q.x);
		float iris=1.-smoothstep(.73,.98,r);
		float glint=1.-step(.095,length(vec2(abs(q.x-.26)*.82,q.y-.13)));
		if(local_p.x<0.){
			float milk=texture(palate,q*.55).r;
			color=mix(vec3(.25,.059,.041),vec3(.69,.78,.62),iris);
			color*=.51+.46*milk+.10*grain;
			color=mix(vec3(.16,.29,.26),color,smoothstep(.73,1.16,pupil));
			color+=vec3(.13,.16,.15)*max(0.,1.-r);
		}else{
			color=mix(vec3(.26,.021,.005),vec3(1.,.47,.038),iris);
			color+=vec3(.21,.32,.068)*spokes*(1.-r);
			color*=.89+.19*grain;
			if(pupil<1.04)color=vec3(.023,.009,.011);
		}
		color*=.42+.58*lid_shadow;
		color=mix(color,vec3(1.,.96,.79),glint);
	}else if(material>3.5){
		// Darken the recessed centre of the gullet and leave broken wet rings.
		vec2 q=UV-vec2(.5);
		float r=length(q);
		float d=r+noise_at(UV*70.)*.016;
		float ring=fract(d*14.+texture(palate,UV).r);
		color=flesh(UV)*(.57+.5*ring)*smoothstep(.13,.41,d);
		color+=vec3(.39,.091,.077)*step(.89,ring)*smoothstep(.12,.42,d);
	}else if(material>2.5){
		vec2 q=floor(UV*vec2(48.,80.));
		float line=noise_at(vec2(q.x,floor(q.y*.035)));
		float grain=noise_at(q);
		float v=UV.y;
		vec3 enamel=texture(ivory,vec2(abs(2.*UV.x-1.),v)).rgb;
		vec3 bone=mix(vec3(.50,.37,.22),vec3(.96,.945,.86),smoothstep(.04,.64,v));
		float gum=1.-smoothstep(.10,.29,v-.07*grain-.045*line);
		vec3 tooth=mix(bone,vec3(.32,.058,.044),gum);
		float bevel=.89+.16*dot(n,normalize(vec3(-.65,.16,.74)));
		color=tooth*enamel*bevel*(.84+.13*line+.11*grain);
		color+=vec3(.16,.18,.18)*step(.965,enamel.g)*smoothstep(.2,.52,v);
	}else if(material>1.5){
		vec2 uv=floor(UV*96.)/96.;
		vec3 wet=flesh(uv);
		color=(base*.38+wet*.69)*(.77+.24*light);
		float groove=fract((uv.y+.07*abs(uv.x-.5))*9.);
		color*=.66+.34*smoothstep(.03,.24,groove);
	}else if(UV.y>=0.0 || UV.y< -2.5){
		bool belly=UV.y< -2.5;
		vec2 uv=vec2(UV.x,belly?-UV.y-3.:UV.y);
		vec2 pixel=floor(uv*10.);
		vec3 plate=texture(skin,uv/12.).rgb;
		float grain=noise_at(pixel);
		float v=dot(plate,vec3(.34,.5,.16));
		float scale=clamp(v*1.77,.05,1.);
		vec3 hide=mix(vec3(.027,.036,.058),base*1.35,scale);
		hide+=vec3(.31,.245,.11)*smoothstep(.55,1.,v);
		vec3 wet_light=vec3(0.);
		vec3 eye=normalize(mat3(INV_VIEW_MATRIX)*VIEW);
		if(belly){
			float edge=abs(pixel.x-120.)/30.;
			float rib=fract((pixel.y+floor(3.*edge*edge))/15.);
			hide=base*(rib<.13?.2:(rib<.24?1.12:.52+rib*.49))*(.71+.51*v);
			hide*=vec3(.81,.86,.84)*(1.-edge*.47);
			wet_light=water_film(normalize(n),eye,pixel,rib,v,grain);
		}else if(UV2.y>.5){
			// A rounded reflection over the faceted skull, broken at scale edges.
			vec3 dome=normalize(vec3(p.x*.62,(p.y-.18)*1.32,(p.z-.32)*.37));
			vec3 outward=mat3(MODEL_MATRIX)*dome;
			vec3 facet=n*sign(dot(n,outward));
			vec3 bumps=vec3(.27*(v-.34),.16*(grain-.5),0.);
			vec3 shell=normalize(mix(outward,facet,.35)+bumps);
			float mask=.24+.91*smoothstep(.12,.49,v);
			hide*=vec3(.84,.9,.93);
			// A long skylight glances across the brow as the head pitches.
			vec3 reflected=reflect(-eye,shell);
			float sky=1.-smoothstep(.015,.23,abs(reflected.y-.87));
			float ripple=sky*mask*(.38+.62*grain)*smoothstep(.09,.38,p.y);
			wet_light=film(shell,eye,mask,grain)*1.22+beads(pixel,shell,eye)*.64;
			wet_light+=vec3(.49,.77,.88)*floor(ripple*11.)/17.;
		}
		float lesion=10.;
		vec2 cut=uv;
		if(material>.5){
			// Wound on the flank continues across the adjoining belly panel.
			vec2 a=(uv-vec2(8.9,25.3))*vec2(.74,.29);
			a.x+=.39*a.y;
			vec2 b=(uv-vec2(14.86,14.4))*vec2(.88,.52);
			lesion=min(length(a),length(b));
			lesion=min(lesion,length((uv-vec2(6.7,30.2))*vec2(1.7,.93)));
		}else if(p.x<-.2 && p.y>-.51 && p.z>-.85 && p.y<2.){
			cut=p.zy*1.85;
			vec2 a=(p.zy-vec2(1.13,.37))*vec2(.89,1.66);
			a.y+=a.x*.58;
			lesion=length(a);
			lesion=min(lesion,length(vec2((p.z-2.51+.46*p.y)*5.5,(p.y-.65)*1.13)));
			lesion+=max(0.,-.27-p.y)*3.+max(0.,p.y-1.024)*2.1;
		}
		float rot=lesion+grain*.14+v*.31+noise_at(cut*3.)*.28;
		hide*=.79+.31*noise_at(pixel*.18);
		color=hide*light+rim*(.06+.88*fresnel)+wet_light*smoothstep(1.46,1.58,rot);
		if(rot<1.46){
			vec3 exposed=flesh(cut*.47);
			float rib=fract((cut.y+cut.x*.38)*1.36);
			if(material>.5 && rib<.23 && rot<1.06)exposed=mix(vec3(.39,.19,.085),vec3(.93,.73,.47),rib*4.);
			if(rot<1.14)color=exposed*(.64+.47*grain);
			else if(rot<1.30)color=vec3(.16,.027,.025)*(.41+v);
			else color*=vec3(1.5,.75,.42);
		}
	}else if(UV.y< -1.5) color=base*1.55;
	ALBEDO=mix(color,vec3(1.,.24,.11),flash);
}

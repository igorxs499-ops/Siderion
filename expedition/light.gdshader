shader_type canvas_item;
render_mode unshaded;
uniform vec2 extent;
uniform vec2 window_center;
uniform vec4 atmosphere : source_color;
uniform float storm;
uniform float phase;
uniform bool interior;
uniform bool underground;
uniform bool reduce;
void fragment(){
	vec2 p = UV;
	vec2 world = (floor((p-.5)*extent*.5)*2.0+window_center);
	float edge = smoothstep(.22,.79,length((p-.5)*vec2(1.,.86)));
	float band = abs(fract((world.x-world.y*.26)/214.)-.5);
	float bars = smoothstep(.20,.43,band);
	float wave = reduce?0.:sin(phase*.11)*.035;
	float lit = (interior?bars:0.45) * (1.-smoothstep(160.,790.,world.y));
	vec3 shadow = vec3(.002,.013,.046);
	float fog = 0.;
	if(storm>0.){
		fog = storm*(.23+.13*sin(world.y*.063+world.x*.01+phase*2.)+.08*cos(world.y*.15+phase));
	}
	float depth = clamp(.13+edge*.52-lit*.23+wave+(underground?.22:0.),0.,.83);
	vec3 illumination = mix(shadow,atmosphere.rgb,clamp(lit+fog,0.,1.));
	COLOR = vec4(illumination,clamp(depth+lit*.14+fog,0.,.88));
}

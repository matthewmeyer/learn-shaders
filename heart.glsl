#ifdef GL_ES
precision mediump float;
#endif

uniform vec2 u_resolution;
uniform vec2 u_mouse;
uniform float u_time;


float dot2( in vec2 v ) { return dot(v,v); }

float sdHeart( in vec2 p, in float s)
{
    p.x = abs(p.x);
    p.y += 0.5 * s;
    p = p / s;

    if( p.y+p.x>1.0 )
        return sqrt(dot2(p-vec2(0.25,0.75))) - sqrt(2.0)/4.0;
    return sqrt(min(dot2(p-vec2(0.00,1.00)),
                    dot2(p-0.5*max(p.x+p.y,0.0)))) * sign(p.x-p.y);
}


void main(){
    vec2 st = gl_FragCoord.xy/u_resolution.xy;
    st.x *= u_resolution.x/u_resolution.y;
    vec3 color = vec3(0.7804, 0.1294, 0.1294);
    // Remap the space to -1. to 1.
    st = st * 2. - 1.;

    float d = sdHeart(st, 1.);
    //d = fract(d*10.0);
    color *= 1.-step(0., d);

    gl_FragColor = vec4(color,1.0);
}

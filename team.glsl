#ifdef GL_ES
precision mediump float;
#endif

#define TAU 6.28318530718
#define PI 3.14159265359

uniform vec2 u_resolution;
uniform vec2 u_mouse;
uniform float u_time;

vec3 addRectSmooth(vec2 st, vec3 color, float w, float h, float edge){
    vec2 border = vec2(1.0-w,1.0-h) / 2.0;

    vec2 bl = smoothstep(border, border + edge, st);       // bottom-left
    vec2 tr = smoothstep(border, border + edge, 1.0-st);   // top-right
    color = vec3(bl.x * bl.y * tr.x * tr.y);

    return color;
}

vec3 addRectBox(vec2 st, vec3 color, float w, float h, float border, float edge){
    vec2 bound = vec2(1.0-w,1.0-h) / 2.0;
    vec2 boundInner = vec2(1.0-w+border,1.0-h+border) / 2.0;

    vec2 bl = smoothstep(bound, bound + edge, st);       // bottom-left
    vec2 tr = smoothstep(bound, bound + edge, 1.0-st);   // top-right
    vec2 blI = smoothstep(boundInner, boundInner + edge, st);       // bottom-left
    vec2 trI = smoothstep(boundInner, boundInner + edge, 1.0-st);   // top-right

    
    vec3 colorB = vec3(bl.x * bl.y * tr.x * tr.y );
    vec3 colorS = vec3(blI.x * blI.y * trI.x * trI.y);

    return colorB - colorS;
}

float circleSDF(vec2 center, float radius, vec2 st){
    float d = distance(center,st);
    return 1.0 - smoothstep(radius-0.01,radius+0.01,d);
}

float circleSDFG(vec2 center, float radius, vec2 st){
    float d = distance(center,st);
    return clamp( (radius - d)/0.01, 0.0, 1.0);
}

void main(){
    vec2 st = gl_FragCoord.xy/u_resolution.xy;
    float aspect = u_resolution.x/u_resolution.y;
    st.x *= aspect;
    float a = 0.;

    vec2 diameter = vec2(0.3);
    diameter.x *= aspect;

    st = st * 2.0 - 1.0;

    a = a + u_time;


    // Extracted method
    gl_FragColor = clamp(gl_FragColor + 
        vec4(0.9137, 0.0627, 0.0627, 1.0) * 
        circleSDF(vec2(cos(a), sin(a)) * diameter, 0.4, st), 0.0, 1.0);;
    gl_FragColor = clamp(gl_FragColor + 
        vec4(0.0314, 0.9804, 0.2706, 1.0) * 
        circleSDF(vec2(cos(a+TAU/3.), sin(a+TAU/3.)) * diameter, 0.4, st), 0.0, 1.0);;
    gl_FragColor = clamp(gl_FragColor + 
        vec4(0.1098, 0.0118, 0.9804, 1.0) * 
        circleSDF(vec2(cos(a+TAU/3.*2.), sin(a+TAU/3.*2.)) * diameter, 0.4, st), 0.0, 1.0);;
}


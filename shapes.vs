#ifdef GL_ES
precision mediump float;
#endif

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

vec3 addRectFloor(vec2 st, vec3 color, float w, float h){
    vec2 border = vec2(1.0+w,1.0+h) / 2.0;

    vec2 bl = floor(st - border);
    vec2 tr = floor(st + border);

    return vec3(bl.x * bl.y * tr.x * tr.y);
}

void main(){
    vec2 st = gl_FragCoord.xy/u_resolution.xy;
    vec3 color = vec3(0.0);

    // Extracted method
    color = addRectBox(st, color, 0.5, 0.5, 0.05, 0.01);

    gl_FragColor = vec4(color,1.0);
}


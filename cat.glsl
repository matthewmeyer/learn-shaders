#ifdef GL_ES
precision mediump float;
#endif

uniform vec2 u_resolution;
uniform vec2 u_mouse;
uniform float u_time;

// Distance function for a circle
float sdCircle(vec2 p, float r) {
    return length(p) - r;
}

// Distance function for an ellipse
float sdEllipse(vec2 p, vec2 ab) {
    p = abs(p);
    if (p.x > p.y) {
        p = p.yx;
        ab = ab.yx;
    }
    float l = ab.y * ab.y - ab.x * ab.x;
    float m = ab.x * p.x / l;
    float m2 = m * m;
    float n = ab.y * p.y / l;
    float n2 = n * n;
    float c = (m2 + n2 - 1.0) / 3.0;
    float c3 = c * c * c;
    float q = c3 + m2 * n2 * 2.0;
    float d = c3 + m2 * n2;
    float g = m + m * n2;
    float co;
    if (d < 0.0) {
        float h = acos(q / c3) / 3.0;
        float s = cos(h);
        float t = sin(h) * sqrt(3.0);
        float rx = sqrt(-c * (s + t + 2.0) + m2);
        float ry = sqrt(-c * (s - t + 2.0) + m2);
        co = (ry + sign(l) * rx + abs(g) / (rx * ry) - m) / 2.0;
    } else {
        float h = 2.0 * m * n * sqrt(d);
        float s = sign(q + h) * pow(abs(q + h), 1.0 / 3.0);
        float u = sign(q - h) * pow(abs(q - h), 1.0 / 3.0);
        float rx = -s - u - c * 4.0 + 2.0 * m2;
        float ry = (s - u) * sqrt(3.0);
        float rm = sqrt(rx * rx + ry * ry);
        co = (ry / sqrt(rm - rx) + 2.0 * g / rm - m) / 2.0;
    }
    vec2 r = ab * vec2(co, sqrt(1.0 - co * co));
    return length(r - p) * sign(p.y - r.y);
}

// Distance function for a triangle
float sdTriangle(vec2 p, vec2 p0, vec2 p1, vec2 p2) {
    vec2 e0 = p1 - p0;
    vec2 e1 = p2 - p1;
    vec2 e2 = p0 - p2;
    vec2 v0 = p - p0;
    vec2 v1 = p - p1;
    vec2 v2 = p - p2;
    vec2 pq0 = v0 - e0 * clamp(dot(v0, e0) / dot(e0, e0), 0.0, 1.0);
    vec2 pq1 = v1 - e1 * clamp(dot(v1, e1) / dot(e1, e1), 0.0, 1.0);
    vec2 pq2 = v2 - e2 * clamp(dot(v2, e2) / dot(e2, e2), 0.0, 1.0);
    float s = sign(e0.x * e2.y - e0.y * e2.x);
    vec2 d = min(min(vec2(dot(pq0, pq0), s * (v0.x * e0.y - v0.y * e0.x)),
                    vec2(dot(pq1, pq1), s * (v1.x * e1.y - v1.y * e1.x))),
                vec2(dot(pq2, pq2), s * (v2.x * e2.y - v2.y * e2.x)));
    return -sqrt(d.x) * sign(d.y);
}

// Smooth minimum function for blending shapes
float smin(float a, float b, float k) {
    float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
    return mix(b, a, h) - k * h * (1.0 - h);
}

// Rotation matrix
mat2 rotate(float angle) {
    float c = cos(angle);
    float s = sin(angle);
    return mat2(c, -s, s, c);
}

// Cat SDF function
float catSDF(vec2 p) {
    float cat = 1000.0;
    
    // Cat head (main circle)
    float head = sdCircle(p - vec2(0.0, 0.1), 0.25);
    cat = min(cat, head);
    
    // Cat body (ellipse)
    float body = sdEllipse(p - vec2(0.0, -0.35), vec2(0.18, 0.3));
    cat = smin(cat, body, 0.1);
    
    // Cat ears (triangles)
    vec2 earLeft = p - vec2(-0.15, 0.28);
    vec2 earRight = p - vec2(0.15, 0.28);
    
    float leftEar = sdTriangle(earLeft, vec2(-0.08, -0.05), vec2(0.08, -0.05), vec2(0.0, 0.15));
    float rightEar = sdTriangle(earRight, vec2(-0.08, -0.05), vec2(0.08, -0.05), vec2(0.0, 0.15));
    
    cat = smin(cat, leftEar, 0.05);
    cat = smin(cat, rightEar, 0.05);
    
    // Inner ears (smaller triangles)
    float leftInnerEar = sdTriangle(earLeft, vec2(-0.04, -0.02), vec2(0.04, -0.02), vec2(0.0, 0.08));
    float rightInnerEar = sdTriangle(earRight, vec2(-0.04, -0.02), vec2(0.04, -0.02), vec2(0.0, 0.08));
    
    // Cat legs (small circles)
    float leg1 = sdCircle(p - vec2(-0.12, -0.62), 0.06);
    float leg2 = sdCircle(p - vec2(-0.04, -0.62), 0.06);
    float leg3 = sdCircle(p - vec2(0.04, -0.62), 0.06);
    float leg4 = sdCircle(p - vec2(0.12, -0.62), 0.06);
    
    cat = smin(cat, leg1, 0.03);
    cat = smin(cat, leg2, 0.03);
    cat = smin(cat, leg3, 0.03);
    cat = smin(cat, leg4, 0.03);
    
    // Cat tail (curved using multiple circles) - animated
    vec2 tailStart = p - vec2(0.15, -0.35); // Start closer to body
    float tailAngle = sin(u_time * 3.0) * 0.5; // More visible animation
    
    for (int i = 0; i < 6; i++) {
        float t = float(i) / 5.0;
        // Create a curved path for the tail
        vec2 tailOffset = vec2(t * 0.25, -t * 0.15 - t * t * 0.1);
        
        // Apply rotation around the tail base
        float segmentAngle = tailAngle * (t + 0.5);
        mat2 tailRotation = rotate(segmentAngle);
        tailOffset = tailRotation * tailOffset;
        
        vec2 tailPos = tailStart + tailOffset;
        float tailRadius = 0.05 - t * 0.015; // Gradually smaller segments
        float tailSegment = sdCircle(tailPos, tailRadius);
        cat = smin(cat, tailSegment, 0.03);
    }
    
    return cat;
}

// Cat features SDF (eyes, nose, mouth)
float catFeaturesSDF(vec2 p) {
    float features = 1000.0;
    
    // Eyes
    float leftEye = sdCircle(p - vec2(-0.08, 0.15), 0.03);
    float rightEye = sdCircle(p - vec2(0.08, 0.15), 0.03);
    
    // Eye pupils
    float leftPupil = sdCircle(p - vec2(-0.08, 0.15), 0.015);
    float rightPupil = sdCircle(p - vec2(0.08, 0.15), 0.015);
    
    // Nose (small triangle)
    float nose = sdTriangle(p - vec2(0.0, 0.08), vec2(-0.02, 0.02), vec2(0.02, 0.02), vec2(0.0, -0.02));
    
    // Mouth (small arc using ellipse)
    float mouth = sdEllipse(p - vec2(0.0, 0.04), vec2(0.04, 0.02));
    
    features = min(features, leftEye);
    features = min(features, rightEye);
    features = min(features, nose);
    features = min(features, mouth);
    
    return features;
}

// Whiskers SDF
float whiskersSDF(vec2 p) {
    float whiskers = 1000.0;
    
    // Left whiskers
    vec2 leftWhisker1 = p - vec2(-0.25, 0.1);
    vec2 leftWhisker2 = p - vec2(-0.25, 0.08);
    vec2 leftWhisker3 = p - vec2(-0.25, 0.06);
    
    // Right whiskers
    vec2 rightWhisker1 = p - vec2(0.25, 0.1);
    vec2 rightWhisker2 = p - vec2(0.25, 0.08);
    vec2 rightWhisker3 = p - vec2(0.25, 0.06);
    
    // Simple line approximation using very thin ellipses
    float w1 = sdEllipse(leftWhisker1, vec2(0.08, 0.002));
    float w2 = sdEllipse(leftWhisker2, vec2(0.08, 0.002));
    float w3 = sdEllipse(leftWhisker3, vec2(0.08, 0.002));
    float w4 = sdEllipse(rightWhisker1, vec2(0.08, 0.002));
    float w5 = sdEllipse(rightWhisker2, vec2(0.08, 0.002));
    float w6 = sdEllipse(rightWhisker3, vec2(0.08, 0.002));
    
    whiskers = min(whiskers, w1);
    whiskers = min(whiskers, w2);
    whiskers = min(whiskers, w3);
    whiskers = min(whiskers, w4);
    whiskers = min(whiskers, w5);
    whiskers = min(whiskers, w6);
    
    return whiskers;
}

// Calculate normal from SDF using gradient
vec3 calculateNormal(vec2 p) {
    float eps = 0.001;
    float centerDist = catSDF(p);
    vec2 gradient = vec2(
        catSDF(p + vec2(eps, 0.0)) - centerDist,
        catSDF(p + vec2(0.0, eps)) - centerDist
    );
    return normalize(vec3(gradient, sqrt(1.0 - dot(gradient, gradient))));
}

// Lighting calculation
vec3 calculateLighting(vec3 pos, vec3 normal, vec3 baseColor) {
    // Light properties
    vec3 lightDir = normalize(vec3(0.5, 0.8, 1.0)); // Light coming from top-right-front
    vec3 lightColor = vec3(1.0, 0.95, 0.8); // Warm white light
    vec3 viewDir = vec3(0.0, 0.0, 1.0); // Camera looking down -z axis
    
    // Ambient light
    vec3 ambient = 0.3 * baseColor;
    
    // Diffuse lighting
    float diff = max(dot(normal, lightDir), 0.0);
    vec3 diffuse = diff * lightColor * baseColor;
    
    // Specular lighting (Blinn-Phong)
    vec3 halfwayDir = normalize(lightDir + viewDir);
    float spec = pow(max(dot(normal, halfwayDir), 0.0), 32.0);
    vec3 specular = spec * lightColor * 0.5;
    
    // Rim lighting for volume
    float rim = 1.0 - max(dot(normal, viewDir), 0.0);
    rim = smoothstep(0.6, 1.0, rim);
    vec3 rimLight = rim * vec3(0.3, 0.4, 0.6) * 0.5;
    
    // Subsurface scattering approximation
    float subsurface = max(0.0, dot(-lightDir, normal)) * 0.3;
    vec3 subsurfaceColor = subsurface * vec3(0.8, 0.4, 0.2) * baseColor;
    
    return ambient + diffuse + specular + rimLight + subsurfaceColor;
}

void main() {
    vec2 st = gl_FragCoord.xy / u_resolution.xy;
    st = (st - 0.5) * 2.0; // Center and scale to -1 to 1
    st.x *= u_resolution.x / u_resolution.y; // Correct aspect ratio
    
    vec3 backgroundColor = vec3(0.1, 0.15, 0.25); // Darker background for better contrast
    vec3 color = backgroundColor;
    
    // Get distance to cat
    float catDist = catSDF(st);
    float featuresDist = catFeaturesSDF(st);
    float whiskersDist = whiskersSDF(st);
    
    // Only calculate lighting if we're inside the cat shape
    if (catDist < 0.0) {
        // Calculate normal for lighting
        vec3 normal = calculateNormal(st);
        vec3 pos = vec3(st, 0.0);
        
        // Base cat color (orange/brown)
        vec3 baseColor = vec3(0.9, 0.6, 0.3);
        
        // Check for inner ears
        vec2 earLeftInner = st - vec2(-0.15, 0.28);
        vec2 earRightInner = st - vec2(0.15, 0.28);
        float leftInnerEar = sdTriangle(earLeftInner, vec2(-0.04, -0.02), vec2(0.04, -0.02), vec2(0.0, 0.08));
        float rightInnerEar = sdTriangle(earRightInner, vec2(-0.04, -0.02), vec2(0.04, -0.02), vec2(0.0, 0.08));
        
        if (leftInnerEar < 0.0 || rightInnerEar < 0.0) {
            baseColor = vec3(1.0, 0.7, 0.8); // Pink inner ears
        }
        
        // Apply lighting to get final color
        color = calculateLighting(pos, normal, baseColor);
        
        // Add depth-based darkening for volume
        float depth = smoothstep(-0.05, -0.15, catDist);
        color = mix(color, color * 0.6, depth * 0.4);
    }
    
    // Features (eyes, nose, mouth) - keep them dark but add slight lighting
    if (featuresDist < 0.0) {
        vec3 normal = calculateNormal(st);
        vec3 pos = vec3(st, 0.0);
        vec3 darkColor = vec3(0.1, 0.1, 0.1);
        color = calculateLighting(pos, normal, darkColor) * 0.5; // Dimmer lighting for features
    }
    
    // Eye highlights - bright white spots
    float leftEyeHighlight = sdCircle(st - vec2(-0.085, 0.155), 0.008);
    float rightEyeHighlight = sdCircle(st - vec2(0.085, 0.155), 0.008);
    if (leftEyeHighlight < 0.0 || rightEyeHighlight < 0.0) {
        color = vec3(1.0, 1.0, 1.0); // Pure white highlights
    }
    
    // Whiskers with subtle lighting
    if (whiskersDist < 0.0) {
        vec3 normal = calculateNormal(st);
        vec3 pos = vec3(st, 0.0);
        vec3 whiskerColor = vec3(0.2, 0.2, 0.2);
        color = calculateLighting(pos, normal, whiskerColor) * 0.7;
    }
    
    // Add atmospheric perspective and soft shadows
    float distanceFromCenter = length(st);
    float atmosphere = smoothstep(1.5, 0.5, distanceFromCenter);
    color = mix(backgroundColor, color, atmosphere);
    
    // Add soft ambient occlusion
    if (catDist < 0.05) {
        float ao = smoothstep(0.0, 0.05, catDist);
        color = mix(color * 0.5, color, ao);
    }
    
    gl_FragColor = vec4(color, 1.0);
}

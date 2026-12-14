// Sodium override for fm (fog machine).
// Sodium draws terrain chunks with its own shaders, which pull fog from
// sodium:fog.glsl instead of minecraft:fog.glsl. Keep the API identical to
// Sodium's own file and only swap out the fog curve.

const int FOG_SHAPE_SPHERICAL = 0;
const int FOG_SHAPE_CYLINDRICAL = 1;

// overwriting default linear fog (same curve as minecraft:fog.glsl)
float linear_fog_value(float vertexDistance, float fogStart, float fogEnd) {
    float chunksValue = clamp(fogEnd / 16.0, 2.0, 32.0);
    float startMultiplier = mix(0.2, 0.001, (chunksValue - 16.0) / (32.0 - 2.0));
    float customFogStart = fogStart * startMultiplier;
    float linearFog = smoothstep(customFogStart, fogEnd, vertexDistance);
    return clamp(pow(linearFog, 0.45), 0.0, 1.0);
}

float total_fog_value(float sphericalVertexDistance, float cylindricalVertexDistance, float environmentalStart, float environmantalEnd, float renderDistanceStart, float renderDistanceEnd) {
    return max(linear_fog_value(sphericalVertexDistance, environmentalStart, environmantalEnd), linear_fog_value(cylindricalVertexDistance, renderDistanceStart, renderDistanceEnd));
}

vec4 _linearFog(vec4 fragColor, vec2 fragDistance, vec4 fogColor, vec2 environmentFog, vec2 renderFog, float fadeFactor) {
    #ifdef USE_FOG
    float fogValue = max(1.0 - fadeFactor, total_fog_value(fragDistance.y, fragDistance.x, environmentFog.x, environmentFog.y, renderFog.x, renderFog.y));
    return vec4(mix(fragColor.rgb, fogColor.rgb, fogValue * fogColor.a), fragColor.a);
    #else
    return fragColor;
    #endif
}

vec2 getFragDistance(vec3 position) {
    return vec2(max(length(position.xz), abs(position.y)), length(position));
}

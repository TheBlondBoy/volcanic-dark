#version 330
#extension GL_ARB_separate_shader_objects : require

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
#include <minecraft:fog.glsl>
#endif

#include <minecraft:dynamictransforms.glsl>
#include <minecraft:oit.glsl>

uniform sampler2D Sampler0;

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
layout(location = 0) in float sphericalVertexDistance;
layout(location = 1) in float cylindricalVertexDistance;
#endif

layout(location = 2) in vec4 vertexColor;
layout(location = 3) in vec2 texCoord0;

#ifndef OIT_ALPHA_ONLY
layout(location = 0) out vec4 fragColor;
#endif

vec4 calculateFinalColor(vec4 color) {
    #ifdef OIT_ACCUMULATE
    color = sampleColorForAccumulation(color);
    #endif

    #if !defined(IS_SEE_THROUGH) && !defined(IS_GUI)

    #ifdef OIT_ACCUMULATE
    vec4 fogColor = vec4(FogColor.rgb * color.a, FogColor.a);
    #else
    vec4 fogColor = FogColor;
    #endif

    color = apply_fog(color, sphericalVertexDistance, cylindricalVertexDistance, FogEnvironmentalStart, FogEnvironmentalEnd, FogRenderDistanceStart, FogRenderDistanceEnd, fogColor);
    #endif

    return color;
}

void main() {
    #ifdef IS_GRAYSCALE
    vec4 texColor = texture(Sampler0, texCoord0).rrrr;
    #else
    vec4 texColor = texture(Sampler0, texCoord0);

    #endif

    vec4 color = texColor * vertexColor * ColorModulator;

    if (color.a < 0.1) {
        discard;
    }
    
    if(color.rgb == vec3(0.2509803921568627)) {
        color.rgb = vec3(1.0);
    }

    if(color.r == 0.5019607843137255 && color.g == 1.0 && color.b == 0.1254901960784314){
        color = vec4(1, 1, 1, color.a);
    }

    if(color.r == 0.1254901960784314 && color.g == 0.2470588235294118 && color.b == 0.0313725490196078){
        color = vec4(0.17, 0.15, 0.25, color.a);
    }

    if(color.r == 0.2509803921568627 && color.g == 0.4980392156862745 && color.b == 0.0627450980392157){
        color = vec4(0.47, 0.47, 0.58, color.a);
    }

    if(color.r == 0.0627450980392157 && color.g == 0.1215686274509804 && color.b == 0.0156862745098039){
        color = vec4(0.17, 0.15, 0.25, color.a);
    }


    #ifdef OIT_ALPHA_ONLY
    executeAlphaOnlyPhase(gl_FragCoord.z, color.a);
    #else
    fragColor = calculateFinalColor(color);
    #endif
}

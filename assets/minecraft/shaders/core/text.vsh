#version 330
#extension GL_ARB_separate_shader_objects : require

// 26.2 将全部文字渲染统一到 core/text。
// 本文件以 26.2 原版 text.vsh 为基底，仅对带明确标记的 BetterTitle GUI 文字解码。
#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
#include <minecraft:fog.glsl>
#include <minecraft:sample_lightmap.glsl>
#endif

#include <minecraft:dynamictransforms.glsl>
#include <minecraft:projection.glsl>

layout(location = 0) in vec3 Position;
layout(location = 1) in vec4 Color;
layout(location = 2) in vec2 UV0;
#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
layout(location = 3) in ivec2 UV2;
#endif

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
uniform sampler2D Sampler2;
layout(location = 0) out float sphericalVertexDistance;
layout(location = 1) out float cylindricalVertexDistance;
#endif

layout(location = 2) out vec4 vertexColor;
layout(location = 3) out vec2 texCoord0;

void main() {
#if defined(IS_GUI)
    // y_displace adds a signed marker outside ordinary GUI coordinates.
    // Its inverse removes the same marker after each HUD part. Never apply
    // the 1500px modulo to tooltips, menus, chat, or other ordinary text.
    const float HUD_MARKER = 60000.0;
    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);
    vec2 guiPixel = vec2(ProjMat[0][0], -ProjMat[1][1]);
    float guiWidth = 2.0 / guiPixel.x;
    // Mods may draw in a translated/scaled coordinate system. A large raw X
    // is not proof of a HUD marker: preserve anything visible after the vanilla
    // transform. GUI ModelView transforms with X/Y translation, rotation or
    // scale are not part of the BetterTitle displacement protocol either.
    bool vanillaVisibleX = abs(gl_Position.x) <= abs(gl_Position.w);
    bool hudTransform =
        all(lessThan(abs(ModelViewMat[0].xy - vec2(1.0, 0.0)), vec2(0.00001))) &&
        all(lessThan(abs(ModelViewMat[1].xy - vec2(0.0, 1.0)), vec2(0.00001))) &&
        all(lessThan(abs(ModelViewMat[2].xy), vec2(0.00001))) &&
        all(lessThan(abs(ModelViewMat[3].xy), vec2(0.00001)));
    bool hasHudAdvance = Position.x < -HUD_MARKER * 0.5 ||
        Position.x > max(guiWidth + 750.0, HUD_MARKER * 0.5);
    bool isBetterTitle = hasHudAdvance && hudTransform && !vanillaVisibleX;
    if (isBetterTitle) {
        vec2 titlePos = vec2(1.0, 63.2 * guiPixel.y);
        vec2 origins[10] = vec2[10](
            titlePos,
            vec2(1.0, 2.0),
            vec2(1.0, 0.0),
            vec2(0.0, 1.0),
            vec2(2.0, 1.0),
            vec2(0.0, 2.0),
            vec2(2.0, 2.0),
            vec2(0.0, 0.0),
            vec2(2.0, 0.0),
            vec2(1.0, 1.0)
        );

        vec2 decodedPosition = Position.xy;
        decodedPosition.x -= sign(Position.x) * HUD_MARKER;
        decodedPosition += vec2(750.0);
        int originIndex = int(mod(floor(decodedPosition.x / 1500.0), 10.0));
        decodedPosition.y -= 0.5 * floor(decodedPosition.x / 15000.0);
        decodedPosition.x = mod(decodedPosition.x, 1500.0);
        decodedPosition -= vec2(750.0);

        gl_Position = ProjMat * ModelViewMat * vec4(decodedPosition, Position.z, 1.0);
        gl_Position.xy += origins[originIndex] - titlePos;
    }

#else
    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);
#endif

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
    sphericalVertexDistance = fog_spherical_distance(Position);
    cylindricalVertexDistance = fog_cylindrical_distance(Position);
    vertexColor = Color * sample_lightmap(Sampler2, UV2);
#else
    vertexColor = Color;
#endif
    texCoord0 = UV0;
}

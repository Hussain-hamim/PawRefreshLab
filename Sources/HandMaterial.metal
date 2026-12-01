#include <metal_stdlib>
using namespace metal;

// sRGB measurements across the lit forearm and palm in the open-hand pose.
[[ stitchable ]] half4 handMaterial(float2 p, float center, float swing, float wrist) {
    constexpr float3 swatches[] = {
        float3(229,186,187), float3(239,200,200), float3(246,209,209), float3(250,222,220), float3(250,215,213), float3(241,200,199), float3(226,181,183),
        float3(229,171,171), float3(237,188,186), float3(245,197,195), float3(251,214,213), float3(249,205,202), float3(239,186,185), float3(227,164,166),
        float3(225,163,164), float3(234,179,177), float3(239,188,186), float3(245,201,199), float3(243,195,193), float3(235,179,178), float3(224,159,162),
        float3(221,157,159), float3(230,173,172), float3(236,181,181), float3(239,191,189), float3(241,192,191), float3(233,178,177), float3(224,161,163),
        float3(205,135,139), float3(215,151,153), float3(220,159,160), float3(222,166,165), float3(224,168,167), float3(221,159,160), float3(211,146,148),
        float3(186,111,119), float3(194,126,127), float3(204,140,142), float3(205,146,146), float3(209,150,150), float3(208,146,147), float3(196,130,133),
        float3(180,124,125), float3(174,102,107), float3(185,116,119), float3(190,127,129), float3(198,137,137), float3(204,146,146), float3(204,141,142),
        float3(177,118,119), float3(171,104,108), float3(180,111,116), float3(181,113,116), float3(184,115,119), float3(205,145,145), float3(209,153,157)
    };
    float height = max(1.0, wrist + 34.0);
    float v = saturate(p.y / height);
    float axis = center + swing * smoothstep(-0.24, 1.12, v);
    float u = saturate((p.x - axis) / 67.0 + 0.5) * 6.0;
    constexpr float levels[] = {0, .18, .36, .54, .70, .83, .95, 1};
    int row = 0;
    for (int i = 1; i < 7; ++i) { if (v >= levels[i]) row = i; }
    int col = min(int(u), 5);
    int k = 7 * row + col;
    float3 upper = mix(swatches[k], swatches[k+1], u-col);
    float3 lower = mix(swatches[k+7], swatches[k+8], u-col);
    float3 rgb = mix(upper, lower, smoothstep(levels[row], levels[row+1], v)) / 255.0;
    return half4(half3(rgb), 1);
}

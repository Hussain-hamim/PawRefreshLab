#include <metal_stdlib>
#include <SwiftUI/SwiftUI.h>
using namespace metal;

[[ stitchable ]] half4 clothTug(float2 position, SwiftUI::Layer layer, float2 pinch, float2 sourceShift, float strength, float2 size) {
    float2 delta = position - pinch;
    float radius = length(delta);
    float angle = atan2(delta.x, delta.y + 24.0);
    float verticalEnvelope = exp(-max(delta.y, 0.0) / 185.0)
        * exp(-max(-delta.y, 0.0) / 36.0);
    float envelope = verticalEnvelope * exp(-abs(delta.x) / 260.0);

    // Unevenly spaced folds start at the grip and curve out toward the edges.
    constexpr float directions[] = {-1.91, -1.38, -0.94, -0.53, -0.14, 0.23, 0.62, 1.07, 1.56, 2.09};
    float shade = 0.0;
    float relief = 0.0;
    for (int index = 0; index < 10; ++index) {
        float direction = directions[index];
        float bend = sin(radius / 117.0 + float(index) * 1.7) * 0.068;
        float width = 0.15 + 0.045 * sin(float(index) * 2.0);
        float ridge = (angle - direction - bend) / width;
        float highlight = exp(-ridge * ridge * 2.5);
        float trough = exp(-(ridge + 0.73) * (ridge + 0.73) * 4.0);
        float fan = smoothstep(7.0, 40.0, radius)
            * (1.0 - smoothstep(112.0 + abs(direction) * 34.0,
                                270.0 + abs(direction) * 25.0, radius));
        shade += (highlight * 0.066 - trough * 0.22) * fan;
        relief += (highlight - trough * 0.35) * fan;
    }

    // Pull the texture toward the pinch while keeping the tall menu below it readable.
    // Inverse-map the entire sheet into the pinched pose. Attenuate strain
    // toward the bottom hem and keep sampling inside the content at both edges.
    float depth = saturate(max(delta.y, 0.0) / max(size.y - pinch.y, 1.0));
    float strain = pow(1.0 - depth, 1.7) * exp(-max(-delta.y, 0.0) / 42.0);
    float edge = saturate(1.0 - abs(delta.x) / (size.x * 0.5));
    float gather = exp(-abs(delta.x) / (size.x * 0.42));
    float2 displacement = float2(delta.x * 0.49 * edge,
                                 86.0 * gather + relief * 11.0 * envelope) * strain;
    // Inside the grip every pixel travels with the fingers. Outside it the
    // displacement blends into the existing sheet deformation and card rebound.
    float lock = exp(-pow(max(0.0, radius - 11.0) / 88.0, 2.0));
    displacement = mix(displacement, sourceShift, lock);
    half4 pixel = layer.sample(position + displacement * strength);
    float ambient = -0.075 * exp(-(radius * radius) / 1150.0);
    return half4(pixel.rgb * half(1.0 + (shade * envelope + ambient) * strength), pixel.a);
}

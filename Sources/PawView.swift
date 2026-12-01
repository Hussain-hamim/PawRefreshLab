import SwiftUI

struct PawView: View {
    let length: CGFloat
    let swing: CGFloat
    let grip: CGFloat

    var body: some View {
        Canvas { context, size in
            let center = size.width / 2
            let wrist = CGPoint(x: center + swing, y: length - 49 + 12 * grip)
            let turn = atan2(swing, max(wrist.y + 24, 40)) * 0.92
            let local = CGAffineTransform(rotationAngle: -turn)
                .concatenating(CGAffineTransform(translationX: wrist.x, y: wrist.y))

            let pink = Color(red: 0.80, green: 0.56, blue: 0.57)
            let light = Color(red: 0.91, green: 0.68, blue: 0.68)
            let dark = Color(red: 0.63, green: 0.405, blue: 0.42)

            var arm = Path()
            arm.move(to: CGPoint(x: center - 33, y: -30))
            arm.addCurve(to: CGPoint(x: -32, y: 14).applying(local),
                         control1: CGPoint(x: center - 28 + swing * 0.21, y: wrist.y * 0.39),
                         control2: CGPoint(x: wrist.x - 37 - 8 * grip, y: wrist.y - 16))
            arm.addQuadCurve(to: CGPoint(x: 29, y: 22).applying(local),
                             control: CGPoint(x: -4, y: 51 - grip * 7).applying(local))
            arm.addCurve(to: CGPoint(x: center + 33, y: -30),
                         control1: CGPoint(x: wrist.x + 41, y: wrist.y - 8),
                         control2: CGPoint(x: center + 28 + swing * 0.33, y: wrist.y * 0.43))
            arm.closeSubpath()

            let fingers = [
                CGRect(x: -31, y: 15 + grip * 2, width: 21, height: 30 - grip * 5),
                CGRect(x: -14, y: 19 + grip * 1, width: 22, height: 35 - grip * 9),
                CGRect(x: 4, y: 20, width: 23, height: 31 - grip * 11)
            ]
            let thumb = Path(roundedRect: CGRect(x: 13, y: 5 + grip * 16, width: 34 - grip * 8, height: 18),
                             cornerRadius: 9).applying(local)

            var shadow = context
            shadow.translateBy(x: -swing * 0.19 + 4, y: 14 - 12 * grip)
            shadow.addFilter(.blur(radius: 12 - 9 * grip))
            shadow.fill(arm, with: .color(.black.opacity(0.28)))
            for finger in fingers {
                shadow.fill(Path(roundedRect: finger, cornerRadius: 10).applying(local),
                            with: .color(.black.opacity(0.29)))
            }

            context.fill(thumb, with: .linearGradient(
                Gradient(colors: [light, pink, dark]),
                startPoint: CGPoint(x: 20, y: 4 + grip * 16).applying(local),
                endPoint: CGPoint(x: 36, y: 26 + grip * 14).applying(local)
            ))

            for finger in fingers {
                let spread = (finger.midX + 4) * -0.016 * (1 - grip)
                let pivot = CGAffineTransform(translationX: -finger.midX, y: -finger.minY)
                    .concatenating(CGAffineTransform(rotationAngle: spread))
                    .concatenating(CGAffineTransform(translationX: finger.midX, y: finger.minY))
                let silhouette = Path(roundedRect: finger, cornerRadius: 10)
                    .applying(pivot).applying(local)
                context.fill(silhouette, with: .linearGradient(
                    Gradient(stops: [.init(color: pink, location: 0),
                                     .init(color: light, location: 0.36),
                                     .init(color: pink, location: 0.65),
                                     .init(color: dark, location: 1)]),
                    startPoint: CGPoint(x: finger.midX + 4, y: finger.minY).applying(local),
                    endPoint: CGPoint(x: finger.minX, y: finger.maxY).applying(local)
                ))
            }

            context.fill(arm, with: .shader(ShaderLibrary.handMaterial(
                .float(Float(center)), .float(Float(swing)), .float(Float(wrist.y))
            )))
            // A sliver of the folded sheet sits between the curled fingertips.
            if grip > 0 {
                var contact = context
                contact.concatenate(local)
                contact.opacity = grip
                var fold = Path()
                fold.move(to: CGPoint(x: -8, y: 46))
                fold.addQuadCurve(to: CGPoint(x: 1, y: 37), control: CGPoint(x: -2, y: 43))
                fold.addQuadCurve(to: CGPoint(x: 8, y: 46), control: CGPoint(x: 2, y: 42))
                fold.closeSubpath()
                contact.fill(fold, with: .linearGradient(
                    Gradient(colors: [Color(white: 0.60), Color(white: 0.94)]),
                    startPoint: CGPoint(x: 0, y: 38), endPoint: CGPoint(x: 0, y: 46)
                ))
            }
        }
    }
}

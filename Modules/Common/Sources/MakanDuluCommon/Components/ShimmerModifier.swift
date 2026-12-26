import SwiftUI

public struct ShimmerModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase: CGFloat = -1.0

    public init() {}

    public func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { proxy in
                    if !reduceMotion {
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.clear,
                                Color.primary.opacity(0.08),
                                Color.clear
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: proxy.size.width * 0.7)
                        .offset(x: phase * proxy.size.width)
                    }
                }
                .clipped()
            )
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: 1.25).repeatForever(autoreverses: false)) {
                    phase = 1.4
                }
            }
    }
}

public extension View {
    func shimmering() -> some View {
        modifier(ShimmerModifier())
    }
}

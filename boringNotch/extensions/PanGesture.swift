//
//  PanGesture.swift
//  boringNotch
//
//  Created by Richard Kunkli on 21/08/2024.
//

import SwiftUI
import AppKit

extension View {
    func panGesture(direction: PanDirection, action: @escaping (CGFloat, NSEvent.Phase) -> Void) -> some View {
        background(
            PanGestureView(direction: direction, action: action)
                .frame(maxWidth: 0, maxHeight: 0)
        )
    }
}

struct PanGestureView: NSViewRepresentable {
    let direction: PanDirection
    let action: (CGFloat, NSEvent.Phase) -> Void
    
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        NSEvent.addLocalMonitorForEvents(matching: [.scrollWheel]) { event in
            if event.window == view.window {
                context.coordinator.handleEvent(event)
            }
            return event
        }
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {
        
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(direction: direction, action: action)
    }
    
    class Coordinator: NSObject {
        let direction: PanDirection
        let action: (CGFloat, NSEvent.Phase) -> Void
        
        var accumulatedScrollDeltaX: CGFloat = 0
        var accumulatedScrollDeltaY: CGFloat = 0
        
        init(direction: PanDirection, action: @escaping (CGFloat, NSEvent.Phase) -> Void) {
            self.direction = direction
            self.action = action
        }
        
        @objc func handleEvent(_ event: NSEvent) {
            if event.type == .scrollWheel {
                // Reset accumulators at the start of a new gesture
                if event.phase == .began {
                    accumulatedScrollDeltaX = 0
                    accumulatedScrollDeltaY = 0
                }
                
                accumulatedScrollDeltaX += event.scrollingDeltaX
                accumulatedScrollDeltaY += event.scrollingDeltaY
                
                // Only trigger actions on gesture end to ensure complete gesture detection
                guard event.phase == .ended else { return }
                
                let dx = accumulatedScrollDeltaX
                let dy = accumulatedScrollDeltaY
                
                // Axis-dominance detection: require the primary axis to be at least 2× the other axis
                // This prevents vertical swipes from triggering horizontal handlers and vice versa
                switch direction {
                    case .left, .right:
                        // For horizontal gestures, X movement must dominate Y by 2×
                        guard abs(dx) > abs(dy) * 2 else {
                            resetAccumulators()
                            return
                        }
                        
                        // With natural scrolling (default on macOS):
                        // - Swipe LEFT (fingers move left) → scrollingDeltaX is POSITIVE
                        // - Swipe RIGHT (fingers move right) → scrollingDeltaX is NEGATIVE
                        // This is inverted from non-natural scrolling behavior
                        if direction == .left && dx > 0 {
                            action(abs(dx), event.phase)
                        } else if direction == .right && dx < 0 {
                            action(abs(dx), event.phase)
                        }
                        
                    case .up, .down:
                        // For vertical gestures, Y movement must dominate X by 2×
                        guard abs(dy) > abs(dx) * 2 else {
                            resetAccumulators()
                            return
                        }
                        
                        // Check if the direction matches the accumulated delta sign
                        if direction == .down && dy > 0 {
                            action(abs(dy), event.phase)
                        } else if direction == .up && dy < 0 {
                            action(abs(dy), event.phase)
                        }
                }
                
                resetAccumulators()
            }
        }
        
        private func resetAccumulators() {
            accumulatedScrollDeltaX = 0
            accumulatedScrollDeltaY = 0
        }
    }
}

enum PanDirection {
    case left
    case right
    case up
    case down
}

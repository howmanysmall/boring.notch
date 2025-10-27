//
//  TrackChangeIndicator.swift
//  boringNotch
//
//  Visual feedback for track change gestures
//

import SwiftUI

/**
 * Visual indicator that appears when the user changes tracks via horizontal swipe gestures.
 *
 * Displays a chevron icon and track change direction with a smooth animation.
 */
struct TrackChangeIndicator: View {
    let direction: TrackChangeDirection
    
    var body: some View {
        HStack(spacing: 12) {
            if direction == .previous {
                Image(systemName: "chevron.left")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
            }
            
            VStack(spacing: 4) {
                Image(systemName: direction == .next ? "forward.fill" : "backward.fill")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(.white)
                
                Text(direction == .next ? "Next Track" : "Previous Track")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
            }
            
            if direction == .next {
                Image(systemName: "chevron.right")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.black.opacity(0.75))
                .shadow(color: .black.opacity(0.3), radius: 20, y: 10)
        }
        .offset(y: -20)
    }
}

#Preview {
    ZStack {
        Color.gray.ignoresSafeArea()
        
        VStack(spacing: 40) {
            TrackChangeIndicator(direction: .next)
            TrackChangeIndicator(direction: .previous)
        }
    }
}

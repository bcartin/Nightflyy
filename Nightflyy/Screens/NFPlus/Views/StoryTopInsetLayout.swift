//
//  StoryTopInsetLayout.swift
//  Nightflyy
//
//  Created by Bernie Cartin on 12/1/26.
//

import SwiftUI

/// Leaves the top of a share card free, as a fraction of its height, so the branding scales with the card
/// and stays out from under the progress bar, profile name and close button that Instagram and other
/// apps draw over the top of a story.
struct StoryTopInsetLayout: Layout {

    /// Instagram asks for the top 14% of a story (250 of 1920 pixels) to be kept clear.
    static let storyTopFraction: CGFloat = 0.14

    var fraction: CGFloat = storyTopFraction

    static func topInset(forHeight height: CGFloat, fraction: CGFloat = storyTopFraction) -> CGFloat {
        (height * fraction).rounded()
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let inset = Self.topInset(forHeight: bounds.height, fraction: fraction)
        let size = ProposedViewSize(width: bounds.width, height: bounds.height - inset)
        for subview in subviews {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + inset), proposal: size)
        }
    }
}

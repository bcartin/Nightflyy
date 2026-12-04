//
//  PerkCameraSideMenu.swift
//  Nightflyy
//
//  Created by Bernie Cartin on 12/1/26.
//

import SwiftUI

/// Camera options listed down the left side of the share camera, each an icon with its name.
struct PerkCameraSideMenu: View {

    /// The phone has a front camera and the user allowed camera access.
    let canFlipCamera: Bool
    /// False while the camera starts or switches.
    let isFlipEnabled: Bool
    let isSavingTemplate: Bool
    let onFlipCamera: () -> Void
    let onSaveTemplate: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            if canFlipCamera {
                Button(action: onFlipCamera) {
                    PerkCameraSideMenuLabel(title: "Flip Camera", systemImage: "arrow.triangle.2.circlepath")
                }
                .disabled(!isFlipEnabled)
            }

            Button(action: onSaveTemplate) {
                PerkCameraSideMenuLabel(title: "Save Template", systemImage: "square.and.arrow.down")
            }
            .disabled(isSavingTemplate)
        }
        .buttonStyle(.plain)
        .font(.headline)
        .imageScale(.large)
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.6), radius: 4)
    }
}

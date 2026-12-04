//
//  PerkCameraSideMenuLabel.swift
//  Nightflyy
//
//  Created by Bernie Cartin on 12/1/26.
//

import SwiftUI

/// An icon and its name in the camera side menu. Every icon gets the same width so the names line up.
struct PerkCameraSideMenuLabel: View {

    let title: String
    let systemImage: String

    var body: some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: systemImage)
                .frame(width: 32)
        }
    }
}

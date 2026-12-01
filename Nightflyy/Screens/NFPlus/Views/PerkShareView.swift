//
//  PerkShareView.swift
//  Nightflyy
//
//  Created by Bernie Cartin on 11/6/26.
//

import SwiftUI

/// Camera screen for sharing a redeemed perk: tap for a photo or hold for a video under the perk
/// branding, then share or save it through the share sheet (which includes Save Image and Save Video), or close.
/// The side menu flips the camera and saves the branding alone as a template.
struct PerkShareView: View {

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: PerkShareViewModel

    init(perk: NFPPerk) {
        _viewModel = State(initialValue: PerkShareViewModel(perk: perk))
    }

    var body: some View {
        VStack {
            ZStack(alignment: .bottom) {
                if let photo = viewModel.photo {
                    PerkShareCardView(photo: photo,
                                      venueImage: viewModel.venueImage,
                                      perkName: viewModel.perk.perkName,
                                      dateText: viewModel.dateText)
                } else if let player = viewModel.videoPlayer {
                    // The video already has the branding burned in.
                    PlayerLayerView(player: player)
                } else if viewModel.isPreparingVideo {
                    Color.black
                        .overlay {
                            ProgressView("Preparing video…")
                                .tint(.white)
                        }
                } else {
                    PerkCameraPreview(viewModel: viewModel)

                    PerkShareOverlayView(venueImage: viewModel.venueImage,
                                         perkName: viewModel.perk.perkName,
                                         dateText: viewModel.dateText)

                    PerkShutterButton(isRecording: viewModel.isRecording,
                                      onPress: viewModel.shutterPressed,
                                      onRelease: viewModel.shutterReleased)
                    .allowsHitTesting(viewModel.canUseShutter)
                    .opacity(viewModel.canUseShutter ? 1 : 0.5)
                    .padding(.bottom, 24)

                    if !viewModel.isRecording {
                        PerkCameraSideMenu(canFlipCamera: viewModel.canFlipCamera && viewModel.cameraAccess == .granted,
                                           isFlipEnabled: viewModel.isCameraReady,
                                           isSavingTemplate: viewModel.templateSaveStatus == .saving,
                                           onFlipCamera: viewModel.flipCamera,
                                           onSaveTemplate: { Task { await viewModel.saveTemplate() } })
                        // Bottom left, above the shutter: clear of the perk name and the venue image.
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading)
                        .padding(.bottom, 128)
                    }

                    if let message = viewModel.templateSaveMessage {
                        Text(message)
                            .font(.subheadline)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(.ultraThinMaterial, in: .capsule)
                            .frame(maxHeight: .infinity)
                            .transition(.opacity)
                    }
                }

                if viewModel.hasResult {
                    Button("Retake", systemImage: "arrow.counterclockwise", action: viewModel.retake)
                        .font(.headline)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(.ultraThinMaterial, in: .capsule)
                        .padding(.bottom, 24)
                }
            }
            .clipShape(.rect(cornerRadius: 24))
            .animation(.default, value: viewModel.templateSaveMessage)
            .onGeometryChange(for: CGSize.self) { proxy in
                proxy.size
            } action: { size in
                viewModel.cardSize = size
            }

            HStack {
                if let shareVideo = viewModel.shareVideo {
                    // Not a ShareLink: Instagram can't read the video copy a ShareLink sends.
                    Button {
                        FileShareSheet.present(shareVideo)
                    } label: {
                        Text("Share")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                } else if let shareImage = viewModel.shareImage {
                    ShareLink(item: shareImage, preview: SharePreview(viewModel.perk.perkName, image: shareImage)) {
                        Text("Share")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    Button {} label: {
                        Text("Share")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(true)
                }

                Button {
                    dismiss()
                } label: {
                    Text("Close")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.white)
            }
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .tint(.mainPurple)
        }
        .padding()
        .background(.backgroundBlack)
        .foregroundStyle(.white)
        .task {
            await viewModel.prepare()
        }
        .onDisappear(perform: viewModel.stopCamera)
    }
}

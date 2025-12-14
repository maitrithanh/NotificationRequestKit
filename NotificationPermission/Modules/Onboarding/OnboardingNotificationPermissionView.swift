//
//  OnboardingNotificationPermissionView.swift
//  NotificationPermission
//
//  Created by Mai Tri Thanh on 4/12/25.
//

import SwiftUI
import UserNotifications

struct OnboardingNotificationPermissionConfig {
    var title: String
    var content: String
    /// Properties
    var notificationTitle: String
    var notificationContent: String
    /// Other Properties
    var primaryButtonTitle: String
    var secondaryButtonTitle: String
}

struct OnboardingNotificationPermissionView<NotificationLogo: View>: View {
    var config: OnboardingNotificationPermissionConfig
    @ViewBuilder var notificationLogo: NotificationLogo
    var onPermissionChange: (_ isApproved: Bool) -> Void
    var onPrimaryButtonTap: () -> Void
    var onSecondaryButtonTap: () -> Void
    /// View Properties
    @State private var animateNotification: Bool = false
    @State private var loopContinues: Bool = true
    @State private var askPermission: Bool = false
    @State private var showArrow: Bool = false
    @State private var authorization: UNAuthorizationStatus = .notDetermined
    
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    var body: some View {
        ZStack {
            ZStack {
                Rectangle()
                    .fill(backgroundColor)
                    .ignoresSafeArea()
                    .blurOpacity(askPermission)

                /// Allow Button Pointing Arrow
                Image(systemName: "arrow.up")
                    .font(.system(size: 80, weight: .bold))
                    .foregroundStyle(foregroundColor)
                    /// Using Offset To Adjust The Arrow To Point The Allow Button
                    /// IOS 26 Have Slightly Different offset, since it's having larger button padding
                    .offset(x: isiOS26 ? 75 : 70, y: 150)
                    .blurOpacity(showArrow)
            }
            .allowsTightening(false)
            /// Animated Mobile Like Notification UI
            VStack(spacing: 0) {
                iphonePreview()
                    .padding(.top, 15)

                VStack(spacing: 20) {
                    Text(config.title)
                        .font(.largeTitle.bold())
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(config.content)
                        .font(.callout)
                        .foregroundStyle(.gray)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer(minLength: 0)
                    
                    Button {
                        if authorization == .authorized {
                            onPrimaryButtonTap()
                        } else if authorization == .denied {
                            /// Visit setting
                            if let settingsURL = URL(string: UIApplication.openNotificationSettingsURLString) {
                                openURL(settingsURL)
                            }
                        } else {
                            AskNotificationPermission()
                        }
                    } label: {
                        Text(authorization == .authorized ? "You're All Set!" : authorization == .denied ? "Go to Settings" : config.primaryButtonTitle)
                            .fontWeight(.medium)
                            .frame(maxWidth: .infinity)
                            .foregroundStyle(foregroundColor)
                            .frame(height: 55)
                            .background(
                                backgroundColor,
                                in: .rect(cornerRadius: 20)
                            )
                    }
                    .geometryGroup()

                    /// Primary & Secondary Button's
                    if authorization == .notDetermined || authorization == .denied {
                        Button {

                        } label: {
                            Text(config.secondaryButtonTitle)
                                .fontWeight(.medium)
                                .frame(maxWidth: .infinity)
                                .foregroundColor(backgroundColor)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
            .blurOpacity(!askPermission)
        }
        /// To Cut of the infinite loop!
        .onDisappear {
            loopContinues = false
        }
        .task {
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            let authorization = settings.authorizationStatus
            self.authorization = authorization
            
            if authorization == .authorized {
                onPermissionChange(true)
            }
            
            if authorization == .denied {
                onPermissionChange(false)
            }
        }
    }

    @ViewBuilder
    private func iphonePreview() -> some View {
        GeometryReader {
            let size = $0.size
            /// Scaling to fit the preview for smaller devices
            let scale = min(size.height / 340, 1)
            let width: CGFloat = 320
            let cornerRadius: CGFloat = 30
            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(backgroundColor.opacity(0.06))

                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(.gray.opacity(0.5), lineWidth: 1.5)

                /// Mock Widgets & App's
                VStack(spacing: 15) {
                    HStack(spacing: 15) {
                        RoundedRectangle(cornerRadius: 20)

                        RoundedRectangle(cornerRadius: 20)
                    }
                    .frame(height: 130)

                    LazyVGrid(
                        columns: Array(
                            repeating: GridItem(spacing: 15),
                            count: 4
                        ),
                        spacing: 15
                    ) {
                        ForEach(1...12, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 10)
                                .frame(height: 55)
                        }
                    }
                }
                .padding(20)
                .padding(.top, 20)
                .foregroundStyle(backgroundColor.opacity(0.1))

                /// Status Bar
                HStack(spacing: 4) {
                    Text("9:41")
                        .fontWeight(.bold)
                    Spacer()
                    Image(systemName: "cellularbars")
                    Image(systemName: "wifi")
                    Image(systemName: "battery.50percent")
                }
                .font(.caption2)
                .padding(.horizontal, 20)
                .padding(.top, 20)

                /// Notification View
                NotificationView()
            }
            .frame(width: width)
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .top
            )
            /// Gradient Mask
            .mask {
                LinearGradient(
                    stops: [
                        .init(color: .white, location: 0.0),
                        .init(color: .clear, location: 0.9),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                /// For the visibility of the broder
                .padding(-1)
            }
            .scaleEffect(scale, anchor: .top)
        }
    }

    @ViewBuilder
    private func NotificationView() -> some View {
        HStack(alignment: .center, spacing: 8) {
            notificationLogo

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(config.notificationTitle)
                        .font(.callout)
                        .fontWeight(.medium)
                        .lineLimit(1)

                    Spacer(minLength: 0)

                    Text("Now")
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundStyle(.gray)
                }

                Text(config.notificationContent)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundStyle(.gray)
                    .lineLimit(2)
            }
        }
        .padding(12)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .gray.opacity(0.5), radius: 1.5)
        .padding(.horizontal, 12)
        .padding(.top, 40)
        .offset(y: animateNotification ? 0 : -200)
        .clipped()
        .task {
            await loopAnimation()
        }
    }

    private func loopAnimation() async {
        try? await Task.sleep(for: .seconds(0.5))

        withAnimation(.smooth(duration: 1)) {
            animateNotification = true
        }

        try? await Task.sleep(for: .seconds(4))

        withAnimation(.smooth(duration: 1)) {
            animateNotification = false
        }

        guard loopContinues else { return }
        try? await Task.sleep(for: .seconds(1.3))
        await loopAnimation()
    }

    private func AskNotificationPermission() {
        Task { @MainActor in
            withAnimation(.smooth(duration: 0.3, extraBounce: 0.1)) {
                askPermission = true
            }

            try? await Task.sleep(for: .seconds(0.3))

            withAnimation(.smooth(duration: 0.3, extraBounce: 0.1)) {
                showArrow = true
            }

            /// Asking Notification Permission
            let status = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])) ?? false
            let authorization = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
            onPermissionChange(status)
            
            /// Removing dark background and arrow view
            withAnimation(.smooth(duration: 0.3, extraBounce: 0)) {
                askPermission = false
                showArrow = false
                self.authorization = authorization
            }

        }
    }

    var backgroundColor: Color {
        colorScheme == .dark ? .white : .black
    }

    var foregroundColor: Color {
        colorScheme != .dark ? .white : .black
    }
}

#Preview {
    ContentView()
}

extension View {
    @ViewBuilder
    fileprivate func blurOpacity(_ status: Bool) -> some View {
        self
            .compositingGroup()
            .opacity(status ? 1 : 0)
            .blur(radius: status ? 0 : 10)
    }

    fileprivate var isiOS26: Bool {
        if #available(iOS 26, *) {
            return true
        }
        
        return false
    }
}

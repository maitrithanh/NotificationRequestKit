//
//  ContentView.swift
//  NotificationPermission
//
//  Created by Mai Tri Thanh on 4/12/25.
//

import CoreData
import SwiftUI

struct ContentView: View {
    let config = OnboardingNotificationPermissionConfig(
        title: "Stay Connected with\nPush Notifications",
        content:
            "We will send you push notifications to keep you updated on the lastest news and updates.",
        notificationTitle: "Hello Tony!",
        notificationContent:
            "Lorem ipsum dolor sit amet, consectetur adipiscing elit.",
        primaryButtonTitle: "Continues",
        secondaryButtonTitle: "Ask Me Later"
    )
    var body: some View {
        //        NavigationStack {
        //            List {
        //
        //            }
        //            .navigationTitle("Notification's")
        //        }

        OnboardingNotificationPermissionView(config: config) {
            /// Your Apple Logo
            Image(systemName: "applelogo")
                .font(.title2)
                .foregroundStyle(.background)
                .frame(width: 40, height: 40)
                .background(.primary)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        } onPermissionChange: { isApproved in
            print(isApproved)
        } onPrimaryButtonTap: {
            print("Primary Tap")
        } onSecondaryButtonTap: {
            print("Secondary Tap")
        } 
    }
}

#Preview {
    ContentView()
}

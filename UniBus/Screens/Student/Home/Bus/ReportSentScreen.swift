//
//  ReportSentScreen.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.

import SwiftUI

/// Shown after "Send report" succeeds.
struct ReportSentScreen: View
{
    let busNumber: String;
    let destination: String;

    /// "Dharampur → Campus"
    let routeText: String;
    let agreeCount: Int;

    /// The stop whose students now see the update. nil leaves out that sentence.
    let waitingStop: String?;

    var onShareLocation: () -> Void = {};
    var onDone: () -> Void = {};
    var onUndo: () -> Void = {};

    private var message: String
    {
        let agree = self.agreeCount == 1 ? "1 student agrees." : "\(self.agreeCount) students agree.";
        var text = "Route matched \(self.routeText) · \(agree)";
        if let stop = self.waitingStop
        {
            text += " Students waiting at \(stop) can now see this update.";
        }
        return text;
    }

    var body: some View
    {
        ZStack
        {
            AppColor.primary.ignoresSafeArea();

            GeometryReader
            { geo in
                Circle()
                    .fill(Color.white.opacity(0.12))
                    .frame(width: geo.size.width * 1.1)
                    .position(x: geo.size.width * 0.15, y: geo.size.height * 0.05);
            }
            .ignoresSafeArea();

            VStack(spacing: Spacing.md)
            {
                Spacer();

                Image(systemName: "checkmark")
                    .font(.system(size: 34, weight: .regular))
                    .foregroundStyle(AppColor.navy)
                    .frame(width: 96, height: 96)
                    .background(AppColor.accent)
                    .clipShape(Circle())
                    .padding(.bottom, Spacing.sm);

                Text("Thanks! Sent.")
                    .font(AppFont.largeTitle)
                    .foregroundStyle(AppColor.surface);

                Text("Bus \(self.busNumber) → \(self.destination)")
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.accent);

                Text(self.message)
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.surface.opacity(0.85))
                    .multilineTextAlignment(.center);

                Spacer();

                VStack(spacing: Spacing.sm)
                {
                    CButton(
                        text: "Share live location",
                        type: .secondary,
                        action: { () -> Void in self.onShareLocation() }
                    );

                    HStack(spacing: Spacing.sm)
                    {
                        CButton(
                            text: "Done",
                            type: .accent,
                            action: { () -> Void in self.onDone() }
                        );

                        // Dark button; CButton has no matching type.
                        Button
                        {
                            self.onUndo();
                        } label: {
                            Text("Undo")
                                .font(AppFont.headline)
                                .foregroundStyle(AppColor.surface)
                                .padding(Spacing.lg)
                                .frame(width: 110)
                                .background(AppColor.navy)
                                .cornerRadius(Radius.lg);
                        }
                        .buttonStyle(.plain);
                    }
                }
            }
            .padding(Spacing.lg);
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar);
    }
}

#Preview
{
    ReportSentScreen(
        busNumber: "24",
        destination: "Campus",
        routeText: "Dharampur → Campus",
        agreeCount: 10,
        waitingStop: "Rajpur Road"
    );
}


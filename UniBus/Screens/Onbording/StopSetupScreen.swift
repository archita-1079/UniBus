//
//  StopSetupScreen.swift
//  UniBus
//

import SwiftUI


enum CommuteTimes {
    static let stops = ["Rajpur Road", "ISBT", "Clock Tower", "Prem Nagar"]
    static let morning = ["7:00 AM", "7:30 AM", "8:00 AM", "8:30 AM", "9:00 AM", "11:00 AM"]
    static let evening = ["1:00 PM","4:00 PM", "5:00 PM", "6:00 PM", "7:00 PM"]
}

struct StopSetupScreen: View {
    
    @Environment(Router<AuthRoute>.self) private var router;
    @Environment(AppState.self) private var appState;

    enum TimingMode {
        case same
        case different
    }

    
    private func onFinish() -> Void
    {
        self.router.popToRoot();
        self.appState.completeOnboarding(for: MockData.sampleStudent);
    }

    @State private var stop = "Rajpur Road"
    @State private var mode: TimingMode = .same
    @State private var morning = "8:00 AM"
    @State private var evening = "6:00 PM"

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {

            // Title
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Your bus stop")
                    .font(AppFont.largeTitle)
                    .foregroundStyle(AppColor.navy)

                Text("Pick the stop where you usually get on or off.")
                    .font(AppFont.body)
                    .foregroundStyle(AppColor.textSecondary)
            }

            // Stop picker
            VStack(alignment: .leading, spacing: 6) {
                Text("Pick-up / drop stop")
                    .font(AppFont.caption)
                    .foregroundStyle(AppColor.textSecondary)

                DropdownField(
                    icon: "mappin.and.ellipse",
                    options: CommuteTimes.stops,
                    selection: $stop,
                    isHighlighted: true
                )
            }

            // Timing mode
            Text("WHEN DO YOU TRAVEL?")
                .font(AppFont.captionStrong)
                .foregroundStyle(AppColor.textSecondary)
                .padding(.top, Spacing.xs)

            ModeCard(
                title: "Same every day",
                subtitle: nil,
                isSelected: mode == .same
            ) { mode = .same }

            ModeCard(
                title: "Different each day",
                subtitle: "Set Monday, Tuesday… separately",
                isSelected: mode == .different
            ) { mode = .different }

            // Morning / evening times
            if mode == .same {
                HStack(alignment: .top, spacing: Spacing.md) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Morning pickup")
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textSecondary)
                        DropdownField(
                            icon: "sun.max",
                            options: CommuteTimes.morning,
                            selection: $morning
                        )
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Evening return")
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textSecondary)
                        DropdownField(
                            icon: "moon",
                            options: CommuteTimes.evening,
                            selection: $evening
                        )
                    }
                }
                .transition(.opacity)
            }

            Spacer()

            // Buttons
            VStack(spacing: Spacing.xs) {
                CButton(
                    text: "Continue",
                    type: .primary,
                    action: {
                        self.continueTapped();
                    }
                );

                CButton(
                    text: "Skip Setup",
                    type: .text,
                    action: {
                        self.onFinish();
                    }
                );
            }
        }
        .navigationBarBackButtonHidden(true)
        .padding(.horizontal, Spacing.xl)
        .padding(.top, Spacing.xl)
        .padding(.bottom, Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.surface.ignoresSafeArea())
    }

    private func continueTapped() {
        switch mode {
        case .same:
            self.onFinish();
        case .different:
            self.router.push(.timings);
        }
    }
}

struct DropdownField: View {

    let icon: String
    let options: [String]
    @Binding var selection: String
    var isHighlighted: Bool = false

    var body: some View {
        Menu {
            ForEach(options, id: \.self) { option in
                Button(option) { selection = option }
            }
        } label: {
            HStack(spacing: Spacing.sm) {
                Image(systemName: icon)
                    .foregroundStyle(AppColor.primary)

                Text(selection)
                    .font(AppFont.bodyStrong)
                    .foregroundStyle(AppColor.navy)

                Spacer()

                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(AppColor.textSecondary)
            }
            .padding(Spacing.lg)
            .frame(maxWidth: .infinity)
            .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Radius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .stroke(isHighlighted ? AppColor.primary : AppColor.border,
                            lineWidth: isHighlighted ? 2 : 1)
            )
        }
    }
}

private struct ModeCard: View {

    let title: String
    let subtitle: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(AppFont.headline)
                        .foregroundStyle(AppColor.navy)

                    if let subtitle {
                        Text(subtitle)
                            .font(AppFont.caption)
                            .foregroundStyle(AppColor.textSecondary)
                    }
                }

                Spacer()

                if isSelected {
                    Circle()
                        .fill(AppColor.primary)
                        .frame(width: 25, height: 25)
                } else {
                    Circle()
                        .stroke(AppColor.border, lineWidth: 2)
                        .frame(width: 25, height: 25)
                }
            }
            .padding(Spacing.lg)
            .frame(maxWidth: .infinity)
            .background(
                isSelected ? AppColor.primaryTint : AppColor.surface,
                in: RoundedRectangle(cornerRadius: Radius.lg)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .stroke(isSelected ? AppColor.primary : AppColor.border,
                            lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}

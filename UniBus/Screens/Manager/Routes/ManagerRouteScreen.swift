//
//  RouteScreen.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.
import SwiftUI

/// Manager: list of all routes, with search.
struct ManagerRoutesScreen: View
{
    /// One card in the list. Build these from your Route model.
    struct RouteRow: Identifiable, Hashable
    {
        let id: UUID;
        let code: String;      /// "R1"
        let from: String;      /// "Gate 2"
        let to: String;        /// "Dharampur"
        let stopCount: Int;
        let isActive: Bool;
    }

    let routes: [RouteRow];
    var onSelect: (RouteRow) -> Void = { _ in };

    @State
    private var search = "";

    private var filtered: [RouteRow]
    {
        let text = self.search.trimmingCharacters(in: .whitespaces).lowercased();
        if text.isEmpty { return self.routes; }

        return self.routes.filter
        { route in
            return route.code.lowercased().contains(text)
                || route.from.lowercased().contains(text)
                || route.to.lowercased().contains(text);
        };
    }

    var body: some View
    {
        VStack(alignment: .leading, spacing: Spacing.lg)
        {
            Text("Routes")
                .font(AppFont.largeTitle)
                .foregroundStyle(AppColor.textPrimary);

            self.searchBar;

            ScrollView
            {
                VStack(spacing: Spacing.md)
                {
                    ForEach(self.filtered)
                    { route in
                        self.routeCard(route);
                    }

                    if self.filtered.isEmpty
                    {
                        Text("No routes match \"\(self.search)\"")
                            .font(AppFont.body)
                            .foregroundStyle(AppColor.textSecondary)
                            .padding(.top, Spacing.lg);
                    }
                }
                .padding(.bottom, Spacing.lg);
            }
            .scrollIndicators(.hidden);
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.top, Spacing.md)
        .background(AppColor.surface.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar);
    }

    // MARK: - Search

    private var searchBar: some View
    {
        HStack(spacing: Spacing.sm)
        {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppColor.textSecondary);

            TextField("Search route or stop", text: self.$search)
                .font(AppFont.body)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled();

            if !self.search.isEmpty
            {
                Button
                {
                    self.search = "";
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppColor.textSecondary);
                }
                .accessibilityLabel("Clear search");
            }
        }
        .padding(Spacing.md)
        .background(AppColor.background)
        .cornerRadius(Radius.lg);
    }

    // MARK: - Route card

    private func routeCard(_ route: RouteRow) -> some View
    {
        Button
        {
            self.onSelect(route);
        } label: {
            HStack(spacing: Spacing.md)
            {
                Text(route.code)
                    .font(AppFont.captionStrong)
                    .foregroundStyle(AppColor.primary)
                    .frame(width: 44, height: 44)
                    .background(AppColor.primaryTint)
                    .clipShape(Circle());

                VStack(alignment: .leading, spacing: 2)
                {
                    Text("\(route.from) → \(route.to)")
                        .font(AppFont.headline)
                        .foregroundStyle(AppColor.textPrimary)
                        .lineLimit(1);

                    Text(route.stopCount == 1 ? "1 stop" : "\(route.stopCount) stops")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary);
                }

                Spacer();

                self.statusTag(isActive: route.isActive);

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppColor.textSecondary);
            }
            .padding(Spacing.md)
            .background(AppColor.surface)
            .cornerRadius(Radius.lg)
            .overlay(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .stroke(AppColor.border, lineWidth: 1)
            )
            .opacity(route.isActive ? 1 : 0.6);
        }
        .buttonStyle(.plain);
    }

    private func statusTag(isActive: Bool) -> some View
    {
        let green = Color(red: 0.18, green: 0.62, blue: 0.36);

        return Text(isActive ? "Active" : "Inactive")
            .font(AppFont.captionStrong)
            .foregroundStyle(isActive ? green : AppColor.textSecondary)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xs)
            .background(isActive ? green.opacity(0.12) : AppColor.background)
            .clipShape(Capsule());
    }
}

#Preview
{
    ManagerRoutesScreen(routes: [
        .init(id: UUID(), code: "R1", from: "Gate 2", to: "Dharampur", stopCount: 8, isActive: true),
        .init(id: UUID(), code: "R3", from: "Hostel", to: "Station", stopCount: 11, isActive: true),
        .init(id: UUID(), code: "R7", from: "Parking", to: "Kargi", stopCount: 14, isActive: true),
        .init(id: UUID(), code: "R2", from: "Parking", to: "Nepali Farm", stopCount: 9, isActive: false)
    ]);
}


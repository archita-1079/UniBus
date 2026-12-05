//
//  RouteScreen.swift
//  UniBus
//
//  Created by super  charge1 on 30/11/26.

import SwiftUI

struct ManagerRoutesScreen: View
{
    @Environment(Router<ManagerRoute>.self) private var router;

    let routes: [Route];
    let stops: [Stop];
    var onSelect: (Route) -> Void;

    @State
    private var search = "";

    init(
        routes: [Route] = ManagerRoutesScreen.mockRoutes,
        stops: [Stop] = MockData.stops,
        onSelect: @escaping (Route) -> Void = { _ in }
    )
    {
        self.routes = routes;
        self.stops = stops;
        self.onSelect = onSelect;
    }

    static var mockRoutes: [Route]
    {
        return MockData.routes
            .filter { $0.universityId == MockData.geuID }
            .sorted { (Int($0.code.filter(\.isNumber)) ?? 0) < (Int($1.code.filter(\.isNumber)) ?? 0) };
    }

    private func stopName(_ id: Stop.ID?) -> String
    {
        return self.stops.first(where: { $0.id == id })?.name ?? "?";
    }

    private var filtered: [Route]
    {
        let text = self.search.trimmingCharacters(in: .whitespaces).lowercased();
        if text.isEmpty { return self.routes; }

        return self.routes.filter
        { route in
            return route.code.lowercased().contains(text)
                || route.name.lowercased().contains(text)
                || route.stops.contains { self.stopName($0.stopId).lowercased().contains(text) };
        };
    }

    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: Spacing.lg)
            {
                HStack
                {
                    Text("Routes")
                        .screenTitle();
                    
                    Spacer();
                    
                    CButton(
                        text: "",
                        type: .accent,
                        action: {
                            self.router.push(.addoreditroute(type: .add))
                        },
                        icon: "plus",
                        fullWidth: false,
                        verticalPadding: Spacing.md
                    );
                }

                self.searchBar;

                LazyVStack(spacing: Spacing.md)
                {
                    ForEach(self.filtered)
                    { route in
                        self.routeCard(route)
                            .onTapGesture {
                                self.router.push(.routedetail);
                            };
                    }

                    if self.filtered.isEmpty
                    {
                        Text("No routes match \"\(self.search)\"")
                            .font(AppFont.body)
                            .foregroundStyle(AppColor.textSecondary)
                            .padding(.top, Spacing.lg);
                    }
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.lg);
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(AppColor.surface.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar);
    }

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

    private func routeCard(_ route: Route) -> some View
    {
        let isActive = route.status == .active;

        return Button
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
                    Text("\(self.stopName(route.originStopId)) → \(self.stopName(route.destinationStopId))")
                        .font(AppFont.headline)
                        .foregroundStyle(AppColor.textPrimary)
                        .lineLimit(1);

                    Text(route.stopCount == 1 ? "1 stop" : "\(route.stopCount) stops")
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.textSecondary);
                }

                Spacer();

                self.statusTag(isActive: isActive);
                
                NavigationLink(value: ManagerRoute.routedetail)
                {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppColor.textSecondary);
                }
            }
            .padding(Spacing.md)
            .background(AppColor.surface)
            .cornerRadius(Radius.lg)
            .overlay(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .stroke(AppColor.border, lineWidth: 1)
            )
            .opacity(isActive ? 1 : 0.6);
                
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

#Preview {
    ManagerRoutesScreen()
        .environment(Router<ManagerRoute>());
}

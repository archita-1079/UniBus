//
//  ManagerUploadSheets.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

import SwiftUI
import UniformTypeIdentifiers

enum DocumentType
{
    case fleet;
    case route;
    case driver;
}

struct UploadDocumentCard: View
{
    @Environment(Router<AuthRoute>.self) private var router;
    
    let type: DocumentType;
    
    private var name: String
    {
        switch(self.type)
        {
        case .fleet:
            return "Fleets";
        case .driver:
            return "Drivers";
        case .route:
            return "Routes";
        }
    }
    
    @State
    private(set) var showFilePicker = false;
    @State
    private(set) var selectedFile: URL? = nil;
    @State
    private(set) var fileName: String? = nil;
    @State
    private(set) var errorMessage: String? = nil;
    
    private var borderColor: Color
    {
        if nil != self.selectedFile
        {
            return AppColor.success;
        }
        else if nil != self.errorMessage
        {
            return AppColor.danger;
        }
        else
        {
            return AppColor.border;
        }
    }
    
    private var backgroundColor: Color
    {
        if nil != self.selectedFile
        {
            return AppColor.successTint;
        }
        else if nil != self.errorMessage
        {
            return AppColor.dangerTint;
        }
        else
        {
            return Color.clear;
        }
    }
    
    var body: some View
    {
        HStack
        {
            Image(systemName: nil == self.selectedFile ? "document" : "checkmark")
                .foregroundStyle(nil == self.selectedFile ? AppColor.primary : AppColor.success)
                .padding(Spacing.md)
                .background(nil == self.selectedFile ? AppColor.primaryTint : Color.clear)
                .bold()
                .cornerRadius(20);
            
            VStack(alignment: .leading)
            {
                Text(self.name)
                    .font(AppFont.headline)
                    .foregroundStyle(AppColor.textPrimary);
                
                if let fileName = self.fileName
                {
                    Text(fileName)
                        .font(AppFont.caption)
                        .foregroundStyle(AppColor.success);
                }
            }
            
            Spacer();
            
            Button
            {
                self.showFilePicker = true;
            } label: {
                HStack(alignment: .bottom, spacing: Spacing.sm)
                {
                    if nil == self.selectedFile
                    {
                        Image(systemName: "square.and.arrow.up")
                        Text("Upload");
                    }
                    else
                    {
                        Text("Replace")
                    }
                }
                .foregroundStyle(nil == self.selectedFile ? AppColor.surface : AppColor.primary)
                .padding(.vertical, Spacing.sm)
                .padding(.horizontal, Spacing.lg)
                .background(nil == self.selectedFile ? AppColor.primary : AppColor.surface)
                .cornerRadius(Radius.md)
                .bold();
            }
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.md)
        .background
        {
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(self.backgroundColor)
        }
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg)
                .stroke(
                    self.borderColor,
                    style:  StrokeStyle(
                        lineWidth: 1,
                        lineCap: .round,
                        dash: [8, 8]
                    )
                )
        )
        .fileImporter(
            isPresented: self.$showFilePicker,
            allowedContentTypes: [
                UTType(filenameExtension: "xlsx")!
            ],
            allowsMultipleSelection: false
        ) { result in
            /// Removing the last saved data
            self.errorMessage = nil;
            self.fileName = nil;
            self.selectedFile = nil;
            
            switch result
            {
            case .success(let urls):
                guard let url = urls.first else { return }
                
                self.selectedFile = url;
                self.fileName = url.lastPathComponent;
                
                /// To be implemented later: Read excel file
                
            case .failure(let error):
                self.errorMessage = error.localizedDescription;
            }
        }
    }
}

struct ManagerUploadSheets: View
{
    @Environment(Router<AuthRoute>.self) private var router;
    @Environment(AppState.self) private var appState;
    
    var body: some View
    {
        VStack
        {
            VStack(alignment: .leading)
            {
                HStack(spacing: Spacing.xs)
                {
                    ForEach(0..<3)
                    { _ in
                        Capsule()
                            .fill(AppColor.primary)
                            .frame(height: 5);
                    }
                }
                
                Text("Setup • Step 3 of 3")
                    .font(AppFont.captionStrong)
                    .foregroundStyle(AppColor.textSecondary);
            }
            
            VStack(spacing: Spacing.md)
            {
                VStack(alignment: .leading, spacing: Spacing.sm)
                {
                    Text("Upload your sheets")
                        .font(AppFont.largeTitle)
                        .foregroundStyle(AppColor.textPrimary)
                    Text("Upload Excel files and we will create your buses, routes and drivers automatically.")
                        .font(AppFont.body)
                        .foregroundStyle(AppColor.textSecondary);
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                HStack(alignment: .bottom)
                {
                    Image(systemName: "square.and.arrow.down")
                        .foregroundStyle(AppColor.primary);
                    Text("Download Template")
                        .foregroundStyle(AppColor.primary);
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .font(AppFont.body)
                .bold();
                
                UploadDocumentCard(type: .fleet);
                UploadDocumentCard(type: .route);
                UploadDocumentCard(type: .driver);
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, Spacing.sm);
            
            Spacer();
            
            CButton(
                text: "Finish setup",
                type: .primary,
                action: {
                    /// To be implemented later: Saving the documents
                    
                    self.appState.completeOnboarding(for: MockData.sampleManager);
                    self.router.popToRoot();
                }
            );
            CButton(
                text: "Skip, Upload Later",
                type: .text,
                action: {
                    self.appState.completeOnboarding(for: MockData.sampleManager);
                    self.router.popToRoot();
                }
            );
        }
        .padding(Spacing.lg);
    }
}

#Preview   
{
    ManagerUploadSheets()
        .environment(Router<AuthRoute>())
        .environment(AppState())
}

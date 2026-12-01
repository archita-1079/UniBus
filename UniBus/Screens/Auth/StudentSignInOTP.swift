//
//  StudentSignInOTP.swift
//  UniBus
//
//  Created by Super Charge 1 on 30/11/26.
//

import SwiftUI

struct StudentSignInOTP: View
{
    @Environment(Router<AuthRoute>.self) private var router;
    @Environment(AppState.self) private var appState;
    
    private let otpBoxes: Int = 6
    private let seconds = 5 //resend otp timer

    @State private var otpMessage: String = ""
    @State private var cursorVisible: Bool = true
    @State private var timer: Timer?
    @State private var timeLeft: Int    //time left to resend otp
    @State private var isRunning: Bool = false
    
    @FocusState private var isFocused: Bool
    
    private var email: String;
    private var onComplete: ((String) -> Void)? = nil
    private var formattedSeconds: String {      // MM:SS
        String(format: "%02d", max(0, timeLeft))
    }
    
    init(email: String)
    {
        self.email = email;
        _timeLeft = State(initialValue: seconds)
    }
    
    //rendering each otpbox with characters
    private func OtpBox(at index: Int, digits: [Character]) -> some View
    {
        let isLastBoxWhenFull = digits.count == otpBoxes && index == otpBoxes - 1
        let isActive = isFocused && (digits.count == index || isLastBoxWhenFull)
        let isFilled = index < digits.count
        let character = isFilled ? String(digits[index]) : ""
        
        return Text(character)
            .font(AppFont.title)
            .foregroundStyle(AppColor.textPrimary)
            .frame(width: 50, height: 60)
            .background(
                RoundedRectangle(cornerRadius: Radius.lg)
                    .fill(isActive ? AppColor.surface : AppColor.background)
            )
            .overlay {
                RoundedRectangle(cornerRadius: Radius.lg)
                    .stroke(
                        isActive ? AppColor.primary : AppColor.border,
                        lineWidth: isActive ? 2 : 1
                    )
            }
            .overlay {
                if isActive && !isFilled
                {
                    Rectangle()
                        .fill(AppColor.primary)
                        .frame(width: 2, height: 24)
                        .opacity(cursorVisible ? 1 : 0)
                        .onAppear {
                            cursorVisible = true
                            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                                cursorVisible = false
                            }
                        }
                }
            }
    }
    
    //resend otp 30sec timer , autostop
    private func StartTimer () -> Void
    {
        timer?.invalidate()
        timeLeft = seconds
        self.isRunning = true
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true){
            currentTime in
            
            if self.timeLeft > 0
            {
                self.timeLeft -= 1
            }
            else if self.timeLeft == 0
            {
                self.isRunning = false
                currentTime.invalidate()
            }
        }
    }
    var body: some View
    {
        let digits = Array(self.otpMessage)
        
        VStack(spacing: Spacing.xl)
        {
            VStack(spacing: Spacing.md)
            {
                Text("Enter OTP")
                    .font(AppFont.largeTitle)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("We sent a 6 digit code to \(self.email)")
                    .font(AppFont.body)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(AppColor.textSecondary)
            }
            
              
                HStack(spacing: Spacing.md)
                {
                    ForEach(0..<otpBoxes, id: \.self)
                    {
                        index in
                        OtpBox(at: index, digits: Array(otpMessage))
                        
                    }
                }
                .overlay {
                    TextField("", text: $otpMessage)
                        .keyboardType(.numberPad)   /// so keyboard is numeric
                        .textContentType(.oneTimeCode)  ///tell ios to autoread otp, sms
                        .focused($isFocused)
                        .tint(.clear)
                        .foregroundColor(.clear)
                        .onChange(of: otpMessage) {
                            _, newValue in
                            let filtered = String(newValue.filter { $0.isNumber }.prefix(otpBoxes))
                            if filtered != newValue
                            {
                                otpMessage = filtered
                            }
                            if otpMessage.count == otpBoxes
                            {
                                onComplete?(otpMessage)
                            }
                        }
                }
                .onAppear{
                    isFocused = true
                }
            
            HStack(spacing: Spacing.md)
            {
                if( isRunning )
                {
                    Text("Resent OTP code in 00:\(formattedSeconds)")
                        .font(AppFont.caption)
                }
                else{
                    Button
                    {
                        StartTimer()
                    }label: {
                        Text("Resend")
                            .font(AppFont.bodyStrong)
                    }
                    
                }
            }
            .animation(.easeInOut(duration: 0.2), value: isRunning)
            .onAppear{
                StartTimer()
            }
            .onDisappear{
                timer?.invalidate()
            }
            
            Spacer();
            
            CButton(
                text: "Verify and continue",
                type: .primary,
                action: {
                    /// Directly going to onboarding: will change when backend implemented
                    self.appState.beginSession(
                        for: .init(
                            id: UUID(),
                            university: UUID(),
                            name: "User",
                            email: self.email,
                            profile: .student(.init(timings: [[nil]]))
                        )
                    );
                    self.router.popToRoot();
                    self.router.push(.bustop);
                }
            );
            
            CButton(
                text: "Wrong email? Go back",
                type: .text,
                action: {
                    self.router.pop();
                }
            );
        }
        .padding(Spacing.lg)
        .navigationBarBackButtonHidden(true);
       
    }
}

#Preview {
    
    let router = Router<AuthRoute>()
    let appState = AppState()
    
    StudentSignInOTP(email: "a@geu.ac.in")
        .environment(router)
        .environment(appState)
}

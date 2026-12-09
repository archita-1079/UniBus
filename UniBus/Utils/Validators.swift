//
//  Validators.swift
//  UniBus
//
//  Created by Super Charge 1 on 09/12/26.
//

import Foundation

enum Validator
{
    static func isValidEmail(_ email: String) -> Bool
    {
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#;

        return email.range(
            of: pattern,
            options: .regularExpression
        ) != nil;
    }

    static func hasMinimumLength(_ password: String) -> Bool
    {
        return password.count >= 10;
    }

    static func hasNumber(_ password: String) -> Bool
    {
        return password.contains { $0.isNumber; }
    }

    static func hasSymbol(_ password: String) -> Bool
    {
        return password.contains { !$0.isLetter && !$0.isNumber && !$0.isWhitespace; }
    }

    static func hasLetter(_ password: String) -> Bool
    {
        return password.contains { $0.isLetter; }
    }

    static func isValidPassword(_ password: String) -> Bool
    {
        return Self.hasMinimumLength(password) &&
        Self.hasNumber(password) &&
        Self.hasSymbol(password) &&
        Self.hasLetter(password);
    }
}

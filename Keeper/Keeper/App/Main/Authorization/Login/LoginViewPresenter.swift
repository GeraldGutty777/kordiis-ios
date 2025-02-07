//
//  LoginViewPresenter.swift
//  Keeper
//
//  Created by Matias Castillo on 03/02/2025.
//

import Combine
import UIKit

protocol LoginPresenterProtocol {
    func attachView(_ view: LoginViewProtocol)
    func updateEmail(_ text: String)
    func updatePassword(_ text: String)
}

final class LoginViewPresenter: LoginPresenterProtocol {
    
    private weak var view: LoginViewProtocol?
    private var cancellables = Set<AnyCancellable>()
    
    @Published private var emailText: String = ""
    @Published private var passwordText: String = ""

    private var isFormValidPublisher: AnyPublisher<Bool, Never> {
        return Publishers.CombineLatest($emailText, $passwordText)
            .map { email, password in
                return !email.isEmpty && !password.isEmpty && email.isValidEmail && password.count >= 8
            }
            .eraseToAnyPublisher()
    }

    func attachView(_ view: LoginViewProtocol) {
        self.view = view

        isFormValidPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isValid in
                self?.view?.updateLoginButton(isEnabled: isValid)
            }
            .store(in: &cancellables)
    }
    
    func updateEmail(_ text: String) { emailText = text }
    func updatePassword(_ text: String) { passwordText = text }
}

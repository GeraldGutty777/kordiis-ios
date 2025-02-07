//
//  RegisterPresenter.swift
//  Keeper
//
//  Created by Matias Castillo on 01/02/2025.
//

import Combine
import UIKit

protocol RegisterPresenterProtocol {
    func attachView(_ view: RegisterViewProtocol)
    func updateName(_ text: String)
    func updateEmail(_ text: String)
    func updatePassword(_ text: String)
}

final class RegisterPresenter: RegisterPresenterProtocol {
    
    private weak var view: RegisterViewProtocol?
    private var cancellables = Set<AnyCancellable>()
    
    @Published private var nameText: String = ""
    @Published private var emailText: String = ""
    @Published private var passwordText: String = ""

    private var isFormValidPublisher: AnyPublisher<Bool, Never> {
        return Publishers.CombineLatest3($nameText, $emailText, $passwordText)
            .map { name, email, password in
                return !name.isEmpty && !email.isEmpty && !password.isEmpty && email.isValidEmail && password.count >= 8
            }
            .eraseToAnyPublisher()
    }

    func attachView(_ view: RegisterViewProtocol) {
        self.view = view

        isFormValidPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isValid in
                self?.view?.updateCreateAccountButton(isEnabled: isValid)
            }
            .store(in: &cancellables)
    }
    
    func updateName(_ text: String) { nameText = text }
    func updateEmail(_ text: String) { emailText = text }
    func updatePassword(_ text: String) { passwordText = text }
}

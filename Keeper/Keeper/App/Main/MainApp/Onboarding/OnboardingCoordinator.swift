//
//  OnboardingCoordinator.swift
//  Keeper
//
//  Created by Matias Castillo on 08/02/2025.
//

import UIKit

enum PermissionType {
    case cameraAndMicrophone
    case heartBeat
    case contacts
}

protocol OnboardingNavigationDelegate: AnyObject {
    func skipTapped(from viewController: BaseViewController)
    func goToNextStep(permissionType: PermissionType)
    func goToNextStep(from viewController: BaseViewController)
    func openAlertStep(from viewController: BaseViewController, permissionType: PermissionType)
}

final class OnboardingCoordinator {

    var navigationController: UINavigationController

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    func start() {
        let startVC = OnboardingStartViewController()
        startVC.delegate = self
        navigationController.pushViewController(startVC, animated: true)
    }
}

extension OnboardingCoordinator: OnboardingNavigationDelegate {
    func goToNextStep(permissionType: PermissionType) {
        let nextVC: BaseViewController

        switch permissionType {
        case .cameraAndMicrophone:
            let contactsVC = OnboardingContactsViewController()
            contactsVC.delegate = self
            nextVC = contactsVC
        case .contacts:
            let revenueVC = OnboardingRevenueViewController()
            revenueVC.delegate = self
            nextVC = revenueVC
        case .heartBeat:
            let termsVC = TermsAndPrivacyViewController()
            termsVC.delegate = self
            nextVC = termsVC
        }

        navigationController.pushViewController(nextVC, animated: true)
    }

    func skipTapped(from viewController: BaseViewController) {
        let nextVC: BaseViewController
        let termsVC = TermsAndPrivacyViewController()
        termsVC.delegate = self
        nextVC = termsVC
        navigationController.pushViewController(nextVC, animated: true)
    }

    func goToNextStep(from viewController: BaseViewController) {
        let nextVC: BaseViewController

        switch viewController {
        case is OnboardingStartViewController:
            let cameraVC = OnboardingCameraViewController()
            cameraVC.delegate = self
            nextVC = cameraVC
        case is OnboardingCameraViewController:
            let contactsVC = OnboardingContactsViewController()
            contactsVC.delegate = self
            nextVC = contactsVC
        case is OnboardingContactsViewController:
            let revenueVC = OnboardingRevenueViewController()
            revenueVC.delegate = self
            nextVC = revenueVC
        case is OnboardingRevenueViewController:
            let termsVC = TermsAndPrivacyViewController()
            termsVC.delegate = self
            nextVC = termsVC
        default:
            return
        }

        navigationController.pushViewController(nextVC, animated: true)
    }

    func openAlertStep(from viewController: BaseViewController, permissionType: PermissionType) {
        DispatchQueue.main.async {
            let nextVC: BaseViewController

            let revenueVC = OnboardingAlertViewController(permissionType: permissionType)
            revenueVC.delegate = self

            nextVC = revenueVC

            nextVC.modalPresentationStyle = .fullScreen
            self.navigationController.pushViewController(nextVC, animated: true)
        }
    }
}

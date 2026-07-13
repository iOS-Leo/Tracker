//
//  OnboardingViewController.swift
//  Tracker
//
//  Created by Leo Gabuev on 04.07.2026.
//

import UIKit

final class OnboardingViewController: UIPageViewController {
    
    private let onboardingPages = [
        OnboardingPage(
            backgroundImage: UIImage(resource: .background1),
            title: "Отслеживайте только то, что хотите"
        ),
        OnboardingPage(
            backgroundImage: UIImage(resource: .background2),
            title: "Даже если это не литры воды и йога"
        )
    ]
    
    private lazy var pages: [UIViewController] = {
        onboardingPages.enumerated().map { index, page in
            let controller = OnboardingPageViewController(page: page)
            
            controller.onButtonTapped = { [weak self] in
                self?.handleButtonTap(at: index)
            }
            
            return controller
        }
    }()
    
    private lazy var pageControl: UIPageControl = {
        let pageControl = UIPageControl()
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        pageControl.numberOfPages = pages.count
        pageControl.currentPage = 0
        pageControl.currentPageIndicatorTintColor = .black
        pageControl.pageIndicatorTintColor = .lightGray
        return pageControl
    }()
    
    init() {
        super.init(
            transitionStyle: .scroll,
            navigationOrientation: .horizontal,
            options: nil
        )
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        dataSource = self
        delegate = self
        
        setupInitialPage()
        setupViews()
        setupConstraints()
    }
    
    private func setupInitialPage() {
        guard let firstPage = pages.first else { return }
        
        setViewControllers(
            [firstPage],
            direction: .forward,
            animated: false
        )
    }
    
    private func handleButtonTap(at index: Int) {
            finishOnboarding()
        }
    
    private func finishOnboarding() {
        UserDefaultsService.shared.hasSeenOnboarding = true
        
        view.window?.rootViewController = MainTabBarController()
    }
    
    private func setupViews() {
        view.addSubview(pageControl)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pageControl.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -134)
        ])
    }
}

extension OnboardingViewController: UIPageViewControllerDataSource {
    
    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerBefore viewController: UIViewController
    ) -> UIViewController? {
        
        guard let index = pages.firstIndex(of: viewController),
              index > 0 else {
            return nil
        }
        
        return pages[index - 1]
    }
    
    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerAfter viewController: UIViewController
    ) -> UIViewController? {
        
        guard let index = pages.firstIndex(of: viewController),
              index < pages.count - 1 else {
            return nil
        }
        
        return pages[index + 1]
    }
}

extension OnboardingViewController: UIPageViewControllerDelegate {
    
    func pageViewController(
        _ pageViewController: UIPageViewController,
        didFinishAnimating finished: Bool,
        previousViewControllers: [UIViewController],
        transitionCompleted completed: Bool
    ) {
        
        guard
            completed,
            let currentVC = viewControllers?.first,
            let index = pages.firstIndex(of: currentVC)
        else {
            return
        }
        pageControl.currentPage = index
    }
}

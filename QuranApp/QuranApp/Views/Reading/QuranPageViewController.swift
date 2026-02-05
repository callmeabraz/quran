import SwiftUI
import UIKit

/// SwiftUI wrapper for UIPageViewController with page-curl animation
struct QuranPageViewController: UIViewControllerRepresentable {
    @Binding var currentPage: Int
    @EnvironmentObject var quranViewModel: QuranViewModel
    @EnvironmentObject var settingsViewModel: SettingsViewModel

    let totalPages = 604

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIPageViewController {
        let pageViewController = UIPageViewController(
            transitionStyle: .pageCurl,
            navigationOrientation: .horizontal,
            options: [.spineLocation: NSNumber(value: UIPageViewController.SpineLocation.min.rawValue)]
        )

        pageViewController.dataSource = context.coordinator
        pageViewController.delegate = context.coordinator
        pageViewController.isDoubleSided = false

        // Set initial page
        if let initialVC = context.coordinator.viewController(for: currentPage) {
            pageViewController.setViewControllers(
                [initialVC],
                direction: .forward,
                animated: false
            )
        }

        return pageViewController
    }

    func updateUIViewController(_ pageViewController: UIPageViewController, context: Context) {
        // Check if we need to navigate to a different page
        guard let currentVC = pageViewController.viewControllers?.first as? PageHostingController,
              currentVC.pageNumber != currentPage else {
            return
        }

        // Determine navigation direction for RTL
        // In RTL: higher page numbers are to the LEFT (reverse direction)
        let direction: UIPageViewController.NavigationDirection = currentPage > currentVC.pageNumber ? .reverse : .forward

        if let newVC = context.coordinator.viewController(for: currentPage) {
            pageViewController.setViewControllers(
                [newVC],
                direction: direction,
                animated: true
            )
        }
    }

    class Coordinator: NSObject, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
        var parent: QuranPageViewController

        init(_ parent: QuranPageViewController) {
            self.parent = parent
        }

        func viewController(for pageNumber: Int) -> PageHostingController? {
            guard pageNumber >= 1 && pageNumber <= parent.totalPages else {
                return nil
            }

            let pageView = SinglePageView(pageNumber: pageNumber)
                .environmentObject(parent.quranViewModel)
                .environmentObject(parent.settingsViewModel)

            let hostingController = PageHostingController(rootView: AnyView(pageView))
            hostingController.pageNumber = pageNumber
            return hostingController
        }

        // MARK: - UIPageViewControllerDataSource

        func pageViewController(
            _ pageViewController: UIPageViewController,
            viewControllerBefore viewController: UIViewController
        ) -> UIViewController? {
            guard let hostingController = viewController as? PageHostingController else {
                return nil
            }

            // RTL: "before" in visual terms is higher page number (swipe right to go back)
            let nextPageNumber = hostingController.pageNumber + 1
            return self.viewController(for: nextPageNumber)
        }

        func pageViewController(
            _ pageViewController: UIPageViewController,
            viewControllerAfter viewController: UIViewController
        ) -> UIViewController? {
            guard let hostingController = viewController as? PageHostingController else {
                return nil
            }

            // RTL: "after" in visual terms is lower page number (swipe left to go forward)
            let prevPageNumber = hostingController.pageNumber - 1
            return self.viewController(for: prevPageNumber)
        }

        // MARK: - UIPageViewControllerDelegate

        func pageViewController(
            _ pageViewController: UIPageViewController,
            didFinishAnimating finished: Bool,
            previousViewControllers: [UIViewController],
            transitionCompleted completed: Bool
        ) {
            guard completed,
                  let hostingController = pageViewController.viewControllers?.first as? PageHostingController else {
                return
            }

            DispatchQueue.main.async {
                self.parent.currentPage = hostingController.pageNumber
                // Clear verse selection when page changes
                self.parent.quranViewModel.deselectVerse()
            }
        }
    }
}

/// Hosting controller that stores the page number
class PageHostingController: UIHostingController<AnyView> {
    var pageNumber: Int = 1
}

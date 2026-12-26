import UIKit

protocol FilterBarViewDelegate: AnyObject {
    func filterBarView(_ filterBarView: FilterBarView, didSelect filter: ProductFilter)
}

final class FilterBarView: UIView {
    weak var delegate: FilterBarViewDelegate?

    private let scrollView = UIScrollView()
    private let stackView = UIStackView()
    private let indicator = UIView()
    private var buttons: [UIButton] = []
    private var selectedFilter: ProductFilter = .all
    private var indicatorLeading: NSLayoutConstraint?
    private var indicatorWidth: NSLayoutConstraint?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        return nil
    }

    func select(_ filter: ProductFilter, animated: Bool) {
        selectedFilter = filter
        updateButtons()
        layoutIfNeeded()
        moveIndicator(animated: animated)
        scrollSelectedButtonIntoView()
    }

    private func setup() {
        backgroundColor = .white

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsHorizontalScrollIndicator = false
        addSubview(scrollView)

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.spacing = 20
        stackView.alignment = .center
        scrollView.addSubview(stackView)

        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.backgroundColor = .black
        scrollView.addSubview(indicator)

        for filter in ProductFilter.allCases {
            let button = UIButton(type: .system)
            button.setTitle(filter.rawValue, for: .normal)
            button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
            button.tag = ProductFilter.allCases.firstIndex(of: filter) ?? 0
            button.addTarget(self, action: #selector(filterTapped(_:)), for: .touchUpInside)
            buttons.append(button)
            stackView.addArrangedSubview(button)
        }

        indicatorLeading = indicator.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor)
        indicatorWidth = indicator.widthAnchor.constraint(equalToConstant: 24)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor),

            stackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 8),
            stackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -10),
            stackView.heightAnchor.constraint(equalTo: scrollView.frameLayoutGuide.heightAnchor, constant: -18),

            indicator.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            indicator.heightAnchor.constraint(equalToConstant: 2),
            indicatorLeading!,
            indicatorWidth!
        ])

        updateButtons()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        moveIndicator(animated: false)
    }

    @objc private func filterTapped(_ sender: UIButton) {
        let filter = ProductFilter.allCases[sender.tag]
        select(filter, animated: true)
        delegate?.filterBarView(self, didSelect: filter)
    }

    private func updateButtons() {
        for (index, button) in buttons.enumerated() {
            let filter = ProductFilter.allCases[index]
            let isSelected = filter == selectedFilter
            button.setTitleColor(isSelected ? .black : .gray, for: .normal)
        }
    }

    private func moveIndicator(animated: Bool) {
        guard let index = ProductFilter.allCases.firstIndex(of: selectedFilter) else { return }
        let button = buttons[index]
        // Координаты нужны в content scroll view, а не в видимой области после прокрутки.
        let frame = button.convert(button.bounds, to: scrollView)
        indicatorLeading?.constant = frame.minX + scrollView.contentOffset.x
        indicatorWidth?.constant = frame.width

        let animations = {
            self.scrollView.layoutIfNeeded()
        }
        if animated {
            UIView.animate(withDuration: 0.25, animations: animations)
        } else {
            animations()
        }
    }

    private func scrollSelectedButtonIntoView() {
        guard let index = ProductFilter.allCases.firstIndex(of: selectedFilter) else { return }
        let button = buttons[index]
        let frame = button.convert(button.bounds, to: scrollView)
        let contentFrame = frame.offsetBy(dx: scrollView.contentOffset.x, dy: scrollView.contentOffset.y)
        scrollView.scrollRectToVisible(contentFrame.insetBy(dx: -24, dy: 0), animated: true)
    }
}

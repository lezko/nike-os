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
    private var stackHeightConstraint: NSLayoutConstraint?
    private var stackTopConstraint: NSLayoutConstraint?
    private var stackBottomConstraint: NSLayoutConstraint?
    private var isAnimatingIndicator = false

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

    /// При нулевой высоте внутренние вертикальные ограничения больше не требуют положительный размер.
    func setCollapsed(_ collapsed: Bool) {
        stackHeightConstraint?.isActive = !collapsed
        stackTopConstraint?.isActive = !collapsed
        stackBottomConstraint?.isActive = !collapsed
        scrollView.isHidden = collapsed
        isUserInteractionEnabled = !collapsed
    }

    private func setup() {
        backgroundColor = .white
        clipsToBounds = true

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
        indicator.isUserInteractionEnabled = false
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

        let leading = indicator.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor)
        let width = indicator.widthAnchor.constraint(equalToConstant: 24)
        let stackHeight = stackView.heightAnchor.constraint(
            equalTo: scrollView.frameLayoutGuide.heightAnchor,
            constant: -18
        )
        let stackTop = stackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 8)
        let stackBottom = stackView.bottomAnchor.constraint(
            equalTo: scrollView.contentLayoutGuide.bottomAnchor,
            constant: -10
        )
        indicatorLeading = leading
        indicatorWidth = width
        stackHeightConstraint = stackHeight
        stackTopConstraint = stackTop
        stackBottomConstraint = stackBottom

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor),

            stackTop,
            stackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -16),
            stackBottom,
            stackHeight,

            indicator.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            indicator.heightAnchor.constraint(equalToConstant: 2),
            leading,
            width
        ])

        updateButtons()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard !scrollView.isHidden, bounds.height > 0, !isAnimatingIndicator else { return }
        // Во время layout только обновляем константы: повторный layoutIfNeeded здесь ломает анимацию.
        updateIndicatorPosition()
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

    private func selectedLabelFrame() -> CGRect? {
        guard let index = ProductFilter.allCases.firstIndex(of: selectedFilter) else { return nil }
        let button = buttons[index]
        // Индикатор привязан к contentLayoutGuide, поэтому нужна позиция в координатах контента.
        // convert(to: scrollView) уже возвращает эту систему: bounds.origin у scrollView равен contentOffset.
        // Повторное сложение с contentOffset сдвигает линию вправо после прокрутки.
        let label = button.titleLabel ?? button
        let frame = label.convert(label.bounds, to: scrollView)
        guard frame.width > 0 else { return nil }
        return frame
    }

    private func updateIndicatorPosition() {
        guard let frame = selectedLabelFrame() else { return }
        indicatorLeading?.constant = frame.minX
        indicatorWidth?.constant = frame.width
    }

    private func moveIndicator(animated: Bool) {
        updateIndicatorPosition()

        let animations = {
            self.layoutIfNeeded()
        }
        if animated {
            isAnimatingIndicator = true
            UIView.animate(withDuration: 0.25, animations: animations) { [weak self] _ in
                self?.isAnimatingIndicator = false
                self?.updateIndicatorPosition()
            }
        } else {
            animations()
        }
    }

    private func scrollSelectedButtonIntoView() {
        guard let frame = selectedLabelFrame() else { return }
        scrollView.scrollRectToVisible(frame.insetBy(dx: -24, dy: 0), animated: true)
    }
}

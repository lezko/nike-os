import UIKit

/// Поле с подписью на верхней границе, как на макете регистрации.
private final class FloatingLabelField: UIView {
    let textField = UITextField()
    private let titleLabel = UILabel()
    private let borderView = UIView()
    private var textTrailing: NSLayoutConstraint?

    init(title: String) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false

        borderView.translatesAutoresizingMaskIntoConstraints = false
        borderView.layer.borderWidth = 1
        borderView.layer.borderColor = UIColor(white: 0.58, alpha: 1).cgColor
        borderView.layer.cornerRadius = 8
        borderView.backgroundColor = .white
        addSubview(borderView)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = " \(title) "
        titleLabel.font = .systemFont(ofSize: 13)
        titleLabel.textColor = UIColor(white: 0.45, alpha: 1)
        titleLabel.backgroundColor = .white
        addSubview(titleLabel)

        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.borderStyle = .none
        textField.font = .systemFont(ofSize: 16)
        textField.textColor = .black
        textField.tintColor = .black
        textField.returnKeyType = .done
        addSubview(textField)

        let trailing = textField.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14)
        textTrailing = trailing

        NSLayoutConstraint.activate([
            borderView.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            borderView.leadingAnchor.constraint(equalTo: leadingAnchor),
            borderView.trailingAnchor.constraint(equalTo: trailingAnchor),
            borderView.bottomAnchor.constraint(equalTo: bottomAnchor),

            titleLabel.centerYAnchor.constraint(equalTo: borderView.topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),

            textField.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            trailing,
            textField.centerYAnchor.constraint(equalTo: borderView.centerYAnchor),
            textField.heightAnchor.constraint(equalToConstant: 28)
        ])
    }

    required init?(coder: NSCoder) {
        return nil
    }

    func setTrailingView(_ view: UIView) {
        view.translatesAutoresizingMaskIntoConstraints = false
        addSubview(view)
        textTrailing?.isActive = false
        textField.trailingAnchor.constraint(equalTo: view.leadingAnchor, constant: -8).isActive = true
        NSLayoutConstraint.activate([
            view.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            view.centerYAnchor.constraint(equalTo: borderView.centerYAnchor),
            view.widthAnchor.constraint(equalToConstant: 28),
            view.heightAnchor.constraint(equalToConstant: 28)
        ])
    }
}

final class RegistrationViewController: UIViewController, UITextFieldDelegate {
    private let toolbarView = UIView()
    private let cancelButton = UIButton(type: .system)
    private let domainLabel = UILabel()
    private let textSizeLabel = UILabel()
    private let reloadIcon = UIImageView()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let logoView = UIImageView()
    private let titleLabel = UILabel()
    private let emailField = FloatingLabelField(title: "Email")
    private let codeField = FloatingLabelField(title: "Code")
    private let firstNameField = FloatingLabelField(title: "First name")
    private let surnameField = FloatingLabelField(title: "Surname")
    private let passwordField = FloatingLabelField(title: "Password")
    private let birthdayField = FloatingLabelField(title: "Birthday")
    private let passwordToggle = UIButton(type: .system)
    private let calendarButton = UIButton(type: .system)
    private let lengthHint = UILabel()
    private let complexityHint = UILabel()
    private let birthdayPicker = UIDatePicker()
    private let hintLabel = UILabel()
    private weak var activeField: UIView?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupViews()
        setupKeyboardDismiss()
        observeKeyboard()
        updatePasswordHints()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupViews() {
        toolbarView.translatesAutoresizingMaskIntoConstraints = false
        toolbarView.backgroundColor = UIColor(white: 0.97, alpha: 1)
        view.addSubview(toolbarView)

        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.setTitleColor(.systemBlue, for: .normal)
        cancelButton.titleLabel?.font = .systemFont(ofSize: 17)
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        toolbarView.addSubview(cancelButton)

        domainLabel.translatesAutoresizingMaskIntoConstraints = false
        domainLabel.text = "accounts.nike.com"
        domainLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        domainLabel.textColor = .black
        domainLabel.textAlignment = .center
        toolbarView.addSubview(domainLabel)

        // aA и reload только повторяют вид панели браузера и ничего не открывают.
        textSizeLabel.translatesAutoresizingMaskIntoConstraints = false
        textSizeLabel.text = "aA"
        textSizeLabel.font = .systemFont(ofSize: 17)
        textSizeLabel.textColor = .systemBlue
        textSizeLabel.isAccessibilityElement = false
        toolbarView.addSubview(textSizeLabel)

        reloadIcon.translatesAutoresizingMaskIntoConstraints = false
        reloadIcon.image = UIImage(systemName: "arrow.clockwise")
        reloadIcon.tintColor = .systemBlue
        reloadIcon.contentMode = .scaleAspectFit
        reloadIcon.isAccessibilityElement = false
        toolbarView.addSubview(reloadIcon)

        let toolbarLine = UIView()
        toolbarLine.translatesAutoresizingMaskIntoConstraints = false
        toolbarLine.backgroundColor = UIColor(white: 0.82, alpha: 1)
        toolbarView.addSubview(toolbarLine)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
        view.addSubview(scrollView)

        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)

        logoView.translatesAutoresizingMaskIntoConstraints = false
        logoView.image = UIImage(named: "logo_nike_white")?.withRenderingMode(.alwaysTemplate)
        logoView.tintColor = .black
        logoView.contentMode = .scaleAspectFit
        contentView.addSubview(logoView)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.numberOfLines = 0
        let titleParagraph = NSMutableParagraphStyle()
        titleParagraph.lineSpacing = 2
        titleLabel.attributedText = NSAttributedString(
            string: "Now let's make you a Nike Member.",
            attributes: [
                .font: UIFont.systemFont(ofSize: 28, weight: .bold),
                .foregroundColor: UIColor.black,
                .paragraphStyle: titleParagraph
            ]
        )
        contentView.addSubview(titleLabel)

        emailField.textField.keyboardType = .emailAddress
        emailField.textField.autocapitalizationType = .none
        emailField.textField.autocorrectionType = .no
        codeField.textField.keyboardType = .numberPad
        passwordField.textField.isSecureTextEntry = true
        passwordField.textField.textContentType = .newPassword
        passwordField.textField.addTarget(self, action: #selector(passwordChanged), for: .editingChanged)

        passwordToggle.setImage(UIImage(systemName: "eye"), for: .normal)
        passwordToggle.tintColor = .black
        passwordToggle.addTarget(self, action: #selector(togglePasswordVisibility), for: .touchUpInside)
        passwordField.setTrailingView(passwordToggle)

        calendarButton.setImage(UIImage(systemName: "calendar"), for: .normal)
        calendarButton.tintColor = .black
        calendarButton.addTarget(self, action: #selector(focusBirthday), for: .touchUpInside)
        birthdayField.setTrailingView(calendarButton)

        birthdayPicker.datePickerMode = .date
        birthdayPicker.preferredDatePickerStyle = .wheels
        birthdayPicker.maximumDate = Date()
        birthdayPicker.addTarget(self, action: #selector(birthdayChanged), for: .valueChanged)
        birthdayField.textField.inputView = birthdayPicker

        for field in [emailField, codeField, firstNameField, surnameField, passwordField, birthdayField] {
            field.textField.delegate = self
        }
        contentView.addSubview(emailField)
        contentView.addSubview(codeField)
        contentView.addSubview(passwordField)
        contentView.addSubview(birthdayField)

        configureHint(lengthHint)
        configureHint(complexityHint)
        contentView.addSubview(lengthHint)
        contentView.addSubview(complexityHint)

        hintLabel.translatesAutoresizingMaskIntoConstraints = false
        hintLabel.text = "Get a Nike Member Reward on your birthday."
        hintLabel.font = .systemFont(ofSize: 13)
        hintLabel.textColor = UIColor(white: 0.45, alpha: 1)
        contentView.addSubview(hintLabel)

        let nameStack = UIStackView(arrangedSubviews: [firstNameField, surnameField])
        nameStack.translatesAutoresizingMaskIntoConstraints = false
        nameStack.axis = .horizontal
        nameStack.spacing = 12
        nameStack.distribution = .fillEqually
        contentView.addSubview(nameStack)

        NSLayoutConstraint.activate([
            toolbarView.topAnchor.constraint(equalTo: view.topAnchor),
            toolbarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbarView.heightAnchor.constraint(equalToConstant: 56),

            cancelButton.leadingAnchor.constraint(equalTo: toolbarView.leadingAnchor, constant: 16),
            cancelButton.centerYAnchor.constraint(equalTo: toolbarView.centerYAnchor),

            domainLabel.centerXAnchor.constraint(equalTo: toolbarView.centerXAnchor),
            domainLabel.centerYAnchor.constraint(equalTo: toolbarView.centerYAnchor),

            reloadIcon.trailingAnchor.constraint(equalTo: toolbarView.trailingAnchor, constant: -16),
            reloadIcon.centerYAnchor.constraint(equalTo: toolbarView.centerYAnchor),
            reloadIcon.widthAnchor.constraint(equalToConstant: 20),
            reloadIcon.heightAnchor.constraint(equalToConstant: 20),

            textSizeLabel.trailingAnchor.constraint(equalTo: reloadIcon.leadingAnchor, constant: -16),
            textSizeLabel.centerYAnchor.constraint(equalTo: toolbarView.centerYAnchor),

            toolbarLine.leadingAnchor.constraint(equalTo: toolbarView.leadingAnchor),
            toolbarLine.trailingAnchor.constraint(equalTo: toolbarView.trailingAnchor),
            toolbarLine.bottomAnchor.constraint(equalTo: toolbarView.bottomAnchor),
            toolbarLine.heightAnchor.constraint(equalToConstant: 1 / UIScreen.main.scale),

            scrollView.topAnchor.constraint(equalTo: toolbarView.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),

            logoView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 28),
            logoView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 32),
            logoView.widthAnchor.constraint(equalToConstant: 53),
            logoView.heightAnchor.constraint(equalToConstant: 19),

            titleLabel.topAnchor.constraint(equalTo: logoView.bottomAnchor, constant: 28),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 32),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -32),

            emailField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 28),
            emailField.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            emailField.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            emailField.heightAnchor.constraint(equalToConstant: 62),

            codeField.topAnchor.constraint(equalTo: emailField.bottomAnchor, constant: 16),
            codeField.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            codeField.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),
            codeField.heightAnchor.constraint(equalToConstant: 62),

            nameStack.topAnchor.constraint(equalTo: codeField.bottomAnchor, constant: 16),
            nameStack.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            nameStack.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),
            nameStack.heightAnchor.constraint(equalToConstant: 62),

            passwordField.topAnchor.constraint(equalTo: nameStack.bottomAnchor, constant: 16),
            passwordField.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            passwordField.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),
            passwordField.heightAnchor.constraint(equalToConstant: 62),

            lengthHint.topAnchor.constraint(equalTo: passwordField.bottomAnchor, constant: 12),
            lengthHint.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            lengthHint.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),

            complexityHint.topAnchor.constraint(equalTo: lengthHint.bottomAnchor, constant: 8),
            complexityHint.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            complexityHint.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),

            birthdayField.topAnchor.constraint(equalTo: complexityHint.bottomAnchor, constant: 20),
            birthdayField.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            birthdayField.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),
            birthdayField.heightAnchor.constraint(equalToConstant: 62),

            hintLabel.topAnchor.constraint(equalTo: birthdayField.bottomAnchor, constant: 8),
            hintLabel.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            hintLabel.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),
            hintLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }

    private func configureHint(_ label: UILabel) {
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 15)
        label.numberOfLines = 0
    }

    private func setupKeyboardDismiss() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(endEditingNow))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    func textFieldDidBeginEditing(_ textField: UITextField) {
        activeField = textField.superview
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    private func observeKeyboard() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChange(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
    }

    @objc private func keyboardWillChange(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }
        let keyboardFrame = view.convert(frame, from: nil)
        let overlap = max(0, view.bounds.maxY - keyboardFrame.minY)
        scrollView.contentInset.bottom = overlap
        scrollView.verticalScrollIndicatorInsets.bottom = overlap

        if let activeField {
            let fieldFrame = activeField.convert(activeField.bounds, to: scrollView)
            scrollView.scrollRectToVisible(fieldFrame.insetBy(dx: 0, dy: -16), animated: true)
        }
    }

    @objc private func passwordChanged() {
        updatePasswordHints()
    }

    private func updatePasswordHints() {
        let password = passwordField.textField.text ?? ""
        let hasLength = password.count >= 8
        let hasComplexity = password.rangeOfCharacter(from: .uppercaseLetters) != nil
            && password.rangeOfCharacter(from: .lowercaseLetters) != nil
            && password.rangeOfCharacter(from: .decimalDigits) != nil
        applyHint(lengthHint, text: "Minimum of 8 characters", satisfied: hasLength)
        applyHint(
            complexityHint,
            text: "Uppercase, lowercase letters and one number",
            satisfied: hasComplexity
        )
    }

    private func applyHint(_ label: UILabel, text: String, satisfied: Bool) {
        let color = satisfied
            ? UIColor(red: 0.22, green: 0.62, blue: 0.27, alpha: 1)
            : UIColor(white: 0.45, alpha: 1)
        let mark = satisfied ? "✓  " : "○  "
        label.text = mark + text
        label.textColor = color
    }

    @objc private func togglePasswordVisibility() {
        passwordField.textField.isSecureTextEntry.toggle()
        let imageName = passwordField.textField.isSecureTextEntry ? "eye" : "eye.slash"
        passwordToggle.setImage(UIImage(systemName: imageName), for: .normal)
    }

    @objc private func focusBirthday() {
        birthdayField.textField.becomeFirstResponder()
    }

    @objc private func birthdayChanged() {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        birthdayField.textField.text = formatter.string(from: birthdayPicker.date)
    }

    @objc private func endEditingNow() {
        view.endEditing(true)
    }

    @objc private func cancelTapped() {
        // Регистрация учебная: данные никуда не отправляются, окно просто закрывается.
        dismiss(animated: true)
    }
}

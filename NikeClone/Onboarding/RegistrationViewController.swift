import UIKit

final class RegistrationViewController: UIViewController, UITextFieldDelegate {
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let cancelButton = UIButton(type: .system)
    private let logoView = UIImageView()
    private let titleLabel = UILabel()
    private let emailField = UITextField()
    private let codeField = UITextField()
    private let firstNameField = UITextField()
    private let surnameField = UITextField()
    private let passwordField = UITextField()
    private let birthdayField = UITextField()
    private let birthdayPicker = UIDatePicker()
    private let hintLabel = UILabel()
    private weak var activeField: UIView?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupViews()
        setupKeyboardDismiss()
        observeKeyboard()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupViews() {
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.setTitleColor(.systemBlue, for: .normal)
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        view.addSubview(cancelButton)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)

        logoView.translatesAutoresizingMaskIntoConstraints = false
        logoView.image = UIImage(named: "logo_nike_white")?.withRenderingMode(.alwaysTemplate)
        logoView.tintColor = .black
        logoView.contentMode = .scaleAspectFit
        contentView.addSubview(logoView)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Now let's make you a Nike Member."
        titleLabel.font = .systemFont(ofSize: 26, weight: .bold)
        titleLabel.numberOfLines = 0
        contentView.addSubview(titleLabel)

        configure(field: emailField, placeholder: "Email")
        emailField.keyboardType = .emailAddress
        emailField.autocapitalizationType = .none
        configure(field: codeField, placeholder: "Code")
        codeField.keyboardType = .numberPad
        configure(field: firstNameField, placeholder: "First name")
        configure(field: surnameField, placeholder: "Surname")
        configure(field: passwordField, placeholder: "Password")
        passwordField.isSecureTextEntry = true
        configure(field: birthdayField, placeholder: "Birthday")

        birthdayPicker.datePickerMode = .date
        birthdayPicker.preferredDatePickerStyle = .wheels
        birthdayPicker.maximumDate = Date()
        birthdayPicker.addTarget(self, action: #selector(birthdayChanged), for: .valueChanged)
        birthdayField.inputView = birthdayPicker

        hintLabel.translatesAutoresizingMaskIntoConstraints = false
        hintLabel.text = "Get a Nike Member Reward on your birthday."
        hintLabel.font = .systemFont(ofSize: 13)
        hintLabel.textColor = .darkGray
        contentView.addSubview(hintLabel)

        let nameStack = UIStackView(arrangedSubviews: [firstNameField, surnameField])
        nameStack.translatesAutoresizingMaskIntoConstraints = false
        nameStack.axis = .horizontal
        nameStack.spacing = 12
        nameStack.distribution = .fillEqually
        contentView.addSubview(nameStack)

        NSLayoutConstraint.activate([
            cancelButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            cancelButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            scrollView.topAnchor.constraint(equalTo: cancelButton.bottomAnchor, constant: 8),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),

            logoView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            logoView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            logoView.widthAnchor.constraint(equalToConstant: 64),
            logoView.heightAnchor.constraint(equalToConstant: 24),

            titleLabel.topAnchor.constraint(equalTo: logoView.bottomAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            emailField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            emailField.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            emailField.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            emailField.heightAnchor.constraint(equalToConstant: 52),

            codeField.topAnchor.constraint(equalTo: emailField.bottomAnchor, constant: 16),
            codeField.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            codeField.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),
            codeField.heightAnchor.constraint(equalToConstant: 52),

            nameStack.topAnchor.constraint(equalTo: codeField.bottomAnchor, constant: 16),
            nameStack.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            nameStack.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),
            nameStack.heightAnchor.constraint(equalToConstant: 52),

            passwordField.topAnchor.constraint(equalTo: nameStack.bottomAnchor, constant: 16),
            passwordField.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            passwordField.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),
            passwordField.heightAnchor.constraint(equalToConstant: 52),

            birthdayField.topAnchor.constraint(equalTo: passwordField.bottomAnchor, constant: 16),
            birthdayField.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            birthdayField.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),
            birthdayField.heightAnchor.constraint(equalToConstant: 52),

            hintLabel.topAnchor.constraint(equalTo: birthdayField.bottomAnchor, constant: 8),
            hintLabel.leadingAnchor.constraint(equalTo: emailField.leadingAnchor),
            hintLabel.trailingAnchor.constraint(equalTo: emailField.trailingAnchor),
            hintLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -32)
        ])
    }

    private func configure(field: UITextField, placeholder: String) {
        field.translatesAutoresizingMaskIntoConstraints = false
        field.placeholder = placeholder
        field.borderStyle = .roundedRect
        field.delegate = self
        field.returnKeyType = .done
        contentView.addSubview(field)
    }

    private func setupKeyboardDismiss() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(endEditingNow))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    func textFieldDidBeginEditing(_ textField: UITextField) {
        activeField = textField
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

    @objc private func birthdayChanged() {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        birthdayField.text = formatter.string(from: birthdayPicker.date)
    }

    @objc private func endEditingNow() {
        view.endEditing(true)
    }

    @objc private func cancelTapped() {
        // Регистрация учебная: данные никуда не отправляются, окно просто закрывается.
        dismiss(animated: true)
    }
}

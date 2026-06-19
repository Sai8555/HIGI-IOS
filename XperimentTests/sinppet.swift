import UIKit

class SignUpViewController: UIViewController {
    
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var confirmPasswordTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var rememberMeButton: UIButton!
    @IBOutlet weak var loginButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        usernameTextField.delegate = self
        passwordTextField.delegate = self
        confirmPasswordTextField.delegate = self
        emailTextField.delegate = self
        
        rememberMeButton.addTarget(self, action: #selector(handleRememberMeToggle), for: .touchUpInside)
        loginButton.addTarget(self, action: #selector(signUp), for: .touchUpInside)
    }
    
    @objc func handleRememberMeToggle(_ sender: UIButton) {
        // Implement logic to toggle the "Remember Me" status
    }
    
    @objc func signUp() {
        let username = usernameTextField.text ?? ""
        let password = passwordTextField.text ?? ""
        let confirmPassword = confirmPasswordTextField.text ?? ""
        
        if password != confirmPassword {
            showToast(message: "Passwords do not match!")
            return
        }
        
        // Send authentication data to the server
        // Assume you have a method called authenticate(signupRequest: AuthRequest) that takes an object of type AuthRequest and returns a token
        
        let authRequest = AuthRequest(username: username, password: password)
        authenticate(signupRequest: authRequest)
    }
    
    func showToast(message: String) {
        // ImplementToast function to display a message in the center of the view controller
    }

}

struct AuthRequest: Encodable {
    let username: String
    let password: String
}


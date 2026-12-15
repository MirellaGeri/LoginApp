//
//  SignUpViewController.swift
//  LoginApp
//
//  Created by Turno Mananas on 02/12/2026.
//

import UIKit
import FirebaseAuth

class SignUpViewController: UIViewController {
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var confirmPasswordTextField: UITextField!
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    

    @IBAction func signUp(_ sender: Any) {
        let username = usernameTextField.text ?? ""
        let password = passwordTextField.text ?? ""
        Auth.auth().createUser(withEmail: username, password: password){[unowned self] authResult, error in if let error = error {
            //Mostrar error al usuario
            print(error.localizedDescription)
            return
            }
            //Mostrar resultado correcto al usuario
            print("User created succcesfully")
            let alert = UIAlertController(title: "Account created!", message: "User created succcesfully.", preferredStyle: .alert)
            let okAction = UIAlertAction(title: "OK", style: .default){ _ in
                self.navigationController?.popViewController(animated: true)
            }
            alert.addAction(okAction)
            self.present(alert,animated: true)
        }
    }
}

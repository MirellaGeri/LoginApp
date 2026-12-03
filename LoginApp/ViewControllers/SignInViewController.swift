//
//  ViewController.swift
//  LoginApp
//
//  Created by Turno Mananas on 02/12/2026.
//

import UIKit
import FirebaseAuth

class SignInViewController: UIViewController {
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet var keyboardConstraint: NSLayoutConstraint!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        //Para casos de mensajeria
        keyboardConstraint.isActive = false
        registerForKeyboardNotifications()
    }
    //ayuda mucho en el momento que tengas contenido que se tenga que ver por encima del teclado como en mensajeria
    override func keyboardWillShow(_ notification: Notification) {
            keyboardConstraint.isActive = true
        }
    override func keyboardWillHide(_ notification: Notification) {
        keyboardConstraint.isActive = false
    }
    deinit {
        unregisterForKeyboardNotifications()
    }
    
    @IBAction func signIn(_ sender: Any) {
        let username = usernameTextField.text ?? ""
        let password = passwordTextField.text ?? ""
        
        //cuando tienes una funcion lambda y dentro tiene un self
        //mejor usar unowned self dos cosas que apuntan a si misma uno apunta con fuerza y la otro debil
        //y que no entre en un bucle o usar weak self pero controlar por dentro
        //guard let strongSelf = self else {return}
        
        Auth.auth().signIn(withEmail: username, password: password){[unowned self] authResult, error in
            if let error = error {
                //Mostrar error al usuario
                print(error.localizedDescription)
                return
            }
            //Navegar a la Home
            print("User signed in succcesfully")
            performSegue(withIdentifier: "NavigateToHome", sender: nil)
        }
    }
    
    
}


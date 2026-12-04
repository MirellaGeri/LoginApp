//
//  ViewController.swift
//  LoginApp
//
//  Created by Turno Mananas on 02/12/2026.
//

import UIKit
import FirebaseAuth
import FirebaseCore
import GoogleSignIn

class SignInViewController: UIViewController {
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet var keyboardConstraint: NSLayoutConstraint!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if Auth.auth().currentUser != nil{
            navigateToHome()
        }
        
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
            navigateToHome()
        }
    }
    @IBAction func singInWithGoogle(_ sender:Any){
        guard let clientID = FirebaseApp.app()?.options.clientID else { return }
        
        // Create Google Sign In configuration object.
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        
        // Start the sign en su flujo!
        GIDSignIn.sharedInstance.signIn(withPresenting: self) { result, error in
            if let error = error {
              //TODO: Mostrar error al usuario
                print(error.localizedDescription)
              return
            }
            
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString
                    else {
                print("Cannot retrieve user token")
                return
            }
            let credential = GoogleAuthProvider.credential(withIDToken: idToken,accessToken: user.accessToken.tokenString)
            self.signIn(with: credential)
        }
    }
    func signIn(with credential: AuthCredential){
        Auth.auth().signIn(with: credential) { [unowned self] result, error in
          if let error = error {
            //TODO: Mostrar error al usuario
              print(error.localizedDescription)
            return
          }
          // At this point, our user is signed in
            print("User signed in succcesfully")
            navigateToHome()
        }
    }
    func navigateToHome(){
        performSegue(withIdentifier: "NavigateToHome", sender: nil)
    }
}


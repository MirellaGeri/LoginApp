//
//  SettingsViewController.swift
//  LoginApp
//
//  Created by Turno Mananas on 04/12/2026.
//

import UIKit
import FirebaseAuth
class SettingsViewController: UIViewController {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        loadUserInfo()
        
    }
    private func loadUserInfo(){
        guard let user = Auth.auth().currentUser else {
            return
        }
        let cleanName = (user.displayName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        nameLabel.text = cleanName.isEmpty ? "Google User" : cleanName
        emailLabel.text = user.email ?? "Sin correo disponible"
    }
    @IBAction func signOut(_ sender: Any){
        do {
          try Auth.auth().signOut()
        } catch let signOutError as NSError {
          print("Error signing out: %@", signOutError)
        }
        //Salir e ir a Login:
        self.navigationController?.navigationController?.popToRootViewController(animated: true)
    }

}

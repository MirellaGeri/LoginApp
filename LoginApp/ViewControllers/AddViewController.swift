//
//  AddViewController.swift
//  LoginApp
//
//  Created by Turno Mananas on 10/12/2026.
//

import UIKit

class AddViewController: UIViewController {

    @IBOutlet weak var titleViewLabel: UILabel!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var initialSavingTextField: UITextField!
    @IBOutlet weak var objectiveTextField: UITextField!
    @IBOutlet weak var titleTextField: UITextField!
    var goal : SavingsGoal!
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        cardView
            .roundCorners(radius: 24)
            .setBorder(width: 1, color: .lightGray)
        titleViewLabel.text = "New Goal"
        if let goal = goal {
            titleViewLabel.text = "Edit Goal"
            titleTextField.text = goal.title
            objectiveTextField.text = String(goal.objective)
            //bloqueamos lo demas
            initialSavingTextField.text = String(goal.savings)
            initialSavingTextField.isEnabled = false
            initialSavingTextField.textColor = .systemGray
            initialSavingTextField.alpha = 0.6
        }
    }
    private func parseEuros(_ text: String?) -> Double? {
            let clean = (text ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: ",", with: ".")
            return Double(clean)
        }
    @IBAction func saveGoalButton(_ sender: Any) {
        if let goal = goal {
            //MODO EDICION
            let title = (titleTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !title.isEmpty, let objective = parseEuros(objectiveTextField.text), objective > 0 else { return }
            SavingsGoalService.shared.updateGoal(goal: goal, title: title, objective: objective)
            dismiss(animated: true)
        }else {
            //MODO CREAR
            let title = (titleTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !title.isEmpty, let objective = parseEuros(objectiveTextField.text), objective > 0 else { return }
            let saving = max(parseEuros(initialSavingTextField.text) ?? 0,0)
            SavingsGoalService.shared.createGoal(title: title, objective: objective, saving: saving){ [weak self] error in
                if let error = error{
                    print("Error saving Goal:",error.localizedDescription)
                    return
                }
                self?.titleTextField.text = ""
                self?.objectiveTextField.text = ""
                self?.initialSavingTextField.text = ""
                self?.tabBarController?.selectedIndex = 0
            }
        }
    }
}

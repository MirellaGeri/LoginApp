//
//  HomeViewController.swift
//  LoginApp
//
//  Created by Turno Mananas on 04/12/2026.
//

import UIKit
import FirebaseFirestore

class HomeViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    var goalList:[SavingsGoal] = []
    var completedGoalList : [SavingsGoal] = []
    var activeGoalList : [SavingsGoal] = []
    var listener: ListenerRegistration? = nil
    
    // MARK: - Outlets
    @IBOutlet weak var totalSaveLabel: UILabel!
    @IBOutlet weak var saveCardView: UIView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var progressTotal: UIProgressView!
    @IBOutlet weak var percentageLabel: UILabel!
    @IBOutlet weak var goalsCountLabel: UILabel!
    
    // MARK: - Cycle Life
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        saveCardView
            .roundCorners(radius: 24)
            .setBorder(width: 1, color: UIColor.white.withAlphaComponent(0.2))
            .setShadow(color: .black, opacity: 0.15, radius: 8, offset: CGSize(width: 0, height: 4))
            .setGradient(colors: [.systemBlue, .systemIndigo])
        
        tableView.dataSource = self
        tableView.delegate = self
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchData()
    }
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        listener?.remove()
        listener = nil
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 0 ? completedGoalList.count : activeGoalList.count
    }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        if section == 0{
            return completedGoalList.isEmpty ? nil : "Complets (\(completedGoalList.count))"
        }else{
            return activeGoalList.isEmpty ? nil : "In Curse (\(activeGoalList.count))"
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Goal Cell",for: indexPath) as! GoalViewCell
        let item = indexPath.section == 0 ? completedGoalList[indexPath.row] : activeGoalList[indexPath.row]
        cell.configure(with: item)
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section != 0 {
            let goal = activeGoalList[indexPath.row]
            let alertController = UIAlertController(title: goal.title, message: "How much would you like to add today?", preferredStyle: .alert)
            alertController.addTextField { textField in
                textField.placeholder = "Ej. 25,50"
                textField.keyboardType = .decimalPad
            }
            let cancel = UIAlertAction(title: "Cancel", style: .cancel)
            let submitAction = UIAlertAction(title: "Add", style: .default){ [unowned alertController] _ in
                let text = alertController.textFields![0].text ?? ""
                let clean = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: ".")
                guard let amount = Double(clean), amount > 0 else{return}
                SavingsGoalService.shared.addSavings(goal: goal, amount: amount)
            }
            alertController.addAction(submitAction)
            alertController.addAction(cancel)
            present(alertController,animated: true)
        }
    }
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        //esto es para agregra un boton a la hora de deslizar una celda
        let goal = indexPath.section == 0 ? completedGoalList[indexPath.row] : activeGoalList[indexPath.row]
        let deleteItem = UIContextualAction(style: .destructive, title: "Delete"){ [unowned self] (contextualAction, view, boolValue) in
            let alert = UIAlertController(title: "Delete Goal", message: "Are you sure to delete \(goal.title)?", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel){ _ in
                boolValue(false)
            })
            alert.addAction(UIAlertAction(title: "Delete", style: .destructive){ _ in
                SavingsGoalService.shared.deleteGoal(goal: goal)
                boolValue(true)
            })
            self.present(alert,animated: true)
        }
        let editItem = UIContextualAction(style: .normal, title: "Edit"){ [unowned self] (contextualAction, view, boolValue) in
            let editVC = self.storyboard?.instantiateViewController(withIdentifier: "AddViewController") as! AddViewController
            editVC.goal = goal
            self.present(editVC,animated: true)
            boolValue(true)
        }
        editItem.image = UIImage(systemName: "pencil")
        editItem.backgroundColor = .systemBlue
        deleteItem.image = UIImage(systemName: "trash.fill")
        let swipeActions = UISwipeActionsConfiguration(actions: [deleteItem, editItem])
        swipeActions.performsFirstActionWithFullSwipe =  false
        return swipeActions
    }
    
    func fetchData(){
        listener = SavingsGoalService.shared.readGoals(onChange: {[weak self] items in
            guard let self = self else{return}
            self.goalList = items
            self.completedGoalList = items
                .filter{ $0.savings >= $0.objective && $0.objective > 0}
                .sorted{$0.creationDate > $1.creationDate}
            self.activeGoalList = items
                .filter{$0.savings < $0.objective || $0.objective == 0}
                .sorted{$0.creationDate > $1.creationDate}
            self.updateTotal()
            self.tableView.reloadData()},
        onError: {error in
                print("Error Firestore:", error.localizedDescription)})
    }
    private func updateTotal(){
        let total = goalList.reduce(0) { $0 + $1.savings }
        let totalObjective = goalList.reduce(0) {$0 + $1.objective}
        let completedCount = goalList.filter {$0.savings >= $0.objective && $0.objective > 0}.count
        let activeCount = goalList.count - completedCount
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "EUR"
        formatter.locale = Locale(identifier: "es_ES")
        
        totalSaveLabel.text = formatter.string(from: NSNumber(value: total))
        let progress = totalObjective > 0 ? Float(total/totalObjective) : 0.0
        progressTotal.setProgress(min(progress,1.0), animated: true)
        
        let percentage = Int(min(progress * 100,100))
        let formattedObjective = formatter.string(from: NSNumber(value: totalObjective)) ?? "0 €"
        percentageLabel.text = "\(percentage)% de \(formattedObjective)"
        goalsCountLabel.text = "\(activeCount) actives · \(completedCount) complets"
    }
}

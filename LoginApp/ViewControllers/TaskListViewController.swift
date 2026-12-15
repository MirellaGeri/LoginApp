//
//  TaskListViewController.swift
//  LoginApp
//
//  Created by Turno Mananas on 09/12/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth

class TaskListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    var toDoList:[ToDo] = []
    var doneList:[ToDo] = []
    //hacer que los cambios se vean en tiempo real
    var listener: ListenerRegistration? = nil
   
    @IBOutlet weak var tableView:UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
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
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        if section == 0{
            return toDoList.isEmpty ? nil : "To Do"
        }else{
            return doneList.isEmpty ? nil : "Done"
        }
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 0 ? toDoList.count : doneList.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Task Cell",for: indexPath) as! TaskViewCell
        let item = indexPath.section == 0 ? toDoList[indexPath.row] : doneList[indexPath.row]
        cell.configure(with: item)
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        //cuando seleccionas una celda solo se puede hacer con delegate
        let item = indexPath.section == 0 ? toDoList[indexPath.row] : doneList[indexPath.row]
        checkTask(task: item)
        tableView.deselectRow(at: indexPath, animated: true)
    }
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        //esto es para agregra un boton a la hora de deslizar una celda
        let item = UIContextualAction(style: .destructive, title: "Delete"){ [unowned self] (contextualAction, view, boolValue) in
            let item = self.toDoList[indexPath.row]
            self.deleteTask(task: item)
        }
        item.image = UIImage(systemName: "trash.fill")
        let swipeActions = UISwipeActionsConfiguration(actions: [item])
        return swipeActions
    }
    
    @IBAction func addTaskMenuClicked(_ sender: Any) {
        let alertController = UIAlertController(title: "New Task", message: "What should be done?", preferredStyle: .alert)
        alertController.addTextField()
        let submitAction = UIAlertAction(title: "Create", style: .default){ [unowned alertController,unowned self] _ in
            let taskTitle = alertController.textFields![0].text ?? ""
            self.createTask(title: taskTitle)
        }
        alertController.addAction(submitAction)
        present(alertController,animated: true)
    }
    
    func createTask(title:String){
        let db = Firestore.firestore()
        let userId = Auth.auth().currentUser!.uid
        do {
            let docRef = db.collection("ToDos").document()
            let task = ToDo(id: docRef.documentID,title: title,done: false, userId: userId)
            try docRef.setData(from: task)
        } catch let error {
          print("Error writing city to Firestore: \(error)")
        }
    }
    func checkTask(task:ToDo){
        let db = Firestore.firestore()
        var task = task
        task.done = !task.done
        do{           // hace que directamente cambie toda la tarea
            try db.collection("ToDos").document(task.id).setData(from: task)
            print("Document successfully written!")
        } catch {
           print("Error writing document: \(error)")
        }
    }
    func deleteTask(task: ToDo){
        let db = Firestore.firestore()
        Task{
            do {
                try await db.collection("ToDos").document(task.id).delete()
                print("Document successfully removed!")
            } catch {
                print("Error removing document: \(error)")
            }
        }
    }
    func fetchData(){
        
        let db = Firestore.firestore()
        let userId  = Auth.auth().currentUser!.uid
        let snapshotListener = db.collection("ToDos").whereField("userId",isEqualTo: userId).addSnapshotListener{ querySnapshot, error in
            guard let documents = querySnapshot?.documents else{
                print("Error fetching documents: \(error!)")
                return
            }
            var items:[ToDo] = []
            var done:[ToDo] = []
            do {
                for document in documents {
                    let item = try document.data(as: ToDo.self)
                    if item.done{
                        done.append(item)
                    }else{
                        items.append(item)
                    }
                    print("\(document.documentID) => \(document.data())")
                }
            } catch {
                print("Error getting documents: \(error)")
            }
            self.doneList = done
            self.toDoList = items
            self.tableView.reloadData()
        }
        listener = snapshotListener
    }
}

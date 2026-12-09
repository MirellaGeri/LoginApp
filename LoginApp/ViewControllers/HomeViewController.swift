//
//  HomeViewController.swift
//  LoginApp
//
//  Created by Turno Mananas on 04/12/2026.
//

import UIKit

class HomeViewController: UIViewController {
    // MARK: - Outlets
    @IBOutlet weak var totalSaveLabel: UILabel!
    @IBOutlet weak var saveCardView: UIView!
    @IBOutlet weak var tableView: UITableView!
    
    // MARK: - Cycle Life
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        saveCardView
            .roundCorners(radius: 24)
            .setBorder(width: 1, color: .lightGray)
            .setShadow()
    }

    


}

//
//  GoalViewCell.swift
//  LoginApp
//
//  Created by Turno Mananas on 04/12/2026.
//

import UIKit

class GoalViewCell: UITableViewCell {

    @IBOutlet weak var goalTitleLabel: UILabel!
    @IBOutlet weak var savedAmountLabel: UILabel!
    @IBOutlet weak var progressView: UIProgressView!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    func render(){
        //cell.savedAmountLabel.text = String(format: "%.2f € / %.2f €", goal.savedAmount, goal.targetAmount)
    }
}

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
    func configure(with item: SavingsGoal){
        goalTitleLabel.text = item.title
        savedAmountLabel.text = String(format: "%.2f € / %.2f €", item.savings, item.objective)
        progressView.setProgress(item.progress, animated: false)
        let isCompleted = item.savings >= item.objective && item.objective > 0
        progressView.progressTintColor = isCompleted ? .systemGreen : UIColor(named: "GoldAccent")
    }
}

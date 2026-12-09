import UIKit

class MyTableViewCell: UITableViewCell {

    @IBOutlet weak var myImage: UIImageView!
    @IBOutlet weak var myLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        myImage.contentMode = .scaleAspectFit
        myImage.clipsToBounds = true
        myImage.layer.cornerRadius = 10
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        myImage.image = nil
        myLabel.text = nil
    }
}

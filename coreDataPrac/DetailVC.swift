import UIKit

class DetailVC: UIViewController {
    
    var image: UIImage?
    var username: String?
    var userPH: String?
    
    var alternateNumber: [String] = [] 
    
    @IBOutlet weak var userImage: UIImageView!
    @IBOutlet weak var name: UILabel!
    @IBOutlet weak var phoneNumber: UILabel!
    @IBOutlet weak var alternatePh: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
       
        if let img = image {
            userImage.image = img
        } else {
            userImage.image = UIImage(named: "placeholder")
        }
        
        userImage.layer.cornerRadius = 100
        
        
        name.text = username
        phoneNumber.text = userPH
        
        
        if alternateNumber.isEmpty {
            alternatePh.isHidden = true
        } else {
            alternatePh.text = alternateNumber.joined(separator: ", ")
            alternatePh.isHidden = false
        }
    }
    
    @IBAction func backBtnTapped(_ sender: Any) {
        navigationController?.popViewController(animated: true)
    }
}

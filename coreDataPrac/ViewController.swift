//
//  ViewController.swift
//  coreDataPrac
//
//  Created by Devendra Kumar on 08/08/25.
//

import UIKit
import CoreData

class ViewController: UIViewController {
    
    
    var data:[Contact] = []
    
    var filteredData: [Contact] = []
    var isSearching = false


    
    //MARK: outlets
    
    @IBOutlet weak var contactTable: UITableView!


    @IBOutlet weak var searchBar: UISearchBar!
    
    
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    
    override func viewDidLoad() {
        
        
        super.viewDidLoad()
        
        searchBar.delegate = self

        
        
        
        fetchNotes()
      
    }
    
    
  

    @IBAction func AddBtnAction(_ sender: Any) {
        getUserDetailsWithImage()
    }
    
    
    func fetchNotes(searchText: String? = nil) {
        let request: NSFetchRequest<Contact> = Contact.fetchRequest()

        if let searchText = searchText, !searchText.isEmpty {
            // Search in name OR main phone number
            let namePredicate = NSPredicate(format: "name CONTAINS[cd] %@", searchText)
            let phonePredicate = NSPredicate(format: "mainPhone CONTAINS[cd] %@", searchText)
            request.predicate = NSCompoundPredicate(orPredicateWithSubpredicates: [namePredicate, phonePredicate])
        }

        do {
            let results = try context.fetch(request)
            if let searchText = searchText, !searchText.isEmpty {
                filteredData = results
                isSearching = true
            } else {
                data = results
                isSearching = false
            }
            contactTable.reloadData()
        } catch {
            print("Fetch failed: \(error)")
        }
    }

    
    func addContactWithPhones(name: String, phones: [String], image: UIImage?) {
        let newContact = Contact(context: context)
        newContact.name = name
        
        // Save image
        if let img = image {
            let fileName = UUID().uuidString + ".png"
            if let imagePath = saveImageToDocuments(image: img, fileName: fileName) {
                newContact.profileImagePath = imagePath
            }
        }
        
        // Add phone numbers
        for (index, phone) in phones.enumerated() where !phone.isEmpty {
            let phoneNumberEntity = PhoneNumber(context: context)
            phoneNumberEntity.number = phone
            phoneNumberEntity.contact = newContact
            if index == 0 { // first number = main
                newContact.mainPhone = phone
            }
        }
        
        do {
            try context.save()
            print("✅ Contact saved with main phone: \(newContact.mainPhone ?? "nil")")
        } catch {
            print("❌ Error saving: \(error)")
        }
    }


    
    func saveImageToDocuments(image: UIImage, fileName: String) -> String? {
        if let data = image.pngData() {
            let url = getDocumentsDirectory().appendingPathComponent(fileName)
            do {
                try data.write(to: url)
                return url.path // Store the path in Core Data
            } catch {
                print("Error saving image: \(error)")
            }
        }
        return nil
    }

    
    func delete(note: Contact, at indexPath: IndexPath) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let context = appDelegate.persistentContainer.viewContext
        
    
        if let imagePath = note.profileImagePath {
            let fileURL = URL(fileURLWithPath: imagePath)
            if FileManager.default.fileExists(atPath: fileURL.path) {
                try? FileManager.default.removeItem(at: fileURL)
            }
        }
        
        
        context.delete(note)
        do {
            try context.save()
            print("Note deleted")
        } catch {
            print("Failed to delete note: \(error)")
        }
        
        
        data.remove(at: indexPath.row)
        contactTable.deleteRows(at: [indexPath], with: .fade)
    }

        
        
    func getDocumentsDirectory() -> URL {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    
    



    
}



extension ViewController: UITableViewDelegate, UITableViewDataSource{
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return isSearching ? filteredData.count : data.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = contactTable.dequeueReusableCell(withIdentifier: "cell") as! ContactDataTable
        let contact = isSearching ? filteredData[indexPath.row] : data[indexPath.row]

        cell.name.text = contact.name
        if let path = contact.profileImagePath {
            let imageUrl = URL(fileURLWithPath: path)
            if let imageData = try? Data(contentsOf: imageUrl) {
                cell.img.image = UIImage(data: imageData)
            } else {
                cell.img.image = UIImage(named: "placeholder")
            }
        } else {
            cell.img.image = UIImage(named: "placeholder")
        }

        cell.phonenumber.text = contact.mainPhone ?? "No number"
        cell.img.layer.cornerRadius = 25
        return cell
    }

    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let contact = data[indexPath.row]

        let nextVC = storyboard?.instantiateViewController(withIdentifier: "DetailVC") as! DetailVC
        nextVC.userPH = contact.mainPhone
        nextVC.username = contact.name

       
        if let phoneNumbers = contact.phoneNumbers as? Set<PhoneNumber> {
            let alternates = phoneNumbers
                .map { $0.number ?? "" }
                .filter { $0 != contact.mainPhone }
            nextVC.alternateNumber = alternates 
        } else {
            nextVC.alternateNumber = []
        }


        if let path = contact.profileImagePath {
            let imageUrl = URL(fileURLWithPath: path)
            if let imageData = try? Data(contentsOf: imageUrl) {
                nextVC.image = UIImage(data: imageData)
            } else {
                nextVC.image = UIImage(named: "placeholder")
            }
        } else {
            nextVC.image = UIImage(named: "placeholder")
        }

        navigationController?.pushViewController(nextVC, animated: true)
    }

    
    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let note = data[indexPath.row]
            delete(note: note, at: indexPath)
        }
    }

    
    
}


extension ViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        fetchNotes(searchText: searchText)
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        fetchNotes()
    }
}




extension UIViewController: @retroactive UIImagePickerControllerDelegate, @retroactive UINavigationControllerDelegate {
    
    func getUserDetailsWithImage() {
        let alert = UIAlertController(
            title: "User Details",
            message: "Enter your name, phone, and alternate phone",
            preferredStyle: .alert
        )
        
        
        alert.addTextField { $0.placeholder = "Name" }
        
       
        alert.addTextField {
            $0.placeholder = "Phone"
            $0.keyboardType = .phonePad
        }
        

        alert.addTextField {
            $0.placeholder = "Alternate Phone"
            $0.keyboardType = .phonePad
        }
        
        let submitAction = UIAlertAction(title: "Next", style: .default) { _ in
            let name = alert.textFields?[0].text ?? ""
            let phone = alert.textFields?[1].text ?? ""
            let altPhone = alert.textFields?[2].text ?? ""
            
            self.presentImagePicker { image in
                if let vc = self as? ViewController {
                    vc.addContactWithPhones(name: name, phones: [phone, altPhone], image: image)

                    vc.fetchNotes()
                }
            }
        }
        
        alert.addAction(submitAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }

    
    private func presentImagePicker(completion: @escaping (UIImage?) -> Void) {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.allowsEditing = true
        
        objc_setAssociatedObject(self, &AssociatedKeys.imageCompletion, completion, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        
        picker.sourceType = .photoLibrary
        present(picker, animated: true)
    }
    
    public func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        let image = info[.editedImage] as? UIImage ?? info[.originalImage] as? UIImage
        let completion = objc_getAssociatedObject(self, &AssociatedKeys.imageCompletion) as? (UIImage?) -> Void
        completion?(image)
        dismiss(animated: true)
    }
    
    public func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        let completion = objc_getAssociatedObject(self, &AssociatedKeys.imageCompletion) as? (UIImage?) -> Void
        completion?(nil)
        dismiss(animated: true)
    }
}

private struct AssociatedKeys {
    static var imageCompletion = "imageCompletion"
}


class ContactDataTable: UITableViewCell{
    
    @IBOutlet weak var img: UIImageView!
    @IBOutlet weak var phonenumber: UILabel!
    @IBOutlet weak var name: UILabel!
    
}

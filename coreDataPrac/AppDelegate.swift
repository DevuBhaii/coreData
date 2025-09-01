import UIKit
import CoreData
import FirebaseCore
import FirebaseMessaging
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate, MessagingDelegate {
    
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        FirebaseApp.configure()
        
        let val: Int = UserDefaults.standard.integer(forKey: "NLV")
//         val += 1
        print("NVal: \(val)")
//        UserDefaults.standard.set(val, forKey: "LV")
        
        Messaging.messaging().delegate = self
        
        UNUserNotificationCenter.current().delegate = self
        let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
        UNUserNotificationCenter.current().requestAuthorization(options: authOptions) { _, _ in }
        
        application.registerForRemoteNotifications()
        
//        return true
        
        
        
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            } else {
                print("Notification permission denied: \(String(describing: error))")
            }
        }
        
        return true
    }
    
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        Messaging.messaging().token { token, error in
            if let error = error {
                print("Error fetching FCM token: \(error)")
            } else if let token = token {
                print("Manual fetch FCM token: \(token)")
            }
        }
        // Send this token to your server if needed
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                  didReceive response: UNNotificationResponse,
                                  withCompletionHandler completionHandler: @escaping () -> Void) {
          
          let userInfo = response.notification.request.content.userInfo
          
          if let name = userInfo["name"] as? String {
              navigateToContact(with: name)
          }
          
          completionHandler()
      }
    
    
    func navigateToContact(with name: String) {
        guard
            let navController = UIApplication.shared.windows.first?.rootViewController as? UINavigationController,
            let contactListVC = navController.viewControllers.first as? ViewController
        else { return }

        // Find contact by name
        if let contact = contactListVC.data.first(where: { $0.name == name }) {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let nextVC = storyboard.instantiateViewController(withIdentifier: "DetailVC") as? DetailVC {
                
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

                navController.pushViewController(nextVC, animated: true)
            }
        }
    }

    
 


    func application(_ application: UIApplication,
                     didReceiveRemoteNotification userInfo: [AnyHashable: Any],
                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        
        var val: Int = UserDefaults.standard.integer(forKey: "NLV")
        val += 1
        print("NVal: \(val)")
        UserDefaults.standard.set(val, forKey: "NLV")
        
       let context = persistentContainer.viewContext
        
        let oldName = (userInfo["oldName"] as? String) ?? "name"
        let newName = (userInfo["newName"] as? String) ?? "name changed using silent notification"
        
//        completionHandler(.newData)
        
        context.perform {
            let fetch: NSFetchRequest<Contact> = Contact.fetchRequest()
            fetch.predicate = NSPredicate(format: "name == %@", oldName)
            
            do {
                if let contact = try context.fetch(fetch).first {
                    contact.name = newName
                    try context.save()
                    print("✅ Contact name updated from \(oldName) → \(newName)")
                    completionHandler(.newData)
                } else {
                    print("⚠️ No contact found with name \(oldName)")
                    completionHandler(.noData)
                }
            } catch {
                print("❌ Core Data error:", error)
                completionHandler(.failed)
            }
        }
    }


    // Handle foreground notification
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.alert, .sound, .badge, .list])
    }
    
    // MARK: UISceneSession Lifecycle
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
    
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        
    }
    
    
    
    
 
    
    
    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        // Convert token to string
        let tokenParts = deviceToken.map { data in String(format: "%02.2hhx", data) }
        let token = tokenParts.joined()
        print("Device Token: \(token)")
        
        // Send this token to your server / Firebase
    }
    
    
    func application(_ application: UIApplication,
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Failed to register for remote notifications: \(error.localizedDescription)")
    }
//    func navigateToChat(chatId: String) {
//        if let rootVC = UIApplication.shared.windows.first?.rootViewController as? UINavigationController {
//            let chatVC = DetailVC()
//            chatVC.chatId = chatId
//            rootVC.pushViewController(chatVC, animated: true)
//        }
//    }
//
//    func navigateToProfile(userId: String) {
//        if let rootVC = UIApplication.shared.windows.first?.rootViewController as? UINavigationController {
//            let profileVC = ProfileViewController()
//            profileVC.userId = userId
//            rootVC.pushViewController(profileVC, animated: true)
//        }
//    }

    
    
    // MARK: - Core Data stack
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "coreDataPrac")
        container.persistentStoreDescriptions.first?.setOption(true as NSNumber, forKey: NSMigratePersistentStoresAutomaticallyOption)
        container.persistentStoreDescriptions.first?.setOption(true as NSNumber, forKey: NSInferMappingModelAutomaticallyOption)
        
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        return container
    }()
    
    // MARK: - Core Data Saving support
    func saveContext() {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
}

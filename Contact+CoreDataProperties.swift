//
//  Contact+CoreDataProperties.swift
//  coreDataPrac
//
//  Created by Devendra Kumar on 11/08/25.
//
//

import Foundation
import CoreData


extension Contact {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Contact> {
        return NSFetchRequest<Contact>(entityName: "Contact")
    }

    @NSManaged public var name: String?
    @NSManaged public var mainPhone: String?
    @NSManaged public var profileImagePath: String?
    @NSManaged public var phoneNumbers: NSSet?

}

// MARK: Generated accessors for phoneNumbers
extension Contact {

    @objc(addPhoneNumbersObject:)
    @NSManaged public func addToPhoneNumbers(_ value: PhoneNumber)

    @objc(removePhoneNumbersObject:)
    @NSManaged public func removeFromPhoneNumbers(_ value: PhoneNumber)

    @objc(addPhoneNumbers:)
    @NSManaged public func addToPhoneNumbers(_ values: NSSet)

    @objc(removePhoneNumbers:)
    @NSManaged public func removeFromPhoneNumbers(_ values: NSSet)

}

extension Contact : Identifiable {

}

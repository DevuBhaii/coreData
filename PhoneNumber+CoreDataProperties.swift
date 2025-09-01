//
//  PhoneNumber+CoreDataProperties.swift
//  coreDataPrac
//
//  Created by Devendra Kumar on 11/08/25.
//
//

import Foundation
import CoreData


extension PhoneNumber {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<PhoneNumber> {
        return NSFetchRequest<PhoneNumber>(entityName: "PhoneNumber")
    }

    @NSManaged public var number: String?
    @NSManaged public var contact: Contact?

}

extension PhoneNumber : Identifiable {

}

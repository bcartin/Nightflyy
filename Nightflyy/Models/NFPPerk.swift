//
//  NFPPerk.swift
//  Nightflyy
//
//  Created by Bernie Cartin on 11/5/26.
//

import Foundation

/// A Nightflyy+ perk offered by a venue or an event, shaped for the perk selection list.
struct NFPPerk: Identifiable {

    let id: String
    let imageUrl: String?
    let title: String
    let perkName: String
    let perkDetails: String?
    /// Where the perk is redeemed: the venue itself, or the venue hosting the event.
    let venueName: String
    /// Venues or events whose redemption code may redeem this perk.
    let acceptedRedemptionIDs: Set<String>
    /// Event perks are redeemed with the door person, before scanning a ticket.
    let isEvent: Bool

    init(venue: Account) {
        id = venue.uid
        imageUrl = venue.profileImageUrl
        title = venue.name ?? ""
        perkName = venue.perkName ?? ""
        perkDetails = venue.perkDetails
        venueName = venue.name ?? ""
        acceptedRedemptionIDs = [venue.uid]
        isEvent = false
    }

    init(event: Event) {
        id = event.uid
        imageUrl = event.eventFlyerUrl
        title = event.eventName ?? ""
        perkName = event.perkName ?? ""
        perkDetails = event.perkDetails
        venueName = event.eventVenue ?? ""
        // The hosting venue's own code works too, since that's the code its staff know.
        acceptedRedemptionIDs = Set([event.uid, event.eventVenueId].compactMap { $0 })
        isEvent = true
    }

    /// Whose staff hand over the perk: the event for event perks, otherwise the venue.
    var redeemingStaffName: String {
        isEvent ? title : venueName
    }

    /// Step 2 of the staff instructions on the redeem screen.
    var staffRedeemInstructions: String {
        if isEvent {
            "Enter your 4-digit code below and swipe to redeem. Then provide the above perk."
        } else {
            "Enter your 4 digit venue code below and swipe to redeem. Next, provide the above perk. "
                + "Once redeemed, it can not be used again until the following Monday."
        }
    }

    /// Title of step 3 of the staff instructions: checking the guest in at an event, or out at a venue.
    var staffFinishTitle: String {
        isEvent ? "How to Check guest in" : "How to Checkout"
    }

    var staffFinishInstructions: String {
        if isEvent {
            "If they also have a ticket, scan the customer's ticket from the 3rd-party platform "
                + "(Ex. Eventbrite, Posh, Dice, etc.)"
        } else {
            "In your POS, add the perk items to the check and apply the \"Nightflyy\" discount to the final bill."
        }
    }

    var redemptionSteps: [String] {
        if isEvent {
            [
                "Tap the purple \"Use this Perk\" button",
                "Tell the door person at \(venueName)\n\"I want to use my Nightflyy Plus Perk\"",
                "Hand your phone to the door person to redeem credit",
                "Scan your ticket on Eventbrite, Posh, etc.",
                "Enjoy your \(perkName) and the event!"
            ]
        } else {
            [
                "Tap the purple \"Use this Perk\" button",
                "Tell your server at \(venueName)\n\"I want to use my Nightflyy Plus Perk\"",
                "Hand your phone to the server",
                "Enjoy your \(perkName)"
            ]
        }
    }
}

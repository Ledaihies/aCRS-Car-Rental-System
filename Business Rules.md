## **Business Rules**

### 

| ID | Rule Definition |
| ----- | ----- |
| BR-01 | Only vehicles with operational status 'Available' or 'Reserved' and not marked as inactive are visible to customers and guests in the catalog.  |
| BR-02 | The displayed rental price represents the base 24-hour rate excluding optional add-ons, extra services, and holiday surcharges.  |
| BR-03 | The minimum rental duration for any reservation is 24 hours (1 day).  |
| BR-04 | Reservations must be created at least 2 hours prior to the requested vehicle pickup timestamp.  |
| BR-05 | A mandatory 2-hour buffer window is systematically appended after every rental completion for vehicle cleaning and technical inspection.  |
| BR-06 | Multi-category filtering evaluates distinct attribute groups using logical AND, and multi-selections within the same group using logical OR.  |
| BR-07 | The required security deposit amount and cancellation policies must be explicitly displayed on the vehicle details view before entering the booking workflow.  |
| BR-08 | Customer email addresses must be strictly unique across the system user directory.  |
| BR-09 | Account passwords must contain at least 8 characters, including at least one uppercase letter, one lowercase letter, one numeric digit, and one special character.  |
| BR-10 | An account is automatically locked for 15 minutes after 5 consecutive failed login attempts to prevent brute-force authentication attacks.  |
| BR-11 | System access, navigation, and role-based redirects are strictly determined by the authenticated user's assigned role (Customer, Staff, Manager, Admin).  |
| BR-12 | Accounts provisioned via Google OAuth2 are automatically marked as email-verified and restricted to the Customer role.  |
| BR-13 | Logging out immediately terminates the active session and invalidates authentication tokens on both client and server sides.  |
| BR-14 | Password reset verification tokens must be cryptographically secure, single-use, and expire after 15 minutes from creation.  |
| BR-15 | Customer accounts are activated immediately upon registration with 'Active' status without requiring email activation; the external Email Service is reserved exclusively for password reset recovery tokens.  |
| BR-16 | Customer profile requires a valid 12-digit Citizen Identification Number (CCCD) or Passport number; primary login email cannot be edited directly.  |
| BR-17 | The new password must satisfy security complexity rules and cannot be identical to the current active password.  |
| BR-18 | A vehicle is available only if no confirmed booking, active contract, or maintenance schedule overlaps with the requested rental period plus buffer.  |
| BR-19 | Optional add-on services and insurance packages are calculated per rental day or as fixed fees added to the total rental fee schedule.  |
| BR-20 | Newly initialized bookings are placed in 'Pending Payment' status with a temporary 15-minute vehicle reservation hold.  |
| BR-21 | The primary driver must be at least 21 years of age with a valid, unexpired national driver's license matching the vehicle category.  |
| BR-22 | Customers can only view, download, or access details of bookings created by their own user account.  |
| BR-23 | Booking history records are sorted chronologically from newest to oldest with a default pagination of 10 records per page.  |
| BR-24 | Booking cancellation requested \>48 hours prior to pickup timestamp yields a 100% refund of the deposit and paid amount.  |
| BR-25 | Booking cancellation requested between 24 and 48 hours prior to pickup timestamp yields a 70% refund (30% penalty).  |
| BR-26 | Booking cancellation requested \<24 hours prior to pickup timestamp yields a 0% deposit refund (100% deposit forfeit penalty).  |
| BR-27 | Cancellation penalty tiers and refund percentages are globally configured by the Manager and dynamically enforced during cancellation workflows.  |
| BR-28 | A booking is confirmed only after receiving a verified digital signature (HMAC-SHA512 checksum) and success response code from the VNPay payment gateway or verified transaction callback from the VietQR interbank service.  |
| BR-29 | Total transaction payment processed by the gateway must exactly match the computed booking total amount down to the single currency unit.  |
| BR-30 | Historical payment records and transaction logs are immutable and cannot be modified or deleted by any user.  |
| BR-31 | Total refund amount must never exceed the actual amount previously paid by the customer for that specific transaction.  |
| BR-32 | Booking status confirmations, payment receipts, and operational alerts are published in real time via in-app dashboard views, order details, and UI status badges without requiring external SMS delivery.  |
| BR-33 | Booking search and handover enforce the pickup-location scope stored in the Staff session. Current login grants Staff access to all locations; individual station assignment remains pending. This flow does not separately authorize by return location. |
| BR-34 | Access logging for Staff views of customer PII and contract records remains an outstanding requirement. The current booking-search and combined handover flow does not create access-audit records; it must not be described as implemented. |
| BR-35 | Staff must manually inspect the original Citizen ID and driving license and confirm that the recipient matches the displayed booking customer. Recipient and document confirmations and both document photos are required on final submission. License validity/class is a manual responsibility; automated checks and a separately persisted verification status are not implemented. |
| BR-36 | Handover is blocked unless successful rental payments cover the booking TotalAmount and successful Deposit\_Pay amounts minus Settlement\_Refund amounts cover DepositAmount. These requirements are rechecked during final submission. |
| BR-37 | Successful combined handover creates a PreHandover inspection linked to the booking and actual vehicle, recording responsible Staff, readings, condition, notes and timestamp. Opening the form does not create a persistent In Progress inspection. |
| BR-38 | Staff records integer odometer reading, fuel/battery level, and pre-existing damage in notes and photos. Odometer must not be below the selected vehicle's stored reading. The form offers fuel levels 100%, 75%, 50% and 25%; the server accepts integer values from 0 to 100\. No vehicle damage diagram is provided in the combined form. |
| BR-39 | All required identity, document and vehicle-condition confirmations and all seven photos are mandatory for final handover. Unchecked items prevent completion; the combined flow does not persist a separate FAILED inspection. |
| BR-40 | Only an active, authorized Staff account may confirm physical handover of the keys and vehicle documents. Booking status, payments, location scope and selected-vehicle eligibility are rechecked before saving. |
| BR-41 | Successful handover updates Bookings.BookingStatus from Confirmed to InProgress, sets the actual pickup timestamp, and changes the selected vehicle to Rented with updated odometer and fuel. Inspection, evidence references and these updates commit in one database transaction. |
| BR-42 | The combined handover requires seven JPEG/PNG photos, each at most 5 MB: Citizen ID, driving license, four exterior views and interior. Evidence references are saved with the handover. Repeat handover is blocked after activation; the screen has no post-handover evidence editing action. Signed-contract photo upload is not part of the current implementation. |
| BR-43 | Return contract search only retrieves rental contracts with status 'Active' or 'Overdue'.  |
| BR-44 | The exact physical return timestamp must be recorded immediately upon vehicle check-in to evaluate potential late return penalties.  |
| BR-45 | Return condition must be cross-checked against the Pre-Handover inspection; only newly identified discrepancies are assessed as customer liability.  |
| BR-46 | Grace period for vehicle return is 60 minutes; return delay between 1-5 hours incurs the hourly late fee rate; delay exceeding 5 hours incurs a full 24-hour rental fee.  |
| BR-47 | Every extra charge must specify an approved charge type, exact amount, detailed reason, supporting evidence, and the issuing staff ID.  |
| BR-48 | On-road incident reports must be linked to an active rental contract and include photographic evidence, GPS location, and repair invoices if self-resolved.  |
| BR-49 | Staff verifies on-road incident reports before escalating major damage cases to the Manager for settlement authorization.  |
| BR-50 | A vehicle damage case tracks investigation findings, repair estimates, and insurance claims until resolution.  |
| BR-51 | Damage repair charges exceeding 2,000,000 VND require formal Manager approval before being deducted from the customer's security deposit.  |
| BR-52 | Final rental settlement equals total rental fees plus approved additional charges minus paid amounts and refundable deposit.  |
| BR-53 | Security deposit deductions and refunds are calculated and authorized directly upon vehicle return inspection and contract closure, based on agreed repair costs, fuel differences, and late return fees without requiring a mandatory 30-day traffic fine delay.  |
| BR-54 | A rental contract can only be marked 'Completed' when vehicle return inspection, damage resolution, and financial settlement are fully concluded.  |
| BR-55 | Customers may submit an extension request only while the contract is active and at least 3 hours prior to the scheduled return time.  |
| BR-56 | An extension request can only be approved if the vehicle has no conflicting future bookings during the extended period plus 2-hour buffer.  |
| BR-57 | Manager approval of an extension calculates the additional rental fee based on current pricing policies and holds the vehicle schedule pending payment.  |
| BR-58 | Customers must complete online payment for extension fees within 30 minutes of approval via the payment gateway.  |
| BR-59 | Contract end time and booking schedule are updated only after extension approval and successful fee payment verification.  |
| BR-60 | Fleet vehicle listing supports filtering by operational status: Available, Reserved, Rented, Maintenance, and Inactive.  |
| BR-61 | Vehicle registration requires a unique License Plate number and valid Model ID assignment.  |
| BR-62 | License plate uniqueness is validated across all vehicles excluding the vehicle currently being updated.  |
| BR-63 | A vehicle can only be soft-deleted or marked 'Inactive' if it has no active, ongoing, or future reserved bookings.  |
| BR-64 | Vehicle status transitions must follow the valid state lifecycle and cannot manually override 'Rented' status while an active contract exists.  |
| BR-65 | Base daily rental price for any vehicle model cannot be set below the minimum threshold of 100,000 VND.  |
| BR-66 | Deposit amounts, late return fee rates, and cancellation penalty tiers must be defined within the system rental policy configurations.  |
| BR-67 | Staff and Manager account creation, profile updates, account activation/deactivation, and 3-shift assignment (Shift 1: 06:00-14:00, Shift 2: 14:00-22:00, Shift 3: 22:00-06:00) are administered by the Operation Manager.  |
| BR-68 | Financial revenue reports aggregate completed rental fees, extra charges, and forfeited deposits while deducting processed customer refunds.  |
| BR-69 | Booking reports calculate fleet utilization rates, cancellation rates, and operational turnarounds by station and vehicle category.  |
| BR-70 | System administrators can activate, deactivate, or lock accounts, but cannot modify underlying transactional history.  |
| BR-71 | Administrators cannot revoke their own administrative privileges or delete system default roles.  |
| BR-72 | Vehicle brands, types, or seating capacity records cannot be deleted if referenced by any existing vehicle model.  |
| BR-73 | System dashboard metrics refresh in real time to reflect active rentals, fleet health, pending incident settlements, and daily revenue.  |
| BR-74 | The Manager is authorized to open Section 2 to record additional incidents that occur. The Manager must provide a detailed reason and upload at least one photo as evidence of the actual damage.  |
| BR-75 | Any deposit refund made to the customer must be accompanied by a valid image file of the receipt or bank transfer confirmation for accounting reconciliation purposes.  |
| BR-76 | Closing the contract records the completion of the customer's financial obligations. The vehicle's physical status (cleaning, maintenance, readiness) is managed independently in the Fleet Management module  |
| BR-77 | Booking is not permitted if the rental period overlaps with or extends beyond the vehicle's inspection due date (InspectionDate). |
| BR-78 | Vehicles currently on rent (Rented / InProgress) cannot have their technical or basic information updated. |
| BR-79 | When handing the vehicle over to the customer and upon its return, the fuel or battery level must be at a minimum of 10%.  |
| BR-80 | Online booking payments cover only the daily/hourly rental rate and applicable VAT; the security deposit is collected only at the time of vehicle handover. |
| BR-81 | The renter bears full legal liability for any road traffic violations and "cold fines" (fines issued via traffic surveillance cameras) incurred during the rental period. |
| BR-82 | Station staff assigned to Shift 3 (Night Shift: 22:00 - 06:00) must perform physical lot audits and upload photographic evidence (verifying odometer, fuel level >= 10%, exterior integrity, and interior cleanliness) for all idle parked vehicles at the central station lot. |
| BR-83 | Upon contract closure, an immutable audit snapshot is permanently archived (including handover/return odometer, fuel metrics, trip mileage, garage incident photos, deposit settlement breakdown, customer digital signature, and explicit agreement to the 6 legal Terms & Conditions clauses) ensuring that subsequent profile or vehicle changes do not alter historical legal records. |
| BR-84 | Return vehicle inspection systematically computes total trip distance (KmDriven = ReturnOdometer - HandoverOdometer) and assesses fuel shortage surcharges if the return fuel percentage is lower than the recorded pre-handover level. |
| BR-85 | Customers who self-resolve minor on-road vehicle issues must submit itemized garage tax invoices and photo evidence through the customer portal within the active rental timeframe to be eligible for accounting reimbursement or deposit settlement deductions. |
| BR-86 | Standard periodic vehicle maintenance operates on an automated 10,000 km odometer interval (Milestone = N * 10,000 km). When a vehicle reaches or is within 1,000 km of its 10,000 km milestone (or upon return inspection when ODO reaches 10,000 km), the system automatically triggers an urgent maintenance notification banner and updates overdue/upcoming KPIs on the Fleet Maintenance Portal. Completing technical acceptance automatically advances the subsequent maintenance milestone to ActualODO + 10,000 km. |
| BR-87 | Role segregation in fleet maintenance: Station Staff is exclusively responsible for the physical execution of vehicle maintenance (initiating periodic/emergency maintenance, verifying physical repairs at the station/garage, uploading garage invoice proof images along with incurred extra costs if any, and executing technical acceptance to release the vehicle to 'Available'). Operation Manager maintains supervisory authority, monitoring operational progress, auditing attached garage invoice evidence, and reviewing consolidated maintenance expense reports (specifying service date 'NGÀY BẢO DƯỠNG', vehicle identity 'XE BẢO DƯỠNG', executing staff name 'STAFF BẢO DƯỠNG', maintenance category/items 'HẠNG MỤC BẢO DƯỠNG', base cost & incurred extra cost with invoice evidence 'CHI PHÍ & PHÁT SINH', and operational progress). Both the 10,000 km due alert list and the maintenance report table strictly paginate at 5 rows per page with interactive pagination controls. Vehicles currently on active rental contracts (VehicleStatus = 'Rented' or active InProgress booking) are automatically filtered out from the maintenance due list and candidate dropdown (BR-64); upon contract completion and vehicle return, eligible vehicles automatically re-surface in the 10,000 km maintenance due alert. |


| BR-86 | Security deposits (Deposit_Pay) at vehicle handover and any extra compensation deficits (Extra_Pay when total return charges and estimated repair costs exceed the held deposit) must be collected 100% cashlessly via dynamic VietQR (Napas 24/7); the customer's bank account details (RefundBankName, RefundAccountNumber, RefundAccountHolder) must be recorded at handover to enable automated Napas 24/7 deposit refund payout upon contract completion. |
| BR-87 | Every booking provides an Electronic Value-Added Tax (VAT) Invoice and Deposit Settlement Statement that separates the pre-tax rental fee and 10% VAT, itemizes additional charges, deposit deductions, VietQR extra payments, and records the Napas 24/7 refund transaction reference (RefundTransactionRef). |


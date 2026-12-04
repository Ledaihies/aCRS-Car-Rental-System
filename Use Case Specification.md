## **3.2 Use Case List (Danh sách Use Case)**

| **ID** | **Use Case** | **Feature** | **Description** |
| :---: | :--- | :--- | :--- |
| 1 | View Vehicle Catalog | Vehicle Discovery | Allows users to view the list of vehicles offered by the company, including vehicle images, brands, types, seating capacity, and rental prices. |
| 2 | Search Vehicles | Vehicle Discovery | Allows users to search for available vehicles based on rental timeframe (pickup/return date & time) and vehicle keywords at the central station. |
| 3 | Filter Vehicle Results | Vehicle Discovery | Allows users to filter vehicle search results by brand, vehicle type, seating capacity, and rental price range. |
| 4 | View Vehicle Details | Vehicle Discovery | Allows users to view detailed information about a selected vehicle, including specifications, images, rental rates, deposit policy, and amenities. |
| 5 | Register Account | Account Registration & Authentication | Allows guests to create a customer account by providing basic registration details (Full Name, Email, Phone Number, Password), immediately activating the account for booking. |
| 6 | Login | Account Registration & Authentication | Allows users to authenticate and access the system according to their assigned role (Customer, Staff, Manager, Administrator). |
| 7 | Google Authentication | Account Registration & Authentication | Allows users to quickly register or log in using their Google account via Google OAuth 2.0. |
| 8 | Logout | Account Registration & Authentication | Allows authenticated users to safely terminate their active session. |
| 9 | Reset Password | Account Registration & Authentication | Allows users who forgot their password to recover account access via a time-limited secure reset link/token delivered to their registered email through the Email Service. |
| 10 | Manage Customer Profile | Customer Account Management | Allows customers to view and update their personal profile information, including Full Name, Phone Number, Citizen ID (CCCD)/Passport, and Driver's License number. |
| 11 | Change Password | Customer Account Management | Allows authenticated customers to change their account password after validating their current password. |
| 12 | Check Vehicle Availability | Booking Creation | Allows the system to check whether a selected vehicle is available without scheduling conflicts during the requested rental timeframe. |
| 13 | Select Rental Vehicle | Booking Creation | Allows customers to select a specific available vehicle from the catalog or search results to proceed with booking. |
| 14 | Create Booking | Booking Creation | Allows customers to provide required rental schedules, review price breakdowns and mandatory deposit requirements, and create a rental reservation. |
| 15 | View Booking Details | Booking Management | Allows customers to view detailed information, payment progress, vehicle specifications, and current status of a rental booking. |
| 16 | View Booking History | Booking Management | Allows customers to view their past, ongoing, completed, and cancelled bookings. |
| 17 | Cancel Booking | Booking Management | Allows customers to cancel an eligible pending booking prior to vehicle handover according to the cancellation and refund policy. |
| 18 | View Cancellation Policy | Booking Management | Allows customers to view cancellation penalty tiers, refund rules, and conditions applicable before and during booking cancellation. |
| 19 | Process Booking Payment | Booking Payment Processing | Allows the system to generate payment requests for rental fees and required deposits, process online payments via VNPay gateway or VietQR bank transfers, receive transaction callbacks, and confirm the booking upon verified payment. |
| 20 | View Payment History | Payment History | Allows customers to view their past payment transaction logs, payment methods, transaction receipts, and payment statuses. |
| 21 | Process Refund | Refund Processing | Allows the system to record and process eligible refunds for cancelled bookings or deposit releases back to customer accounts. |
| 22 | Manage In-App Booking Notifications | Booking Notifications | Displays real-time in-app status updates to the customer regarding booking confirmations, payment completions, and vehicle handover readiness. |
| 23 | Search Customer Booking | Booking Operations | Allows staff to look up customer bookings using booking ID, customer full name, or phone number. |
| 24 | View Booking Information | Booking Operations | Allows staff to view booking details, customer identity information, vehicle information, rental schedule, and deposit payment status. |
| 25 | Verify Customer Information | Customer & Rental Eligibility Verification | Allows staff to physically verify the customer's Citizen ID (CCCD)/Passport and Driver's License upon arrival at the rental station. |
| 26 | Check Rental Eligibility | Customer & Rental Eligibility Verification | Allows staff to verify whether the customer has completed required rental payments, deposit obligations, and identity verifications before handing over the vehicle. |
| 27 | Create Pre-Handover Inspection | Pre-Handover Inspection | Allows staff to initiate a pre-rental vehicle inspection record before handing over the vehicle. |
| 28 | Record Pre-Handover Vehicle Condition | Pre-Handover Inspection | Allows staff to record odometer mileage, fuel level percentage, interior cleanliness, included accessories, and pre-existing exterior scratches/damages. |
| 29 | Complete Pre-Handover Inspection | Pre-Handover Inspection | Allows staff to finalize and submit the completed pre-handover vehicle inspection checklist. |
| 30 | Handover Vehicle | Vehicle Handover & Contract Activation | Allows staff to hand over the vehicle keys and registration documents to the customer after completing inspection and signing the handover agreement. |
| 31 | Activate Rental Contract | Vehicle Handover & Contract Activation | Shifts the rental contract and vehicle status to 'Rented'/'Active' upon successful vehicle handover. |
| 32 | Record Vehicle Handover Evidence | Vehicle Handover & Contract Activation | Allows staff to upload photos of vehicle condition at handover and capture photographic evidence of the customer-signed physical rental contract agreement as legally binding contract signature. |
| 33 | Search Active Rental Contract | Vehicle Return Operations | Allows staff to search and retrieve active rental contracts when customers return vehicles to the station. |
| 34 | Receive Returned Vehicle | Vehicle Return Operations | Allows staff to receive the rented vehicle and keys back from the customer at the designated rental station. |
| 35 | Complete Return Vehicle Inspection | Return Inspection & Damage Assessment | Allows staff to record return mileage, fuel level, inspect for new exterior/interior damages, compare against pre-handover condition, calculate trip distance, and submit the return inspection. |
| 36 | Process Late Return | Late Return Management | Allows the system to automatically calculate and record overtime penalty fees when a vehicle is returned after the scheduled contract return time. |
| 37 | Record Additional Charges | Additional Charge Management | Allows staff to record additional charges related to late returns, fuel shortages, excess mileage, or minor damage repairs. |
| 38 | Report Rental Incident | Incident & Damage Management | Allows customers or staff to report incidents occurring during or after the rental period with descriptive notes and on-site photo evidence. |
| 39 | Verify Rental Incident | Incident & Damage Management | Allows managers to review reported incident details, examine photo evidence, and assess damage severity. |
| 40 | Manage Vehicle Damage Case | Incident & Damage Management | Allows managers to investigate, manage, and oversee vehicle damage cases, garage repair estimates, and customer liability handling. |
| 41 | Approve Incident Settlement | Settlement Approval | Allows the manager to approve final repair costs and compensation amounts to be deducted from the customer's security deposit. |
| 42 | Calculate Final Rental Settlement | Financial Settlement & Deposit | Allows the system to calculate final rental settlements (original deposit minus late fees, fuel difference, and approved incident damages) to determine refundable balances. |
| 43 | Process Deposit Settlement | Financial Settlement & Deposit | Allows managers or authorized staff to process deposit deductions and authorize refunding the remaining deposit balance to the customer upon return completion. |
| 44 | Complete Rental Contract | Rental Contract Closure | Allows authorized staff or managers to finalize and close the rental contract, locking the record as an immutable completed operational snapshot. |
| 45 | Request Rental Extension | Rental Extension Management | Allows customers to request an extension of the current rental duration directly from their active booking. |
| 46 | Check Extension Availability | Rental Extension Management | Allows the system and staff to check vehicle availability and station fleet inventory, verifying if the current vehicle or an alternative vehicle of the same model can accommodate the extension without scheduling conflicts. |
| 47 | Approve Rental Extension | Rental Extension Management | Allows authorized managers or staff to approve or reject a customer's rental extension request based on fleet availability. |
| 48 | Process Extension Payment | Rental Extension Management | Allows customers to pay the additional rental fees resulting from an approved rental extension duration. |
| 49 | Update Rental Contract Period | Rental Extension Management | Updates the official contract return deadline and schedule upon successful payment verification of the approved extension. |
| 50 | View Vehicle List | Fleet Management | Allows managers to view all fleet vehicles managed by the company, including license plates, models, operational statuses, and rental rates. |
| 51 | Add Vehicle | Fleet Management | Allows managers to add a new vehicle to the rental fleet with full specifications, images, and pricing. |
| 52 | Update Vehicle Information | Fleet Management | Allows managers to update vehicle specifications, features, images, and rental rates. |
| 53 | Delete Vehicle | Fleet Management | Allows managers to remove or deactivate a vehicle from the system when it is retired or no longer available for rental. |
| 54 | Manage Vehicle Status | Fleet Management | Allows managers to update vehicle operational statuses (Available, Reserved, Rented, Maintenance, Inactive). |
| 55 | Manage Rental Price | Pricing & Rental Policy Management | Allows managers to configure and update daily rental prices, hourly rates, and weekend/seasonal pricing adjustments. |
| 56 | Manage Rental Policy | Pricing & Rental Policy Management | Allows managers to configure mandatory security deposit amounts, cancellation penalty rules, late return fees, and damage policies. |
| 57 | Manage Staff Accounts & Shift Scheduling | Staff Account Management | Allows managers to create, update, and manage accounts, and assign 3 daily operational work shifts (Shift 1, Shift 2, Shift 3) for both Staff and Manager accounts. |
| 58 | View Revenue Reports | Business Reporting | Displays comprehensive financial analytics and charts covering rental fees, incident deductions, deposit cashflows, and net revenues by period. |
| 59 | Monitor Manager Dashboard | Business Reporting | Allows the Manager to monitor real-time fleet utilization (Total, Rented, Available vehicles) and quickly access pending operational tasks (pending incidents, pending settlements, vehicles in maintenance). |
| 60 | Manage User Accounts | User Account Administration | Allows the administrator to view, create, activate, deactivate, or edit user accounts across the entire system. |
| 61 | Manage Roles and Permissions | Role & Permission Management | Allows the administrator to assign and update system roles (Admin, Manager, Staff, Customer) and manage account security access statuses. |
| 62 | Manage Vehicle Categories | Vehicle Category Management | Allows the administrator to manage vehicle classifications, including brands, vehicle body types, and seating capacities. |
| 63 | Monitor System Dashboard | System Monitoring | Allows the administrator to monitor high-level system metrics including registered user counts, active rentals, overall revenue, and system security health. |
| 64 | Monitor Staff Dashboard | Business Reporting | Allows station staff to monitor real-time daily operational schedules, tracking workload metrics including vehicles pending handover, vehicles pending return, and station tasks for the current shift. |
| 65 | Inspect Idle Station Vehicles & Report Maintenance | Station Operations & Maintenance | Allows station staff on duty to physically inspect, maintain, and record 4-point condition metrics for vehicles idle for 7+ days (12V battery test/engine idle/EV charge, 4-tire pressure, ODO/fuel, cleanliness). Automatically switches vehicle status to 'Maintenance' if battery death or critical defect is detected to block customer bookings; enables Staff to perform technical acceptance & reopen vehicles ('Nghiệm thu & Mở xe') to restore 'Available' status upon completion, while Manager monitors progress and reviews inspection logs. |
| 66 | View Vehicle Rental History | Lifecycle Tracking | Allows Admin and Manager to track the entire operational lifecycle of a specific vehicle, including historical rental bookings, renter identities, handover/return inspections, maintenance logs, and incident records. |
| 67 | Manage & View Rental Contracts | Rental Contract Management | Provides Admin and Manager with a centralized management registry for active and completed rental contracts ('InProgress' and 'Completed' only; excludes pending or cancelled bookings). Displays customer signed physical contract photograph as legal signature evidence, itemized financial billing, and supports standardized A4 PDF contract export. |
| 68 | Process Security Deposit & Extra Compensation Payment via Fintech VietQR | Payment & Deposit Settlement | Allows Staff and Customers to process 100% cashless security deposit payments and record refund bank account details at vehicle handover, as well as pay any extra compensation deficit  via dynamic Fintech VietQR (Napas 24/7) upon vehicle return . |
| 69 | Generate & View Electronic VAT Invoice and Deposit Settlement Statement | Payment & Billing | Allows Customers, Managers, and Admins to view, verify, print, and export the official Electronic Value-Added Tax (VAT) Invoice and itemized Deposit Settlement Statement with full tax breakdown, extra charges, deposit deductions, and refund transaction references. |
| 70 | Visual Vehicle Fleet Schedule & Timeline Management | Fleet Operations & Dispatch | Provides Manager and Admin with an interactive Gantt-style schedule timeline of all vehicles across the fleet, color-coding operational statuses (Available, In Progress, Maintenance) to visualize utilization, spot scheduling gaps, coordinate booking extensions, and reassign vehicles without scheduling conflicts. |

---

## **4\. Use Case Specification**

#### ***4.1.1 View Home Page***


| UC01 \- View Home Page |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 15/09/2026 |
| **Primary Actor** | Guest, Customer  | **Secondary Actors** |  Database Engine.  |
| **Trigger** | The user accesses the website root URL or clicks "Home" / Logo on the navigation bar.  |  |  |
| **Description** | Allows guests and customers to view the landing page, introducing car rental services, featured vehicles, promotional banners, quick search bar, and general rental process.  |  |  |
| **Preconditions** | The user has access to a web browser connected to the Internet.  |  |  |
| **Postconditions** | The homepage is fully rendered with promotional banners, quick search options, and featured vehicle cards.  |  |  |
| **Normal Flow** | 1\. The user accesses the website URL (`/` or `/home`). 2\. The system checks user session (redirects staff/manager/admin to their respective portals if logged in). 3\. The system queries the database for featured vehicles, available car brands, vehicle types, and seating capacities. 4\. The system renders the homepage containing:     \- Hero banner & Quick search form (pickup/return dates, brand, type).     \- Featured vehicles section (images, model names, seats, transmission, price/day).     \- Rental procedure ("How it works") and customer benefit highlights.     \- Navigation links to Vehicle Catalog (`/vehicles`), Login, and Register. 5\. The user browses the content or clicks on a featured car to view details.  |  |  |
| **Alternative Flows** | **A1 — Logged-in Staff/Manager/Admin:** System automatically redirects the actor to their dedicated management dashboard instead of the public customer homepage. **A2 — Quick Search from Hero Banner:** User selects rental dates/types on the homepage quick form and clicks "Search" →\\rightarrow→ System redirects to `UC02 - Vehicle Search`.  |  |  |
| **Exceptions** | No vehicle data: If no vehicle data is currently available, the system displays the message "No suitable vehicle found" and suggests returning later. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-01 |  |  |
| **Other Information** | Responsive layout supporting mobile, tablet, and desktop viewports.  |  |  |
| **Assumptions** | The server and database are running and accessible.  |  |  |

#### ***4.1.2 Search Vehicles***

| UC02 \- Search Vehicles |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 15/09/2026 |
| **Primary Actor** | Guest, Customer | **Secondary Actors** | None |
| **Trigger** | The user enters or selects search information and clicks the "Search" button. |  |  |
| **Description** | Allows users to search for available vehicles based on keywords (car make/model), pickup date/time, and return date/time. . |  |  |
| **Preconditions** | The user is on the homepage or the vehicle category page. |  |  |
| **Postconditions** | A list of available vehicles for the selected time and location is displayed. |  |  |
| **Normal Flow** | 1\. The user enters keywords and/or selects pickup date/time and return date/time. 2\. The user clicks the "Search" button. 3\. The system validates the rental timeframe. 4\. The system queries the database for active vehicles that have no booking conflicts or scheduled maintenance during the selected timeframe. 5\. The system displays the search results .  |  |  |
| **Alternative Flows** | Modify search criteria: Users can adjust the search timeframe or location directly via the toolbar on the results page. |  |  |
| **Exceptions** | Invalid time: If the vehicle return date/time is earlier than or equal to the pickup date/time, the system displays the error message "Return date must be after pickup date." |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-03, BR-04, BR-05, BR-18, BR-77 |  |  |
| **Other Information** | Search parameters are cached in client-side session storage to persist user inputs across navigation.  |  |  |
| **Assumptions** | Booking schedule data and vehicle availability are accurately updated in real-time. |  |  |

#### ***4.1.3 Filter Vehicle Results***

| UC03 \- Filter Vehicle Results |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 15/09/2026 |
| **Primary Actor** | Guest, Customer | **Secondary Actors** | None |
| **Trigger** | The user selects or changes one or more filter criteria on the filter toolbar. |  |  |
| **Description** | Allows filtering the displayed vehicle list by make, vehicle type, seating capacity, and rental price range. |  |  |
| **Preconditions** | The user is on the vehicle category page or the vehicle search results page. |  |  |
| **Postconditions** | The displayed vehicle list is updated according to the selected filters. |  |  |
| **Normal Flow** | 1\. The user selects the desired filter criteria (vehicle make, vehicle type, number of seats, rental price range). 2\. The system applies the filters and updates the displayed list of vehicles (either instantly or when the user clicks "Apply filters"). |  |  |
| **Alternative Flows** | Reset filters: Users click "Clear filters" to revert filtering criteria to their default state. |  |  |
| **Exceptions** | No matching vehicles: No vehicles found matching the filter criteria \-\> The system displays the message "No vehicles match your filter" and shows a button to clear the filter. |  |  |
| **Priority** | Medium |  |  |
| **Frequency of Use** | Medium |  |  |
| **Business Rules** | BR-06 .  |  |  |
| **Other Information** | Provides sorting controls (Price: Low to High, Price: High to Low, Most Popular).  |  |  |
| **Assumptions** | The displayed list of vehicles includes the attributes available for filtering (make, type, price, seating capacity). |  |  |

#### ***4.1.4 View Vehicle Details***

| UC04 \- View Vehicle Details |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 15/09/2026 |
| **Primary Actor** | Guest, Customer | **Secondary Actors** | None |
| **Trigger** | The user clicks on a specific vehicle from the catalog or search results. |  |  |
| **Description** | Allows viewing full vehicle details, including specifications, photo galleries, rental policies, reviews, and detailed rental rates. |  |  |
| **Preconditions** | The user is on the vehicle category page or the search results page. |  |  |
| **Postconditions** | Detailed vehicle information is fully displayed on the screen. |  |  |
| **Normal Flow** | 1\. The user selects a specific vehicle from the list. 2\. The system retrieves detailed vehicle information from the database. 3\. The system displays: an image gallery, technical specifications (fuel type, transmission, fuel consumption, seating capacity), the listed rental price, and terms & policies regarding cancellation and vehicle return.  |  |  |
| **Alternative Flows** | A1 \- View photo gallery: Users can navigate through the images in the gallery.  |  |  |
| **Exceptions** | Vehicle no longer available: The vehicle has been disabled or removed from the system \-\> The system displays the message "Vehicle no longer available" and returns to the list. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-07  |  |  |
| **Other Information** | None |  |  |
| **Assumptions** | Detailed information and the photo set for the vehicle have been fully uploaded to the system by the administrator. |  |  |

#### ***4.1.5 Register Account***

| UC05 \- Register Account |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/07/2026 |
| **Primary Actor** | Guest | **Secondary Actors** | None  |
| **Trigger** | The user clicks the "Sign Up" / "Register" button on the main app or website interface.  |  |  |
| **Description** | Allow visitors to create a new personal account by providing the required registration information and agreeing to the application's terms.  |  |  |
| **Preconditions** | The guest has not logged into the system.  |  |  |
| **Postconditions** | Newly created accounts are successfully registered with an "Active" status in the database, allowing immediate login and booking without requiring email activation.  |  |  |
| **Normal Flow** | The user clicks the "Sign Up" button on the main interface. The system displays the registration form. The user enters their information into the corresponding fields: **Full Name**, **Phone Number**, **Email**, **Password**, and **Confirm Password**. The user checks the agreement checkbox: *"Tôi đồng ý với Điều khoản dịch vụ và Chính sách bảo mật của ThueNhanh"* (I agree to the Terms of Service and Privacy Policy of ThueNhanh). The user clicks the **"Tạo tài khoản"** (Create account) button. The system validates the input data, encrypts the password, and creates a new account with an "Active" status in the database. The system displays a successful registration notification and redirects the user to the Login page (or automatically logs them into the system).  |  |  |
| **Alternative Flows** | **Sign up with Google:** The user selects the **"Đăng ký nhanh bằng Google"** (Sign up quickly with Google) button to skip manual data entry and proceed directly to the quick authentication process (UC07).  |  |  |
| **Exceptions** | **E1 \- Unaccepted Terms of Service:** The user clicks the "Create account" button without checking the agreement box \-\> The system prevents submission and prompts the user to accept the Terms of Service. **E2 \- Password Mismatch:** The data in the "Confirm Password" field does not match the "Password" field \-\> Displays an error message indicating that the passwords do not match. **E3 \- Duplicate Email/Phone Number:** The entered email or phone number already exists in the system \-\> Displays an error message: "Email or Phone number is already in use." **E4 \- Weak Password:** The password does not meet security standards \-\> Displays an error message requiring a minimum of 8 characters (including uppercase letters, lowercase letters, and numbers). **E5 \- Invalid/Empty Input Format:** The user leaves required fields empty or enters an invalid email/phone format \-\> The system highlights the invalid fields and displays a validation error message. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Medium |  |  |
| **Business Rules** | BR-08, BR-09  |  |  |
| **Other Information** | None |  |  |
| **Assumptions** | None |  |  |

#### ***4.1.6 Log in***

| UC06 \- Log in |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 15/09/2026 |
| **Primary Actor** | Guest, Customer, Staff, Manager, Admin | **Secondary Actors** | None |
| **Trigger** | The user clicks the "Log In" button or accesses a page or function that requires authentication. |  |  |
| **Description** | Allows users to authenticate and access the system in accordance with their assigned roles and permissions. |  |  |
| **Preconditions** | The user already has an account on the system. |  |  |
| **Postconditions** | A session (Session/JWT token) is initialized, and the user is redirected to the interface corresponding to their role. |  |  |
| **Normal Flow** | 1\. The user clicks "Log In". 2\. The user enters their email/username and password. 3\. The user clicks the "Log In" button. 4\. The system checks and authenticates the account information. 5\. The system generates a JWT token/session and redirects the user: Customers are directed to their personal profile or the booking page, while Staff, Managers, and Admins are directed to their respective management pages.  |  |  |
| **Alternative Flows** | A1 \- Remember Login: Users select "Remember Login" to extend the active session duration. A2 \- Log in with Google: Select the quick login method using a Google account (UC07).  |  |  |
| **Exceptions** | E1 — Incorrect information: Incorrect email or password \-\> Display "Incorrect account or password" message. E2 — Locked account: Account is temporarily locked \-\> Display "Your account has been locked; please contact support". |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-10, BR-11  |  |  |
| **Other Information** | None |  |  |
| **Assumptions** | The user already has an existing account on the system and remembers their login information. |  |  |

#### ***4.1.7 Google Authentication***

#### 

| UC07 \- Google Authentication |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 15/09/2026 |
| **Primary Actor** | Guest, Customer | **Secondary Actors** | Google OAuth2 Service, Email System |
| **Trigger** | The user clicks the "Sign in with Google" or "Sign up with Google" button. |  |  |
| **Description** | Allows users to sign up or log in quickly using their Google account via the OAuth 2.0 protocol. |  |  |
| **Preconditions** | Users with a valid Google account. |  |  |
| **Postconditions** | The user has successfully logged in. A new Customer account is automatically created if this is the first login using Google. |  |  |
| **Normal Flow** | 1\. The user clicks the "Sign in with Google" button. 2\. The system redirects the user to the Google OAuth 2.0 authorization interface. 3\. The user selects a Google account and grants the requested permissions. 4\. Google successfully authenticates the user and returns an OAuth token along with user information (email, full name, and profile picture). 5\. The system checks the email: if an account already exists, it logs the user in; if not, it automatically creates a new Customer account using the information from Google. 6\. The system completes the login and redirects the user to the homepage or their personal profile page.  |  |  |
| **Alternative Flows** | None |  |  |
| **Exceptions** | E1 — Authentication cancellation: The user denies permission or closes the Google authentication window \-\> The system returns to the login page and displays the message "Google login cancelled."  |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-12 . |  |  |
| **Other Information** | None |  |  |
| **Assumptions** | The Google OAuth API service is operating stably, and users already have Google accounts. |  |  |

#### ***4.1.8 Log out***

| UC08 \- Log out |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 15/09/2026 |
| **Primary Actor** | Authenticated Users (Customer, Staff, Manager, Admin) | **Secondary Actors** | None |
| **Trigger** | The user selects the "Log out" option from the account information menu. |  |  |
| **Description** | Allows users to safely end the current session. |  |  |
| **Preconditions** | 1\. The user is currently logged into the system. |  |  |
| **Postconditions** | 1\. The login session is terminated, the token is revoked (or blacklisted), and the user is redirected to the homepage or login page. |  |  |
| **Normal Flow** | 1\. The user selects the "Log out" function from the account menu. 2\. The system invalidates the client-side session/token and revokes (blacklists) the token on the server side. 3\. The system redirects the user to the homepage or the login page. 4\. The system displays a "Logged out successfully" notification. |  |  |
| **Alternative Flows** | None |  |  |
| **Exceptions** | None |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-13 |  |  |
| **Other Information** | None |  |  |
| **Assumptions** | The user is currently logged in and has a valid session (Session/Token). |  |  |

#### ***4.1.9 Reset Password***

#### 

| UC09 \- Reset Password |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 15/09/2026 |
| **Primary Actor** | Guest, Customer, Staff, Manager, Admin | **Secondary Actors** | Email Service |
| **Trigger** | The user clicks the "Forgot password" link on the login screen. |  |  |
| **Description** | Allows users who forgot their password to recover account access by providing their registered email address. The system utilizes the external Email Service to dispatch a secure 15-minute verification token/link, allowing the user to safely set a new password. |  |  |
| **Preconditions** | 1\. The user account already exists on the system. |  |  |
| **Postconditions** | 1\. The new password has been successfully updated, and the old password has been disabled. |  |  |
| **Normal Flow** | 1\. The user selects "Forgot Password" on the login screen. 2\. The user enters their registered email and clicks "Send Request". 3\. The system generates a time-limited (15-minute) password reset token and sends an email containing a verification link to the user. 4\. The user opens the email and clicks the password reset link. 5\. The system redirects the user to the new password entry page. 6\. The user enters the new password, confirms it, and clicks "Save Password". 7\. The system saves the encrypted new password and invalidates the reset token. |  |  |
| **Alternative Flows** | None |  |  |
| **Exceptions** | E1 — Email does not exist: The entered email is not in the system \-\> Notification: "Email does not exist." E2 — Token expired: The verification link has exceeded the 15-minute time limit \-\> Notification: "Link expired; please resubmit your request." |  |  |
| **Priority** | Medium |  |  |
| **Frequency of Use** | Low |  |  |
| **Business Rules** | BR-14  |  |  |
| **Other Information** | None |  |  |
| **Assumptions** | The user has access to the email inbox associated with the registered account. |  |  |

#### ***4.1.10 Manage Customer Profile***

| UC10 \- Manage Customer Profile |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Customer  | **Secondary Actors** |  |
| **Trigger** | Customers select "Personal Information" or "Account Management" on their profile page. |  |  |
| **Description** | Allows customers to view, edit, and update their personal information (full name, phone number, ID/Passport number). |  |  |
| **Preconditions** | 1\. Customer has successfully logged into the system. |  |  |
| **Postconditions** | 1\. Customer records are accurately updated in the database; change logs are recorded. |  |  |
| **Normal Flow** | 1\. The customer selects the "Personal Profile" section. 2\. The system loads and displays current profile information: full name, phone number, Citizen ID number. 3\. The customer modifies editable text fields. 4\. The customer clicks "Save changes". 5\. The system validates the input data format. 6\. The system saves the image files to Cloud Storage and updates the database. 7\. The system displays a successful update notification.  |  |  |
| **Alternative Flows** | A1 — No matching results: System displays an empty state message. |  |  |
| **Exceptions** | E1 — Invalid Data Format: (Phone number not 10 digits, image file exceeds size limit) System error messages under corresponding fields and prompts user to re-enter. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Medium |  |  |
| **Business Rules** | BR-16 |  |  |
| **Other Information** |  |  |  |
| **Assumptions** | Customer provides accurate and truthful information. |  |  |

#### ***4.1.11 Change Password***

#### 

| UC11 \- Change Password |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Customer | **Secondary Actors** |  Database System |
| **Trigger** | Customer enters data into the password fields within the "Hồ sơ cá nhân" (Personal Profile) page and clicks the "Lưu thay đổi" (Save changes) button.  |  |  |
| **Description** | Allows logged-in customers to change their account password by confirming their current password and entering a new password directly from their profile management screen.  |  |  |
| **Preconditions** | Customer is logged into the system.  |  |  |
| **Postconditions** | New password is hashed and updated in the database.  |  |  |
| **Normal Flow** | Customer accesses the "Hồ sơ cá nhân" (Personal Profile) page from the account menu. Customer scrolls down to section **"3. Đổi mật khẩu"** (Change Password). Customer enters their **Mật khẩu hiện tại** (Current Password), **Mật khẩu mới** (New Password), and **Xác nhận mật khẩu mới** (Confirm New Password). Customer clicks the **"Lưu thay đổi"** (Save changes) button located at the top right of the screen. The system verifies whether the "Mật khẩu hiện tại" matches the existing password in the database. The system validates that the "Mật khẩu mới" meets the security requirement (at least 6 characters) and matches the confirmation password. The system hashes the new password (using bcrypt/argon2) and updates the database. The system displays a success message (e.g., "Cập nhật mật khẩu thành công").  |  |  |
| **Alternative Flows** | **A1 — Require re-login after password change:** After saving successfully, the system automatically logs out the customer and redirects them to the Login page for security purposes.  |  |  |
| **Exceptions** | **E1 — Incorrect current password:** The system prevents saving and displays an error message: "Mật khẩu hiện tại không chính xác". **E2 — New password identical to current password:** The system displays an error: "Mật khẩu mới không được trùng với mật khẩu hiện tại". **E3 — Weak password:** The new password has fewer than 6 characters \-\> The system displays a validation error requiring at least 6 characters. **E4 — Password mismatch:** The data in the "Confirm New Password" field does not match the "New Password" field \-\> The system displays an error message indicating that the passwords do not match. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Low |  |  |
| **Business Rules** | BR-17 |  |  |
| **Other Information** | The UI hides password characters with dots/asterisks. The password update is submitted together with any profile updates if the user modified other fields simultaneously.  |  |  |
| **Assumptions** | Stable network connection during the password change process.  |  |  |

#### ***4.1.12 Check Vehicle Availability***

#### 

| UC12 \- Check Vehicle Availability |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Customer | **Secondary Actors** | None |
| **Trigger** | Customer selects pickup date/time and return date/time on vehicle detail page or search bar. |  |  |
| **Description** | Allows customers to check whether a specific vehicle model is available during expected pickup and return timeframe. |  |  |
| **Preconditions** | 1\. Vehicle status is Active/Available in the system. |  |  |
| **Postconditions** | 1\. System returns availability status (Available or Booked/Maintenance) with details. |  |  |
| **Normal Flow** | 1.Customer selects pickup and return schedule for the viewed vehicle. 2.Customer clicks "Check Availability". 3.System checks database to verify if vehicle overlaps with any confirmed/ongoing bookings or maintenance schedule in that timeframe. 4.System displays result: "Vehicle available during this period" along with "Book Now" button and estimated total price. |  |  |
| **Alternative Flows** | A1 —  Vehicle unavailable: System displays "Vehicle already booked for this timeframe" and suggests equivalent available vehicles in the same segment. |  |  |
| **Exceptions** | E1 — Invalid timeframe selected: (Return date before pickup date, rental period less than minimum hours) System displays error regarding rental duration rules. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-18 |  |  |
| **Other Information** | Displays an intuitive calendar view showing booked days for the vehicle. |  |  |
| **Assumptions** | Booking schedule data is updated in real-time. |  |  |

#### ***4.1.13 Select Rental Vehicle***

| UC13 \- Select Rental Vehicle |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Customer | **Secondary Actors** | None |
| **Trigger** | Customer clicks "Book Vehicle" or "Select This Vehicle" from list or detail page. |  |  |
| **Description** | Allows customer to select a specific vehicle from search results, choose add-on services/fees (extended insurance, child seat, GPS device, home delivery), and proceed to booking creation. |  |  |
| **Preconditions** | 1\. Customer has selected rental timeframe and vehicle availability is confirmed (UC13). |  |  |
| **Postconditions** | 1\. Selected vehicle and add-on services recorded in Booking Session/Cart. |  |  |
| **Normal Flow** | 1.Customer clicks "Select This Vehicle". 2.System transitions to "Booking Options" screen. 3.System displays vehicle information, daily rental rate, required deposit. 4.Customer selects add-on services (e.g., Trip Insurance, Child Seat, Pre-booked Wi-Fi, Home Delivery). 5.Customer selects pickup location (Branch/Store or Delivery to Location). 6.System calculates and updates fee schedule (Rental Fee \+ Add-on Fees \+ Deposit). 7.Customer clicks "Proceed to Booking".  |  |  |
| **Alternative Flows** | A1 —  Select Home Delivery: Customer inputs delivery address; system calculates delivery fee based on distance (km) and adds to total amount. |  |  |
| **Exceptions** | E1 —  Vehicle selected by another user simultaneously: System displays message "Vehicle was just reserved by another customer, please select another vehicle". |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-19  |  |  |
| **Other Information** | Order summary panel constantly displayed on right column of screen. |  |  |
| **Assumptions** | System integrates map service (Google Maps API) for distance calculation. |  |  |

####

#### ***4.1.14 Create Booking***

| UC14 \- Create Booking |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Customer | **Secondary Actors** | Email/SMS Notification Service, Payment Gateway System |
| **Trigger** | Customer clicks "Confirm Booking" on order summary screen. |  |  |
| **Description** | Allows customer to confirm rental details, enter driver info, agree to rental policies, and initialize booking in pending payment state. |  |  |
| **Preconditions** | 1\. Customer completed vehicle and add-on selection , and is logged in. |  |  |
| **Postconditions** | 1\. Booking record created in CSDL with status "Pending Payment", vehicle temporarily held for 15 minutes. |  |  |
| **Normal Flow** | 1.System displays booking confirmation form containing: Customer Info, Vehicle Info, Pickup/Return Date & Location, Pricing Details, Driver's License Info. 2.Customer checks details, enters notes (if any), and checks "I agree to Terms & Rental Policy". 3.Customer chooses payment method (VNPay / International Card / Bank Transfer). 4.Customer clicks "Complete Booking". 5.System initializes new booking with unique Booking ID, updates status to "Pending Payment". 6.System creates temporary vehicle hold for 15 minutes. 7.System redirects customer to online payment screen (UC20) and sends email confirmation with booking ID. |  |  |
| **Alternative Flows** | A1 —  Pay later: System records booking and sets status to "Confirmed \- Pay at Store". |  |  |
| **Exceptions** | E1 — Customer did not check policy agreement: System displays prompt requiring agreement before proceeding. E2 — Database connection error or hold expiration: System notifies error and prompts retry. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-07,BR-20, BR-21 ,BR-77,BR-80 |  |  |
| **Other Information** | Booking encoded in format BKYYYYMMDD-XXXX. |  |  |
| **Assumptions** | System auto-fills personal details from Customer Profile (UC11). |  |  |

#### ***4.1.15 View Booking Details***

| UC15 \- View Booking Details |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Customer | **Secondary Actors** | None |
| **Trigger** | Customer selects a booking from booking history or clicks link in confirmation email. |  |  |
| **Description** | Allows customer to view all detailed information of a specific booking (vehicle info, dates, cost breakdown, booking status, payment info, check-in QR code). |  |  |
| **Preconditions** | 1\. Customer is logged in and owns the booking. |  |  |
| **Postconditions** | 1\. Full booking details displayed on screen. |  |  |
| **Normal Flow** | 1.Customer selects booking to view. 2.System checks ownership of booking for logged-in account. 3.System queries database and displays full details: Booking ID, Status (Pending Payment / Confirmed / Ongoing / Completed / Cancelled). Vehicle Details (Name, License Plate, Photo). Pickup & Return Schedule & Location. Cost Breakdown (Rental Fee, Add-ons, Deposit, Discounts). Payment History & Check-in QR code for pickup procedure. 4.Customer reviews information and can perform relevant actions (Pay Now, Cancel, Download Invoice).  |  |  |
| **Alternative Flows** | A1 — Booking status is Pending Payment: Displays additional "Pay Now" button. A2 — Booking status is Confirmed (prior to pickup time): Displays additional "Cancel Booking" button. |  |  |
| **Exceptions** | E1 — Booking does not belong to logged-in customer: System notifies "You do not have permission to view this order" (403 Forbidden).  |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-22,BR-81 |  |  |
| **Other Information** | Allows export/print of PDF booking confirmation. |  |  |
| **Assumptions** | QR code dynamically generated based on Booking ID. |  |  |

#### ***4.1.16 View Booking History***

| UC16 \- View Booking History |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Customer | **Secondary Actors** | None |
| **Trigger** | Customer selects "Booking History" or "My Orders" from personal menu. |  |  |
| **Description** | Allows customer to view list of all bookings made (upcoming, ongoing, completed, cancelled) with filters and pagination. |  |  |
| **Preconditions** | 1\. Customer is logged into account. |  |  |
| **Postconditions** | 1\. List of bookings displayed as card list. |  |  |
| **Normal Flow** | 1.Customer accesses "Booking History" page. 2.System loads and displays list of bookings, sorted from newest to oldest. 3.Order cards display summary info: Vehicle Name, Pickup/Return Dates, Total Amount, Status. 4.Customer can switch between status tabs: "All", "Upcoming", "Ongoing", "Completed", "Cancelled". 5.Customer clicks on a booking to view details (navigates to UC16). |  |  |
| **Alternative Flows** | A1 — Use Date Range Filter: Customer selects start/end dates; system filters list accordingly. |  |  |
| **Exceptions** | E1 — Customer has no booking history: System displays empty state with message "You have no trips yet" with a "Explore Vehicles" button. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-23  |  |  |
| **Other Information** | Includes quick search bar by vehicle name or Booking ID. |  |  |
| **Assumptions** | History data retained long-term unless account deletion requested. |  |  |

#### ***4.1.17 Cancel Booking***

####  

| UC17 \- Cancel Booking |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Customer | **Secondary Actors** | Payment Service (processes refund), Email Service |
| **Trigger** | Customer clicks "Cancel Booking" button in View Booking Details screen (UC16). |  |  |
| **Description** | Allows customer to cancel a booking in accordance with company cancellation policy rules. |  |  |
| **Preconditions** | 1\. Booking status is "Pending Payment" or "Confirmed", and cancellation time satisfies policy conditions. |  |  |
| **Postconditions** | 1\. Booking status updated to "Cancelled", vehicle availability released, refund process (if applicable) triggered. |  |  |
| **Normal Flow** | 1.Customer clicks "Cancel Booking" on eligible order. 2.System displays cancellation confirmation window including: Cancellation Reason (selected from list), Policy Information, Estimated Deposit/Rental Refund Amount (based on cancellation timing). 3.Customer selects reason and clicks "Confirm Cancellation". 4.System calculates penalty fee (if applicable) based on business rules. 5.System updates booking status to "Cancelled" and updates vehicle status to available. 6.If booking was paid, system generates refund request (UC22) sent to Payment Service. 7.System sends cancellation and refund detail email to customer. 8.Displays notification "Booking cancelled successfully". |  |  |
| **Alternative Flows** | A1 — Unpaid booking (Pending Payment): Cancelled immediately without refund or penalty. |  |  |
| **Exceptions** | E1 — Ineligible for cancellation: (e.g., past cancellation deadline or vehicle in hand-over process) Cancel button hidden or system notifies "Order past automatic cancellation window. Please contact support". |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Medium |  |  |
| **Business Rules** | BR-24, BR-25, BR-26  |  |  |
| **Other Information** | Records cancellation reasons for customer experience reporting and statistics. |  |  |
| **Assumptions** | Refund bank transfer fees (if any) deducted directly from refund amount. |  |  |

#### ***4.1.18 View Cancellation Policy***

| UC18 \- View Cancellation Policy |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Customer | **Secondary Actors** | None |
| **Trigger** | Customer clicks "Cancellation Policy" link on booking screen, order details, or footer. |  |  |
| **Description** | Allows customer to view regulations, terms, refund percentages, and penalty fees when cancelling a booking. |  |  |
| **Preconditions** | None |  |  |
| **Postconditions** | 1\. Cancellation policy text/pop-up displayed to user. |  |  |
| **Normal Flow** | 1.Customer clicks "Cancellation Policy" link. 2.System loads and displays latest cancellation policy text/table. 3.Table includes cancellation timing milestones, deposit refund percentages, force majeure cases (natural disasters, epidemics), and refund processing procedures. 4.Customer closes window or returns to previous page. |  |  |
| **Alternative Flows** | None |  |  |
| **Exceptions** | E1 — Failed to load policy content: Displays error "Unable to load policy at this time, please try again later". |  |  |
| **Priority** | Medium |  |  |
| **Frequency of Use** | Medium |  |  |
| **Business Rules** | BR-27  |  |  |
| **Other Information** | Can be displayed as a Modal Pop-up so customer booking process is not interrupted. |  |  |
| **Assumptions** | Policy content is clear, transparent, and compliant with consumer protection laws. |  |  |

#### ***4.1.19 Process Booking Payment***

| UC19 \- Process Booking Payment |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Customer | **Secondary Actors** | Payment Gateway (VNPay, VietQR / SePay), Database Engine |
| **Trigger** | Customer clicks the "Pay Now" button after creating a booking (UC15) or from the pending payment order details page. |  |  |
| **Description** | Allows customers to make online payments for rental fees and booking deposits via the VNPay gateway or automated bank transfer via VietQR (SePay), process transaction results, update order status, and confirm successful bookings. |  |  |
| **Preconditions** | 1\. Customer is logged in to the account. 2\. Booking has been created and is in "Pending Payment" status. 3\. The temporary reservation hold time (15 minutes) has not expired. |  |  |
| **Postconditions** | 1\. Booking status changes to Confirmed (or Paid). 2\. Payment transaction is saved in the system with Success status. 3\. Payment/Booking confirmation notification and email are sent to the Customer. |  |  |
| **Normal Flow** | 1.Customer selects a payment method (VNPay / Bank Card / QR Code) and clicks "Confirm Payment". 2.System generates a transaction reference code (TxnRef), calculates the payment amount, and creates a redirect URL to the VNPay payment gateway. 3.Customer is redirected to the VNPay interface. 4.Customer authenticates and completes the transaction on VNPay (QR scan / Bank OTP). 5.VNPay processes the transaction and sends results to the System via webhook (IPN) and redirects the customer to the Return URL. 6.System checks digital signature (Checksum/HMAC) and returned result code (vnp\_ResponseCode \== '00'). 7.System updates transaction status to Success and booking status to Confirmed. 8.System displays successful payment notification and updates real-time in-app booking status to Confirmed. |  |  |
| **Alternative Flows** | A1 — Customer cancels transaction on VNPay portal.           \+Customer clicks "Cancel Transaction" on the VNPay portal.           \+VNPay redirects back to the system with user cancellation error code.           \+System displays transaction cancellation notification and allows customer to select "Retry Payment" if booking is still within 15-minute validity. |  |  |
| **Exceptions** | E1 — Payment failed (Insufficient balance / Wrong OTP / Transaction timed out) E2 — Reservation hold time (15 minutes) expired before payment completion E3 — Signature verification error (Checksum Invalid) |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-28, BR-29 ,BR-80 |  |  |
| **Other Information** | Full vnp\_TransactionNo, vnp\_BankCode, vnp\_PayDate must be stored for daily financial reconciliation. |  |  |
| **Assumptions** | VNPay payment gateway operates stably with continuous Internet connection. |  |  |

#### 

#### 

####

#### ***4.1.20 View Payment History***

#### 

| UC20 \- View Payment History |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Customer | **Secondary Actors** | None |
| **Trigger** | Customer selects "Payment History" in the Account Management menu. |  |  |
| **Description** | Allows customers to review all payment transactions, deposits, additional payments, and refunds associated with their rental bookings. |  |  |
| **Preconditions** | 1\. Customer is logged in to the system account. |  |  |
| **Postconditions** | 1\. Complete and accurate transaction payment history is displayed chronologically. |  |  |
| **Normal Flow** | 1.Customer accesses the "Payment History" page. 2.System queries the list of payment transactions belonging to the customer's account. 3.System displays the transaction list in a table/list format containing: Transaction ID, Order ID, Transaction Date, Amount, Payment Method, Status (Success / Failed / Refunded). 4.Customer clicks on a transaction to view invoice/payment confirmation details. |  |  |
| **Alternative Flows** | A1 — Customer filters transactions by status or date range |  |  |
| **Exceptions** | E1 — Customer has no transactions yet |  |  |
| **Priority** | Medium |  |  |
| **Frequency of Use** | Medium |  |  |
| **Business Rules** | BR-30  |  |  |
| **Other Information** | Supports exporting PDF invoices/payment confirmations upon customer request. |  |  |
| **Assumptions** | All transactions via VNPay or VietQR bank transfer are recorded in real-time in the Payment History table. |  |  |

#### ***4.1.21 Process Refund***

#### 

| UC21 \- Process Refund |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Manager | **Secondary Actors** | Payment Service (VNPay), Customer, System |
| **Trigger** | Valid booking cancellation eligible for refund under cancellation policy, or after contract settlement (UC44) indicating excess deposit to return. |  |  |
| **Description** | Allows Managers to process deposit or rental fee refunds for customers in cases of valid order cancellations, excess deposit returns after vehicle check-out, or approved claims. |  |  |
| **Preconditions** | 1\. Manager is logged in with Financial Management / Refund authorization permissions. 2\. Refund request was calculated automatically by the system or initiated from Cancel Order / Contract Settlement flow. 3\. Refund amount and reason have been verified. |  |  |
| **Postconditions** | 1.Refund order is successfully transmitted to VNPay payment gateway or recorded as manual refund. 2.Refund request status changes to Refunded. 3.Refund confirmation notification and Email are sent to Customer. |  |  |
| **Normal Flow** | 1.Manager accesses the "Refund Requests" list. 2.Manager selects request to process and views details (Order ID, Refund Amount, Reason, Original Payment Method). 3.Manager verifies details, enters approval notes, and clicks "Confirm Refund". 4.System calls VNPay refund API (vnp\_Command \= refund) with original transaction ID and approved amount. 5.VNPay receives and returns refund result. 6.System updates refund request status to Refunded and updates transaction history. 7.System sends detailed refund notification Email to Customer. |  |  |
| **Alternative Flows** | A1 — Manual bank transfer refund (if VNPay automated refund is unsupported or expired) |  |  |
| **Exceptions** | E1 — Payment gateway rejects refund command (API Error / Enterprise VNPay account insufficient balance) |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Medium |  |  |
| **Business Rules** | BR-31  |  |  |
| **Other Information** | All refund approvals by Managers must be logged in system Audit Logs for compliance auditing. |  |  |
| **Assumptions** | VNPay Refund API configuration is integrated and authorized in the production environment. |  |  |

#### 

####

#### ***4.1.22 Manage In-App Booking Notifications***

#### 

| UC22 \- Manage In-App Booking Notifications |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | System, Customer | **Secondary Actors** | Email Service (SendGrid/SMTP), SMS/Zalo ZNS Service, Staff, Manager |
| **Trigger** | Change in order status (Booking Created, Payment, Vehicle Handover, Vehicle Return, Cancellation) or scheduled time triggers (Cronjob reminders 24h/2h prior). |  |  |
| **Description** | Automatically sends notifications (booking confirmation, payment success/failure, pick-up/return reminders, cancellation/refund confirmation) to customers and staff via Email, SMS, or In-app Notifications. |  |  |
| **Preconditions** | 1\. Email/SMS delivery service is configured and operational. 2\. Customer has valid Email address and Phone Number on the order. |  |  |
| **Postconditions** | 1\. Notifications sent successfully to Customer/Staff. 2\. Notification sending log (Notification Log) saved in system. |  |  |
| **Normal Flow** | 1.When an order event occurs (e.g., Booking Successful, Payment Successful, Pick-up reminder 2h prior), System triggers Notification Event. 2.System identifies matching notification template and customer language preference. 3.System populates dynamic variables (Customer Name, Order ID, Vehicle Name, Pick-up/Return Time, Location, Amount) into template. 4.System dispatches notification via Email and In-app Notification (or SMS/Zalo ZNS based on setup). 5.System records delivery status (Sent / Failed) into notification log. |  |  |
| **Alternative Flows** | A1 — Customer views In-app notification list |  |  |
| **Exceptions** | E1 — Email/SMS delivery fails (3rd-party service error or non-existent Email/Phone) |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-32   |  |  |
| **Other Information** | HTML Email templates must be responsive for Desktop and Mobile, including links to view order details and quick check-in QR codes. |  |  |
| **Assumptions** | Customers provide correct Email addresses and phone numbers during registration/booking. |  |  |

#### 

####

#### ***4.1.23 Search Customer Booking***

#### 

#### 

| UC23 \- Search Customer Booking |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | None |
| **Trigger** | Staff opens booking search to find a customer booking for pickup operations. |  |  |
| **Description** | Allows Staff to search bookings by booking code, customer name, phone number or Citizen ID, with status and pickup-date filters. |  |  |
| **Preconditions** | 1\. Staff is logged in with an active, unlocked Staff account. 2\. The session grants access to the booking pickup location or all locations. |  |  |
| **Postconditions** | Matching bookings and today's pickup, return and inspection counts are displayed within the permitted pickup-location scope. No booking data is changed. |  |  |
| **Normal Flow** | 1\. Staff opens the booking search screen. 2\. The system displays dashboard counts, the search field and advanced filters. 3\. Staff enters an optional keyword and selects optional status and pickup-date filters. 4\. Staff selects Search. The system validates the criteria and displays matching bookings, 20 per page. 5\. Staff expands booking details (UC25) or opens handover for a Confirmed booking. |  |  |
| **Alternative Flows** | A1 \- Staff searches without criteria to list accessible bookings. A2 \- Staff changes pages while retaining filters or clears filters to return to the default view. |  |  |
| **Exceptions** | E1 \- Invalid keyword, date range, status or page: display a validation error. E2 \- No matches: display an empty-result message. E3 \- Missing location scope or inactive account: prevent search. E4 \- Data retrieval fails: display a loading error. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-33 |  |  |
| **Other Information** | Keyword length is limited to 100 characters. Status values are PendingPayment, Confirmed, InProgress, Completed and Cancelled. Date filters apply to pickup dates, including the selected end date. QR scanning is not implemented. |  |  |
| **Assumptions** | Customer booking information already exists in the system. |  |  |

####

#### ***4.1.24 View Booking Information***

#### 

#### 

#### 

| UC24 \- View Booking Information |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | None |
| **Trigger** | Staff expands the details of a booking in search results. |  |  |
| **Description** | Displays the customer, vehicle, rental schedule, locations and payment amounts available in the booking search result. |  |  |
| **Preconditions** | 1\. Staff satisfies UC24 access requirements. 2\. The booking is included in the permitted search results. |  |  |
| **Postconditions** | Booking information is visible without changing the booking. |  |  |
| **Normal Flow** | 1\. Staff locates a booking in the result list. 2\. The system displays its code, customer name and phone, vehicle model and plate, pickup/return times, payment sufficiency and booking status. 3\. Staff expands the details control. 4\. The system shows pickup/return locations, rental fee and charges, rental amount paid, required deposit and net deposit collected. |  |  |
| **Alternative Flows** | A1 \- Staff opens the handover screen for a Confirmed booking. |  |  |
| **Exceptions** | E1 \- Search data cannot be loaded: display an error on booking search. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-34 |  |  |
| **Other Information** | Payment sufficiency uses successful rental and deposit transactions, deducting deposit refunds. This view does not display a separate blacklist, driving-license record or detailed add-on list. Access audit logging remains pending as noted in BR-34. |  |  |
| **Assumptions** | Booking, customer, vehicle and payment records exist in the database. |  |  |

####

#### ***4.1.25 Verify Customer Information***

| UC25 \- Verify Customer Information |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/07/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | Customer |
| **Trigger** | Staff reviews the customer on the combined Vehicle Handover screen. |  |  |
| **Description** | Allows Staff to manually compare the recipient with the displayed customer and confirm inspection of original Citizen ID and driving-license documents. |  |  |
| **Preconditions** | 1\. Staff has access to the selected booking. 2\. The handover form is available after the initial eligibility checks. |  |  |
| **Postconditions** | Identity and document confirmations are included in the final handover submission. No separate Verified or Rejected customer status is stored. |  |  |
| **Normal Flow** | 1\. The system displays customer full name, phone and Citizen ID. 2\. Staff inspects the original Citizen ID and driving license and compares the recipient with the displayed customer. 3\. Staff selects the recipient identity confirmation and both document confirmations. 4\. Staff selects or captures one Citizen ID photo and one driving-license photo (UC33). 5\. The server requires these confirmations when Staff submits the combined handover form. |  |  |
| **Alternative Flows** | A1 \- A document or recipient does not match: Staff leaves the confirmation unchecked and does not complete handover. |  |  |
| **Exceptions** | E1 \- Required confirmations or document photos are missing: block final submission and display an error. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-35 |  |  |
| **Other Information** | Verification is performed manually by Staff. The current combined form has no OCR, automatic license expiry/class validation, or persisted rejection reason. |  |  |
| **Assumptions** | The customer presents original documents; Staff determines their validity. |  |  |

#### ***4.1.26 Check Rental Eligibility***

| UC26 \- Check Rental Eligibility |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | Customer |
| **Trigger** | Staff opens or submits the Vehicle Handover screen. |  |  |
| **Description** | Checks booking status, Staff access, required rental/deposit payments and vehicle eligibility before completing handover. |  |  |
| **Preconditions** | 1\. Staff is logged in. 2\. A valid booking identifier is supplied. |  |  |
| **Postconditions** | The handover form is available when initial checks pass; otherwise blocking reasons are shown. Final checks run again before saving. |  |  |
| **Normal Flow** | 1\. The system verifies the active Staff account and pickup-location access. 2\. The system requires booking status Confirmed. 3\. The system checks that successful rental payments cover the rental amount and net successful deposit payments cover the required deposit. 4\. The system checks vehicle readiness. 5\. On final submission, the system rechecks access, status, payments, selected vehicle and conflicting bookings, and requires the document/checklist confirmations. |  |  |
| **Alternative Flows** | A1 \- Staff selects an available replacement of the same model at the booked vehicle's parking location. The server validates that selection during final submission. |  |  |
| **Exceptions** | E1 \- Insufficient payments, unauthorized access or an ineligible vehicle: block handover. E2 \- A concurrent change or overlapping booking makes the selected vehicle unavailable: reject the submission. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-36 |  |  |
| **Other Information** | There is no separate eligibility button, blacklist check, or cash/POS payment-recording function on this screen. |  |  |
| **Assumptions** | Required successful payments have already been recorded by the payment workflow. |  |  |

#### ***4.1.27 Create Pre-Handover Inspection***

| UC27 \- Create Pre-Handover Inspection |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | None |
| **Trigger** | Staff opens handover for an eligible Confirmed booking from booking search. |  |  |
| **Description** | Displays the inspection inputs within the combined Vehicle Handover form; a database inspection record is created only on successful final submission. |  |  |
| **Preconditions** | 1\. Staff has access to the booking. 2\. Initial handover eligibility checks pass. |  |  |
| **Postconditions** | An unsubmitted inspection form is displayed with customer and vehicle information. No persistent In Progress inspection is created at this step. |  |  |
| **Normal Flow** | 1\. Staff opens the selected booking's handover screen. 2\. The system displays customer information and the booked vehicle. 3\. Staff may select another available vehicle of the same model at the same parking location. 4\. The system presents odometer, fuel level, condition confirmations, seven photo inputs and notes. 5\. Staff begins the physical inspection with the customer. |  |  |
| **Alternative Flows** | A1 \- Staff cancels and returns to booking search without submitting the form. |  |  |
| **Exceptions** | E1 \- Eligibility checks fail: display blocking reasons instead of the form. E2 \- Booking is InProgress or Completed: display the already-handed-over state. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Frequent |  |  |
| **Business Rules** | BR-37,BR-79 |  |  |
| **Other Information** | This use case is a logical step of section 5.2, not a separate Create Inspection button or saved draft workflow. |  |  |
| **Assumptions** | Staff can physically inspect the vehicle. |  |  |

#### 

#### 

####

#### ***4.1.28 Record Pre-Handover Vehicle Condition***

#### 

| UC28 \- Record Pre-Handover Vehicle Condition |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | Customer |
| **Trigger** | Staff enters vehicle condition information in the combined handover form. |  |  |
| **Description** | Records the actual vehicle, odometer, fuel/battery level, checklist confirmations, photos and notes about pre-existing damage. |  |  |
| **Preconditions** | 1\. The handover form is available. 2\. Staff and customer inspect the actual vehicle. |  |  |
| **Postconditions** | The entered information remains in the form until final submission; opening or editing the form does not save an inspection. |  |  |
| **Normal Flow** | 1\. Staff selects the actual vehicle to hand over. 2\. Staff enters an integer odometer reading and selects fuel/battery level: 100%, 75%, 50% or 25%. 3\. Staff confirms exterior, interior, lights/horn/wipers, tyres/tools, and keys/documents. 4\. Staff selects five vehicle photos: front, rear, left, right and interior. 5\. Staff optionally records pre-existing scratches and other observations in notes, up to 1,000 characters. |  |  |
| **Alternative Flows** | A1 \- Staff replaces an incorrect photo before submission. A2 \- A required condition is not satisfactory: Staff does not confirm that item and resolves the issue before handover. |  |  |
| **Exceptions** | E1 \- Submitted odometer is invalid or below the selected vehicle's stored reading: reject submission. E2 \- Invalid fuel value, excessive notes or missing checklist/photos: reject submission. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Frequent |  |  |
| **Business Rules** | BR-38 |  |  |
| **Other Information** | Pre-existing scratches are recorded in notes and photos. The combined form does not provide a 360-degree damage diagram or automatic discrepancy threshold. |  |  |
| **Assumptions** | Staff accurately records the observed condition. |  |  |

####

#### ***4.1.29 Complete Pre-Handover Inspection***

#### 

| UC29 \- Complete Pre-Handover Inspection |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | None |
| **Trigger** | Staff submits Confirm and Handover after filling the combined form. |  |  |
| **Description** | Validates and saves the completed pre-handover inspection as part of the same transaction that completes vehicle handover. |  |  |
| **Preconditions** | 1\. The booking is eligible for handover. 2\. Required identity and checklist confirmations, readings and all seven photos are supplied. |  |  |
| **Postconditions** |  **Success:** Inspection status \= `PASSED` and the vehicle can proceed to handover. **Failure:** Inspection status \= `FAILED`; vehicle cannot be handed over. Success: a PreHandover inspection with Staff ID, timestamp, readings, condition and notes is saved with the handover. Failure: database changes are rolled back; no separate FAILED inspection is saved. |  |  |
| **Normal Flow** | 1\. Staff reviews the form and selects Confirm and Handover. 2\. The system validates required fields, confirmations and photos. 3\. The system rechecks booking and selected-vehicle eligibility. 4\. The system inserts the PreHandover inspection and associates vehicle photos. 5\. Inspection persistence and handover activation (UC31-UC32) complete in one database transaction. |  |  |
| **Alternative Flows** | **A1 \- A condition does not pass: Staff leaves its confirmation unchecked and does not complete handover.** |  |  |
| **Exceptions** | **E1 \- Missing or invalid information: display an error and block completion. E2 \- Booking already handed over or no longer eligible: reject completion. E3 \- Persistence failure: roll back database changes and attempt cleanup of uploaded files.** |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Frequent |  |  |
| **Business Rules** | BR-39 |  |  |
| **Other Information** | No separate Complete Inspection action or persisted FAILED workflow exists in the combined screen. Passed checklist information is recorded with the inspection. |  |  |
| **Assumptions** | Staff only confirms satisfactory conditions. |  |  |

####

#### ***4.1.30 Handover Vehicle***

#### 

| UC30 \- Handover Vehicle |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | Customer |
| **Trigger** | Staff selects Confirm and Handover on the combined form. |  |  |
| **Description** | Records physical handover of the selected vehicle, keys and documents, together with inspection and rental activation. |  |  |
| **Preconditions** | 1\. Staff is active and authorized for the pickup location. 2\. Booking is Confirmed and rental/deposit requirements are met. 3\. Identity checks, inspection confirmations, dashboard readings, vehicle photos, and customer-signed physical rental contract photograph are complete. 4\. The selected vehicle satisfies readiness, allocation and booking-conflict checks. |  |  |
| **Postconditions** | The inspection and evidence are saved, the booking becomes InProgress, the selected vehicle becomes Rented, and actual pickup time is recorded. |  |  |
| **Normal Flow** | 1\. Staff verifies the recipient, inspects the vehicle and fills the handover form. 2\. Staff presents the physical Rental Contract Agreement. The customer reviews and hand-signs the physical contract. Staff captures and uploads a clear photograph of the signed contract as legally binding customer signature evidence, hands over keys and vehicle documents, and confirms the corresponding checkbox. 3\. Staff selects Confirm and Handover. 4\. The server validates the complete submission and rechecks current booking/vehicle data. 5\. The system saves inspection and evidence, applies an allowed vehicle reassignment if selected, and activates the rental in one transaction. 6\. The system redirects to booking search filtered by booking code and displays a success message. |  |  |
| **Alternative Flows** | **A1 \- Customer refuses or an issue is found: Staff cancels or leaves the form unsubmitted. No refusal reason is separately stored.** |  |  |
| **Exceptions** | **E1 \- Missing confirmations or evidence, insufficient payment, or an unavailable vehicle: block handover. E2 \- A duplicate/concurrent handover is attempted: reject it after rechecking booking status. E3 \- Saving fails: roll back database changes.** |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Frequent |  |  |
| **Business Rules** | **BR-40** |  |  |
| **Other Information** | UC26-UC33 describe logical parts of a single combined submission, rather than independent sequential save buttons. |  |  |
| **Assumptions** | Staff confirms physical handover accurately. |  |  |

####

#### ***4.1.31 Activate Rental Contract***

#### 

| UC31 \- Activate Rental Contract |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | None |
| **Trigger** | The validated combined handover submission is being saved. |  |  |
| **Description** | Automatically starts the rental within the handover transaction; Staff does not select a separate Activate Contract action. |  |  |
| **Preconditions** | 1\. All handover validations pass. 2\. The booking is still Confirmed and the selected vehicle is eligible. |  |  |
| **Postconditions** | BookingStatus becomes InProgress, VehicleStatus becomes Rented, and ActualPickupDateTime is recorded. The selected vehicle's odometer and fuel values are updated. |  |  |
| **Normal Flow** | 1\. The system saves the inspection and evidence within the handover transaction. 2\. The system updates the selected vehicle status and readings. 3\. The system changes the booking from Confirmed to InProgress and records actual pickup time. 4\. The system commits the transaction and returns Staff to booking search with a success message. |  |  |
| **Alternative Flows** | **A1 \- Actual pickup differs from the scheduled pickup: record actual pickup time while retaining the scheduled booking times.** |  |  |
| **Exceptions** | **E1 \- Booking is no longer Confirmed: prevent activation. E2 \- Any database operation fails: roll back the complete handover transaction.** |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Frequent |  |  |
| **Business Rules** | BR-41 |  |  |
| **Other Information** | Active rental is represented by Bookings.BookingStatus \= InProgress, as clarified in BR-41. There is no separate Activate Contract button. |  |  |
| **Assumptions** | The booking is the operational record for the active rental |  |  |

#### 

####

#### ***4.1.32 Record Vehicle Handover Evidence***

#### 

| UC32 \- Record Vehicle Handover Evidence |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | Customer |
| **Trigger** | Staff selects or captures photos on the combined Vehicle Handover form. |  |  |
| **Description** | Collects seven required photos: original Citizen ID, driving license, and front, rear, left, right and interior vehicle views. |  |  |
| **Preconditions** | 1\. Staff has opened the handover form for an accessible, eligible booking. |  |  |
| **Postconditions** | On successful handover, document evidence is linked to the booking and five vehicle photos are linked to the inspection. Selecting photos alone does not save evidence. |  |  |
| **Normal Flow** | 1\. Staff selects or captures the Citizen ID and driving-license photos. 2\. Staff selects all five vehicle-view photos. 3\. The browser displays previews of selected images. 4\. Staff submits the complete handover form. 5\. The server requires all seven files, checks the JPEG/PNG signature and enforces a maximum of 5 MB per file. 6\. The system stores files outside the web application and saves their references with inspection/document evidence. 7\. The handover transaction commits with the responsible Staff and recorded timestamps. |  |  |
| **Alternative Flows** | **A1 \- Before submitting, Staff replaces an incorrect photo by selecting another file.** |  |  |
| **Exceptions** | **E1 \- Missing, unsupported or oversized file: reject submission. E2 \- Upload or database saving fails: display an error, roll back database changes where applicable, and attempt to remove newly saved files.** |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Frequent |  |  |
| **Business Rules** | **BR-42** |  |  |
| **Other Information** | Matches the seven-photo specification in section 5.2 and BR-42. Signed-contract photo upload, post-handover evidence viewing/editing and full image decoding are outside the currently implemented combined flow. |  |  |
| **Assumptions** | Staff supplies clear, genuine photos of the documents and actual vehicle. |  |  |

#### ***4.1.33 Search Active Rental Contract***

#### 

| UC33 \- Search Active Rental Contract |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | None |
| **Trigger** | Customer arrives to return a vehicle and Staff searches for the corresponding rental.  |  |  |
| **Description** | Allows Staff to locate an active rental contract using booking/customer information.  |  |  |
| **Preconditions** | Staff is authenticated and authorized.  |  |  |
| **Postconditions** | Matching active rental contracts are displayed.  |  |  |
| **Normal Flow** | 1\. Staff opens Vehicle Return. 2\. Staff enters Booking ID, Customer name or phone number. 3\. Staff selects Search. 4\. System validates the search criteria. 5\. System searches active rental contracts. 6\. System displays matching results. 7\. Staff selects the correct rental contract. 8\. System displays contract and vehicle information. |  |  |
| **Alternative Flows** | **A1 – Multiple results:** System displays all matching active contracts and Staff selects the correct one. |  |  |
| **Exceptions** | **E1 – No active rental found:** System displays “No active rental contract found.” |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Frequent |  |  |
| **Business Rules** | BR-43  |  |  |
| **Other Information** |  |  |  |
| **Assumptions** |  |  |  |

#### ***4.1.34 Receive Returned Vehicle***

#### 

| UC34 \- Receive Returned Vehicle |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | Customer  |
| **Trigger** | Customer returns the rented vehicle.  |  |  |
| **Description** | Allows Staff to record that the rented vehicle has physically been returned.  |  |  |
| **Preconditions** | 1\. Active rental contract exists. 2\. Vehicle corresponds to the rental contract. |  |  |
| **Postconditions** | Vehicle return is recorded and return inspection can begin. |  |  |
| **Normal Flow** | 1\. Staff selects the active rental contract. 2\. System displays expected vehicle and return information. 3\. Staff verifies the returned vehicle. 4\. Staff selects **Receive Vehicle**. 5\. System records actual return date/time. 6\. System marks the rental as awaiting return inspection. 7\. System allows Staff to proceed to UC36. |  |  |
| **Alternative Flows** | **A1 – Late return detected:** If actual return time \> scheduled return time, System identifies the rental as late and invokes UC37 – Process Late Return. |  |  |
| **Exceptions** | **E1 – Wrong vehicle:** Staff cannot confirm receipt and System displays an error. **E2 – Contract not active:** System prevents normal return processing. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Frequent |  |  |
| **Business Rules** | BR-44  |  |  |
| **Other Information** |  |  |  |
| **Assumptions** |  |  |  |

#### ***4.1.35 Complete Return Vehicle Inspection***

#### 

| UC35 \- Complete Return Vehicle Inspection |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | Customer  |
| **Trigger** | Staff begins inspection after receiving the returned vehicle.  |  |  |
| **Description** | Allows Staff to inspect the returned vehicle and compare its condition with the Pre-Handover Inspection. |  |  |
| **Preconditions** | 1\. UC35 completed. 2\. Pre-Handover Inspection is available. 3\. Vehicle has physically returned. |  |  |
| **Postconditions** | Return inspection is completed; differences/damage are identified for subsequent processing. |  |  |
| **Normal Flow** | 1\. Staff starts Return Inspection. 2\. System creates the return inspection record. 3\. System loads Pre-Handover Inspection data. 4\. Staff records current odometer. 5\. Staff records fuel/battery level. 6\. Staff checks documents and accessories. 7\. Staff records exterior/interior vehicle condition. 8\. Staff uploads return-condition evidence where required. 9\. System compares returned condition against Pre-Handover condition. 10\. System identifies detected differences. 11\. Staff reviews the comparison. 12\. Staff completes the inspection. 13\. System saves the result and completion time. 14\. If no new issue exists, return processing continues toward settlement. |  |  |
| **Alternative Flows** | **A1 – New damage detected** Staff identifies new damages on the returned vehicle compared to the pre-handover condition. Staff records detailed descriptions of the damages and captures supporting photos. Staff inputs an estimated compensation amount (Dự kiến đền bù) based on the damage severity. Staff clicks "Submit to Manager". The system saves the return inspection report and immediately alerts the Manager to review the damages and finalize the settlement. **A2 – Missing accessory / abnormal fuel level:** Staff records the discrepancy for UC38 – Record Additional Charges where policy permits. |  |  |
| **Exceptions** | **E1 – Required inspection information missing:** System prevents completion. **E2 – Pre-Handover Inspection unavailable:** System warns Staff and prevents automatic condition comparison. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Frequent |  |  |
| **Business Rules** | BR-45  |  |  |
| **Other Information** |  |  |  |
| **Assumptions** |  |  |  |

#### ***4.1.36 Process Late Return***

#### 

| UC36 \- Process Late Return |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | None |
| **Trigger** | Actual return time exceeds the scheduled contract return time.  |  |  |
| **Description** | Allows Staff to record and process a late vehicle return.  |  |  |
| **Preconditions** | 1\. Vehicle has been returned. 2\. Actual return time is known. 3\. Scheduled return time exists. |  |  |
| **Postconditions** | Late return information and applicable late charge are recorded. |  |  |
| **Normal Flow** | 1\. System compares actual return time with scheduled return time. 2\. System detects a late return. 3\. System displays the delay duration. 4\. System retrieves the applicable late-return policy. 5\. System calculates the applicable late fee. 6\. Staff reviews the late-return information. 7\. Staff confirms the result. 8\. System records the late-return record. 9\. Applicable charge becomes available for UC38. |  |  |
| **Alternative Flows** | **A1 – No late fee applicable:** According to configured grace-period/policy, System records the late return but applies no additional charge. |  |  |
| **Exceptions** | **E1 – Missing return time:** System cannot calculate delay. **E2 – Rental policy unavailable:** System prevents automatic late-fee calculation and requests authorized review. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Occasional  |  |  |
| **Business Rules** |  BR-46  |  |  |
| **Other Information** |  |  |  |
| **Assumptions** |  |  |  |

#### ***4.1.37 Record Additional Charges***

#### 

| UC37 \- Record Additional Charges |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | None |
| **Trigger** | Staff identifies an eligible additional charge during return/incident processing.  |  |  |
| **Description** | Allows Staff to record additional charges arising from late return, missing fuel/accessories, damages or other rental violations.  |  |  |
| **Preconditions** | 1\. Rental contract exists. 2\. Supporting return/incident information exists. 3\. Charge reason is identifiable. |  |  |
| **Postconditions** | Valid additional charges are recorded and associated with the rental settlement. |  |  |
| **Normal Flow** | 1\. Staff opens the returned rental. 2\. Staff selects Add Additional Charge. 3\. System displays supported charge categories. 4\. Staff selects the charge type. 5\. Staff enters/selects supporting information. 6\. System calculates the amount according to configured policy where applicable. 7\. Staff reviews the charge. 8\. Staff confirms. 9\. System records charge amount, reason, evidence/reference and Staff ID. 10\. Charge becomes available for final settlement. |  |  |
| **Alternative Flows** | **A1 – Damage requires approval:** Damage-related charge requiring Manager approval is not immediately authorized and proceeds through UC41 and UC42. **A2 – No charge required:** Staff records the finding without creating a financial charge. |  |  |
| **Exceptions** | **E1 – Invalid amount:** System rejects negative/invalid amounts. **E2 – Missing evidence:** For charge types requiring evidence, System prevents submission until evidence is provided. **E3 – Duplicate charge:** System warns Staff and prevents duplicate charging for the same item. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Occasional  |  |  |
| **Business Rules** | BR-47  |  |  |
| **Other Information** |  |  |  |
| **Assumptions** |  |  |  |

#### ***4.1.38 Report Rental Incident***

#### 

| UC38 \- Report Rental Incident & Self-Resolve |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 16/09/2026 (Updated: 14/10/2026) |
| **Primary Actor** | Customer  | **Secondary Actors** | Manager, Roadside Rescue Team  |
| **Trigger** | Customer encounters a vehicle breakdown, puncture, collision, or operational issue during an active rental and accesses the **Báo cáo sự cố (Report Incident)** page.  |  |  |
| **Description** | Allows Customer to report vehicle issues during an active rental or recently completed trip. Customer chooses an active booking, selects the incident category (e.g., Tire Puncture, Scratch, Collision, Engine Breakdown, Lost Key), and classifies severity between two pathways: (1) **Self-Resolve (Tự khắc phục được)** for minor issues where Customer repairs the vehicle at a local garage, followed by uploading post-repair evidence and garage invoices for deposit reimbursement; or (2) **Serious Incident (Nghiêm trọng)** for severe damages or breakdowns where emergency assistance and Manager intervention are dispatched immediately.  |  |  |
| **Preconditions** | 1\. Customer is authenticated and logged into the system.<br>2\. Customer has an active rental contract (`InProgress`) or a newly concluded rental.<br>3\. The selected vehicle belongs to that rental booking.  |  |  |
| **Postconditions** | **Success:** A new incident dossier (`#CASE-xx`) is created and linked to the Customer, Vehicle, and Booking. For Serious incidents, emergency alerts are dispatched to the Manager. For Self-Resolve cases, the dossier transitions to awaiting repair results, allowing Customer to upload repair photos and garage invoices for Manager review (UC40).<br>**Failure:** No incident record is created; validation errors are highlighted.  |  |  |
| **Normal Flow** | **1\. Customer navigates to "Báo cáo sự cố" (Report Incident) from the customer dashboard.<br>2\. The system displays eligible active/recent rentals in a dropdown selector.<br>3\. Customer selects the affected vehicle/booking.<br>4\. Customer selects the incident category (Loại sự cố: Tire Puncture, Scratch, Collision, Mechanical Breakdown, Lost Key, Other).<br>5\. Customer chooses the severity level: "Tự khắc phục được" (Self-Resolve).<br>6\. Customer enters a detailed description of the incident (location, time, initial cause, and vehicle symptoms).<br>7\. Customer uploads incident scene photos.<br>8\. Customer clicks "Gửi báo cáo sự cố" (Submit Incident Report).<br>9\. The system validates required fields and creates a case dossier (#CASE-xx) with status 'Self-Resolving'.<br>10\. After having the vehicle repaired at a nearby garage, Customer navigates to "Cập nhật kết quả tự khắc phục sự cố" (Update Self-Resolve Result).<br>11\. Customer enters the repair description & resolution details.<br>12\. Customer uploads post-repair verification photos and garage payment invoices/receipts.<br>13\. Customer clicks "Xác nhận hoàn tất sửa chữa" (Confirm Repair Completion).<br>14\. The system records the evidence, updates case status to 'Pending Manager Verification', and routes the dossier to Manager Portal (UC40).**  |  |  |
| **Alternative Flows** | **A1 — Serious Incident Pathway:** At step 5, Customer selects "Nghiêm trọng" (Serious Incident) due to collision, severe damage, or engine stall. The system highlights the emergency rescue hotline (1900 8888). Upon submission at step 8, the system marks the case as an emergency, generates status 'Pending Verification / Requires Rescue', and immediately alerts the Manager and technical rescue team for urgent intervention.<br>**A2 — View Incident History:** Customer clicks "Xem lịch sử sự cố đã gửi" to review all previously submitted cases, current processing statuses, and manager settlement results.<br>**A3 — Cancel Submission:** Customer leaves the page before submitting. Unsaved text and photo uploads are discarded.  |  |  |
| **Exceptions** | **E1 — No Eligible Rental:** Customer has no active or eligible rental. The system prevents selection and displays an informational message.<br>**E2 — Missing Required Information:** Mandatory fields (booking, incident type, severity, description) are empty. The system highlights errors and prevents submission.<br>**E3 — Image Upload Exceeds Limit or Fails:** An uploaded photo fails validation or network transfer. The system notifies Customer and permits re-uploading.<br>**E4 — Duplicate Incident Report:** System detects an active pending incident report of the same category on the current booking and warns Customer before proceeding.  |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | As vehicle incidents occur during rentals  |  |  |
| **Business Rules** | BR-48 (Incident Classification & Reporting Guidelines), BR-49 (Self-Resolve Invoice & Evidence Policy)  |  |  |
| **Other Information** | Links directly to UC40 (Manager Incident Verification & Damage Approval) and UC43/UC44 (Final Deposit Deductions/Reimbursements).  |  |  |
| **Assumptions** | Customer has network connectivity to upload photos and receipts. The emergency hotline (1900 8888) is operated 24/7.  |  |  |

#### 

####

#### ***4.1.39 Verify Rental Incident***

#### 

#### 

| UC39 \- *Verify Rental Incident (Damage Case Approval)* |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/07/2026 (Updated: 14/10/2026) |
| **Primary Actor** | Manager | **Secondary Actors** | None |
| **Trigger** | Manager navigates to **Duyệt sự cố (Damage Cases)** in the Manager Portal and clicks **Chi tiết & Duyệt (Details & Review)** on a pending incident report.  |  |  |
| **Description** | Allows Manager to review, cross-examine, and verify reported vehicle incidents and damage cases. The system provides side-by-side technical specification comparisons (Pre-Handover vs. Return Inspection: ODO, fuel %, exterior/interior conditions) along with a multi-stage photo gallery (incident scene, return inspection, and initial handover photos) and customer self-repair evidence (garage invoices/receipts). Manager verifies liability, defines the approved compensation amount, selects the settlement scheme (e.g., deduct from deposit), and enters decision notes for cashier/staff execution.  |  |  |
| **Preconditions** | 1\. Manager is logged in and authorized in the Manager Portal.<br>2\. An incident or damage case exists in status 'Pending' (Chờ duyệt).<br>3\. Associated booking records, vehicle inspection reports, and evidence photos are accessible in the system.  |  |  |
| **Postconditions** | **Success:** The incident case status is updated to 'Approved' (Đã duyệt đền bù) or another approved resolution status; the approved compensation amount, resolution scheme, Manager ID, and decision notes are saved; financial deduction details are forwarded to final rental settlement for deposit deduction.<br>**Failure:** No decision is committed; the incident case remains pending; error messages are displayed.  |  |  |
| **Normal Flow** | **1\. Manager opens the "Duyệt sự cố" (Damage Cases) page from the Manager Portal navigation menu.<br>2\. The system displays the list of incident cases with filters (Pending / All cases) and search by booking code.<br>3\. Manager selects a pending incident case and clicks "Chi tiết & Duyệt".<br>4\. The system displays the comprehensive case dossier (#CASE-xx), including customer/booking details, incident classification, initial estimated costs, comparative technical specifications (Pre-Handover vs. Return Inspection), multi-stage photo galleries (Incident scene, Return check, Pre-handover baseline), and self-repair invoices if applicable.<br>5\. Manager cross-examines the damage report and photos against the pre-handover baseline to verify customer responsibility and authenticity of the damage.<br>6\. In the "Manager Decision" (Quyết định phê duyệt của Quản lý) section, Manager enters the approved compensation amount (Số tiền bồi thường được phê duyệt).<br>7\. Manager selects the approval scheme / status (e.g., "Duyệt phương án & Khấu trừ vào tiền cọc").<br>8\. Manager enters decision notes and financial processing instructions for cashiers/accountants.<br>9\. Manager clicks "Xác nhận Quyết định Phê duyệt" (Confirm Decision).<br>10\. The system validates inputs, updates the incident case with the decision, compensation amount, and timestamp, and forwards the deduction to the booking settlement record.<br>11\. The system displays a success confirmation message.**  |  |  |
| **Alternative Flows** | **A1 — Filter and Search Cases:** At step 2, Manager filters by "Chờ duyệt (Pending)" or searches by booking code. The system dynamically updates the displayed list.<br>**A2 — Customer Self-Resolve Verification:** At step 4–5, if the incident was self-resolved by the customer, Manager reviews uploaded post-repair photos and the garage repair invoice/receipt. Manager validates the repair and sets compensation/reimbursement accordingly.<br>**A3 — Waive Compensation / Mark Invalid:** At step 6–8, Manager determines damage was pre-existing or under warranty. Manager enters 0 VND compensation, selects waiver/rejection, and records reasons.<br>**A4 — Cancel Review:** Manager clicks "Hủy bỏ" or "Quay lại". No changes are saved.  |  |  |
| **Exceptions** | **E1 — Invalid compensation amount:** Manager enters negative numbers or invalid currency. The system prevents submission and highlights the error.<br>**E2 — Missing required decision fields:** Manager submits without selecting an approval scheme. The system highlights required fields.<br>**E3 — Concurrent update:** The case was processed or modified by another user. The system alerts Manager and requests reloading the case.<br>**E4 — Evidence loading failure:** An evidence image file fails to load. The system allows retrying; verification is not submitted without evidence check.  |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | As incidents are reported during active rentals or upon vehicle return  |  |  |
| **Business Rules** | BR-48 (Incident Reporting Classification), BR-49 (Incident Verification & Cross-Examination), BR-50 (Damage Compensation & Deposit Deduction Policy)  |  |  |
| **Other Information** | Approved compensation amounts are linked directly to final deposit settlement (UC43/UC44 - Vehicle Return & Settlement Screen) to ensure accurate deductions.  |  |  |
| **Assumptions** | Vehicle handover inspection records (Pre-Handover) and return inspection records (Return Inspection) are stored with time-stamped photos.  |  |  |

#### ***4.1.40 Manage Vehicle Damage Case***

#### 

#### 

#### 

| UC40 \- Manage Vehicle Damage Case |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/07/2026 |
| **Primary Actor** |  Manager  | **Secondary Actors** | None |
| **Trigger** | Allows Manager to investigate vehicle damage case or selects **Create Damage Case** for a recorded vehicle damage incident.  |  |  |
| **Description** | Allows Staff and Manager to investigate vehicle damage, maintain case information and evidence, propose a resolution, and track the case until it is resolved.  |  |  |
| **Preconditions** | .1. The actor is logged in and authorized to manage damage cases. 2\. The related rental and vehicle records exist. 3\. Damage has been recorded through an incident report or vehicle inspection.  |  |  |
| **Postconditions** | **Success:** The damage case and its processing history are saved. The case remains under investigation, awaits settlement approval, or is resolved according to the completed action. **Failure:** The attempted changes are not committed.  |  |  |
| **Normal Flow** | 1\. The actor opens the damage case management page. 2\. The actor selects an existing case or creates a case associated with recorded damage. 3\. The system displays related rental information, inspection records, and available evidence. 4\. The actor reviews the damage and records investigation findings. 5\. The actor adds supporting evidence and proposed repair costs or other applicable charges. 6\. The actor records a proposed resolution and submits the case for settlement approval when required. 7\. The system validates and saves the case information and processing status. 8\. After the required decision and follow-up actions are completed, the actor records the final resolution. 9\. The system checks the completion conditions, marks the case as resolved, and saves its history.   |  |  |
| **Alternative Flows** | **A1 — Save investigation progress:** At steps 4–6, the actor saves the current findings without submitting a settlement proposal. The case remains under investigation. **A2 — No customer charge:** The investigation concludes that no customer charge is applicable. The actor records the reason and resolves the case if no further action is required. **A3 — Revise settlement proposal:** If a proposal is rejected, the actor updates the findings or proposed charges and resubmits it. **A4 — Cancel changes:** The actor leaves without saving. Unsaved changes are discarded. |  |  |
| **Exceptions** | **E1 — Invalid case data:** Required findings are missing or proposed amounts are invalid. The system displays validation errors. **E2 — Pending approval or action:** At step 9, required approval or follow-up work is incomplete. The system prevents case resolution and shows the outstanding items. **E3 — Concurrent update:** Another user has updated the case. The system requires the actor to reload it before saving.  |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | As vehicle damage is identified  |  |  |
| **Business Rules** | BR-50  |  |  |
| **Other Information** | Approval is handled by UC42 – Approve Incident Settlement. Financial settlement is handled separately by UC43 and UC44   |  |  |
| **Assumptions** | The team will define which damage cases require Manager approval and the conditions for case resolution.  |  |  |

#### ***4.1.41 Approve Incident Settlement***

#### 

#### 

| UC41 \- Approve Incident Settlement |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/07/2026 |
| **Primary Actor** | Manager | **Secondary Actors** | None |
| **Trigger** | Manager opens a submitted incident settlement proposal and selects **Review Settlement** |  |  |
| **Description** | Allows Manager to review and approve or reject proposed repair costs, additional charges, or deposit deductions associated with a verified incident.  |  |  |
| **Preconditions** | 1\. Manager is logged in and authorized to approve incident settlements. 2\. The related incident has been verified. 3\. A settlement proposal exists and is awaiting approval.  |  |  |
| **Postconditions** | **Success:** The decision, Manager identity, decision time, and comments are saved. Approved charges become available for final rental settlement. **Failure:** The proposal remains unchanged and no charges are authorized.  |  |  |
| **Normal Flow** | 1\. Manager opens the pending settlement proposal list. 2\. Manager selects a proposal. 3\. The system displays incident findings, supporting evidence, proposed charges, and relevant deposit information. 4\. Manager reviews the proposal against the applicable rental policies. 5\. Manager selects Approve and confirms the decision. 6\. The system verifies that the proposal is still awaiting approval and that its amounts are valid. 7\. The system records the approval and makes the approved charges available for settlement calculation. 8\. The system displays a success message.   |  |  |
| **Alternative Flows** | **A1 — Reject proposal:** At step 5, Manager selects **Reject**, enters a reason, and confirms. The system records the rejection; the proposed charges are not authorized. **A2 — Request revision:** At step 5, Manager identifies missing evidence or incorrect amounts and returns the proposal with revision comments. **A3 — Cancel review:** Manager exits without submitting a decision. The proposal remains awaiting approval.  |  |  |
| **Exceptions** | **E1 — Proposal already processed:** At step 6, another decision has already been recorded. The system prevents duplicate approval and displays the current result. **E2 — Missing rejection or revision reason:** The system requires a reason before saving the decision. **E3 — Proposal changed:** The proposal was modified after Manager opened it. The system requires a new review of the latest version.  |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | Very low |  |  |
| **Business Rules** | BR-51 |  |  |
| **Other Information** | Approved charges are used by UC43 – Calculate Final Rental Settlement.  |  |  |
| **Assumptions** | Applicable damage and deposit policies have been configured.  |  |  |

#### ***4.1.42 Calculate Final Rental Settlement***

#### 

#### 

| UC42 \- Calculate Final Rental Settlement |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/07/2026 |
| **Primary Actor** | Staff  | **Secondary Actors** | None |
| **Trigger** | The actor selects **Calculate Settlement** for a returned rental.  |  |  |
| **Description** | Allows the system to calculate the final rental charges, previously paid amounts, deposit deductions, refundable deposit, and any outstanding balance.  |  |  |
| **Preconditions** | 1\. The actor is logged in and authorized to access rental settlement. 2\. The vehicle return inspection has been completed. 3\. Applicable rental charges and payment records are available. 4\. Any incident charges requiring approval have been approved.  |  |  |
| **Postconditions** | **Success:** An itemized settlement calculation is saved and displayed. **Failure:** No new final calculation is saved; the system identifies the information preventing calculation.  |  |  |
| **Normal Flow** | 1\. The actor opens the rental settlement page. 2\. The actor selects Calculate Settlement. 3\. The system retrieves the rental period, applicable pricing, confirmed payments, held deposit, and approved additional charges. 4\. The system calculates the total rental charges, including applicable extension fees and additional charges. 5\. The system determines the unpaid amount after accounting for confirmed non-deposit payments. 6\. The system calculates the permitted deposit deduction, remaining refundable deposit, and any balance still payable. 7\. The system saves an itemized calculation with its calculation time. 8\. The system displays the settlement breakdown for review.   |  |  |
| **Alternative Flows** | **A1 — No additional amount payable:** Confirmed payments cover all charges. The refundable deposit is the remaining held deposit. **A2 — Charges exceed the available deposit:** The system applies only the permitted deposit deduction and displays the remaining amount payable. **A3 — Recalculate:** Before financial processing, relevant charges or payment data change. The actor requests a new calculation using the latest records.  |  |  |
| **Exceptions** | **E1 — Pending incident decision:** Required charges are awaiting approval. The system prevents finalization and identifies the pending proposal. **E2 — Missing or inconsistent financial data:** The system cannot determine reliable totals and requests correction. **E3 — Settlement already financially processed:** The system prevents replacement of the processed settlement through normal recalculation.  |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | Very low |  |  |
| **Business Rules** | BR-52 |  |  |
| **Other Information** | This UC calculates amounts only. UC44 performs deposit settlement.  |  |  |
| **Assumptions** | The SRS describes this as automated processing; the initiating Staff/Manager role is proposed and must be confirmed. Pricing, deduction, and rounding rules will be defined separately.  |  |  |

#### ***4.1.43 Process Deposit Settlement***

#### 

#### 

| UC43 \- Process Deposit Settlement |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/07/2026 |
| **Primary Actor** | Manager | **Secondary Actors** | Payment Service  |
| **Trigger** | The actor confirms the final settlement and selects **Process Deposit Settlement**.  |  |  |
| **Description** | Allows Manager to apply authorized deductions against the deposit and process the refund after the return inspection and contract settlement. |  |  |
| **Preconditions** | 1\. The actor is logged in and authorized to initiate deposit settlement. 2\. A current final settlement calculation exists. 3\. The deposit receipt and remaining held amount are recorded. 4\. This deposit settlement has not already been completed.  |  |  |
| **Postconditions** | **Success:** Deposit deductions and any successful refund are recorded, and the deposit settlement is marked completed. **Pending:** A refund request is recorded as awaiting a verified result. **Failure:** The failure is recorded without marking the refund as successful.  |  |  |
| **Normal Flow** | 1\. Manager opens the pending settlement list after the 30-day holding period. 2\. The system displays the held deposit, authorized deductions, refundable amount, and any outstanding balance. 3\. The Manager confirms deposit settlement. 4\. The system checks the calculation, available deposit, and previous settlement transactions. 5\. The system records the authorized deposit deduction without duplicating an existing deduction. 6\. If a refund is due, the system submits a refund request through the supported payment process. 7\. The Payment Service returns a refund result immediately or through a subsequent notification. 8\. The system verifies the result and records the transaction status and reference. 9\. When all required deposit actions succeed, the system marks deposit settlement as completed.   |  |  |
| **Alternative Flows** | **A1 — No refund due:** At step 6, the refundable amount is zero. The system completes deposit settlement after recording the applicable deduction. **A2 — Refund pending:** A final refund result is not yet available. The system keeps the refund pending and updates it when a verified result is received. **A3 — Full deposit refund:** No deduction applies. The system requests a refund of the entire remaining deposit.  |  |  |
| **Exceptions** | **E1 — Refund rejected:** The Payment Service rejects the request. The system records the reason and leaves the refund unresolved. **E2 — Timeout or unknown result:** The system records the uncertain status and checks the existing transaction before permitting another request. **E3 — Duplicate submission:** The system returns the existing settlement status without applying another deduction or refund. **E4 — Stale calculation:** Charges or payments have changed. The system requires recalculation before processing.  |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | Very low |  |  |
| **Business Rules** | BR-53  |  |  |
| **Other Information** | Where applicable, the refund execution may reuse UC22 – Process Refund.   |  |  |
| **Assumptions** | The initiating role and supported refund mechanism must be confirmed. Automatic refunds depend on the configured Payment Service capabilities.  |  |  |

#### ***4.1.44 Complete Rental Contract***

#### 

#### 

| UC44 \- Complete Rental Contract |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/07/2026 |
| **Primary Actor** | Manager  | **Secondary Actors** | None |
| **Trigger** | The actor selects **Complete Contract** on a returned rental contract.  |  |  |
| **Description** | Allows Manager to close a rental contract after vehicle return and all required financial settlement activities have been completed.  |  |  |
| **Preconditions** | 1\. The actor is logged in and authorized to complete rental contracts. 2\. The vehicle has been returned and its return inspection completed. 3\. Required financial settlement has been completed. 4\. The contract has not already been completed.  |  |  |
| **Postconditions** | **Success:** The contract is marked completed, and the completion time and responsible actor are recorded. **Failure:** The contract remains in its existing status.  |  |  |
| **Normal Flow** | Open Modal: The actor locates a returned booking on the management list and clicks the Complete Contract action button. Display Preconditions Checklist: The system displays the Complete Contract modal containing: General Booking Summary (Booking Code, Vehicle Model, License Plate, Customer Name, Phone). Preconditions Checklist with 3 distinct inspection items, each with a dedicated action button: Item 1: Return Inspection: Return checklist status. Item 2: Incident & Damage Handling: Damage case status (Pending / Resolved count). Item 3: Financial & Deposit Settlement: Deposit settlement and refund status. Inspect Item 1 — Return Inspection (Read-only): The actor clicks the View Inspection button next to Item 1\. The system displays the return inspection report submitted by Staff (ODO reading, fuel percentage, exterior/interior checklist, customer return signature). *Note:* This data is read-only (imported directly from Staff field submission, no modifications allowed). The actor reviews and closes the preview. Inspect & Manage Item 2 — Incident & Damage Handling: The actor clicks the View / Manage Damages button next to Item 2\. The system displays existing damage records for this trip. If additional damage is detected during secondary review, the Manager can click Add Damage Case: Enter incident type, detailed reason/description. Input estimated/approved repair cost. Upload evidence photos (Photo URLs / File upload). The actor saves the damage decision, ensuring 0 Pending cases remain. Inspect & Verify Item 3 — Financial & Deposit Settlement: The actor clicks the View Settlement & Refund button next to Item 3\. The system displays the calculated breakdown: Total rental cost, extra charges (late fees, fuel deficit, cleaning fee, damage deductions), and Net Deposit Refund amount. The actor verifies the deduction calculations and uploads the Refund Payment Evidence Image. System Precondition Verification: The system automatically verifies that all 3 conditions are satisfied: Item 1: Return inspection report is complete. Item 2: All damage cases are resolved (0 Pending cases). Item 3: Deposit settlement is reconciled and refund evidence image is present. Confirm Completion: The system activates the Confirm Complete Contract button. The actor clicks the button. Finalize Contract: The system updates the booking status to Completed, saves the completion record (CompletedAt, CompletedBy), and updates the UI with a success notification.    |  |  |
| **Alternative Flows** | **A1 — Review and Return to Checklist :** At Step 3, 4, or 5, the actor opens the detailed drawer/modal of an item, reviews the details, and clicks (Back). The system preserves the checklist state. **A2 — Add New Damage Case During Closure :** At Step 4, if a new scratch or mechanical fault is found, the Manager creates a new incident case, uploads photos, and approves the cost deduction. The system recalculates the deposit deduction in Item 3 automatically. **A3 — Cancel Completion :** At Step 2 or Step 7, the actor clicks **Cancel** or the close icon (X). The modal closes immediately. The booking remains in its existing status without saving any partial completion. **A4 — Contract Already Completed:** If the booking is already Completed, the system displays read-only completion details (Completed Date, Responsible Staff/Manager) and disables the complete button.  |  |  |
| **Exceptions** | **E1 — Outstanding obligation:** At step 4, a required payment, refund, incident decision, or return record is incomplete. The system blocks completion and lists the outstanding items. **E2 — Contract changed:** Another user has updated the contract. The system requires the actor to reload its current state. **E3 — Save failure:** The completion cannot be saved. The contract remains uncompleted  |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | Very low |  |  |
| **Business Rules** | BR-54,BR-74,BR-75,BR-76 |  |  |
| **Other Information** | Vehicle operational status is managed separately from contract completion.  |  |  |
| **Assumptions** | Any policy allowing closure with outstanding obligations is outside this proposed flow and requires separate approval rules.  |  |  |

#### ***4.1.45 Request Rental Extension***

#### 

#### 

| UC45 \- Request Rental Extension (Auto-Confirmed) |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/07/2026 (Updated: 14/10/2026) |
| **Primary Actor** | Customer  | **Secondary Actors** | None |
| **Trigger** | Customer navigates to the **Rental Extension (Gia hạn thuê xe)** page or selects **Extend Rental** on an active rental booking.  |  |  |
| **Description** | Allows Customer to extend the rental duration for an active contract. The system automatically inspects future booking schedules of the vehicle, calculates the additional fee dynamically in real-time based on listed hourly or daily rates, and automatically approves and confirms the extension immediately if no scheduling conflicts exist. The booking's return time is updated instantly to lock the vehicle and prevent overlapping reservations, and the extension fee is recorded to be deducted from the security deposit upon vehicle return.  |  |  |
| **Preconditions** | 1\. Customer is logged into the system. 2\. The rental contract belongs to Customer and its status is active (InProgress). 3\. The vehicle has not been returned. 4\. The vehicle has configured pricing rates (Hourly/Daily) in the system.  |  |  |
| **Postconditions** | **Success:** The extension is automatically approved; a rental extension record is saved with status 'Approved'; the contract's return date and time (ReturnDateTime) is immediately updated to the new deadline to block future bookings; the extension fee is recorded to be deducted from the deposit at return. **Failure:** No extension is granted; the return time remains unchanged; an informative error is displayed (e.g., vehicle schedule conflict).  |  |  |
| **Normal Flow** | **1\. Customer navigates to the Rental Extension page. 2\. The system retrieves and displays the customer's active rental(s), including vehicle name, license plate, booking code, current return deadline, listed hourly/daily rates, and upcoming booking status. 3\. Customer selects the vehicle to extend. 4\. Customer selects the extension billing unit: Hourly (theo tiếng) or Daily (theo ngày). 5\. Customer adjusts the duration using stepper controls or quick selection chips. 6\. The system dynamically calculates the extension fee in real-time (duration × unit rate) and displays the new return date and time. 7\. (Optional) Customer enters a reason for the extension. 8\. Customer clicks "Confirm Instant Extension" (Xác nhận gia hạn chuyến đi ngay). 9\. The system validates the request and automatically checks for scheduling conflicts against subsequent bookings for this vehicle. 10\. The system confirms no conflict exists, saves the extension with status 'Approved', and immediately updates the booking's ReturnDateTime in the database. 11\. The system displays a success confirmation message showing the new return deadline and notes that the extension fee will be deducted from the deposit at return.**   |  |  |
| **Alternative Flows** | **A1 — Vehicle Schedule Conflict:** At step 9-10, the system detects another customer has reserved the vehicle during the requested extension period. The system halts the extension, displays a conflict warning indicating when the next booking starts, and prompts the customer to choose a shorter extension duration or return on time. **A2 — Switch Extension Unit:** Customer toggles between Hourly and Daily. The system resets duration and recalculates the estimated fee and new return time based on the active unit price. **A3 — Cancel Extension:** Before step 8, Customer navigates away. No changes are saved.  |  |  |
| **Exceptions** | **E1 — No active rental:** Customer has no active rental in progress. The system displays a message stating no eligible vehicles are available for extension. **E2 — Contract status changed:** The rental contract is completed or canceled prior to submission. The system rejects the extension. **E3 — Invalid duration:** The entered duration is non-positive or exceeds policy limits. The system prevents submission and highlights the error. **E4 — Transaction failure:** Database update encounters an error. The transaction rolls back and an error notification is shown.  |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | Moderate (used by active customers requiring extended travel time)  |  |  |
| **Business Rules** | BR-55 (Rental Extension & Auto-Confirmation Policy), BR-56 (Vehicle Schedule Conflict Check), BR-74 (Deposit Deductions & Return Settlement)  |  |  |
| **Other Information** | Replaces manual Manager approval with an automated workflow. The extension fee is deducted from the customer's security deposit during return inspection (the vehicle return screen).  |  |  |
| **Assumptions** | Vehicle pricing rates (Hourly and Daily) are configured in RentalPriceConfigs. Turnaround buffers between consecutive rentals are respected.  |  |  |

#### ***4.1.46 Check Extension Availability***

#### 

#### 

| UC46 \- Check Extension Availability |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/07/2026 |
| **Primary Actor** | Staff  | **Secondary Actors** | None |
| **Trigger** | Staff opens a pending extension request and selects **Check Availability**.  |  |  |
| **Description** | Allows Staff and Manager to check whether the currently rented vehicle or an alternative available vehicle of the exact same model fleet at the station lot can accommodate the requested rental extension without conflicting with future bookings.  |  |  |
| **Preconditions** | 1\. Staff is logged in and authorized to check extension availability. 2\. A pending extension request exists. 3\. The associated rental contract is active. 4\. The requested return date and time are valid.  |  |  |
| **Postconditions** | **Success:** The availability result and check time are recorded and displayed. **Failure:** Availability remains unconfirmed; the system does not record an available result |  |  |
| **Normal Flow** | 1\. Staff opens the extension request. 2\. The system displays the vehicle, current contractual return time, and requested return time. 3\. Staff selects Check Availability. 4\. The system retrieves future bookings and recorded periods of vehicle unavailability. 5\. The system checks for conflicts during the additional rental period. If the current vehicle has an upcoming reservation on subsequent days, the system automatically checks whether an alternative unassigned vehicle of the exact same model exists in the station fleet lot. 6\. The system determines that an alternative vehicle of the same model is available to accommodate future bookings (or that no conflict exists). 7\. The system records and displays the result as available for extension with fleet reassignment feasibility, enabling the Manager to approve extension without blocking future customer bookings.   |  |  |
| **Alternative Flows** | **A1 — Fleet Model Fully Booked:** At step 6, all vehicles of the requested model at the station lot have confirmed bookings or maintenance during the overlapping period. The system records the result as unavailable and displays: "Không thể gia hạn do tất cả các xe cùng dòng đã kín lịch đặt." **A2 — Recheck availability:** Staff requests a new check after relevant booking or vehicle schedule data changes. The system records the latest result.  |  |  |
| **Exceptions** | **E1 — Schedule data unavailable:** The system cannot retrieve reliable booking or vehicle schedule data. It displays that availability cannot be confirmed. **E2 — Request changed:** The requested period has changed. The system requires Staff to reload the request. **E3 — Contract no longer active:** The system stops the check and displays the current contract status.  |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | Very low |  |  |
| **Business Rules** | BR-56 |  |  |
| **Other Information** | The result supports UC48 – Approve Rental Extension.  |  |  |
| **Assumptions** | Blocking booking statuses, vehicle unavailability records, and any turnaround buffer are defined by company policy.  |  |  |

#### ***4.1.47 Approve Rental Extension***

#### 

#### 

| UC47 \- Approve Rental Extension |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/07/2026 |
| **Primary Actor** | Staff, Manager  | **Secondary Actors** | None |
| **Trigger** | The actor opens a pending extension request and selects **Review Extension**.  |  |  |
| **Description** | Allows authorized Staff or Manager to approve or reject a rental extension based on vehicle availability, rental conditions, and applicable pricing.  |  |  |
| **Preconditions** | 1\. The actor is logged in and authorized to decide extension requests. 2\. The extension request is pending review. 3\. The rental contract is active. 4\. An availability check has been recorded for the requested period.  |  |  |
| **Postconditions** | **Success:** The approval or rejection decision is recorded. An approved request includes the approved return time and additional fee. **Failure:** No decision is saved. Approval alone does not update the contract period.  |  |  |
| **Normal Flow** | 1\. The actor opens a pending extension request. 2\. The system displays the contract, requested return time, and availability result. 3\. The actor reviews the request and applicable extension conditions. 4\. The system calculates and displays the additional rental fee under the applicable pricing rules. 5\. The actor selects Approve. 6\. The system revalidates request eligibility and checks for current scheduling conflicts. 7\. The system records the approval, approved period, additional fee, and any payment deadline. 8\. The system makes the decision available to Customer. 9\. The system displays a success message.   |  |  |
| **Alternative Flows** | **A1 — Reject request:** At step 5, the actor selects **Reject**, enters a reason, and confirms. The system records the rejection. **A2 — Cancel review:** The actor leaves without submitting a decision. The request remains pending. |  |  |
| **Exceptions** | **E1 — Availability changed:** At step 6, a new conflict exists. The system prevents approval and displays the conflict. **E2 — Request already processed:** The system displays the existing decision and prevents a duplicate decision. **E3 — Fee cannot be calculated:** Pricing information is missing or invalid. The system blocks approval until it is corrected. **E4 — Missing rejection reason:** The system requires the actor to enter a reason.  |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | Very low |  |  |
| **Business Rules** | BR-57 |  |  |
| **Other Information** | UC49 handles additional payment. UC50 updates the contract period after the required payment is confirmed.  |  |  |
| **Assumptions** | The team must define whether approval temporarily holds the additional period and, if so, when that hold expires.  |  |  |

#### ***4.1.48 Process Extension Payment***

#### 

| UC48 \- Process Extension Payment |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/07/2026 |
| **Primary Actor** | Customer  | **Secondary Actors** | Payment Service  |
| **Trigger** | Customer selects **Pay Extension Fee** for an approved rental extension.  |  |  |
| **Description** | Allows Customer to pay the additional rental fee for an approved extension through the configured Payment Service.  |  |  |
| **Preconditions** | 1\. Customer is logged in and owns the associated rental contract. 2\. The extension request has been approved and remains valid for payment. 3\. A positive additional fee is payable. 4\. The extension fee has not already been paid successfully.  |  |  |
| **Postconditions** | **Success:** A verified successful payment is recorded and associated with the approved extension. **Pending:** The transaction remains pending until a verified result is available. **Failure:** The fee remains unpaid and the transaction outcome is recorded.  |  |  |
| **Normal Flow** | 1\. Customer opens the approved extension details. 2\. The system displays the approved return time and additional fee. 3\. Customer selects Pay Extension Fee. 4\. The system verifies the request status and creates a payment transaction for the approved amount. 5\. The system redirects Customer to the Payment Service. 6\. Customer completes the payment process. 7\. The Payment Service sends the transaction result to the system. 8\. The system verifies the result, amount, and transaction reference. 9\. The system records the successful payment and marks the extension fee as paid. 10\. The system displays the payment result and makes the extension available for contract-period updating.   |  |  |
| **Alternative Flows** | **A1 — Customer cancels payment:** Customer leaves or cancels at the Payment Service. The system displays the known transaction status; the extension remains unpaid unless a later verified result confirms payment. **A2 — Payment pending:** A final result is unavailable. The system shows a pending status and updates it when verified information is received. **A3 — Retry payment:** After a confirmed failed or canceled attempt, Customer may initiate another payment if the extension remains valid.  |  |  |
| **Exceptions** | **E1 — Payment failure:** The Payment Service reports failure. The system records the result and displays a failure message. **E2 — Invalid payment notification:** Verification fails or the amount/reference does not match. The system does not mark the extension as paid. **E3 — Duplicate notification:** The system recognizes the existing result and does not record another payment. **E4 — Approval expired or changed:** The system blocks payment initiation. A successful payment received after expiry is flagged for reconciliation before applying the extension |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | Very low |  |  |
| **Business Rules** | BR-58 |  |  |
| **Other Information** | Successful payment satisfies the payment condition for UC50; it does not independently prove that the contract period has been updated.  |  |  |
| **Assumptions** | The same configured payment gateway used for booking payments supports extension payments.  |  |  |

#### ***4.1.49 Update Rental Contract Period***

#### 

| UC49 \- Update Rental Contract Period |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Staff  | **Secondary Actors** | None  |
| **Trigger** | Staff selects an approved rental extension and chooses “Update Rental Contract Period” |  |  |
| **Description** | Allows Staff to update the rental contract period according to an approved rental extension |  |  |
| **Preconditions** | 1\. Staff is logged in and has permission to manage rental contracts 2\. The rental contract exists and is currently active or otherwise eligible for period modification 3\. Customer's rental extension request has been approved 4\. Approved extension information is valid and has not expired 5\. Extension payment has been successfully verified |  |  |
| **Postconditions** | **Success:** The rental contract return time is updated to the approved extended time **Failure:** The original contract period remains unchanged and the update result is recorded |  |  |
| **Normal Flow** | 1\. Staff opens the approved rental extension 2\. The system display the current rental contract period and approved extension period 3\. Staff select “Update Rental Contract Period” 4\. The system verifies extension approval and payment status 5\. The system check that new return time is valid 6\. The system update rental contract with the approved return time 7\. The system display updated rental contract information |  |  |
| **Alternative Flows** |  |  |  |
| **Exceptions** | **E1 \- Extension approval is invalid or expired:** The system reject the renewal request and display a message **E2 \- Required extension payment is not verified:** The system does not update the contract period |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | Low |  |  |
| **Business Rules** | BR-59 |  |  |
| **Other Information** |  |  |  |
| **Assumptions** | The system stores the approved extension and its payment status before the contract period is updated |  |  |

####

#### ***4.1.50 View vehicle list***

#### 

| UC50 \- View Vehicle List |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Manager, Staff | **Secondary Actors** | None  |
| **Trigger** | They open the vehicle management function  |  |  |
| **Description** | Allows managers and staff to view the list of vehicles in the fleet, including operational status, license plates, vehicle models, and current condition. |  |  |
| **Preconditions** | 1\. They are logged in. |  |  |
| **Postconditions** | **Success**: The vehicle list is displayed **Failure:** The system reports that the list cannot be retrieved  |  |  |
| **Normal Flow** | 1\. Manager opens the vehicle management function 2\. The system retrieves the vehicle records 3\. The system displays the vehicle list and relevant vehicle information 4\. Manager reviews the displayed vehicles |  |  |
| **Alternative Flows** |  |  |  |
| **Exceptions** | **E1 \- Vehicle data cannot be retrieved :** The system display an error and the vehicle list is not shown |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-60 |  |  |
| **Other Information** |  |  |  |
| **Assumptions** | Vehicle information is stored and available to the system |  |  |

#### ***4.1.51 Add Vehicle***

#### 

| UC51 \- Add Vehicle |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Manager | **Secondary Actors** | None |
| **Trigger** | Manager selects “Add Vehicle” |  |  |
| **Description** | Allows Manager to add a new vehicle to the fleet |  |  |
| **Preconditions** | 1\. Manager is logged in 2\. Required vehicle is available |  |  |
| **Postconditions** | **Success:** A new vehicle profile is created, assigned a license plate and a unique vehicle model, and added to the fleet with an 'Available' status. In case of failure, the vehicle is not created, and an error message is displayed. **Pending:** The transaction remains pending until a verified result is available. **Failure:** The fee remains unpaid and the transaction outcome is recorded.  |  |  |
| **Normal Flow** | 1\. Manager selects “Add Vehicle” 2\. The system displays the vehicle creation form 3\. Manager enters the vehicle information 4\. The system validates the entered information 5\. The system creates the vehicle record 6\. The system displays a successful result |  |  |
| **Alternative Flows** | **A1 \- Manager cancels creation :** Manager cancels before saving. The system discards the entered information and returns to the vehicle list |  |  |
| **Exceptions** | **E1 \- Required information is missing or invalid :** The system highlights the invalid fields and does not create the vehicle **E2 \- Vehicle identifier already exists:** The system rejects the creation and asks Manager to provide a unique identifier |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | Very low |  |  |
| **Business Rules** | BR-61 |  |  |
| **Other Information** |  |  |  |
| **Assumptions** | The system can uniquely identify each vehicle |  |  |

#### ***4.1.52 Update Vehicle Information***

#### 

| UC52 \- Update Vehicle Information |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Manager | **Secondary Actors** | None |
| **Trigger** | Manager selects an existing vehicle and chooses “Update Vehicle Information” |  |  |
| **Description** | Allows Manager to modify information of an existing vehicle |  |  |
| **Preconditions** | 1\. Manager is logged in 2\. The selected vehicle exists |  |  |
| **Postconditions** | **Success:** The selected vehicle information is updated  **Failure:** The previous vehicle information remains unchanged  |  |  |
| **Normal Flow** | 1\. Manager selects a vehicle. 2\. The system displays the current vehicle information. 3\. Manager modifies the required information. 4\. The system validates the changes. 5\. The system saves the updated vehicle information. 6\. The system displays the updated information.  |  |  |
| **Alternative Flows** | **A1 \- Manager cancels the update:** The system discards the changes and keeps the existing vehicle information |  |  |
| **Exceptions** | **E1 \- Updated information is invalid:** The system rejects the changes **E2 \- Unique vehicle information conflicts with another vehicle:** The system does not save the conflicting value |  |  |
| **Priority** | Medium |  |  |
| **Frequency of Use** | Low |  |  |
| **Business Rules** | BR-62,BR-78 |  |  |
| **Other Information** | Only the information permitted by the system may be modified |  |  |
| **Assumptions** | The system maintains the current vehicle record before an update is saved |  |  |

#### ***4.1.53 Delete Vehicle***

#### 

| UC53 \- Delete Vehicle |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Manager | **Secondary Actors** | None |
| **Trigger** | Manager selects a vehicle and chooses “Delete” |  |  |
| **Description** | Allows Manager to remove a vehicle from the managed fleet |  |  |
| **Preconditions** | 1\. Manager is logged in 2\. The selected vehicle exists |  |  |
| **Postconditions** | **Success:** The vehicle is removed from the fleet **Failure:** The vehicle remains unchanged |  |  |
| **Normal Flow** | 1\. Manager selects a vehicle 2\. The system displays the vehicle information 3\. Manager confirms deletion 4\. The system checks is the vehicle can be deleted or not 5\. The system removes the vehicle from the active fleet 6\. The system displays the result |  |  |
| **Alternative Flows** | **A1 \- Manager cancel deletion:** The system keeps the vehicle unchanged |  |  |
| **Exceptions** | **E1 \- Vehicle can not be deleted or in booking:** The system keeps the vehicle unchanged |  |  |
| **Priority** | Medium |  |  |
| **Frequency of Use** | Very low |  |  |
| **Business Rules** | BR-63 |  |  |
| **Other Information** |  |  |  |
| **Assumptions** | The system can determine whether a vehicle has active dependencies |  |  |

#### ***4.1.54 Manage Vehicle Status***

#### 

| UC54 \- Manage Vehicle Status |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Manager, Staff | **Secondary Actors** | None |
| **Trigger** | They select a vehicle and make a status change |  |  |
| **Description** | Allows them to update the operational status of a vehicle |  |  |
| **Preconditions** | 1\. They are logged in |  |  |
| **Postconditions** | **Success:** The vehicle status is updated **Failure:** The current status remains unchanged  |  |  |
| **Normal Flow** | 1\. They select a vehicle. 2\. The system displays its current status. 3\. They select a new valid status. 4\. The system validates the requested status transition. 5\. The system saves the new status. 6\. The system displays the updated status.  |  |  |
| **Alternative Flows** |  |  |  |
| **Exceptions** | **E1 \- System cannot save the new status:** The system display a message and keeps the previous status **E2 \- Vehicle status can not be updated or in booking:** The system keeps the vehicle unchanged |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-64, BR-86, BR-87 |  |  |
| **Other Information** |  |  |  |
| **Assumptions** | All status is configured by the system. |  |  |

#### ***4.1.55 Manage Rental Price***

#### 

| UC55 \- Manage Rental Price |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Manager | **Secondary Actors** | None |
| **Trigger** | Manager opens the rental pricing function and starts a pricing operation |  |  |
| **Description** | Allows Manager to update rental pricing information |  |  |
| **Preconditions** | 1\. Manager is logged in |  |  |
| **Postconditions** | **Success**: The rental pricing configuration is saved **Failure**: The previous pricing configuration remains unchanged |  |  |
| **Normal Flow** | 1\. Manager opens the rental pricing function 2\. The system displays the existing pricing configuration 3\. Manager creates or updates a price configuration 4\. The system validates the pricing information 5\. The system saves the configuration 6\. The system displays the updated pricing information |  |  |
| **Alternative Flows** | **A1 \- Rental price information is missing or invalid:** The current pricing configuration remains unchanged, the system display a message and manager can input new price again |  |  |
| **Exceptions** |  |  |  |
| **Priority** | Medium |  |  |
| **Frequency of Use** | Medium |  |  |
| **Business Rules** | BR-65 |  |  |
| **Other Information** |  |  |  |
| **Assumptions** | The system has a defined pricing configuration structure |  |  |

#### ***4.1.56 Manage Rental Policy***

#### 

| UC56 \- Manage Rental Policy |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Manager | **Secondary Actors** | None |
| **Trigger** | Manager opens Rental Policy Management and chooses to create a new policy or update an existing policy |  |  |
| **Description** | Allows Manager to create or update rental policy configurations that govern the rules and conditions applied to rental operations |  |  |
| **Preconditions** | 1\. Manager is logged in  |  |  |
| **Postconditions** | **Success**: The rental policy configuration is saved **Failure**: The existing policy remains unchanged |  |  |
| **Normal Flow** | 1\. Manager opens Rental Policy Management 2\. The system displays the existing rental policy configurations 3\. Manager selects “Create New Policy” or “Update Existing Policy” 4\. The system displays the corresponding policy form 5\. Manager enters or modifies the policy information 6\. The system validates the policy information 7\. The system saves the policy configuration 8\. The system displays the updated policy configuration |  |  |
| **Alternative Flows** | **A1 \- Manager cancels the policy operation:** Existing policy information remains unchanged |  |  |
| **Exceptions** | **E1 \- Policy information cannot be saved:** The system keeps the existing policy |  |  |
| **Priority** | Low |  |  |
| **Frequency of Use** | Very low |  |  |
| **Business Rules** | BR-66 |  |  |
| **Other Information** |  |  |  |
| **Assumptions** | The system provides a defined structure for rental policy configuration |  |  |

#### ***4.1.57 Manage Staff Accounts & Shift Scheduling***

#### 

| UC57 \- Manage Staff Accounts & Shift Scheduling |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Manager | **Secondary Actors** | None |
| **Trigger** | Manager opens staff account management and selects an account operation |  |  |
| **Description** | Allows Manager to manage staff accounts |  |  |
| **Preconditions** | 1\. Manager is logged in |  |  |
| **Postconditions** | **Success**: The requested staff account change is saved **Failure**: The previous account information remains unchanged |  |  |
| **Normal Flow** | 1\. Manager opens staff account management 2\. The system displays the staff account list 3\. Manager selects the required account operation 4\. The system displays the relevant form or account information 5\. Manager enters or modifies the information 6\. The system validates the data and authorization 7\. The system saves the change 8\. The system displays changed information |  |  |
| **Alternative Flows** |  |  |  |
| **Exceptions** | **E1 — Staff account information conflicts with an existing account:** The system rejects the conflicting information |  |  |
| **Priority** | Medium |  |  |
| **Frequency of Use** | Low |  |  |
| **Business Rules** | BR-67 |  |  |
| **Other Information** |  |  |  |
| **Assumptions** | Staff accounts are uniquely identifiable |  |  |

#### ***4.1.58 View Revenue Reports***

#### 

| UC58 \- View Revenue Reports |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Manager | **Secondary Actors** | None |
| **Trigger** | Manager opens Revenue Reports |  |  |
| **Description** | Allows Manager to view revenue reports |  |  |
| **Preconditions** | 1\. Manager is logged in |  |  |
| **Postconditions** | **Success**: The revenue report is displayed for the selected criteria **Failure**: The system does not display an incomplete or invalid report |  |  |
| **Normal Flow** | 1\. Manager opens Revenue Reports 2\. The system displays available reporting criteria 3\. Manager selects the reporting period or filters 4\. The system retrieves the relevant revenue data 5\. The system calculates and aggregates the report data 6\. The system displays the revenue report |  |  |
| **Alternative Flows** | **A1 \- No revenue data matches the selected reporting criteria:** The system displays an empty report |  |  |
| **Exceptions** | **E1 \- Revenue data cannot be retrieved:** The system cannot generate the report and displays an error message |  |  |
| **Priority** | Medium |  |  |
| **Frequency of Use** | Medium |  |  |
| **Business Rules** | BR-68 |  |  |
| **Other Information** |  |  |  |
| **Assumptions** | Required revenue data is stored in the system |  |  |

#### ***4.1.59 Monitor Manager Dashboard***

#### 

| UC59 \- Monitor Manager Dashboard |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Manager | **Secondary Actors** | None |
| **Trigger** | Manager logs into the system or clicks the "Dashboard" (Tổng quan) menu on the sidebar.  |  |  |
| **Description** | Allows the Manager to monitor real-time fleet status (Total, Rented, Available vehicles) and quickly access pending operational tasks (To-Do list) such as pending incidents, pending settlements, and vehicles in maintenance.  |  |  |
| **Preconditions** | Manager is successfully logged into the system.  |  |  |
| **Postconditions** | **Success:** The Manager dashboard is displayed with up-to-date fleet statistics and pending task counters.  **Failure:** The system cannot retrieve the data and displays an error state.  |  |  |
| **Normal Flow** | Manager opens the "Dashboard" (Tổng quan) page. The system retrieves real-time data for vehicles and pending operational tasks. The system displays the **"TÌNH TRẠNG ĐỘI XE"** (Fleet Status) section, including 3 metric cards: **Tổng số xe trong hệ thống** (Total vehicles in the system). **Xe đang cho thuê (Rented)**. **Xe sẵn sàng (Available)**. The system displays the **"CẦN XỬ LÝ (TO-DO)"** section, including 3 task cards: **Sự cố chờ duyệt** (Incidents pending approval). **Hợp đồng chờ quyết toán** (Contracts pending settlement). **Xe đang bảo dưỡng** (Vehicles in maintenance). Manager reviews the dashboard and can click the **"Xem ngay"** (View now) or **"Chi tiết"** (Details) buttons on the To-Do cards to directly navigate to the respective processing screens (Incident Approval, Settlement, or Fleet Management).  |  |  |
| **Alternative Flows** | **A1 \- No pending tasks:** If there are 0 pending incidents or contracts, the system still displays the cards with the number "0", indicating that no immediate action is required.  |  |  |
| **Exceptions** | **E1 \- Data retrieval error:** The system cannot connect to the database to fetch fleet or task data \-\> The system displays an error message or shows "0" for all metrics, prompting the Manager to reload the page.  |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | High  |  |  |
| **Business Rules** | None  |  |  |
| **Other Information** | The metrics must be updated in real-time or upon page reload to ensure the Manager always sees the most current operational status.  |  |  |
| **Assumptions** | The system accurately tracks vehicle statuses and workflow states (pending approval, pending settlement).  |  |  |

#### ***4.1.60 Manage User Accounts***

#### 

| UC60 \- Manage User Accounts |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Admin | **Secondary Actors** | None |
| **Trigger** | Allows the administrator to create, view, activate, deactivate, or manage Manager accounts. |  |  |
| **Description** | Allows Admin to manage user accounts in the system |  |  |
| **Preconditions** | 1\. Admin is logged in |  |  |
| **Postconditions** | **Success**: The requested user account change is saved **Failure**: The previous account information remains unchanged |  |  |
| **Normal Flow** | 1\. Admin opens User Account Management 2\. The system displays the user account list 3\. Admin searches for or selects a user account 4\. The system displays the selected account information 5\. Admin performs the permitted account operation 6\. The system validates the operation 7\. The system saves the change 8\. The system displays updated information |  |  |
| **Alternative Flows** | **A1 — No user accounts match the search criteria:** The system displays an empty result and allows Admin to perform another search |  |  |
| **Exceptions** |  |  |  |
| **Priority** | Medium |  |  |
| **Frequency of Use** | Medium |  |  |
| **Business Rules** | BR-70 |  |  |
| **Other Information** |  |  |  |
| **Assumptions** |  |  |  |

#### ***4.1.61 Manage Roles and Permissions***

#### 

| UC61 \- Manage Roles and Permissions |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Admin | **Secondary Actors** | None |
| **Trigger** | Admin opens Roles and Permissions and selects a role or permission operation |  |  |
| **Description** | Allows Admin to manage system roles and access permissions |  |  |
| **Preconditions** | 1\. Admin is logged in |  |  |
| **Postconditions** | **Success**: The role and permission configuration is saved **Failure**: The previous role and permission configuration remains unchanged |  |  |
| **Normal Flow** | 1\. Admin opens Roles and Permissions 2\. The system displays available roles and their permissions 3\. Admin selects a role 4\. The system displays the permissions assigned to the role 5\. Admin adds, removes, or updates permitted permissions 6\. The system validates the configuration 7\. The system saves the changes 8\. The system displays the updated configuration |  |  |
| **Alternative Flows** | **A1 \- Admin cancels the role or permission update:** Existing configuration remains unchanged |  |  |
| **Exceptions** |  |  |  |
| **Priority** | Low |  |  |
| **Frequency of Use** | Low |  |  |
| **Business Rules** | BR-71 |  |  |
| **Other Information** | Admins cannot change their own roles or other admins' roles |  |  |
| **Assumptions** |  |  |  |

#### ***4.1.62 Manage Vehicle Categories***

#### 

| UC62 \- Manage Vehicle Categories |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Admin | **Secondary Actors** | None |
| **Trigger** | Admin opens Vehicle Categories and selects a category operation |  |  |
| **Description** | Allows Admin to create, update, or delete vehicle categories |  |  |
| **Preconditions** | 1\. Admin is logged in |  |  |
| **Postconditions** | Success: The requested vehicle category change is saved Failure: The previous category configuration remains unchanged |  |  |
| **Normal Flow** | 1\. Admin opens Vehicle Categories 2\. The system displays the category list 3\. Admin selects the required category operation 4\. The system displays the relevant category information or form 5\. Admin enters or modifies the category information 6\. The system validates the data and checks category dependencies when applicable 7\. The system saves the change 8\. The system displays the updated category list |  |  |
| **Alternative Flows** |  |  |  |
| **Exceptions** | **E1 — Category already exists:** The system does not creating a duplicate category **E2 — Category is currently referenced by vehicles:** The system prevents deletion while the dependency exists |  |  |
| **Priority** | Medium |  |  |
| **Frequency of Use** | Very low |  |  |
| **Business Rules** | BR-72 |  |  |
| **Other Information** |  |  |  |
| **Assumptions** |  |  |  |

#### ***4.1.63 Monitor System Dashboard***

#### 

| UC63 \- Monitor System Dashboard |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Admin | **Secondary Actors** | None |
| **Trigger** | Admin logs into the system or clicks on the "Dashboard Hệ thống" (System Dashboard) menu on the sidebar.  |  |  |
| **Description** | Allows the Admin to monitor overall system performance through an administrative dashboard, including key KPI metrics (total users, vehicles, revenue) and interactive system-wide revenue charts with data export capabilities.  |  |  |
| **Preconditions** | 1\. Admin is logged into the system.  |  |  |
| **Postconditions** | **Success**: The dashboard is displayed with real-time KPI metrics and revenue charts  **Failure**: The system reports unavailable dashboard information or fails to load data.  |  |  |
| **Normal Flow** | Admin opens the System Dashboard. The system retrieves the latest database statistics and displays the 4 main KPI summary cards: **Tổng Tài khoản Khách hàng** (Total Customer Accounts). **Tài khoản Nhân viên / Quản lý** (Total Staff / Manager Accounts). **Tổng số xe trong hệ thống** (Total Vehicles in the system). **Tổng GMV (Tháng này)** (Total Gross Merchandise Value for the current month). The system renders the System-wide Revenue Chart (Biểu đồ Doanh thu GMV Toàn Hệ thống) using the default timeframe filter. Admin reviews the displayed metrics and chart data.  |  |  |
| **Alternative Flows** | **A1 \- Filter Chart Data:** Admin selects a different timeframe from the dropdown menu (e.g., "Theo Tháng (Năm 2026)"). Admin clicks the **"Lọc dữ liệu"** (Filter data) button. The system re-fetches the data and updates the bar chart accordingly. **A2 \- Export to Excel:** Admin clicks the **"Xuất Excel"** (Export Excel) button. The system generates an `.xlsx` file containing the current revenue statistics and downloads it to the Admin's device. |  |  |
| **Exceptions** | **E1 \- Data retrieval error:** The system cannot connect to the database to retrieve metrics \-\> The system displays an error message and shows zeros (0) on the KPI cards or an empty chart. **E2 \- Empty chart data:** No revenue data matches the selected timeframe \-\> The system displays the chart with empty columns and a message indicating no data. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High  |  |  |
| **Business Rules** | BR-73 |  |  |
| **Other Information** | The dashboard layout should be responsive and automatically refresh data upon page load.  |  |  |
| **Assumptions** | Historical revenue and user data are correctly stored and accessible in the system database. |  |  |

#### 

##

#### ***4.1.64 Monitor StaffDashboard***

#### 

| UC64 \- Monitor StaffDashboard |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Staff | **Secondary Actors** | None |
| **Trigger** | Staff logs into the system or opens the main Operations (Hoạt động vận hành) page on the Staff Portal.  |  |  |
| **Description** | Allows Staff to monitor real-time daily operational metrics, helping them track their workload including the number of vehicles pending handover, pending return, and completed inspections for the current day.  |  |  |
| **Preconditions** | Staff is successfully logged into the system.   |  |  |
| **Postconditions** | **Success:** The system correctly calculates and displays the daily operational metrics.  **Failure:** The system cannot retrieve the data and displays an error state.  |  |  |
| **Normal Flow** | Staff opens the "Hoạt động vận hành" (Operations) page. The system retrieves real-time booking and inspection data for the current day (filtered by the Staff's assigned branch/location). The system calculates and displays the 3 metric cards: **Xe chờ giao hôm nay** (Vehicles pending handover today): The count of confirmed bookings scheduled for pickup on the current date that have not yet been handed over. **Xe chờ trả hôm nay** (Vehicles pending return today): The count of active rental contracts scheduled for return on the current date. **Đã hoàn tất kiểm tra** (Completed inspections): The total number of vehicle inspections (both pre-handover and return) successfully submitted by the staff today. Staff reviews the metrics to prioritize their daily tasks.  |  |  |
| **Alternative Flows** | **A1 \- No tasks for today:** If there are no bookings scheduled for today, the system correctly calculates and displays "0" on all three metric cards.  |  |  |
| **Exceptions** | **E1 \- Data retrieval error:** The system fails to connect to the database to calculate the metrics \-\> The system displays "0" or a loading error icon on the cards, prompting the staff to refresh the page.  |  |  |
| **Priority** | Medium  |  |  |
| **Frequency of Use** | High  |  |  |
| **Business Rules** | None  |  |  |
| **Other Information** | Data must automatically refresh when a handover (UC31) or return inspection (UC36) is successfully completed.  |  |  |
| **Assumptions** | The system time is correctly synced to calculate "today's" data.  |  |  |

#### 

## 

## 

## 

## 

## 

## 

#### 

#### 

####

#### ***4.1.65 Inspect Idle Station Vehicles & Report Maintenance***

#### 

| UC65 \- Inspect Idle Station Vehicles & Report Maintenance |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Staff, Manager  | **Secondary Actors** | None  |
| **Trigger** | Staff or Manager accesses the idle vehicle report and maintenance screen to inspect vehicles parked idle for an extended duration (idle ≥ 7 days without active rental bookings). |  |  |
| **Description** | Allows station staff on duty to physically inspect, maintain, and record operational parameters of vehicles that have been idle in the station parking lot for 7 days or more. Staff executes a structured 4-point technical checklist: (1) 12V auxiliary battery testing & engine warm-up (idling for 15-20 minutes to replenish battery charge) or charging status for electric vehicles; (2) 4-wheel tire pressure inspection to prevent flat-spotting deformation or tire deflation; (3) Current odometer (ODO) and fuel/battery percentage recording; and (4) Interior/exterior inspection including cleanliness, dust, humidity, or engine bay inspection. If staff detects a critical fault—specifically dead 12V battery requiring replacement or mechanical breakdown—the system automatically switches vehicle status to 'Maintenance' (Bảo dưỡng) and immediately blocks the vehicle from future customer bookings. Following garage maintenance or battery replacement, Station Staff physically inspects and performs technical acceptance/sign-off ('Nghiệm thu & Mở xe') on the Staff Portal to restore vehicle status to 'Available' (Sẵn sàng). The Manager reviews idle inspection reports and monitors maintenance progress on the Manager Portal. |  |  |
| **Preconditions** | 1. Staff or Manager is authenticated into the system with valid portal permissions. 2. Vehicles are parked at the station lot and have been idle without rental activity (duration ≥ 7 days). |  |  |
| **Postconditions** | **Success:** The idle vehicle inspection and maintenance report is stored in the system with full checklist metrics and optional vehicle photos. If a dead battery or critical failure is recorded, the vehicle status transitions to 'Maintenance' and is blocked from customer bookings. After maintenance is complete, Staff performs technical acceptance and reopens the vehicle, restoring its status to 'Available'. Manager monitors the resolution status in the Manager Portal. **Failure:** Input validation error prevents submission and displays actionable error messages. |  |  |
| **Normal Flow** | 1. Staff navigates to the Idle Vehicle Management screen (`/staff/lot-inspections`). 2. The system displays the list of station vehicles categorized by idle duration, highlighting vehicles idle for 7 days or longer with an amber alert tag (e.g., "Đã lưu bãi 13 ngày - Cần bảo dưỡng"). 3. Staff selects a specific idle vehicle to initiate the maintenance inspection checklist. 4. Staff performs Step 1 (12V Battery & Engine Status): Starts engine and lets it idle for 15–20 minutes to recharge auxiliary battery, or connects charger for EV; selects corresponding checklist option: "Đã nổ máy sạc bình đạt chuẩn", "Bình yếu, đã kích bình nổ sạc lại", "Xe điện: Đã cắm sạc pin bổ sung", or "Ắc quy chết bình, cần thay thế". 5. Staff performs Step 2 (Tire Pressure): Checks all 4 tires to ensure pressure standards and prevent flat-spotting; selects "Cả 4 lốp đủ áp suất tiêu chuẩn" or "Lốp non hơi - Đã bơm bổ sung đủ". 6. Staff records operational figures: Current ODO (km) and Post-warmup Fuel / Battery percentage (%). 7. Staff records qualitative condition: Exterior & Dust cleanliness, Interior & Odor condition, and optional operational notes (engine bay, rodent check, etc.). 8. Staff optionally attaches photos taken of the vehicle parked at the station lot. 9. Staff submits the idle inspection report. If normal maintenance was performed without critical failure, the system updates the vehicle's last maintenance timestamp and maintains vehicle status as 'Available'. 10. Following physical repairs or battery replacement, Station Staff inspects vehicle condition at the lot, records actual ODO and sign-off notes, and clicks "Nghiệm thu & Mở xe" on the Staff Portal (`/staff/lot-inspections`) to restore vehicle status to 'Available'. Manager accesses the Manager Portal ("Báo cáo xe lưu bãi"), reviews submitted staff reports, filters by date, and monitors maintenance progress. |  |  |
| **Alternative Flows** | **A1 — Critical Battery Failure / Severe Defect Detected:** Staff selects "Ắc quy chết bình, cần thay thế" or flags a mechanical breakdown during inspection. Upon submission, the system automatically transitions the vehicle status to 'Maintenance' (Bảo dưỡng), logs an urgent maintenance ticket, and locks the vehicle from customer bookings and search availability until repaired. **A2 — Staff Technical Acceptance & Status Restoration:** Following physical repairs or battery replacement, Staff accesses the idle vehicle inspection screen on the Staff Portal (`/staff/lot-inspections`), verifies actual ODO, enters acceptance notes, and completes sign-off ("Nghiệm thu & Mở xe"). The system updates the maintenance record to 'Completed' and restores vehicle status to 'Available' (Sẵn sàng) for customer booking. Manager monitors the progress from the Manager Portal. **A3 — Filtering & Viewing Historical Reports:** Staff or Manager selects a specific calendar date to filter historical idle vehicle check logs and view previous inspection metrics. **A4 — Unexpected Lot Incident Reporting:** When staff unexpectedly discovers an issue with any vehicle in the parking lot (e.g. flat/punctured tire, dent/scratch, oil leak, rat chew, dead 12V battery, broken glass), staff clicks 'Báo sự cố' directly on that vehicle's row (or 'Báo cáo sự cố xe bãi' on the toolbar). Staff selects incident category, severity (Emergency lock / Warning monitoring), inputs ODO/fuel, description and damage photos. If marked Emergency, the system immediately locks the vehicle, switches status to 'Maintenance', creates an in-progress repair ticket, and routes the vehicle to the maintenance acceptance queue. **A5 — Automated 10,000 km Periodic Maintenance Cycle Detection, Notification & Segregated Supervision:** When vehicle ODO reaches a 10,000 km milestone (or within 1,000 km warning threshold), the system automatically flags the vehicle on the Fleet Maintenance Portal (`/manager/maintenance`) and Return Inspection workflow (`/staff/return-inspection`), displaying urgent alerts to schedule maintenance. Station Staff physically initiates maintenance and conducts technical acceptance & status reopening on the Staff Maintenance Portal (`/staff/maintenance`), entering actual ODO, service date, base cost, incurred extra costs if any, and uploading photo proof of the garage repair invoice/receipt. Manager operates exclusively in a monitoring capacity: tracking operational status and reviewing consolidated maintenance reports organized by 'NGÀY BẢO DƯỠNG', 'XE BẢO DƯỠNG', 'STAFF BẢO DƯỠNG', 'HẠNG MỤC BẢO DƯỠNG', and 'CHI PHÍ & PHÁT SINH' with full access to view attached garage invoice evidence. Both the due alert list and the maintenance report table strictly paginate at 5 rows per page. Vehicles currently on active rental contracts (VehicleStatus = 'Rented' or active InProgress booking) are automatically filtered out from the maintenance due list and candidate dropdown (BR-64); upon contract completion and vehicle return, eligible vehicles automatically re-surface in the 10,000 km maintenance due alert. After technical acceptance is completed, the system automatically advances the next maintenance target to `ActualODO + 10,000 km` and restores vehicle status to 'Available'. |  |  |
| **Exceptions** | **E1 — Missing Required Operational Metrics:** Staff leaves ODO or Fuel/Battery percentage empty or inputs invalid non-numeric data → System highlights mandatory fields with prompt: "Vui lòng nhập số ODO và mức nhiên liệu/pin hợp lệ." **E2 — Out-of-Range Fuel/Battery Value:** Staff enters Fuel/Battery value < 0% or > 100% → System prompts: "Mức xăng/pin phải nằm trong khoảng từ 0% đến 100%." |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Daily / Weekly (Triggered whenever vehicles exceed idle threshold) |  |  |
| **Business Rules** | BR-01, BR-54, BR-79, BR-86, BR-87 |  |  |
| **Other Information** | Ensures vehicle longevity, battery health, and tire integrity for vehicles waiting in station lots. Prevents customers from receiving vehicles with dead batteries or under-inflated tires. |  |  |
| **Assumptions** | Station staff have physical access to parked fleet vehicles, starter cables/chargers, and tire pressure inflators. |  |  |

####

#### ***4.1.66 View Vehicle Rental History***

#### 

| UC66 \- View Vehicle Rental History |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Admin  | **Secondary Actors** | Manager  |
| **Trigger** | Admin/Manager clicks "View Rental History" on a specific vehicle in the Vehicle Management table.  |  |  |
| **Description** | Allows Admin and Manager to track the entire operational lifecycle of a specific vehicle, including historical rental bookings, rental timelines, renter identities, handover/return inspections, maintenance logs, and incident/damage records.  |  |  |
| **Preconditions** | Admin or Manager is logged into the system. The target vehicle exists in the database.  |  |  |
| **Postconditions** | **Success:** The system displays a chronological timeline and summary table of all past and current rental contracts, drivers, revenues, and incidents associated with the vehicle. **Failure:** Displays an error message if the vehicle record cannot be retrieved.  |  |  |
| **Normal Flow** | 1..Admin accesses the Vehicle Management list (`/admin/vehicles` or `/manager/vehicles`). 2.Admin clicks the "Lịch sử xe" (Rental History) button for a selected vehicle. 3.The system queries all bookings (`Bookings`), inspections (the inspection records), and incident cases (`IncidentDamageCases`) associated with the `VehicleId`. 4.The system presents a structured timeline containing: Booking Code, Customer Name, and Contact Number. Pickup Date/Time and Return Date/Time (scheduled vs. actual). ODO difference and total kilometers driven per rental. Incidents or extra charges incurred during the trip. Net revenue generated by the vehicle. 5.Admin can filter the history by date range or rental status (`Completed`, `InProgress`, `Cancelled`).  |  |  |
| **Alternative Flows** | **A1 \- Vehicle Has No Rental History:** If the vehicle is brand new and has not been rented, the system displays an informative empty state: *"Chưa có lịch sử thuê cho xe này"*.  |  |  |
| **Exceptions** | **E1 \- Vehicle Not Found:** If the vehicle ID is invalid or deleted, the system redirects back with an error: *"Không tìm thấy thông tin xe yêu cầu"*  |  |  |
| **Priority** | High  |  |  |
| **Frequency of Use** | Medium  |  |  |
| **Business Rules** |  |  |  |
| **Other Information** |  |  |  |
| **Assumptions** |  |  |  |

####

#### ***4.1.67 Manage & View Rental Contracts***

## 

## 

#### 

| UC67 \- Manage & View Rental Contracts |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 22/09/2026 |
| **Primary Actor** | Admin, Manager  | **Secondary Actors** | None  |
| **Trigger** | Admin or Manager navigates to "Quản lý hợp đồng" on the portal navigation bar. |  |  |
| **Description** | Provides a comprehensive contract management and audit registry for active and completed rentals. Only contracts for vehicles that have been physically handed over ('InProgress' - Đang thuê) or returned and finalized ('Completed' - Hoàn tất) are included in this management view; reservations awaiting vehicle handover (Pending Payment, Confirmed) or cancelled bookings are excluded. The system displays contract details, legally binding photographic evidence of the signed physical contract document as the customer signature, itemized financial billing (rental fee, deposit, extras), and enables exporting official standardized A4 PDF contracts. |  |  |
| **Preconditions** | 1. Admin or Manager is logged in with valid portal permissions. 2. Rental contracts have reached InProgress or Completed status. |  |  |
| **Postconditions** | **Success:** The actor successfully searches, filters, views contract details, inspects customer signed contract photo evidence, and exports official A4 PDF contracts. **Failure:** System displays an error if the contract record is inaccessible or does not exist. |  |  |
| **Normal Flow** | 1. Actor (Admin or Manager) navigates to "Quản lý Hợp đồng" (`/admin/contracts` or `/manager/contracts`). 2. The system queries and displays only contracts for bookings that have been handed over ('InProgress' - Đang thuê) or returned ('Completed' - Hoàn tất), filtering out pending or cancelled bookings. 3. The contract table displays: Mã HĐ (Contract Code), Khách hàng (Customer Name & Phone), Thông tin xe (Vehicle model & Plate), Thời gian thuê (Pickup & Return date/time), Chi phí (Total rental & Deposit), Trạng thái (Đang thuê / Hoàn tất), Chữ ký (Đã ký nhận xe / Đã ký trả xe), and Thao tác (Xuất PDF, Xem chi tiết). 4. Actor can search by Booking Code, Customer Name, Phone, Vehicle License Plate, Status, or Date Range. 5. Actor clicks "Xem chi tiết" on a contract row. 6. The system displays the comprehensive contract details view: Part A (Company Info / Bên cho thuê), Part B (Customer Legal Profile / Bên thuê xe), Part C (Vehicle Specifications & Rental Schedule), Part D (Itemized Rental & Extra Charges), and Part E (Contract Signature & Evidence). 7. In Part E, the system renders the uploaded photograph of the physical rental contract signed by the customer as the legally binding signature evidence. 8. Actor clicks "Xuất PDF" to generate and download the standardized A4 PDF contract document with embedded digital stamps and signed contract photograph. |  |  |
| **Alternative Flows** | **A1 — Quick Filter by Rental Status:** Actor filters contracts by "Đang thuê" (InProgress) to monitor active rentals on the road, or "Hoàn tất" (Completed) for finalized contracts. **A2 — Direct A4 PDF Contract Export:** Actor clicks "Xuất PDF" directly from the contract table row to download the official PDF contract without opening the detail screen. |  |  |
| **Exceptions** | **E1 — Contract Not Found:** Invalid contract ID → System redirects to contract list with error notification. **E2 — Unauthorized Access:** User without Admin or Manager role attempts access → System redirects to access denied screen. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Daily / Medium |  |  |
| **Business Rules** | BR-54, BR-76 |  |  |
| **Other Information** | Contract records are archived with audit compliance; photographic evidence of signed contracts serves as legal proof of handover agreement. |  |  |
| **Assumptions** | Contracts in InProgress or Completed status possess valid handover records. |  |  |

#### ***4.1.68 Process Security Deposit & Extra Compensation Payment via Fintech VietQR***

#### 

| UC68 \- Process Security Deposit & Extra Compensation Payment via Fintech VietQR |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/10/2026 |
| **Primary Actor** | Staff, Customer | **Secondary Actors** | Payment Gateway (Fintech VietQR MBBank / Napas 24/7) |
| **Trigger** | 1\. **At Vehicle Handover:** Staff clicks *"Pay Security Deposit via VietQR"* on the Vehicle Handover screen (`/staff/handover`) for a `Confirmed` booking.<br>2\. **At Vehicle Return:** Staff records return inspection/extra charges/damage on the Vehicle Return screen (`/return-inspection`) where total extra charges + estimated damage compensation exceed the held deposit (`netDeduction > depositAmount`), and clicks *"Pay Extra Deficit via VietQR"*. |  |  |
| **Description** | Enables 100% cashless Fintech collection of (1) the security deposit (`Deposit_Pay`) together with the customer's bank account details for automated deposit refund prior to vehicle handover, and (2) any extra compensation deficit (`Extra_Pay`) via dynamic VietQR MBBank (`0383400997`) prior to customer return signature. |  |  |
| **Preconditions** | 1\. Staff is authenticated and authorized for the station.<br>2\. For Deposit Payment: Booking status is `Confirmed` (`Rental_Pay` completed) and `Deposit_Pay` has not yet been recorded.<br>3\. For Extra Compensation Payment: Booking status is `InProgress`, and total return deductions (late fee, fuel deficit, cleaning/smoking/ETC fees, estimated repair cost) exceed the initial security deposit (`extraToPay > 0`). |  |  |
| **Postconditions** | **Success:**<br>1\. For Deposit Payment: A `PaymentTransactions` record (`TransactionType = 'Deposit_Pay'`, `PaymentMethod = 'VietQR'`, `TransactionStatus = 'Success'`) is saved, and customer refund bank information (`RefundBankName`, `RefundAccountNumber`, `RefundAccountHolder`, normalized `BankCode`) is stored in `DepositSettlements`.<br>2\. For Extra Compensation Payment: A `PaymentTransactions` record (`TransactionType = 'Extra_Pay'`, `PaymentMethod = 'VietQR'`, `TransactionStatus = 'Success'`) is saved, and the customer's return inspection form state is restored so the customer can sign on the digital Canvas.<br>**Failure:** No payment record is committed; handover or return confirmation remains blocked until payment succeeds. |  |  |
| **Normal Flow** | **Flow A — Security Deposit Payment via VietQR at Handover (`/staff/handover`):**<br>1\. Staff opens the Vehicle Handover screen for a `Confirmed` booking.<br>2\. Staff enters the customer's bank account information for future automated deposit refund (`RefundBankName`, `RefundAccountNumber`, `RefundAccountHolder`) and clicks *"Pay Deposit via VietQR"*.<br>3\. The system saves the draft handover form state in session and redirects to the Fintech VietQR payment screen (`/payment-simulator?type=deposit`) displaying a dynamic VietQR MBBank (`0383400997`) with the exact `DepositAmount` and transfer reference.<br>4\. Customer scans the VietQR code using their banking app and completes the Napas 24/7 transfer.<br>5\. Payment Gateway confirms the transaction; the system records `PaymentTransactions` (`Deposit_Pay`, `Success`) and saves the customer's refund bank info into `DepositSettlements`.<br>6\. The system redirects back to the Vehicle Handover screen with the `"Paid via VietQR"` badge unlocked so Staff and Customer can complete the 10-photo inspection and digital signature.<br><br>**Flow B — Extra Compensation Deficit Payment via VietQR at Return (`/return-inspection`):**<br>1\. During vehicle return inspection, Staff enters ODO, fuel level, additional charges, and any new damage case (`DamageType`, `EstimatedRepairCost`, scene photos).<br>2\. The system calculates total deductions vs. `InitialDeposit` and detects a deficit (`extraToPay = totalDeductions - initialDeposit > 0`).<br>3\. The system displays the inline VietQR payment prompt and locks final return submission. Staff clicks *"Pay Extra Deficit via VietQR"*.<br>4\. The system persists all entered return inspection fields and uploaded damage photos in session (`RETURN_FORM_DRAFT`) and redirects to the VietQR payment gateway (`/payment-simulator?type=extra&amount=...`).<br>5\. Customer scans the VietQR MBBank code to pay the exact deficit amount.<br>6\. The system records `PaymentTransactions` (`Extra_Pay`, `Success`) and redirects back to the Vehicle Return screen with all entered inspection data restored.<br>7\. Customer signs on the HTML5 Digital Canvas and Staff submits the return confirmation. |  |  |
| **Alternative Flows** | **A1 — Deposit or Extra Fee Already Paid:** If the system detects an existing `Success` transaction for `Deposit_Pay` (at handover) or `Extra_Pay` covering the required deficit (at return), the VietQR payment step is skipped and the green `"Paid via VietQR"` confirmation badge is displayed.<br>**A2 — Return Deductions Covered by Deposit (`extraToPay = 0`):** If total extra charges and damage costs are less than or equal to the held security deposit, Flow B is not triggered; deductions are subtracted directly from the deposit. |  |  |
| **Exceptions** | **E1 — Missing Refund Bank Information at Handover:** If Staff initiates deposit payment or handover without valid `RefundBankName`, `RefundAccountNumber`, or `RefundAccountHolder`, the system displays a validation error.<br>**E2 — Unpaid Deficit at Return:** If Staff attempts to submit the return inspection while `extraToPay > 0` and `Extra_Pay` is not completed, the server blocks submission and prompts for VietQR payment.<br>**E3 — VietQR Transaction Cancelled or Timed Out:** The system keeps the draft inspection state in session and allows retrying the VietQR payment without re-entering data. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-28, BR-36, BR-40, BR-52, BR-53, BR-80, BR-86 |  |  |
| **Other Information** | Supports 100% cashless station operations and enables automated Napas 24/7 deposit refund payout upon contract completion (`UC45`). |  |  |
| **Assumptions** | Customer has a mobile banking application capable of scanning Napas 24/7 VietQR codes. |  |  |

#### ***4.1.69 View & Export Electronic VAT Invoice and Deposit Settlement***

#### 

| UC69 \- View & Export Electronic VAT Invoice and Deposit Settlement |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 23/10/2026 |
| **Primary Actor** | Customer, Manager, Admin | **Secondary Actors** | Staff |
| **Trigger** | Actor clicks *"Electronic Invoice / Hóa đơn điện tử"* from Booking Details (`/booking-details`), Payment History (`/payment-history`), Manager Revenue Reconciliation (`/manager/revenue`), or Admin Revenue / Contract Archive (`/admin/revenue`, `/admin/contracts`). |  |  |
| **Description** | Generates and displays an official Electronic Value-Added Tax (VAT) Invoice and Itemized Deposit Settlement Statement (`/invoice` or `/booking-invoice` via `InvoiceServlet`) with full tax breakdown, rental & extra fees, security deposit reconciliation, chronological payment ledger, digital verification stamp, and browser print / PDF export support. |  |  |
| **Preconditions** | 1\. Actor is logged into the system.<br>2\. The target booking exists (`BookingId` or `BookingCode` is valid).<br>3\. If the actor is a Customer (`RoleId = 4`), the booking must belong to that Customer. |  |  |
| **Postconditions** | **Success:** The system renders the Electronic VAT Invoice & Deposit Settlement document (`invoice.jsp`) and allows printing or exporting to PDF.<br>**Failure:** Unauthorized access or invalid booking redirects the user with an error message. |  |  |
| **Normal Flow** | 1\. Actor clicks the *"View Electronic Invoice"* button on a booking or transaction record.<br>2\. `InvoiceServlet` validates user authentication and ownership/role permissions (`Customer` owns the booking, or `Staff` / `Manager` / `Admin`).<br>3\. The system retrieves comprehensive data from the database:<br>   • Booking & Schedule details (`Bookings`, `VehicleModels`, `Vehicles`, actual pickup/return timestamps).<br>   • Customer legal profile (`Users`, `CustomerProfiles.CitizenId`).<br>   • Pre-Handover & Return Inspection ODO/Fuel logs (`InspectionReports`).<br>   • Itemized Extra Charges (`ExtraCharges`) and Damage Cases (`IncidentDamageCases`).<br>   • Deposit Settlement & Refund Bank payout details (`DepositSettlements`).<br>   • All recorded transactions (`PaymentTransactions`: `Rental_Pay`, `Deposit_Pay`, `Extra_Pay`, `Settlement_Refund`, `Cancellation_Refund`).<br>4\. The system calculates the itemized financial breakdown:<br>   • **Section A — Service & VAT Breakdown:** Base Rental Fee (pre-tax), 10% VAT tax breakdown (`netRental = rentalAmount / 1.1`, `vatAmount = rentalAmount - netRental`), Delivery Fee, Extra Charges, and Damage Compensation.<br>   • **Section B — Security Deposit & Settlement Statement:** Initial Deposit collected via VietQR, Total Deductions, Extra Deficit paid via VietQR (`Extra_Pay`), Net Refundable Deposit, and Recipient Bank Account + Napas 24/7 Refund Transaction Reference (`RefundTransactionRef`).<br>   • **Section C — Payment Transaction Ledger:** Chronological table of all payments and refunds with transaction references, methods (`VNPay`, `VietQR`, `Banking`), timestamps, and statuses.<br>5\. The system renders the formatted invoice with a digital verification seal (*"SIGNED & VERIFIED — aCRS FINTECH"*).<br>6\. Actor clicks *"Print Invoice / Export PDF"* (`window.print()`) to print or save the A4 PDF invoice. |  |  |
| **Alternative Flows** | **A1 — Ongoing or Pre-Settlement Booking:** If the booking is `Confirmed` or `InProgress` (not yet settled), the invoice dynamically displays current paid amounts (`Rental_Pay`, `Deposit_Pay`) and marks the Deposit Settlement section as *"Holding / In Progress"*.<br>**A2 — Cancelled Booking:** Displays the cancellation fee and any `Cancellation_Refund` transaction recorded in the ledger. |  |  |
| **Exceptions** | **E1 — Unauthorized Customer Access:** If a logged-in Customer requests an invoice belonging to another customer, `InvoiceServlet` blocks access and redirects to `/my-trips?error=unauthorized`.<br>**E2 — Booking Not Found:** If `id` or `code` does not match any booking, the system redirects to `/vehicles?error=booking_not_found`. |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | High |  |  |
| **Business Rules** | BR-22, BR-30, BR-52, BR-53, BR-54, BR-80, BR-83, BR-87 |  |  |
| **Other Information** | Styled with print-specific CSS (`@media print`) to produce a clean A4 accounting and tax-compliant PDF document without navigation bars or action buttons. |  |  |
| **Assumptions** | Rental prices configured in the system are VAT-inclusive (10% VAT separated on the electronic invoice). |  |  |

#### ***4.1.70 Visual Vehicle Fleet Schedule & Timeline Management***

#### 

| UC70 \- Visual Vehicle Fleet Schedule & Timeline Management |  |  |  |
| ----- | :---- | :---- | :---- |
| **Created By** | SWP391 Team | **Date Created** | 25/10/2026 |
| **Primary Actor** | Manager, Admin  | **Secondary Actors** | None |
| **Trigger** | Manager or Admin navigates to "Lịch trình xe (Timeline)" on the management portal navigation bar. |  |  |
| **Description** | Provides an interactive, visual Gantt-style schedule timeline of all vehicles across the fleet over a selected timeframe (day, week, month). Color-codes vehicle operational statuses: Available (Green), Rented / In Progress (Blue), and Maintenance (Amber/Red). Enables station managers and dispatchers to visualize vehicle utilization, spot scheduling gaps, coordinate booking extensions, and reassign vehicles without scheduling conflicts. |  |  |
| **Preconditions** | 1. Manager or Admin is authenticated with valid portal permissions. 2. Active vehicles and bookings exist in the station fleet. |  |  |
| **Postconditions** | **Success:** The visual interactive timeline is fully rendered, showing real-time booking blocks, vehicle availability slots, and maintenance windows. **Failure:** System displays an error if fleet data cannot be retrieved. |  |  |
| **Normal Flow** | 1. Manager or Admin selects "Lịch trình xe (Timeline)" from the navigation menu. 2. The system queries active fleet vehicles and their associated bookings, extensions, and scheduled maintenance for the chosen date range. 3. The system renders an interactive horizontal timeline grid where rows represent individual vehicles (grouped by model and station) and columns represent chronological time slots. 4. The system color-codes booking bars on the timeline: Green for Available intervals, Blue for Active/Confirmed rental trips, and Amber/Red for Maintenance periods. 5. Actor can filter the timeline by Vehicle Model, Station Lot, Operational Status, or custom Date Range. 6. Hovering or clicking on a booking bar displays a tooltip / modal with Booking Code, Customer Name, Trip Schedule (Pickup to Return), and assigned vehicle plate. 7. The timeline updates dynamically when new bookings, extensions, or vehicle maintenance tickets are saved. |  |  |
| **Alternative Flows** | **A1 — Date Range Navigation:** Actor clicks "Hôm nay" (Today), "Tuần này" (This Week), or "Tháng này" (This Month) to quickly jump to the desired schedule view. **A2 — Conflict Detection for Extension:** When reviewing a rental extension request (UC46), Manager cross-references the timeline to visually confirm whether an alternative vehicle of the same model has an open slot to take over future reservations. |  |  |
| **Exceptions** | **E1 — No Vehicles Found:** If no vehicles match the selected filter, the system displays an empty state banner: "Không có xe nào phù hợp với bộ lọc lịch trình." |  |  |
| **Priority** | High |  |  |
| **Frequency of Use** | Frequent / Daily |  |  |
| **Business Rules** | BR-01, BR-18, BR-54 |  |  |
| **Other Information** | High-efficiency dispatching tool for managers. Integrates with fleet reassignments and multi-vehicle model extension workflows. |  |  |
| **Assumptions** | Fleet vehicles and booking schedules are updated in real-time. |  |  |

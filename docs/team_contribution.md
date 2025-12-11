Here is a **fully comprehensive, role-based guide** for each group member, showing exactly how the entire system works **end-to-end**, but written in a way that each member clearly understands their responsibilities, what data they send and receive, and how their part interacts with your backend.

This is suitable for your **project documentation**, **internal planning**, and **team workflow alignment**.

---

# 🎯 **BIOMETRIC PAYMENT SYSTEM – FULL ROLE-BASED SYSTEM FLOW GUIDE**

Udara's system has four contributors:

1. **Udara – Backend Developer**
2. **Sahan – User (Customer) Mobile App Developer**
3. **Sandalu – Merchant Mobile App Developer**
4. **Imandi – Admin Panel (Web) Developer**

Below is a clear explanation for each member so everyone understands their part of the system and how it connects to others.

---

# 🧩 **1. Overall System Architecture (for all members)**

The entire system consists of:

### **Microservice 1 – Biometric Service (FastAPI)**

* Handles face detection, embedding generation, recognition.
* Stores face embeddings.
* Never touches payment logic.

### **Microservice 2 – Payment Service (Spring Boot)**

* Handles authentication, user management, merchant management.
* Integrates Stripe.
* Handles payment flows, merchant payouts, transaction history.

### **Frontend Components**

* **User App (Flutter)**
* **Merchant App (Flutter)**
* **Admin Panel (Web – React)**

### **Stripe Components**

* Stripe Customer (for users)
* Stripe Payment Methods (users’ cards)
* Stripe Connect Express (merchants)
* PaymentIntents → destination charges → 3% platform fee

Everyone interacts with the backend, but only the backend communicates with Stripe + Biometric Service.

---

# 🧑‍💻 **2. Backend Developer (Udara) – Responsibilities & Flow**

Udara manage the **brains of the system**.

Udara's responsibilities:

---

## **A. Authentication**

* JWT for user login
* JWT for merchant login
* JWT for admin login

---

## **B. User Management**

Backend does:

* Register user
* Create Stripe Customer
* Store stripeCustomerId
* Save default card (paymentMethodId)
* Store faceId (received from biometric service)
* Provide user info to frontend apps

Frontend needs from backend:

* `/users/register`
* `/users/login`
* `/users/link-card`
* `/users/face-link`

---

## **C. Merchant Management**

Backend does:

* Register merchant
* Create Stripe Connect Express Account
* Store stripeAccountId
* Provide onboarding link
* Store merchant’s face for shop login
* Provide merchant info to merchant app

Frontend needs:

* `/merchants/register`
* `/merchants/login`
* `/merchants/onboard`
* `/merchants/balance`
* `/merchants/transactions`

---

## **D. Payment Flow Logic**

Backend does:

* Receive merchant’s face-identified userId
* Verify merchant is authorized
* Create a Stripe PaymentIntent with:

  * customer = user’s stripeCustomerId
  * payment_method = user default card
  * transfer_data.destination = merchant.stripeAccountId
  * application_fee_amount = 3%
* Confirm payment
* Save transaction record in DB
* Update merchant balance

Frontend needs:

* `/payment/initiate`
* `/payment/charge`

---

## **E. Merchant Payout Flow**

Backend does:

* Check merchant balance
* Initiate Stripe transfer to connected account
* Update withdrawals table

Frontend needs:

* `/merchants/withdraw`

---

## **F. Admin Panel API**

Backend provides:

* View all users
* View all merchants
* View payments
* Manage disputes/refunds
* System health checks

APIs:

* `/admin/users`
* `/admin/merchants`
* `/admin/transactions`

---

# 📱 **3. Sahan – User App Developer (Flutter)**

**Goal:** Build the mobile app used by customers to enroll faces, add cards, and pay using face recognition.

### 🔹 Core Responsibilities

1. **User Registration UI**

   * Send data to `/users/register`
   * Store user token

2. **Login UI**

   * Send login credentials
   * Store JWT token

3. **Face Enrollment UI**

   * Capture image using camera
   * Send to Biometric Service:

     * `POST /biometric/enroll`
   * Receive `faceId`
   * Send to backend `/users/face-link`

4. **Card Linking UI**

   * Use Stripe SDK to collect card info
   * Convert card → paymentMethodId
   * Send paymentMethodId to backend `/users/link-card`

5. **Pay at Merchant**

   * Scan merchant QR → gives merchantId
   * Wait for merchant to recognize user's face
   * Receive payment confirmation details from backend
   * Show success screen
   * Show transaction history fetched from backend

6. **User Dashboard**

   * View profile
   * View linked cards
   * View face status
   * View payments made

### 🔹 Data Sent to Backend

* Registration info
* Card paymentMethodId
* faceId from Biometric Service
* Merchant QR id (merchantId)

### 🔹 Data Received

* JWT
* User profile
* Payment confirmation
* Transaction history

---

# 🏪 **4. Sandalu – Merchant App Developer (Flutter)**

**Goal:** Build the app used by shop owners to register, recognize customers, and initiate payments.

### 🔹 Core Responsibilities

1. **Merchant Registration**

   * Send data → `/merchants/register`
   * Receive merchant token

2. **Stripe Onboarding**

   * Backend returns onboarding URL
   * Merchant completes onboarding in browser
   * Store onboarding status

3. **Merchant Login**

   * Use JWT login

4. **Face Recognition Scanner**

   * Scan customer face using front camera
   * Send image to Biometric Service:

     * `POST /biometric/verify`
   * Receive `userId`

5. **Payment Initiation**

   * Once face matches userId:

     * Merchant enters amount
     * Send `userId + merchantId + amount` to:

       * `/payment/initiate`
   * Wait for backend to charge the customer

6. **Payment Result**

   * Receive:

     * status
     * amount
     * fee
     * timestamp
     * transactionId

7. **Merchant Dashboard**

   * Show:

     * earnings
     * payout balance
     * recent transactions

8. **Withdraw**

   * `/merchants/withdraw`
   * Show Stripe payout status

### 🔹 Data Sent to Backend

* Merchant register/login info
* userId from Biometric service
* amount
* withdrawal requests

### 🔹 Data Received

* JWT
* Merchant info
* Payment results
* Balance
* Payout status

---

# 🖥️ **5. Imandi – Admin Panel Developer (Web)**

**Goal:** Build the internal admin dashboard.

### 🔹 Core Responsibilities

1. **Admin Login**

   * `/admin/login`

2. **View All Users**

   * `/admin/users`

3. **View All Merchants**

   * `/admin/merchants`

4. **View All Transactions**

   * `/admin/transactions`

5. **Refund / Dispute Handling**

   * `/admin/refund`
   * `/admin/transaction/{id}`

6. **Monitor Merchant Balances**

   * `/admin/merchant/balances`

7. **System Health & Logs**

   * `/admin/system-status`
   * `/admin/service-health`

8. **Reports**

   * Total platform earnings
   * Total transactions
   * Active merchants
   * Failed transactions

### 🔹 Data Sent to Backend

* Admin login credentials
* Management actions (refunds, disable merchant, etc.)

### 🔹 Data Received

* Full platform data
* Metrics
* Charts
* Error logs

---

# 🔥 **6. End-to-End Payment Scenario (All Members Should Understand)**

### **User side**

1. User opens app
2. Face + card already linked
3. Scans merchant QR

### **Merchant side**

4. Merchant scans user face
5. Biometric Service → returns correct userId

### **Backend (you)**

6. Creates PaymentIntent
7. Charges user's card
8. Transfers **97%** to merchant
9. Keeps **3% platform fee**
10. Saves transaction

### **User App**

11. Shows payment success

### **Merchant App**

12. Shows payment received

### **Admin Panel**

13. Shows system-wide transaction record

---

# 🧠 **7. Team Responsibilities Summary**

| Component                        | Member       | Responsibilities                                                    |
| -------------------------------- | ------------ | ------------------------------------------------------------------- |
| Backend (microservices + Stripe) | **Udara**      | All backend logic, payments, Stripe Connect, APIs, database         |
| User Mobile App                  | **Sahan** | Registration, face enroll, card linking, QR scanning, view payments |
| Merchant Mobile App              | **Sandalu** | Merchant onboarding, face scan, payment initiation, withdrawals     |
| Admin Panel                      | **Imandi** | Dashboard, analytics, refund tools, system oversight                |

---

# 🚀 **Do you want me to generate an illustrated diagram (system architecture + flow) for your documentation?**

# AI Agent Prompt: Fake Banking System (MERN Stack)

**Role:** Expert Full-Stack Developer (MERN Stack)
**Objective:** Create a complete, standalone "Fake Banking System" to simulate financial operations for a final year project. This system will serve as a mock provider for a biometric payment system, allowing demonstration of money transfers without real banking integration.

## Project Overview
Build a web application using the MERN stack (MongoDB, Express.js, React, Node.js) that simulates a modern digital bank (similar to Tremendous or Neo-banks). **All financial transactions and balances must be denominated in LKR (Sri Lankan Rupees).**

## Core Features & Requirements

### 1. User Roles
*   **Bank Admin**:
    *   Can create new User Accounts (Name, Email, Initial Balance).
    *   System generates temporary credentials for new users.
*   **Bank User**:
    *   Can log in with credentials provided by Admin.
    *   **First Login Flow**: Must change password upon first login.
    *   Can view their Virtual Card details.
    *   Can view Account Balance.
    *   Can view Transaction History.

### 2. Functional Modules

#### A. Authentication & Security
*   JWT-based authentication.
*   Secure password hashing (bcrypt).
*   Middleware to enforce "Change Password" on first login.
*   **Data Encryption**: Card numbers must be stored encrypted (e.g., AES-256) in the database. Never store raw card numbers.

#### B. Virtual Card System
*   Automatically generate a unique 16-digit Card Number, Expiry Date, and CVV for each new user.
*   Cards should be linked to the user's wallet/balance.
*   **Payment Tokens**: System must support generating "payment tokens" for external systems to use instead of raw card data.

#### C. Dashboard (Frontend - React + Tailwind CSS)
*   **Admin Dashboard**: Form to create users, list of all users.
*   **User Dashboard**:
    *   **Virtual Card Display**: Visually look like a credit card (show/hide sensitive info like CVV).
    *   **Balance Display**: Large, clear current balance.
    *   **Transaction List**: Table showing Date, Description (e.g., "Transfer from ...", "Payment to ..."), Amount (+/-), and Status.

#### D. API Endpoints (Backend - Node/Express)
*   `POST /api/auth/login`: Authenticate user.
*   `POST /api/auth/change-password`: Update password (required for first-time users).
*   `POST /api/admin/users`: Create a new bank user (Admin only).
*   `GET /api/cards/me`: Get logged-in user's card details.
*   `GET /api/transactions/me`: Get logged-in user's history.
*   **CRITICAL - External Integration APIs**:
    *   `POST /api/external/verify-card`:
        *   Input: `cardNumber`, `cvv`, `expiry`.
        *   Output: `paymentToken` (UUID) if valid.
        *   Logic: Verify card details. If valid, generate and return a temporary or persistent payment token. Used by both Users and Merchants to link cards.
    *   `POST /api/external/transfer`:
        *   Input: `senderToken`, `receiverToken`, `amount` (LKR).
        *   Logic: Resolve both tokens to cards. Check sender balance. Deduct from sender, add to receiver. Record transaction.

### 3. Database Schema (MongoDB)
*   **User**: `username`, `passwordHash`, `role` (admin/user), `isFirstLogin` (bool).
*   **Card**: `userId`, `encryptedCardNumber`, `cvv` (hashed/encrypted), `expiry`, `balance`.
*   **PaymentToken**: `token` (index), `cardId`, `createdAt`, `expiresAt`.
*   **Transaction**: `fromCardId`, `toCardId`, `amount`, `type` (credit/debit), `timestamp`, `description`.

## Deliverables
1.  **Project Structure**: Standard MERN folder structure (`client/`, `server/`).
2.  **Setup Instructions**: How to run locally.
3.  **Seed Data**: 
    *   Initial Admin account.
    *   Dummy users with balances.
    *   **BioPay Platform Account**: A specific user/card designated as the "BioPay Platform" wallet for collecting fees. Output these credentials in the console on seed.

Please generate the project structure and code based on these requirements.

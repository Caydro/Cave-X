# Cave-X Project Reminders & Roadmap 📌

This document tracks pending configurations, external integrations, API keys, and tasks to complete before full production deployment.

---

## 🔐 1. Authentication & SMS OTP Verification (Action Required Before Production)

- [ ] **SMS Gateway Integration for Account Verification & Password Reset**
  - **Issue / Requirement:** Currently, the system operates in **Development Mode** where OTP codes are printed in `storage/logs/laravel.log` and a master development code (`123456`) is active for testing.
  - **Goal:** To send real SMS messages to real Egyptian and international mobile numbers so end-users can verify their accounts and reset forgotten passwords directly via their physical phones.
  - **Required External Steps:**
    1. Choose an SMS gateway provider:
       - **Local Egyptian Gateways (Recommended for cost & Sender ID delivery):**
         - [VictoryLink](https://victorylink.com/)
         - [SMS Misr / Connekthub](https://smsmisr.com/)
         - [Unifonic](https://www.unifonic.com/)
         - Vodafone / Orange Business SMS
       - **Global Gateways:**
         - [Twilio](https://www.twilio.com/)
         - [Infobip](https://www.infobip.com/)
    2. Register an approved alphanumeric Sender ID (e.g. `CAVEX` or `Cave-X`).
    3. Fund SMS credit balance and obtain **API Key / Secret**.
    4. Configure credentials in backend `.env` (`C:\laragon\www\cavex-api\.env`):
       ```env
       SMS_PROVIDER=victorylink
       SMS_API_KEY=your_production_api_key_here
       SMS_API_SECRET=your_production_secret_here
       SMS_SENDER_ID=CAVEX
       ```
    5. Wire the HTTP call into `App\Services\Auth\OtpService.php` for production delivery.

---

## 💳 2. Payment Gateway Integration (Upcoming)

- [ ] **Egyptian Payment Gateways (Fawry / Paymob / Kashier)**
  - Integrate live card processing, Meeza, and mobile wallets (Vodafone Cash, InstaPay) for automated order payments.

---

## 📝 3. User Notes & Future Reminders

*(Add your notes and tasks here as the project grows)*

- [ ] 
- [ ] 

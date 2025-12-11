# Controller Layer

This folder contains all REST API controllers for the payment service.

## Responsibilities

- Handle incoming HTTP requests
- Validate request parameters
- Call appropriate service methods
- Return HTTP responses

## Structure

- `PaymentController.java` - Endpoints for payment operations
- `TransactionController.java` - Endpoints for transaction management
- `ReportController.java` - Endpoints for payment reports

## Naming Convention

All controllers should follow the naming pattern: `*Controller.java`

Example:
```java
@RestController
@RequestMapping("/api/v1/payments")
public class PaymentController {
    // endpoints
}
```

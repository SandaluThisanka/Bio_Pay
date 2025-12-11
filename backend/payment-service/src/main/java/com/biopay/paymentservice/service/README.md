# Service Layer

This folder contains business logic and service classes for the payment service.

## Responsibilities

- Implement core business logic
- Handle transactions and operations
- Call repository methods to access data
- Perform validations and calculations
- Coordinate between multiple repositories

## Structure

- `PaymentService.java` - Payment processing logic
- `TransactionService.java` - Transaction management logic
- `ValidationService.java` - Business validation logic
- `NotificationService.java` - Payment notification logic

## Naming Convention

All services should follow the naming pattern: `*Service.java`

Example:
```java
@Service
public class PaymentService {
    @Autowired
    private PaymentRepository paymentRepository;
    
    public void processPayment(PaymentRequest request) {
        // business logic
    }
}
```
